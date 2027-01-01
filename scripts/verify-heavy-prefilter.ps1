$ErrorActionPreference = 'Stop'
$script = Join-Path $PSScriptRoot 'heavy-run.ps1'
$temp = Join-Path ([IO.Path]::GetTempPath()) ("vibe-prefilter-ps-" + [guid]::NewGuid().ToString('N'))
$junction = Join-Path $PSScriptRoot '.vibe-prefilter-junction'
$external = Join-Path $temp 'external'
$lockDir = Join-Path $temp 'heavy-lock'
$oldLockDir = $env:VIBE_HEAVY_LOCK_DIR

try {
  New-Item -ItemType Directory $temp | Out-Null
  New-Item -ItemType Directory $external | Out-Null
  $env:VIBE_HEAVY_LOCK_DIR = $lockDir
  New-Item -ItemType Directory $lockDir | Out-Null
  [IO.File]::WriteAllText((Join-Path $lockDir 'marker'), "vibe-heavy-lock-v1 testgen`n", [Text.UTF8Encoding]::new($false))
  [IO.File]::WriteAllText((Join-Path $lockDir 'owner'), '999999 1 testgen', [Text.UTF8Encoding]::new($false))
  Set-Content (Join-Path $external 'check.ps1') 'Write-Output unsafe'
  New-Item -ItemType Junction -Path $junction -Target $external | Out-Null

  & $script --prefilter 'npm --version' 'npm --version' 'npm --version'
  if ($LASTEXITCODE -ne 0) { throw 'Allowlisted prefilter did not pass.' }

  foreach ($blockedCommand in @(
    'sh -c whoami',
    'scripts/../README.md',
    'scripts/.vibe-prefilter-junction/check.ps1'
  )) {
    & $script --prefilter $blockedCommand 'npm --version' 'npm --version'
    if ($LASTEXITCODE -ne 2) { throw "Unsafe command was not blocked: $blockedCommand" }
  }
  New-Item -ItemType Directory $lockDir -ErrorAction SilentlyContinue | Out-Null
  [IO.File]::WriteAllText((Join-Path $lockDir 'marker'), "vibe-heavy-lock-v1 testgen`n", [Text.UTF8Encoding]::new($false))
  [IO.File]::WriteAllText((Join-Path $lockDir 'owner'), '999999 1 testgen')
  $sentinel = Join-Path $lockDir 'unrelated.txt'
  'preserve' | Set-Content $sentinel
  $blocked = $false
  try { & $script --prefilter 'npm --version' 'npm --version' 'npm --version' } catch { $blocked = $true }
  if (-not $blocked) { throw 'Unexpected lock contents were deleted recursively.' }
  if (-not (Test-Path $sentinel)) { throw 'Unrelated lock-path file was deleted.' }
  Remove-Item -LiteralPath $lockDir -Recurse -Force
  New-Item -ItemType Directory $lockDir | Out-Null
  [IO.File]::WriteAllText((Join-Path $lockDir 'marker'), "vibe-heavy-lock-v1 othergen`n", [Text.UTF8Encoding]::new($false))
  [IO.File]::WriteAllText((Join-Path $lockDir 'owner'), '999999 1 wronggen', [Text.UTF8Encoding]::new($false))
  & $script --prefilter 'npm --version' 'npm --version' 'npm --version'
  if ($LASTEXITCODE -ne 0) { throw 'Dead generation mismatch was not recovered.' }
  $reparseTarget = Join-Path $temp 'reparse-target'
  $reparseLock = Join-Path $temp 'reparse-lock'
  New-Item -ItemType Directory $reparseTarget | Out-Null
  [IO.File]::WriteAllText((Join-Path $reparseTarget 'marker'), "vibe-heavy-lock-v1 externalgen`n", [Text.UTF8Encoding]::new($false))
  [IO.File]::WriteAllText((Join-Path $reparseTarget 'owner'), "$PID 1 externalgen`n", [Text.UTF8Encoding]::new($false))
  New-Item -ItemType Junction -Path $reparseLock -Target $reparseTarget | Out-Null
  $env:VIBE_HEAVY_LOCK_DIR = $reparseLock
  $blocked = $false
  try { & $script --prefilter 'npm --version' 'npm --version' 'npm --version' } catch { $blocked = $true }
  if (-not $blocked) { throw 'Reparse lock root was followed.' }
  if (-not (Test-Path (Join-Path $reparseTarget 'owner')) -or -not (Test-Path (Join-Path $reparseTarget 'marker'))) {
    throw 'External lock target files were deleted.'
  }
  Write-Output 'PowerShell heavy prefilter safety is verified.'
  $global:LASTEXITCODE = 0
} finally {
  $env:VIBE_HEAVY_LOCK_DIR = $oldLockDir
  try {
    if (Test-Path $junction) { Remove-Item -LiteralPath $junction -Force -Recurse -ErrorAction Stop }
  } catch {
    [IO.Directory]::Delete($junction)
  }
  Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
