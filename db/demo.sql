-- =============================================================
-- Campus Teammate Matcher - 시연용 데이터 (demo.sql)
--
-- 교수님이 본인 학교 메일로 처음 로그인하자마자 모든 기능을 써 볼 수 있게 채운 데이터다.
-- 교수님 회원 정보(user_id 1)를 이메일로 미리 만들어 두고, 처음 로그인할 때 서버가
-- 같은 이메일의 회원에 자동으로 연결한다 (auth_uid가 'pending'으로 시작하는 회원만).
-- 그래서 프로필 등록 화면 없이 바로 아래 상태에서 시작한다.
--   * 내가 쓴 글에 지원자가 있음 → 수락·거절하고 [팀 구성하기]까지 해 볼 수 있음
--   * 이미 구성된 팀 2개(내가 팀장 / 내가 팀원) → 팀 페이지, 연락 링크, 팀 게시판
--   * 내 지원 현황: 대기 / 수락 / 거절
--   * 익명 글·익명 댓글, 마감일이 지난 글, 모집완료 글
--   * 내가 관리자인 방(수업 방) → 편성 현황(인원 부족 팀, 미편성 참여자), CSV, 설정
--   * 내가 참여자인 방 → 방 글 지원, 방 글쓰기
--
-- 실행 순서 (빈 DB 기준):
--   1) 아래 @prof_email, @prof_name, @prof_dept 를 교수님 정보로 바꾼다
--   2) mysql -u root -p < db/schema.sql
--      mysql -u root -p < db/seed.sql
--      mysql -u root -p < db/demo.sql
--   ※ sample.sql 과 함께 실행하지 않는다 (ID가 겹침)
--   ※ 가상 학생들(user_id 2 ~ 13)은 로그인할 수 없는 화면용 회원이다
--   ※ 처음 상태로 되돌리려면 위 3개를 다시 실행한다
-- =============================================================

-- 한글이 깨지지 않도록 접속 문자셋을 먼저 utf8mb4로 지정 (아래 이름에 한글이 들어가므로)
SET NAMES utf8mb4;

-- ▼ 교수님 정보 (이메일은 교수님이 로그인할 학교 메일과 똑같이)
SET @prof_email = 'professor@seoultech.ac.kr';
SET @prof_name  = '교수님';
SET @prof_dept  = '컴퓨터공학과';

USE campus_matcher;

-- -------------------------------------------------------------
-- 회원: 교수님 1명(첫 로그인 때 연결) + 가상 학생 12명
-- -------------------------------------------------------------
INSERT INTO users (user_id, auth_uid, email, name, department, github_url) VALUES
  (1,  'pending0-0000-0000-0000-000000000001', LOWER(TRIM(@prof_email)), @prof_name, @prof_dept, NULL),
  (2,  'demo0000-0000-0000-0000-000000000002', 'demo.seojun@seoultech.ac.kr',   '이서준', '컴퓨터공학과',       'https://github.com/demo-seojun'),
  (3,  'demo0000-0000-0000-0000-000000000003', 'demo.haeun@seoultech.ac.kr',    '박하은', '산업디자인학과',     NULL),
  (4,  'demo0000-0000-0000-0000-000000000004', 'demo.minjun@seoultech.ac.kr',   '최민준', '전자IT미디어공학과', 'https://github.com/demo-minjun'),
  (5,  'demo0000-0000-0000-0000-000000000005', 'demo.sua@seoultech.ac.kr',      '정수아', '컴퓨터공학과',       'https://github.com/demo-sua'),
  (6,  'demo0000-0000-0000-0000-000000000006', 'demo.doyun@seoultech.ac.kr',    '강도윤', '기계시스템디자인공학과', NULL),
  (7,  'demo0000-0000-0000-0000-000000000007', 'demo.jiwoo@seoultech.ac.kr',    '윤지우', '컴퓨터공학과',       'https://github.com/demo-jiwoo'),
  (8,  'demo0000-0000-0000-0000-000000000008', 'demo.yerin@seoultech.ac.kr',    '임예린', '데이터사이언스학과', 'https://github.com/demo-yerin'),
  (9,  'demo0000-0000-0000-0000-000000000009', 'demo.jiho@seoultech.ac.kr',     '한지호', '컴퓨터공학과',       'https://github.com/demo-jiho'),
  (10, 'demo0000-0000-0000-0000-000000000010', 'demo.seoyeon@seoultech.ac.kr',  '오서연', '경영학과',           NULL),
  (11, 'demo0000-0000-0000-0000-000000000011', 'demo.woojin@seoultech.ac.kr',   '신우진', '전기정보공학과',     'https://github.com/demo-woojin'),
  (12, 'demo0000-0000-0000-0000-000000000012', 'demo.chaewon@seoultech.ac.kr',  '문채원', '컴퓨터공학과',       'https://github.com/demo-chaewon'),
  (13, 'demo0000-0000-0000-0000-000000000013', 'demo.hyunwoo@seoultech.ac.kr',  '장현우', '컴퓨터공학과',       NULL);

