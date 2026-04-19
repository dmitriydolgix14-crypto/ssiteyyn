# Уфа Meet — Сайт знакомств

## Быстрый старт

### 1. Установите Node.js и PostgreSQL
- Node.js: https://nodejs.org (версия 18+)
- PostgreSQL: https://postgresql.org

### 2. Создайте базу данных
```bash
psql -U postgres
CREATE DATABASE ufa_meet;
\q
psql -U postgres -d ufa_meet -f database.sql
```

### 3. Настройте переменные окружения
```bash
cp .env.example .env
# Откройте .env и заполните DB_PASSWORD и SESSION_SECRET
```

### 4. Установите зависимости и запустите
```bash
npm install
npm run dev
```

Откройте браузер: http://localhost:3000

---

## Структура проекта

```
ufa-meet/
├── server.js               ← Главный файл, запускать отсюда
├── database.sql            ← Схема БД, выполнить один раз
├── .env.example            ← Скопировать в .env
├── package.json
│
├── backend/
│   ├── config/
│   │   └── db.js           ← Подключение к PostgreSQL
│   ├── middleware/
│   │   └── auth.js         ← Проверка авторизации
│   └── routes/
│       ├── auth.js         ← Регистрация / вход / выход
│       ├── profile.js      ← Профиль, фото, жалобы
│       ├── feed.js         ← Лента анкет с фильтрами
│       ├── likes.js        ← Лайки + определение матча
│       ├── chat.js         ← Список чатов, сообщения
│       └── admin.js        ← Панель администратора
│
└── frontend/
    ├── views/              ← HTML шаблоны (EJS)
    └── public/
        ├── css/            ← Стили
        ├── js/             ← Клиентский JS
        └── uploads/        ← Загруженные фото (создаётся автоматически)
```

---

## Деплой на GitHub + хостинг

### GitHub
```bash
git init
git add .
git commit -m "first commit"
git remote add origin https://github.com/ВАШ_НИК/ufa-meet.git
git push -u origin main
```

### Хостинг (варианты)
| Сервис | Цена | Подходит |
|--------|------|----------|
| Railway.app | ~$5/мес | Легко, для Node.js + PostgreSQL |
| Render.com | Бесплатно (с лимитами) | Хорошо для старта |
| VPS Timeweb | от 200 руб/мес | Полный контроль |
| Heroku | ~$7/мес | Классика |

### На Railway.app (рекомендую):
1. Зайдите на railway.app
2. New Project → Deploy from GitHub
3. Добавьте PostgreSQL плагин
4. Заполните переменные из .env в разделе Variables
5. Готово — Railway сам задеплоит

---

## Первый вход в админку
- Email: admin@ufa-meet.ru
- Пароль: admin123
- ⚠️ Сразу смените пароль!

---

## Что нужно доделать для продакшена
- [ ] Создать HTML-шаблоны в frontend/views/ (register.ejs, login.ejs, feed.ejs, chat.ejs...)
- [ ] Добавить CSS стили
- [ ] Настроить Cloudinary для хранения фото (вместо локальной папки)
- [ ] Добавить проверку возраста 18+ при регистрации
- [ ] Настроить HTTPS (автоматически на Railway/Render)
- [ ] Создать папки: frontend/public/uploads/photos и uploads/chat
