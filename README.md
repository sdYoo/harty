# 하티 (Harty)

> 나와 같은 아픔을 가진 사람들이 모여, 치료 여정을 나란히 걷는 신뢰 기반 경험 공유 플랫폼

## 기술 스택

| 구분 | 기술 |
|------|------|
| Frontend | Flutter 3.41 + Riverpod |
| Backend | NestJS 11 + TypeScript |
| Database | PostgreSQL 15 + Prisma 7 |
| Cache | Redis |
| Auth | JWT (access + refresh) |
| DevOps | Docker Compose |

## 사전 준비

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.41+)
- [Node.js](https://nodejs.org/) (v20+)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/)

## 시작하기

### 1. 저장소 클론

```bash
git clone <repository-url>
cd harty
```

### 2. Docker로 DB 실행

```bash
docker compose up -d
```

PostgreSQL(`localhost:5432`)과 Redis(`localhost:6379`)가 시작됩니다.

### 3. 백엔드 실행

```bash
cd server
npm install
cp .env.example .env        # 이미 .env가 있으면 생략
npx prisma migrate dev --name init
npm run start:dev
```

서버가 `http://localhost:3000` 에서 실행됩니다.

### 4. Flutter 앱 실행

```bash
cd app
flutter pub get
flutter run
```

## 프로젝트 구조

```
harty/
├── app/                    # Flutter 모바일 앱
│   ├── lib/
│   │   ├── core/           # 테마, 색상, API 상수
│   │   ├── data/           # API 클라이언트, 리포지토리 구현
│   │   ├── domain/         # 엔티티, 유스케이스
│   │   └── presentation/   # 화면, 위젯, 프로바이더
│   └── pubspec.yaml
├── server/                 # NestJS 백엔드
│   ├── prisma/             # DB 스키마, 마이그레이션
│   ├── src/modules/
│   │   ├── auth/           # 인증 (회원가입/로그인/토큰갱신)
│   │   ├── community/      # 커뮤니티 CRUD, 가입/탈퇴
│   │   ├── post/           # 피드 조회, 게시글 CRUD
│   │   ├── reaction/       # 리액션 (도움돼요/응원해요/공감해요)
│   │   └── report/         # 신고 (5회 누적 시 자동 숨김)
│   └── package.json
├── docs/
│   ├── PRD.md              # 제품 요구사항 정의서
│   └── UI_SPEC.md          # UI/UX 설계 스펙
└── docker-compose.yml
```

## 주요 명령어

### 백엔드 (server/)

```bash
npm run start:dev           # 개발 서버 (watch mode)
npm run build               # 프로덕션 빌드
npm run test                # 단위 테스트
npm run lint                # 린트
npx prisma migrate dev      # DB 마이그레이션
npx prisma studio           # DB GUI (localhost:5555)
```

### Flutter (app/)

```bash
flutter run                 # 앱 실행
flutter test                # 테스트
dart analyze                # 정적 분석
dart format lib/            # 코드 포맷팅
dart run build_runner build # 코드 생성 (freezed 등)
```

### Docker

```bash
docker compose up -d        # DB + Redis 시작
docker compose down         # 중지
docker compose logs -f db   # DB 로그 확인
```

## API 엔드포인트

Base URL: `http://localhost:3000/api/v1`

| Method | Endpoint | 설명 |
|--------|----------|------|
| POST | `/auth/signup` | 회원가입 |
| POST | `/auth/login` | 로그인 |
| POST | `/auth/refresh` | 토큰 갱신 |
| GET | `/communities` | 커뮤니티 목록 |
| GET | `/communities/mine` | 내 커뮤니티 |
| POST | `/communities` | 커뮤니티 생성 |
| POST | `/communities/:id/join` | 커뮤니티 가입 |
| DELETE | `/communities/:id/leave` | 커뮤니티 탈퇴 |
| GET | `/posts/feed` | 피드 조회 |
| GET | `/posts/:id` | 게시글 상세 |
| POST | `/posts` | 게시글 작성 |
| DELETE | `/posts/:id` | 게시글 삭제 |
| POST | `/reactions` | 리액션 토글 |
| GET | `/reactions/post/:postId` | 게시글 리액션 수 |
| POST | `/reports` | 게시글 신고 |

## 환경 변수

`server/.env` 파일:

```env
DATABASE_URL="postgresql://harty_admin:harty_password@localhost:5432/harty_db?schema=public"
JWT_SECRET="change-me-in-production"
JWT_EXPIRES_IN="15m"
JWT_REFRESH_EXPIRES_IN="7d"
PORT=3000
```

## 라이선스

Private
