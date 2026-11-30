-- =============================================================
-- Campus Teammate Matcher - benchmark data set (performance test with large data)
-- 10,000 users / 50 rooms x 200 members / 50,000 posts / 150,000 post_skills / 100,000 applications
--
-- How to run (creates a separate database campus_matcher_bench):
--   sed 's/campus_matcher/campus_matcher_bench/g' db/schema.sql | mysql -u root -p
--   sed 's/USE campus_matcher;/USE campus_matcher_bench;/' db/seed.sql | mysql -u root -p
--   mysql -u root -p < db/benchmark/bench_data.sql
--   cd db/benchmark && node bench.cjs && node bench2.cjs
-- =============================================================
USE campus_matcher_bench;
SET SESSION cte_max_recursion_depth = 200000;
-- "before" state of the experiment: only the foreign-key index on posts.room_id
-- (schema.sql already contains the composite index; bench.cjs adds it back during the measurement)
CREATE INDEX fk_posts_room ON posts (room_id);
DROP INDEX idx_posts_room_status_created ON posts;
SET FOREIGN_KEY_CHECKS = 0;
-- 10,000 users
INSERT INTO users (auth_uid, email, name, department)
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i < 10000)
SELECT LPAD(i, 36, '0'), CONCAT('user', i, '@seoultech.ac.kr'), CONCAT('User ', i), CONCAT('Dept ', i % 40) FROM n;
-- each user has 3 skills
INSERT INTO user_skills (user_id, skill_id)
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i < 10000)
SELECT i, ((i + k*7) % 21) + 1 FROM n JOIN (SELECT 0 k UNION ALL SELECT 1 UNION ALL SELECT 2) ks;
-- 50 rooms, 200 members each
INSERT INTO rooms (name, join_code, min_team_size, max_team_size, created_by)
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i < 50)
SELECT CONCAT('Room ', i), CONCAT('R', LPAD(i, 5, '0')), 3, 4, i FROM n;
INSERT INTO room_members (room_id, user_id, role)
WITH RECURSIVE n(i) AS (SELECT 0 UNION ALL SELECT i+1 FROM n WHERE i < 9999)
SELECT (i DIV 200) + 1, i + 1, IF(i % 200 = 0, 'MANAGER', 'MEMBER') FROM n;
-- 50,000 posts: 40,000 on the global board, 10,000 in rooms (200 per room); created over 90 days
INSERT INTO posts (user_id, room_id, category_id, title, content, recruit_count, status, created_at)
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i < 50000)
SELECT ((i * 37) % 10000) + 1,
       IF(i <= 40000, NULL, ((i - 40001) DIV 200) + 1),
       IF(i <= 40000, (i % 3) + 1, 3),
       CONCAT('Post ', i), 'Recruiting teammates', 3,
       IF(i % 2 = 0, 'OPEN', 'CLOSED'),
       NOW() - INTERVAL ((i * 7919) % 129600) MINUTE
FROM n;
-- 3 skills per post (2 required, 1 optional) = 150,000 rows
INSERT INTO post_skills (post_id, skill_id, is_required)
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i < 50000)
SELECT i, ((i + k*7) % 21) + 1, k < 2 FROM n JOIN (SELECT 0 k UNION ALL SELECT 1 UNION ALL SELECT 2) ks;
-- 2 applications per post = 100,000 rows
INSERT IGNORE INTO applications (post_id, user_id, status)
WITH RECURSIVE n(i) AS (SELECT 1 UNION ALL SELECT i+1 FROM n WHERE i < 50000)
SELECT i, ((i * 13 + j * 101) % 10000) + 1, ELT((i + j) % 3 + 1, 'PENDING', 'ACCEPTED', 'REJECTED')
FROM n JOIN (SELECT 0 j UNION ALL SELECT 1) js;
SET FOREIGN_KEY_CHECKS = 1;
-- denormalized alternative for comparison: skills stored as one comma-separated string
DROP TABLE IF EXISTS posts_csv;
CREATE TABLE posts_csv (post_id INT PRIMARY KEY, skills_csv VARCHAR(500)) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
INSERT INTO posts_csv
SELECT ps.post_id, GROUP_CONCAT(s.name ORDER BY s.name SEPARATOR ',') FROM post_skills ps JOIN skills s USING (skill_id) GROUP BY ps.post_id;
-- form teams for half of the room posts that have an accepted applicant
UPDATE posts p SET team_formed_at = NOW()
WHERE p.room_id IS NOT NULL AND p.post_id % 2 = 0
  AND EXISTS (SELECT 1 FROM applications a WHERE a.post_id = p.post_id AND a.status = 'ACCEPTED');
ANALYZE TABLE users, posts, post_skills, applications, room_members, posts_csv;
