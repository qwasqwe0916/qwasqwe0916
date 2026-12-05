# 🏫 Campus Teammate Matcher (교내 팀원 매칭 플랫폼)

서울과학기술대학교 학생들이 팀 프로젝트, 공모전, 스터디를 함께할 팀원을 모집하고 지원하는 교내 전용 웹 서비스입니다.
학교 이메일(`@seoultech.ac.kr`) 인증으로 재학생만 이용할 수 있고, 각 학생의 기술 스택과 GitHub 프로필을 보고 팀원을 찾을 수 있습니다.
수업 팀플처럼 정해진 사람끼리 조를 짜야 할 때는 **방**을 만들어, 교수님(방 관리자)이 팀 편성 현황을 한눈에 볼 수 있습니다.

---

## 1. 주요 기능

| 구분 | 기능 |
|---|---|
| 로그인 | 학교 이메일 아이디만 입력 → 메일로 받은 6자리 인증번호로 로그인 (처음이면 자동 가입) |
| 프로필 | 이름, 학과, GitHub 주소, 보유 기술 스택(정해진 목록에서 선택) 등록·수정, 회원 탈퇴 |
| 게시판 | 카테고리(공모전·스터디·팀 프로젝트)와 기술 스택으로 모집글 찾기, 필수/선택 기술 지정, 익명 글·익명 댓글 |
| 지원 | 지원 신청(한 글에 한 번), 작성자의 수락·거절, 지원자 기술 스택·프로필 확인, 마이페이지에서 지원 현황 확인 |
| 팀 | 수락한 지원자로 **팀 구성** → 팀원만 들어가는 **팀 페이지**(팀원 연락처, 카카오톡·디스코드 연락 링크, 팀 게시판), 팀 나가기 |
| 방 | 6자리 참여 코드로만 들어가는 방, 방 안의 모집글은 참여자에게만 공개, 한 방에서는 한 팀만, 팀 인원 범위·팀 구성 마감일 |
| 편성 현황 | 방 관리자가 팀별 팀원, 인원 부족 팀, 미편성 참여자를 확인하고 **CSV**로 내려받기 |

* 전체 요구사항(R1 ~ R36)과 각 규칙을 DB와 서버 중 어디에서 지키는지는 [`docs/requirements.md`](docs/requirements.md)에 정리되어 있습니다.
* 휴대폰 화면에서도 쓸 수 있게 만들었습니다.

---

## 2. 시스템 구성

### (1) 역할 분담
로그인은 외부 서비스인 **Supabase Auth**에 맡기고, 서비스의 모든 데이터는 **MySQL**에 저장합니다.

| 구분 | Supabase Auth | MySQL |
|---|---|---|
| 담당 | 이메일 인증번호(OTP) 발송, 로그인, 로그인 토큰(JWT) 발급 | 회원 프로필, 기술 스택, 방, 게시글, 댓글, 지원, 팀 게시판 등 모든 기능 데이터 |
| 비고 | Supabase DB에는 기능 데이터를 저장하지 않음 | 테이블 11개, 규칙은 제약조건(PK, FK, UNIQUE, CHECK, ENUM)과 트랜잭션으로 보장 |

### (2) 요청 흐름
```
[웹 브라우저 (React)]
   │  ① 학교 이메일로 로그인 ─────▶ [Supabase Auth]
   │  ◀────── 로그인 토큰(JWT) ────┘
   │
   │  ② /api 요청 + Authorization: Bearer <JWT>
   ▼
[백엔드 서버 (Express)]
   │  ③ JWT 검증 (Supabase)
   │  ④ 토큰의 사용자 ID(auth_uid)로 MySQL 조회·저장
   ▼
[MySQL]
```
* 브라우저는 MySQL에 직접 접근하지 않으며, 모든 데이터 요청은 백엔드 서버를 거칩니다.
* 서버는 요청마다 토큰을 검증하고, 화면이 보낸 사용자 ID는 믿지 않습니다.

### (3) 기술 스택
| 구분 | 사용 기술 |
|---|---|
| 프론트엔드 | React 19, React Router 7, Vite 8, Supabase JS |
| 백엔드 | Node.js, Express 5, mysql2 |
| 데이터베이스 | MySQL 8 (문자셋 utf8mb4) |
| 인증 | Supabase Auth (이메일 OTP) |

---

## 3. 데이터베이스

