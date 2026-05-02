# CoffeeHouse — Толық мүмкіндікті кофехана веб-сайты

Қоғамдық витрина және админ-панелі бар заманауи, әдемі және қолжетімді кофехана веб-қолданбасы. Next.js, TypeScript, Tailwind CSS және PostgreSQL негізінде құрылған.

## Мүмкіндіктер

### Қоғамдық витрина
- 🌐 Көптілділік (қазақша, орысша, ағылшынша)
- 🛒 localStorage-пен сақталатын себет
- 📱 Адаптивті дизайн (мобильді бірінші)
- 🎨 Қараңғы/жарық режим
- 📋 Категориялар мен іздеуі бар мәзір
- 🗓️ Үстел брондау
- 📝 Тұтынушы пікірлері
- 🖼️ Лайтбокспен галерея
- 💳 Төлем симуляциясы (Kaspi/PayBox)
- 🤖 ЖИ кофе ұсынушысы

### Админ-панель
- 📊 Аналитика және статистика
- 📦 Тапсырыстарды басқару
- 🗓️ Брондауды басқару
- 🍽️ Мәзірде қосу/оқу/өзгерту/өшіру
- 👥 Тұтынушыларды басқару
- ⭐ Пікірлерді модециялау
- 💰 Төлемдерді қадағалау

## Технологиялық стек

- **Фронтенд**: Next.js 14 (App Router), TypeScript, Tailwind CSS, Framer Motion
- **Бэкенд**: Next.js API Routes
- **Дерекқор**: Prisma ORM арқылы PostgreSQL
- **Аутентификация**: NextAuth.js
- **i18n**: next-intl
- **PWA**: Service Worker, Manifest
- **UI компоненттер**: Radix UI, shadcn/ui

## Жұмысты бастау

### Алғышарттар

- Node.js 18+ және npm/pnpm/yarn
- PostgreSQL дерекқоры
- Орта айнымалылары (`.env.example` қараңыз)

### Орнату

1. Репозиторийді клондаңыз:
```bash
git clone <repository-url>
cd Coffee.WEB
```

2. Тәуелділіктерді орнатыңыз:
```bash
pnpm install
# немесе
npm install
```

3. Орта айнымалыларын орнатыңыз:
```bash
cp .env.example .env
```

`.env` файлын өңдеп, дерекқор URL-і мен қажетті айнымалыларды қосыңыз:
```env
DATABASE_URL="postgresql://user:password@localhost:5432/coffeehouse?schema=public"
NEXTAUTH_SECRET="өз-құпия-кілтіңіз"
NEXTAUTH_URL="http://localhost:3000"
```

4. Дерекқорды дайындаңыз:
```bash
# Prisma клиентін генерациялау
pnpm db:generate

# Схеманы дерекқорға жіберу
pnpm db:push

# Үлгі деректермен дерекқорды толтыру
pnpm db:seed
```

5. Әзірлеу серверін іске қосыңыз:
```bash
pnpm dev
```

