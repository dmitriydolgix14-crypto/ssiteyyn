# Инструкция по деплою Уфа Meet

## Шаг 1: Загрузка на GitHub

```bash
cd ufa-meet
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/ВАШ_НИК/ufa-meet.git
git branch -M main
git push -u origin main
```

## Шаг 2: Деплой на Render.com (БЕСПЛАТНО)

### 2.1 Создайте PostgreSQL базу данных
1. Зайдите на https://render.com
2. New + → PostgreSQL
3. Название: `ufa-meet-db`
4. Скопируйте **Internal Database URL** (начинается с postgresql://)

### 2.2 Создайте Web Service
1. New + → Web Service
2. Connect your GitHub repository
3. Настройки:
   - **Name**: ufa-meet
   - **Region**: Frankfurt (ближе к России)
   - **Branch**: main
   - **Root Directory**: (оставьте пустым)
   - **Runtime**: Node
   - **Build Command**: `npm install`
   - **Start Command**: `npm start`

### 2.3 Добавьте переменные окружения
В разделе "Environment" добавьте:

```
DATABASE_URL=postgresql://user:pass@host/db
SESSION_SECRET=ваш_случайный_секрет_минимум_32_символа
NODE_ENV=production
PORT=3000
```

### 2.4 Инициализируйте базу данных
После первого деплоя:
1. Зайдите в PostgreSQL на Render
2. Нажмите "Connect" → "External Connection"
3. Выполните команду:
```bash
psql -h dpg-xxx.frankfurt-postgres.render.com -U user -d db -f database.sql
```

### 2.5 Создайте таблицу сессий
Выполните в psql:
```sql
CREATE TABLE "session" (
  "sid" varchar NOT NULL COLLATE "default",
  "sess" json NOT NULL,
  "expire" timestamp(6) NOT NULL
)
WITH (OIDS=FALSE);

ALTER TABLE "session" ADD CONSTRAINT "session_pkey" PRIMARY KEY ("sid") NOT DEFERRABLE INITIALLY IMMEDIATE;
CREATE INDEX "IDX_session_expire" ON "session" ("expire");
```

## Шаг 3: Готово!
Ваш сайт будет доступен по адресу: `https://ufa-meet.onrender.com`

---

## Альтернатива: Railway.app (ПРОЩЕ, платно)

1. Зайдите на https://railway.app
2. New Project → Deploy from GitHub
3. Выберите репозиторий
4. Add PostgreSQL (автоматически подключится)
5. Добавьте переменную `SESSION_SECRET`
6. Railway сам выполнит миграции и запустит сайт

Стоимость: ~$5-10/месяц

---

## Важно перед запуском!

### ✅ Проверьте что есть:
- [ ] Все HTML шаблоны в `frontend/views/`
- [ ] CSS стили в `frontend/public/css/`
- [ ] Папки для загрузок созданы
- [ ] Пароль админа изменен

### ⚠️ Безопасность:
1. Смените пароль админа сразу после первого входа
2. Используйте сильный SESSION_SECRET (минимум 32 символа)
3. Не коммитьте .env файл в Git

### 📝 После деплоя:
- Протестируйте регистрацию
- Проверьте загрузку фото
- Проверьте работу чата
- Настройте домен (опционально)
