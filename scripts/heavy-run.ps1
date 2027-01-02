param(
  [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true)]
  [string[]]$Command
)

$ErrorActionPreference = 'Stop'
$prefilter = $false
$prefilterCommands = @()
if ($Command[0] -eq '--prefilter') {
  if ($Command.Count -ne 4) {
    [Console]::Error.WriteLine('PREFILTER ERROR: provide exactly the configured lint, typecheck, and unit-test commands.')
    exit 64
  }
  $prefilter = $true
  $prefilterCommands = $Command[1..3]
}
$lock = if ($env:VIBE_HEAVY_LOCK_DIR) {
  $env:VIBE_HEAVY_LOCK_DIR
} else {
  Join-Path $HOME '.vibe-heavy-lock'
}
$ownerFile = Join-Path $lock 'owner'
$markerFile = Join-Path $lock 'marker'
$ownerPid = $PID
$ttlSeconds = 900
$unixNow = { [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }

function Read-Owner {
  if (Test-Path $ownerFile) {
    $ownerItem = Get-Item -LiteralPath $ownerFile -Force -ErrorAction Stop
    if ($ownerItem.Attributes -band [IO.FileAttributes]::ReparsePoint) {
      throw "LOCK BLOCK: owner path is a reparse point: $ownerFile"
    }
  }
  if (-not (Test-Path $ownerFile -PathType Leaf)) {
    return $null
  }
  $raw = Get-Content $ownerFile -Raw
  $parts = $raw.Trim().Split(' ', [StringSplitOptions]::RemoveEmptyEntries)
  if ($parts.Count -ne 3 -or $parts[2] -notmatch '^[0-9A-Za-z_.-]+$') {
    return $null
  }
  [int]$pidValue = 0
  [long]$heartbeatValue = 0
  if (-not [int]::TryParse($parts[0], [ref]$pidValue) -or
      -not [long]::TryParse($parts[1], [ref]$heartbeatValue)) {
    return $null
  }
  [PSCustomObject]@{ Pid = $pidValue; Heartbeat = $heartbeatValue; Generation = $parts[2]; Raw = $raw.TrimEnd("`n") }
}

function Test-PidAlive([int]$PidValue) {
  return $null -ne (Get-Process -Id $PidValue -ErrorAction SilentlyContinue)
}

function Assert-Lock-Marker {
  if (-not (Test-Path $lock -PathType Container) -or -not (Test-Path $markerFile -PathType Leaf)) {
    throw "LOCK BLOCK: lock marker is missing: $lock"
  }
  $markerItem = Get-Item -LiteralPath $markerFile -Force -ErrorAction Stop
  $markerParts = (Get-Content $markerFile -Raw).Trim().Split(' ', [StringSplitOptions]::RemoveEmptyEntries)
  if ($markerItem.Attributes -band [IO.FileAttributes]::ReparsePoint -or
      $markerParts.Count -ne 2 -or $markerParts[0] -ne 'vibe-heavy-lock-v1' -or
      $markerParts[1] -notmatch '^[0-9A-Za-z_.-]+$') {
    throw "LOCK BLOCK: lock marker is invalid: $lock"
  }
}

function Remove-Owned-Lock([string]$ExpectedOwner, [string]$ExpectedGeneration) {
  Assert-Lock-Marker
  if (Test-Path $ownerFile) {
    $ownerItem = Get-Item -LiteralPath $ownerFile -Force -ErrorAction Stop
    if ($ownerItem.Attributes -band [IO.FileAttributes]::ReparsePoint) {
      throw "LOCK BLOCK: owner path is a reparse point: $ownerFile"
    }
  }
  $recovery = "$lock.recover.$ownerPid.$([DateTimeOffset]::UtcNow.ToUnixTimeMilliseconds())"
  $savedOwner = if (Test-Path $ownerFile -PathType Leaf) { [IO.File]::ReadAllText($ownerFile) } else { $null }
  $savedMarker = [IO.File]::ReadAllText($markerFile)
  $currentOwner = if ($null -ne $savedOwner) { $savedOwner.TrimEnd("`n") } else { '' }
  $currentGeneration = (Get-Content $markerFile -Raw).Trim().Split(' ')[1]
  if ($currentOwner -ne $ExpectedOwner -or $currentGeneration -ne $ExpectedGeneration) {
    throw "LOCK BLOCK: lock record changed before recovery: $lock"
  }
  Move-Item -LiteralPath $lock -Destination $recovery -ErrorAction Stop
  $recoveryItem = Get-Item -LiteralPath $recovery -Force -ErrorAction Stop
  $recoveryMarker = Join-Path $recovery 'marker'
  $recoveryOwner = Join-Path $recovery 'owner'
  $movedOwner = if (Test-Path $recoveryOwner) {
    (Get-Content $recoveryOwner -Raw).TrimEnd("`n")
  } else {
    ''
  }
  if (($recoveryItem.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
      -not (Test-Path $recoveryMarker -PathType Leaf) -or
      (Get-Content $recoveryMarker -Raw) -ne $savedMarker -or
      $movedOwner -ne $ExpectedOwner -or
      ((Test-Path $recoveryOwner) -and
       ((Get-Item -LiteralPath $recoveryOwner -Force).Attributes -band [IO.FileAttributes]::ReparsePoint))) {
    Move-Item -LiteralPath $recovery -Destination $lock -ErrorAction SilentlyContinue
    throw "LOCK BLOCK: moved lock root failed identity validation: $recovery"
  }
  Remove-Item -LiteralPath $recoveryOwner -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $recoveryMarker -Force -ErrorAction Stop
  try {
    Remove-Item -LiteralPath $recovery -ErrorAction Stop
  } catch {
    [IO.File]::WriteAllText((Join-Path $recovery 'marker'), $savedMarker, [Text.UTF8Encoding]::new($false))
    if ($null -ne $savedOwner) {
      [IO.File]::WriteAllText((Join-Path $recovery 'owner'), $savedOwner, [Text.UTF8Encoding]::new($false))
    }
    Move-Item -LiteralPath $recovery -Destination $lock -ErrorAction SilentlyContinue
    throw "LOCK BLOCK: lock directory has unexpected contents: $lock"
  }
}

function Remove-Incomplete-Lock {
  $lockItem = Get-Item -LiteralPath $lock -Force -ErrorAction Stop
  if ($lockItem.Attributes -band [IO.FileAttributes]::ReparsePoint) {
    throw "LOCK BLOCK: lock root is a reparse point: $lock"
  }
  $unexpected = @(Get-ChildItem -LiteralPath $lock -Force | Where-Object Name -notin @('owner', 'marker'))
  if ($unexpected.Count -gt 0) {
    throw "LOCK BLOCK: lock directory has unexpected contents: $lock"
  }
  Remove-Item -LiteralPath $ownerFile -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $markerFile -Force -ErrorAction SilentlyContinue
  Remove-Item -LiteralPath $lock -ErrorAction Stop
}

function Acquire-Lock {
  if (Test-Path $lock) {
    $lockItem = Get-Item -LiteralPath $lock -Force -ErrorAction Stop
    if ($lockItem.Attributes -band [IO.FileAttributes]::ReparsePoint) {
      throw "LOCK BLOCK: lock root is a reparse point: $lock"
    }
  }
  $candidate = "$lock.init.$ownerPid.$([guid]::NewGuid().ToString('N'))"
  New-Item -ItemType Directory -Path $candidate -ErrorAction Stop | Out-Null
  $generation = "$ownerPid-$(& $unixNow)-$([guid]::NewGuid().ToString('N'))"
  [IO.File]::WriteAllText((Join-Path $candidate 'marker'), "vibe-heavy-lock-v1 $generation`n", [Text.UTF8Encoding]::new($false))
  [IO.File]::WriteAllText((Join-Path $candidate 'owner'), "$ownerPid $(& $unixNow) $generation`n", [Text.UTF8Encoding]::new($false))

  while ($true) {
    if (-not (Test-Path $lock)) {
      try {
        [IO.Directory]::Move($candidate, $lock)
        [IO.File]::WriteAllText($ownerFile, "$ownerPid $(& $unixNow) $generation`n", [Text.UTF8Encoding]::new($false))
        return
      } catch {
        Start-Sleep -Milliseconds 1000
      }
    } else {
      Start-Sleep -Milliseconds 1000
    }
    if (Test-Path $lock) {
      $lockItem = Get-Item -LiteralPath $lock -Force -ErrorAction Stop
      if ($lockItem.Attributes -band [IO.FileAttributes]::ReparsePoint) {
        throw "LOCK BLOCK: lock root became a reparse point: $lock"
      }
    }
    if (-not (Test-Path (Join-Path $lock 'marker') -PathType Leaf)) {
      Remove-Incomplete-Lock
      continue
    }

    Assert-Lock-Marker
    $markerGeneration = ((Get-Content $markerFile -Raw).Trim().Split(' ')[1])
    $state = Read-Owner
    if ($null -eq $state) {
      if (Test-Path $ownerFile -PathType Leaf) {
        try {
          $rawOwner = (Get-Content $ownerFile -Raw).TrimEnd("`n")
          Remove-Owned-Lock $rawOwner $markerGeneration
        } catch {
          throw "LOCK BLOCK: lock directory has unexpected contents: $lock"
        }
        continue
      }
      if ((Test-Path $lock) -and -not (Test-Path $ownerFile)) {
        Start-Sleep -Milliseconds 250
        if (-not (Test-Path $ownerFile)) {
          try {
            Remove-Owned-Lock '' $markerGeneration
          } catch {
            throw "LOCK BLOCK: lock directory has unexpected contents: $lock"
          }
        }
      }
      continue
    }

    if ($state.Generation -ne $markerGeneration) {
      if (Test-PidAlive $state.Pid) {
        continue
      }
      Remove-Owned-Lock $state.Raw $markerGeneration
      continue
    }
    $stale = -not (Test-PidAlive $state.Pid)
    if ($stale) {
      try {
        Remove-Owned-Lock $state.Raw $state.Generation
      } catch {
        throw "LOCK BLOCK: lock directory has unexpected contents: $lock"
      }
    }
  }
}

function Release-Lock {
  $state = Read-Owner
  if ($null -ne $state -and $state.Pid -eq $ownerPid) {
    Remove-Owned-Lock $state.Raw $state.Generation
  }
  Start-Sleep -Milliseconds 250
}

Acquire-Lock
$heartbeat = Start-Job -ScriptBlock {
  param($Path, $PidValue)
  while (Test-Path $Path) {
    $file = Join-Path $Path 'owner'
    $marker = Join-Path $Path 'marker'
    if (-not (Test-Path $file)) {
      break
    }
    if (-not (Test-Path $marker -PathType Leaf)) {
      break
    }
    $fileItem = Get-Item -LiteralPath $file -Force -ErrorAction SilentlyContinue
    if ($null -eq $fileItem -or ($fileItem.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
      break
    }
    $parts = (Get-Content $file -Raw).Trim().Split(' ', [StringSplitOptions]::RemoveEmptyEntries)
    $markerParts = (Get-Content $marker -Raw).Trim().Split(' ', [StringSplitOptions]::RemoveEmptyEntries)
    if ($parts.Count -ne 3 -or $markerParts.Count -ne 2 -or $parts[0] -ne "$PidValue" -or
        $markerParts[0] -ne 'vibe-heavy-lock-v1' -or $parts[2] -ne $markerParts[1]) {
      break
    }
    $ownerTemp = "$file.tmp.$PidValue.$PID"
    [IO.File]::WriteAllText($ownerTemp, "$PidValue $([DateTimeOffset]::UtcNow.ToUnixTimeSeconds()) $($parts[2])`n", [Text.UTF8Encoding]::new($false))
    Move-Item -LiteralPath $ownerTemp -Destination $file -Force -ErrorAction Stop
    Start-Sleep -Seconds 60
  }
} -ArgumentList $lock, $ownerPid

try {
  function Invoke-CommandArgv([string]$Spec) {
    $script:prefilterCheckExitCode = 0
    if ($Spec -match '[`;&|<>()$]' ) {
      throw 'PREFILTER BLOCK: shell syntax is not permitted.'
    }
    $tokens = @($Spec -split '\s+' | Where-Object { $_ -ne '' })
    if ($tokens.Count -eq 0) {
      throw 'PREFILTER BLOCK: empty command.'
    }
    $executable = $tokens[0]
    $allowedRuntime = $executable -in @(
      'npm', 'pnpm', 'yarn', 'bun', 'go', 'dotnet', 'cargo', 'pytest',
      'python', 'python3', 'ruby', 'bundle', 'php', 'composer', 'mvn',
      'gradle', 'make', 'just'
    )
    $scriptPath = $null
    if ($executable -match '^(?:\./)?scripts[/\\]') {
      if ($executable -match '(?:^|[/\\])\.\.(?:[/\\]|$)') {
        throw "PREFILTER BLOCK: script path contains traversal: $executable"
      }
      $repoRoot = (git rev-parse --show-toplevel 2>$null)
      $scriptsRoot = [IO.Path]::GetFullPath((Join-Path $repoRoot 'scripts'))
      $candidate = [IO.Path]::GetFullPath((Join-Path $repoRoot ($executable -replace '^\./', '')))
      if (-not $candidate.StartsWith($scriptsRoot + [IO.Path]::DirectorySeparatorChar, [StringComparison]::OrdinalIgnoreCase)) {
        throw "PREFILTER BLOCK: script escapes repository scripts directory: $executable"
      }
      try {
        $item = Get-Item -LiteralPath $candidate -ErrorAction Stop
      } catch {
        throw "PREFILTER CONFIGURATION: script unavailable: $executable"
      }
      $ancestor = if ($item.PSIsContainer) { $item } else { $item.Directory }
      while ($null -ne $ancestor) {
        if ($ancestor.Attributes -band [IO.FileAttributes]::ReparsePoint) {
          throw "PREFILTER BLOCK: script reparse points are not permitted: $executable"
        }
        if ($ancestor.FullName -ieq $scriptsRoot) {
          break
        }
        $ancestor = $ancestor.Parent
      }
      if ($null -eq $ancestor -or $ancestor.FullName -ine $scriptsRoot) {
        throw "PREFILTER BLOCK: script is not contained by repository scripts directory: $executable"
      }
      $scriptPath = $item.FullName
    }
    if (-not $allowedRuntime -and $null -eq $scriptPath) {
      throw "PREFILTER BLOCK: executable is not allowlisted: $executable"
    }
    $arguments = @()
    if ($tokens.Count -gt 1) {
      $arguments = $tokens[1..($tokens.Count - 1)]
    }
    $resolvedExecutable = if ($null -ne $scriptPath) { $scriptPath } else { $executable }
    try {
      $commandInfo = Get-Command $resolvedExecutable -ErrorAction Stop
    } catch {
      throw "PREFILTER CONFIGURATION: executable unavailable: $resolvedExecutable"
    }
    if ($null -ne $scriptPath) {
      & powershell.exe -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $resolvedExecutable @arguments
    } else {
      & $resolvedExecutable @arguments
    }
    if (-not $?) {
      $script:prefilterCheckExitCode = if ($commandInfo.CommandType -in @('Application', 'ExternalScript') -and $LASTEXITCODE -is [int]) {
        $LASTEXITCODE
      } else {
        1
      }
      throw "PREFILTER command failed: $Spec"
    }
  }

  if ($prefilter) {
    $labels = @('lint', 'typecheck', 'unit-tests')
    $blocked = $false
    for ($i = 0; $i -lt $prefilterCommands.Count; $i++) {
      Write-Output "PREFILTER $($labels[$i]) COMMAND: $($prefilterCommands[$i])"
      try {
        Invoke-CommandArgv $prefilterCommands[$i]
        Write-Output "PREFILTER $($labels[$i]) PASS"
      } catch {
        $message = $_.Exception.Message
        if ($message -match '^PREFILTER (BLOCK|CONFIGURATION):') {
          Write-Output "PREFILTER CONFIGURATION: $message"
          Write-Output 'PREFILTER ROUTE: repair wrappers/manifest configuration, then rerun; do not spawn reviewers.'
          $exitCode = 64
        } else {
          Write-Output "PREFILTER $($labels[$i]) FAIL: $message"
          Write-Output 'PREFILTER ROUTE: return to 01-builder; do not spawn reviewers.'
          $exitCode = if ($script:prefilterCheckExitCode -gt 0) {
            $script:prefilterCheckExitCode
          } else {
            1
          }
        }
        $blocked = $true
        break
      }
    }
    if (-not $blocked) {
      Write-Output 'PREFILTER COMPLETE: reviewers may spawn.'
      $exitCode = 0
    }
  } else {
    $executable = $Command[0]
    $arguments = @()
    if ($Command.Count -gt 1) {
      $arguments = $Command[1..($Command.Count - 1)]
    }
    $commandInfo = Get-Command $executable -ErrorAction Stop
    & $executable @arguments
    $succeeded = $?
    $exitCode = if ($commandInfo.CommandType -eq 'Application' -and $LASTEXITCODE -is [int]) {
      $LASTEXITCODE
    } elseif ($succeeded) {
      0
    } else {
      1
    }
  }
} finally {
  Stop-Job $heartbeat -ErrorAction SilentlyContinue
  Remove-Job $heartbeat -Force -ErrorAction SilentlyContinue
  Release-Lock
}

exit $exitCode
