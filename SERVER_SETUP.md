# Установка и настройка сервера (Linux)

Руководство по развёртыванию CoffeeHouse на Linux (Ubuntu/Debian/CentOS): HTTP-сервер, безопасность ОС, Docker, БД и резервное копирование.

---

## 1. HTTP-сервер (Nginx)

### 1.1 Установка пакета

**Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install -y nginx
sudo systemctl enable nginx
sudo systemctl start nginx
```

**CentOS/RHEL:**
```bash
sudo yum install -y epel-release
sudo yum install -y nginx
sudo systemctl enable nginx
sudo systemctl start nginx
```

### 1.2 Virtual Hosts (Server Blocks) — несколько сайтов

Файл конфигурации для сайта (например `/etc/nginx/sites-available/coffeehouse`):

```nginx
server {
    listen 80;
    server_name coffeehouse.example.com www.coffeehouse.example.com;
    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_cache_bypass $http_upgrade;
    }
}
```

Активация (Debian/Ubuntu):
```bash
sudo ln -s /etc/nginx/sites-available/coffeehouse /etc/nginx/sites-enabled/
sudo nginx -t
sudo systemctl reload nginx
```

### 1.3 SSL-сертификат

**Let's Encrypt (рекомендуется):**
```bash
sudo apt install -y certbot python3-certbot-nginx   # Debian/Ubuntu
sudo certbot --nginx -d coffeehouse.example.com
sudo certbot renew --dry-run   # проверка автообновления
```

**Self-signed (для теста):**
```bash
sudo openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
  -keyout /etc/ssl/private/coffeehouse.key \
  -out /etc/ssl/certs/coffeehouse.crt \
  -subj "/CN=coffeehouse.example.com"
```

В Server Block добавить:
```nginx
listen 443 ssl;
ssl_certificate     /etc/ssl/certs/coffeehouse.crt;
ssl_certificate_key /etc/ssl/private/coffeehouse.key;
```

### 1.4 Обратное проксирование (Reverse Proxy)

Пример полного блока с проксированием на приложение (порт 3000):

```nginx
server {
    listen 80;
    server_name coffeehouse.example.com;
    return 301 https://$server_name$request_uri;
}

server {
    listen 443 ssl http2;
    server_name coffeehouse.example.com;

    ssl_certificate     /etc/letsencrypt/live/coffeehouse.example.com/fullchain.pem;
    ssl_certificate_key /etc/letsencrypt/live/coffeehouse.example.com/privkey.pem;

    location / {
        proxy_pass http://127.0.0.1:3000;
        proxy_http_version 1.1;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_read_timeout 60s;
        proxy_connect_timeout 60s;
        proxy_send_timeout 60s;
    }
}
```

---

## 2. Безопасность SSH

### 2.1 Установка SSH-ключей и отключение входа по паролю

На своей машине (если ключа нет):
```bash
ssh-keygen -t ed25519 -C "your_email@example.com"
```

Копирование ключа на сервер:
```bash
ssh-copy-id -i ~/.ssh/id_ed25519.pub user@server_ip
```

На сервере отредактировать `/etc/ssh/sshd_config`:
```bash
sudo nano /etc/ssh/sshd_config
```

Установить:
```
PasswordAuthentication no
PubkeyAuthentication yes
PermitRootLogin prohibit-password   # или no, если root не нужен
```

Перезапуск SSH:
```bash
sudo systemctl restart sshd
```

Перед отключением пароля убедитесь, что вход по ключу работает в отдельной сессии.

### 2.2 Смена стандартного порта (22)

В `/etc/ssh/sshd_config`:
```
Port 2222
```

Не забудьте открыть новый порт в firewall и проверить подключение до рестарта.

---

## 3. Firewall (UFW / iptables)

### UFW (Ubuntu/Debian)

```bash
sudo ufw default deny incoming
sudo ufw default allow outgoing
sudo ufw allow 22/tcp    # или 2222 если меняли порт SSH
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
sudo ufw status verbose
```

### iptables (минимальный набор)

```bash
sudo iptables -A INPUT -p tcp --dport 22 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 80 -j ACCEPT
sudo iptables -A INPUT -p tcp --dport 443 -j ACCEPT
sudo iptables -A INPUT -m state --state ESTABLISHED,RELATED -j ACCEPT
sudo iptables -P INPUT DROP
```

На CentOS можно сохранить правила и включить сервис `iptables`.

---

## 4. Fail2Ban — защита от брутфорса

```bash
sudo apt install -y fail2ban   # Debian/Ubuntu
sudo systemctl enable fail2ban
```

Создать локальный jail (например `/etc/fail2ban/jail.local`):
```ini
[sshd]
enabled = true
port = 2222
filter = sshd
logpath = /var/log/auth.log
maxretry = 3
bantime = 3600
findtime = 600
```

Для Nginx (защита от брутфорса логина):
```ini
[nginx-http-auth]
enabled = true
filter = nginx-http-auth
logpath = /var/log/nginx/error.log
maxretry = 5
bantime = 3600
```

Перезапуск:
```bash
sudo systemctl restart fail2ban
sudo fail2ban-client status sshd
```

---

## 5. Docker и Docker Compose

### 5.1 Dockerfile приложения

В проекте уже есть `Dockerfile` (multi-stage для Next.js). Использование:
- Сборка образа приложения.
- Запуск через `docker-compose` вместе с PostgreSQL.

### 5.2 Связка «Веб-сервер + База данных»

Используется `docker-compose.yml` (или `docker-compose.production.yml` для продакшена). Пример с ограничением ресурсов — см. раздел ниже.

Запуск:
```bash
docker compose -f docker-compose.production.yml up -d
```

### 5.3 Ограничение ресурсов контейнеров (CPU, RAM)

В `docker-compose.production.yml` задаются лимиты:

```yaml
services:
  app:
    deploy:
      resources:
        limits:
          cpus: '1'
          memory: 1G
        reservations:
          memory: 512M
  postgres:
    deploy:
      resources:
        limits:
          cpus: '0.5'
          memory: 512M