Браузерде [http://localhost:3000](http://localhost:3000) ашыңыз.

## Админ кіру деректері (әдепкі)

Seed құлқынан кейін:
- Эл. пошта: `admin@coffeehouse.kz`
- Құпия сөз: `admin123`

## Жоба құрылымы

```
├── app/
│   ├── [locale]/          # Локализацияланған беттер
│   │   ├── menu/          # Мәзір беті
│   │   ├── cart/          # Себет
│   │   ├── order/         # Тапсырыс рәсімі
│   │   ├── reservation/   # Үстел брондау
│   │   ├── gallery/       # Фото галерея
│   │   ├── reviews/       # Тұтынушы пікірлері
│   │   ├── contact/       # Байланыс беті
│   │   └── about/         # Біз туралы
│   ├── admin/             # Админ-панель (қорғалған)
│   ├── api/               # API маршруттары
│   └── layout.tsx         # Түбір құрылым
├── components/            # React компоненттері
│   ├── ui/                # UI компоненттер (shadcn/ui)
│   └── ...                # Басқа компоненттер
├── lib/                   # Утилиталар мен көмекшілер
├── prisma/                # Дерекқор схемасы және миграциялар
├── messages/              # i18n аударма файлдары
└── public/                # Статикалық файлдар
```

## Қолжетімді скриптерлер

- `pnpm dev` — Әзірлеу серверін іске қосу
- `pnpm build` — Продакшнға билд
- `pnpm start` — Продакшн серверін іске қосу
- `pnpm lint` — ESLint іске қосу
- `pnpm db:generate` — Prisma клиентін генерациялау
- `pnpm db:push` — Схеманы дерекқорға жіберу
- `pnpm db:migrate` — Дерекқор миграцияларын іске қосу
- `pnpm db:seed` — Дерекқорды үлгі деректермен толтыру
- `pnpm db:studio` — Prisma Studio ашу

## Деплой

### Vercel (ұсынылады)

1. Кодты GitHub-қа жіберіңіз
2. Vercel-де жобаны импорттаңыз
3. Орта айнымалыларын қосыңыз
4. Деплой жасаңыз

### Дерекқор орнатуы

Продакшн үшін мыналардың бірін пайдаланыңыз:
- **Supabase**: Тегін PostgreSQL хостинг
- **Render**: PostgreSQL дерекқор қызметі
- **Railway**: Қарапайым PostgreSQL орнату

Орта айнымалыларында `DATABASE_URL` мәнін жаңартыңыз.

## Орта айнымалылары

Барлық қажетті айнымалылар үшін `.env.example` қараңыз:

- `DATABASE_URL` — PostgreSQL қосылу жолы
- `NEXTAUTH_SECRET` — NextAuth.js үшін құпия кілт
- `NEXTAUTH_URL` — Қолданба URL-і
- `JWT_SECRET` — JWT қолтаңба құпия кілті
- `PAYMENT_MODE` — Төлем режимі (тест/нақты)
- `KASPI_API_KEY` — Kaspi төлем API кілті
- `PAYBOX_API_KEY` — PayBox төлем API кілті
- `SENDGRID_API_KEY` — SendGrid email API кілті (міндетті емес)

## Мүмкіндіктер толығырақ

### Көптілділік
- Браузер тілін автоматты анықтау
- Қолмен тіл ауыстырғыш
- Барлық беттердің толық аударма қамтуы

### Себет
- Тұрақты себет (қонақтар үшін localStorage)
- Тағам қосу/алу
- Санды басқару
- Баға есептеулері

### Тапсырыс жүйесі
- Бірнеше тапсырыс түрі (Алу, Үстелде, Жеткізу)
- Бірнеше төлем әдісі (Қолма-қол, Карта, Kaspi, PayBox, Онлайн)
- QR кодпен тапсырыс растау
- Эл. пошта хабарландырулары (міндетті емес)

### Брондау
- Күнтізбе бойынша күн таңдау
- Уақыт слотын таңдау
- Үстел тағайындау
- Қонақ санын басқару

### ЖИ ұсынушы
- Ереже негізіндегі кофе ұсыныстары
- Дәм талғамын ескереді (ащы/тәтті)
- Сүт талғамы (сүтпен/қара)
- Күш талғамы (жеңіл/орта/күшті)

## Үлес қосу

1. Репозиторийді форк жасаңыз
2. Жаңа мүмкіндік тармағын жасаңыз
3. Өзгерістерді енгізіңіз
4. Тарту сұрауын жіберіңіз

## Лицензия

MIT License — бұл жобаны өз кофеханаңыз үшін еркін пайдаланыңыз!

## Қолдау

Сұрақтар мен мәселелер үшін GitHub-та мәселе қалдырыңыз.

---

CoffeeHouse тобынан ☕

## Мониторинг стенді (Zabbix + Prometheus)

Для запуска и выполнения учебного задания по мониторингу см. `MONITORING_SETUP.md`.

## Лаборатория: шифрование в PostgreSQL

Пошаговое описание и SQL: `labs/postgresql_encryption/LAB_POSTGRESQL_ENCRYPTION.md`, скрипт `labs/postgresql_encryption/lab_encrypt.sql`.

## Резервное копирование PostgreSQL 15 (Docker, лабораторная)

- Compose-стенд: `docker compose -f docker-compose.backup-lab.yml up -d` (порт **5434**, БД **labbackup**).
- Скрипты: `scripts/postgres15/` и `scripts/postgres15/README.md`.

## 6) Контроль версий (Git + GitHub)

- Жобаға `.env.example`, CI конфигурациясы және DevOps/IaC файлдары қосылды.
- GitHub-қа автоматты жариялау үшін:
  - `chmod +x scripts/init-github.sh`
  - `./scripts/init-github.sh <repo-name> <private|public>`
- Скрипт `git init`, алғашқы commit, `gh repo create` және `git push` жасайды.

## 7) Наблюдаемость (Prometheus + Node Exporter + Grafana/Zabbix + Telegram + Jenkins)

- Мониторинг стек: `monitoring/docker-compose.monitoring.yml`
  - `prometheus` (порт `9090`)
  - `node-exporter` (порт `9100`)
  - `alertmanager` (порт `9093`)
  - `grafana` (порт `3001`)
  - `zabbix` компоненттері
  - `jenkins` (порт `8080`)
- Alert ережелері: `monitoring/prometheus/alerts.yml`
- Telegram Alert: `monitoring/alertmanager/alertmanager.yml`
- Grafana provisioning және dashboard:
  - `monitoring/grafana/provisioning/datasources/datasource.yml`
  - `monitoring/grafana/provisioning/dashboards/dashboard.yml`
  - `monitoring/grafana/dashboards/coffeehouse-overview.json`
- Іске қосу:
  - `cp .env.example .env`
  - `docker compose -f monitoring/docker-compose.monitoring.yml up -d`

## 8) Интеллектуальный слой (n8n/opal интеграция)

- Жаңа API endpoint: `app/api/ai/assistant/route.ts`
- Endpoint сыртқы AI orchestrator-ға (n8n/opal webhook) сұраныс жібереді:
  - `AI_ASSISTANT_WEBHOOK_URL`
  - `AI_ASSISTANT_API_KEY`
- Сұраныс форматы:
  - `POST /api/ai/assistant`
  - body: `{ "message": "..." , "context": { ... } }`

## 9) Автоматизация (IaC: Terraform + Ansible)

- Terraform:
  - `infra/terraform/main.tf`
  - `infra/terraform/variables.tf`
  - `infra/terraform/outputs.tf`
  - `infra/terraform/terraform.tfvars.example`
- Ansible:
  - `infra/ansible/inventory.ini.example`
  - `infra/ansible/playbook.yml`
- Жылдам бастау:
  - `cd infra/terraform`
  - `cp terraform.tfvars.example terraform.tfvars`
  - `terraform init && terraform apply`
  - `cd ../ansible`
  - `cp inventory.ini.example inventory.ini`
  - `ansible-playbook -i inventory.ini playbook.yml`