INSERT INTO user_skills (user_id, skill_id)
SELECT x.user_id, s.skill_id
FROM (
  SELECT 1 AS user_id, 'React' AS name UNION ALL SELECT 1, 'JavaScript' UNION ALL SELECT 1, 'Node.js' UNION ALL SELECT 1, 'MySQL' UNION ALL SELECT 1, 'Git'
  UNION ALL SELECT 2, 'Java' UNION ALL SELECT 2, 'Spring' UNION ALL SELECT 2, 'MySQL' UNION ALL SELECT 2, 'Git'
  UNION ALL SELECT 3, 'Figma' UNION ALL SELECT 3, 'HTML/CSS'
  UNION ALL SELECT 4, 'React' UNION ALL SELECT 4, 'TypeScript' UNION ALL SELECT 4, 'Next.js'
  UNION ALL SELECT 5, 'Python' UNION ALL SELECT 5, 'Django' UNION ALL SELECT 5, 'MySQL'
  UNION ALL SELECT 6, 'C' UNION ALL SELECT 6, 'C++' UNION ALL SELECT 6, 'Python'
  UNION ALL SELECT 7, 'Kotlin' UNION ALL SELECT 7, 'Android' UNION ALL SELECT 7, 'Git'
  UNION ALL SELECT 8, 'Python' UNION ALL SELECT 8, 'MySQL' UNION ALL SELECT 8, 'AWS'
  UNION ALL SELECT 9, 'JavaScript' UNION ALL SELECT 9, 'React' UNION ALL SELECT 9, 'Node.js'
  UNION ALL SELECT 10, 'Figma'
  UNION ALL SELECT 11, 'Java' UNION ALL SELECT 11, 'Spring' UNION ALL SELECT 11, 'AWS'
  UNION ALL SELECT 12, 'Swift' UNION ALL SELECT 12, 'iOS' UNION ALL SELECT 12, 'Figma'
  UNION ALL SELECT 13, 'JavaScript' UNION ALL SELECT 13, 'Vue' UNION ALL SELECT 13, 'HTML/CSS'
) x JOIN skills s ON s.name = x.name;

SET @contest = (SELECT category_id FROM categories WHERE name = '공모전');
SET @study   = (SELECT category_id FROM categories WHERE name = '스터디');
SET @project = (SELECT category_id FROM categories WHERE name = '팀 프로젝트');

