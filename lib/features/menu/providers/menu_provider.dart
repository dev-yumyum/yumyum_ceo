import 'package:flutter/material.dart';
import '../models/menu_item.dart';

enum MenuFilter {
  all('전체'),
  soldOutToday('오늘만품절'),
  hidden('숨김');

  const MenuFilter(this.displayName);
  final String displayName;
}

class MenuProvider extends ChangeNotifier {
  List<MenuItem> _menuItems = [];
  List<String> _selectedMenuIds = [];
  List<String> _selectedOptionIds = []; // 옵션 선택 기능 추가
  String _searchQuery = '';
  MenuFilter _currentFilter = MenuFilter.all;
  
  List<MenuItem> get menuItems => _menuItems;
  List<String> get selectedMenuIds => _selectedMenuIds;
  List<String> get selectedOptionIds => _selectedOptionIds; // 옵션 선택 getter 추가
  String get searchQuery => _searchQuery;
  MenuFilter get currentFilter => _currentFilter;

  // 필터된 메뉴 목록 (상태 필터 + 검색어)
  List<MenuItem> get filteredMenuItems {
    List<MenuItem> statusFiltered = _menuItems;
    
    // 상태별 필터링
    switch (_currentFilter) {
      case MenuFilter.all:
        // 모든 메뉴 표시
        statusFiltered = _menuItems;
        break;
      case MenuFilter.soldOutToday:
        statusFiltered = _menuItems.where((item) => item.status == MenuStatus.soldOutToday).toList();
        break;
      case MenuFilter.hidden:
        statusFiltered = _menuItems.where((item) => item.status == MenuStatus.hidden).toList();
        break;
    }
    
    // 검색어 필터링
    if (_searchQuery.isEmpty) {
      return statusFiltered;
    }
    
    return statusFiltered.where((item) =>
      item.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
      item.category.toLowerCase().contains(_searchQuery.toLowerCase())
    ).toList();
  }

  // 카테고리별 그룹화된 메뉴
  Map<String, List<MenuItem>> get groupedMenuItems {
    final filtered = filteredMenuItems;
    final Map<String, List<MenuItem>> grouped = {};
    
    for (final item in filtered) {
      if (!grouped.containsKey(item.category)) {
        grouped[item.category] = [];
      }
      grouped[item.category]!.add(item);
    }
    
    return grouped;
  }

  // 상태별 개수
  int get totalCount => _menuItems.length;
  int get soldOutTodayCount => _menuItems.where((item) => item.status == MenuStatus.soldOutToday).length;
  int get hiddenCount => _menuItems.where((item) => item.status == MenuStatus.hidden).length;
  int get availableCount => _menuItems.where((item) => item.status == MenuStatus.available).length;

  // 선택된 메뉴 개수
  int get selectedCount => _selectedMenuIds.length;

  MenuProvider() {
    _initializeMockData();
  }