| 테이블 | 설명 |
|---|---|
| `users` | 회원. `auth_uid`로 Supabase 계정과 연결 |
| `categories` | 게시글 카테고리 (공모전, 스터디, 팀 프로젝트) |
| `skills` | 기술 스택 목록 |
| `user_skills` | 회원 ↔ 기술 스택 (다대다) |
| `rooms` | 방 (참여 코드, 팀 인원 범위, 팀 구성 마감일) |
| `room_members` | 방 ↔ 회원 (관리자 / 참여자) |
| `posts` | 모집글 (`room_id`가 NULL이면 전체 게시판), 팀 구성 시각, 연락 링크 |
| `post_skills` | 모집글 ↔ 기술 스택 (다대다, 필수/선택) |
| `comments` | 댓글 (익명 여부) |
| `applications` | 지원 (대기 / 수락 / 거절), `UNIQUE(post_id, user_id)`로 중복 지원 차단 |
| `team_messages` | 팀 게시판 글 |

* ER 다이어그램과 설계 결정: [`docs/erd.md`](docs/erd.md)
* 정규화 검토(1NF ~ 3NF): [`docs/normalization.md`](docs/normalization.md)
* 서버가 쓰는 주요 쿼리 모음: [`db/queries.sql`](db/queries.sql)
* 대량 데이터 성능 측정: [`db/benchmark/`](db/benchmark) (게시판 목록 복합 인덱스, 미편성 참여자 쿼리 개선)

---

## 4. 실행 방법

### (1) 준비물
* Node.js 22 이상 (Vite 8 요구사항), MySQL 8
* Supabase 프로젝트
  * **Authentication**에서 Email 로그인 사용
  * 메일 템플릿 중 **Confirm sign up**과 **Magic link** 템플릿 두 개 모두 링크 대신 인증번호(`{{ .Token }}`)가 보이게 수정
  * 메일 발송 한도가 작으므로 자체 SMTP(예: Gmail 앱 비밀번호) 연결 권장

### (2) 데이터베이스 만들기
```bash
mysql -u root -p < db/schema.sql
mysql -u root -p < db/seed.sql
mysql -u root -p < db/sample.sql
```
* `schema.sql`: DB와 테이블 생성 (⚠️ 다시 실행하면 기존 데이터가 모두 삭제됨)
* `seed.sql`: 카테고리, 기술 스택 목록
* `sample.sql`: 화면 확인용 샘플 데이터 (선택, 샘플 회원으로는 로그인할 수 없음)
* `demo.sql`: 시연용 데이터 (선택, `sample.sql` 대신 사용). 파일 맨 위에 적은 이메일로 처음 로그인하면 미리 만들어 둔 회원 정보에 자동으로 연결되어, 프로필 등록 없이 바로 모든 기능(내 글의 지원자, 구성된 팀, 관리하는 방 등)을 써 볼 수 있음

### (3) 환경 변수 파일 만들기
`server/.env.example`, `client/.env.example`을 각각 `.env`로 복사한 뒤 값을 채웁니다.

| 파일 | 값 | 어디서 찾나 |
|---|---|---|
| `server/.env` | `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY` | Supabase **Project Settings → API** |
| `server/.env` | `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_NAME` | 내 MySQL 접속 정보 (`DB_NAME=campus_matcher`) |
| `client/.env` | `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY` | 서버와 같은 URL, anon 키 |

* `SUPABASE_URL`은 `https://xxxx.supabase.co`까지만 적습니다. (뒤에 경로가 붙으면 로그인이 안 됨)
* `service_role` 키는 회원 탈퇴 때 Supabase 계정을 지우는 데만 쓰며, 서버의 `.env`에만 둡니다.
* `.env` 파일은 `.gitignore`에 들어 있어 저장소에 올라가지 않습니다.

### (4) 서버와 화면 실행
터미널 두 개에서 각각 실행합니다.

```bash
cd server && npm install && npm run dev
```

```bash
cd client && npm install && npm run dev
```

* 브라우저에서 `http://localhost:5173` 접속
* 화면은 `/api`로 요청하고, Vite 개발 서버가 이를 백엔드(`localhost:3000`)로 전달합니다.

### (5) 휴대폰으로 접속하기 (선택)
1. 휴대폰을 PC와 같은 와이파이에 연결합니다.
2. `client`의 `npm run dev` 출력에 나오는 `Network: http://192.168.x.x:5173` 주소로 접속합니다.
3. Windows에서 방화벽 허용 창이 뜨면 허용합니다.

### (6) 개발용 테스트 계정 (선택)
`npm run dev`로 실행하면 로그인 화면 아래에 **"개발용: 테스트 계정으로 로그인"**이 보입니다. 메일 없이 이메일 + 비밀번호로 로그인할 수 있습니다.
* Supabase **Authentication → Users → Add user → Create new user**에서 `@seoultech.ac.kr` 이메일과 비밀번호로 만들고, **Auto Confirm User**를 체크합니다.
* 테스트 계정으로 회원 탈퇴를 하면 Supabase 계정도 삭제되므로 다시 만들어야 합니다.

