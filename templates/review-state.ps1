param(
  [Parameter(Mandatory = $true, Position = 0)]
  [ValidateSet('hash', 'get', 'put', 'classify-dependency')]
  [string]$Mode,
  [Parameter(ValueFromRemainingArguments = $true)]
  [string[]]$Arguments
)

$ErrorActionPreference = 'Stop'
$stateDir = if ($env:VIBE_REVIEW_STATE_DIR) {
  $env:VIBE_REVIEW_STATE_DIR
} else {
  Join-Path '.vibe/local' 'review-state'
}

function Invoke-Git([string[]]$GitArguments) {
  $output = & git @GitArguments
  if ($LASTEXITCODE -ne 0) {
    throw "Git command failed: git $($GitArguments -join ' ')"
  }
  return @($output)
}

function Assert-Token([string]$Value) {
  if ($Value -notmatch '^[0-9A-Za-z_.-]+$') {
    throw 'Invalid state token.'
  }
}

function Test-Reusable-Scope(
  [string]$Path,
  [string]$Hash,
  [string]$ExpectedRoute,
  [string]$ExpectedTask,
  [string]$ExpectedCycle,
  [string]$ExpectedScale,
  [string]$ExpectedRevision
) {
  if (-not (Test-Path $Path -PathType Leaf)) { return $false }
  $values = @{}
  $lines = @(Get-Content $Path)
  if ($lines.Count -ne 11) { return $false }
  foreach ($line in $lines) {
    if ($line -notmatch '^([^=]+)=(.+)$' -or $values.ContainsKey($Matches[1])) { return $false }
    $values[$Matches[1]] = $Matches[2]
  }
  foreach ($required in @('allow_reuse', 'risk_scope', 'route', 'task', 'cycle', 'branch', 'head', 'scale_tier', 'playbook_revision', 'release', 'key')) {
    if (-not $values.ContainsKey($required)) { return $false }
  }
  return $values.allow_reuse -eq 'yes' -and
    $values.risk_scope -eq 'low' -and
    $values.route -eq 'FAST_TRACK' -and
    $ExpectedRoute -eq 'FAST_TRACK' -and
    $values.release -eq 'no' -and
    $values.key -eq $Hash -and
    $values.task -eq $ExpectedTask -and
    $values.cycle -eq $ExpectedCycle -and
    $values.branch -eq @(Invoke-Git @('branch', '--show-current'))[0] -and
    $values.head -eq @(Invoke-Git @('rev-parse', 'HEAD'))[0] -and
    $values.scale_tier -eq $ExpectedScale -and
    $values.playbook_revision -eq $ExpectedRevision
}

