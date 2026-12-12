$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$frontend = Join-Path $root 'frontend'
Set-Location $frontend

Write-Host "Running flutter build apk --release ..." -ForegroundColor Cyan
flutter build apk --release
if ($LASTEXITCODE -ne 0) {
  Write-Host "`nAPK build failed." -ForegroundColor Red
  Write-Host "If the Android SDK is missing parts (platforms, build-tools, licenses), run: flutter doctor -v" -ForegroundColor Yellow
  Write-Host "See docs/ANDROID.md for exact fix steps." -ForegroundColor Yellow
  exit $LASTEXITCODE
}

$apk = Join-Path $frontend 'build\app\outputs\flutter-apk\app-release.apk'
if (Test-Path $apk) {
  Write-Host "`nAPK built successfully:" -ForegroundColor Green
  Write-Host $apk
} else {
  Write-Host "`nBuild reported success but APK file was not found at expected path:" -ForegroundColor Yellow
  Write-Host "build\app\outputs\flutter-apk\app-release.apk"
}
