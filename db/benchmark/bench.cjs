// Benchmark for the DB report (Section 4.2). Prints median latency (ms) of 30 runs and EXPLAIN output.
// Usage: DB_USER=root DB_PASSWORD=... node bench.cjs
const mysql = require('../../server/node_modules/mysql2/promise');
(async () => {
  const db = await mysql.createConnection({ host: process.env.DB_HOST || 'localhost', user: process.env.DB_USER || 'root', password: process.env.DB_PASSWORD || '', database: 'campus_matcher_bench' });
  const time = async (sql, params = [], runs = 30) => {
    for (let i = 0; i < 3; i++) await db.query(sql, params);
    const t = [];
    for (let i = 0; i < runs; i++) { const s = process.hrtime.bigint(); await db.query(sql, params); t.push(Number(process.hrtime.bigint() - s) / 1e6); }
    t.sort((a, b) => a - b); return +t[Math.floor(runs / 2)].toFixed(2);
  };
  const explain = async (sql, params = []) => (await db.query('EXPLAIN ' + sql, params))[0].map(r => ({ table: r.table, type: r.type, key: r.key, rows: r.rows, Extra: r.Extra }));
  const out = {};
  const [[java]] = await db.query("SELECT skill_id FROM skills WHERE name='Java'");

  const Q1 = `SELECT p.post_id, p.title, p.status, p.created_at, c.name AS category, u.name AS author
    FROM posts p JOIN categories c ON c.category_id = p.category_id JOIN users u ON u.user_id = p.user_id
    WHERE p.room_id IS NULL AND p.status = 'OPEN' ORDER BY p.created_at DESC, p.post_id DESC`;
  out.q1_page_noidx = await time(Q1 + ' LIMIT 20'); out.q1_page_noidx_explain = await explain(Q1 + ' LIMIT 20');
  out.q1_all_noidx = await time(Q1, [], 10); out.q1_all_rows = (await db.query(Q1))[0].length;
  await db.query('CREATE INDEX idx_posts_room_status_created ON posts (room_id, status, created_at, post_id)');
  await db.query('ANALYZE TABLE posts');
  out.q1_page_idx = await time(Q1 + ' LIMIT 20'); out.q1_page_idx_explain = await explain(Q1 + ' LIMIT 20');
  out.q1_all_idx = await time(Q1, [], 10);
  // (the new index replaces InnoDB's automatic index for the room_id FK, so it is not dropped)

  const Q2A = `SELECT COUNT(*) AS cnt FROM posts p WHERE EXISTS (SELECT 1 FROM post_skills ps WHERE ps.post_id = p.post_id AND ps.skill_id = ?)`;
  const Q2B = `SELECT COUNT(*) AS cnt FROM posts_csv WHERE skills_csv LIKE '%Java%'`;
  const Q2C = `SELECT COUNT(*) AS cnt FROM posts_csv WHERE FIND_IN_SET('Java', skills_csv) > 0`;
  out.q2_mn = await time(Q2A, [java.skill_id]); out.q2_mn_cnt = (await db.query(Q2A, [java.skill_id]))[0][0].cnt; out.q2_mn_explain = await explain(Q2A, [java.skill_id]);
  out.q2_like = await time(Q2B); out.q2_like_cnt = (await db.query(Q2B))[0][0].cnt; out.q2_like_explain = await explain(Q2B);
  out.q2_fis = await time(Q2C); out.q2_fis_cnt = (await db.query(Q2C))[0][0].cnt;

  const Q3 = `SELECT u.user_id, u.name FROM room_members m JOIN users u ON u.user_id = m.user_id
    WHERE m.room_id = ? AND m.role = 'MEMBER' AND NOT EXISTS (
      SELECT 1 FROM posts p WHERE p.room_id = m.room_id AND p.team_formed_at IS NOT NULL
        AND (p.user_id = m.user_id OR EXISTS (SELECT 1 FROM applications a WHERE a.post_id = p.post_id AND a.user_id = m.user_id AND a.status = 'ACCEPTED')))`;
  out.q3 = await time(Q3, [1]); out.q3_rows = (await db.query(Q3, [1]))[0].length;

  const Q4 = `SELECT a.application_id, u.name, GROUP_CONCAT(s.name ORDER BY s.name SEPARATOR ', ') AS skills
    FROM applications a JOIN users u ON u.user_id = a.user_id
    LEFT JOIN user_skills us ON us.user_id = u.user_id LEFT JOIN skills s ON s.skill_id = us.skill_id
    WHERE a.post_id = ? GROUP BY a.application_id, u.name`;
  out.q4 = await time(Q4, [12345]); out.q4_sample = (await db.query(Q4, [12345]))[0];

  const Q5 = `SELECT p.post_id, COUNT(a.application_id) AS total, COALESCE(SUM(a.status='PENDING'),0) AS pending, COALESCE(SUM(a.status='ACCEPTED'),0) AS accepted
    FROM posts p LEFT JOIN applications a ON a.post_id = p.post_id WHERE p.user_id = ? GROUP BY p.post_id`;
  out.q5 = await time(Q5, [38]); out.q5_rows = (await db.query(Q5, [38]))[0].length;
  console.log(JSON.stringify(out, null, 1));
  await db.end();
})();
