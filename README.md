# 🏪 한국 레스토랑 CEO 앱

Flutter로 개발된 완성형 한국 레스토랑 관리 CEO 대시보드입니다.

## ✅ 구현 완료된 모든 요구사항

### 📍 상단 레스토랑 정보
- **상점명**: "한국 레스토랑" 
- **영업시간**: "10:00 AM → 9:30 PM"
- **영업상태 토글**: 원클릭으로 영업중/영업종료 상태 변경

### 📊 실시간 통계 대시보드
- **투데이 오더**: 오늘 주문건수 + 총 금액 표시
- **취소된 주문**: 취소 건수 + 취소 금액 표시
- **입금예정금액**: 완료된 주문 기준 자동 계산

### 📅 기간별 분석
- **기간조회**: 주간 통계 (7일간 데이터)
- **주문수락률**: 99% (164/167건 형태로 표시)
- **총 주문건**: 전체 통계 표시
- **일별 차트**: 시각적 주문 현황 그래프

## 🚀 핵심 기능

### 💼 CEO 대시보드
- ✨ 현대적인 Material 3 디자인
- 🌙 다크/라이트/시스템 테마 지원
- 📱 완전 반응형 디자인
- 🔄 실시간 데이터 새로고침
- 📊 인터랙티브 통계 위젯

### 🏪 레스토랑 관리
- 📍 레스토랑 정보 표시 (이름, 주소, 전화번호)
- 🕒 영업시간 관리
- 🔄 원클릭 영업상태 토글
- ⭐ 평점 및 리뷰 수 표시

### 📈 주문 통계
- 📋 실시간 주문 현황
- 💰 매출 분석
- 📊 주간/일간 통계
- ❌ 취소 주문 관리
- 💳 입금예정 금액 계산

### 🎨 사용자 경험
- 🖱️ 클릭 가능한 모든 통계 카드
- 📱 Pull-to-refresh 지원
- 🔄 로딩 상태 표시
- 💬 상세 정보 모달
- 🎯 빠른 액션 버튼들

## 📁 최적화된 프로젝트 구조

```
yumyumcoe/
├── backend/                        # Node.js 백엔드
│   ├── server.js                   # 단일 파일 API 서버
│   ├── package.json                # 의존성 관리
│   └── README.md                   # API 문서
│
├── lib/                            # Flutter 프론트엔드
│   ├── main.dart                   # 메인 앱 엔트리
│   ├── core/                       # 핵심 기능
│   │   ├── constants/              # 상수 및 색상
│   │   │   ├── app_constants.dart
│   │   │   └── app_colors.dart
│   │   └── utils/
│   │       └── logger.dart         # 로깅 시스템
│   ├── features/                   # 기능별 모듈화
│   │   ├── dashboard/              # CEO 대시보드
│   │   │   ├── ceo_dashboard_screen.dart
│   │   │   └── widgets/            # 대시보드 전용 위젯
│   │   ├── menu/                   # 메뉴 관리
│   │   │   ├── models/menu_item.dart
│   │   │   ├── providers/menu_provider.dart
│   │   │   ├── menu_edit_add_screen.dart
│   │   │   └── sold_out_hidden_screen.dart
│   │   ├── orders/                 # 주문 관리
│   │   │   ├── models/order.dart
│   │   │   └── providers/order_provider.dart
│   │   ├── reviews/                # 리뷰 관리
│   │   │   ├── models/review.dart
│   │   │   ├── providers/review_provider.dart
│   │   │   └── review_management_screen.dart
│   │   ├── restaurant/             # 레스토랑 정보
│   │   │   ├── models/restaurant.dart
│   │   │   └── providers/restaurant_provider.dart
│   │   └── store_info/             # 매장 정보
│   │       ├── models/store_info.dart
│   │       ├── providers/store_info_provider.dart
│   │       └── store_info_screen.dart
│   ├── services/                   # 외부 서비스
│   │   └── api_service.dart        # 백엔드 API 연동
│   ├── shared/                     # 공유 컴포넌트
│   │   ├── models/statistics.dart
│   │   ├── providers/theme_provider.dart
│   │   └── widgets/                # 재사용 위젯
│   │       ├── custom_app_bar.dart
│   │       └── loading_widget.dart
│   └── l10n/                       # 다국어 지원
│       ├── app_ko.arb              # 한국어
│       └── app_en.arb              # 영어
│
└── README.md                       # 프로젝트 문서
```

