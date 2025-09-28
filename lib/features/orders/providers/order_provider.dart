import 'dart:async';
import 'package:flutter/material.dart';
import '../../../core/utils/logger.dart';
import '../../../shared/models/statistics.dart';
import '../models/order.dart';

class OrderProvider extends ChangeNotifier {
  List<Order> _orders = [];
  List<Order> _todayOrders = [];
  bool _isLoading = false;
  
  // 타이머 관련
  final Map<String, Timer> _orderTimers = {};
  final Map<String, int> _orderRemainingSeconds = {};
  final Map<String, int> _orderTotalSeconds = {}; // 전체 조리시간 저장
  final Map<String, Timer> _autoCompleteTimers = {}; // 자동 완료 타이머

  List<Order> get orders => _orders;
  List<Order> get todayOrders => _todayOrders;
  bool get isLoading => _isLoading;
  Map<String, int> get orderRemainingSeconds => _orderRemainingSeconds;

  // 오늘의 주문 통계
  int get todayTotalOrders => _todayOrders.length;
  
  int get todayCompletedOrders => _todayOrders
      .where((order) => order.isCompleted)
      .length;
  
  int get todayCancelledOrders => _todayOrders
      .where((order) => order.isCancelled)
      .length;
  
  double get todayTotalAmount => _todayOrders
      .where((order) => order.isCompleted)
      .fold(0, (sum, order) => sum + order.finalAmount);
  
  double get todayCancelledAmount => _todayOrders
      .where((order) => order.isCancelled)
      .fold(0, (sum, order) => sum + order.finalAmount);
  
  double get todayAcceptanceRate {
    if (todayTotalOrders == 0) return 0;
    return (todayCompletedOrders / todayTotalOrders) * 100;
  }

  double get pendingRevenue => todayTotalAmount;

  OrderProvider() {
    _initializeMockData();
  }

