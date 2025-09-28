import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/utils/logger.dart';
import 'shared/providers/theme_provider.dart';
import 'features/restaurant/providers/restaurant_provider.dart';
import 'features/orders/providers/order_provider.dart';
import 'features/menu/providers/menu_provider.dart';
import 'features/reviews/providers/review_provider.dart';
import 'features/store_info/providers/store_info_provider.dart';
import 'features/dashboard/ceo_dashboard_screen.dart';

void main() {
  Logger.info('한국 레스토랑 CEO 앱 시작');
  runApp(const CeoApp());
}

class CeoApp extends StatelessWidget {
  const CeoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => RestaurantProvider()),
        ChangeNotifierProvider(create: (context) => OrderProvider()),
        ChangeNotifierProvider(create: (context) => MenuProvider()),
        ChangeNotifierProvider(create: (context) => ReviewProvider()),
        ChangeNotifierProvider(create: (context) => StoreInfoProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: '${AppConstants.appName} CEO',
            debugShowCheckedModeBanner: false,
            
            // 테마 설정 - 참고 화면에 맞는 색상
            theme: ThemeData(
              primarySwatch: Colors.brown,
              colorScheme: const ColorScheme.light(
                primary: Color(0xFF8B4513),
                secondary: Color(0xFF4CAF50),
                surface: Colors.white,
                error: Color(0xFFF44336),
              ),
              textTheme: GoogleFonts.interTextTheme(), // Inter 폰트로 변경 (참고 화면과 유사)
              useMaterial3: true,
              scaffoldBackgroundColor: Colors.white,
              cardTheme: CardThemeData(
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                color: Colors.white,
              ),
              appBarTheme: const AppBarTheme(
                centerTitle: false,
                elevation: 0,
                backgroundColor: Color(0xFFF8F9FA),
                foregroundColor: Colors.black87,
              ),
            ),
            themeMode: ThemeMode.light, // 참고 화면이 라이트 모드이므로 고정
            
            home: const CeoDashboardScreen(),
          );
        },
      ),
    );
  }
}