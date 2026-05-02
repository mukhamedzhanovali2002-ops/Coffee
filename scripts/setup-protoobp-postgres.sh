#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./scripts/setup-protoobp-postgres.sh <container_name> [db_name] [protoobp_password] [admin_user]
# Example:
#   ./scripts/setup-protoobp-postgres.sh coffeehouse-db coffeehouse 'strong-password'
#   ./scripts/setup-protoobp-postgres.sh zabbix-db zabbix 'strong-password' zabbix

CONTAINER_NAME="${1:-coffeehouse-db}"
DB_NAME="${2:-coffeehouse}"
PROTOOBP_PASSWORD="${3:-${PROTOOBP_POSTGRES_PASSWORD:-protoobp}}"
ADMIN_USER="${4:-postgres}"

echo "Configuring ProtoOBP PostgreSQL user in container: ${CONTAINER_NAME}"

ROLE_EXISTS="$(docker exec "${CONTAINER_NAME}" psql -U "${ADMIN_USER}" -d "${DB_NAME}" -tAc "SELECT 1 FROM pg_roles WHERE rolname='protoobp'")"

if [[ "${ROLE_EXISTS}" == "1" ]]; then
  docker exec "${CONTAINER_NAME}" psql -U "${ADMIN_USER}" -d "${DB_NAME}" -v ON_ERROR_STOP=1 \
    -c "ALTER USER protoobp WITH PASSWORD '${PROTOOBP_PASSWORD}';"
else
  docker exec "${CONTAINER_NAME}" psql -U "${ADMIN_USER}" -d "${DB_NAME}" -v ON_ERROR_STOP=1 \
    -c "CREATE USER protoobp WITH PASSWORD '${PROTOOBP_PASSWORD}';"
fi

docker exec "${CONTAINER_NAME}" psql -U "${ADMIN_USER}" -d "${DB_NAME}" -v ON_ERROR_STOP=1 \
  -c "GRANT pg_monitor TO protoobp;"
docker exec "${CONTAINER_NAME}" psql -U "${ADMIN_USER}" -d "${DB_NAME}" -v ON_ERROR_STOP=1 \
  -c "GRANT SELECT ON pg_stat_database TO protoobp;"

echo "Done. User protoobp is ready."
