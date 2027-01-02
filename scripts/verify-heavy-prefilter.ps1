$ErrorActionPreference = 'Stop'
$script = Join-Path $PSScriptRoot 'heavy-run.ps1'
$temp = Join-Path ([IO.Path]::GetTempPath()) ("vibe-prefilter-ps-" + [guid]::NewGuid().ToString('N'))
$junction = Join-Path $PSScriptRoot '.vibe-prefilter-junction'
$external = Join-Path $temp 'external'
$lockDir = Join-Path $temp 'heavy-lock'
$oldLockDir = $env:VIBE_HEAVY_LOCK_DIR
$oldPolicy = Get-ExecutionPolicy -Scope Process
$cmdLauncher = Join-Path $PSScriptRoot 'heavy-run.cmd'

try {
  if (Test-Path $junction) {
    Remove-Item -LiteralPath $junction -Force -Recurse -ErrorAction SilentlyContinue
  }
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
  Set-ExecutionPolicy -Scope Process Restricted -Force
  $policyTest = & cmd.exe /d /c "`"$cmdLauncher`" --prefilter `"npm --version`" `"npm --version`" `"npm --version`""
  $policyExit = $LASTEXITCODE
  Set-ExecutionPolicy -Scope Process $oldPolicy -Force
  if ($policyExit -ne 0) {
    throw "CMD PowerShell launcher failed: $policyTest"
  }
  if (($policyTest -join "`n") -notmatch 'PREFILTER COMPLETE') {
    throw 'CMD PowerShell launcher did not complete the prefilter.'
  }
  $previousErrorAction = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $missing = & cmd.exe /d /c "`"$cmdLauncher`" --prefilter `"npm --version`"" 2>&1
  $missingExit = $LASTEXITCODE
  $ErrorActionPreference = $previousErrorAction
  if ($missingExit -ne 64 -or ($missing -join "`n") -notmatch 'PREFILTER ERROR') {
    throw 'Missing prefilter command was not reported as a configuration error.'
  }
  $missingWrapper = Join-Path $temp 'heavy-run.cmd'
  Copy-Item $cmdLauncher $missingWrapper
  $missingPs1 = Join-Path $temp 'heavy-run.ps1'
  if (Test-Path $missingPs1) { Remove-Item $missingPs1 -Force }
  $previousErrorAction = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $missingCompanion = & cmd.exe /d /c "`"$missingWrapper`" --prefilter `"npm --version`" `"npm --version`" `"npm --version`"" 2>&1
  $missingCompanionExit = $LASTEXITCODE
  $ErrorActionPreference = $previousErrorAction
  if ($missingCompanionExit -ne 64 -or ($missingCompanion -join "`n") -notmatch 'heavy-run.ps1 is missing') {
    throw 'Missing PowerShell companion was not classified as configuration.'
  }
  $previousErrorAction = $ErrorActionPreference
  $ErrorActionPreference = 'Continue'
  $failedCheck = & cmd.exe /d /c "`"$cmdLauncher`" --prefilter `"npm __vibe_invalid_command__`" `"npm --version`" `"npm --version`"" 2>&1
  $failedExit = $LASTEXITCODE
  $ErrorActionPreference = $previousErrorAction
  if ($failedExit -eq 0 -or $failedExit -eq 64 -or ($failedCheck -join "`n") -notmatch 'PREFILTER lint FAIL') {
    throw 'Actual check failure was not preserved separately from configuration errors.'
  }
  $exitTwo = Join-Path $PSScriptRoot 'vibe-exit-two.ps1'
  try {
    'exit 2' | Set-Content $exitTwo
    $exitTwoResult = & $script --prefilter 'scripts/vibe-exit-two.ps1' 'npm --version' 'npm --version' 2>&1
    $exitTwoCode = $LASTEXITCODE
    if ($exitTwoCode -ne 2 -or ($exitTwoResult -join "`n") -notmatch 'PREFILTER lint FAIL') {
      throw 'Native/configured exit code 2 was not preserved as an actual check failure.'
    }
  } finally {
    Remove-Item -LiteralPath $exitTwo -Force -ErrorAction SilentlyContinue
  }

  foreach ($blockedCommand in @(
    'sh -c whoami',
    'scripts/../README.md',
    'scripts/no-such-check.ps1',
    'scripts/.vibe-prefilter-junction/check.ps1'
  )) {
    & $script --prefilter $blockedCommand 'npm --version' 'npm --version'
    if ($LASTEXITCODE -ne 64) { throw "Unsafe command was not blocked: $blockedCommand" }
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
  Set-ExecutionPolicy -Scope Process $oldPolicy -Force -ErrorAction SilentlyContinue
  $env:VIBE_HEAVY_LOCK_DIR = $oldLockDir
  try {
    if (Test-Path $junction) { Remove-Item -LiteralPath $junction -Force -Recurse -ErrorAction Stop }
  } catch {
    [IO.Directory]::Delete($junction)
  }
  Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
