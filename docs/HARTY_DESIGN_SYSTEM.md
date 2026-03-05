# [Project Harty] Integrated UI/UX Design System

## 1. Visual Strategy: Modern Healing & Bento
기존의 재활/건강 앱의 딱딱함을 버리고, 'Bento Grid'와 'Soft Glassmorphism'을 결합하여 친근하고 세련된 느낌을 구현한다.

### 🎨 Color Palette (Material 3 Adaptive)
- **Primary:** `#5E72E4` (Harty Blue) - 신뢰와 전문성
- **Secondary:** `#2DCE89` (Healing Green) - 안정과 회복
- **Accent:** `#FF8A65` (Warm Coral) - 공감과 응원 (리액션 버튼 전용)
- **Surface:** Glassmorphism 효과 적용 (White 80% + Blur 10px)

### 📐 Layout Rules (The Bento Style)
- **Corner Radius:** 모든 카드는 **24px**로 통일 (기존 12-16px에서 더 둥글게 변경하여 트렌디함 강조)
- **Spacing:** 카드 간 간격은 16px, 내부 패딩은 20px 유지.
- **Shadow:** 깊은 그림자 대신 `BoxShadow(color: Black.withOpacity(0.05), blurRadius: 20, offset: Offset(0, 10))` 사용.

---

## 2. Key Screen Enhancements (기존 기획 + 트렌드)

### ① 홈 피드 (Bento-Style Feed)
- **Header:** "안녕하세요, [닉네임]님!" 문구는 좌측 상단에 작게, 우측에는 유리 질감의 프로필 아이콘 배치.
- **Feed Card:** - 하단 리액션 버튼(도움/응원/공감)은 클릭 시 `flutter_animate`를 사용해 1.2배 커졌다가 돌아오는 바운스 효과 적용.
  - 태그 칩은 배경색을 연하게(#5E72E4, Opacity 0.1) 깔고 텍스트 컬러만 진하게 처리.

### ② 데일리 상태 체크 (Interactive Slider)
- **UI:** 단순 슬라이더 대신, 선택한 단계에 따라 캐릭터(하티)의 표정이 변하는 애니메이션 적용.
- **Glass Panel:** 상태 선택 창은 배경이 비치는 Glassmorphism 패널 위에 배치.

---

## 3. Implementation Stack (Technical Spec)

- **Framework:** Flutter (Material 3)
- **State Management:** Riverpod
- **Must-use Packages:**
  - `flutter_animate`: 모든 UI 전환 및 버튼 피드백에 사용.
  - `skeletonizer`: 데이터 로딩 시 스켈레톤 UI 적용.
  - `glass`: 유리 질감 위젯 구현 시 사용.
  - `google_fonts`: 'Pretendard' 혹은 'Inter' 폰트 세팅.

---

## 4. Claude Code Instructions
- 모든 위젯 생성 시 `DESIGN_GUIDE.md`의 **Corner Radius(24px)**와 **Glassmorphism** 규칙을 최우선으로 적용할 것.
- 버튼 클릭 시 반드시 `HapticFeedback.lightImpact()`를 추가하여 사용자 경험을 극대화할 것.