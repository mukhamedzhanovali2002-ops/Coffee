# Лабораторная работа: шифрование в PostgreSQL

Цель: закрепить виды шифрования в СУБД, функции **pgcrypto**, защиту канала (**SSL/TLS**).

> Учебное пособие [1, с. 222–227] — повтори теорию отдельно. Ниже — **практика**, совместимая с PostgreSQL 15 и проектом CoffeeHouse.

## Предположения

- PostgreSQL запущен (в проекте: контейнер `coffeehouse-db`, порт **5433** → 5432 внутри контейнера).
- Учебная БД: `coffeehouse`, таблица **`users`** (колонка пароля в Prisma: **`passwordHash`**; в PostgreSQL имя может быть `passwordHash` или в кавычках `"passwordHash"`).
- Клиент: `psql` или **pgAdmin** → Query Tool.

Проверка имени колонок:

```sql
\d "users"
-- или
SELECT column_name FROM information_schema.columns
WHERE table_schema='public' AND table_name='users';
```

В скрипте `lab_encrypt.sql` колонка указана как **`"passwordHash"`** (Prisma в PostgreSQL часто сохраняет camelCase в кавычках). Если `\d "users"` показывает другое имя — поправь SQL.

---

## 1. Запуск сервера PostgreSQL

**Вариант A (Docker из этого репозитория):**

```bash
cd "/путь/к/папке/Coffee.WEB 1"
docker compose up -d postgres
docker ps --filter name=coffeehouse-db
```

**Подключение с хоста:**

```bash
psql "postgresql://postgres:postgres@127.0.0.1:5433/coffeehouse"
```

---

## 2. Подключить расширение pgcrypto

```sql
CREATE EXTENSION IF NOT EXISTS pgcrypto;
```

Проверка:

```sql
SELECT extname, extversion FROM pg_extension WHERE extname='pgcrypto';
```

---

## 3. Симметричное шифрование (AES через PGP-симметрию)

Функции: `pgp_sym_encrypt`, `pgp_sym_decrypt` (удобно для текста).

Добавим колонку под зашифрованный пароль (учебный сценарий; в бою пароли **хэшируют**, а не шифруют обратимо):

```sql
ALTER TABLE "users"
  ADD COLUMN IF NOT EXISTS password_sym bytea;

-- Ключ симметричного шифрования (в учебнике часто хранят в переменной сессии / KMS).
-- НИКОГДА не коммить ключ в git.
-- В pgAdmin замени текст ключа на свой (длинная случайная строка).
-- В psql можно: \set sym_key '...' и использовать :'sym_key'
UPDATE "users"
SET password_sym = pgp_sym_encrypt(
  "passwordHash"::text,
  'СмениМеня_ДлинныйСекрет_32+символа',
  'compress-algo=1, cipher-algo=aes256'
)
WHERE password_sym IS NULL;

SELECT id, email, "passwordHash",
       encode(password_sym, 'hex') AS password_sym_hex_prefix
FROM "users"
LIMIT 5;
```

Дешифрование и сравнение «подлинности» (совпадение с исходным значением в таблице):

```sql
SELECT id, email,
       "passwordHash" = pgp_sym_decrypt(password_sym, 'СмениМеня_ДлинныйСекрет_32+символа')::text AS passwords_match
FROM "users";
```

Ожидается `true` для всех строк, где `password_sym` заполнен тем же ключом.

---

## 4. «Сервисные функции» и генерация материала ключей

В PostgreSQL:

```sql
-- случайные байты (симметричный ключ / соль)
SELECT encode(gen_random_bytes(32), 'hex') AS random_256_bit_key;

-- криптографический хэш (часто используют вместе с солью)
SELECT encode(digest('secret', 'sha256'), 'hex');
```

**Асимметричная пара OpenPGP** расширением pgcrypto **полностью с нуля внутри SQL обычно не генерируют**. В лабораториях под «сервис» принимают **GnuPG** или **OpenSSL** на стороне ОС. Ниже — GnuPG (наиболее совместимо с `pgp_pub_encrypt` / **`pgp_pub_decrypt`** — в PostgreSQL дешифрование именно этой функцией, не `pgp_priv_decrypt`).

В терминале (macOS/Linux; один раз):

```bash
export GNUPGHOME="$(mktemp -d)"
chmod 700 "$GNUPGHOME"
gpg --batch --pinentry-mode loopback \
  --passphrase 'lab-strong-passphrase' \
  --quick-generate-key "Coffee Lab <coffee-lab@local>" rsa4096 default 2y
gpg --armor --export "coffee-lab@local" > /tmp/lab-pub.asc
gpg --armor --export-secret-key "coffee-lab@local" > /tmp/lab-sec.asc
```

