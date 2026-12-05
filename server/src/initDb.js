import { readFile } from 'node:fs/promises';
import mysql from 'mysql2/promise';

// 처음 배포한 DB처럼 테이블이 하나도 없으면 db/schema.sql → seed.sql → demo.sql을 차례로 실행한다.
// 이미 테이블이 있으면 아무것도 하지 않는다 (기존 데이터 보존).
const SCRIPTS = ['schema.sql', 'seed.sql', 'demo.sql'];

export async function initDbIfEmpty() {
  const conn = await mysql.createConnection({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    multipleStatements: true,
    charset: 'utf8mb4',
  });
  try {
    const [[{ cnt }]] = await conn.query(
      "SELECT COUNT(*) AS cnt FROM information_schema.tables WHERE table_schema = 'campus_matcher' AND table_name = 'users'"
    );
    if (cnt > 0) return;
    for (const name of SCRIPTS) {
      const sql = await readFile(new URL(`../../db/${name}`, import.meta.url), 'utf8');
      await conn.query(sql);
      console.log(`DB 초기화: ${name} 실행 완료`);
    }
  } finally {
    await conn.end();
  }
}
