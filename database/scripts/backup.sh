#!/usr/bin/env bash
# ParaBloom - logical PostgreSQL backup (custom format).
set -euo pipefail
OUT_FILE="${1:-parabloom_$(date +%Y%m%d_%H%M%S).dump}"
CONTAINER="${CONTAINER:-parabloom-postgres}"
DB_USER="${POSTGRES_USER:-parabloom}"
DB_NAME="${POSTGRES_DB:-parabloom_db}"

docker exec "$CONTAINER" pg_dump -U "$DB_USER" -d "$DB_NAME" -Fc -f /tmp/parabloom-backup.dump
docker cp "$CONTAINER:/tmp/parabloom-backup.dump" "$OUT_FILE"
docker exec "$CONTAINER" rm -f /tmp/parabloom-backup.dump
echo "Backup written to $OUT_FILE"
