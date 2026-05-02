# PostgreSQL 15: бэкап и восстановление (Docker)

Стенд для лабораторной: логический дамп (`pg_dump`), физический (`pg_basebackup`), архив WAL (основа для PITR).

## 1. Лабораторный контейнер (отдельный от `coffeehouse-db`)

```bash
cd "/path/to/Coffee.WEB 1"
docker compose -f docker-compose.backup-lab.yml up -d
docker compose -f docker-compose.backup-lab.yml ps
```

- **Порт:** `5434` → внутри `5432`
- **БД:** `labbackup`, пользователь **`postgres` / `postgres`**
- **Репликация:** `replicator` / `replicator_pass`
- **WAL-архив:** том `wal_archive_lab` → `/wal_archive` в контейнере

Первый запуск выполняет скрипты из `docker/postgres-backup-lab/init/`.  
**Сброс лабы с нуля:** `docker compose -f docker-compose.backup-lab.yml down -v`

## 2. Логический бэкап (plain, custom, directory)

```bash
chmod +x scripts/postgres15/*.sh
./scripts/postgres15/logical-backup.sh
```

Результат: `backups/pg15-logical/<дата>/` — подкаталоги `plain/`, `custom/`, `directory/dump_d/`.

### Восстановление после «аварии»

```bash
./scripts/postgres15/simulate-disaster.sh
./scripts/postgres15/integrity-check.sh   # ожидаемо упадёт — таблицы нет
./scripts/postgres15/logical-restore.sh plain  backups/pg15-logical/ВРЕМЯ/plain/dump.sql
./scripts/postgres15/integrity-check.sh
```

Аналогично для `custom` и `directory` (укажи путь к `dump.dump` или каталогу `dump_d`).

### Основной проект `coffeehouse` (контейнер `coffeehouse-db`)

```bash
CONTAINER=coffeehouse-db DB=coffeehouse ./scripts/postgres15/logical-backup.sh
```

## 3. Физический бэкап (`pg_basebackup`)

```bash
./scripts/postgres15/physical-basebackup.sh
```

Каталог: `backups/pg15-basebackup/<дата>/data/` — готовый **data directory** кластера.

Запуск **копии** кластера на другом порту (учебно): см. комментарии в `physical-restore-notes.md` (ниже) или методичку.

## 4. PITR (Point-in-Time Recovery)

В стенде уже включены `archive_mode` и `archive_command` (копирование WAL в `/wal_archive`).

Краткий алгоритм для отчёта:

1. Сделай `pg_basebackup` (см. выше).
2. Зафиксируй время и выполни ещё изменения в БД (например `INSERT`).
3. Смоделируй сбой (обрыв, порча данных).
4. Разверни новый экземпляр из **бэкапа + архив WAL** с `restore_command`, укажи **целевое время** (`recovery_target_time` в `postgresql.conf` или через `recovery.signal` + параметры — см. [документацию PostgreSQL 15](https://www.postgresql.org/docs/15/continuous-archiving.html)).

Полная автоматизация PITR в одном скрипте сильно зависит от ОС и путей; для защиты достаточно скринов конфигов, списка файлов в архиве WAL и пошагового описания.

## 5. Проверка целостности

```bash
./scripts/postgres15/integrity-check.sh
```

Считает строки в `lab_backup_check` и простой `checksum` по полю `note`.

## Файлы

| Файл | Назначение |
|------|------------|
| `logical-backup.sh` | `pg_dump` в трёх форматах |
| `logical-restore.sh` | `psql` / `pg_restore` |
| `physical-basebackup.sh` | `pg_basebackup` через временный контейнер |
| `simulate-disaster.sh` | `DROP TABLE lab_backup_check` |
| `integrity-check.sh` | контрольный запрос |
