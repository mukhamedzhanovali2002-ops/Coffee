#!/usr/bin/env bash
# Учебная «авария»: удаление тестовой таблицы (данные можно вернуть из бэкапа)
#
# Использование:
#   ./scripts/postgres15/simulate-disaster.sh
set -euo pipefail

CONTAINER="${CONTAINER:-postgres-backup-lab}"
DB="${DB:-labbackup}"
PGUSER="${PGUSER:-postgres}"

if ! docker ps --format '{{.Names}}' | grep -qx "$CONTAINER"; then
  echo "Контейнер не запущен: $CONTAINER" >&2
  exit 1
fi

echo "[!] Удаляю таблицу lab_backup_check в $CONTAINER/$DB"
docker exec -e PGUSER="$PGUSER" "$CONTAINER" \
  psql -U "$PGUSER" -d "$DB" -v ON_ERROR_STOP=1 -c "DROP TABLE IF EXISTS lab_backup_check CASCADE;"

echo "[+] Симуляция аварии выполнена. Проверь: ./scripts/postgres15/integrity-check.sh (должна быть ошибка)."
