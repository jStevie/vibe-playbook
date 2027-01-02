$ErrorActionPreference = 'Stop'
$helper = (Resolve-Path (Join-Path $PSScriptRoot '../templates/review-state.ps1')).Path
$temp = Join-Path ([IO.Path]::GetTempPath()) ("vibe-review-state-ps-" + [guid]::NewGuid().ToString('N'))
New-Item -ItemType Directory $temp | Out-Null
$oldStateDir = $env:VIBE_REVIEW_STATE_DIR
$env:VIBE_REVIEW_STATE_DIR = Join-Path $temp 'state'
$scale = 'growth'
$revision = '1111111111111111111111111111111111111111'

try {
  $repo = Join-Path $temp 'repo'
  New-Item -ItemType Directory $repo | Out-Null
  Push-Location $repo
  git init -q
  git config user.name 'Vibe Test'
  git config user.email 'vibe-test@example.invalid'
  $dependencyFixtures = @(
    'package.json', 'package-lock.json', 'pnpm-lock.yaml', 'yarn.lock', 'bun.lock', 'bun.lockb'
    'go.mod', 'go.sum', 'go.work', 'go.work.sum'
    'Cargo.toml', 'Cargo.lock', 'uv.lock', 'pyproject.toml'
    'requirements.txt', 'requirements-dev.txt', 'setup.py', 'setup.cfg'
    'Pipfile', 'Pipfile.lock', 'poetry.lock', 'composer.json', 'composer.lock'
    'Gemfile', 'Gemfile.lock', 'pom.xml', 'gradle.lockfile', 'build.gradle'
    'build.gradle.kts', 'gradle/libs.versions.toml', 'settings.gradle', 'settings.gradle.kts'
    'packages.lock.json', 'packages.config', 'NuGet.Config', 'global.json'
    'Directory.Build.props', 'Directory.Build.targets', 'Directory.Packages.props'
    'dotnet/App.csproj', 'dotnet/App.fsproj', 'dotnet/App.vbproj'
    'dotnet/App.nuspec', 'dotnet/App.props', 'dotnet/App.targets'
  )
  New-Item -ItemType Directory tests | Out-Null
  'baseline' | Set-Content tests/source.test.ts
  foreach ($dependency in $dependencyFixtures) {
    $directory = [IO.Path]::GetDirectoryName($dependency)
    if (-not [string]::IsNullOrWhiteSpace($directory)) {
      New-Item -ItemType Directory $directory -Force | Out-Null
    }
    foreach ($nearMiss in @('source.ts', 'dependencies.md', 'not-a-lock.json', 'bun.locked', 'packages.config.txt')) {
      if ((& $helper classify-dependency $nearMiss) -ne 'NOT_DEPENDENCY') {
        throw "Dependency classifier false-positive: $nearMiss"
      }
    }
    "fixture=$dependency" | Set-Content $dependency
  }
  git add .
  git commit -qm baseline
  'changed' | Set-Content tests/source.test.ts

  $environment = Join-Path $temp 'environment.md'
  $evidence = Join-Path $temp 'evidence.md'
  $verdict = Join-Path $temp 'verdict.txt'
  @(
    'target=ci'
    'platform=Windows-x86_64'
    'toolchain=node@20-git@2.50'
    'scale_tier=growth'
    'playbook_revision=1111111111111111111111111111111111111111'
    'risk_scope=low'
    'release=no'
  ) | Set-Content $environment
  @('route=FAST_TRACK', 'criteria=example', 'checks=PASS') | Set-Content $evidence
  $verdictLines = @(
    'VERDICT: PASS'
    'RISK_SCOPE: low'
    'NEXT_ACTION: COMPLETE'
    'FILE[1]: tests/source.test.ts:1', 'FINDING[1]: none', 'IMPACT[1]: none', 'ACTION[1]: none'
    'FILE[2]: none', 'FINDING[2]: none', 'IMPACT[2]: none', 'ACTION[2]: none'
    'FILE[3]: none', 'FINDING[3]: none', 'IMPACT[3]: none', 'ACTION[3]: none'
  )
  [IO.File]::WriteAllText($verdict, ($verdictLines -join "`n") + "`n")
  $blank = "$verdict.blank"
  $overlong = "$verdict.overlong"
  $crlf = "$verdict.crlf"
  $noNewline = "$verdict.no-newline"
  $fileInvalid = "$verdict.file-invalid"
  $expectedVerdict = @(Get-Content $verdict)
  [IO.File]::WriteAllText($blank, (($expectedVerdict -join "`n") -replace 'FINDING\[1\]: none', 'FINDING[1]: ') + "`n")
  $overlongValue = 'a' * 161
  [IO.File]::WriteAllText($overlong, (($expectedVerdict -join "`n") -replace 'FINDING\[1\]: none', "FINDING[1]: $overlongValue") + "`n")
  [IO.File]::WriteAllText($crlf, ($expectedVerdict -join "`r`n") + "`r`n")
  [IO.File]::WriteAllText($noNewline, $expectedVerdict -join "`n")
  [IO.File]::WriteAllText($fileInvalid, (($expectedVerdict -join "`n") -replace 'FILE\[1\]: tests/source.test.ts:1', 'FILE[1]: nonsense') + "`n")

  $first = & $helper hash FAST_TRACK sample-task cycle-1 $environment $evidence tests/source.test.ts
  $second = & $helper hash FAST_TRACK sample-task cycle-1 $environment $evidence tests/source.test.ts
  if ($first -ne $second) { throw 'Identical state hashes differ.' }
  'changed-again' | Set-Content tests/source.test.ts
  $third = & $helper hash FAST_TRACK sample-task cycle-1 $environment $evidence tests/source.test.ts
  if ($first -eq $third) { throw 'Changed source did not invalidate state.' }
  @(
    'target=production'
    'platform=Windows-x86_64'
    'toolchain=node@20-git@2.50'
    'scale_tier=growth'
    'playbook_revision=1111111111111111111111111111111111111111'
    'risk_scope=low'
    'release=no'
  ) | Set-Content $environment
  $fourth = & $helper hash FAST_TRACK sample-task cycle-1 $environment $evidence tests/source.test.ts
  if ($third -eq $fourth) { throw 'Changed environment did not invalidate state.' }

  $blocked = $false
  try {
    & $helper hash FAST_TRACK sample-task cycle-1 $environment $evidence
  } catch {
    $blocked = $true
  }
  if (-not $blocked) { throw 'Omitted changed path did not fail.' }
  @(
    'target=ci'
    'platform=Windows-x86_64'
    'toolchain=    '
    'scale_tier=growth'
    'playbook_revision=1111111111111111111111111111111111111111'
    'risk_scope=low'
    'release=no'
  ) | Set-Content $environment
  $blocked = $false
  try {
    & $helper hash FAST_TRACK whitespace-task cycle-1 $environment $evidence tests/source.test.ts
  } catch {
    $blocked = $true
  }
  if (-not $blocked) { throw 'Whitespace-only environment value did not fail.' }
  $duplicateEnvironment = Join-Path $temp 'duplicate-environment.md'
  @(
    'target=ci'
    'platform=Windows-x86_64'
    'toolchain=node@20-git@2.50'
    'scale_tier=growth'
    'playbook_revision=1111111111111111111111111111111111111111'
    'risk_scope=low'
    'release=no'
    'release=yes'
  ) | Set-Content $duplicateEnvironment
  $blocked = $false
  try { & $helper hash FAST_TRACK duplicate-task cycle-1 $duplicateEnvironment $evidence tests/source.test.ts } catch { $blocked = $true }
  if (-not $blocked) { throw 'Duplicate scope field was accepted.' }
  @(
    'target=production'
    'platform=Windows-x86_64'
    'toolchain=node@20-git@2.50'
    'scale_tier=growth'
    'playbook_revision=1111111111111111111111111111111111111111'
    'risk_scope=low'
    'release=no'
  ) | Set-Content $environment

  & $helper put $first spec $verdict FAST_TRACK sample-task cycle-1 $scale $revision | Out-Null
  $actual = @(& $helper get $first spec FAST_TRACK sample-task cycle-1 $scale $revision)
  $expected = @(Get-Content $verdict)
  if (Compare-Object $expected $actual) {
    throw 'Saved verdict did not round-trip exactly.'
  }
  Add-Content (Join-Path $env:VIBE_REVIEW_STATE_DIR "$first/spec.txt") 'tamper'
  if ((& $helper get $first spec FAST_TRACK sample-task cycle-1 $scale $revision) -ne 'STATE_BYPASS') {
    throw 'Tampered verdict digest was reusable.'
  }
  Copy-Item $verdict (Join-Path $env:VIBE_REVIEW_STATE_DIR "$first/spec.txt") -Force
  foreach ($invalid in @($blank, $overlong, $fileInvalid, $crlf, $noNewline)) {
    $blocked = $false
    try { & $helper put $first spec $invalid FAST_TRACK sample-task cycle-1 $scale $revision } catch { $blocked = $true }
    if (-not $blocked) { throw "Invalid verdict accepted: $invalid" }
  }
  $meta = Join-Path $env:VIBE_REVIEW_STATE_DIR "$first/scope.meta"
  ((Get-Content $meta) -replace '^task=sample-task$', 'task=tampered-task') | Set-Content $meta
  if ((& $helper get $first spec FAST_TRACK sample-task cycle-1 $scale $revision) -ne 'STATE_BYPASS') { throw 'Tampered scope metadata was reusable.' }
  'outside' | Set-Content (Join-Path $temp 'outside.txt')
  $blocked = $false
  try { & $helper hash FAST_TRACK outside-task cycle-1 $environment $evidence '../outside.txt' } catch { $blocked = $true }
  if (-not $blocked) { throw 'External path was accepted.' }
  $outsideDirectory = Join-Path $temp 'outside-dir'
  New-Item -ItemType Directory $outsideDirectory | Out-Null
  New-Item -ItemType Junction -Path (Join-Path $repo 'external-dir') -Target $outsideDirectory | Out-Null
  $blocked = $false
  try { & $helper hash FAST_TRACK symlink-task cycle-1 $environment $evidence tests/source.test.ts external-dir } catch { $blocked = $true }
  if (-not $blocked) { throw 'External directory junction was accepted.' }
  Remove-Item -LiteralPath (Join-Path $repo 'external-dir') -Force -Recurse
  @(
    'target=production'
    'platform=Windows-x86_64'
    'toolchain=node@20-git@2.50'
    'scale_tier=growth'
    'playbook_revision=1111111111111111111111111111111111111111'
    'risk_scope=low'
    'release=no'
  ) | Set-Content $environment
  foreach ($dependency in $dependencyFixtures) {
    if ((& $helper classify-dependency $dependency) -ne 'DEPENDENCY') {
      throw "Dependency classifier missed: $dependency"
    }
  }
  $index = 0
  foreach ($dependency in @('package-lock.json', 'dotnet/App.csproj', 'go.work')) {
    Remove-Item -LiteralPath $dependency -Force
    $task = "deleted-representative-$index"
    $deleted = & $helper hash FAST_TRACK $task cycle-1 $environment $evidence tests/source.test.ts $dependency
    if ((& $helper get $deleted spec FAST_TRACK $task cycle-1 $scale $revision) -ne 'STATE_BYPASS') {
      throw "Dependency change state was reusable: $dependency"
    }
    if ((& $helper put $deleted spec $verdict FAST_TRACK $task cycle-1 $scale $revision) -ne 'STATE_BYPASS') {
      throw "Dependency change state was stored: $dependency"
    }
    git restore $dependency
    $index++
  }
  @(
    'target=ci'
    'platform=Windows-x86_64'
    'toolchain=node@20'
    'scale_tier=growth'
    'playbook_revision=1111111111111111111111111111111111111111'
    'risk_scope=release'
    'release=yes'
  ) | Set-Content $environment
  @('route=PROMOTE', 'criteria=example', 'checks=PASS') | Set-Content $evidence
  $promote = & $helper hash PROMOTE release-task cycle-1 $environment $evidence tests/source.test.ts package-lock.json
  if ((& $helper get $promote spec PROMOTE release-task cycle-1 $scale $revision) -ne 'STATE_BYPASS') { throw 'Promotion state was reusable.' }
  Write-Output 'PowerShell review evidence state is verified.'
} finally {
  Pop-Location
  $env:VIBE_REVIEW_STATE_DIR = $oldStateDir
  Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
