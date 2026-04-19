require('dotenv').config();
const express    = require('express');
const http       = require('http');
const { Server } = require('socket.io');
const session    = require('express-session');
const pgSession  = require('connect-pg-simple')(session);
const path       = require('path');
const { pool }   = require('./backend/config/db');

const authRoutes    = require('./backend/routes/auth');
const profileRoutes = require('./backend/routes/profile');
const feedRoutes    = require('./backend/routes/feed');
const likeRoutes    = require('./backend/routes/likes');
const chatRoutes    = require('./backend/routes/chat');
const adminRoutes   = require('./backend/routes/admin');

const app    = express();
const server = http.createServer(app);
const io     = new Server(server);

// ===== Настройки =====
app.set('view engine', 'ejs');
app.set('views', path.join(__dirname, 'frontend/views'));
app.use(express.static(path.join(__dirname, 'frontend/public')));
app.use(express.json());
app.use(express.urlencoded({ extended: true }));

// ===== Сессии =====
const sessionMiddleware = session({
  store: new pgSession({ pool, tableName: 'session' }),
  secret: process.env.SESSION_SECRET,
  resave: false,
  saveUninitialized: false,
  cookie: {
    maxAge: 7 * 24 * 60 * 60 * 1000, // 7 дней
    secure: process.env.NODE_ENV === 'production',
    httpOnly: true
  }
});
app.use(sessionMiddleware);

// ===== Роуты =====
app.use('/auth',    authRoutes);
app.use('/profile', profileRoutes);
app.use('/feed',    feedRoutes);
app.use('/likes',   likeRoutes);
app.use('/chat',    chatRoutes);
app.use('/admin',   adminRoutes);

// Главная страница
app.get('/', (req, res) => {
  if (req.session.userId) return res.redirect('/feed');
  res.render('index');
});

// ===== Socket.IO — реальный чат =====
io.use((socket, next) => {
  sessionMiddleware(socket.request, {}, next);
});

io.on('connection', (socket) => {
  const userId = socket.request.session?.userId;
  if (!userId) return socket.disconnect();

  socket.on('join_chat', (matchId) => {
    socket.join(`match_${matchId}`);
  });

  socket.on('send_message', async ({ matchId, text }) => {
    if (!text?.trim()) return;
    try {
      const result = await pool.query(
        `INSERT INTO messages (match_id, sender_id, text)
         VALUES ($1, $2, $3) RETURNING *`,
        [matchId, userId, text.trim()]
      );
      io.to(`match_${matchId}`).emit('new_message', {
        ...result.rows[0],
        sender_id: userId
      });
    } catch (e) {
      console.error('Ошибка сохранения сообщения:', e);
    }
  });

  socket.on('disconnect', () => {
    pool.query('UPDATE users SET last_seen = NOW() WHERE id = $1', [userId]);
  });
});

// ===== Запуск =====
const PORT = process.env.PORT || 3000;
server.listen(PORT, () => {
  console.log(`✅ Уфа Meet запущен: http://localhost:${PORT}`);
});