  void _initializeMockData() {
    _menuItems = [
      // 찌개류
      const MenuItem(
        id: 'menu_001',
        name: '김치찌개',
        category: '찌개류',
        price: 12000,
        status: MenuStatus.available,
        description: '신선한 김치로 끓인 얼큰한 찌개',
      ),
      const MenuItem(
        id: 'menu_002',
        name: '순두부찌개',
        category: '찌개류',
        price: 11000,
        status: MenuStatus.available,
        description: '부드러운 순두부가 들어간 매콤한 찌개',
      ),
      const MenuItem(
        id: 'menu_003',
        name: '된장찌개',
        category: '찌개류',
        price: 10000,
        status: MenuStatus.soldOutToday,
        description: '구수한 된장으로 끓인 집밥 찌개',
      ),
      const MenuItem(
        id: 'menu_004',
        name: '부대찌개',
        category: '찌개류',
        price: 15000,
        status: MenuStatus.available,
        description: '햄과 소시지가 들어간 얼큰한 찌개',
      ),
      
      // 밥류
      const MenuItem(
        id: 'menu_005',
        name: '김치볶음밥',
        category: '밥류',
        price: 9000,
        status: MenuStatus.available,
        description: '고소한 참기름으로 볶은 김치볶음밥',
      ),
      const MenuItem(
        id: 'menu_006',
        name: '계란볶음밥',
        category: '밥류',
        price: 8000,
        status: MenuStatus.available,
        description: '달걀이 듬뿍 들어간 고소한 볶음밥',
      ),
      const MenuItem(
        id: 'menu_007',
        name: '새우볶음밥',
        category: '밥류',
        price: 12000,
        status: MenuStatus.hidden,
        description: '통통한 새우가 들어간 볶음밥',
      ),
      const MenuItem(
        id: 'menu_008',
        name: '비빔밥',
        category: '밥류',
        price: 13000,
        status: MenuStatus.available,
        description: '각종 나물과 고추장이 어우러진 비빔밥',
      ),
      
      // 육류
      const MenuItem(
        id: 'menu_009',
        name: '불고기',
        category: '육류',
        price: 18000,
        status: MenuStatus.available,
        description: '달콤한 양념에 재운 불고기',
      ),
      const MenuItem(
        id: 'menu_010',
        name: '갈비',
        category: '육류',
        price: 25000,
        status: MenuStatus.available,
        description: '부드럽게 양념한 소갈비',
      ),
      const MenuItem(
        id: 'menu_011',
        name: '제육볶음',
        category: '육류',
        price: 16000,
        status: MenuStatus.soldOutToday,
        description: '매콤달콤한 돼지고기 볶음',
      ),
      
      // 면류
      const MenuItem(
        id: 'menu_012',
        name: '냉면',
        category: '면류',
        price: 14000,
        status: MenuStatus.available,
        description: '시원한 육수의 평양냉면',
      ),
      const MenuItem(
        id: 'menu_013',
        name: '비빔냉면',
        category: '면류',
        price: 13000,
        status: MenuStatus.available,
        description: '매콤새콤한 비빔냉면',
      ),
      const MenuItem(
        id: 'menu_014',
        name: '잔치국수',
        category: '면류',
        price: 8000,
        status: MenuStatus.hidden,
        description: '담백한 멸치국물의 잔치국수',
      ),
      
      // 안주류
      const MenuItem(
        id: 'menu_015',
        name: '파전',
        category: '안주류',
        price: 15000,
        status: MenuStatus.available,
        description: '바삭한 파전',
      ),
      const MenuItem(
        id: 'menu_016',
        name: '김치전',
        category: '안주류',
        price: 14000,
        status: MenuStatus.available,
        description: '맛있는 김치전',
      ),
      const MenuItem(
        id: 'menu_017',
        name: '족발',
        category: '안주류',
        price: 35000,
        status: MenuStatus.hidden,
        description: '쫄깃한 족발',
      ),
      
      // 음료
      const MenuItem(
        id: 'menu_018',
        name: '콜라',
        category: '음료',
        price: 3000,
        status: MenuStatus.available,
        description: '시원한 콜라',
      ),
      const MenuItem(
        id: 'menu_019',
        name: '사이다',
        category: '음료',
        price: 3000,
        status: MenuStatus.available,
        description: '상큼한 사이다',
      ),
      const MenuItem(
        id: 'menu_020',
        name: '맥주',
        category: '음료',
        price: 5000,
        status: MenuStatus.hidden,
        description: '시원한 생맥주',
      ),
    ];
    notifyListeners();
  }

  // 검색어 설정
  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  // 필터 설정
  void setFilter(MenuFilter filter) {
    _currentFilter = filter;
    // 필터 변경시 선택 해제
    clearSelection();
    notifyListeners();
  }

  // 메뉴 선택/해제
  void toggleMenuSelection(String menuId) {
    if (_selectedMenuIds.contains(menuId)) {
      _selectedMenuIds.remove(menuId);
    } else {
      _selectedMenuIds.add(menuId);
    }
    notifyListeners();
  }