Открой `/tmp/lab-pub.asc` и `/tmp/lab-sec.asc` — их содержимое вставишь в SQL ниже.

---

## 5. Асимметричное шифрование (PGP)

Добавим колонку и зашифруем, например, `email` (чтобы не ломать хэш пароля двумя схемами сразу):

```sql
ALTER TABLE "users"
  ADD COLUMN IF NOT EXISTS email_pub bytea;
```

Выполни в `psql`, подставив **весь** публичный ключ в доллар-кавычки:

```sql
UPDATE "users"
SET email_pub = pgp_pub_encrypt(
  convert_to(email, 'UTF8'),
  dearmor($pub$
-----BEGIN PGP PUBLIC KEY BLOCK-----
... вставь содержимое lab-pub.asc ...
-----END PGP PUBLIC KEY BLOCK-----
$pub$)
WHERE email_pub IS NULL;
```

Просмотр (видно только то, что ciphertext бинарный / hex):

```sql
SELECT id, email, encode(email_pub, 'hex') AS email_pub_hex_prefix
FROM "users"
LIMIT 3;
```

Дешифрование на стороне БД (нужен **секретный** ключ и пароль от него):

```sql
SELECT id,
       pgp_pub_decrypt(
         email_pub,
         dearmor($sec$
-----BEGIN PGP PRIVATE KEY BLOCK-----
... вставь содержимое lab-sec.asc ...
-----END PGP PRIVATE KEY BLOCK-----
$sec$),
         'lab-strong-passphrase'
       ) AS email_decrypted
FROM "users"
LIMIT 5;
```

---

## 6. Симметричное шифрование именно «паролей» и проверка

Если в задании требуется именно колонка паролей:

1. Используй блок из раздела 3 (`password_sym` + `pgp_sym_encrypt`/`pgp_sym_decrypt`).
2. «Подлинность» в учебном смысле: расшифрованное значение совпадает с `"passwordHash"` **или** с введённой строкой:

```sql
-- введи тестовую строку, которая совпадает с passwordHash одного пользователя
SELECT id,
       (pgp_sym_decrypt(password_sym, 'СмениМеня_ДлинныйСекрет_32+символа')::text = 'ожидаемое_значение') AS check_plain;
```

Если в `"passwordHash"` у тебя **bcrypt/argon** (не «голый пароль»), сравнивай с тем, что реально хранится в колонке (это нормально для демонстрации «шифрование на уровне данных»).

---

## 7. Защита соединения (SSL/TLS)

Минимальный учебный план:

1. Сгенерировать самоподписанный сертификат для сервера.
2. Подключить его в `postgresql.conf` (`ssl=on`, пути к `server.crt` / `server.key`).
3. В `pg_hba.conf` добавить правило `hostssl` для нужных сетей.
4. Подключиться клиентом с `sslmode=verify-full` (с доверенным CA) **или** для учебной демонстрации `sslmode=require` с самоподписанным сервером.

На **Docker Desktop** проще всего сделать отдельный compose с монтированием сертификатов и кастомным `command:` — обсуди с преподавателем, достаточно ли демонстрации «клиент подключился по `hostssl`».

Пример подключения с хоста:

```bash
psql "postgresql://postgres:postgres@127.0.0.1:5433/coffeehouse?sslmode=require"
```

Проверка внутри сессии:

```sql
SELECT a.datname, a.usename, s.ssl, a.client_addr
FROM pg_stat_ssl s
JOIN pg_stat_activity a ON s.pid = a.pid
WHERE s.pid = pg_backend_pid();
```

---

## 8. Что показать преподавателю (чек-лист)

- Включён `pgcrypto`, есть `CREATE EXTENSION`.
- Симметрия: колонка `password_sym`, `encode(...,'hex')`, успешное `pgp_sym_decrypt`, проверка `passwords_match`.
- Асимметрия: сгенерирована пара GPG, `pgp_pub_encrypt` + **`pgp_pub_decrypt`** (например для `email`).
- Генерация: `gen_random_bytes` / `digest` + генерация пары через `gpg`.
- SSL: файл конфигурации / `pg_hba` / факт подключения с `sslmode=require` и вывод `pg_stat_ssl`.

Файл с готовыми кусками SQL: `labs/postgresql_encryption/lab_encrypt.sql`.
