# 🏫 Campus Teammate Matcher (교내 팀원 매칭 플랫폼)

서울과학기술대학교 학생들이 팀 프로젝트, 공모전, 스터디를 함께할 팀원을 모집하고 지원하는 교내 전용 웹 서비스입니다.
학교 이메일(`@seoultech.ac.kr`) 인증으로 재학생만 이용할 수 있고, 각 학생의 기술 스택과 GitHub 프로필을 보고 팀원을 찾을 수 있습니다.
수업 팀플처럼 정해진 사람끼리 조를 짜야 할 때는 **방**을 만들어, 교수님(방 관리자)이 팀 편성 현황을 한눈에 볼 수 있습니다.

---

## 0. 바로 사용해 보기 (시연 안내)

### 🔗 사이트 주소: https://campus-teammate-matcher.up.railway.app

설치 없이 위 주소로 접속하면 됩니다. PC와 휴대폰 브라우저에서 모두 쓸 수 있습니다.

### (1) 가입하기 (1분)
1. 오른쪽 위 **로그인**을 누릅니다.
2. 학교 메일의 **@ 앞부분**만 입력합니다. (예: 메일이 `hong@seoultech.ac.kr`이면 `hong`. `@seoultech.ac.kr`은 자동으로 붙습니다)
3. **인증번호 받기** → 학교 메일로 온 **6자리 숫자** 입력 → **로그인**을 누릅니다. (메일이 안 보이면 스팸함을 확인해 주세요)
4. 처음이면 프로필 화면이 나옵니다. **이름**(필수), 학과·GitHub 주소·기술 스택(선택)을 입력하고 **등록하기**를 누르면 가입이 끝납니다.

### (2) 미리 들어 있는 시연 데이터
가상 학생들이 쓴 글·댓글·지원·팀과 방 2개가 들어 있어서, 가입하자마자 아래 기능을 바로 해 볼 수 있습니다. (가상 학생 계정으로는 로그인할 수 없습니다)

**전체 게시판 글 10개**

| 글 | 상태 | 확인할 수 있는 것 |
|---|---|---|
| 교내 해커톤 웹 서비스 팀원 모집 | 모집중 | 필수/선택 기술, 댓글, 연락 링크, **지원하기** |
| Spring 백엔드 + React 프론트 팀원 구해요 | 모집중 | 댓글, **지원하기** |
| 공공데이터 활용 분석 공모전 팀원 구합니다 | 모집중 | **지원하기** |
| iOS 앱 공모전 디자이너 구합니다 | 모집중 | **지원하기** (모집 1명) |
| 파이썬 데이터 분석 입문 스터디 | 모집중 | 댓글, **지원하기** |
| 토익 900 목표 아침 스터디 | 모집중 | **익명 글**(작성자 이름 숨김), **익명 댓글** |
| 클라우드 서비스 아이디어 공모전 | 마감일 지남 | 지원 불가 안내 |
| SQL 실전 문제 스터디 | 모집완료 (팀 구성 완료) | 팀이 꾸려진 글, 지원 불가 |
| 캡스톤 디자인 안드로이드 앱 팀원 모집 | 모집완료 (팀 구성 완료) | 팀이 꾸려진 글, 지원 불가 |
| 알고리즘 코딩테스트 스터디 | 모집완료 | 작성자가 모집완료로 바꾼 글, 지원 불가 |

**방 2개 (참여 코드로만 들어갈 수 있음)**

| 방 이름 | 참여 코드 | 팀 인원 | 방 안의 글 |
|---|---|---|---|
| 데이터베이스 2분반 텀프로젝트 | **`DBTP26`** | 3 ~ 4명 | 3개 (모집중 1개: "중고거래 플랫폼 DB 같이 만들 분", 팀 구성 완료 2개) |
| 웹프로그래밍 기말 팀플 | **`WEBP26`** | 2 ~ 3명 | 1개 (모집중: "React 쇼핑몰 클론 팀원 구해요") |

* 두 방 모두 팀 구성 마감일은 사이트를 처음 연 날부터 약 2주 뒤입니다.

### (3) 순서대로 해 보기
| 순서 | 할 일 | 어디서 |
|---|---|---|
| 1 | 게시판 둘러보기: 카테고리(공모전·스터디·팀 프로젝트), 기술 스택 필터, **모집중만 보기** | 첫 화면 |
| 2 | 글을 눌러 상세 보기 → 작성자 이름을 눌러 **작성자 프로필**(학과, 기술 스택) 보기 | 글 상세 |
| 3 | **댓글** 쓰기 (익명 체크 가능) → 내 댓글 삭제 | 글 상세 아래 |
| 4 | 모집중인 글에서 지원 메시지를 쓰고 **지원하기** | 글 상세 |
| 5 | 지원한 글이 **대기** 상태로 보이는지 확인 → **지원 취소** | **마이페이지 → 내 지원 현황** |
| 6 | 마감일이 지난 글, 팀 구성이 끝난 글에는 지원할 수 없는지 확인 | 글 상세 |
| 7 | **글쓰기**: 카테고리, 모집 인원, 마감일, 필수/선택 기술, 익명 여부 → 등록 후 수정·**모집완료로 변경**·삭제 | 게시판 오른쪽 위 **글쓰기** |
| 8 | **코드로 참여**에 `DBTP26` 입력 → 방 게시판의 모집중인 글에 지원 | 위쪽 메뉴 **내 방** |
| 9 | `WEBP26`으로 두 번째 방 참여 → 방 목록에 두 방이 보이는지 확인 → **방 나가기** | 내 방 |
| 10 | **방 만들기**(팀 인원 범위, 팀 구성 마감일) → 참여 코드 확인·**참여 코드 재발급**, **편성 현황** 보기 | 내 방 |
| 11 | 이름·학과·GitHub·기술 스택 **프로필 수정** | **마이페이지** |

