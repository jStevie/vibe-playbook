param(
  [Parameter(Mandatory = $true, Position = 0, ValueFromRemainingArguments = $true)]
  [string[]]$Command
)

$ErrorActionPreference = 'Stop'
$lock = Join-Path $HOME '.vibe-heavy-lock'
$ownerFile = Join-Path $lock 'owner'
$ownerPid = $PID
$ttlSeconds = 900
$unixNow = { [DateTimeOffset]::UtcNow.ToUnixTimeSeconds() }

function Read-Owner {
  if (-not (Test-Path $ownerFile -PathType Leaf)) {
    return $null
  }
  $parts = (Get-Content $ownerFile -Raw).Trim().Split(' ', [StringSplitOptions]::RemoveEmptyEntries)
  if ($parts.Count -ne 2) {
    return $null
  }
  [int]$pidValue = 0
  [long]$heartbeatValue = 0
  if (-not [int]::TryParse($parts[0], [ref]$pidValue) -or
      -not [long]::TryParse($parts[1], [ref]$heartbeatValue)) {
    return $null
  }
  [PSCustomObject]@{ Pid = $pidValue; Heartbeat = $heartbeatValue }
}

function Test-PidAlive([int]$PidValue) {
  return $null -ne (Get-Process -Id $PidValue -ErrorAction SilentlyContinue)
}

function Acquire-Lock {
  while ($true) {
    try {
      New-Item -ItemType Directory -Path $lock -ErrorAction Stop | Out-Null
      "$ownerPid $(& $unixNow)" | Set-Content -Path $ownerFile -NoNewline
      return
    } catch {
      Start-Sleep -Milliseconds 1000
    }

    $state = Read-Owner
    if ($null -eq $state) {
      if ((Test-Path $lock) -and -not (Test-Path $ownerFile)) {
        Start-Sleep -Milliseconds 250
        if (-not (Test-Path $ownerFile)) {
          Remove-Item -LiteralPath $lock -Recurse -Force -ErrorAction SilentlyContinue
        }
      }
      continue
    }

    $stale = -not (Test-PidAlive $state.Pid) -or ((& $unixNow) - $state.Heartbeat -ge $ttlSeconds)
    if ($stale) {
      $stalePath = "$lock.stale.$ownerPid"
      try {
        Move-Item -LiteralPath $lock -Destination $stalePath -ErrorAction Stop
        Remove-Item -LiteralPath $stalePath -Recurse -Force -ErrorAction SilentlyContinue
      } catch {
        Start-Sleep -Milliseconds 250
      }
    }
  }
}

function Release-Lock {
  $state = Read-Owner
  if ($null -ne $state -and $state.Pid -eq $ownerPid) {
    Remove-Item -LiteralPath $ownerFile -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $lock -Recurse -Force -ErrorAction SilentlyContinue
  }
  Start-Sleep -Milliseconds 250
}

Acquire-Lock
$heartbeat = Start-Job -ScriptBlock {
  param($Path, $PidValue)
  while (Test-Path $Path) {
    $file = Join-Path $Path 'owner'
    if (-not (Test-Path $file)) {
      break
    }
    $parts = (Get-Content $file -Raw).Trim().Split(' ', [StringSplitOptions]::RemoveEmptyEntries)
    if ($parts.Count -ne 2 -or $parts[0] -ne "$PidValue") {
      break
    }
    "$PidValue $([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())" | Set-Content $file -NoNewline
    Start-Sleep -Seconds 60
  }
} -ArgumentList $lock, $ownerPid

try {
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
} finally {
  Stop-Job $heartbeat -ErrorAction SilentlyContinue
  Remove-Job $heartbeat -Force -ErrorAction SilentlyContinue
  Release-Lock
}

exit $exitCode
