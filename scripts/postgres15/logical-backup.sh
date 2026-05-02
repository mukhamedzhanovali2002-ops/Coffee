#!/usr/bin/env bash
# Логический бэкап PostgreSQL 15 (Docker): plain SQL, custom (-Fc), directory (-Fd)
#
# Использование:
#   ./scripts/postgres15/logical-backup.sh
#   CONTAINER=coffeehouse-db DB=coffeehouse ./scripts/postgres15/logical-backup.sh
#
# По умолчанию — лабораторный контейнер postgres-backup-lab и БД labbackup.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
CONTAINER="${CONTAINER:-postgres-backup-lab}"
DB="${DB:-labbackup}"
PGUSER="${PGUSER:-postgres}"
STAMP="$(date +%Y%m%d_%H%M%S)"
OUT_ROOT="${BACKUP_ROOT:-$PROJECT_ROOT/backups/pg15-logical}"
OUT="$OUT_ROOT/$STAMP"

mkdir -p "$OUT/plain" "$OUT/custom" "$OUT/directory"

if ! docker ps --format '{{.Names}}' | grep -qx "$CONTAINER"; then
  echo "Контейнер не запущен: $CONTAINER" >&2
  echo "Подними: docker compose -f docker-compose.backup-lab.yml up -d" >&2
  echo "или укажи coffeehouse-db и DB=coffeehouse для основного стека." >&2
  exit 1
fi

echo "[*] Plain SQL (-F p) -> $OUT/plain/dump.sql"
docker exec -e PGUSER="$PGUSER" "$CONTAINER" \
  pg_dump -U "$PGUSER" -d "$DB" -F p --no-owner --no-acl \
  > "$OUT/plain/dump.sql"

echo "[*] Custom (-F c) -> $OUT/custom/dump.dump"
docker exec -e PGUSER="$PGUSER" "$CONTAINER" \
  pg_dump -U "$PGUSER" -d "$DB" -F c --no-owner --no-acl \
  > "$OUT/custom/dump.dump"

echo "[*] Directory (-F d) -> $OUT/directory/dump_d/"
docker exec -e PGUSER="$PGUSER" "$CONTAINER" sh -c "rm -rf /tmp/dump_d && mkdir -p /tmp/dump_d && pg_dump -U $PGUSER -d $DB -F d --no-owner --no-acl -f /tmp/dump_d"
docker cp "$CONTAINER:/tmp/dump_d" "$OUT/directory/dump_d"

echo "[+] Готово: $OUT"
ls -la "$OUT/plain" "$OUT/custom" "$OUT/directory/dump_d" | head -30