  Future<void> loadTodayOrders() async {
    try {
      _setLoading(true);
      
      final today = DateTime.now();
      _todayOrders = _orders.where((order) {
        return order.createdAt.year == today.year &&
               order.createdAt.month == today.month &&
               order.createdAt.day == today.day;
      }).toList();
      
      Logger.info('오늘 주문 ${_todayOrders.length}건 로드 완료');
    } catch (e) {
      Logger.error('오늘 주문 로드 실패', e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateOrderStatus(String orderId, OrderStatus newStatus) async {
    try {
      _setLoading(true);
      
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex != -1) {
        final updatedOrder = _orders[orderIndex].copyWith(
          status: newStatus,
          completedAt: newStatus == OrderStatus.delivered 
              ? DateTime.now() 
              : null,
        );
        
        _orders[orderIndex] = updatedOrder;
        await loadTodayOrders(); // 오늘 주문 목록 업데이트
        
        Logger.success('주문 $orderId 상태 변경: ${newStatus.displayName}');
      }
    } catch (e) {
      Logger.error('주문 상태 변경 실패', e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addNewOrder(Order order) async {
    try {
      _setLoading(true);
      
      _orders.insert(0, order); // 최신 주문을 맨 앞에
      await loadTodayOrders();
      
      Logger.success('새 주문 추가: ${order.id}');
    } catch (e) {
      Logger.error('새 주문 추가 실패', e);
    } finally {
      _setLoading(false);
    }
  }

  WeeklyStatistics getWeeklyStatistics() {
    final now = DateTime.now();
    final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
    final endOfWeek = startOfWeek.add(const Duration(days: 6));
    
    final weeklyOrders = _orders.where((order) {
      return order.createdAt.isAfter(startOfWeek.subtract(const Duration(days: 1))) &&
             order.createdAt.isBefore(endOfWeek.add(const Duration(days: 1)));
    }).toList();
    
    final dailyStats = <DailyStatistics>[];
    
    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final dayOrders = weeklyOrders.where((order) {
        return order.createdAt.year == date.year &&
               order.createdAt.month == date.month &&
               order.createdAt.day == date.day;
      }).toList();
      
      final completedOrders = dayOrders.where((o) => o.isCompleted).length;
      final cancelledOrders = dayOrders.where((o) => o.isCancelled).length;
      final totalRevenue = dayOrders
          .where((o) => o.isCompleted)
          .fold(0.0, (sum, o) => sum + o.finalAmount);
      final cancelledAmount = dayOrders
          .where((o) => o.isCancelled)
          .fold(0.0, (sum, o) => sum + o.finalAmount);
      
      dailyStats.add(DailyStatistics(
        date: date,
        totalOrders: dayOrders.length,
        completedOrders: completedOrders,
        cancelledOrders: cancelledOrders,
        totalRevenue: totalRevenue,
        cancelledAmount: cancelledAmount,
        acceptanceRate: dayOrders.isEmpty ? 0 : (completedOrders / dayOrders.length) * 100,
      ));
    }
    
    return WeeklyStatistics(
      startDate: startOfWeek,
      endDate: endOfWeek,
      dailyStats: dailyStats,
    );
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  // 모의 데이터 생성 (개발용)
  void _initializeMockData() {
    final now = DateTime.now();
    
    // 메뉴 목록
    final menuList = [
      '김치찌개', '된장찌개', '부대찌개', '순두부찌개', '비빔밥', 
      '불고기', '제육볶음', '갈비탕', '삼계탕', '냉면', 
      '짜장면', '짬뽕', '탕수육', '마파두부', '깐풍기',
      '치킨', '피자', '햄버거', '떡볶이', '순대',
      '김밥', '라면', '우동', '돈가스', '회덮밥'
    ];
    
    // 고객명 목록
    final customerNames = [
      '김철수', '이영희', '박민수', '최지원', '정수현', 
      '한가영', '서동민', '윤서연', '장현우', '오유진',
      '임태준', '송민지', '배준호', '신예림', '조은성',
      '황다은', '문석진', '권수빈', '유준서', '전소영',
      '강민호', '노수진', '백지혜', '안성민', '원다영',
      '차현석', '홍예린', '구민재', '나상훈', '류진아'
    ];
    
    _orders = [];
    
    // 고객 요청사항 목록
    final customerRequests = [
      '매우 맵게 해주세요', 
      '덜 맵게 해주세요', 
      '밥 많이 주세요', 
      '단무지 많이 주세요',
      '젓가락 2세트 주세요', 
      '포장 꼼꼼히 해주세요',
      '문 앞에 놓고 가주세요', 
      '초인종 누르지 말아 주세요',
      '아이가 먹을 거라 순하게 해주세요',
      '',  // 빈 요청사항도 포함
    ];
    
    // 오늘 완료된 주문 30개 생성
    for (int i = 1; i <= 30; i++) {
      final hoursAgo = (i * 0.5).round(); // 30분 간격으로 분산
      final menuIndex = (i - 1) % menuList.length;
      final customerIndex = (i - 1) % customerNames.length;
      final quantity = (i % 3) + 1; // 1-3개
      final basePrice = 8000.0 + (i % 10) * 2000.0; // 8,000 ~ 26,000원
      final requestIndex = i % customerRequests.length;
      
      // 옵션 생성 (일부 메뉴에만)
      final options = <MenuOption>[];
      if (menuList[menuIndex].contains('불고기')) {
        options.addAll([
          const MenuOption(name: '맵기', value: '보통'),
          const MenuOption(name: '사이드', value: '오징어', additionalPrice: 2000),
        ]);
      } else if (menuList[menuIndex].contains('찌개')) {
        options.add(MenuOption(name: '맵기', value: i % 2 == 0 ? '맵게' : '순하게'));
      } else if (menuList[menuIndex].contains('치킨')) {
        options.addAll([
          const MenuOption(name: '소스', value: '양념'),
          const MenuOption(name: '콜라', value: '추가', additionalPrice: 2000),
        ]);
      }
      
      final mainItem = OrderItem(
        id: i.toString(), 
        name: menuList[menuIndex], 
        quantity: quantity, 
        basePrice: basePrice,
        options: options,
      );
      
      final items = <OrderItem>[mainItem];
      var totalAmount = mainItem.totalPrice;
      
      if (i % 4 == 0) { // 25%는 공기밥 추가
        final riceItem = const OrderItem(
          id: 'rice', 
          name: '공기밥', 
          quantity: 1, 
          basePrice: 2000
        );
        items.add(riceItem);
        totalAmount += riceItem.totalPrice;
      }
      
      _orders.add(Order(
        id: 'ORDER_${i.toString().padLeft(3, '0')}',
        customerName: customerNames[customerIndex],
        customerPhone: '010-${(1000 + i).toString()}-${(5000 + i).toString()}',
        address: '서울시 강남구 $i번지',
        items: items,
        totalAmount: totalAmount,
        deliveryFee: 3000,
        status: OrderStatus.delivered,
        paymentStatus: PaymentStatus.completed,
        createdAt: now.subtract(Duration(minutes: hoursAgo * 30)),
        completedAt: now.subtract(Duration(minutes: hoursAgo * 30 - 25)), // 25분 후 완료
        notes: customerRequests[requestIndex],
      ));
    }
    
    // 진행중인 주문들 추가 (상태별로 다양하게)
    
    // 1. 접수 안된 주문 (pending)
    _orders.add(Order(
      id: 'ORDER_031',
      customerName: '김준호',
      customerPhone: '010-1111-2222',
      address: '서울시 강남구 청담동 67-89',
      items: [
        const OrderItem(
          id: '21', 
          name: '불고기', 
          quantity: 1, 
          basePrice: 18000,
          options: [
            MenuOption(name: '맵기', value: '매운맛'),
            MenuOption(name: '사이드', value: '오징어', additionalPrice: 2000),
          ],
        ),
        const OrderItem(id: '22', name: '된장찌개', quantity: 1, basePrice: 8000),
      ],
      totalAmount: 28000,
      deliveryFee: 3000,
      status: OrderStatus.pending, // 접수 대기
      paymentStatus: PaymentStatus.completed,
      createdAt: now.subtract(const Duration(minutes: 2)),
      notes: '빨리 만들어 주세요',
    ));
    
    // 2. 조리중 (preparing)
    _orders.add(Order(
      id: 'ORDER_032',
      customerName: '이소영',
      customerPhone: '010-3333-4444',
      address: '서울시 강남구 역삼동 123-45',
      items: [
        const OrderItem(
          id: '23', 
          name: '김치찌개', 
          quantity: 2, 
          basePrice: 12000,
          options: [
            MenuOption(name: '맵기', value: '순하게'),
          ],
        ),
      ],
      totalAmount: 24000,
      deliveryFee: 3000,
      status: OrderStatus.preparing, // 조리중
      paymentStatus: PaymentStatus.completed,
      createdAt: now.subtract(const Duration(minutes: 8)),
      acceptedAt: now.subtract(const Duration(minutes: 7)), // 접수 시간
      notes: '빨리 만들어 주세요',
    ));
    
    // 3. 조리중 (preparing)
    _orders.add(Order(
      id: 'ORDER_033',
      customerName: '박성민',
      customerPhone: '010-5555-6666',
      address: '서울시 강남구 논현동 123-45',
      items: [
        const OrderItem(
          id: '24', 
          name: '치킨', 
          quantity: 1, 
          basePrice: 22000,
          options: [
            MenuOption(name: '소스', value: '간장'),
            MenuOption(name: '콜라', value: '추가', additionalPrice: 2000),
          ],
        ),
        const OrderItem(id: '25', name: '공기밥', quantity: 1, basePrice: 2000),
      ],
      totalAmount: 26000,
      deliveryFee: 3000,
      status: OrderStatus.preparing, // 조리중
      paymentStatus: PaymentStatus.completed,
      createdAt: now.subtract(const Duration(minutes: 10)),
      acceptedAt: now.subtract(const Duration(minutes: 9)), // 접수 시간
      notes: '콜라는 차가운 걸로 주세요',
    ));
    
    // 4. 조리완료 (ready)
    _orders.add(Order(
      id: 'ORDER_034',
      customerName: '최예린',
      customerPhone: '010-7777-8888',
      address: '서울시 강남구 신사동 456-78',
      items: [
        const OrderItem(
          id: '26', 
          name: '비빔밥', 
          quantity: 1, 
          basePrice: 15000,
          options: [
            MenuOption(name: '고추장', value: '많이'),
          ],
        ),
      ],
      totalAmount: 15000,
      deliveryFee: 3000,
      status: OrderStatus.ready, // 조리완료
      paymentStatus: PaymentStatus.completed,
      createdAt: now.subtract(const Duration(minutes: 12)),
      notes: '고추장 따로 포장해주세요',
    ));
    
    // 취소된 주문 2개 추가
    _orders.add(Order(
      id: 'ORDER_035',
      customerName: '박민재',
      customerPhone: '010-5555-7777',
      address: '서울시 강남구 신사동 111-22',
      items: [
        const OrderItem(id: '27', name: '비빔밥', quantity: 1, basePrice: 15000),
      ],
      totalAmount: 15000,
      deliveryFee: 3000,
      status: OrderStatus.cancelled,
      paymentStatus: PaymentStatus.cancelled,
      createdAt: now.subtract(const Duration(minutes: 45)),
      notes: '시간이 너무 걸려서 취소합니다',
    ));
    
    _orders.add(Order(
      id: 'ORDER_036',
      customerName: '최예진',
      customerPhone: '010-6666-8888',
      address: '서울시 강남구 압구정동 456-78',
      items: [
        const OrderItem(id: '28', name: '치킨', quantity: 1, basePrice: 22000),
        const OrderItem(id: '29', name: '콜라', quantity: 2, basePrice: 2000),
      ],
      totalAmount: 26000,
      deliveryFee: 3000,
      status: OrderStatus.cancelled,
      paymentStatus: PaymentStatus.cancelled,
      createdAt: now.subtract(const Duration(hours: 1, minutes: 20)),
      notes: '',
    ));
    
    // 추가 과거 주문들 (주간 통계용)
    for (int i = 1; i < 7; i++) {
      final pastDate = now.subtract(Duration(days: i));
      for (int j = 0; j < (5 + i * 2); j++) {
        _orders.add(Order(
          id: 'ORDER_PAST_${i}_$j',
          customerName: '고객$j',
          customerPhone: '010-0000-000$j',
          address: '서울시 강남구',
          items: [
            OrderItem(id: '$j', name: '메뉴$j', quantity: 1, basePrice: 10000 + j * 1000),
          ],
          totalAmount: 10000 + j * 1000,
          deliveryFee: 3000,
          status: j % 10 == 0 ? OrderStatus.cancelled : OrderStatus.delivered,
          paymentStatus: j % 10 == 0 ? PaymentStatus.cancelled : PaymentStatus.completed,
          createdAt: pastDate.subtract(Duration(hours: j)),
          completedAt: j % 10 == 0 ? null : pastDate.subtract(Duration(hours: j - 1)),
          notes: j % 3 == 0 ? '요청사항 $j' : '',
        ));
      }
    }
    
    // 조리중인 주문들의 타이머 시작
    final preparingOrders = _orders.where((order) => 
      order.status == OrderStatus.preparing && order.acceptedAt != null);
    
    for (final order in preparingOrders) {
      final elapsed = DateTime.now().difference(order.acceptedAt!);
      const defaultCookingMinutes = 15;
      final totalSeconds = defaultCookingMinutes * 60;
      final remaining = totalSeconds - elapsed.inSeconds;
      
      if (remaining > 0) {
        _orderRemainingSeconds[order.id] = remaining;
        _orderTotalSeconds[order.id] = totalSeconds;
        
        // 타이머 재시작 (중복 호출 방지)
        _orderTimers[order.id] = Timer.periodic(const Duration(seconds: 1), (timer) {
          final currentRemaining = _orderRemainingSeconds[order.id];
          if (currentRemaining == null || currentRemaining <= 0) {
            _clearTimer(order.id);
            return;
          }
          
          _orderRemainingSeconds[order.id] = currentRemaining - 1;
          notifyListeners();
        });
      }
    }
    
    // 조리 완료된 주문들의 자동 완료 타이머 시작
    final readyOrders = _orders.where((order) => order.status == OrderStatus.ready);
    for (final order in readyOrders) {
      _startAutoCompleteTimer(order.id);
    }
    
    loadTodayOrders();
    Logger.info('모의 주문 데이터 ${_orders.length}건 초기화 완료');
  }

  // 주문 상태 변경 메소드
  Future<void> acceptOrder(String orderId) async {
    // 기본 15분으로 접수
    await acceptOrderWithCookingTime(orderId, 15);
  }

  // 조리시간을 지정해서 주문 접수
  Future<void> acceptOrderWithCookingTime(String orderId, int cookingMinutes) async {
    try {
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex == -1) return;

      final now = DateTime.now();
      final updatedOrder = _orders[orderIndex].copyWith(
        status: OrderStatus.preparing,
        acceptedAt: now,
      );
      
      _orders[orderIndex] = updatedOrder;
      
      // 선택된 시간으로 타이머 시작
      _startCookingTimer(orderId, cookingMinutes);
      
      await loadTodayOrders();
      Logger.success('주문 접수됨: $orderId, 조리시간: ${cookingMinutes}분');
    } catch (e) {
      Logger.error('주문 접수 실패', e);
    }
  }

  Future<void> markOrderReady(String orderId) async {
    try {
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex == -1) return;

      _orders[orderIndex] = _orders[orderIndex].copyWith(
        status: OrderStatus.ready,
      );
      
      // 조리 타이머 정리
      _clearTimer(orderId);
      
      // 30분 후 자동 완료 타이머 시작
      _startAutoCompleteTimer(orderId);
      
      await loadTodayOrders();
      Logger.success('조리 완료됨: $orderId');
    } catch (e) {
      Logger.error('조리 완료 실패', e);
    }
  }

  Future<void> markOrderPickedUp(String orderId) async {
    try {
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex == -1) return;

      final now = DateTime.now();
      _orders[orderIndex] = _orders[orderIndex].copyWith(
        status: OrderStatus.pickedUp,
        completedAt: now,
      );
      
      // 자동 완료 타이머 정리
      _clearAutoCompleteTimer(orderId);
      
      await loadTodayOrders();
      Logger.success('픽업 완료됨: $orderId');
    } catch (e) {
      Logger.error('픽업 완료 실패', e);
    }
  }

  // 수동 완료 처리
  Future<void> markOrderCompleted(String orderId) async {
    try {
      final orderIndex = _orders.indexWhere((order) => order.id == orderId);
      if (orderIndex == -1) return;

      final now = DateTime.now();
      _orders[orderIndex] = _orders[orderIndex].copyWith(
        status: OrderStatus.delivered,
        completedAt: now,
      );
      
      // 자동 완료 타이머 정리
      _clearAutoCompleteTimer(orderId);
      
      await loadTodayOrders();
      Logger.success('수동 완료 처리됨: $orderId');
    } catch (e) {
      Logger.error('수동 완료 처리 실패', e);
    }
  }

  // 조리 타이머 시작
  void _startCookingTimer(String orderId, [int cookingMinutes = 15]) {
    // 기존 타이머 정리
    _clearTimer(orderId);
    
    // 분 -> 초 변환
    final totalSeconds = cookingMinutes * 60;
    _orderRemainingSeconds[orderId] = totalSeconds;
    _orderTotalSeconds[orderId] = totalSeconds; // 전체 시간 저장
    
    _orderTimers[orderId] = Timer.periodic(const Duration(seconds: 1), (timer) {
      final remaining = _orderRemainingSeconds[orderId];
      if (remaining == null || remaining <= 0) {
        _clearTimer(orderId);
        return;
      }
      
      _orderRemainingSeconds[orderId] = remaining - 1;
      notifyListeners();
    });
  }

  // 타이머 정리
  void _clearTimer(String orderId) {
    _orderTimers[orderId]?.cancel();
    _orderTimers.remove(orderId);
    _orderRemainingSeconds.remove(orderId);
    _orderTotalSeconds.remove(orderId);
  }

  // 30분 후 자동 완료 타이머 시작
  void _startAutoCompleteTimer(String orderId) {
    // 기존 자동 완료 타이머 정리
    _clearAutoCompleteTimer(orderId);
    
    // 30분 후 자동 완료
    _autoCompleteTimers[orderId] = Timer(const Duration(minutes: 30), () async {
      Logger.info('자동 완료 타이머 실행: $orderId');
      await markOrderCompleted(orderId);
    });
    
    Logger.info('30분 자동 완료 타이머 시작: $orderId');
  }

  // 자동 완료 타이머 정리
  void _clearAutoCompleteTimer(String orderId) {
    _autoCompleteTimers[orderId]?.cancel();
    _autoCompleteTimers.remove(orderId);
  }

  // 남은 시간을 MM:SS 형태로 포맷
  String getFormattedRemainingTime(String orderId) {
    final remaining = _orderRemainingSeconds[orderId];
    if (remaining == null) return '00:00';
    
    final minutes = remaining ~/ 60;
    final seconds = remaining % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  // 남은 시간 (초 단위)
  int getRemainingSeconds(String orderId) {
    return _orderRemainingSeconds[orderId] ?? 0;
  }
  
  // 진행률 (0.0 ~ 1.0)
  double getCookingProgress(String orderId) {
    final remaining = _orderRemainingSeconds[orderId];
    final total = _orderTotalSeconds[orderId];
    
    if (remaining == null || total == null || total == 0) return 0.0;
    
    return (total - remaining) / total;
  }

  // 조리 시간 연장
  Future<void> extendCookingTime(String orderId, int additionalMinutes) async {
    try {
      // 현재 남은 시간에 추가 시간을 더함
      final currentRemaining = _orderRemainingSeconds[orderId];
      if (currentRemaining == null) return;
      
      final additionalSeconds = additionalMinutes * 60;
      _orderRemainingSeconds[orderId] = currentRemaining + additionalSeconds;
      
      // 전체 시간도 업데이트 (진행률 계산을 위해)
      final currentTotal = _orderTotalSeconds[orderId];
      if (currentTotal != null) {
        _orderTotalSeconds[orderId] = currentTotal + additionalSeconds;
      }
      
      notifyListeners();
      Logger.success('조리 시간 연장됨: $orderId (+${additionalMinutes}분)');
    } catch (e) {
      Logger.error('조리 시간 연장 실패', e);
    }
  }

  // 새 주문 추가
  void addOrder(Order order) {
    _orders.insert(0, order); // 맨 앞에 추가 (최신 주문이 위로)
    
    // 오늘 주문이면 todayOrders에도 추가
    final now = DateTime.now();
    final orderDate = order.createdAt;
    if (orderDate.year == now.year && 
        orderDate.month == now.month && 
        orderDate.day == now.day) {
      _todayOrders.insert(0, order);
    }
    
    notifyListeners();
  }

  @override
  void dispose() {
    // 모든 타이머 정리
    for (final timer in _orderTimers.values) {
      timer.cancel();
    }
    for (final timer in _autoCompleteTimers.values) {
      timer.cancel();
    }
    _orderTimers.clear();
    _autoCompleteTimers.clear();
    _orderRemainingSeconds.clear();
    _orderTotalSeconds.clear();
    super.dispose();
  }
}
