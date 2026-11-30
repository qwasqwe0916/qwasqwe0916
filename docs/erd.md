# 🗂️ ERD 설계 (Entity-Relationship Design)

* 작성일: 2026-11-09
* 요구사항 번호(R1 ~ R36)는 [`requirements.md`](requirements.md)를 따른다.
* 데이터베이스: MySQL (`campus_matcher`, `utf8mb4`)

---

## 1. ERD

```mermaid
erDiagram
    users ||--o{ posts : "작성"
    categories ||--o{ posts : "분류"
    posts ||--o{ comments : "포함"
    users ||--o{ comments : "작성"
    users ||--o{ user_skills : "보유"
    skills ||--o{ user_skills : "보유됨"
    posts ||--o{ post_skills : "요구"
    skills ||--o{ post_skills : "요구됨"
    posts ||--o{ applications : "지원받음"
    users ||--o{ applications : "지원"
    posts ||--o{ team_messages : "팀 게시판"
    users ||--o{ rooms : "개설"
    rooms ||--o{ room_members : "참여자"
    users ||--o{ room_members : "참여"
    rooms |o--o{ posts : "방 게시판"
    users ||--o{ team_messages : "작성"

    users {
        int user_id PK
        char auth_uid UK "Supabase 사용자 ID"
        varchar email UK
        varchar name "실명, 중복 허용"
        varchar department "NULL 허용"
        varchar github_url "NULL 허용"
        datetime created_at
    }
    categories {
        int category_id PK
        varchar name UK
    }
    skills {
        int skill_id PK
        varchar name UK
    }
    user_skills {
        int user_id PK, FK
        int skill_id PK, FK
    }
    rooms {
        int room_id PK
        varchar name
        text description "NULL 허용"
        char join_code UK "참여 코드"
        int min_team_size "NULL 허용"
        int max_team_size "NULL 허용"
        date team_deadline "NULL 허용"
        int created_by FK "관리자"
        datetime created_at
    }
    room_members {
        int room_id PK, FK
        int user_id PK, FK
        enum role "MANAGER / MEMBER"
        datetime joined_at
    }
    posts {
        int post_id PK
        int user_id FK "작성자"
        int room_id FK "NULL: 전체 게시판"
        int category_id FK
        varchar title
        text content
        int recruit_count "1 이상"
        date deadline "NULL 허용"
        enum status "OPEN / CLOSED"
        boolean is_anonymous "익명 여부"
        varchar contact_link "팀 연락 링크, NULL 허용"
        datetime team_formed_at "팀 구성 시각, NULL 허용"
        datetime created_at
        datetime updated_at
    }
    post_skills {
        int post_id PK, FK
        int skill_id PK, FK
        boolean is_required "필수 / 선택"
    }
    comments {
        int comment_id PK
        int post_id FK
        int user_id FK "작성자"
        text content
        boolean is_anonymous "익명 여부"
        datetime created_at
    }
    applications {
        int application_id PK
        int post_id FK
        int user_id FK "지원자"
        enum status "PENDING / ACCEPTED / REJECTED"
        varchar message "NULL 허용"
        datetime applied_at
    }
```

---

## 2. 관계 정리

| 관계 | 종류 | 구현 방법 | 관련 요구사항 |
|---|---|---|---|
| 사용자 – 게시글 (작성) | 1 : N | `posts.user_id` FK | R5, R9 |
| 카테고리 – 게시글 | 1 : N | `posts.category_id` FK (NOT NULL) | R5, R12 |
| 게시글 – 댓글 | 1 : N | `comments.post_id` FK | R13, R14 |
| 사용자 – 댓글 (작성) | 1 : N | `comments.user_id` FK | R13, R14 |
| 사용자 – 기술 스택 | **M : N** | 중간 테이블 `user_skills` | R3, R15 |
| 게시글 – 기술 스택 | **M : N** | 중간 테이블 `post_skills` (관계 속성 `is_required`) | R6, R12 |
| 사용자 – 게시글 (지원) | **M : N** | 중간 테이블 `applications` (관계 속성 `status`, `message`) | R16 ~ R22 |
| 게시글 – 팀 게시판 글 | 1 : N | `team_messages.post_id` FK | R29 |
| 사용자 – 방 (개설) | 1 : N | `rooms.created_by` FK | R30, R32 |
| 사용자 – 방 (참여) | **M : N** | 중간 테이블 `room_members` (관계 속성 `role`) | R30, R36 |
| 방 – 게시글 | 1 : N (선택) | `posts.room_id` FK (NULL이면 전체 게시판) | R30, R31 |

