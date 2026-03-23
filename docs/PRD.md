# PRD: 하티 (Harty) MVP

> **최종 수정일:** 2026-03-04
> **버전:** 1.0
> **상태:** Draft

---

## 1. 개요 (Overview)

| 항목 | 내용 |
|------|------|
| **제품명** | 하티 (Harty) |
| **한줄 정의** | "나와 같은 아픔을 가진 사람들이 모여, 치료 여정을 나란히 걷는 신뢰 기반 경험 공유 플랫폼" |
| **한줄 슬로건** | 마음(Heart)을 모아 함께(Together) 나아가는 사람들
| **타겟 플랫폼** | iOS / Android (Flutter) |
| **MVP 기간** | 6주 |

### 1.1 핵심 가치

| # | 가치 | 설명 |
|---|------|------|
| 1 | **동행 (Together)** | 혼자가 아닌 '우리'라는 소속감 |
| 2 | **데이터 (Evidence)** | 증거 기반의 실제 치료 후기 공유 |
| 3 | **안전 (Safe)** | 광고와 오정보로부터 보호되는 깨끗한 커뮤니티 |

---

## 2. 문제 정의 (Problem Statement)

- 질환/재활 관련 정보가 광고와 뒤섞여 신뢰할 수 없음
- 같은 질환을 겪는 사람들을 찾기 어렵고, 소속감을 느낄 커뮤니티가 부재
- 기존 건강 커뮤니티는 익명성 남용, 의료 오정보, 무분별한 광고 문제가 심각

---

## 3. 타겟 사용자 (Target Users)

| 페르소나 | 설명 |
|----------|------|
| **환자/보호자** | 특정 질환(연하장애, 뇌졸중 재활 등)을 경험 중이거나 돌보는 사람 |
| **재활 중인 사용자** | 치료 여정을 기록하고, 같은 경험을 공유할 동료를 원하는 사람 |

---

## 4. 목표 및 범위 (Goals & Scope)

### 4.1 Goals (Phase 1: Community Loop)

| ID | 목표 | 성공 지표 |
|----|------|-----------|
| G1 | 사용자가 온보딩을 통해 본인의 질환/관심사에 맞는 커뮤니티에 자동 배정된다 | 온보딩 완료율 > 70% |
| G2 | 사용자가 일일 상태 업데이트를 올리고 지지(Reaction)를 받는다 | DAU 대비 게시글 작성률 > 10% |
| G3 | 부적절한 정보(광고, 의료 조언 남용)를 신고/차단 시스템으로 자정한다 | 신고 처리율 100% (자동) |

### 4.2 Non-Goals (MVP 제외)

| 항목 | 예정 시기 |
|------|-----------|
| 정교한 증상 트래킹 차트 및 복약 리마인더 | Phase 2 |
| 병원/공공기관 데이터(HIRA) API 연동 | Phase 3 |

---

## 5. 정보 구조 (Information Architecture)

하단 **5탭 내비게이션** 기반 구조:

| 탭 | 화면명 | 설명 |
|----|--------|------|
| 1 | **홈 (Home)** | 가입한 커뮤니티의 통합 피드 및 인기글 |
| 2 | **커뮤니티 (Communities)** | 질환별/주제별 그룹 탐색 및 가입 |
| 3 | **글쓰기 (Post)** | 경험 공유, 질문, 데일리 업데이트 작성 |
| 4 | **알림 (Notifications)** | 내 글에 대한 반응, 댓글, 시스템 공지 |
| 5 | **마이 하티 (My Harty)** | 내 기록 모아보기, 상태 설정, 프로필 관리 |

---

## 6. 기능 요구사항 (Functional Requirements)

### 6.1 P0 — 필수 기능

#### FR-01: 회원가입 / 로그인

| 항목 | 내용 |
|------|------|
| **설명** | 이메일 + 비밀번호 기반 회원가입, JWT 인증 (access + refresh token) |
| **인수 조건** | 회원가입 → 로그인 → 토큰 발급 → 인증된 API 접근 가능 |