-- -------------------------------------------------------------
-- 전체 게시판 글 10개
-- -------------------------------------------------------------
INSERT INTO posts (post_id, user_id, room_id, category_id, title, content, recruit_count, deadline, status, is_anonymous, contact_link, team_formed_at, created_at) VALUES
  -- 1: 교수님의 글. 지원자 4명(수락 1, 대기 3) → 수락 후 팀 구성해 보기
  (1, 1, NULL, @contest, '교내 해커톤 웹 서비스 팀원 모집',
   '12월 교내 해커톤에 함께 나갈 팀원을 찾습니다.\n주제는 "캠퍼스 생활 편의 서비스"이고, React + Node.js로 웹 서비스를 만들 예정입니다.\n\n- 프론트엔드 1명, 디자이너 1명, 백엔드 1명\n- 주 1회 대면 회의 (나머지는 온라인)',
   3, CURDATE() + INTERVAL 12 DAY, 'OPEN', FALSE, 'https://open.kakao.com/o/demoHackathon', NULL, NOW() - INTERVAL 5 HOUR),
  -- 2: 교수님의 글. 이미 팀 구성됨 (팀장)
  (2, 1, NULL, @study, 'SQL 실전 문제 스터디 (팀 구성 완료)',
   '매주 목요일 저녁 7시, SQL 문제를 함께 풀고 서로 쿼리를 리뷰합니다.\nJOIN, 서브쿼리, 집계 함수 위주로 진행합니다.',
   2, CURDATE() + INTERVAL 3 DAY, 'CLOSED', FALSE, 'https://discord.gg/demoSqlStudy', NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 4 DAY),
  -- 3: 교수님 계정이 지원 (대기)
  (3, 8, NULL, @contest, '공공데이터 활용 분석 공모전 팀원 구합니다',
   '서울시 공공데이터로 대중교통 혼잡도를 분석하는 공모전입니다.\n데이터 수집·DB 설계 담당 1명, 시각화 담당 1명을 구합니다.',
   2, CURDATE() + INTERVAL 20 DAY, 'OPEN', FALSE, NULL, NULL, NOW() - INTERVAL 1 DAY),
  -- 4: 교수님 계정이 팀원으로 들어간 팀 (팀 구성됨)
  (4, 7, NULL, @project, '캡스톤 디자인 안드로이드 앱 팀원 모집',
   '교내 분실물 찾기 안드로이드 앱을 만듭니다.\n앱은 Kotlin, 서버는 Node.js로 계획하고 있습니다.',
   3, NULL, 'CLOSED', FALSE, 'https://open.kakao.com/o/demoCapstone', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 6 DAY),
  -- 5: 교수님 계정이 지원했지만 거절됨, 작성자가 모집완료로 바꿈
  (5, 6, NULL, @study, '알고리즘 코딩테스트 스터디',
   '백준 골드 문제를 주 5개씩 풀고 일요일에 온라인으로 풀이를 공유합니다.',
   3, NULL, 'CLOSED', FALSE, NULL, NULL, NOW() - INTERVAL 7 DAY),
  -- 6: 익명 글 (작성자 이름 대신 "익명", 학과만 공개)
  (6, 10, NULL, @study, '토익 900 목표 아침 스터디',
   '평일 오전 8시에 학교 도서관에서 모의고사를 풀고 오답을 정리합니다.\n부담 없이 지원해 주세요.',
   4, NULL, 'OPEN', TRUE, NULL, NULL, NOW() - INTERVAL 8 HOUR),
  -- 7: 마감일이 지난 글
  (7, 11, NULL, @contest, '클라우드 서비스 아이디어 공모전',
   'AWS를 활용한 서비스 아이디어 공모전입니다. 기획서 작성 위주로 진행합니다.',
   2, CURDATE() - INTERVAL 3 DAY, 'OPEN', FALSE, NULL, NULL, NOW() - INTERVAL 10 DAY),
  (8, 2, NULL, @project, 'Spring 백엔드 + React 프론트 팀원 구해요',
   '학과 수업 일정 공유 서비스를 만들고 있습니다.\n백엔드(Spring) 1명, 프론트엔드(React) 1명을 구합니다.',
   2, CURDATE() + INTERVAL 9 DAY, 'OPEN', FALSE, NULL, NULL, NOW() - INTERVAL 2 HOUR),
  (9, 12, NULL, @contest, 'iOS 앱 공모전 디자이너 구합니다',
   '캠퍼스 맛집 지도 iOS 앱으로 공모전에 나갑니다. UI 디자인을 맡아 주실 분을 찾아요.',
   1, CURDATE() + INTERVAL 14 DAY, 'OPEN', FALSE, NULL, NULL, NOW() - INTERVAL 30 MINUTE),
  (10, 5, NULL, @study, '파이썬 데이터 분석 입문 스터디',
   'pandas와 시각화 기초를 함께 공부합니다. 비전공자도 환영합니다.',
   5, NULL, 'OPEN', FALSE, NULL, NULL, NOW() - INTERVAL 2 DAY);

