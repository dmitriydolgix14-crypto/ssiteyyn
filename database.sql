-- =============================================
-- БАЗА ДАННЫХ: ufa_meet
-- Запустите этот файл один раз в PostgreSQL:
-- psql -U postgres -d ufa_meet -f database.sql
-- =============================================

-- Удаляем старые таблицы (осторожно на продакшене!)
DROP TABLE IF EXISTS messages CASCADE;
DROP TABLE IF EXISTS reports CASCADE;
DROP TABLE IF EXISTS matches CASCADE;
DROP TABLE IF EXISTS likes CASCADE;
DROP TABLE IF EXISTS photos CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- =====================
-- ПОЛЬЗОВАТЕЛИ
-- =====================
CREATE TABLE users (
  id          SERIAL PRIMARY KEY,
  email       VARCHAR(255) UNIQUE NOT NULL,
  password    VARCHAR(255) NOT NULL,
  name        VARCHAR(100) NOT NULL,
  age         INTEGER NOT NULL CHECK (age >= 18),
  gender      VARCHAR(10) NOT NULL CHECK (gender IN ('male', 'female')),
  looking_for VARCHAR(10) NOT NULL CHECK (looking_for IN ('male', 'female', 'any')),
  city        VARCHAR(100) DEFAULT 'Уфа',
  district    VARCHAR(100),          -- ул. Губкина, Ленина, Первомайка...
  university  VARCHAR(200),          -- УГНТУ, БашГУ и т.д.
  profession  VARCHAR(150),
  about       TEXT,
  interests   TEXT[],                -- массив интересов
  avatar      VARCHAR(500),          -- путь к главному фото
  role        VARCHAR(20) DEFAULT 'user' CHECK (role IN ('user', 'moderator', 'admin')),
  is_banned   BOOLEAN DEFAULT FALSE,
  ban_reason  VARCHAR(500),
  is_active   BOOLEAN DEFAULT TRUE,
  last_seen   TIMESTAMP DEFAULT NOW(),
  created_at  TIMESTAMP DEFAULT NOW()
);

-- =====================
-- ФОТОГРАФИИ
-- =====================
CREATE TABLE photos (
  id         SERIAL PRIMARY KEY,
  user_id    INTEGER REFERENCES users(id) ON DELETE CASCADE,
  path       VARCHAR(500) NOT NULL,
  is_main    BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW()
);

-- =====================
-- ЛАЙКИ
-- =====================
CREATE TABLE likes (
  id          SERIAL PRIMARY KEY,
  from_user   INTEGER REFERENCES users(id) ON DELETE CASCADE,
  to_user     INTEGER REFERENCES users(id) ON DELETE CASCADE,
  created_at  TIMESTAMP DEFAULT NOW(),
  UNIQUE(from_user, to_user)
);

-- =====================
-- МАТЧИ (взаимные лайки)
-- =====================
CREATE TABLE matches (
  id         SERIAL PRIMARY KEY,
  user1_id   INTEGER REFERENCES users(id) ON DELETE CASCADE,
  user2_id   INTEGER REFERENCES users(id) ON DELETE CASCADE,
  created_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(user1_id, user2_id)
);

-- =====================
-- СООБЩЕНИЯ В ЧАТЕ
-- =====================
CREATE TABLE messages (
  id         SERIAL PRIMARY KEY,
  match_id   INTEGER REFERENCES matches(id) ON DELETE CASCADE,
  sender_id  INTEGER REFERENCES users(id) ON DELETE CASCADE,
  text       TEXT,
  photo_path VARCHAR(500),
  is_read    BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMP DEFAULT NOW()
);

-- =====================
-- ЖАЛОБЫ
-- =====================
CREATE TABLE reports (
  id              SERIAL PRIMARY KEY,
  from_user_id    INTEGER REFERENCES users(id) ON DELETE CASCADE,
  against_user_id INTEGER REFERENCES users(id) ON DELETE CASCADE,
  reason          VARCHAR(50) NOT NULL CHECK (reason IN ('spam', 'photo', 'insult', 'fake', 'other')),
  description     TEXT,
  status          VARCHAR(20) DEFAULT 'pending' CHECK (status IN ('pending', 'resolved', 'ignored')),
  resolved_by     INTEGER REFERENCES users(id),
  created_at      TIMESTAMP DEFAULT NOW()
);

-- =====================
-- ИНДЕКСЫ для скорости
-- =====================
CREATE INDEX idx_users_district   ON users(district);
CREATE INDEX idx_users_gender     ON users(gender);
CREATE INDEX idx_users_age        ON users(age);
CREATE INDEX idx_likes_from       ON likes(from_user);
CREATE INDEX idx_likes_to         ON likes(to_user);
CREATE INDEX idx_messages_match   ON messages(match_id);
CREATE INDEX idx_reports_status   ON reports(status);

-- =====================
-- ПЕРВЫЙ АДМИН
-- Пароль: admin123 (поменяйте сразу!)
-- =====================
INSERT INTO users (email, password, name, age, gender, looking_for, role)
VALUES (
  'admin@ufa-meet.ru',
  '$2b$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2uheWG/igi.',
  'Админ', 30, 'male', 'any', 'admin'
);
