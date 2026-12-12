# ParaBloom - restore a logical PostgreSQL backup (custom format).
# Stop the backend first: open connections block --clean.
param(
    [Parameter(Mandatory = $true)][string]$InFile,
    [string]$Container = "parabloom-postgres"
)

$ErrorActionPreference = "Stop"
if (-not (Test-Path $InFile)) { throw "Backup file not found: $InFile" }

$dbUser = if ($env:POSTGRES_USER) { $env:POSTGRES_USER } else { "parabloom" }
$dbName = if ($env:POSTGRES_DB) { $env:POSTGRES_DB } else { "parabloom_db" }

Write-Host "Restoring $InFile into $dbName..."
docker cp $InFile "${Container}:/tmp/parabloom-restore.dump"
docker exec $Container pg_restore -U $dbUser -d $dbName --clean --if-exists --no-owner /tmp/parabloom-restore.dump
docker exec $Container rm -f /tmp/parabloom-restore.dump

Write-Host "Restore finished."