-- -------------------------------------------------------------
-- 방 2개
-- 1: 교수님 계정이 관리자 (수업 방) / 2: 교수님 계정이 참여자
-- -------------------------------------------------------------
INSERT INTO rooms (room_id, name, description, join_code, min_team_size, max_team_size, team_deadline, created_by) VALUES
  (1, '데이터베이스 2분반 텀프로젝트', '3 ~ 4명으로 팀을 구성해 주세요. 팀 구성 마감일 전까지 팀을 확정해야 합니다.', 'DBTP26', 3, 4, CURDATE() + INTERVAL 7 DAY, 1),
  (2, '웹프로그래밍 기말 팀플', '2 ~ 3명이 한 팀입니다. 주제는 자유입니다.', 'WEBP26', 2, 3, CURDATE() + INTERVAL 10 DAY, 12);

INSERT INTO room_members (room_id, user_id, role) VALUES
  (1, 1, 'MANAGER'), (1, 2, 'MEMBER'), (1, 3, 'MEMBER'), (1, 4, 'MEMBER'), (1, 5, 'MEMBER'), (1, 6, 'MEMBER'),
  (1, 7, 'MEMBER'), (1, 8, 'MEMBER'), (1, 9, 'MEMBER'), (1, 10, 'MEMBER'), (1, 11, 'MEMBER'),
  (2, 12, 'MANAGER'), (2, 1, 'MEMBER'), (2, 9, 'MEMBER'), (2, 13, 'MEMBER');

-- 방 글 (카테고리는 항상 "팀 프로젝트", 익명 불가)
INSERT INTO posts (post_id, user_id, room_id, category_id, title, content, recruit_count, deadline, status, is_anonymous, contact_link, team_formed_at, created_at) VALUES
  -- 방 1: 팀 3명 구성 완료
  (11, 2, 1, @project, '온라인 수강신청 DB 설계 팀', '수강신청 시스템의 ERD와 트랜잭션 처리를 다룹니다.', 3, NULL, 'CLOSED', FALSE, NULL, NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 3 DAY),
  -- 방 1: 팀 2명 구성 (최소 3명보다 적음 → 편성 현황에 "인원 부족")
  (12, 5, 1, @project, '동아리 관리 시스템 DB 팀', '동아리 회원·회비·행사 관리를 DB로 설계합니다.', 3, NULL, 'CLOSED', FALSE, NULL, NOW() - INTERVAL 20 HOUR, NOW() - INTERVAL 2 DAY),
  -- 방 1: 아직 모집 중
  (13, 7, 1, @project, '중고거래 플랫폼 DB 같이 만들 분', '거래·채팅·후기 테이블을 설계해 보려고 합니다. 2명 더 구해요.', 3, NULL, 'OPEN', FALSE, NULL, NULL, NOW() - INTERVAL 6 HOUR),
  -- 방 2: 모집 중 (교수님 계정이 지원해 볼 수 있음)
  (14, 9, 2, @project, 'React 쇼핑몰 클론 팀원 구해요', 'React로 쇼핑몰 화면을 클론 코딩합니다. 장바구니·주문 기능까지 목표입니다.', 2, NULL, 'OPEN', FALSE, NULL, NULL, NOW() - INTERVAL 4 HOUR);

