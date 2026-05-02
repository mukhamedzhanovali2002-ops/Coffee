#!/usr/bin/env bash
# Проверка целостности (пример: счётчик строк в учебной таблице)
#
# Использование:
#   ./scripts/postgres15/integrity-check.sh
# TABLE=lab_backup_check CONTAINER=coffeehouse-db DB=coffeehouse ./scripts/postgres15/integrity-check.sh
set -euo pipefail

CONTAINER="${CONTAINER:-postgres-backup-lab}"
DB="${DB:-labbackup}"
PGUSER="${PGUSER:-postgres}"
TABLE="${TABLE:-lab_backup_check}"

if ! docker ps --format '{{.Names}}' | grep -qx "$CONTAINER"; then
  echo "Контейнер не запущен: $CONTAINER" >&2
  exit 1
fi

docker exec -e PGUSER="$PGUSER" "$CONTAINER" \
  psql -U "$PGUSER" -d "$DB" -v ON_ERROR_STOP=1 -c "
SELECT '$TABLE' AS tbl, count(*) AS row_count FROM $TABLE;
SELECT md5(string_agg(note, '|' ORDER BY id)) AS checksum_notes FROM $TABLE;
"
