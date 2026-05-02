#!/usr/bin/env bash
# Физический бэкап: pg_basebackup (PostgreSQL 15, Docker)
# Требуется контейнер postgres-backup-lab с пользователем replicator.
#
# Использование:
#   ./scripts/postgres15/physical-basebackup.sh
#
# Результат: backups/pg15-basebackup/<timestamp>/ (формат tar: -Ft при желании смени внутри)
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
CONTAINER="${CONTAINER:-postgres-backup-lab}"
STAMP="$(date +%Y%m%d_%H%M%S)"
OUT="${BACKUP_ROOT:-$PROJECT_ROOT/backups/pg15-basebackup}/$STAMP"
REPL_USER="${REPL_USER:-replicator}"
REPL_PASS="${REPL_PASS:-replicator_pass}"

mkdir -p "$OUT"

if ! docker ps --format '{{.Names}}' | grep -qx "$CONTAINER"; then
  echo "Запусти лабораторный Postgres: docker compose -f docker-compose.backup-lab.yml up -d" >&2
  exit 1
fi

NET="$(docker inspect -f '{{range $k,$v := .NetworkSettings.Networks}}{{$k}}{{end}}' "$CONTAINER" | head -1)"
if [[ -z "$NET" ]]; then
  echo "Не удалось определить сеть контейнера $CONTAINER" >&2
  exit 1
fi

echo "[*] Сеть: $NET | бэкап в $OUT"

docker run --rm \
  --network "$NET" \
  -e PGPASSWORD="$REPL_PASS" \
  -v "$OUT:/backup" \
  postgres:15-alpine \
  pg_basebackup \
    -h "$CONTAINER" \
    -p 5432 \
    -U "$REPL_USER" \
    -D /backup/data \
    -Fp \
    -X stream \
    -P

echo "[+] pg_basebackup завершён: $OUT/data"