### (4) 수락 · 팀 구성 · 팀 페이지까지 보려면
지원을 **받는** 쪽 기능(지원자 목록, 수락·거절, 팀 구성, 팀 페이지, 팀 게시판)은 내 글에 누군가 지원해야 열립니다. 학교 메일 계정 **두 개**(또는 두 사람)로 확인할 수 있습니다.

1. **계정 A**로 글을 씁니다. (방 편성 현황까지 보려면 A가 **방을 만들고**, 그 방 안에 글을 씁니다)
2. **계정 B**로 그 글에 지원합니다. (방 글이면 B가 먼저 참여 코드로 방에 들어갑니다)
3. **계정 A**의 글 상세에서 지원자 목록 → 지원자 프로필 보기 → **수락** → **팀 구성하기**를 누릅니다.
4. A와 B 모두 글에서 **팀 페이지**로 들어가 팀원 연락처, 연락 링크, **팀 게시판**을 확인합니다. 익명 글이었다면 이때 작성자 이름이 공개됩니다.
5. 방 글이었다면 A가 방의 **편성 현황**에서 팀별 팀원, 인원 부족 팀, 미편성 참여자를 보고 **CSV 내려받기**를 해 봅니다.

### (5) 화면 미리보기
아래 화면은 시연 데이터(가상 학생)로 찍었습니다.

| 모집 게시판 | 글 상세 · 지원 · 댓글 |
|---|---|
| ![모집 게시판](docs/screenshots/01-board.png) | ![글 상세](docs/screenshots/04-post-detail.png) |
| **가입 (프로필 등록)** | **마이페이지 · 내 지원 현황** |
| ![프로필 등록](docs/screenshots/03-profile-setup.png) | ![마이페이지](docs/screenshots/05-mypage.png) |
| **방 게시판 (참여 코드로 입장)** | **팀 페이지 (팀원 연락처 · 연락 링크)** |
| ![방 게시판](docs/screenshots/07-room-board.png) | ![팀 페이지](docs/screenshots/08-team-page.png) |
| **방 관리자의 편성 현황 (CSV 내려받기)** | |
| ![편성 현황](docs/screenshots/09-room-status.png) | |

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
* `demo.sql`: 시연용 기본 데이터 (선택, `sample.sql` 대신 사용). 내용은 [0. 바로 사용해 보기](#0-바로-사용해-보기-시연-안내) 참고
* 서버를 처음 켤 때 `campus_matcher` DB에 테이블이 없으면 `schema.sql` → `seed.sql` → `demo.sql`을 **자동으로 실행**합니다. (테이블이 이미 있으면 아무것도 하지 않음)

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
5. 배포가 끝나면 서버가 처음 켜질 때 테이블과 시연 데이터를 자동으로 넣습니다. (SQL을 따로 실행할 필요 없음)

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
├── docs/                   요구사항, ERD, 정규화 문서, screenshots/ (README 화면)
├── log/                    날짜별 작업 기록
├── SCHEDULE.md             일정 계획과 실제 진행 기록
└── LICENSE                 MIT 라이선스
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

---

## 8. 사용한 오픈소스와 참고 자료
이 프로젝트의 코드는 아래 오픈소스 라이브러리와 서비스를 사용해 작성했습니다. 라이브러리 코드는 `npm install`로 설치되며 저장소에 포함하지 않습니다.

| 구분 | 이름 | 용도 | 라이선스 |
|---|---|---|---|
| 화면 | [React](https://react.dev), React DOM | 화면 구성 | MIT |
| 화면 | [React Router](https://reactrouter.com) | 페이지 이동 | MIT |
| 화면 | [Vite](https://vite.dev) | 개발 서버·빌드 | MIT |
| 서버 | [Express](https://expressjs.com) | API 서버 | MIT |
| 서버 | [mysql2](https://github.com/sidorares/node-mysql2) | MySQL 접속 | MIT |
| 서버 | [cors](https://github.com/expressjs/cors), [dotenv](https://github.com/motdotla/dotenv) | CORS 처리, 환경 변수 읽기 | MIT, BSD-2-Clause |
| 공통 | [supabase-js](https://github.com/supabase/supabase-js) | 이메일 인증번호 로그인, 로그인 토큰 확인 | MIT |
| 서비스 | [Supabase Auth](https://supabase.com/docs/guides/auth) | 로그인(이메일 OTP) | - |
| 서비스 | [MySQL 8](https://dev.mysql.com/doc/) | 데이터베이스 | GPL-2.0 |
| 서비스 | [Railway](https://railway.com) | 인터넷 배포 | - |

* 참고 문서: 각 라이브러리의 공식 문서 (위 링크)

### AI 도구 사용
* 개발 과정에서 AI 코딩 도구(**Claude Code**)를 사용했으며, 요구사항·DB 설계·기능 결정과 검토는 직접 수행했습니다.
* 저장소의 커밋 작성자·공동 작성자에 표시된 `Claude`가 이 도구로 작성한 커밋입니다.

---

## 9. 라이선스
이 프로젝트는 [MIT License](LICENSE)로 공개합니다.

