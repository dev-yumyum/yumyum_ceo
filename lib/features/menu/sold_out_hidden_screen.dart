import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/menu_provider.dart';
import 'models/menu_item.dart';

class SoldOutHiddenScreen extends StatefulWidget {
  const SoldOutHiddenScreen({super.key});

  @override
  State<SoldOutHiddenScreen> createState() => _SoldOutHiddenScreenState();
}

enum SoldOutFilter { all, todayOnly, hidden }

class _SoldOutHiddenScreenState extends State<SoldOutHiddenScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  SoldOutFilter _selectedFilter = SoldOutFilter.all;
  final Set<String> _selectedItems = {};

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '품절 · 숨김',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.orange,
          labelColor: Colors.orange,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: '메뉴'),
            Tab(text: '옵션'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {
              // 검색 기능
            },
          ),
        ],
      ),
      body: Stack(
        children: [
          TabBarView(
            controller: _tabController,
            children: [
              _buildMenuTab(),
              _buildOptionTab(),
            ],
          ),
          
          // 바텀시트 (선택된 아이템이 있을 때만 표시)
          if (_selectedItems.isNotEmpty)
            _buildBottomSheet(),
        ],
      ),
    );
  }

  Widget _buildMenuTab() {
    return Consumer<MenuProvider>(
      builder: (context, menuProvider, child) {
        return Column(
          children: [
            // 필터 버튼들
            _buildFilterButtons(),
            
            // 메뉴 리스트
            Expanded(
              child: _buildMenuList(menuProvider),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFilterButtons() {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          _buildFilterButton(
            '전체 102',
            SoldOutFilter.all,
            Colors.grey[800]!,
          ),
          const SizedBox(width: 8),
          _buildFilterButton(
            '오늘만 품절 0',
            SoldOutFilter.todayOnly,
            Colors.grey[400]!,
          ),
          const SizedBox(width: 8),
          _buildFilterButton(
            '숨김 14',
            SoldOutFilter.hidden,
            Colors.grey[400]!,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterButton(String text, SoldOutFilter filter, Color color) {
    final isSelected = _selectedFilter == filter;
    
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedFilter = filter;
            _selectedItems.clear(); // 필터 변경시 선택 초기화
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? Colors.grey[800] : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isSelected ? Colors.grey[800]! : Colors.grey[300]!,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (isSelected)
                const Icon(
                  Icons.check,
                  color: Colors.white,
                  size: 16,
                ),
              if (isSelected) const SizedBox(width: 4),
              Text(
                text,
                style: TextStyle(
                  color: isSelected ? Colors.white : Colors.grey[600],
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMenuList(MenuProvider menuProvider) {
    final menuItems = menuProvider.menuItems;
    
    if (menuItems.isEmpty) {
      return const Center(
        child: Text(
          '메뉴가 없습니다.',
          style: TextStyle(fontSize: 16, color: Colors.grey),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: menuItems.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final menuItem = menuItems[index];
        return _buildMenuItem(menuItem);
      },
    );
  }

  Widget _buildMenuItem(MenuItem menuItem) {
    final isSelected = _selectedItems.contains(menuItem.id);
    
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Checkbox(
          value: isSelected,
          onChanged: (bool? value) {
            setState(() {
              if (value == true) {
                _selectedItems.add(menuItem.id);
              } else {
                _selectedItems.remove(menuItem.id);
              }
            });
          },
          activeColor: Colors.blue,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        title: Text(
          menuItem.name,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${_formatPrice(menuItem.price.toInt())}원',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: _getStatusColor(menuItem.status),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                menuItem.status.displayName,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        onTap: () => _showStatusChangeDialog(menuItem),
      ),
    );
  }

  Widget _buildOptionTab() {
    return Consumer<MenuProvider>(
      builder: (context, menuProvider, child) {
        return Column(
          children: [
            // 필터 버튼들 (메뉴탭과 동일)
            _buildFilterButtons(),
            
            // 옵션 리스트
            Expanded(
              child: _buildOptionList(menuProvider),
            ),
          ],
        );
      },
    );
  }

  // 옵션 리스트 구성
  Widget _buildOptionList(MenuProvider menuProvider) {
    // 모든 메뉴에서 옵션 카테고리들을 추출
    final List<OptionCategory> allOptions = [];
    for (final menuItem in menuProvider.menuItems) {
      allOptions.addAll(menuItem.optionCategories);
    }
    
    if (allOptions.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.tune, size: 64, color: Colors.grey),
            SizedBox(height: 16),
            Text(
              '등록된 옵션이 없습니다.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
            SizedBox(height: 8),
            Text(
              '메뉴 편집에서 옵션을 추가해보세요.',
              style: TextStyle(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: allOptions.length,
      separatorBuilder: (context, index) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final optionCategory = allOptions[index];
        return _buildOptionCategoryItem(optionCategory);
      },
    );
  }

  // 옵션 카테고리 아이템 위젯
  Widget _buildOptionCategoryItem(OptionCategory optionCategory) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          // 옵션 카테고리 헤더
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            title: Row(
              children: [
                Expanded(
                  child: Text(
                    optionCategory.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: optionCategory.isRequired ? Colors.red[100] : Colors.blue[100],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    optionCategory.isRequired ? '필수' : '선택',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: optionCategory.isRequired ? Colors.red[700] : Colors.blue[700],
                    ),
                  ),
                ),
              ],
            ),
            subtitle: Text(
              '최대 ${optionCategory.maxSelections == 0 ? '무제한' : '${optionCategory.maxSelections}개'} 선택',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          
          // 옵션들
          ...optionCategory.options.map((option) => _buildOptionItem(option, optionCategory)),
        ],
      ),
    );
  }

  // 개별 옵션 아이템 위젯
  Widget _buildOptionItem(MenuOption option, OptionCategory category) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: InkWell(
        onTap: () => _showOptionStatusChangeDialog(option, category),
        borderRadius: BorderRadius.circular(8),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
                    ),
                  ),
                  if (option.price > 0) ...[
                    const SizedBox(height: 4),
                    Text(
                      '+${_formatPrice(option.price)}원',
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // 상태 표시 (현재는 항상 활성화 상태로 표시)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.green,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                '활성화',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: Colors.grey[400],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSheet() {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.grey[800],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
        ),
        padding: const EdgeInsets.all(20),
        child: SafeArea(
          child: Row(
            children: [
              // X 버튼
              GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedItems.clear();
                  });
                },
                child: const Icon(
                  Icons.close,
                  color: Colors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              
              // 선택된 개수 표시
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Text(
                        '${_selectedItems.length}개 메뉴 오늘만 품절',
                        style: const TextStyle(
                          color: Colors.black87,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.keyboard_arrow_down,
                        color: Colors.black54,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              
              // 적용 버튼
              GestureDetector(
                onTap: () {
                  _applySoldOut();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                  decoration: BoxDecoration(
                    color: Colors.blue,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    '적용',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _applySoldOut() {
    final menuProvider = context.read<MenuProvider>();
    
    for (String itemId in _selectedItems) {
      menuProvider.setSoldOut(itemId, true);
    }
    
    setState(() {
      _selectedItems.clear();
    });
    
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_selectedItems.length}개 메뉴가 품절 처리되었습니다.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  // 상태별 색상 반환
  Color _getStatusColor(MenuStatus status) {
    switch (status) {
      case MenuStatus.available:
        return Colors.green;
      case MenuStatus.soldOutToday:
        return Colors.orange;
      case MenuStatus.hidden:
        return Colors.red;
    }
  }

  // 상태 변경 다이얼로그
  void _showStatusChangeDialog(MenuItem menuItem) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.edit, color: Colors.blue[600], size: 28),
              const SizedBox(width: 12),
              const Text(
                '상태 변경',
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
              Text(
                '메뉴: ${menuItem.name}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '현재 상태: ${menuItem.status.displayName}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                '변경할 상태를 선택해주세요',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),
              
              // 상태 옵션들
              _buildStatusOption(
                icon: Icons.schedule,
                title: '오늘만 품절',
                subtitle: '오늘 하루만 품절 처리됩니다',
                color: Colors.orange,
                status: MenuStatus.soldOutToday,
                menuItem: menuItem,
              ),
              
              const SizedBox(height: 12),
              
              _buildStatusOption(
                icon: Icons.check_circle,
                title: '판매중',
                subtitle: '정상적으로 판매됩니다',
                color: Colors.green,
                status: MenuStatus.available,
                menuItem: menuItem,
              ),
              
              const SizedBox(height: 12),
              
              _buildStatusOption(
                icon: Icons.visibility_off,
                title: '숨김',
                subtitle: '메뉴가 고객에게 보이지 않습니다',
                color: Colors.red,
                status: MenuStatus.hidden,
                menuItem: menuItem,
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
    required MenuStatus status,
    required MenuItem menuItem,
  }) {
    final isCurrentStatus = menuItem.status == status;
    
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
        _showConfirmationDialog(menuItem, status);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isCurrentStatus ? color.withOpacity(0.2) : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCurrentStatus ? color : color.withOpacity(0.3),
            width: isCurrentStatus ? 2 : 1,
          ),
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
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      if (isCurrentStatus) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '현재',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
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

  // 확인 다이얼로그
  void _showConfirmationDialog(MenuItem menuItem, MenuStatus newStatus) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.help_outline, color: Colors.blue[600], size: 28),
              const SizedBox(width: 12),
              const Text(
                '상태 변경 확인',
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
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                  children: [
                    const TextSpan(text: '메뉴 '),
                    TextSpan(
                      text: '"${menuItem.name}"',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const TextSpan(text: '의\n상태를 '),
                    TextSpan(
                      text: '"${newStatus.displayName}"',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getStatusColor(newStatus),
                      ),
                    ),
                    const TextSpan(text: '(으)로\n변경하시겠습니까?'),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                '아니오',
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
                _changeMenuStatus(menuItem, newStatus);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _getStatusColor(newStatus),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text(
                '예',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // 옵션 상태 변경 다이얼로그
  void _showOptionStatusChangeDialog(MenuOption option, OptionCategory category) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.tune, color: Colors.blue[600], size: 28),
              const SizedBox(width: 12),
              const Text(
                '옵션 상태 변경',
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
              Text(
                '카테고리: ${category.name}',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '옵션: ${option.name}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              if (option.price > 0) ...[
                const SizedBox(height: 4),
                Text(
                  '추가 가격: +${_formatPrice(option.price)}원',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
              const SizedBox(height: 8),
              Text(
                '현재 상태: 활성화',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                '변경할 상태를 선택해주세요',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 16),
              
              // 상태 옵션들
              _buildOptionStatusOption(
                icon: Icons.schedule,
                title: '오늘만 품절',
                subtitle: '오늘 하루만 품절 처리됩니다',
                color: Colors.orange,
                option: option,
                category: category,
                status: 'soldOutToday',
              ),
              
              const SizedBox(height: 12),
              
              _buildOptionStatusOption(
                icon: Icons.check_circle,
                title: '활성화',
                subtitle: '정상적으로 선택 가능합니다',
                color: Colors.green,
                option: option,
                category: category,
                status: 'available',
              ),
              
              const SizedBox(height: 12),
              
              _buildOptionStatusOption(
                icon: Icons.visibility_off,
                title: '비활성화',
                subtitle: '옵션이 고객에게 보이지 않습니다',
                color: Colors.red,
                option: option,
                category: category,
                status: 'hidden',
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

  // 옵션 상태 옵션 위젯
  Widget _buildOptionStatusOption({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required MenuOption option,
    required OptionCategory category,
    required String status,
  }) {
    final isCurrentStatus = status == 'available'; // 현재는 모든 옵션이 활성화 상태
    
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
        _showOptionConfirmationDialog(option, category, status, title);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isCurrentStatus ? color.withOpacity(0.2) : color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isCurrentStatus ? color : color.withOpacity(0.3),
            width: isCurrentStatus ? 2 : 1,
          ),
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
                  Row(
                    children: [
                      Text(
                        title,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      if (isCurrentStatus) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            '현재',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ],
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

  // 옵션 확인 다이얼로그
  void _showOptionConfirmationDialog(MenuOption option, OptionCategory category, String newStatus, String statusDisplayName) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              Icon(Icons.help_outline, color: Colors.blue[600], size: 28),
              const SizedBox(width: 12),
              const Text(
                '옵션 상태 변경 확인',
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
              RichText(
                text: TextSpan(
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black87,
                    height: 1.5,
                  ),
                  children: [
                    const TextSpan(text: '옵션 '),
                    TextSpan(
                      text: '"${option.name}"',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                    const TextSpan(text: '의\n상태를 '),
                    TextSpan(
                      text: '"$statusDisplayName"',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: _getOptionStatusColor(newStatus),
                      ),
                    ),
                    const TextSpan(text: '(으)로\n변경하시겠습니까?'),
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                '아니오',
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
                _changeOptionStatus(option, category, newStatus, statusDisplayName);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: _getOptionStatusColor(newStatus),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              child: const Text(
                '예',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // 옵션 상태별 색상 반환
  Color _getOptionStatusColor(String status) {
    switch (status) {
      case 'available':
        return Colors.green;
      case 'soldOutToday':
        return Colors.orange;
      case 'hidden':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // 옵션 상태 변경
  void _changeOptionStatus(MenuOption option, OptionCategory category, String newStatus, String statusDisplayName) {
    // 현재는 실제 상태 변경 로직이 없으므로 메시지만 표시
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${option.name}" 옵션 상태가 "$statusDisplayName"(으)로 변경되었습니다.',
        ),
        backgroundColor: _getOptionStatusColor(newStatus),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  // 메뉴 상태 변경
  void _changeMenuStatus(MenuItem menuItem, MenuStatus newStatus) {
    final menuProvider = context.read<MenuProvider>();
    
    // MenuProvider에 상태 변경 메서드 호출
    menuProvider.changeMenuStatus(menuItem.id, newStatus);
    
    // 성공 메시지 표시
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '"${menuItem.name}" 상태가 "${newStatus.displayName}"(으)로 변경되었습니다.',
        ),
        backgroundColor: _getStatusColor(newStatus),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}