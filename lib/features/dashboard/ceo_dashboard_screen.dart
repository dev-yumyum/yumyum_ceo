import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../shared/widgets/loading_widget.dart';
import '../orders/providers/order_provider.dart';
import '../restaurant/providers/restaurant_provider.dart';
import '../order_management/order_management_screen.dart';
import '../menu/sold_out_hidden_screen.dart';
import '../menu/menu_edit_add_screen.dart';
import '../reviews/review_management_screen.dart';
import '../store_info/store_info_screen.dart';
import '../store_info/operating_hours_screen.dart';
import 'widgets/restaurant_header_widget.dart';
import 'widgets/today_orders_widget.dart';
import 'widgets/operational_status_widget.dart';
import 'widgets/operational_summary_widget.dart';
import 'widgets/bottom_navigation_widget.dart';

class CeoDashboardScreen extends StatefulWidget {
  const CeoDashboardScreen({super.key});

  @override
  State<CeoDashboardScreen> createState() => _CeoDashboardScreenState();
}

class _CeoDashboardScreenState extends State<CeoDashboardScreen> {
  int _currentIndex = 0;
  
  // 정산 관련 상태 변수들
  double _accumulatedAmount = 0.0; // 누적 정산 예정금액
  List<Map<String, dynamic>> _weeklySettlements = []; // 주간별 정산 내역
  
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
      _initializeSettlementData();
    });
  }

  Future<void> _loadData() async {
    final orderProvider = Provider.of<OrderProvider>(context, listen: false);
    await orderProvider.loadTodayOrders();
  }

  Future<void> _refreshData() async {
    try {
      await _loadData();
      await Future.delayed(const Duration(milliseconds: 500));
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('데이터가 업데이트되었습니다'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      // 에러 처리
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Consumer2<RestaurantProvider, OrderProvider>(
          builder: (context, restaurantProvider, orderProvider, child) {
            if (restaurantProvider.isLoading) {
              return const LoadingWidget(message: '데이터를 불러오는 중...');
            }

            return Column(
              children: [
                // 공통 헤더 (모든 탭에서 표시, 탭에 따라 정보 표시 여부 결정)
                const RestaurantHeaderWidget(),
                
                // 탭별 컨텐츠
                Expanded(
                  child: _buildCurrentScreen(),
                ),
                
                // 하단 네비게이션
                BottomNavigationWidget(
                  currentIndex: _currentIndex,
                  onTap: (index) {
                    setState(() {
                      _currentIndex = index;
                    });
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_currentIndex) {
      case 0:
        return _buildHomeScreen();
      case 1:
        return _buildOrderScreen();
      case 2:
        return _buildManagementScreen();
      default:
        return _buildHomeScreen();
    }
  }

  Widget _buildHomeScreen() {
    return RefreshIndicator(
      onRefresh: _refreshData,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          children: [
            // 상단 여백
            const SizedBox(height: 16),
            
            // Today's orders 섹션
            const TodayOrdersWidget(),
            
            // Operational Status 섹션
            const OperationalStatusWidget(),
            
            // Operational Summary 섹션 (운영 현황)
            const OperationalSummaryWidget(),
            
            // 하단 여백
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderScreen() {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: const OrderManagementContent(),
    );
  }

  Widget _buildManagementScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 페이지 제목
          const Text(
            '셀프서비스',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 24),
          
          // 정산관리 박스 (맨 위로 이동)
          _buildSettlementSection(),
          
          const SizedBox(height: 20),
          
          // 메뉴 관리 박스
          _buildMenuSection(
            title: '메뉴 관리',
            icon: Icons.restaurant_menu,
            iconColor: Colors.orange,
            items: [
              _MenuItem(
                icon: Icons.visibility_off,
                title: '품절 · 숨김',
                subtitle: '메뉴 품절 처리 및 숨김 설정',
                onTap: () => _navigateToSoldOutHidden(),
              ),
                                  _MenuItem(
                      icon: Icons.edit,
                      title: '메뉴 편집 · 추가',
                      subtitle: '메뉴 정보 수정 및 신규 메뉴 등록',
                      onTap: () => _navigateToMenuEditAdd(),
                    ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // 매장 관리 박스
          _buildMenuSection(
            title: '매장관리',
            icon: Icons.store,
            iconColor: Colors.blue,
            items: [
              _MenuItem(
                icon: Icons.star_rate,
                title: '리뷰관리',
                subtitle: '고객 리뷰 확인 및 답변 관리',
                onTap: () => _navigateToReviewManagement(),
              ),
              _MenuItem(
                icon: Icons.info_outline,
                title: '매장정보',
                subtitle: '매장 기본 정보 및 소개글 관리',
                onTap: () => _navigateToStoreInfo(),
              ),
              _MenuItem(
                icon: Icons.access_time,
                title: '영업시간 · 휴무',
                subtitle: '영업시간 설정 및 휴무일 관리',
                onTap: _navigateToOperatingHours,
              ),
            ],
          ),
          
          const SizedBox(height: 20),
          
          // 기타 박스
          _buildMenuSection(
            title: '기타',
            icon: Icons.more_horiz,
            iconColor: Colors.green,
            items: [
              _MenuItem(
                icon: Icons.notifications_outlined,
                title: '알림 설정',
                subtitle: '푸시 알림 및 알림음 설정',
                onTap: () => _showComingSoon('알림 설정'),
              ),
              _MenuItem(
                icon: Icons.campaign,
                title: '공지사항',
                subtitle: '서비스 공지사항 및 업데이트',
                onTap: () => _showComingSoon('공지사항'),
              ),
              _MenuItem(
                icon: Icons.headset_mic,
                title: '고객센터',
                subtitle: '문의하기 및 자주 묻는 질문',
                onTap: () => _showComingSoon('고객센터'),
              ),
            ],
          ),
          
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  // 메뉴 섹션 박스 빌더
  Widget _buildMenuSection({
    required String title,
    required IconData icon,
    required Color iconColor,
    required List<_MenuItem> items,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 섹션 헤더
          Container(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    icon,
                    color: iconColor,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          
          // 메뉴 항목들
          ...items.asMap().entries.map((entry) {
            final index = entry.key;
            final item = entry.value;
            final isLast = index == items.length - 1;
            
            return Column(
              children: [
                if (index > 0) 
                  Divider(height: 1, color: Colors.grey[200]),
                _buildMenuItem(item),
                if (isLast) const SizedBox(height: 8),
              ],
            );
          }).toList(),
        ],
      ),
    );
  }

  // 개별 메뉴 항목 빌더
  Widget _buildMenuItem(_MenuItem item) {
    return InkWell(
      onTap: item.onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        child: Row(
          children: [
            Icon(
              item.icon,
              color: Colors.grey[600],
              size: 20,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              color: Colors.grey[400],
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  // 품절·숨김 페이지로 이동
  void _navigateToSoldOutHidden() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const SoldOutHiddenScreen(),
      ),
    );
  }

  // 메뉴 편집·추가 페이지로 이동
  void _navigateToMenuEditAdd() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const MenuEditAddScreen(),
      ),
    );
  }

  // 리뷰관리 페이지로 이동
  void _navigateToReviewManagement() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const ReviewManagementScreen(),
      ),
    );
  }

  // 매장정보 페이지로 이동
  void _navigateToStoreInfo() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const StoreInfoScreen(),
      ),
    );
  }

  // 영업시간·휴무 페이지로 이동
  void _navigateToOperatingHours() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => const OperatingHoursScreen(),
      ),
    );
  }

  // 정산 데이터 초기화
  void _initializeSettlementData() {
    setState(() {
      // 예시 데이터 - 실제로는 서버에서 가져와야 함
      _weeklySettlements = [
        {
          'startDate': DateTime.now().subtract(const Duration(days: 14)),
          'endDate': DateTime.now().subtract(const Duration(days: 8)),
          'amount': 1247000.0,
          'isSettled': false, // 정산 받지 않음
        },
        {
          'startDate': DateTime.now().subtract(const Duration(days: 7)),
          'endDate': DateTime.now().subtract(const Duration(days: 1)),
          'amount': 1600000.0,
          'isSettled': false, // 정산 받지 않음
        },
      ];
      
      _accumulatedAmount = _calculateAccumulatedAmount();
    });
  }

  // 누적 정산 예정금액 계산
  double _calculateAccumulatedAmount() {
    double total = 0.0;
    final now = DateTime.now();
    
    // 현재 날짜를 기준으로 정산 예정 주간들을 확인
    for (final settlement in _weeklySettlements) {
      final endDate = settlement['endDate'] as DateTime;
      final amount = settlement['amount'] as double;
      final isSettled = settlement['isSettled'] as bool;
      
      // 주간이 끝난 다음 수요일이 지났고, 아직 정산을 받지 않은 경우
      final settlementDate = _getNextWednesday(endDate);
      if (now.isAfter(settlementDate) && !isSettled) {
        total += amount;
      }
    }
    
    return total;
  }

  // 다음 수요일 날짜 계산 (정산 예정일)
  DateTime _getNextWednesday(DateTime date) {
    final daysSinceMonday = date.weekday - 1;
    final nextWednesday = date.add(Duration(days: 7 - daysSinceMonday + 2)); // 다음 주 수요일
    return nextWednesday;
  }

  // 정산 예정금액 포맷팅
  String _formatSettlementAmount() {
    if (_accumulatedAmount == 0) {
      return '₩0';
    }
    return '₩${_accumulatedAmount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}';
  }

  // 정산 상태 메시지
  String _getSettlementStatusMessage() {
    final pendingCount = _weeklySettlements.where((s) => !(s['isSettled'] as bool)).length;
    
    if (pendingCount == 0) {
      return '모든 정산이 완료되었습니다';
    } else if (pendingCount == 1) {
      return '1주간 매출 정산 대기중';
    } else {
      return '$pendingCount주간 매출 누적 정산 대기중';
    }
  }

  // 정산관리 섹션 빌더
  Widget _buildSettlementSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 섹션 헤더
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.purple[50],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.account_balance_wallet,
                    color: Colors.purple[600],
                    size: 18,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  '정산관리',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          ),
          
          // 정산 예정금액 표시
          Container(
            margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.purple[50],
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.purple[100]!),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '정산 예정금액',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.purple[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatSettlementAmount(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        _getSettlementStatusMessage(),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                ElevatedButton(
                  onPressed: () => _showSettlementDialog(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple[600],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 2,
                  ),
                  child: const Text(
                    '정산받기',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 정산받기 다이얼로그 표시
  void _showSettlementDialog() {
    final TextEditingController amountController = TextEditingController();
    double requestAmount = 0.0;
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet,
                    color: Colors.purple[600],
                    size: 24,
                  ),
                  const SizedBox(width: 8),
                  const Text('정산받기'),
                ],
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 출금 가능 금액 표시
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.blue[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue[200]!),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '출금 가능 금액',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.blue[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatSettlementAmount(),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // 받을 금액 입력 섹션
                  Text(
                    '받을 금액',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  
                  Row(
                    children: [
                      // 전액 버튼
                      ElevatedButton(
                        onPressed: () {
                          setState(() {
                            requestAmount = _accumulatedAmount;
                            amountController.text = requestAmount.toStringAsFixed(0);
                          });
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.grey[100],
                          foregroundColor: Colors.black87,
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6),
                          ),
                          elevation: 0,
                        ),
                        child: const Text(
                          '전액',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                      
                      const SizedBox(width: 12),
                      
                      // 금액 입력 필드
                      Expanded(
                        child: TextFormField(
                          controller: amountController,
                          keyboardType: TextInputType.number,
                          decoration: InputDecoration(
                            hintText: '0',
                            prefixText: '₩ ',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                          ),
                          onChanged: (value) {
                            setState(() {
                              requestAmount = double.tryParse(value.replaceAll(',', '')) ?? 0.0;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // 안내 메시지
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.orange[200]!),
                    ),
                    child: const Text(
                      '• 정산은 영업일 기준 2-3일 소요됩니다.\n• 등록된 계좌로 입금됩니다.\n• 부분 정산 시 잔액은 다음 정산에 누적됩니다.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                        height: 1.4,
                      ),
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
                      color: Colors.grey[600],
                      fontSize: 16,
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: requestAmount > 0 && requestAmount <= _accumulatedAmount 
                    ? () {
                        Navigator.of(context).pop();
                        _processPartialSettlement(requestAmount);
                      }
                    : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple[600],
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    '정산 요청',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 정산 요청 완료 다이얼로그
  void _showSettlementRequestSuccess(double settledAmount) {
    final formattedAmount = '₩${settledAmount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}';
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(
                Icons.check_circle,
                color: Colors.green[600],
                size: 24,
              ),
              const SizedBox(width: 8),
              const Text('정산 요청 완료'),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 정산된 금액 표시
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green[200]!),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '정산 요청 금액',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.green[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formattedAmount,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 16),
              
              const Text(
                '정산 요청이 완료되었습니다.\n영업일 기준 2-3일 내에 등록된 계좌로 입금됩니다.',
                style: TextStyle(
                  fontSize: 16,
                  height: 1.5,
                ),
              ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[600],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                '확인',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }

  // 사용되지 않는 전액 정산 함수 제거됨 (부분 정산 기능으로 대체)

  // 부분 정산 처리
  void _processPartialSettlement(double requestAmount) {
    setState(() {
      double remainingAmount = requestAmount;
      
      // 정산 요청 금액만큼 차감하여 처리
      for (int i = 0; i < _weeklySettlements.length && remainingAmount > 0; i++) {
        if (!_weeklySettlements[i]['isSettled']) {
          double weeklyAmount = _weeklySettlements[i]['amount'] as double;
          
          if (weeklyAmount <= remainingAmount) {
            // 해당 주간 전액 정산
            _weeklySettlements[i]['isSettled'] = true;
            remainingAmount -= weeklyAmount;
          } else {
            // 해당 주간 부분 정산
            _weeklySettlements[i]['amount'] = weeklyAmount - remainingAmount;
            remainingAmount = 0;
          }
        }
      }
      
      // 누적 금액 재계산
      _accumulatedAmount = _calculateAccumulatedAmount();
    });
    
    _showSettlementRequestSuccess(requestAmount);
  }

  // 준비 중 메시지 표시
  void _showComingSoon(String feature) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.construction, color: Colors.orange[600], size: 28),
              const SizedBox(width: 12),
              const Text(
                '준비 중입니다',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '\"$feature\" 기능이 곧 추가될 예정입니다.',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue[600], size: 20),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        '더 나은 서비스를 위해 준비 중입니다.\n조금만 기다려주세요!',
                        style: TextStyle(fontSize: 14),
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
              style: TextButton.styleFrom(
                foregroundColor: Colors.blue[600],
              ),
              child: const Text(
                '확인',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        );
      },
    );
  }
}

// 메뉴 아이템 모델 클래스
class _MenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _MenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}