param(
  [string]$Profile = ''
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$backend = Join-Path $root 'backend'
Set-Location $backend

# Safe local defaults (override by exporting env vars before running).
if (-not $env:DB_URL) { $env:DB_URL = 'jdbc:postgresql://localhost:5432/parabloom_db' }
if (-not $env:DB_USER) { $env:DB_USER = 'postgres' }
if (-not $env:DB_PASSWORD) { $env:DB_PASSWORD = 'parabloom' }
if (-not $env:ADMIN_EMAIL) { $env:ADMIN_EMAIL = 'admin@parabloom.com' }
if (-not $env:ADMIN_PASSWORD) { $env:ADMIN_PASSWORD = 'Admin123!' }
if (-not $env:JWT_SECRET) { $env:JWT_SECRET = 'dev-only-change-me-please-use-32-chars' }
if (-not $env:DEMO_DATA) { $env:DEMO_DATA = 'true' }
if (-not $env:MAIL_HOST) { $env:MAIL_HOST = 'localhost' }
if (-not $env:MAIL_PORT) { $env:MAIL_PORT = '1025' }

Write-Host "Starting ParaBloom backend..." -ForegroundColor Cyan
Write-Host "  DB_URL=$env:DB_URL"
Write-Host "  DB_USER=$env:DB_USER"
Write-Host "  ADMIN_EMAIL=$env:ADMIN_EMAIL"
Write-Host "  DEMO_DATA=$env:DEMO_DATA"
Write-Host "  MAIL_HOST=$env:MAIL_HOST:$env:MAIL_PORT"
Write-Host "  (passwords/secrets are read from env; defaults are local-dev only)" -ForegroundColor DarkGray

& .\mvnw.cmd spring-boot:run
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
