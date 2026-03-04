# [PRD] 하티 (Harty) MVP - 한국형 질환/재활 커뮤니티

## 1. 제품 개요

- **제품명:** 하티 (Harty)
- **한줄 정의:** "나와 같은 아픔을 가진 사람들이 모여, 치료 여정을 나란히(Harty) 걷는 신뢰 기반 경험 공유 플랫폼"

### 핵심 가치

| # | 가치 | 설명 |
|---|------|------|
| 1 | **동행 (Together)** | 혼자가 아닌 '우리'라는 소속감 |
| 2 | **데이터 (Evidence)** | 증거 기반의 실제 치료 후기 공유 |
| 3 | **안전 (Safe)** | 광고와 오정보로부터 보호되는 깨끗한 커뮤니티 |

---

## 2. 목표 및 범위 (Scope)

### 2.1 Goals (Phase 1: Community Loop)

| ID | 목표 |
|----|------|
| G1 | 사용자가 온보딩을 통해 본인의 질환/관심사에 맞는 커뮤니티에 자동 배정된다 |
| G2 | 사용자가 일일 상태 업데이트(DailyMe 스타일)를 올리고 지지(Reaction)를 받는다 |
| G3 | 부적절한 정보(광고, 의료 조언 남용)를 신고/차단 시스템으로 자정한다 |

### 2.2 Non-Goals (MVP 제외)

- 정교한 증상 트래킹 차트 및 복약 리마인더 *(Phase 2 예정)*
- 병원/공공기관 데이터(HIRA) API 연동 *(Phase 3 예정)*

---

## 3. 정보 구조 (Information Architecture)

하티(Harty)는 하단 **5탭 내비게이션**을 기본으로 합니다.

| 탭 | 설명 |
|----|------|
| **홈 (Home)** | 가입한 커뮤니티의 통합 피드 및 인기글 |
| **커뮤니티 (Communities)** | 질환별/주제별 그룹 탐색 및 가입 |
| **글쓰기 (Post)** | 경험 공유, 질문, 데일리 업데이트 작성 |
| **알림 (Notifications)** | 내 글에 대한 반응, 댓글, 시스템 공지 |
| **마이 하티 (My Harty)** | 내 기록 모아보기, 상태 설정, 프로필 관리 |

---

## 4. 핵심 기능 정의 (P0)

### (1) 온보딩 및 맞춤형 프로필

- **기능:** 닉네임 설정 + 관심 질환(예: 연하장애, 뇌졸중 재활 등) 선택
- **AC:** 사용자가 선택한 질환에 따라 '추천 커뮤니티' 리스트가 가입 프로세스에 노출됨

### (2) 커뮤니티 및 경험 공유 피드

- **기능:** 게시글 작성(텍스트, 이미지 최대 3장), 댓글 및 대댓글
- **태그 시스템:** `#재활팁`, `#병원후기`, `#부작용`, `#응원해요` 등 목적별 태그 강제/권장

### (3) 하티 리액션 & 안전장치

- **리액션:** `도움돼요`, `응원해요`, `공감해요` 3종으로 긍정적 상호작용 유도
- **신고/차단:** 신고 5회 누적 시 게시물 자동 숨김 처리 (MVP 운영 자동화)

---

## 5. 기술 설계 데이터 모델

> 클로드가 이 구조를 바탕으로 스키마를 생성할 수 있도록 정의합니다.

### 5.1 데이터 모델 (Prisma/PostgreSQL)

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

---

## 6. 개발 스프린트 & 환경 구성 (6주 MVP)

### 6.1 기술 스택

| 구분 | 기술 |
|------|------|
| **Frontend** | Flutter (State Management: Riverpod) |
| **Backend** | NestJS + TypeScript |
| **Database** | PostgreSQL (Managed) |
| **ORM** | Prisma |
| **DevOps** | Docker Compose (로컬 개발 환경용) |

### 6.2 로컬 개발 환경 구성 (Docker)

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

---

## 7. 오픈 이슈 및 다음 단계

- **익명성 정책:** 완전 익명이 아닌 '닉네임 기반 가명성'을 유지하여 책임감 있는 정보 공유 유도
- **의료 고지:** 모든 게시물 하단에 *"이 정보는 전문적인 의료 조언을 대체할 수 없습니다"* 라는 문구 자동 삽입
