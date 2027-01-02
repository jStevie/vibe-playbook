$ErrorActionPreference = 'Stop'
$repoRoot = (git rev-parse --show-toplevel 2>$null)
if ($LASTEXITCODE -ne 0 -or [string]::IsNullOrWhiteSpace($repoRoot)) {
  throw 'Must be run inside the vibe-playbook Git repository.'
}
Push-Location $repoRoot
try {
  $branch = (git branch --show-current).Trim()
  $sh = Get-Command sh -ErrorAction SilentlyContinue
  if (-not $sh) {
    $gitBashSh = 'C:\Program Files\Git\bin\sh.exe'
    if (Test-Path $gitBashSh) { $sh = $gitBashSh }
  }
  if ($branch -eq 'vibe') {
    if ($sh) {
      & $sh scripts/sync-copilot-mirror.sh --check
      if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
      & $sh scripts/verify-recovery.sh
      if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    } else {
      Write-Output 'UNVERIFIED: sh unavailable for Copilot mirror and recovery checks.'
    }
  }

  & "$PSScriptRoot\verify-review-state.ps1"
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
  & "$PSScriptRoot\verify-heavy-prefilter.ps1"
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

  foreach ($doc in @('templates/AGENTS.md', 'bootstrap/AGENTS.md')) {
    $lines = (Get-Content $doc).Count
    if ($lines -ge 80) {
      throw "FAIL: $doc has $lines lines (must be < 80)."
    }
  }

  Write-Output 'All Windows playbook checks passed.'
} finally {
  Pop-Location
}