#### FR-02: 온보딩 및 맞춤형 프로필

| 항목 | 내용 |
|------|------|
| **설명** | 닉네임 설정 + 관심 질환(예: 연하장애, 뇌졸중 재활 등) 선택 |
| **인수 조건** | 사용자가 선택한 질환에 따라 '추천 커뮤니티' 리스트가 가입 프로세스에 노출됨 |

#### FR-03: 커뮤니티 및 경험 공유 피드

| 항목 | 내용 |
|------|------|
| **설명** | 게시글 작성(텍스트, 이미지 최대 3장), 댓글 및 대댓글 |
| **태그 시스템** | `#재활팁`, `#병원후기`, `#부작용`, `#응원해요` 등 목적별 태그 강제/권장 |
| **인수 조건** | 게시글 CRUD, 댓글/대댓글 작성, 태그 필터링 가능 |

#### FR-04: 하티 리액션

| 항목 | 내용 |
|------|------|
| **설명** | `도움돼요(HELPFUL)`, `응원해요(SUPPORT)`, `공감해요(SYMPATHY)` 3종 리액션 |
| **인수 조건** | 게시글당 유저별 리액션 종류 1회 토글, 리액션 수 집계 표시 |

#### FR-05: 신고/차단 시스템

| 항목 | 내용 |
|------|------|
| **설명** | 게시글 신고 + 사용자 차단 기능 |
| **인수 조건** | 신고 5회 누적 시 게시물 자동 숨김, 차단한 사용자의 콘텐츠 비노출 |

### 6.2 P1 — 우선순위 높음 (MVP 후반)

- 알림 시스템 (내 글 반응/댓글 알림)
- 게시글 검색

### 6.3 P2 — 차후 개발

- 증상 트래킹 차트 / 복약 리마인더
- HIRA API 연동
- 전문가 인증 시스템

---

## 7. 비기능 요구사항 (Non-Functional Requirements)

| 항목 | 요구사항 |
|------|----------|
| **익명성 정책** | 완전 익명이 아닌 '닉네임 기반 가명성' — 책임감 있는 정보 공유 유도 |
| **의료 고지** | 모든 게시물 하단에 *"이 정보는 전문적인 의료 조언을 대체할 수 없습니다"* 자동 삽입 |
| **보안** | JWT 기반 인증, 비밀번호 해싱 (bcrypt), HTTPS 전용 |
| **성능** | 피드 로딩 < 2초, 페이지네이션 기반 무한 스크롤 |

---

## 8. 기술 설계 (Technical Design)

### 8.1 기술 스택

| 구분 | 기술 |
|------|------|
| **Frontend** | Flutter (Dart) + Riverpod |
| **Backend** | NestJS + TypeScript (strict) |
| **Database** | PostgreSQL 15 + Prisma ORM |
| **Cache** | Redis |
| **Auth** | JWT (access + refresh token) |
| **DevOps** | Docker Compose (로컬 개발 환경) |

### 8.2 데이터 모델 (Prisma/PostgreSQL)

