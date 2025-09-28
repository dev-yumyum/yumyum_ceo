import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'models/menu_item.dart';
import 'providers/menu_provider.dart';

class MenuReorderScreen extends StatefulWidget {
  const MenuReorderScreen({super.key});

  @override
  State<MenuReorderScreen> createState() => _MenuReorderScreenState();
}

class _MenuReorderScreenState extends State<MenuReorderScreen>
    with SingleTickerProviderStateMixin {
  final Map<String, bool> _expandedCategories = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '순서 편집',
          style: TextStyle(
            color: Colors.black,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: () {
              // 저장 로직
              Navigator.of(context).pop();
            },
            child: const Text(
              '저장',
              style: TextStyle(
                color: Colors.blue,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
      body: _buildMenuList(),
    );
  }

  Widget _buildMenuList() {
    return Consumer<MenuProvider>(
      builder: (context, menuProvider, child) {
        final categories = menuProvider.categories;
        
        if (categories.isEmpty) {
          return const Center(
            child: Text(
              '메뉴가 없습니다.',
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }

        return Container(
          color: Colors.white,
          child: ReorderableListView(
            padding: const EdgeInsets.all(0),
            onReorder: (oldIndex, newIndex) {
              if (newIndex > oldIndex) newIndex--;
              // 카테고리 순서 변경
              final newOrder = List<String>.from(categories);
              final category = newOrder.removeAt(oldIndex);
              newOrder.insert(newIndex, category);
              menuProvider.reorderCategories(newOrder);
            },
            children: categories.asMap().entries.map((entry) {
              final index = entry.key;
              final category = entry.value;
              return _buildCategorySection(category, menuProvider, index);
            }).toList(),
          ),
        );
      },
    );
  }

  Widget _buildCategorySection(String category, MenuProvider menuProvider, int categoryIndex) {
    final menuItems = menuProvider.menuItems
        .where((item) => item.category == category)
        .toList();
    final isExpanded = _expandedCategories[category] ?? true;

    return Container(
      key: ValueKey(category),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        children: [
          // 카테고리 헤더
          Container(
            decoration: BoxDecoration(
              color: Colors.grey[50],
              border: Border(
                bottom: BorderSide(color: Colors.grey[200]!, width: 1),
              ),
            ),
            child: ListTile(
              onTap: () {
                setState(() {
                  _expandedCategories[category] = !isExpanded;
                });
              },
              leading: AnimatedRotation(
                turns: isExpanded ? 0.25 : 0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.chevron_right,
                  color: Colors.grey[600],
                ),
              ),
              title: Text(
                category,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              trailing: ReorderableDragStartListener(
                index: categoryIndex,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.drag_handle,
                    color: Colors.grey[400],
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
          
          // 메뉴 아이템들
          if (isExpanded && menuItems.isNotEmpty)
            Container(
              child: ReorderableListView(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                onReorder: (oldIndex, newIndex) {
                  if (newIndex > oldIndex) newIndex--;
                  // 카테고리 내에서 메뉴 순서 변경
                  menuProvider.reorderMenuItems(category, oldIndex, newIndex);
                },
                children: menuItems.asMap().entries.map((entry) {
                  final index = entry.key;
                  final menuItem = entry.value;
                  return _buildMenuItem(menuItem, index, menuProvider, category);
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(MenuItem menuItem, int index, MenuProvider menuProvider, String category) {
    return Container(
      key: ValueKey(menuItem.id),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey[200]!, width: 0.5),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        title: Text(
          menuItem.name,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black87,
          ),
        ),
        subtitle: Text(
          '${_formatPrice(menuItem.price.toInt())}원',
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey[600],
          ),
        ),
        trailing: ReorderableDragStartListener(
          index: index,
          child: Container(
            padding: const EdgeInsets.all(8),
            child: Icon(
              Icons.drag_handle,
              color: Colors.grey[400],
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }

  // 사용되지 않는 함수들 제거됨
}