  // 카테고리 전체 선택/해제
  void toggleCategorySelection(String category) {
    final categoryItems = filteredMenuItems.where((item) => item.category == category).toList();
    final allSelected = categoryItems.every((item) => _selectedMenuIds.contains(item.id));
    
    if (allSelected) {
      // 모두 선택된 상태면 모두 해제
      for (final item in categoryItems) {
        _selectedMenuIds.remove(item.id);
      }
    } else {
      // 일부만 선택되었거나 선택안된 상태면 모두 선택
      for (final item in categoryItems) {
        if (!_selectedMenuIds.contains(item.id)) {
          _selectedMenuIds.add(item.id);
        }
      }
    }
    notifyListeners();
  }

  // 전체 선택 해제
  void clearSelection() {
    _selectedMenuIds.clear();
    notifyListeners();
  }

  // 선택된 메뉴들의 상태 변경
  void updateSelectedMenusStatus(MenuStatus newStatus) {
    for (int i = 0; i < _menuItems.length; i++) {
      if (_selectedMenuIds.contains(_menuItems[i].id)) {
        _menuItems[i] = _menuItems[i].copyWith(status: newStatus);
      }
    }
    clearSelection();
    notifyListeners();
  }

  // 개별 메뉴 상태 변경
  void updateMenuStatus(String menuId, MenuStatus newStatus) {
    final menuIndex = _menuItems.indexWhere((menu) => menu.id == menuId);
    if (menuIndex != -1) {
      _menuItems[menuIndex] = _menuItems[menuIndex].copyWith(status: newStatus);
      notifyListeners();
    }
  }

  // 새 메뉴 추가
  void addMenu({
    required String name,
    required String category,
    required double price,
    String? description,
    String? imageUrl,
  }) {
    final newId = 'm${_menuItems.length + 1}';
    final newMenu = MenuItem(
      id: newId,
      name: name,
      category: category,
      price: price,
      description: description,
      imageUrl: imageUrl,
    );
    
    _menuItems.add(newMenu);
    notifyListeners();
  }

  // 메뉴 편집
  void updateMenu(MenuItem updatedMenu) {
    final menuIndex = _menuItems.indexWhere((menu) => menu.id == updatedMenu.id);
    if (menuIndex != -1) {
      _menuItems[menuIndex] = updatedMenu;
      notifyListeners();
    }
  }

  // 메뉴 삭제
  void deleteMenu(String menuId) {
    _menuItems.removeWhere((menu) => menu.id == menuId);
    clearSelection(); // 삭제된 메뉴가 선택되어 있을 수 있으므로 선택 해제
    notifyListeners();
  }

  // 카테고리의 선택 상태 확인 (tristate를 위한 bool?)
  bool? isCategorySelected(String category) {
    final categoryItems = filteredMenuItems.where((item) => item.category == category).toList();
    if (categoryItems.isEmpty) return false;
    
    final selectedCount = categoryItems.where((item) => _selectedMenuIds.contains(item.id)).length;
    
    if (selectedCount == 0) return false;
    if (selectedCount == categoryItems.length) return true;
    return null; // 부분 선택 상태
  }

  // 카테고리의 부분 선택 상태 확인
  bool isCategoryPartiallySelected(String category) {
    final categoryItems = filteredMenuItems.where((item) => item.category == category).toList();
    if (categoryItems.isEmpty) return false;
    final selectedCount = categoryItems.where((item) => _selectedMenuIds.contains(item.id)).length;
    return selectedCount > 0 && selectedCount < categoryItems.length;
  }

  // 카테고리 목록 가져오기 (순서 유지)
  List<String> get categories {
    final Set<String> categorySet = <String>{};
    for (final item in _menuItems) {
      categorySet.add(item.category);
    }
    return categorySet.toList();
  }

  // 카테고리 순서 변경
  void reorderCategories(List<String> newCategoryOrder) {
    // 카테고리별로 메뉴 그룹화
    final Map<String, List<MenuItem>> categoryMenus = {};
    for (final category in categories) {
      categoryMenus[category] = _menuItems.where((item) => item.category == category).toList();
    }

    // 새 순서대로 메뉴 재정렬
    _menuItems.clear();
    for (final category in newCategoryOrder) {
      if (categoryMenus.containsKey(category)) {
        _menuItems.addAll(categoryMenus[category]!);
      }
    }
    
    notifyListeners();
  }