* 다대다 관계 4개는 모두 중간 테이블로 분해하였다.
* 그중 `post_skills`, `applications`, `room_members`는 **관계 자체가 속성을 가지는** 경우로, 해당 속성은 어느 한쪽 엔티티가 아니라 관계에 종속된다.

---

## 3. 테이블 상세

### (1) `users` — 회원
| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| user_id | INT | PK, AUTO_INCREMENT | 내부 식별자 |
| auth_uid | CHAR(36) | NOT NULL, UNIQUE | Supabase 사용자 ID (UUID) |
| email | VARCHAR(255) | NOT NULL, UNIQUE | 교내 이메일 (`@seoultech.ac.kr`) |
| name | VARCHAR(50) | NOT NULL | 실명 (중복 허용) |
| department | VARCHAR(50) | NULL | 학과 |
| github_url | VARCHAR(255) | NULL | GitHub 프로필 주소 |
| created_at | DATETIME | NOT NULL, DEFAULT CURRENT_TIMESTAMP | 가입일 |

### (2) `categories` — 게시글 카테고리
| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| category_id | INT | PK, AUTO_INCREMENT | |
| name | VARCHAR(30) | NOT NULL, UNIQUE | 공모전 / 스터디 / 팀 프로젝트 |

### (3) `skills` — 기술 스택
| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| skill_id | INT | PK, AUTO_INCREMENT | |
| name | VARCHAR(50) | NOT NULL, UNIQUE | 예: Java, React, MySQL (목록은 추후 확정, `seed.sql`로 관리) |

### (4) `user_skills` — 사용자 보유 기술 (M:N)
| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| user_id | INT | PK, FK → users (ON DELETE CASCADE) | |
| skill_id | INT | PK, FK → skills | |

### (5) `posts` — 모집 게시글
| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| post_id | INT | PK, AUTO_INCREMENT | |
| user_id | INT | NOT NULL, FK → users (ON DELETE CASCADE) | 작성자 |
| room_id | INT | NULL, FK → rooms (ON DELETE CASCADE) | NULL이면 전체 게시판 글, 값이 있으면 그 방의 글 |
| category_id | INT | NOT NULL, FK → categories | |
| title | VARCHAR(100) | NOT NULL | 제목 |
| content | TEXT | NOT NULL | 내용 |
| recruit_count | INT | NOT NULL, CHECK (≥ 1) | 모집 인원 |
| deadline | DATE | NULL | 모집 마감일 |
| status | ENUM('OPEN', 'CLOSED') | NOT NULL, DEFAULT 'OPEN' | 모집중 / 모집완료 |
| is_anonymous | BOOLEAN | NOT NULL, DEFAULT FALSE | TRUE: 작성자를 "익명"으로 표시 |
| contact_link | VARCHAR(255) | NULL | 팀 연락 링크 (카카오톡 오픈채팅·디스코드만, 팀원에게만 공개) |
| team_formed_at | DATETIME | NULL | 팀 구성 시각 (NULL이면 미구성) |
| created_at | DATETIME | NOT NULL, DEFAULT CURRENT_TIMESTAMP | |
| updated_at | DATETIME | NOT NULL, DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP | |

### (6) `post_skills` — 게시글 요구 기술 (M:N)
| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| post_id | INT | PK, FK → posts (ON DELETE CASCADE) | |
| skill_id | INT | PK, FK → skills | |
| is_required | BOOLEAN | NOT NULL, DEFAULT TRUE | TRUE: 필수, FALSE: 선택 |

