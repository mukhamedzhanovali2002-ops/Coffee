# Мониторинг: Zabbix + Prometheus (для демонстрации)

Этот файл закрывает задание:
- запуск Zabbix;
- настройка WEB-интерфейса на виджетах (графики, карты, слайд-шоу, отчеты);
- настройка сообщений по ролям получателей;
- запуск Prometheus и проверка WEB-интерфейса.

## 1) Запуск стенда

Из корня проекта:

```bash
docker compose -f monitoring/docker-compose.monitoring.yml up -d
```

Проверка:

```bash
docker compose -f monitoring/docker-compose.monitoring.yml ps
```

Ожидаемые веб-адреса:
- Zabbix WEB: <http://localhost:8082>
- Prometheus WEB: <http://localhost:9090>
- Alertmanager WEB: <http://localhost:9093>
- Grafana WEB: <http://localhost:3001>
- Jenkins WEB: <http://localhost:8080>

Перед запуском Telegram-оповещений:
1. Откройте `monitoring/alertmanager/alertmanager.yml`.
2. Замените `bot_token` и `chat_id` на реальные значения вашего Telegram bot.
3. Перезапустите Alertmanager:

```bash
docker compose -f monitoring/docker-compose.monitoring.yml up -d alertmanager
```

## 2) База данных Zabbix (PostgreSQL)

В стенде используется отдельная БД:
- контейнер: `zabbix-db`
- БД: `zabbix`
- пользователь: `zabbix`
- пароль: `zabbixpass`

Проверка, что БД и таблицы создались:

```bash
docker exec zabbix-db psql -U zabbix -d zabbix -c "\dt"
```

## 3) Первый вход в Zabbix

1. Открыть <http://localhost:8082>.
2. Войти под стандартным пользователем:
   - Login: `Admin`
   - Password: `zabbix`
3. Сразу сменить пароль `Admin`.

## 4) Настройка виджетов в WEB-интерфейсе Zabbix

### 4.1 Дашборд (графики)
1. `Dashboards` -> `Create dashboard`.
2. Добавить виджет `Graph` (или `Time series`).
3. Источник данных: `Host: Zabbix server`, элемент `CPU utilization` или `Zabbix queue`.
4. Сохранить.

### 4.2 Карта сети
1. `Monitoring` -> `Maps` -> `Create map`.
2. Добавить элементы: `Zabbix server`, `docker-zabbix-agent`.
3. Соединить элементы линком, включить подписи проблем.
4. Сохранить карту и добавить виджет `Map` на дашборд.

### 4.3 Слайд-шоу
1. `Monitoring` -> `Slides` -> `Create slide show`.
2. Добавить несколько слайдов: основной дашборд, карта, виджет проблем.
3. Установить интервал переключения (например, 10 сек).

### 4.4 Детализированные отчеты
1. `Reports` -> `Notifications` (для отчетов по событиям).
2. `Reports` -> `Availability report` (доступность хостов/триггеров).
3. Для демонстрации сделать фильтр по хосту `docker-zabbix-agent`.

## 5) Настройка сообщений по ролям получателя в Zabbix

### 5.1 Создать группы и пользователей
1. `Users` -> `User groups`: создать минимум 2 группы:
   - `NOC-Operators`
   - `DBA-Team`
2. `Users` -> `Users`: создать пользователей и назначить в группы.

### 5.2 Создать медиа
Для каждого пользователя: вкладка `Media`:
- тип `Email` (или `Telegram`/`Webhook`, если настроено);
- график отправки;
- уровень серьезности.

### 5.3 Действия и шаблоны сообщений
1. `Alerts` -> `Actions` -> `Trigger actions` -> `Create action`.
2. В `Conditions` указать:
   - `Host group` или `Tag` (например, `service=db`).
3. В `Operations` выбрать `Send message to user groups`:
   - отдельная операция для `NOC-Operators`;
   - отдельная операция для `DBA-Team`.
4. Для каждой операции настроить свой текст сообщения с макросами.

Пример шаблона для NOC:

```text
[{EVENT.SEVERITY}] Проблема на {HOST.NAME}
Дата: {EVENT.DATE}
Время: {EVENT.TIME}
Триггер: {TRIGGER.NAME}
Значение: {ITEM.LASTVALUE}
Событие: {EVENT.NAME}
```

Пример шаблона для DBA:

```text
DB ALERT: {HOST.NAME}
Профиль хоста: {HOST.HOST}
Триггер: {TRIGGER.NAME}
Операц. данные: {EVENT.OPDATA}
Последнее значение: {ITEM.LASTVALUE}
Время события: {EVENT.DATE} {EVENT.TIME}
```

## 6) Запуск Prometheus и проверка WEB-интерфейса

Prometheus поднимается в том же compose-файле.

Проверка целей:
1. Открыть <http://localhost:9090/targets>.
2. Убедиться, что `prometheus` и `node-exporter` в статусе `UP`.

Тестовые запросы в `Graph`:
- `up`
- `rate(node_cpu_seconds_total[5m])`
- `node_memory_MemAvailable_bytes`

Проверка алертов:
1. Открыть <http://localhost:9090/alerts>.
2. Убедиться, что правила из `monitoring/prometheus/alerts.yml` загружены.

## 7) Grafana, Telegram Bot Alert, Jenkins интеграция

### 7.1 Grafana
1. Открыть <http://localhost:3001>.
2. Логин/пароль по умолчанию: `admin/admin` (или из `.env`).
3. Проверить dashboard `CoffeeHouse Infrastructure Overview`.

### 7.2 Telegram Alert (через Alertmanager)
1. После установки реальных `bot_token` и `chat_id` отправить тестовый alert:

```bash
curl -H "Content-Type: application/json" -d '[{"labels":{"alertname":"ManualTestAlert","severity":"warning","instance":"local"},"annotations":{"description":"Manual alert test from CoffeeHouse"}}]' http://localhost:9093/api/v2/alerts
```

2. Проверить получение сообщения в Telegram.

### 7.3 Jenkins + Prometheus
1. Открыть <http://localhost:8080/login> и завершить initial setup Jenkins.
2. В Jenkins настроить pipeline из `Jenkinsfile`.
3. Проверить endpoint метрик Jenkins: <http://localhost:8080/prometheus>.

## 8) Что показать преподавателю (чек-лист демонстрации)

1. Работающий `docker compose ... ps`.
2. Вход в Zabbix WEB и открытый дашборд с графиками.
3. Карта сети в Zabbix.
4. Слайд-шоу в Zabbix.
5. Отчет(ы) в `Reports`.
6. Action с разными сообщениями для разных групп.
7. Prometheus WEB (`/targets`, `Graph`, `/alerts`) с метриками и алертами.
8. Grafana с dashboard `CoffeeHouse Infrastructure Overview`.
9. Jenkins работающий pipeline + endpoint `/prometheus`.
10. Telegram alert (скриншот/демонстрация входящего сообщения).