  // 같은 카테고리 내에서 메뉴 순서 변경
  void reorderMenusInCategory(String category, int oldIndex, int newIndex) {
    final categoryMenus = _menuItems.where((item) => item.category == category).toList();
    
    if (oldIndex < 0 || oldIndex >= categoryMenus.length ||
        newIndex < 0 || newIndex >= categoryMenus.length) return;

    final movedMenu = categoryMenus.removeAt(oldIndex);
    categoryMenus.insert(newIndex, movedMenu);

    // 전체 메뉴 리스트에서 해당 카테고리 메뉴들을 업데이트
    _menuItems.removeWhere((item) => item.category == category);
    
    // 올바른 위치에 카테고리 메뉴들 삽입
    int insertIndex = 0;
    final otherCategories = categories.where((cat) => cat != category).toList();
    
    for (final otherCategory in otherCategories) {
      final otherCategoryMenus = _menuItems.where((item) => item.category == otherCategory).toList();
      if (otherCategoryMenus.isNotEmpty) {
        final firstOtherIndex = _menuItems.indexOf(otherCategoryMenus.first);
        if (categories.indexOf(category) < categories.indexOf(otherCategory)) {
          insertIndex = firstOtherIndex;
          break;
        } else {
          insertIndex = firstOtherIndex + otherCategoryMenus.length;
        }
      }
    }

    if (insertIndex > _menuItems.length) insertIndex = _menuItems.length;
    _menuItems.insertAll(insertIndex, categoryMenus);
    
    notifyListeners();
  }

  // 메뉴를 다른 카테고리로 이동
  void moveMenuToCategory(String menuId, String newCategory) {
    final menuIndex = _menuItems.indexWhere((item) => item.id == menuId);
    if (menuIndex != -1) {
      final menu = _menuItems[menuIndex];
      final updatedMenu = MenuItem(
        id: menu.id,
        name: menu.name,
        description: menu.description,
        price: menu.price,
        category: newCategory,
        status: menu.status,
        imageUrl: menu.imageUrl,
        options: menu.options,
      );
      
      _menuItems[menuIndex] = updatedMenu;
      notifyListeners();
    }
  }

  // 전체 메뉴 순서 변경 (카테고리 간 이동 포함)
  void reorderAllMenus(int oldIndex, int newIndex) {
    if (oldIndex < 0 || oldIndex >= _menuItems.length ||
        newIndex < 0 || newIndex >= _menuItems.length) return;

    final movedMenu = _menuItems.removeAt(oldIndex);
    _menuItems.insert(newIndex, movedMenu);
    
    notifyListeners();
  }

  // === 옵션 선택 관련 기능 ===
  
  // 선택된 옵션 개수
  int get selectedOptionCount => _selectedOptionIds.length;
  
  // 옵션 선택/해제
  void toggleOptionSelection(String optionId) {
    if (_selectedOptionIds.contains(optionId)) {
      _selectedOptionIds.remove(optionId);
    } else {
      _selectedOptionIds.add(optionId);
    }
    notifyListeners();
  }
  
  // 옵션 그룹의 모든 옵션 선택/해제
  void toggleOptionGroupSelection(String groupName, List<String> optionIds) {
    final allSelected = optionIds.every((id) => _selectedOptionIds.contains(id));
    
    if (allSelected) {
      // 모두 선택되어 있으면 해제
      for (final id in optionIds) {
        _selectedOptionIds.remove(id);
      }
    } else {
      // 일부만 선택되어 있거나 모두 선택되어 있지 않으면 모두 선택
      for (final id in optionIds) {
        if (!_selectedOptionIds.contains(id)) {
          _selectedOptionIds.add(id);
        }
      }
    }
    notifyListeners();
  }
  
  // 옵션 그룹의 선택 상태 확인 (null: 일부 선택, true: 모두 선택, false: 모두 해제)
  bool? isOptionGroupSelected(List<String> optionIds) {
    if (optionIds.isEmpty) return false;
    
    final selectedCount = optionIds.where((id) => _selectedOptionIds.contains(id)).length;
    
    if (selectedCount == 0) return false;
    if (selectedCount == optionIds.length) return true;
    return null; // 일부만 선택된 상태
  }
  
