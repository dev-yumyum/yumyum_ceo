import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../orders/models/order.dart';
import '../orders/providers/order_provider.dart';

class OrderManagementContent extends StatefulWidget {
  const OrderManagementContent({super.key});

  @override
  State<OrderManagementContent> createState() => _OrderManagementContentState();
}

class _OrderManagementContentState extends State<OrderManagementContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String _formatCurrency(double amount) {
    return '${amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}원';
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute;
    final period = hour >= 12 ? '오후' : '오전';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$period ${displayHour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  // 테스트 주문 생성
  void _createTestOrder(BuildContext context) {
    final orderProvider = context.read<OrderProvider>();
    
    // 테스트 주문 데이터 생성
    final testOrder = Order(
      id: 'TEST_${DateTime.now().millisecondsSinceEpoch}',
      customerName: '테스트 고객',
      customerPhone: '010-1234-5678',
      address: '서울시 강남구 테스트동 123-45',
      items: [
        OrderItem(
          id: '1',
          name: '김치찌개',
          quantity: 1,
          basePrice: 8000,
          options: [
            MenuOption(
              name: '맵기 정도',
              value: '보통',
              additionalPrice: 0,
            ),
            MenuOption(
              name: '사이드',
              value: '계란후라이',
              additionalPrice: 1000,
            ),
          ],
        ),
        OrderItem(
          id: '2',
          name: '공기밥',
          quantity: 2,
          basePrice: 1000,
          options: [],
        ),
      ],
      totalAmount: 10000,
      deliveryFee: 3000,
      status: OrderStatus.pending,
      paymentStatus: PaymentStatus.completed,
      createdAt: DateTime.now(),
      notes: '테스트 주문입니다. 빠른 픽업 부탁드립니다.',
    );
    
    // 주문 추가
    orderProvider.addOrder(testOrder);
    
    // 성공 메시지 표시
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('테스트 주문이 추가되었습니다.'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  // 상태에 따른 색상 반환
  Color _getStatusColor(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return Colors.red; // 접수 안됨 - 빨강
      case OrderStatus.preparing:
        return Colors.blue; // 조리중 - 파랑
      case OrderStatus.ready:
        return Colors.green; // 조리완료 - 초록
      case OrderStatus.pickedUp:
        return Colors.purple; // 픽업완료 - 보라
      case OrderStatus.delivered:
        return Colors.grey; // 픽업완료 - 회색
      case OrderStatus.cancelled:
        return Colors.red[300]!; // 취소됨 - 연한 빨강
    }
  }

  // 상태 순서 정의 (접수 안됨 -> 조리중 -> 조리완료)
  int _getStatusOrder(OrderStatus status) {
    switch (status) {
      case OrderStatus.pending:
        return 0; // 접수 안됨이 최우선
      case OrderStatus.preparing:
        return 1; // 조리중
      case OrderStatus.ready:
        return 2; // 조리완료
      case OrderStatus.pickedUp:
        return 3; // 픽업완료 (완료 탭)
      case OrderStatus.delivered:
        return 4; // 픽업완료 (완료 탭)
      case OrderStatus.cancelled:
        return 5; // 취소됨 (완료 탭)
    }
  }

  // 진행중인 주문 정렬 (상태 순서 + 생성 시간)
  List<Order> _getSortedInProgressOrders(List<Order> orders) {
    final inProgressOrders = orders
        .where((order) => order.status == OrderStatus.pending || 
                         order.status == OrderStatus.preparing || 
                         order.status == OrderStatus.ready)
        .toList();
    
    inProgressOrders.sort((a, b) {
      final statusCompare = _getStatusOrder(a.status).compareTo(_getStatusOrder(b.status));
      if (statusCompare != 0) return statusCompare;
      return a.createdAt.compareTo(b.createdAt); // 같은 상태면 시간순
    });
    
    return inProgressOrders;
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // 헤더
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Colors.grey[200]!),
            ),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.receipt_long,
                color: Colors.blue,
                size: 28,
              ),
              const SizedBox(width: 12),
              const Text(
                '주문 관리',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              // 테스트 주문 버튼 (카드 형태)
              GestureDetector(
                onTap: () => _createTestOrder(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_circle_outline,
                        color: Colors.blue[600],
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '테스트주문',
                        style: TextStyle(
                          color: Colors.blue[600],
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        
        // 탭바
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Colors.grey[200]!),
            ),
          ),
          child: TabBar(
            controller: _tabController,
            labelColor: Colors.blue[700],
            unselectedLabelColor: Colors.grey[600],
            labelStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
            unselectedLabelStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.normal,
            ),
            indicatorColor: Colors.blue[700],
            indicatorWeight: 3,
            tabs: const [
              Tab(text: '진행중'),
              Tab(text: '완료'),
            ],
          ),
        ),
        
        // 탭 컨텐츠
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildInProgressTab(),
              _buildCompletedTab(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInProgressTab() {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final inProgressOrders = _getSortedInProgressOrders(orderProvider.todayOrders);

        if (inProgressOrders.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inbox_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  '진행중인 주문이 없습니다',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: inProgressOrders.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final order = inProgressOrders[index];
            return _buildOrderCard(order, true);
          },
        );
      },
    );
  }

  Widget _buildCompletedTab() {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final completedOrders = orderProvider.todayOrders
            .where((order) => order.status == OrderStatus.pickedUp ||
                             order.status == OrderStatus.delivered ||
                             order.status == OrderStatus.cancelled)
            .toList()
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt)); // 최신순

        if (completedOrders.isEmpty) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  '완료된 주문이 없습니다',
                  style: TextStyle(
                    color: Colors.grey,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: completedOrders.length,
          separatorBuilder: (context, index) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            final order = completedOrders[index];
            return _buildOrderCard(order, false);
          },
        );
      },
    );
  }

  Widget _buildOrderCard(Order order, bool isInProgress) {
    final statusColor = _getStatusColor(order.status);
    
    return GestureDetector(
      onTap: () => _showOrderDetailDialog(order),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: statusColor.withOpacity(0.3),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              spreadRadius: 1,
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // 왼쪽: 주문 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 상단: 주문 ID와 시간 정보
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        order.id,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Colors.black87,
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '주문: ${_formatTime(order.createdAt)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '접수: ${_formatTime(order.createdAt.add(const Duration(minutes: 1)))}',
                            style: const TextStyle(
                              fontSize: 12,
                              color: Colors.blue,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  // 메뉴 정보 (간략하게)
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '주문 메뉴',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                        const SizedBox(height: 6),
                        ...order.items.take(2).map((item) => Padding( // 최대 2개까지만 표시
                          padding: const EdgeInsets.symmetric(vertical: 2),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  item.name,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              Text(
                                '${item.quantity}개',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.grey[600],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _formatCurrency(item.totalPrice),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        )),
                        if (order.items.length > 2)
                          Padding(
                            padding: const EdgeInsets.only(top: 4),
                            child: Text(
                              '외 ${order.items.length - 2}개 메뉴',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[500],
                                fontStyle: FontStyle.italic,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  // 고객 요청사항
                  if (order.notes != null && order.notes!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.orange[50],
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.orange[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.message_outlined,
                            size: 16,
                            color: Colors.orange[700],
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              order.notes!,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.orange[800],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  
                  const SizedBox(height: 8),
                  
                  // 총 금액
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '총 금액',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      Text(
                        _formatCurrency(order.finalAmount),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            const SizedBox(width: 16),
            
            // 오른쪽: 상태 표시 (단일 원형)
            _buildSingleStatusIndicator(order, isInProgress),
          ],
        ),
      ),
    );
  }

  // 단일 원형 상태 표시 (새로운 시스템)
  Widget _buildSingleStatusIndicator(Order order, bool isInProgress) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final statusColor = _getStatusColor(order.status);
        final progress = order.status == OrderStatus.preparing 
            ? orderProvider.getCookingProgress(order.id) 
            : 0.0;
        final remainingTime = orderProvider.getFormattedRemainingTime(order.id);
        
        return Column(
          children: [
            // 원형 상태 표시 (클릭 가능)
            GestureDetector(
              onTap: isInProgress ? () => _handleStatusClick(order) : null,
              child: Container(
                width: 80,
                height: 80,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    // 배경 원
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: statusColor,
                        boxShadow: [
                          BoxShadow(
                            color: statusColor.withOpacity(0.3),
                            spreadRadius: 2,
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                    
                    // 조리중일 때 진행률 표시
                    if (order.status == OrderStatus.preparing && progress > 0) ...[
                      // 남은 시간에 따른 색상 결정 (5분 미만 시 빨간색)
                      Builder(
                        builder: (context) {
                          final remainingSeconds = orderProvider.getRemainingSeconds(order.id);
                          final progressColor = remainingSeconds <= 300 // 5분 = 300초
                              ? Colors.red[400]! 
                              : Colors.white;
                          
                          return SizedBox(
                            width: 88,
                            height: 88,
                            child: CircularProgressIndicator(
                              value: progress,
                              strokeWidth: 8, // 더 굵게 변경 (4 → 8)
                              backgroundColor: Colors.white.withOpacity(0.3),
                              valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                            ),
                          );
                        },
                      ),
                    ],
                    
                    // 상태 텍스트
                    Text(
                      order.status.displayName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            
            const SizedBox(height: 8),
            
            // 조리 시간 표시 (조리중일 때만)
            if (order.status == OrderStatus.preparing && remainingTime != '00:00') ...[
              // 남은 시간에 따른 색상 결정
              Builder(
                builder: (context) {
                  final remainingSeconds = orderProvider.getRemainingSeconds(order.id);
                  final isUrgent = remainingSeconds <= 300; // 5분 미만이면 긴급
                  
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isUrgent ? Colors.red[100] : Colors.blue[100],
                      borderRadius: BorderRadius.circular(12),
                      border: isUrgent 
                          ? Border.all(color: Colors.red[300]!, width: 1)
                          : null,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isUrgent) ...[
                          Icon(
                            Icons.warning,
                            size: 12,
                            color: Colors.red[700],
                          ),
                          const SizedBox(width: 4),
                        ],
                        Text(
                          remainingTime,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isUrgent ? Colors.red[800] : Colors.blue[800],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ],
            
            // 단계 진행 버튼 제거 (원형만 클릭 가능)
          ],
        );
      },
    );
  }



  // 상태 클릭 핸들러
  void _handleStatusClick(Order order) {
    switch (order.status) {
      case OrderStatus.pending:
        _acceptOrder(order.id);
        break;
      case OrderStatus.preparing:
        _showCookingStatusDialog(order.id);
        break;
      case OrderStatus.ready:
        _showReadyOrderDialog(order.id);
        break;
      default:
        break;
    }
  }

  // 주문 접수 (조리시간 선택 팝업)
  void _acceptOrder(String orderId) {
    _showCookingTimeDialog(orderId);
  }

  // 조리시간 선택 팝업
  void _showCookingTimeDialog(String orderId) {
    int selectedMinutes = 15; // 기본값
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Row(
                children: [
                  Icon(Icons.timer, color: Colors.orange, size: 28),
                  SizedBox(width: 12),
                  Text(
                    '조리시간 설정',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '예상 조리시간을 선택해주세요',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey,
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // 시간 선택 버튼들
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [10, 15, 20, 25, 30].map((minutes) {
                      final isSelected = selectedMinutes == minutes;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            selectedMinutes = minutes;
                          });
                        },
                        child: Container(
                          width: 80,
                          height: 50,
                          decoration: BoxDecoration(
                            color: isSelected ? Colors.orange : Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? Colors.orange : Colors.grey[300]!,
                              width: 2,
                            ),
                            boxShadow: isSelected ? [
                              BoxShadow(
                                color: Colors.orange.withOpacity(0.3),
                                spreadRadius: 2,
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ] : null,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$minutes분',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? Colors.white : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // 선택된 시간 표시
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.schedule, color: Colors.orange[700], size: 20),
                        const SizedBox(width: 8),
                        Text(
                          '선택된 조리시간: $selectedMinutes분',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Colors.orange[800],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    '취소',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                    _startCooking(orderId, selectedMinutes);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.play_arrow, size: 20),
                      SizedBox(width: 8),
                      Text(
                        '조리시작',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 조리 시작
  void _startCooking(String orderId, int cookingMinutes) {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    orderProvider.acceptOrderWithCookingTime(orderId, cookingMinutes);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('주문이 접수되었습니다. $cookingMinutes분 조리를 시작하세요!'),
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.orange,
        action: SnackBarAction(
          label: '확인',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  // 조리중 상태 변경 다이얼로그
  void _showCookingStatusDialog(String orderId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.restaurant, color: Colors.blue, size: 28),
              SizedBox(width: 12),
              Text(
                '조리 상태 변경',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '조리 상태를 변경하시겠습니까?',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 20),
              
              // 시간 연장 옵션들
              _buildStatusOption(
                icon: Icons.add_alarm,
                title: '5분 연장',
                subtitle: '조리 시간을 5분 더 연장합니다',
                color: Colors.orange,
                onTap: () {
                  Navigator.of(context).pop();
                  _extendCookingTime(orderId, 5);
                },
              ),
              
              const SizedBox(height: 12),
              
              _buildStatusOption(
                icon: Icons.add_alarm,
                title: '10분 연장',
                subtitle: '조리 시간을 10분 더 연장합니다',
                color: Colors.orange[700]!,
                onTap: () {
                  Navigator.of(context).pop();
                  _extendCookingTime(orderId, 10);
                },
              ),
              
              const SizedBox(height: 12),
              
              _buildStatusOption(
                icon: Icons.check_circle,
                title: '조리 완료',
                subtitle: '조리가 완료되어 픽업 대기 상태로 변경합니다',
                color: Colors.green,
                onTap: () {
                  Navigator.of(context).pop();
                  _markOrderReady(orderId);
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                '취소',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[600],
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // 상태 옵션 위젯
  Widget _buildStatusOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  // 조리 시간 연장
  void _extendCookingTime(String orderId, int minutes) {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    orderProvider.extendCookingTime(orderId, minutes);
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('조리 시간이 ${minutes}분 연장되었습니다!'),
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.orange,
        action: SnackBarAction(
          label: '확인',
          textColor: Colors.white,
          onPressed: () {},
        ),
      ),
    );
  }

  // 조리 완료
  void _markOrderReady(String orderId) {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    orderProvider.markOrderReady(orderId);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('조리가 완료되었습니다!'),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
  }

  // 조리 완료된 주문 처리 다이얼로그
  void _showReadyOrderDialog(String orderId) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 28),
              SizedBox(width: 12),
              Text(
                '조리 완료',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '조리가 완료된 주문입니다.',
                style: TextStyle(fontSize: 16, color: Colors.black87),
              ),
              SizedBox(height: 8),
              Text(
                '• 픽업 완료: 고객이 픽업한 경우\n• 완료 처리: 직접 완료 처리하는 경우\n\n※ 30분 후 자동으로 완료 처리됩니다.',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(
                '취소',
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _markOrderCompleted(orderId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('완료 처리'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _markOrderPickedUp(orderId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('픽업 완료'),
            ),
          ],
        );
      },
    );
  }

  // 픽업 완료
  void _markOrderPickedUp(String orderId) {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    orderProvider.markOrderPickedUp(orderId);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('픽업이 완료되었습니다!'),
        duration: Duration(seconds: 2),
        backgroundColor: Colors.purple,
      ),
    );
  }

  // 주문 수동 완료
  void _markOrderCompleted(String orderId) {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    orderProvider.markOrderCompleted(orderId);
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('주문이 완료 처리되었습니다!'),
        backgroundColor: Colors.orange,
        duration: Duration(seconds: 2),
      ),
    );
  }



  // 주문 상세 팝업
  void _showOrderDetailDialog(Order order) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            width: MediaQuery.of(context).size.width * 0.9,
            height: MediaQuery.of(context).size.height * 0.8,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 헤더
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '주문 상세',
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '주문번호: ${order.id}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                Divider(color: Colors.grey[300]),
                const SizedBox(height: 16),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 고객 정보
                        _buildDetailSection(
                          '고객 정보',
                          Icons.person,
                          [
                            _buildDetailRow('고객명', order.customerName),
                            _buildDetailRow('연락처', order.customerPhone),
                            _buildDetailRow('주소', order.address),
                          ],
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // 주문 시간 정보
                        _buildDetailSection(
                          '주문 정보',
                          Icons.access_time,
                          [
                            _buildDetailRow('주문 시간', _formatTime(order.createdAt)),
                            _buildDetailRow('상태', order.status.displayName),
                            if (order.completedAt != null)
                              _buildDetailRow('완료 시간', _formatTime(order.completedAt!)),
                          ],
                        ),
                        
                        const SizedBox(height: 24),
                        
                        // 주문 메뉴
                        _buildMenuSection(order.items),
                        
                        const SizedBox(height: 24),
                        
                        // 고객 요청사항
                        if (order.notes != null && order.notes!.isNotEmpty)
                          _buildDetailSection(
                            '고객 요청사항',
                            Icons.message,
                            [
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.orange[50],
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(color: Colors.orange[200]!),
                                ),
                                child: Text(
                                  order.notes!,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.orange[800],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        
                        const SizedBox(height: 24),
                        
                        // 결제 정보
                        _buildDetailSection(
                          '결제 정보',
                          Icons.payment,
                          [
                            _buildDetailRow('메뉴 금액', _formatCurrency(order.totalAmount)),
                            _buildDetailRow('배달비', _formatCurrency(order.deliveryFee)),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.blue[50],
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text(
                                    '총 결제 금액',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    _formatCurrency(order.finalAmount),
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.blue[700],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailSection(String title, IconData icon, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: Colors.blue[600]),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...children,
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuSection(List<OrderItem> items) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.restaurant_menu, size: 20, color: Colors.blue[600]),
            const SizedBox(width: 8),
            const Text(
              '주문 메뉴',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        ...items.map((item) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey[200]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                  Text(
                    '${item.quantity}개',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              
              // 옵션 표시
              if (item.options.isNotEmpty) ...[
                const SizedBox(height: 8),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  children: item.options.map((option) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${option.name}: ${option.value}${option.additionalPrice > 0 ? ' (+${_formatCurrency(option.additionalPrice)})' : ''}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.blue[800],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  )).toList(),
                ),
              ],
              
              const SizedBox(height: 8),
              
              // 가격 정보
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '기본 가격: ${_formatCurrency(item.basePrice)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      if (item.unitPrice != item.basePrice)
                        Text(
                          '개당: ${_formatCurrency(item.unitPrice)}',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      Text(
                        '소계: ${_formatCurrency(item.totalPrice)}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        )),
      ],
    );
  }
}