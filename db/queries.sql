-- =============================================================
-- Campus Teammate Matcher - representative queries (queries.sql)
-- Main queries used by the server, collected in one file for checking.
-- Run after schema.sql, seed.sql, sample.sql:  mysql -u root -p -t --force < db/queries.sql
-- Statements in part (6) are expected to FAIL (constraint demonstrations).
-- =============================================================
SET NAMES utf8mb4;
USE campus_matcher;

-- (1) Applicant list with every skill of each applicant (M:N join, R20)
SELECT a.application_id, u.name, a.status,
       GROUP_CONCAT(s.name ORDER BY s.name SEPARATOR ', ') AS skills
FROM applications a
JOIN users u            ON u.user_id = a.user_id
LEFT JOIN user_skills us ON us.user_id = u.user_id
LEFT JOIN skills s       ON s.skill_id = us.skill_id
WHERE a.post_id = 1
GROUP BY a.application_id, u.name, a.status;

-- (2) Global board filtered by skill (posts requiring MySQL), newest first (R12)
SELECT p.post_id, p.title, p.status
FROM posts p
WHERE p.room_id IS NULL
  AND EXISTS (SELECT 1 FROM post_skills ps
              JOIN skills s ON s.skill_id = ps.skill_id
              WHERE ps.post_id = p.post_id AND s.name = 'MySQL')
ORDER BY p.created_at DESC, p.post_id DESC;

-- (3) My page: application counts per post written by user 1 (LEFT JOIN + GROUP BY)
SELECT p.post_id, p.title,
       COUNT(a.application_id)              AS total,
       COALESCE(SUM(a.status = 'PENDING'), 0)  AS pending,
       COALESCE(SUM(a.status = 'ACCEPTED'), 0) AS accepted
FROM posts p
LEFT JOIN applications a ON a.post_id = p.post_id
WHERE p.user_id = 1 AND p.room_id IS NULL
GROUP BY p.post_id, p.title;

-- (4) Room status board: participants without a team in room 1 (R34)
SELECT u.user_id, u.name, u.email
FROM room_members m JOIN users u ON u.user_id = m.user_id
WHERE m.room_id = 1 AND m.role = 'MEMBER'
  AND m.user_id NOT IN (
    SELECT p.user_id FROM posts p
    WHERE p.room_id = 1 AND p.team_formed_at IS NOT NULL
    UNION
    SELECT a.user_id FROM posts p
    JOIN applications a ON a.post_id = p.post_id AND a.status = 'ACCEPTED'
    WHERE p.room_id = 1 AND p.team_formed_at IS NOT NULL);

-- (5) Team formation as one transaction (R27): lock, form, auto-reject pending (rolled back for the demo)
START TRANSACTION;
SELECT team_formed_at FROM posts WHERE post_id = 1 FOR UPDATE;
UPDATE posts SET team_formed_at = NOW(), status = 'CLOSED' WHERE post_id = 1;
UPDATE applications SET status = 'REJECTED' WHERE post_id = 1 AND status = 'PENDING';
SELECT application_id, user_id, status FROM applications WHERE post_id = 1;
ROLLBACK;

-- (6) Constraint demonstrations (each statement must fail)
INSERT INTO applications (post_id, user_id) VALUES (1, 2);              -- UNIQUE(post_id, user_id): duplicate application
INSERT INTO posts (user_id, category_id, title, content, recruit_count)
VALUES (1, 1, 'x', 'x', 0);                                              -- CHECK(recruit_count >= 1)
INSERT INTO posts (user_id, category_id, title, content, recruit_count)
VALUES (999, 1, 'x', 'x', 1);                                            -- FK: user 999 does not exist
UPDATE applications SET status = 'CANCELLED' WHERE application_id = 1;   -- ENUM: invalid status
INSERT INTO rooms (name, join_code, min_team_size, max_team_size, created_by)
VALUES ('x', 'ZZZZZZ', 4, 3, 1);                                         -- CHECK(max_team_size >= min_team_size)

-- (7) ON DELETE CASCADE: deleting post 1 removes its skills, comments and applications (rolled back)
START TRANSACTION;
DELETE FROM posts WHERE post_id = 1;
SELECT (SELECT COUNT(*) FROM post_skills  WHERE post_id = 1) AS post_skills,
       (SELECT COUNT(*) FROM comments     WHERE post_id = 1) AS comments,
       (SELECT COUNT(*) FROM applications WHERE post_id = 1) AS applications;
ROLLBACK;
