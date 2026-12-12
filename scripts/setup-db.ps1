param(
  [string]$DbName = $(if ($env:POSTGRES_DB) { $env:POSTGRES_DB } else { 'parabloom_db' }),
  [string]$DbUser = $(if ($env:DB_USER) { $env:DB_USER } else { 'postgres' }),
  [string]$DbHost = $(if ($env:DB_HOST) { $env:DB_HOST } else { 'localhost' }),
  [int]$DbPort = $(if ($env:DB_PORT) { [int]$env:DB_PORT } else { 5432 })
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

$psql = Get-Command psql -ErrorAction SilentlyContinue
if (-not $psql) {
  Write-Host "ERROR: 'psql' was not found on PATH." -ForegroundColor Red
  Write-Host "Install PostgreSQL 17 (or add its bin folder to PATH), then re-run this script." -ForegroundColor Yellow
  Write-Host "Typical location: C:\Program Files\PostgreSQL\17\bin" -ForegroundColor Yellow
  Write-Host "Alternative: start PostgreSQL with Docker using 'docker compose up -d' from the database/ folder." -ForegroundColor Yellow
  exit 1
}

Write-Host "Using psql: $($psql.Source)" -ForegroundColor Cyan
Write-Host "Checking database '$DbName' on ${DbHost}:$DbPort as '$DbUser'..." -ForegroundColor Cyan

if ($env:DB_PASSWORD) {
  $env:PGPASSWORD = $env:DB_PASSWORD
}

$exists = & psql -h $DbHost -p $DbPort -U $DbUser -d postgres -tAc "SELECT 1 FROM pg_database WHERE datname='$DbName'" 2>&1
if ($LASTEXITCODE -ne 0) {
  Write-Host "ERROR: Could not connect to PostgreSQL." -ForegroundColor Red
  Write-Host $exists
  Write-Host "Check that PostgreSQL is running and that DB_USER/DB_PASSWORD are correct." -ForegroundColor Yellow
  exit 1
}

if ($exists -match '1') {
  Write-Host "Database '$DbName' already exists. Nothing to do." -ForegroundColor Green
  exit 0
}

Write-Host "Creating database '$DbName'..." -ForegroundColor Cyan
& psql -h $DbHost -p $DbPort -U $DbUser -d postgres -c "CREATE DATABASE \"$DbName\""
if ($LASTEXITCODE -ne 0) {
  Write-Host "ERROR: Database creation failed." -ForegroundColor Red
  exit 1
}

Write-Host "Database '$DbName' created." -ForegroundColor Green
Write-Host "Next: run .\scripts\start-backend.ps1 (Flyway applies migrations on startup)." -ForegroundColor Cyan
