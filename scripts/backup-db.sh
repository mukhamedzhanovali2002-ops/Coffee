#!/bin/bash
# Автоматическое резервное копирование PostgreSQL для CoffeeHouse
# Использование:
#   ./scripts/backup-db.sh
#   или через cron: 0 3 * * * /path/to/project/scripts/backup-db.sh >> /var/log/coffeehouse-backup.log 2>&1
#
# Переменные (можно задать в окружении или здесь):
#   BACKUP_DIR     — каталог для дампов (по умолчанию ./backups)
#   RETENTION_DAYS — хранить последние N дней (по умолчанию 7)
#   CONTAINER     — имя контейнера postgres (coffeehouse-db)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
BACKUP_DIR="${BACKUP_DIR:-$PROJECT_ROOT/backups}"
RETENTION_DAYS="${RETENTION_DAYS:-7}"
CONTAINER="${CONTAINER:-coffeehouse-db}"
DATE="$(date +%Y%m%d_%H%M%S)"
DUMP_FILE="$BACKUP_DIR/coffeehouse_$DATE.sql.gz"

mkdir -p "$BACKUP_DIR"

echo "[$(date -Iseconds)] Starting backup to $DUMP_FILE"

if docker ps --format '{{.Names}}' | grep -q "^${CONTAINER}$"; then
  docker exec "$CONTAINER" pg_dump -U postgres -d coffeehouse --no-owner --no-acl | gzip > "$DUMP_FILE"
  echo "[$(date -Iseconds)] Backup completed: $DUMP_FILE"
else
  echo "[$(date -Iseconds)] Container $CONTAINER not running. Skip backup." >&2
  exit 1
fi

# Удалить старые бэкапы
find "$BACKUP_DIR" -name 'coffeehouse_*.sql.gz' -mtime +$RETENTION_DAYS -delete
echo "[$(date -Iseconds)] Old backups older than $RETENTION_DAYS days removed."
