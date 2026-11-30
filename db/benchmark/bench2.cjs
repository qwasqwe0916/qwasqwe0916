// Benchmark for the DB report (Section 4.2): unassigned-participant query, NOT EXISTS vs NOT IN (UNION).
// Usage: DB_USER=root DB_PASSWORD=... node bench2.cjs
const mysql = require('../../server/node_modules/mysql2/promise');
(async () => {
  const db = await mysql.createConnection({ host: process.env.DB_HOST || 'localhost', user: process.env.DB_USER || 'root', password: process.env.DB_PASSWORD || '', database: 'campus_matcher_bench' });
  const time = async (sql, params = [], runs = 30) => { for (let i = 0; i < 3; i++) await db.query(sql, params); const t = []; for (let i = 0; i < runs; i++) { const s = process.hrtime.bigint(); await db.query(sql, params); t.push(Number(process.hrtime.bigint() - s) / 1e6); } t.sort((a, b) => a - b); return +t[Math.floor(runs / 2)].toFixed(2); };
  const Q3 = `SELECT u.user_id FROM room_members m JOIN users u ON u.user_id = m.user_id
    WHERE m.room_id = ? AND m.role = 'MEMBER' AND NOT EXISTS (
      SELECT 1 FROM posts p WHERE p.room_id = m.room_id AND p.team_formed_at IS NOT NULL
        AND (p.user_id = m.user_id OR EXISTS (SELECT 1 FROM applications a WHERE a.post_id = p.post_id AND a.user_id = m.user_id AND a.status = 'ACCEPTED')))
    ORDER BY u.user_id`;
  const Q3B = `SELECT u.user_id FROM room_members m JOIN users u ON u.user_id = m.user_id
    WHERE m.room_id = ? AND m.role = 'MEMBER' AND m.user_id NOT IN (
      SELECT p.user_id FROM posts p WHERE p.room_id = ? AND p.team_formed_at IS NOT NULL
      UNION
      SELECT a.user_id FROM posts p JOIN applications a ON a.post_id = p.post_id AND a.status = 'ACCEPTED'
      WHERE p.room_id = ? AND p.team_formed_at IS NOT NULL)
    ORDER BY u.user_id`;
  const a = (await db.query(Q3, [1]))[0].map(r => r.user_id).join(), b = (await db.query(Q3B, [1, 1, 1]))[0].map(r => r.user_id).join();
  console.log(JSON.stringify({ q3_orig: await time(Q3, [1]), q3_union: await time(Q3B, [1, 1, 1]), same_result: a === b, rows: a.split(',').length }));
  await db.end();
})();
