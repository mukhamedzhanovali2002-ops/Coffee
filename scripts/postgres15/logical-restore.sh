#!/usr/bin/env bash
# Восстановление из логического бэкапа (plain / custom / directory)
#
# Использование:
#   ./scripts/postgres15/logical-restore.sh plain /path/to/dump.sql
#   ./scripts/postgres15/logical-restore.sh custom /path/to/dump.dump
#   ./scripts/postgres15/logical-restore.sh directory /path/to/dump_d
#
# Переменные: CONTAINER, DB, PGUSER (как в logical-backup.sh)
set -euo pipefail

MODE="${1:?Укажи режим: plain | custom | directory}"
FILE="${2:?Укажи путь к файлу или каталогу}"

CONTAINER="${CONTAINER:-postgres-backup-lab}"
DB="${DB:-labbackup}"
PGUSER="${PGUSER:-postgres}"

if ! docker ps --format '{{.Names}}' | grep -qx "$CONTAINER"; then
  echo "Контейнер не запущен: $CONTAINER" >&2
  exit 1
fi

case "$MODE" in
  plain)
    if [[ ! -f "$FILE" ]]; then
      echo "Файл не найден: $FILE" >&2
      exit 1
    fi
    echo "[*] Восстановление plain SQL в $CONTAINER / $DB"
    docker exec -i -e PGUSER="$PGUSER" "$CONTAINER" \
      psql -U "$PGUSER" -d "$DB" -v ON_ERROR_STOP=1 < "$FILE"
    ;;
  custom)
    if [[ ! -f "$FILE" ]]; then
      echo "Файл не найден: $FILE" >&2
      exit 1
    fi
    docker cp "$FILE" "$CONTAINER:/tmp/restore.dump"
    echo "[*] Восстановление custom (pg_restore --clean --if-exists)"
    docker exec -e PGUSER="$PGUSER" "$CONTAINER" \
      pg_restore -U "$PGUSER" -d "$DB" --clean --if-exists --no-owner --no-acl \
      /tmp/restore.dump
    docker exec "$CONTAINER" rm -f /tmp/restore.dump
    ;;
  directory)
    if [[ ! -d "$FILE" ]]; then
      echo "Каталог не найден: $FILE" >&2
      exit 1
    fi
    docker exec "$CONTAINER" rm -rf /tmp/restore_d
    docker cp "$FILE" "$CONTAINER:/tmp/restore_d"
    echo "[*] Восстановление directory format"
    docker exec -e PGUSER="$PGUSER" "$CONTAINER" \
      pg_restore -U "$PGUSER" -d "$DB" --clean --if-exists --no-owner --no-acl \
      /tmp/restore_d
    docker exec "$CONTAINER" rm -rf /tmp/restore_d
    ;;
  *)
    echo "Режим должен быть: plain | custom | directory" >&2
    exit 1
    ;;
esac

echo "[+] Восстановление завершено."
