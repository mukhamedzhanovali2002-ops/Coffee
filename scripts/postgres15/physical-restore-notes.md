# Запуск второго инстанса из pg_basebackup (учебно)

После `./scripts/postgres15/physical-basebackup.sh` на хосте появится каталог, например:

`backups/pg15-basebackup/20260330_120000/data/`

**Вариант A — отдельный контейнер на порту 5435**

```bash
DATA="$(ls -d backups/pg15-basebackup/*/data | tail -1)"
docker run -d --name postgres-restored -p 5435:5432 \
  -e POSTGRES_PASSWORD=postgres \
  -v "$PWD/$DATA:/var/lib/postgresql/data:ro" \
  postgres:15-alpine
```

Часто нужен **запись** в data (recovery), поэтому убери `:ro` или копируй каталог. Для чистого «клонирования» после завершённого бэкапа иногда требуется удалить `postmaster.pid`, если он попал в снимок.

**Вариант B** — следовать официальной главе *Continuous Archiving and Point-in-Time Recovery* и подставить `restore_command` для каталога с WAL.

На защите достаточно показать: наличие каталога `data/`, размер, список файлов WAL в архиве (`docker exec postgres-backup-lab ls /wal_archive | tail`).
