#!/bin/sh
set -e
# Учебный стенд: разрешить подключение replicator для pg_basebackup
echo "host replication replicator 0.0.0.0/0 scram-sha-256" >> "$PGDATA/pg_hba.conf"
