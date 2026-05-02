-- Лабораторная: шифрование в PostgreSQL (pgcrypto)
-- Подключись к БД coffeehouse от пользователя с правами CREATE EXTENSION.
-- Порт Docker-стенда из docker-compose: 5433

CREATE EXTENSION IF NOT EXISTS pgcrypto;

SELECT extname, extversion FROM pg_extension WHERE extname = 'pgcrypto';

-- Симметричное шифрование значений из passwordHash (учёба: обратимое шифрование; в проде — только хэш)
ALTER TABLE "users" ADD COLUMN IF NOT EXISTS password_sym bytea;

UPDATE "users"
SET password_sym = pgp_sym_encrypt(
  "passwordHash"::text,
  'СмениМеня_ДлинныйСекрет_32+символа', -- замени на свой ключ
  'compress-algo=1, cipher-algo=aes256'
)
WHERE password_sym IS NULL;

SELECT id, email, "passwordHash",
       substring(encode(password_sym, 'hex') FROM 1 FOR 64) AS password_sym_hex_prefix
FROM "users"
LIMIT 10;

-- Проверка подлинности: расшифровка совпадает с исходной колонкой
SELECT id, email,
       ("passwordHash" = pgp_sym_decrypt(password_sym, 'СмениМеня_ДлинныйСекрет_32+символа')::text) AS passwords_match
FROM "users"
WHERE password_sym IS NOT NULL;

-- «Сервисные» функции генерации материала ключей / хэша
SELECT encode(gen_random_bytes(32), 'hex') AS random_symmetric_key_hex;
SELECT encode(digest('demo-secret', 'sha256'), 'hex') AS sha256_hex;

-- Асимметрия: сгенерируй пару GnuPG (см. LAB_POSTGRESQL_ENCRYPTION.md), вставь ключи в dearmor($pub$...$pub$)
-- ALTER TABLE "users" ADD COLUMN IF NOT EXISTS email_pub bytea;
-- UPDATE "users" SET email_pub = pgp_pub_encrypt(convert_to(email, 'UTF8'), dearmor($pub$...$pub$)) WHERE email_pub IS NULL;
-- SELECT id, pgp_pub_decrypt(email_pub, dearmor($sec$...$sec$), 'ПАРОЛЬ_ОТ_SEC') FROM "users" LIMIT 3;
