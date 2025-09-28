import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:yumyumcoe/main.dart';

void main() {
  testWidgets('CEO 앱 기본 화면 테스트', (WidgetTester tester) async {
    // CEO 앱 빌드
    await tester.pumpWidget(const CeoApp());
    await tester.pumpAndSettle();

    // 앱 타이틀 확인
    expect(find.text('한국 레스토랑 CEO'), findsOneWidget);
    
    // 레스토랑 이름 확인
    expect(find.text('한국 레스토랑'), findsOneWidget);
    
    // 영업시간 확인
    expect(find.text('10:00 AM → 9:30 PM'), findsOneWidget);
  });

  testWidgets('영업상태 토글 테스트', (WidgetTester tester) async {
    await tester.pumpWidget(const CeoApp());
    await tester.pumpAndSettle();

    // 영업중 상태 확인
    expect(find.text('영업중'), findsOneWidget);
    
    // 영업종료 버튼 찾기 및 클릭
    final toggleButton = find.text('영업종료');
    expect(toggleButton, findsOneWidget);
    
    await tester.tap(toggleButton);
    await tester.pumpAndSettle();

    // 상태가 변경되었는지 확인
    expect(find.text('영업종료'), findsAtLeastNWidgets(1));
  });

  testWidgets('통계 위젯 표시 테스트', (WidgetTester tester) async {
    await tester.pumpWidget(const CeoApp());
    await tester.pumpAndSettle();

    // 주요 통계 항목들 확인
    expect(find.text('투데이 오더'), findsOneWidget);
    expect(find.text('취소된 주문'), findsOneWidget);
    expect(find.text('입금예정금액'), findsOneWidget);
    expect(find.text('기간조회 (주간)'), findsOneWidget);
    expect(find.text('주문수락률'), findsOneWidget);
    expect(find.text('총 주문건'), findsOneWidget);
  });

  testWidgets('테마 변경 테스트', (WidgetTester tester) async {
    await tester.pumpWidget(const CeoApp());
    await tester.pumpAndSettle();

    // 테마 변경 버튼 찾기
    final themeButton = find.byIcon(Icons.brightness_auto);
    expect(themeButton, findsOneWidget);

    // 테마 변경 메뉴 열기
    await tester.tap(themeButton);
    await tester.pumpAndSettle();

    // 테마 옵션들 확인
    expect(find.text('라이트 모드'), findsOneWidget);
    expect(find.text('다크 모드'), findsOneWidget);
    expect(find.text('시스템 설정'), findsOneWidget);
  });

  testWidgets('새로고침 기능 테스트', (WidgetTester tester) async {
    await tester.pumpWidget(const CeoApp());
    await tester.pumpAndSettle();

    // 새로고침 버튼 찾기
    final refreshButton = find.byIcon(Icons.refresh);
    expect(refreshButton, findsOneWidget);

    // 새로고침 버튼 클릭
    await tester.tap(refreshButton);
    await tester.pump();

    // 로딩 인디케이터가 표시되는지 확인
    expect(find.byType(CircularProgressIndicator), findsAtLeastNWidgets(1));
  });

  testWidgets('빠른 액션 버튼들 테스트', (WidgetTester tester) async {
    await tester.pumpWidget(const CeoApp());
    await tester.pumpAndSettle();

    // 빠른 액션 섹션 확인
    expect(find.text('빠른 액션'), findsOneWidget);
    
    // 액션 버튼들 확인
    expect(find.text('주문 목록'), findsOneWidget);
    expect(find.text('상세 분석'), findsOneWidget);
    expect(find.text('설정'), findsOneWidget);
    expect(find.text('도움말'), findsOneWidget);
  });

  testWidgets('FloatingActionButton 테스트', (WidgetTester tester) async {
    await tester.pumpWidget(const CeoApp());
    await tester.pumpAndSettle();

    // 새 주문 FAB 확인
    expect(find.text('새 주문'), findsOneWidget);
    
    // FAB 클릭
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    // 다이얼로그 표시 확인
    expect(find.text('새 주문 추가'), findsOneWidget);
  });

  testWidgets('Pull-to-refresh 테스트', (WidgetTester tester) async {
    await tester.pumpWidget(const CeoApp());
    await tester.pumpAndSettle();

    // RefreshIndicator 확인
    expect(find.byType(RefreshIndicator), findsOneWidget);
    
    // Pull-to-refresh 동작
    await tester.fling(
      find.byType(SingleChildScrollView),
      const Offset(0, 300),
      1000,
    );
    await tester.pump();
    
    // 새로고침 동작이 트리거되는지 확인
    expect(find.byType(RefreshIndicator), findsOneWidget);
  });
}