-- -------------------------------------------------------------
-- 게시글 요구 기술 (is_required: TRUE 필수, FALSE 선택)
-- -------------------------------------------------------------
INSERT INTO post_skills (post_id, skill_id, is_required)
SELECT x.post_id, s.skill_id, x.req
FROM (
  SELECT 1 AS post_id, 'React' AS name, TRUE AS req UNION ALL SELECT 1, 'Node.js', TRUE UNION ALL SELECT 1, 'Figma', FALSE
  UNION ALL SELECT 2, 'MySQL', TRUE
  UNION ALL SELECT 3, 'Python', TRUE UNION ALL SELECT 3, 'MySQL', FALSE UNION ALL SELECT 3, 'AWS', FALSE
  UNION ALL SELECT 4, 'Kotlin', TRUE UNION ALL SELECT 4, 'Android', TRUE UNION ALL SELECT 4, 'Node.js', FALSE
  UNION ALL SELECT 5, 'C++', TRUE UNION ALL SELECT 5, 'Python', FALSE
  UNION ALL SELECT 7, 'AWS', TRUE
  UNION ALL SELECT 8, 'Java', TRUE UNION ALL SELECT 8, 'Spring', TRUE UNION ALL SELECT 8, 'React', FALSE
  UNION ALL SELECT 9, 'Swift', TRUE UNION ALL SELECT 9, 'Figma', TRUE
  UNION ALL SELECT 10, 'Python', TRUE
  UNION ALL SELECT 11, 'MySQL', TRUE
  UNION ALL SELECT 12, 'MySQL', TRUE UNION ALL SELECT 12, 'Python', FALSE
  UNION ALL SELECT 13, 'MySQL', TRUE
  UNION ALL SELECT 14, 'React', TRUE UNION ALL SELECT 14, 'JavaScript', FALSE
) x JOIN skills s ON s.name = x.name;

-- -------------------------------------------------------------
-- 지원 내역
-- -------------------------------------------------------------
INSERT INTO applications (post_id, user_id, status, message, applied_at) VALUES
  -- 1번 글(교수님 계정): 수락 1, 대기 3 → 모집 3명이라 2명 더 수락 가능
  (1, 9,  'ACCEPTED', 'React·Node.js로 동아리 홈페이지를 만든 경험이 있습니다. 백엔드도 가능합니다.', NOW() - INTERVAL 4 HOUR),
  (1, 3,  'PENDING',  'UI 디자인 담당으로 지원합니다. Figma로 작업한 화면을 보여드릴 수 있어요.',     NOW() - INTERVAL 3 HOUR),
  (1, 4,  'PENDING',  '프론트엔드 경험 1년, TypeScript와 Next.js도 다룰 수 있습니다.',               NOW() - INTERVAL 2 HOUR),
  (1, 13, 'PENDING',  NULL,                                                                          NOW() - INTERVAL 1 HOUR),
  -- 2번 글(교수님 계정, 팀 구성 완료): 수락 2, 팀 구성 때 자동 거절 1
  (2, 5,  'ACCEPTED', '쿼리 리뷰 방식이 좋아서 지원합니다.', NOW() - INTERVAL 3 DAY),
  (2, 8,  'ACCEPTED', NULL,                                  NOW() - INTERVAL 3 DAY),
  (2, 13, 'REJECTED', '저도 참여하고 싶습니다!',             NOW() - INTERVAL 2 DAY - INTERVAL 2 HOUR),
  -- 교수님 계정의 지원: 대기 / 수락(팀 구성됨) / 거절
  (3, 1,  'PENDING',  '데이터 수집과 MySQL 설계를 맡고 싶습니다.', NOW() - INTERVAL 20 HOUR),
  (3, 6,  'PENDING',  NULL,                                         NOW() - INTERVAL 10 HOUR),
  (4, 1,  'ACCEPTED', '서버(Node.js)를 맡을 수 있습니다.',         NOW() - INTERVAL 5 DAY),
  (4, 11, 'ACCEPTED', '앱 개발 경험은 적지만 열심히 하겠습니다.',   NOW() - INTERVAL 5 DAY),
  (5, 1,  'REJECTED', '꾸준히 참여하겠습니다.',                     NOW() - INTERVAL 6 DAY),
  (5, 2,  'ACCEPTED', NULL,                                         NOW() - INTERVAL 6 DAY),
  (8, 4,  'PENDING',  'React 프론트엔드로 지원합니다.',             NOW() - INTERVAL 1 HOUR),
  -- 방 1
  (11, 3, 'ACCEPTED', NULL, NOW() - INTERVAL 2 DAY),
  (11, 4, 'ACCEPTED', NULL, NOW() - INTERVAL 2 DAY),
  (12, 6, 'ACCEPTED', NULL, NOW() - INTERVAL 1 DAY),
  (13, 8, 'PENDING',  '거래 테이블 설계를 해 보고 싶어요.', NOW() - INTERVAL 5 HOUR),
  -- 방 2
  (14, 13, 'PENDING', NULL, NOW() - INTERVAL 3 HOUR);