### (7) `comments` — 댓글
| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| comment_id | INT | PK, AUTO_INCREMENT | |
| post_id | INT | NOT NULL, FK → posts (ON DELETE CASCADE) | |
| user_id | INT | NOT NULL, FK → users (ON DELETE CASCADE) | 작성자 |
| content | TEXT | NOT NULL | |
| is_anonymous | BOOLEAN | NOT NULL, DEFAULT FALSE | TRUE: 작성자를 "익명"으로 표시 |
| created_at | DATETIME | NOT NULL, DEFAULT CURRENT_TIMESTAMP | |

### (8) `applications` — 지원 내역 (M:N)
| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| application_id | INT | PK, AUTO_INCREMENT | |
| post_id | INT | NOT NULL, FK → posts (ON DELETE CASCADE) | |
| user_id | INT | NOT NULL, FK → users (ON DELETE CASCADE) | 지원자 |
| status | ENUM('PENDING', 'ACCEPTED', 'REJECTED') | NOT NULL, DEFAULT 'PENDING' | 대기 / 수락 / 거절 |
| message | VARCHAR(300) | NULL | 지원 메시지 |
| applied_at | DATETIME | NOT NULL, DEFAULT CURRENT_TIMESTAMP | |
| | | UNIQUE (post_id, user_id) | 중복 지원 방지 |

### (9) `team_messages` — 팀 게시판
| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| message_id | INT | PK, AUTO_INCREMENT | |
| post_id | INT | NOT NULL, FK → posts (ON DELETE CASCADE) | 어느 팀(게시글)의 게시판인지 |
| user_id | INT | NOT NULL, FK → users (ON DELETE CASCADE) | 작성자 |
| content | TEXT | NOT NULL | |
| created_at | DATETIME | NOT NULL, DEFAULT CURRENT_TIMESTAMP | |

### (10) `rooms` — 방
| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| room_id | INT | PK, AUTO_INCREMENT | |
| name | VARCHAR(100) | NOT NULL | 방 이름 |
| description | TEXT | NULL | 설명 |
| join_code | CHAR(6) | NOT NULL, UNIQUE | 참여 코드 (헷갈리는 0·O·1·I 제외) |
| min_team_size | INT | NULL, CHECK (≥ 2) | 팀 최소 인원 (작성자 포함) |
| max_team_size | INT | NULL, CHECK (≥ 2, ≥ min) | 팀 최대 인원 (작성자 포함) |
| team_deadline | DATE | NULL | 팀 구성 마감일 |
| created_by | INT | NOT NULL, FK → users (ON DELETE CASCADE) | 만든 사람 (관리자, 팀 편성에는 참여하지 않음) |
| created_at | DATETIME | NOT NULL, DEFAULT CURRENT_TIMESTAMP | |

### (11) `room_members` — 방 참여자 (M:N)
| 컬럼 | 타입 | 제약조건 | 설명 |
|---|---|---|---|
| room_id | INT | PK, FK → rooms (ON DELETE CASCADE) | |
| user_id | INT | PK, FK → users (ON DELETE CASCADE) | |
| role | ENUM('MANAGER', 'MEMBER') | NOT NULL, DEFAULT 'MEMBER' | 관리자 / 참여자 |
| joined_at | DATETIME | NOT NULL, DEFAULT CURRENT_TIMESTAMP | |

---

## 4. 설계 결정 사항

