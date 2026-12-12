# ParaBloom - logical PostgreSQL backup (custom format, UTF-8 safe).
param(
    [string]$OutFile = "parabloom_$(Get-Date -Format 'yyyyMMdd_HHmmss').dump",
    [string]$Container = "parabloom-postgres"
)

$ErrorActionPreference = "Stop"
$dbUser = if ($env:POSTGRES_USER) { $env:POSTGRES_USER } else { "parabloom" }
$dbName = if ($env:POSTGRES_DB) { $env:POSTGRES_DB } else { "parabloom_db" }

Write-Host "Dumping $dbName from container $Container..."
docker exec $Container pg_dump -U $dbUser -d $dbName -Fc -f /tmp/parabloom-backup.dump
docker cp "${Container}:/tmp/parabloom-backup.dump" $OutFile
docker exec $Container rm -f /tmp/parabloom-backup.dump

Write-Host "Backup written to $OutFile"
