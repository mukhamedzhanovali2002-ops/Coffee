-- Пользователь для pg_basebackup (физический бэкап). Пароль: replicator_pass
CREATE USER replicator WITH REPLICATION ENCRYPTED PASSWORD 'replicator_pass';
