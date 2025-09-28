class AppConstants {
  // 앱 정보
  static const String appName = 'YumYum COE';
  static const String appVersion = '1.0.0';
  
  // API 관련
  static const String baseUrl = 'https://api.yumyumcoe.com';
  static const int connectionTimeout = 30000;
  static const int receiveTimeout = 30000;
  
  // 로컬 저장소 키
  static const String themeKey = 'theme_mode';
  static const String languageKey = 'language_code';
  static const String userTokenKey = 'user_token';
  
  // 애니메이션 지속시간
  static const Duration shortAnimationDuration = Duration(milliseconds: 200);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 400);
  static const Duration longAnimationDuration = Duration(milliseconds: 600);
  
  // 패딩 및 마진
  static const double smallPadding = 8.0;
  static const double mediumPadding = 16.0;
  static const double largePadding = 24.0;
  static const double extraLargePadding = 32.0;
  
  // 보더 반지름
  static const double smallBorderRadius = 4.0;
  static const double mediumBorderRadius = 8.0;
  static const double largeBorderRadius = 16.0;
  static const double extraLargeBorderRadius = 24.0;
}