| 항목 | 결정 | 근거 |
|---|---|---|
| 게시글 삭제 시 하위 데이터 | `post_skills`, `comments`, `applications`에 `ON DELETE CASCADE` 적용 | R10. 게시글 없이 남을 이유가 없는 데이터 |
| 회원 삭제 (탈퇴) | `users`를 참조하는 FK(`user_skills`, `posts`, `comments`, `applications`, `team_messages`, `rooms`, `room_members`)에 `ON DELETE CASCADE` 적용. 탈퇴한 회원의 글이 삭제되면 그 글의 하위 데이터도 연쇄 삭제됨 | R23. 탈퇴 시 개인 데이터를 남기지 않음 |
| 기술 스택·카테고리 삭제 | 기본값(RESTRICT) 유지 | 사용 중인 항목이 실수로 삭제되는 것을 방지 |
| 상태값 표기 | ENUM 값은 영문 코드(`OPEN`, `PENDING` 등)로 저장하고 화면에서 한글로 표시 | 코드 비교 시 오타·인코딩 문제 방지 |
| 전체 게시판과 방 게시판 | 게시글 테이블을 나누지 않고 `posts.room_id`(NULL 허용)로 구분. 방 글의 `category_id`는 서버가 항상 "팀 프로젝트"로 저장 | R30, R31. 지원·팀 구성·댓글 등 기존 기능을 그대로 재사용 |
| 방 참여 | 방 ↔ 회원 M:N을 `room_members`로 분해하고, 관리자 여부는 관계 속성 `role`로 저장 | 같은 회원이 방마다 다른 역할을 가질 수 있음 |
| 한 방 한 팀 | "팀 소속"을 따로 저장하지 않고 "그 방에서 팀 구성이 끝난 글의 작성자 또는 수락된 지원자"로 판단 | R33. 팀 나가기·해체 시 별도 갱신 없이 자동으로 반영 |
| 미편성 참여자 | 방 참여자 중 `role = 'MEMBER'`이면서 팀원 집합(팀장 ∪ 수락된 지원자, `UNION`)에 없는 사람을 `NOT IN`으로 조회 (관리자는 항상 제외). OR이 들어간 `NOT EXISTS`보다 약 10배 빠름 | R32, R34 |
| 게시판 목록 인덱스 | `posts`에 `(room_id, status, created_at, post_id)` 복합 인덱스 | 방 구분·모집 상태·최신순 조회를 정렬 없이 인덱스 순서대로 읽음 (5만 건 기준 첫 페이지 31.45ms → 0.32ms) |
| 방 삭제 | `posts.room_id`, `room_members`에 `ON DELETE CASCADE` → 방 안의 글과 그 글의 지원·댓글·팀 게시판까지 연쇄 삭제 | R32 |
| 팀원 저장 방식 | 팀원 테이블을 따로 두지 않고 "글 작성자 + 그 글에 수락된 지원자"로 판단. 팀 구성 여부는 `posts.team_formed_at`으로 표시 | R27, R29. 같은 정보를 두 곳에 저장하지 않음 (팀 구성 후 지원 상태는 바꿀 수 없으므로 팀원 목록이 고정됨) |
| 팀 게시판 분리 | 공개 댓글(`comments`)과 섞지 않고 `team_messages`로 분리 | 접근 권한(누구나 vs 팀원만)이 다른 데이터를 테이블 단위로 구분 |
| 지원 취소 | 별도 상태값 없이 해당 지원 행을 삭제 (대기 상태일 때만, 서버에서 검사) | R22. 상태값을 3개로 단순하게 유지 |
| 기술 스택 목록 | `skills`는 `seed.sql`로 미리 등록한 항목만 사용하며, 사용자가 추가하는 기능은 제공하지 않음. 분야별 분류 없음 | 표기 불일치 방지, MVP 범위 유지 |
| 기술 스택 저장 방식 | 기술 이름은 `skills`에만 한 번 저장하고, `user_skills`·`post_skills`는 `skill_id`(번호)로만 참조 | 이름 변경 시 한 곳만 수정, 중복 저장 방지 |
| 생성 시각 컬럼 | 주요 테이블에 생성 시각(`created_at`, `applied_at`)을 `DEFAULT CURRENT_TIMESTAMP`로 자동 기록 | 기록·정렬·디버깅 용도, 추가 비용이 거의 없음 |
| 익명 표시 | 실명을 따로 저장하지 않고 `is_anonymous` 값으로 표시만 바꿈. 익명일 때 서버는 응답에서 작성자 이름·ID를 제외하고 학과만 보냄 | R24, R25. 실명이 화면이나 응답 데이터로 노출되지 않게 함 |
| 비밀번호·인증번호 | MySQL에 저장하지 않음 | Supabase Auth가 관리 |
| Supabase 연결 | `users.auth_uid`로만 연결하고, 다른 테이블은 `users.user_id`(INT)를 참조 | 외부 서비스 의존 범위 최소화 |
