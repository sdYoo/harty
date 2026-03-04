# Harty (하티) - 한국형 질환/재활 커뮤니티 플랫폼

> "나와 같은 아픔을 가진 사람들이 모여, 치료 여정을 나란히 걷는 신뢰 기반 경험 공유 플랫폼"

## Tech Stack

| 구분 | 기술 |
|------|------|
| **Frontend** | Flutter (Dart) + Riverpod |
| **Backend** | NestJS + TypeScript (strict) |
| **Database** | PostgreSQL 15 + Prisma ORM |
| **Cache** | Redis |
| **Auth** | JWT (access + refresh token) |
| **DevOps** | Docker Compose (로컬) |

## Project Structure

```
harty/
├── app/                    # Flutter mobile app
│   ├── lib/
│   │   ├── core/               # Theme, constants, utils, extensions
│   │   ├── data/               # Repositories impl, data sources, DTOs
│   │   ├── domain/             # Entities, use cases, repository interfaces
│   │   ├── presentation/       # Screens, widgets, providers (Riverpod)
│   │   └── main.dart
│   ├── test/
│   └── pubspec.yaml
├── server/                 # NestJS backend
│   ├── prisma/
│   │   └── schema.prisma       # Database schema
│   ├── src/
│   │   ├── modules/
│   │   │   ├── auth/           # JWT auth, signup, login
│   │   │   ├── user/           # Profile, onboarding
│   │   │   ├── community/      # Community CRUD, membership
│   │   │   ├── post/           # Feed, CRUD, tags
│   │   │   ├── comment/        # Comments, replies
│   │   │   ├── reaction/       # 도움돼요/응원해요/공감해요
│   │   │   └── report/         # 신고/차단 시스템
│   │   ├── common/             # Guards, pipes, interceptors, decorators
│   │   ├── prisma/             # PrismaService (global)
│   │   └── main.ts
│   ├── test/
│   ├── package.json
│   └── tsconfig.json
├── docs/
│   ├── PRD.md
│   └── UI_SPEC.md
├── docker-compose.yml
└── CLAUDE.md
```

## Data Models (핵심 엔티티)

- **User** - 사용자 (닉네임 기반 가명성)
- **Topic** - 관심 질환/주제
- **Community** - 질환별 커뮤니티 그룹
- **CommunityMember** - 커뮤니티 가입 관계
- **Post** - 게시글 (텍스트 + 이미지 최대 3장, 태그, 익명 설정)
- **Comment** - 댓글/대댓글 (self-relation)
- **Reaction** - 리액션 3종 (HELPFUL, SUPPORT, SYMPATHY)
- **Report** - 신고 (5회 누적 시 자동 숨김)
- **Block** - 사용자 차단

## Coding Conventions

### Flutter (Dart)
- **Riverpod** for state management
- **Clean Architecture**: data / domain / presentation layers
- File naming: `snake_case.dart`
- Class naming: `PascalCase`
- `freezed` + `json_serializable` for immutable models
- Prefer `const` constructors
- Widget tests for all screens

### NestJS (TypeScript)
- Module-based architecture (`modules/<feature>/`)
- **strict TypeScript** (`strict: true`)
- File naming: `kebab-case.ts` (e.g., `auth.service.ts`, `jwt.guard.ts`)
- DTOs with `class-validator` for request validation
- `class-transformer` for serialization
- **Prisma** for all DB access (no raw SQL)
- RESTful API conventions
- Unit tests with Jest for all services
- Environment variables via `@nestjs/config`

### API Response Format
```json
{
  "success": true,
  "data": { ... },
  "meta": { "page": 1, "limit": 20, "total": 100 }
}
```

### General
- Commit: conventional commits (`feat:`, `fix:`, `refactor:`, `test:`, `docs:`, `chore:`)
- Korean comments OK, English code/variable names
- Never commit `.env` files or secrets
- 모든 게시물에 의료 고지 문구 포함

## Commands

### Docker (로컬 환경)
```bash
docker compose up -d                    # Start DB + Redis
docker compose down                     # Stop all
```

### Server (NestJS)
```bash
cd server && npm run start:dev          # Dev server (watch mode)
cd server && npm run test               # Unit tests
cd server && npm run test:e2e           # E2E tests
cd server && npm run build              # Build
cd server && npm run lint               # Lint
cd server && npx prisma migrate dev     # Run migrations
cd server && npx prisma generate        # Generate Prisma client
cd server && npx prisma studio          # DB GUI
```

### Flutter
```bash
cd app && flutter run                   # Run app
cd app && flutter test                  # Run tests
cd app && flutter pub get               # Install dependencies
cd app && dart format lib/              # Format code
cd app && dart analyze                  # Lint
```