```prisma
model User {
  id            String              @id @default(uuid())
  nickname      String              @unique
  email         String              @unique
  password      String
  topics        Topic[]
  posts         Post[]
  comments      Comment[]
  memberships   CommunityMember[]
  blocks        Block[]             @relation("UserBlocks")
  createdAt     DateTime            @default(now())
  updatedAt     DateTime            @updatedAt
}

model Topic {
  id            String              @id @default(uuid())
  name          String              @unique
  communities   Community[]
  users         User[]
}

model Community {
  id            String              @id @default(uuid())
  name          String
  description   String
  topicId       String
  topic         Topic               @relation(fields: [topicId], references: [id])
  posts         Post[]
  members       CommunityMember[]
  createdAt     DateTime            @default(now())
}

model CommunityMember {
  id            String              @id @default(uuid())
  userId        String
  communityId   String
  role          String              @default("MEMBER")
  user          User                @relation(fields: [userId], references: [id])
  community     Community           @relation(fields: [communityId], references: [id])
  joinedAt      DateTime            @default(now())

  @@unique([userId, communityId])
}

model Post {
  id            String              @id @default(uuid())
  authorId      String
  communityId   String
  content       String
  tags          String[]
  status        String              @default("ACTIVE")
  isAnonymous   Boolean             @default(false)
  author        User                @relation(fields: [authorId], references: [id])
  community     Community           @relation(fields: [communityId], references: [id])
  comments      Comment[]
  reactions     Reaction[]
  reports       Report[]
  createdAt     DateTime            @default(now())
  updatedAt     DateTime            @updatedAt
}

model Comment {
  id            String              @id @default(uuid())
  content       String
  authorId      String
  postId        String
  parentId      String?
  author        User                @relation(fields: [authorId], references: [id])
  post          Post                @relation(fields: [postId], references: [id])
  parent        Comment?            @relation("CommentReplies", fields: [parentId], references: [id])
  replies       Comment[]           @relation("CommentReplies")
  createdAt     DateTime            @default(now())
}

model Reaction {
  id            String              @id @default(uuid())
  type          String
  userId        String
  postId        String
  post          Post                @relation(fields: [postId], references: [id])
  createdAt     DateTime            @default(now())

  @@unique([userId, postId, type])
}

model Report {
  id            String              @id @default(uuid())
  reason        String
  reporterId    String
  postId        String
  post          Post                @relation(fields: [postId], references: [id])
  createdAt     DateTime            @default(now())
}

model Block {
  id            String              @id @default(uuid())
  blockerId     String
  blockedId     String
  blocker       User                @relation("UserBlocks", fields: [blockerId], references: [id])
  createdAt     DateTime            @default(now())
}
```

### 8.3 로컬 개발 환경 (Docker)

```yaml
# docker-compose.yml
services:
  db:
    image: postgres:15
    environment:
      POSTGRES_USER: harty_admin
      POSTGRES_PASSWORD: harty_password
      POSTGRES_DB: harty_db
    ports:
      - "5432:5432"
  redis:
    image: redis:alpine
    ports:
      - "6379:6379"
```

### 8.4 API 응답 포맷

```json
{
  "success": true,
  "data": { ... },
  "meta": { "page": 1, "limit": 20, "total": 100 }
}
```

---

## 9. 마일스톤 (Milestones)

| 주차 | 마일스톤 | 주요 산출물 |
|------|----------|-------------|
| 1주 | 프로젝트 셋업 | Docker 환경, Prisma 스키마, NestJS 보일러플레이트, Flutter 프로젝트 구조 |
| 2주 | 인증 시스템 | 회원가입, 로그인, JWT 토큰 관리, 온보딩 플로우 |
| 3주 | 커뮤니티 핵심 | 커뮤니티 CRUD, 가입/탈퇴, 게시글 CRUD |
| 4주 | 소셜 기능 | 댓글/대댓글, 리액션 3종, 태그 시스템 |
| 5주 | 안전장치 | 신고/차단 시스템, 자동 숨김 로직, 의료 고지 삽입 |
| 6주 | 통합 & QA | 피드 통합, UI 폴리싱, 버그 수정, 테스트 |

---

## 10. 오픈 이슈 (Open Issues)

| # | 이슈 | 상태 | 비고 |
|---|------|------|------|
| 1 | 이미지 업로드 스토리지 선정 | 미정 | S3 / Cloudflare R2 / Supabase Storage |
| 2 | 푸시 알림 인프라 | 미정 | FCM (Phase 1 후반 또는 Phase 2) |
| 3 | 콘텐츠 모더레이션 고도화 | 미정 | AI 기반 자동 필터링 (Phase 2) |
