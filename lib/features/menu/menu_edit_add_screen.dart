import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/menu_provider.dart';
import 'models/menu_item.dart';
import 'menu_detail_edit_screen.dart';
import 'menu_reorder_screen.dart';

class MenuEditAddScreen extends StatefulWidget {
  const MenuEditAddScreen({super.key});

  @override
  State<MenuEditAddScreen> createState() => _MenuEditAddScreenState();
}

class _MenuEditAddScreenState extends State<MenuEditAddScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final Map<String, bool> _expandedCategories = {};

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _searchController.dispose();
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
          '메뉴 편집 · 추가',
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
            Tab(text: '메뉴 관리'),
            Tab(text: '옵션 관리'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildMenuManagementTab(),
          _buildOptionManagementTab(),
        ],
      ),
    );
  }

  // 메뉴 관리 탭
  Widget _buildMenuManagementTab() {
    return Consumer<MenuProvider>(
      builder: (context, menuProvider, child) {
        final groupedMenuItems = menuProvider.groupedMenuItems;
        
        return Column(
          children: [
            // 검색바
            Container(
              color: Colors.white,
              padding: const EdgeInsets.all(16),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: '메뉴를 검색하세요',
                  prefixIcon: const Icon(Icons.search, color: Colors.grey),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.orange),
                  ),
                  filled: true,
                  fillColor: Colors.grey[50],
                ),
                onChanged: (value) {
                  menuProvider.setSearchQuery(value);
                },
              ),
            ),
            
            // 메뉴 그룹 목록
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: groupedMenuItems.keys.length,
                itemBuilder: (context, index) {
                  final category = groupedMenuItems.keys.elementAt(index);
                  final menuItems = groupedMenuItems[category]!;
                  final isExpanded = _expandedCategories[category] ?? true;
                  
                  return _buildMenuGroup(category, menuItems, isExpanded);
                },
              ),
            ),
          ],
        );
      },
    );
  }

  // 옵션 관리 탭
  Widget _buildOptionManagementTab() {
    // 샘플 옵션 그룹 데이터
    final optionGroups = {
      '맵기 정도': ['순한맛', '보통', '매운맛', '아주매운맛'],
      '사이드 메뉴': ['계란후라이', '김치', '단무지', '콩나물'],
      '음료 선택': ['콜라', '사이다', '오렌지주스', '물'],
      '토핑 추가': ['치즈', '베이컨', '양파', '피클'],
      '사이즈 선택': ['소', '중', '대'],
    };

    return Column(
      children: [
        // 검색바
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: TextField(
            decoration: InputDecoration(
              hintText: '옵션 그룹을 검색하세요',
              prefixIcon: const Icon(Icons.search, color: Colors.grey),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Colors.orange),
              ),
              filled: true,
              fillColor: Colors.grey[50],
            ),
          ),
        ),
        
        // 옵션 그룹 목록
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: optionGroups.keys.length,
            itemBuilder: (context, index) {
              final groupName = optionGroups.keys.elementAt(index);
              final options = optionGroups[groupName]!;
              final isExpanded = _expandedCategories[groupName] ?? true;
              
              return _buildOptionGroup(groupName, options, isExpanded);
            },
          ),
        ),
      ],
    );
  }

  // 옵션 그룹 위젯
  Widget _buildOptionGroup(String groupName, List<String> options, bool isExpanded) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // 그룹 헤더
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    groupName,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Text(
                  '${options.length}개',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 12),
                
                // 순서변경 버튼
                GestureDetector(
                  onTap: () => _showReorderOptionsDialog(groupName, options),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.reorder, color: Colors.green[700], size: 14),
                        const SizedBox(width: 2),
                        Text(
                          '순서',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _expandedCategories[groupName] = !isExpanded;
                    });
                  },
                  child: Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          // 옵션 아이템들
          if (isExpanded)
            ...options.asMap().entries.map((entry) {
              final index = entry.key;
              final option = entry.value;
              return _buildOptionItem(option, index, options.length);
            }),
        ],
      ),
    );
  }

  // 옵션 아이템 위젯
  Widget _buildOptionItem(String option, int index, int totalCount) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // 순서 번호
            Container(
              width: 30,
              height: 30,
              decoration: BoxDecoration(
                color: Colors.blue[100],
                borderRadius: BorderRadius.circular(15),
              ),
              child: Center(
                child: Text(
                  '${index + 1}',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.blue[700],
                  ),
                ),
              ),
            ),
            
            const SizedBox(width: 16),
            
            // 옵션명
            Expanded(
              child: Text(
                option,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            
            // 상태 표시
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
          ],
        ),
      ),
    );
  }

  // 메뉴 그룹 위젯
  Widget _buildMenuGroup(String category, List<MenuItem> menuItems, bool isExpanded) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          // 그룹 헤더
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.orange[50],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    category,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Text(
                  '${menuItems.length}개',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(width: 12),
                
                // 메뉴 추가 버튼
                GestureDetector(
                  onTap: () => _showAddMenuDialog(category),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.add, color: Colors.green[700], size: 14),
                        const SizedBox(width: 2),
                        Text(
                          '추가',
                          style: TextStyle(
                            color: Colors.green[700],
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                
                // 그룹 이동 버튼
                GestureDetector(
                  onTap: () => _showMoveGroupDialog(category),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.swap_vert, color: Colors.blue[700], size: 14),
                        const SizedBox(width: 2),
                        Text(
                          '이동',
                          style: TextStyle(
                            color: Colors.blue[700],
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                
                // 그룹 삭제 버튼
                GestureDetector(
                  onTap: () => _showDeleteGroupDialog(category),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.red[100],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.delete_outline, color: Colors.red[700], size: 14),
                        const SizedBox(width: 2),
                        Text(
                          '삭제',
                          style: TextStyle(
                            color: Colors.red[700],
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    setState(() {
                      _expandedCategories[category] = !isExpanded;
                    });
                  },
                  child: Icon(
                    isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          
          // 메뉴 아이템들
          if (isExpanded)
            ...menuItems.map((menuItem) => _buildMenuItem(menuItem)),
        ],
      ),
    );
  }

  // 메뉴 아이템 위젯
  Widget _buildMenuItem(MenuItem menuItem) {
    return Container(
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: Colors.grey[200]!),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // 메뉴 이미지
            Container(
              width: 60,
              height: 60,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: menuItem.imageUrl != null
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        menuItem.imageUrl!,
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.restaurant, color: Colors.grey);
                        },
                      ),
                    )
                  : const Icon(Icons.restaurant, color: Colors.grey),
            ),
            
            const SizedBox(width: 16),
            
            // 메뉴 정보
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    menuItem.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_formatPrice(menuItem.price.toInt())}원',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: Colors.black87,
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
            ),
            
            // 버튼들
            Column(
              children: [
                // 이동 버튼
                GestureDetector(
                  onTap: () => _showMoveMenuDialog(menuItem),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.swap_horiz, color: Colors.blue[700], size: 12),
                        const SizedBox(width: 2),
                        Text(
                          '이동',
                          style: TextStyle(
                            color: Colors.blue[700],
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                
                // 삭제 버튼
                GestureDetector(
                  onTap: () => _showDeleteMenuDialog(menuItem),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.red[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.delete_outline, color: Colors.red[700], size: 12),
                        const SizedBox(width: 2),
                        Text(
                          '삭제',
                          style: TextStyle(
                            color: Colors.red[700],
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                
                // 편집 버튼
                GestureDetector(
                  onTap: () => _navigateToDetailEdit(menuItem),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.edit, color: Colors.grey[700], size: 12),
                        const SizedBox(width: 2),
                        Text(
                          '편집',
                          style: TextStyle(
                            color: Colors.grey[700],
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // 메뉴 추가 다이얼로그
  void _showAddMenuDialog(String selectedCategory) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final descriptionController = TextEditingController();
    MenuStatus selectedStatus = MenuStatus.available;
    String selectedMenuCategory = selectedCategory;
    final List<String> selectedOptionGroups = [];

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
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
                        const Text(
                          '메뉴 추가',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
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
                            // 상태 선택
                            const Text(
                              '판매 상태',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: MenuStatus.values.map((status) {
                                final isSelected = selectedStatus == status;
                                return Expanded(
                                  child: GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        selectedStatus = status;
                                      });
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 8),
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      decoration: BoxDecoration(
                                        color: isSelected ? _getStatusColor(status) : Colors.grey[100],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isSelected ? _getStatusColor(status) : Colors.grey[300]!,
                                        ),
                                      ),
                                      child: Text(
                                        status.displayName,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: isSelected ? Colors.white : Colors.black87,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            
                            const SizedBox(height: 20),
                            
                            // 메뉴명
                            _buildInputField(
                              label: '메뉴명',
                              controller: nameController,
                              hintText: '메뉴 이름을 입력하세요',
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // 가격
                            _buildInputField(
                              label: '가격',
                              controller: priceController,
                              hintText: '가격을 입력하세요',
                              keyboardType: TextInputType.number,
                              suffix: '원',
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // 메뉴 설명
                            _buildInputField(
                              label: '메뉴 설명',
                              controller: descriptionController,
                              hintText: '메뉴에 대한 설명을 입력하세요',
                              maxLines: 3,
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // 상위 메뉴 그룹
                            const Text(
                              '상위 메뉴 그룹',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Consumer<MenuProvider>(
                              builder: (context, menuProvider, child) {
                                final categories = menuProvider.groupedMenuItems.keys.toList();
                                return Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 16),
                                  decoration: BoxDecoration(
                                    border: Border.all(color: Colors.grey[300]!),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: DropdownButtonHideUnderline(
                                    child: DropdownButton<String>(
                                      value: selectedMenuCategory,
                                      isExpanded: true,
                                      onChanged: (String? newValue) {
                                        if (newValue != null) {
                                          setState(() {
                                            selectedMenuCategory = newValue;
                                          });
                                        }
                                      },
                                      items: categories.map<DropdownMenuItem<String>>((String value) {
                                        return DropdownMenuItem<String>(
                                          value: value,
                                          child: Text(value),
                                        );
                                      }).toList(),
                                    ),
                                  ),
                                );
                              },
                            ),
                            
                            const SizedBox(height: 16),
                            
                            // 메뉴 옵션
                            const Text(
                              '메뉴 옵션',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                border: Border.all(color: Colors.grey[300]!),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Column(
                                children: [
                                  if (selectedOptionGroups.isEmpty)
                                    const Text(
                                      '선택된 옵션 그룹이 없습니다.',
                                      style: TextStyle(color: Colors.grey),
                                    )
                                  else
                                    ...selectedOptionGroups.map((optionGroup) => 
                                      Container(
                                        margin: const EdgeInsets.only(bottom: 8),
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: Colors.blue[50],
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                optionGroup,
                                                style: const TextStyle(fontWeight: FontWeight.w500),
                                              ),
                                            ),
                                            GestureDetector(
                                              onTap: () {
                                                setState(() {
                                                  selectedOptionGroups.remove(optionGroup);
                                                });
                                              },
                                              child: const Icon(Icons.remove_circle, color: Colors.red),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  const SizedBox(height: 8),
                                  GestureDetector(
                                    onTap: () => _showOptionGroupSearchDialog(context, selectedOptionGroups, setState),
                                    child: Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: Colors.orange[50],
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(color: Colors.orange[200]!),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.add, color: Colors.orange[700]),
                                          const SizedBox(width: 8),
                                          Text(
                                            '옵션 그룹 추가',
                                            style: TextStyle(
                                              color: Colors.orange[700],
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    // 저장 버튼
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          _saveNewMenu(
                            nameController.text,
                            priceController.text,
                            descriptionController.text,
                            selectedStatus,
                            selectedMenuCategory,
                            selectedOptionGroups,
                          );
                          Navigator.of(context).pop();
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          '메뉴 저장',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 옵션 그룹 검색 다이얼로그
  void _showOptionGroupSearchDialog(BuildContext context, List<String> selectedOptionGroups, StateSetter setState) {
    final searchController = TextEditingController();
    final availableOptionGroups = [
      '맵기 정도',
      '사이드 메뉴',
      '음료 선택',
      '토핑 추가',
      '사이즈 선택',
    ]; // 실제로는 옵션 관리에서 가져와야 함

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            final filteredGroups = availableOptionGroups
                .where((group) => group.toLowerCase().contains(searchController.text.toLowerCase()))
                .where((group) => !selectedOptionGroups.contains(group))
                .toList();

            return Dialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                height: MediaQuery.of(context).size.height * 0.6,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    const Text(
                      '옵션 그룹 선택',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: searchController,
                      decoration: InputDecoration(
                        hintText: '옵션 그룹 검색...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onChanged: (value) {
                        setDialogState(() {});
                      },
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        itemCount: filteredGroups.length,
                        itemBuilder: (context, index) {
                          final group = filteredGroups[index];
                          return ListTile(
                            title: Text(group),
                            trailing: const Icon(Icons.add),
                            onTap: () {
                              setState(() {
                                selectedOptionGroups.add(group);
                              });
                              Navigator.of(context).pop();
                            },
                          );
                        },
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('취소'),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  // 입력 필드 위젯
  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    TextInputType? keyboardType,
    String? suffix,
    int maxLines = 1,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            hintText: hintText,
            suffixText: suffix,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: const BorderSide(color: Colors.orange),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
        ),
      ],
    );
  }

  // 새 메뉴 저장
  void _saveNewMenu(
    String name,
    String price,
    String description,
    MenuStatus status,
    String category,
    List<String> optionGroups,
  ) {
    if (name.isEmpty || price.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('메뉴명과 가격은 필수 입력 항목입니다.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final menuProvider = context.read<MenuProvider>();
    final newMenuItem = MenuItem(
      id: 'menu_${DateTime.now().millisecondsSinceEpoch}',
      name: name,
      price: double.tryParse(price) ?? 0,
      description: description.isNotEmpty ? description : null,
      category: category,
      status: status,
      optionCategories: [], // 실제로는 optionGroups를 기반으로 생성해야 함
    );

    menuProvider.addMenuItem(newMenuItem);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('메뉴 "${name}"이(가) 추가되었습니다.'),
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

  // 가격 포맷팅
  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  // 메뉴 상세 편집으로 이동
  void _navigateToDetailEdit(MenuItem menuItem) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => MenuDetailEditScreen(menuItem: menuItem),
      ),
    );
  }

  // 그룹 이동 다이얼로그
  void _showMoveGroupDialog(String currentGroup) {
    final menuProvider = context.read<MenuProvider>();
    final allGroups = menuProvider.groupedMenuItems.keys.toList();
    final otherGroups = allGroups.where((group) => group != currentGroup).toList();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('$currentGroup 그룹 이동'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('이동할 위치를 선택하세요:'),
              const SizedBox(height: 16),
              ...otherGroups.asMap().entries.map((entry) {
                final index = entry.key;
                final group = entry.value;
                return ListTile(
                  title: Text('${index + 1}. $group 앞으로'),
                  onTap: () {
                    // 그룹 이동 로직 (실제 구현 필요)
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$currentGroup 그룹이 $group 앞으로 이동되었습니다.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                );
              }),
              ListTile(
                title: Text('${otherGroups.length + 1}. 맨 뒤로'),
                onTap: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('$currentGroup 그룹이 맨 뒤로 이동되었습니다.'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('취소'),
            ),
          ],
        );
      },
    );
  }

  // 그룹 삭제 다이얼로그
  void _showDeleteGroupDialog(String groupName) {
    final menuProvider = context.read<MenuProvider>();
    final menuCount = menuProvider.groupedMenuItems[groupName]?.length ?? 0;

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('그룹 삭제'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('$groupName 그룹을 삭제하시겠습니까?'),
              const SizedBox(height: 8),
              Text(
                '그룹 내 $menuCount개의 메뉴도 함께 삭제됩니다.',
                style: TextStyle(
                  color: Colors.red[600],
                  fontSize: 14,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('아니오'),
            ),
            ElevatedButton(
              onPressed: () {
                // 그룹 삭제 로직 (실제 구현 필요)
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$groupName 그룹이 삭제되었습니다.'),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('예'),
            ),
          ],
        );
      },
    );
  }

  // 메뉴 이동 다이얼로그
  void _showMoveMenuDialog(MenuItem menuItem) {
    final menuProvider = context.read<MenuProvider>();
    final allGroups = menuProvider.groupedMenuItems.keys.toList();

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('${menuItem.name} 이동'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('이동할 그룹을 선택하세요:'),
              const SizedBox(height: 16),
              ...allGroups.map((group) {
                final isCurrentGroup = group == menuItem.category;
                return ListTile(
                  title: Text(group),
                  trailing: isCurrentGroup 
                      ? const Icon(Icons.check, color: Colors.green)
                      : null,
                  enabled: !isCurrentGroup,
                  onTap: isCurrentGroup ? null : () {
                    // 메뉴 이동 로직
                    final updatedMenuItem = menuItem.copyWith(category: group);
                    menuProvider.updateMenuItem(updatedMenuItem);
                    
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${menuItem.name}이(가) $group 그룹으로 이동되었습니다.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                );
              }),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('취소'),
            ),
          ],
        );
      },
    );
  }

  // 메뉴 삭제 다이얼로그
  void _showDeleteMenuDialog(MenuItem menuItem) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('메뉴 삭제'),
          content: Text('${menuItem.name} 메뉴를 삭제하시겠습니까?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('아니오'),
            ),
            ElevatedButton(
              onPressed: () {
                final menuProvider = context.read<MenuProvider>();
                menuProvider.deleteMenuItem(menuItem.id);
                
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('${menuItem.name} 메뉴가 삭제되었습니다.'),
                    backgroundColor: Colors.red,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('예'),
            ),
          ],
        );
      },
    );
  }

  // 옵션 순서변경 다이얼로그
  void _showReorderOptionsDialog(String groupName, List<String> options) {
    List<String> reorderedOptions = List.from(options);

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: Text('$groupName 순서 변경'),
              content: Container(
                width: double.maxFinite,
                height: 400,
                child: ReorderableListView.builder(
                  itemCount: reorderedOptions.length,
                  onReorder: (oldIndex, newIndex) {
                    setState(() {
                      if (newIndex > oldIndex) {
                        newIndex -= 1;
                      }
                      final item = reorderedOptions.removeAt(oldIndex);
                      reorderedOptions.insert(newIndex, item);
                    });
                  },
                  itemBuilder: (context, index) {
                    final option = reorderedOptions[index];
                    return Container(
                      key: ValueKey(option),
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ListTile(
                        leading: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: Colors.blue[100],
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: Center(
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[700],
                              ),
                            ),
                          ),
                        ),
                        title: Text(option),
                        trailing: const Icon(Icons.drag_handle),
                      ),
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('취소'),
                ),
                ElevatedButton(
                  onPressed: () {
                    // 순서 변경 저장 로직 (실제 구현 필요)
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('$groupName 옵션 순서가 변경되었습니다.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('저장'),
                ),
              ],
            );
          },
        );
      },
    );
  }
}