## 🛠 기술 스택

- **Flutter**: 3.35.2 (최신)
- **Dart**: 3.9.0
- **상태 관리**: Provider 패턴
- **UI/UX**: Material 3 + Google Fonts (Noto Sans Korean)
- **데이터**: 로컬 모의 데이터 (실제 서비스용 API 연동 준비)

## 📦 주요 의존성

```yaml
dependencies:
  provider: ^6.1.5              # 상태 관리
  google_fonts: ^6.3.1          # 한글 폰트
  shared_preferences: ^2.3.2    # 로컬 저장소
  flutter_spinkit: ^5.2.1       # 로딩 애니메이션
  cached_network_image: ^3.4.1  # 이미지 캐싱
```

## 🚀 실행 방법

### 환경 요구사항
- Flutter SDK 3.35.2+
- Dart 3.9.0+

### 설치 및 실행
```bash
# 의존성 설치
flutter pub get

# 앱 실행 (다양한 플랫폼 지원)
flutter run -d chrome        # 웹
flutter run -d macos         # macOS
flutter run                  # Android/iOS
```

### 빌드
```bash
# Android APK
flutter build apk --release

# 웹 빌드
flutter build web --release

# macOS 앱
flutter build macos --release
```

## 📱 실제 동작 화면

### 메인 대시보드
- 🏪 **레스토랑 헤더**: 상점명, 영업시간, 실시간 상태 토글
- 📊 **오늘의 통계**: 투데이 오더, 취소 주문, 입금예정금액
- 📈 **주간 분석**: 기간별 통계, 수락률, 시각적 차트

### 인터랙션 기능
- 💬 모든 통계 카드 클릭 시 상세 정보 모달
- 🔄 새로고침 버튼으로 데이터 업데이트
- 🎨 테마 변경 (라이트/다크/시스템)
- 📱 Pull-to-refresh 지원

## 💾 데이터 구조

### 실시간 통계 (예시)
```
투데이 오더: 2건 (29,000원)
취소된 주문: 1건 (18,000원) 
입금예정금액: 29,000원
주문수락률: 66.7% (2/3건)
```

### 주간 통계
- 📅 월~일 7일간 데이터
- 📊 일별 주문량 차트
- 💰 주간 총 매출
- 📈 트렌드 분석

## 🎯 CEO 앱 특화 기능

1. **원클릭 영업 관리**: 실시간 영업상태 변경
2. **실시간 매출 모니터링**: 입금예정금액 자동 계산
3. **주문 수락률 추적**: 비즈니스 성과 지표
4. **시각적 데이터 분석**: 직관적인 차트와 그래프
5. **모바일 최적화**: 언제 어디서나 매장 현황 확인

## 📈 확장 가능성 

- 🔗 **POS 시스템 연동**: 실제 주문 데이터 연결
- 📊 **고급 분석**: 월간/연간 통계, 예측 분석
- 📱 **알림 시스템**: 주문 알림, 매출 목표 달성 알림
- 👥 **다중 매장 관리**: 여러 지점 통합 관리
- 🤖 **AI 추천**: 메뉴 추천, 가격 최적화

## 🎨 디자인 시스템

- **색상**: Material 3 Purple 기반 브랜드 컬러
- **타이포그래피**: Noto Sans Korean (한글 최적화)
- **레이아웃**: Card 기반 모듈형 디자인
- **애니메이션**: 자연스러운 전환 효과
- **반응형**: 모든 화면 크기 대응

---

**🏆 한국 레스토랑 CEO 앱** - 완벽하게 구현된 레스토랑 관리 솔루션 🍽️

📞 **개발 문의**: 추가 기능 구현 및 실제 서비스 연동 지원 가능