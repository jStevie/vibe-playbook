@echo off
setlocal
if not exist "%~dp0heavy-run.ps1" (
  echo PREFILTER CONFIGURATION: heavy-run.ps1 is missing.
  exit /b 64
)
powershell.exe -NoLogo -NoProfile -NonInteractive -ExecutionPolicy Bypass -File "%~dp0heavy-run.ps1" %*
exit /b %errorlevel%
