$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$backend = Join-Path $root 'backend'
$frontend = Join-Path $root 'frontend'

function Step($name, [scriptblock]$block) {
  Write-Host "`n=== $name ===" -ForegroundColor Cyan
  & $block
  if ($LASTEXITCODE -ne 0) {
    Write-Host "FAILED: $name" -ForegroundColor Red
    exit 1
  }
  Write-Host "PASSED: $name" -ForegroundColor Green
}

Write-Host "ParaBloom check-all (Windows PowerShell)" -ForegroundColor Yellow

Step 'Backend: mvnw clean test' { Set-Location $backend; & .\mvnw.cmd -q clean test }
Step 'Frontend: flutter analyze' { Set-Location $frontend; flutter analyze }
Step 'Frontend: flutter test' { Set-Location $frontend; flutter test }
Step 'Frontend: flutter build web' { Set-Location $frontend; flutter build web --release }

Write-Host "`nAll checks passed." -ForegroundColor Green
exit 0