switch ($Mode) {
  'classify-dependency' {
    if ($Arguments.Count -ne 1) { throw 'Classify requires one path.' }
    $dependencyPattern = '(^|[/\\])(package(-lock)?\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?|go\.(mod|sum|work|work.sum)|Cargo\.(toml|lock)|uv\.lock|pyproject\.toml|requirements[^/\\]*\.txt|setup\.(py|cfg)|Pipfile(\.lock)?|poetry\.lock|composer\.(json|lock)|Gemfile(\.lock)?|pom\.xml|gradle\.lockfile|build\.gradle(.kts)?|gradle[/\\]libs\.versions\.toml|settings\.gradle(.kts)?|packages\.(lock\.json|config)|NuGet\.Config|global\.json|Directory\.(Build\.(props|targets)|Packages\.props)|[^/\\]+\.(csproj|fsproj|vbproj|nuspec|props|targets))$'
    if ($Arguments[0] -match $dependencyPattern) { 'DEPENDENCY' } else { 'NOT_DEPENDENCY' }
  }
  'hash' {
    if ($Arguments.Count -lt 5) { throw 'Hash requires route, task, cycle, environment-file, evidence-file, and paths.' }
    $route = $Arguments[0]
    $task = $Arguments[1]
    $cycle = $Arguments[2]
    $environmentFile = $Arguments[3]
    $evidenceFile = $Arguments[4]
    $paths = @()
    if ($Arguments.Count -gt 5) { $paths = $Arguments[5..($Arguments.Count - 1)] }
    Assert-Token $task
    Assert-Token $cycle
    if (-not (Test-Path $environmentFile -PathType Leaf)) { throw 'UNVERIFIED reason=environment-file-missing' }
    if (-not (Test-Path $evidenceFile -PathType Leaf)) { throw 'UNVERIFIED reason=evidence-file-missing' }
    $evidenceRoutes = @(Get-Content $evidenceFile | Where-Object { $_ -like 'route=*' })
    if ($evidenceRoutes.Count -ne 1 -or $evidenceRoutes[0] -ne "route=$route") {
      throw 'UNVERIFIED reason=evidence-route-mismatch'
    }
    $environmentValues = @{}
    foreach ($line in Get-Content $environmentFile) {
      if ($line -match '^([^=]+)=(.+)$') {
        if ($environmentValues.ContainsKey($Matches[1])) {
          throw "UNVERIFIED reason=environment-field-duplicate field=$($Matches[1])"
        }
        $environmentValues[$Matches[1]] = $Matches[2]
      }
    }
    foreach ($required in @('target', 'platform', 'toolchain', 'scale_tier', 'playbook_revision', 'risk_scope', 'release')) {
      if (-not $environmentValues.ContainsKey($required) -or [string]::IsNullOrWhiteSpace($environmentValues[$required])) {
        throw "UNVERIFIED reason=environment-field-missing field=$required"
      }
      $environmentValues[$required] = $environmentValues[$required].Trim()
    }
    if ($environmentValues.scale_tier -notin @('niche', 'growth', 'enterprise')) { throw 'UNVERIFIED reason=scale-tier-invalid' }
    if ($environmentValues.risk_scope -notin @('low', 'risk', 'release')) { throw 'UNVERIFIED reason=risk-scope-invalid' }
    if ($environmentValues.release -notin @('yes', 'no')) { throw 'UNVERIFIED reason=release-field-invalid' }
    switch ($route) {
      'FAST_TRACK' {
        if ($environmentValues.risk_scope -ne 'low' -or $environmentValues.release -ne 'no') {
          throw 'UNVERIFIED reason=action-route-scope-inconsistent'
        }
      }
      'FULL' {
        if ($environmentValues.risk_scope -ne 'risk' -or $environmentValues.release -ne 'no') {
          throw 'UNVERIFIED reason=action-route-scope-inconsistent'
        }
      }
      'PROMOTE' {
        if ($environmentValues.risk_scope -ne 'release' -or $environmentValues.release -ne 'yes') {
          throw 'UNVERIFIED reason=action-route-scope-inconsistent'
        }
      }
      default { throw 'UNVERIFIED reason=action-route-invalid' }
    }
    if ($environmentValues.playbook_revision -notmatch '^(?:[0-9a-fA-F]{40}|[0-9a-fA-F]{64})$') {
      throw 'UNVERIFIED reason=playbook-revision-invalid'
    }

    $branch = @(Invoke-Git @('branch', '--show-current'))[0]
    $head = @(Invoke-Git @('rev-parse', 'HEAD'))[0]
    $repoRoot = (Resolve-Path @(Invoke-Git @('rev-parse', '--show-toplevel'))[0]).Path
    $requested = [System.Collections.Generic.HashSet[string]]::new([StringComparer]::Ordinal)
    $paths | ForEach-Object { [void]$requested.Add($_) }
    $changed = @(
      (Invoke-Git @('diff', '--name-only'))
      (Invoke-Git @('diff', '--cached', '--name-only'))
      (Invoke-Git @('ls-files', '--others', '--exclude-standard'))
    ) | Where-Object { $_ } | Sort-Object -Unique
    foreach ($changedPath in $changed) {
      if (-not $requested.Contains($changedPath)) {
        throw "UNVERIFIED reason=changed-path-omitted path=$changedPath"
      }
    }
    $dependencyPattern = '(^|[/\\])(package(-lock)?\.json|pnpm-lock\.yaml|yarn\.lock|bun\.lockb?|go\.(mod|sum|work|work.sum)|Cargo\.(toml|lock)|uv\.lock|pyproject\.toml|requirements[^/\\]*\.txt|setup\.(py|cfg)|Pipfile(\.lock)?|poetry\.lock|composer\.(json|lock)|Gemfile(\.lock)?|pom\.xml|gradle\.lockfile|build\.gradle(.kts)?|gradle[/\\]libs\.versions\.toml|settings\.gradle(.kts)?|packages\.(lock\.json|config)|NuGet\.Config|global\.json|Directory\.(Build\.(props|targets)|Packages\.props)|[^/\\]+\.(csproj|fsproj|vbproj|nuspec|props|targets))$'
    $riskPattern = '(^|[/\\])(auth|security|privacy|infra(?:structure)?|migrations?|schemas?|apis?|routes?|database|db|terraform|k8s|helm)([/\\.]|-|_)|(^|[/\\]).*(auth|secret|credential|permission|authorization|migration|schema|route|api|infra).*$'
    $fastTrackPattern = '(^|[/\\])(README(?:\.[^/\\]*)?|CHANGELOG(?:\.[^/\\]*)?|docs?[/\\])|(^|[/\\]).*\.md$|(^|[/\\]).*\.(css|scss|sass|less)$|(^|[/\\])(tests?|specs?|fixtures?)[/\\]|(^|[/\\]).*?(test|spec|fixture)s?\.[^/\\]+$'
    $dependencyChanged = @($changed | Where-Object { $_ -match $dependencyPattern }).Count -gt 0
    $riskPathChanged = @($changed | Where-Object { $_ -match $riskPattern -or $_ -notmatch $fastTrackPattern }).Count -gt 0

    $material = New-TemporaryFile
    try {
      $content = [System.Collections.Generic.List[string]]::new()
      $content.Add("route=$route")
      $content.Add("task=$task")
      $content.Add("cycle=$cycle")
      $content.Add("branch=$branch")
      $content.Add("head=$head")
      $content.Add("platform=$([Runtime.InteropServices.RuntimeInformation]::OSDescription)|$([Runtime.InteropServices.RuntimeInformation]::ProcessArchitecture)")
      $content.Add("git=$(@(Invoke-Git @('--version'))[0])")
      $content.Add('--- environment ---')
      [string[]]$environmentLines = [System.IO.File]::ReadAllLines($environmentFile)
      $content.AddRange($environmentLines)
      $content.Add('--- evidence ---')
      [string[]]$evidenceLines = [System.IO.File]::ReadAllLines($evidenceFile)
      $content.AddRange($evidenceLines)
      $content.Add('--- paths ---')
      foreach ($path in $paths) {
        $content.Add("path=$path")
        if ([IO.Path]::IsPathRooted($path) -or $path -match '(?:^|[/\\])\.\.(?:[/\\]|$)') {
          throw "UNVERIFIED reason=path-outside-repository path=$path"
        }
        $candidate = [IO.Path]::GetFullPath((Join-Path $repoRoot $path))
        if (-not $candidate.StartsWith($repoRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
          throw "UNVERIFIED reason=path-outside-repository path=$path"
        }
        if (Test-Path $path -PathType Container) {
          throw "UNVERIFIED reason=path-not-regular-or-outside-repository path=$path"
        }
        if (Test-Path $path -PathType Leaf) {
          $item = Get-Item -LiteralPath $path
          if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) {
            throw "UNVERIFIED reason=path-reparse-not-allowed path=$path"
          }
          $parent = $item.Directory
          while ($null -ne $parent -and $parent.FullName -ne $repoRoot) {
            if ($parent.Attributes -band [IO.FileAttributes]::ReparsePoint) {
              throw "UNVERIFIED reason=path-ancestor-reparse-not-allowed path=$path"
            }
            $parent = $parent.Parent
          }
          $before = (Resolve-Path $path).Path
          $firstBlob = @(Invoke-Git @('hash-object', $path))[0]
          $after = (Resolve-Path $path).Path
          $secondBlob = @(Invoke-Git @('hash-object', $path))[0]
          if ($before -ne $after -or $firstBlob -ne $secondBlob) {
            throw "UNVERIFIED reason=path-changed-during-hash path=$path"
          }
          $content.Add("blob=$secondBlob")
        } else {
          $tracked = & git ls-files --error-unmatch -- $path
          if ($LASTEXITCODE -ne 0) { throw "UNVERIFIED reason=path-missing-or-outside-repository path=$path" }
          $previousBlob = @(Invoke-Git @('rev-parse', "HEAD:$path"))[0]
          $content.Add("deleted previous-blob=$previousBlob")
        }
      }
      $content.Add('--- diff ---')
      [string[]]$unstagedDiff = @(Invoke-Git (@('diff', '--binary', '--no-ext-diff', '--') + $paths))
      [string[]]$stagedDiff = @(Invoke-Git (@('diff', '--cached', '--binary', '--no-ext-diff', '--') + $paths))
      $content.AddRange($unstagedDiff)
      $content.AddRange($stagedDiff)
      $content.Add('--- dependencies ---')
      foreach ($dependencyPath in (Invoke-Git @('ls-files') | Where-Object { $_ -match $dependencyPattern })) {
        if (Test-Path $dependencyPath -PathType Leaf) {
          $content.Add("dependency=$dependencyPath blob=$(@(Invoke-Git @('hash-object', $dependencyPath))[0])")
        } else {
          $tracked = & git ls-files --error-unmatch -- $dependencyPath
          if ($LASTEXITCODE -ne 0) { throw "UNVERIFIED reason=dependency-missing-or-untracked path=$dependencyPath" }
          $content.Add("dependency=$dependencyPath blob=$(@(Invoke-Git @('rev-parse', "HEAD:$dependencyPath"))[0])")
        }
      }
      [IO.File]::WriteAllLines($material.FullName, $content, [Text.UTF8Encoding]::new($false))
      $hash = (Get-FileHash -LiteralPath $material.FullName -Algorithm SHA256).Hash.ToLowerInvariant()
      if ($environmentValues.risk_scope -eq 'low' -and $route -eq 'FAST_TRACK' -and
          $environmentValues.release -eq 'no' -and -not $dependencyChanged -and -not $riskPathChanged) {
        $directory = Join-Path $stateDir $hash
        New-Item -ItemType Directory -Path $directory -Force | Out-Null
        @(
          'allow_reuse=yes'
          "risk_scope=$($environmentValues.risk_scope)"
          "route=$route"
          "task=$task"
          "cycle=$cycle"
          "branch=$branch"
          "head=$head"
          "scale_tier=$($environmentValues.scale_tier)"
          "playbook_revision=$($environmentValues.playbook_revision)"
          "release=$($environmentValues.release)"
          "key=$hash"
        ) | Set-Content (Join-Path $directory 'scope.meta')
      }
      $hash
    } finally {
      Remove-Item -LiteralPath $material.FullName -Force -ErrorAction SilentlyContinue
    }
  }
  'get' {
    if ($Arguments.Count -ne 7) { throw 'Get requires hash, reviewer, route, task, cycle, scale, and revision.' }
    $hash = $Arguments[0]
    $reviewer = $Arguments[1]
    if ($hash -notmatch '^[0-9a-f]+$') { throw 'Invalid hash.' }
    Assert-Token $reviewer
    $file = Join-Path $stateDir "$hash/$reviewer.txt"
    $meta = Join-Path $stateDir "$hash/scope.meta"
    if (-not (Test-Reusable-Scope $meta $hash $Arguments[2] $Arguments[3] $Arguments[4] $Arguments[5] $Arguments[6])) {
      'STATE_BYPASS'
      return
    }
    if (-not (Test-Path $file -PathType Leaf)) {
      'STATE_MISS'
      return
    }
    $digestFile = Join-Path $stateDir "$hash/$reviewer.sha256"
    $storedDigest = if (Test-Path $digestFile -PathType Leaf) { [IO.File]::ReadAllText($digestFile) } else { '' }
    if ($storedDigest -notmatch '^[0-9a-f]{64}$' -or
        $storedDigest -ne (Get-FileHash -LiteralPath $file -Algorithm SHA256).Hash.ToLowerInvariant()) {
      'STATE_BYPASS'
      return
    }
    Get-Content $file -TotalCount 15
  }
  'put' {
    if ($Arguments.Count -ne 8) { throw 'Put requires hash, reviewer, verdict-file, route, task, cycle, scale, and revision.' }
    $hash = $Arguments[0]
    $reviewer = $Arguments[1]
    $verdictFile = $Arguments[2]
    if ($hash -notmatch '^[0-9a-f]+$' -or -not (Test-Path $verdictFile -PathType Leaf)) { throw 'Invalid state input.' }
    Assert-Token $reviewer
    $lines = @(Get-Content $verdictFile)
    $bytes = [IO.File]::ReadAllBytes($verdictFile)
    if ($bytes.Count -eq 0 -or $bytes[-1] -ne 10) { throw 'UNVERIFIED reason=review-state-newline-invalid' }
    if ($bytes -contains 13) { throw 'UNVERIFIED reason=review-state-newline-invalid' }
    if ($lines.Count -ne 15) { throw 'UNVERIFIED reason=review-state-shape-invalid' }
    $patterns = @(
      '^VERDICT: (PASS|PASS WITH NITS|BLOCK)$'
      '^RISK_SCOPE: (low|risk|release)$'
      '^NEXT_ACTION: (COMPLETE|REMEDIATE|GATEKEEPER|ESCALATE)$'
      '^FILE\[1\]: .+$', '^FINDING\[1\]: .+$', '^IMPACT\[1\]: .+$', '^ACTION\[1\]: .+$'
      '^FILE\[2\]: .+$', '^FINDING\[2\]: .+$', '^IMPACT\[2\]: .+$', '^ACTION\[2\]: .+$'
      '^FILE\[3\]: .+$', '^FINDING\[3\]: .+$', '^IMPACT\[3\]: .+$', '^ACTION\[3\]: .+$'
    )
    for ($i = 0; $i -lt 15; $i++) {
      if ($lines[$i] -notmatch $patterns[$i]) { throw 'UNVERIFIED reason=review-state-shape-invalid' }
      if ($i -ge 3) {
        $separator = $lines[$i].IndexOf(':')
        $value = $lines[$i].Substring($separator + 1).Trim()
        if ([string]::IsNullOrWhiteSpace($value) -or $value.Length -gt 160) {
          throw 'UNVERIFIED reason=review-state-field-invalid'
        }
        if ($i -in @(3, 7, 11) -and $value -ne 'none' -and $value -notmatch '^.+:\d+$') {
          throw 'UNVERIFIED reason=review-state-file-invalid'
        }
      }
    }
    $meta = Join-Path $stateDir "$hash/scope.meta"
    if (-not (Test-Reusable-Scope $meta $hash $Arguments[3] $Arguments[4] $Arguments[5] $Arguments[6] $Arguments[7])) {
      'STATE_BYPASS'
      return
    }
    $directory = Join-Path $stateDir $hash
    New-Item -ItemType Directory -Path $directory -Force | Out-Null
    Copy-Item -LiteralPath $verdictFile -Destination (Join-Path $directory "$reviewer.txt") -Force
    (Get-FileHash -LiteralPath $verdictFile -Algorithm SHA256).Hash.ToLowerInvariant() |
      Set-Content (Join-Path $directory "$reviewer.sha256") -NoNewline
    "STATE_SAVED key=$hash reviewer=$reviewer"
  }
}
