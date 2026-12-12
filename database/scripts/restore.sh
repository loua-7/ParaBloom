#!/usr/bin/env bash
# ParaBloom - restore a logical PostgreSQL backup (custom format).
set -euo pipefail
IN_FILE="${1:?usage: restore.sh <backup.dump>}"
CONTAINER="${CONTAINER:-parabloom-postgres}"
DB_USER="${POSTGRES_USER:-parabloom}"
DB_NAME="${POSTGRES_DB:-parabloom_db}"

[ -f "$IN_FILE" ] || { echo "Backup not found: $IN_FILE" >&2; exit 1; }
docker cp "$IN_FILE" "$CONTAINER:/tmp/parabloom-restore.dump"
docker exec "$CONTAINER" pg_restore -U "$DB_USER" -d "$DB_NAME" --clean --if-exists --no-owner /tmp/parabloom-restore.dump
docker exec "$CONTAINER" rm -f /tmp/parabloom-restore.dump
echo "Restore finished."