  // 모든 옵션 선택 해제
  void clearOptionSelection() {
    _selectedOptionIds.clear();
    notifyListeners();
  }

  // 메뉴 아이템 업데이트
  void updateMenuItem(MenuItem updatedMenuItem) {
    final index = _menuItems.indexWhere((item) => item.id == updatedMenuItem.id);
    if (index != -1) {
      _menuItems[index] = updatedMenuItem;
      notifyListeners();
    }
  }

  // 메뉴 아이템 삭제
  void deleteMenuItem(String menuItemId) {
    _menuItems.removeWhere((item) => item.id == menuItemId);
    notifyListeners();
  }

  // 카테고리 내 메뉴 아이템 순서 변경
  void reorderMenuItems(String category, int oldIndex, int newIndex) {
    final categoryItems = _menuItems.where((item) => item.category == category).toList();
    if (oldIndex >= 0 && oldIndex < categoryItems.length && 
        newIndex >= 0 && newIndex < categoryItems.length) {
      
      final movedItem = categoryItems[oldIndex];
      
      // 전체 리스트에서 카테고리 아이템들을 제거
      _menuItems.removeWhere((item) => item.category == category);
      
      // 카테고리 리스트에서 재정렬
      categoryItems.removeAt(oldIndex);
      categoryItems.insert(newIndex, movedItem);
      
      // 다른 카테고리 아이템들을 유지하면서 재정렬된 카테고리 아이템들을 다시 추가
      final otherItems = _menuItems.where((item) => item.category != category).toList();
      
      // 카테고리 순서를 유지하면서 재구성
      _menuItems.clear();
      for (final cat in categories) {
        if (cat == category) {
          _menuItems.addAll(categoryItems);
        } else {
          _menuItems.addAll(otherItems.where((item) => item.category == cat));
        }
      }
      
      notifyListeners();
    }
  }

  // 메뉴 상태 변경
  void setMenuStatus(String menuItemId, MenuStatus status) {
    final index = _menuItems.indexWhere((item) => item.id == menuItemId);
    if (index != -1) {
      _menuItems[index] = _menuItems[index].copyWith(status: status);
      notifyListeners();
    }
  }

  // 메뉴 아이템의 인덱스 가져오기 (ReorderableDragStartListener용)
  int getMenuIndex(MenuItem menuItem) {
    return _menuItems.indexWhere((item) => item.id == menuItem.id);
  }

  // 카테고리별 메뉴 아이템 인덱스 가져오기
  int getMenuIndexInCategory(MenuItem menuItem, String category) {
    final categoryItems = _menuItems.where((item) => item.category == category).toList();
    return categoryItems.indexWhere((item) => item.id == menuItem.id);
  }

  // 메뉴 품절 상태 설정
  void setSoldOut(String menuId, bool isSoldOut) {
    final index = _menuItems.indexWhere((item) => item.id == menuId);
    if (index != -1) {
      final currentItem = _menuItems[index];
      final updatedItem = currentItem.copyWith(
        status: isSoldOut ? MenuStatus.soldOutToday : MenuStatus.available,
      );
      _menuItems[index] = updatedItem;
      notifyListeners();
    }
  }

  // 메뉴 숨김 상태 설정
  void setHidden(String menuId, bool isHidden) {
    final index = _menuItems.indexWhere((item) => item.id == menuId);
    if (index != -1) {
      final currentItem = _menuItems[index];
      final updatedItem = currentItem.copyWith(
        status: isHidden ? MenuStatus.hidden : MenuStatus.available,
      );
      _menuItems[index] = updatedItem;
      notifyListeners();
    }
  }

  // 메뉴 상태 변경 (통합 메서드)
  void changeMenuStatus(String menuId, MenuStatus newStatus) {
    final index = _menuItems.indexWhere((item) => item.id == menuId);
    if (index != -1) {
      final currentItem = _menuItems[index];
      final updatedItem = currentItem.copyWith(status: newStatus);
      _menuItems[index] = updatedItem;
      notifyListeners();
    }
  }

  // 새 메뉴 아이템 추가
  void addMenuItem(MenuItem menuItem) {
    _menuItems.add(menuItem);
    notifyListeners();
  }
}