### (7) 인터넷에 배포하기 (Railway)
서버가 빌드된 화면(`client/dist`)도 함께 제공하므로, **서버 1개 + MySQL 1개**만 올리면 됩니다.

1. [Railway](https://railway.com)에 GitHub 계정으로 가입 → **New Project → Deploy from GitHub repo**에서 이 저장소 선택
2. 같은 프로젝트에서 **+ New → Database → MySQL** 추가
3. 앱 서비스의 **Variables**에 아래 값 입력 (`${{MySQL.…}}`는 Railway가 MySQL 접속 정보로 바꿔 줌)

   | 변수 | 값 |
   |---|---|
   | `DB_HOST` / `DB_PORT` / `DB_USER` / `DB_PASSWORD` | `${{MySQL.MYSQLHOST}}` / `${{MySQL.MYSQLPORT}}` / `${{MySQL.MYSQLUSER}}` / `${{MySQL.MYSQLPASSWORD}}` |
   | `DB_NAME` | `campus_matcher` |
   | `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY` | `server/.env`와 같은 값 |
   | `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY` | `client/.env`와 같은 값 (화면을 빌드할 때 사용) |
   | `VITE_ENABLE_TEST_LOGIN` | (선택) `true`로 하면 로그인 화면에 비밀번호 테스트 계정 로그인을 보여줌 |

4. 앱 서비스의 **Settings → Networking → Generate Domain**으로 인터넷 주소 만들기
5. MySQL 서비스의 **Connect → Public Network**에 나오는 주소·포트로 내 PC에서 테이블과 데이터 넣기
   ```bash
   mysql -h <주소> -P <포트> -u root -p < db/schema.sql
   ```
   이어서 `db/seed.sql`, `db/demo.sql`(또는 `sample.sql`)도 같은 방법으로 실행합니다.

* 루트의 `package.json`이 빌드(`npm run build`: 서버·화면 설치 + 화면 빌드)와 실행(`npm start`) 명령을 알려 줍니다.
* 변수를 바꾼 뒤에는 **Redeploy**해야 반영됩니다. (`VITE_`로 시작하는 값은 화면을 다시 빌드해야 바뀜)

---

## 5. 폴더 구조

```
├── client/                 화면 (React + Vite)
│   └── src/
│       ├── pages/          화면 단위 (게시판, 글 상세, 방, 팀 페이지, 마이페이지 등)
│       ├── components/     지원, 지원자 관리, 댓글, 편성 현황, 기술 선택 등
│       ├── auth/           로그인 상태 관리
│       └── lib/            API 호출, Supabase 연결, 날짜 표시
├── server/                 백엔드 (Express)
│   └── src/
│       ├── routes/         API (/api/me, posts, comments, applications, teams, rooms ...)
│       └── middleware/     로그인 토큰 검증
├── db/                     schema.sql, seed.sql, sample.sql, demo.sql, queries.sql, benchmark/
├── docs/                   요구사항, ERD, 정규화 문서
├── log/                    날짜별 작업 기록
└── SCHEDULE.md             일정 계획과 실제 진행 기록
```

---

## 6. 문서 안내

| 문서 | 내용 |
|---|---|
| [`docs/requirements.md`](docs/requirements.md) | 사용자 유형, 기능 요구사항(R1 ~ R36), 비기능 요구사항, 제외 범위 |
| [`docs/erd.md`](docs/erd.md) | ER 다이어그램, 테이블별 컬럼, 설계 결정 |
| [`docs/normalization.md`](docs/normalization.md) | 1NF ~ 3NF 정규화 검토 |
| [`SCHEDULE.md`](SCHEDULE.md) | 단계별 일정과 실제 진행 기록 |
| [`log/`](log) | 날짜별 작업 내용, 발생한 문제와 해결 방법 |

---

## 7. 유의 사항
* **인증 메일:** 학교 메일에서 스팸함으로 갈 수 있으니 스팸함도 확인합니다.
* **키 관리:** `service_role` 키와 MySQL 접속 정보는 서버의 `.env`에만 두고, 화면에는 `anon` 키만 사용합니다.
* **한글:** DB와 SQL 파일은 `utf8mb4`를 사용합니다. 한글이 깨지면 SQL 파일 맨 위의 `SET NAMES utf8mb4;`가 실행되었는지 확인합니다.