```

Подробности — в файле `docker-compose.production.yml` в корне проекта.

---

## 6. База данных PostgreSQL

### 6.1 Создание пользователей и привилегии (Grant)

Подключение к PostgreSQL (в контейнере или локально):
```bash
docker compose exec postgres psql -U postgres -d coffeehouse
```

В psql:
```sql
CREATE USER coffeehouse_app WITH PASSWORD 'secure_password';
GRANT CONNECT ON DATABASE coffeehouse TO coffeehouse_app;
GRANT USAGE ON SCHEMA public TO coffeehouse_app;
GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA public TO coffeehouse_app;
GRANT USAGE, SELECT ON ALL SEQUENCES IN SCHEMA public TO coffeehouse_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA public GRANT SELECT, INSERT, UPDATE, DELETE ON TABLES TO coffeehouse_app;
```

### 6.2 Удалённое подключение — pg_hba.conf

Если PostgreSQL в контейнере, порт проброшен на хост. Для доступа с других машин нужно разрешить подключения.

В контейнере файл обычно: `/var/lib/postgresql/data/pg_hba.conf` (или см. `docker-compose` volume).

Добавить строку (подставьте свою подсеть):
```
# TYPE  DATABASE        USER            ADDRESS                 METHOD
host    coffeehouse     coffeehouse_app 192.168.1.0/24          scram-sha-256
host    coffeehouse     coffeehouse_app 10.0.0.0/8              scram-sha-256
```

Перезагрузка конфига (в контейнере):
```bash
psql -U postgres -c "SELECT pg_reload_conf();"
```

Для MySQL/MariaDB аналог — настройка `bind-address` и пользователей с `GRANT` в `my.cnf`/`mysqld.cnf`.

---

## 7. Резервное копирование (Backup)

Скрипт автоматического бэкапа БД: `scripts/backup-db.sh`. Дампы сохраняются в каталог `backups/` (добавлен в `.gitignore`). Запуск по cron (ежедневно в 3:00):

```bash
crontab -e
```

Добавить:
```
0 3 * * * /path/to/Coffee.WEB/scripts/backup-db.sh >> /var/log/coffeehouse-backup.log 2>&1
```

Переменные: `BACKUP_DIR`, `RETENTION_DAYS`, `CONTAINER` (по умолчанию `coffeehouse-db`). Подробности — в комментариях внутри `scripts/backup-db.sh`.

Готовый пример конфигурации Nginx для reverse proxy: `deploy/nginx.coffeehouse.conf.example`.

---

## Чек-лист развёртывания

| Задача | Статус |
|--------|--------|
| Установка Nginx | ☐ |
| Virtual Hosts (Server Blocks) | ☐ |
| SSL (Let's Encrypt или self-signed) | ☐ |
| Reverse Proxy на приложение | ☐ |
| SSH: ключи, отключение пароля | ☐ |
| SSH: смена порта (22 → другой) | ☐ |
| Firewall: открыты 80, 443, SSH | ☐ |
| Fail2Ban установлен и настроен | ☐ |
| Dockerfile / образ приложения | ☐ |
| Docker Compose (приложение + БД) | ☐ |
| Лимиты CPU/RAM контейнеров | ☐ |
| Пользователь БД и Grant | ☐ |
| pg_hba.conf для удалённого доступа (при необходимости) | ☐ |
| Скрипт и cron для Backup | ☐ |

---

*CoffeeHouse — серверная настройка*
