import 'dotenv/config';
import { existsSync } from 'node:fs';
import { fileURLToPath } from 'node:url';
import express from 'express';
import cors from 'cors';
import { pool } from './db.js';
import { initDbIfEmpty } from './initDb.js';
import { authenticate } from './middleware/auth.js';
import meRouter from './routes/me.js';
import categoriesRouter from './routes/categories.js';
import postsRouter from './routes/posts.js';
import skillsRouter from './routes/skills.js';
import commentsRouter from './routes/comments.js';
import applicationsRouter from './routes/applications.js';
import teamsRouter from './routes/teams.js';
import roomsRouter from './routes/rooms.js';

const app = express();
app.use(cors({ origin: 'http://localhost:5173' }));
app.use(express.json());

// MySQL 접속 확인용
app.get('/api/health', async (req, res) => {
  try {
    const [rows] = await pool.query('SELECT DATABASE() AS db, NOW() AS now');
    res.json({ ok: true, ...rows[0] });
  } catch (err) {
    res.status(500).json({ ok: false, error: err.message });
  }
});

// 모든 API 요청에서 로그인 토큰 확인
app.use('/api', authenticate);
app.use('/api/me', meRouter);
app.use('/api/categories', categoriesRouter);
app.use('/api/posts', postsRouter);
app.use('/api/skills', skillsRouter);
app.use('/api', commentsRouter);
app.use('/api', applicationsRouter);
app.use('/api', teamsRouter);
app.use('/api', roomsRouter);

// 배포용: 빌드된 화면(client/dist)이 있으면 같은 서버에서 함께 제공한다
// (화면과 API가 같은 주소를 쓰므로 CORS 설정이 필요 없다)
const clientDist = fileURLToPath(new URL('../../client/dist', import.meta.url));
if (existsSync(clientDist)) {
  app.use(express.static(clientDist));
  // /posts/3 같은 화면 주소로 바로 들어와도 index.html을 보내 React가 화면을 그리게 한다
  app.get(/^(?!\/api\/).*/, (req, res) => res.sendFile(`${clientDist}/index.html`));
}

// 처리되지 않은 오류
app.use((err, req, res, next) => {
  // 요청 본문이 올바른 JSON이 아닌 경우 등 요청 쪽 문제는 400으로 응답
  if (err.type === 'entity.parse.failed' || err.status === 400) {
    return res.status(400).json({ message: '요청 형식이 올바르지 않습니다.' });
  }
  console.error(err);
  res.status(500).json({ message: '서버 오류가 발생했습니다.' });
});

const port = process.env.PORT || 3000;
try {
  await initDbIfEmpty();
} catch (err) {
  console.error('DB 초기화 실패:', err.message);
}
app.listen(port, () => console.log(`Server running on http://localhost:${port}`));
