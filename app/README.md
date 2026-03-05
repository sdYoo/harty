# 하티 (Harty) - Flutter App

> 나와 같은 아픔을 가진 사람들이 모여, 치료 여정을 나란히 걷는 신뢰 기반 경험 공유 플랫폼

## Tech Stack

- **Framework:** Flutter (Dart)
- **State Management:** Riverpod (StateNotifier)
- **Routing:** go_router (StatefulShellRoute)
- **Architecture:** Clean Architecture (domain / data / presentation)
- **Code Generation:** freezed, json_serializable
- **Local Storage:** SharedPreferences
- **HTTP Client:** Dio

## Project Structure

```
lib/
├── core/
│   ├── constants/
│   │   ├── api_constants.dart       # API 엔드포인트 정의
│   │   ├── app_colors.dart          # 앱 색상 팔레트
│   │   └── app_strings.dart         # 한국어 UI 문자열
│   ├── router/
│   │   └── app_router.dart          # GoRouter 설정 + 인증 redirect
│   └── theme/
│       └── app_theme.dart           # Material3 테마
├── data/
│   ├── datasources/
│   │   ├── api_client.dart          # Dio HTTP 클라이언트 (401 refresh 지원)
│   │   ├── auth_remote_data_source.dart  # Auth API 호출
│   │   └── token_local_data_source.dart  # 토큰/유저 로컬 저장
│   ├── models/
│   │   ├── auth_tokens_model.dart   # AuthTokens JSON 모델
│   │   ├── login_response_model.dart # 로그인 응답 모델
│   │   └── user_model.dart          # User JSON 모델
│   └── repositories/
│       └── auth_repository_impl.dart # AuthRepository 구현
├── domain/
│   ├── entities/
│   │   ├── auth_tokens.dart         # AuthTokens (freezed)
│   │   ├── topic.dart               # Topic (freezed)
│   │   └── user.dart                # User (freezed)
│   └── repositories/
│       └── auth_repository.dart     # AuthRepository 인터페이스
├── presentation/
│   ├── providers/
│   │   ├── auth_provider.dart       # 인증 상태 관리 (AuthNotifier)
│   │   └── onboarding_provider.dart # 온보딩 데이터 축적
│   ├── screens/
│   │   ├── auth/
│   │   │   └── login_screen.dart    # 로그인 화면
│   │   ├── community/
│   │   │   └── community_screen.dart
│   │   ├── home/
│   │   │   └── home_screen.dart
│   │   ├── notification/
│   │   │   └── notification_screen.dart
│   │   ├── onboarding/
│   │   │   ├── nickname_screen.dart              # 1/3 이메일+비번+닉네임
│   │   │   ├── topic_selection_screen.dart        # 2/3 관심 주제 선택
│   │   │   └── community_recommendation_screen.dart # 3/3 커뮤니티 추천
│   │   └── profile/
│   │       └── profile_screen.dart
│   └── widgets/
│       ├── feed_card.dart
│       ├── harty_button.dart        # 공통 버튼 (56px, loading 지원)
│       ├── harty_text_field.dart    # 공통 입력 필드 (12px radius)
│       └── scaffold_with_nav.dart   # 4탭 하단 네비 + FAB
└── main.dart                        # 앱 진입점 (MaterialApp.router)
```

## 라우팅 구조

| 경로 | 화면 | 비고 |
|------|------|------|
| `/login` | LoginScreen | 미인증 시 진입점 |
| `/onboarding/nickname` | NicknameScreen | 회원가입 1/3 |
| `/onboarding/topics` | TopicSelectionScreen | 회원가입 2/3 |
| `/onboarding/communities` | CommunityRecommendationScreen | 회원가입 3/3 |
| `/main/home` | HomeScreen | 인증 후 메인 (StatefulShellRoute) |
| `/main/community` | CommunityScreen | |
| `/main/notification` | NotificationScreen | |
| `/main/profile` | ProfileScreen | |
| `/post/create` | (placeholder) | FAB에서 push |

**Redirect 규칙:**
- 미인증 + 비auth 경로 → `/login`
- 인증됨 + auth/onboarding 경로 → `/main/home`
- 온보딩은 pre-signup 흐름 (마지막 단계에서 signup API 호출)

## 인증 흐름

1. **로그인:** 이메일 + 비밀번호 → `POST /auth/login` → 토큰 저장 → 홈 이동
2. **회원가입 (온보딩):**
   - Step 1: 이메일, 비밀번호, 닉네임 입력
   - Step 2: 관심 주제 선택 (1개 이상)
   - Step 3: 추천 커뮤니티 확인 → "하티 시작하기" → `POST /auth/signup` → 홈 이동
3. **토큰 갱신:** 401 응답 시 refresh token으로 자동 재시도

## 디자인 시스템

- **Harty Blue:** `#5E72E4` (Primary)
- **Healing Green:** `#2DCE89` (Accent)
- **Warm Coral:** `#FF8A65` (Accent)
- 모서리: 12-16px radius
- 버튼: full-width, 56px height
- 입력필드: filled background `#F8F9FA`, 12px radius
- 타이포: NotoSansKR (google_fonts)

## Commands

```bash
# 의존성 설치
flutter pub get

# 코드 생성 (freezed, json_serializable)
dart run build_runner build --delete-conflicting-outputs

# 앱 실행
flutter run

# 린트 검사
flutter analyze

# 코드 포맷
dart format lib/

# 테스트
flutter test
```