-- -------------------------------------------------------------
-- 댓글 (익명 글 작성자가 자기 글에 단 댓글은 항상 익명)
-- -------------------------------------------------------------
INSERT INTO comments (post_id, user_id, content, is_anonymous, created_at) VALUES
  (1, 4,  '회의는 어디서 하나요?', FALSE, NOW() - INTERVAL 150 MINUTE),
  (1, 1,  '학교 미래관 스터디룸에서 할 예정입니다.', FALSE, NOW() - INTERVAL 140 MINUTE),
  (6, 3,  '평일 매일 하는 건가요?', FALSE, NOW() - INTERVAL 7 HOUR),
  (6, 10, '네, 평일 매일 오전 8시입니다. 빠지는 날은 미리 말해 주시면 돼요.', TRUE, NOW() - INTERVAL 6 HOUR),
  (6, 12, '점수가 낮아도 참여할 수 있을까요?', TRUE, NOW() - INTERVAL 5 HOUR),
  (8, 1,  '프론트는 React로 하시는 거죠?', FALSE, NOW() - INTERVAL 90 MINUTE),
  (8, 2,  '네, React + TypeScript로 하려고 합니다.', FALSE, NOW() - INTERVAL 80 MINUTE),
  (10, 6, '비전공자인데 처음부터 따라갈 수 있을까요?', FALSE, NOW() - INTERVAL 1 DAY),
  (13, 9, 'ERD는 같이 그리나요?', FALSE, NOW() - INTERVAL 5 HOUR),
  (13, 7, '네, 첫 모임에서 같이 그려요.', FALSE, NOW() - INTERVAL 4 HOUR),
  (13, 1, '팀 구성 마감일 전까지 팀을 확정해 주세요.', FALSE, NOW() - INTERVAL 3 HOUR);

-- -------------------------------------------------------------
-- 팀 게시판 (팀원만 보임)
-- -------------------------------------------------------------
INSERT INTO team_messages (post_id, user_id, content, created_at) VALUES
  (2, 1, '첫 모임은 이번 주 목요일 7시, 디스코드에서 할게요.', NOW() - INTERVAL 40 HOUR),
  (2, 5, '좋아요! 문제는 제가 5개 골라 올게요.', NOW() - INTERVAL 39 HOUR),
  (2, 8, '참석합니다. 지난주 문제 풀이도 공유할게요.', NOW() - INTERVAL 30 HOUR),
  (4, 7, '역할 분담: 앱 화면은 제가, 서버는 Node.js 담당, 지도 기능은 신우진 님이 맡아요.', NOW() - INTERVAL 60 HOUR),
  (4, 1, '서버 API 목록 초안 올려 둘게요.', NOW() - INTERVAL 50 HOUR),
  (4, 11, '지도 API 키 발급 받았습니다.', NOW() - INTERVAL 20 HOUR);

-- 작성 시각을 과거로 넣었으므로 수정 시각도 같게 맞춘다 (화면에 "수정" 표시가 붙지 않게)
UPDATE posts SET updated_at = created_at;

-- 다음 자동 번호가 이어지도록 (ID를 직접 넣었으므로)
ALTER TABLE users AUTO_INCREMENT = 100;
ALTER TABLE posts AUTO_INCREMENT = 100;
ALTER TABLE rooms AUTO_INCREMENT = 100;
