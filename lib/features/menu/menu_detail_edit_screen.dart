import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/menu_provider.dart';
import 'models/menu_item.dart';

class MenuDetailEditScreen extends StatefulWidget {
  final MenuItem menuItem;
  
  const MenuDetailEditScreen({
    super.key,
    required this.menuItem,
  });

  @override
  State<MenuDetailEditScreen> createState() => _MenuDetailEditScreenState();
}

class _MenuDetailEditScreenState extends State<MenuDetailEditScreen> {
  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _descriptionController;
  late String _selectedCategory;
  String? _imageUrl;
  
  // 선택된 메뉴 그룹 ID들과 옵션 그룹 ID들을 저장
  final List<String> _selectedMenuGroupIds = [];
  final List<String> _selectedOptionGroupIds = [];
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.menuItem.name);
    _priceController = TextEditingController(text: widget.menuItem.price.toString());
    _descriptionController = TextEditingController(text: widget.menuItem.description ?? '');
    _selectedCategory = widget.menuItem.category;
    _imageUrl = widget.menuItem.imageUrl;
    
    // 컨트롤러 변경 감지
    _nameController.addListener(_onTextChanged);
    _priceController.addListener(_onTextChanged);
    _descriptionController.addListener(_onTextChanged);
  }

  void _onTextChanged() {
    setState(() {
      _hasChanges = true;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasChanges,
      onPopInvoked: (bool didPop) async {
        if (!didPop && _hasChanges) {
          final bool shouldPop = await _showExitConfirmDialog() ?? false;
          if (shouldPop && context.mounted) {
            Navigator.of(context).pop();
          }
        }
      },
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 1,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => _handleBackButton(),
          ),
          title: const Text(
            '메뉴 편집',
            style: TextStyle(
              color: Colors.black,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(
            children: [
              // 메뉴 사진 섹션
              _buildImageSection(),
              
              // 메뉴 정보 섹션
              _buildMenuInfoSection(),
              
              // 옵션 섹션
              _buildOptionsSection(),
              
              const SizedBox(height: 100), // 하단 여백
            ],
          ),
        ),
        bottomNavigationBar: _buildBottomButtons(),
      ),
    );
  }

  Widget _buildImageSection() {
    return Container(
      margin: const EdgeInsets.all(16),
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
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: _imageUrl != null
                ? Image.network(
                    _imageUrl!,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return _buildPlaceholderImage();
                    },
                  )
                : _buildPlaceholderImage(),
          ),
          Positioned(
            top: 12,
            right: 12,
            child: GestureDetector(
              onTap: _showImageChangeDialog,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.7),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Text(
                      '변경',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: double.infinity,
      height: 200,
      decoration: BoxDecoration(
        color: Colors.grey[100],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.image,
            color: Colors.grey[400],
            size: 48,
          ),
          const SizedBox(height: 8),
          Text(
            '메뉴 사진',
            style: TextStyle(
              color: Colors.grey[500],
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuInfoSection() {
    final categories = ['한식', '중식', '일식', '양식', '분식', '치킨', '피자', '버거', '카페', '디저트'];
    
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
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
          const Text(
            '메뉴 정보',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 20),
          
          // 메뉴명
          _buildInputField(
            label: '메뉴명',
            controller: _nameController,
            hintText: '메뉴 이름을 입력하세요',
          ),
          
          const SizedBox(height: 16),
          
          // 가격
          _buildInputField(
            label: '가격',
            controller: _priceController,
            hintText: '가격을 입력하세요',
            suffix: '원',
            keyboardType: TextInputType.number,
          ),
          
          const SizedBox(height: 16),
          
          // 상위메뉴그룹
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '상위메뉴그룹',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey[300]!),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedCategory,
                    isExpanded: true,
                    icon: Icon(Icons.keyboard_arrow_down, color: Colors.grey[600]),
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedCategory = newValue;
                          _hasChanges = true;
                        });
                      }
                    },
                    items: categories.map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(
                          value,
                          style: const TextStyle(fontSize: 16),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // 메뉴 설명
          _buildInputField(
            label: '메뉴 설명',
            controller: _descriptionController,
            hintText: '메뉴에 대한 설명을 입력하세요',
            maxLines: 3,
          ),
          
          const SizedBox(height: 16),
          
          // 메뉴 사진 URL
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '메뉴 사진 URL (선택사항)',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                initialValue: _imageUrl ?? '',
                decoration: InputDecoration(
                  hintText: 'PDF JPEG 등 파일형식으로 첨부하거나 이미지 URL을 입력하세요',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(color: Colors.orange, width: 2),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                onChanged: (value) {
                  setState(() {
                    _imageUrl = value.isNotEmpty ? value : null;
                    _hasChanges = true;
                  });
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required TextEditingController controller,
    required String hintText,
    String? suffix,
    TextInputType keyboardType = TextInputType.text,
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
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Colors.orange, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildOptionsSection() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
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
      child: DefaultTabController(
        length: 2,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 헤더와 탭바
            Container(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 20, bottom: 0),
              child: const Text(
                '메뉴 & 옵션 관리',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
            // 탭 바
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(12),
              ),
              child: TabBar(
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 3,
                      offset: const Offset(0, 1),
                    ),
                  ],
                ),
                indicatorPadding: const EdgeInsets.all(4),
                dividerColor: Colors.transparent,
                labelColor: Colors.black87,
                unselectedLabelColor: Colors.grey[600],
                labelStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
                unselectedLabelStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                ),
                tabs: const [
                  Tab(text: '메뉴'),
                  Tab(text: '옵션'),
                ],
              ),
            ),
            // 탭 내용
            SizedBox(
              height: 400, // 고정 높이 설정
              child: TabBarView(
                children: [
                  _buildMenuTab(),
                  _buildOptionTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 메뉴 탭 구성
  Widget _buildMenuTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // 메뉴 그룹 관리 버튼들
          Row(
            children: [
              const Text(
                '메뉴 그룹',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              // 메뉴 그룹 추가 버튼
              GestureDetector(
                onTap: _addMenuGroups,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.blue[300]!),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_circle_outline,
                        size: 14,
                        color: Colors.blue[700],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '추가',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.blue[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // 메뉴 그룹 삭제 버튼
              GestureDetector(
                onTap: _selectedMenuGroupIds.isNotEmpty ? _removeMenuGroups : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _selectedMenuGroupIds.isNotEmpty ? Colors.red[50] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selectedMenuGroupIds.isNotEmpty ? Colors.red[300]! : Colors.grey[300]!,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.remove_circle_outline,
                        size: 14,
                        color: _selectedMenuGroupIds.isNotEmpty ? Colors.red[700] : Colors.grey[500],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '삭제',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _selectedMenuGroupIds.isNotEmpty ? Colors.red[700] : Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // 메뉴 그룹 목록
          Expanded(
            child: _selectedMenuGroupIds.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!, style: BorderStyle.solid),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.folder_outlined,
                          color: Colors.grey[400],
                          size: 28,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '적용된 메뉴 그룹이 없습니다',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '메뉴 그룹을 추가하여\n메뉴를 체계적으로 관리하세요',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    children: _buildSelectedMenuGroups(),
                  ),
          ),
        ],
      ),
    );
  }

  // 옵션 탭 구성
  Widget _buildOptionTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          // 옵션 그룹 관리 버튼들
          Row(
            children: [
              const Text(
                '옵션 그룹',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const Spacer(),
              // 옵션 그룹 추가 버튼
              GestureDetector(
                onTap: _addOptionGroups,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.green[300]!),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_circle_outline,
                        size: 14,
                        color: Colors.green[700],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '추가',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: Colors.green[700],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 6),
              // 옵션 그룹 삭제 버튼
              GestureDetector(
                onTap: _selectedOptionGroupIds.isNotEmpty ? _removeOptionGroups : null,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _selectedOptionGroupIds.isNotEmpty ? Colors.red[50] : Colors.grey[100],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: _selectedOptionGroupIds.isNotEmpty ? Colors.red[300]! : Colors.grey[300]!,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.remove_circle_outline,
                        size: 14,
                        color: _selectedOptionGroupIds.isNotEmpty ? Colors.red[700] : Colors.grey[500],
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '삭제',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: _selectedOptionGroupIds.isNotEmpty ? Colors.red[700] : Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          // 옵션 그룹 목록
          Expanded(
            child: _selectedOptionGroupIds.isEmpty
                ? Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[200]!, style: BorderStyle.solid),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.extension_outlined,
                          color: Colors.grey[400],
                          size: 28,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '적용된 옵션 그룹이 없습니다',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[500],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '옵션 그룹을 추가하여 고객이\n선택할 수 있는 옵션을 제공하세요',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView(
                    children: _buildSelectedOptionGroups(),
                  ),
          ),
        ],
      ),
    );
  }



  // 선택된 옵션 그룹들을 표시하는 위젯 리스트 생성
  List<Widget> _buildSelectedOptionGroups() {
    // 샘플 옵션 그룹 데이터를 가져옴 (실제로는 품절·숨김 화면의 데이터와 연동)
    final sampleOptionGroups = _getSampleOptionGroups();
    
    return _selectedOptionGroupIds.map((groupId) {
      // ID로 해당 옵션 그룹 찾기
      final optionGroup = sampleOptionGroups.firstWhere(
        (group) => group['id'] == groupId,
        orElse: () => {
          'id': groupId,
          'groupName': '알 수 없는 그룹',
          'options': [],
        },
      );
      
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.green[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.green[50],
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '그룹',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: Colors.green[700],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    optionGroup['groupName'],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${(optionGroup['options'] as List).length}개 옵션',
                    style: TextStyle(
                      fontSize: 10,
                      color: Colors.orange[700],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 옵션들 표시
            Wrap(
              spacing: 4,
              runSpacing: 4,
              children: (optionGroup['options'] as List).map<Widget>((option) {
                return Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: Colors.grey[300]!),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        option['name'],
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.black87,
                        ),
                      ),
                      if (option['price'] > 0) ...[
                        const SizedBox(width: 2),
                        Text(
                          '+${option['price']}원',
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.green[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      );
    }).toList();
  }

  // 샘플 메뉴 그룹 데이터 (실제로는 품절·숨김 화면의 데이터와 연동해야 함)
  List<Map<String, dynamic>> _getSampleMenuGroups() {
    return [
      {
        'id': 'mg_001',
        'groupName': '메인 메뉴',
        'description': '주요 대표 메뉴들',
      },
      {
        'id': 'mg_002',
        'groupName': '사이드 메뉴',
        'description': '곁들임 음식',
      },
      {
        'id': 'mg_003',
        'groupName': '음료',
        'description': '각종 음료수',
      },
      {
        'id': 'mg_004',
        'groupName': '디저트',
        'description': '후식류',
      },
      {
        'id': 'mg_005',
        'groupName': '세트 메뉴',
        'description': '조합 상품',
      },
    ];
  }

  // 샘플 옵션 그룹 데이터 (실제로는 품절·숨김 화면의 데이터와 연동해야 함)
  List<Map<String, dynamic>> _getSampleOptionGroups() {
    return [
      {
        'id': 'spice_level',
        'groupName': '맵기 정도',
        'options': [
          {'id': 'spice_mild', 'name': '순한맛', 'price': 0},
          {'id': 'spice_normal', 'name': '보통맛', 'price': 0},
          {'id': 'spice_hot', 'name': '매운맛', 'price': 0},
          {'id': 'spice_very_hot', 'name': '아주매운맛', 'price': 500},
        ],
      },
      {
        'id': 'side_dishes',
        'groupName': '사이드 메뉴',
        'options': [
          {'id': 'side_rice', 'name': '공기밥', 'price': 1000},
          {'id': 'side_kimchi', 'name': '김치', 'price': 500},
          {'id': 'side_pickles', 'name': '단무지', 'price': 300},
        ],
      },
      {
        'id': 'size_options',
        'groupName': '사이즈 선택',
        'options': [
          {'id': 'size_small', 'name': '소', 'price': 0},
          {'id': 'size_medium', 'name': '중', 'price': 1000},
          {'id': 'size_large', 'name': '대', 'price': 2000},
        ],
      },
      {
        'id': 'toppings',
        'groupName': '토핑 추가',
        'options': [
          {'id': 'topping_cheese', 'name': '치즈', 'price': 1500},
          {'id': 'topping_egg', 'name': '계란', 'price': 1000},
          {'id': 'topping_bacon', 'name': '베이컨', 'price': 2000},
          {'id': 'topping_mushroom', 'name': '버섯', 'price': 800},
        ],
      },
    ];
  }

  // 옵션 그룹 추가 팝업
  void _addOptionGroups() {
    final sampleOptionGroups = _getSampleOptionGroups();
    final availableGroups = sampleOptionGroups
        .where((group) => !_selectedOptionGroupIds.contains(group['id']))
        .toList();

    if (availableGroups.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('추가할 수 있는 옵션 그룹이 없습니다.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        final List<String> selectedGroupIds = [];
        
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Row(
                children: [
                  Icon(Icons.add_circle, color: Colors.green, size: 28),
                  SizedBox(width: 12),
                  Text(
                    '옵션 그룹 추가',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '추가할 옵션 그룹을 선택하세요 (다수 선택 가능)',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 300),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: availableGroups.length,
                        itemBuilder: (context, index) {
                          final group = availableGroups[index];
                          final groupId = group['id'] as String;
                          final isSelected = selectedGroupIds.contains(groupId);
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? Colors.green : Colors.grey[300]!,
                                width: isSelected ? 2 : 1,
                              ),
                              color: isSelected ? Colors.green[50] : Colors.white,
                            ),
                            child: CheckboxListTile(
                              value: isSelected,
                              onChanged: (bool? value) {
                                setState(() {
                                  if (value == true) {
                                    selectedGroupIds.add(groupId);
                                  } else {
                                    selectedGroupIds.remove(groupId);
                                  }
                                });
                              },
                              activeColor: Colors.green,
                              title: Text(
                                group['groupName'],
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? Colors.green[800] : Colors.black87,
                                ),
                              ),
                              subtitle: Text(
                                '${(group['options'] as List).length}개 옵션',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isSelected ? Colors.green[600] : Colors.grey[600],
                                ),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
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
                ElevatedButton(
                  onPressed: selectedGroupIds.isNotEmpty
                      ? () {
                          setState(() {
                            _selectedOptionGroupIds.addAll(selectedGroupIds);
                            _hasChanges = true;
                          });
                          Navigator.of(context).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('${selectedGroupIds.length}개 옵션 그룹이 추가되었습니다.'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    '추가 (${selectedGroupIds.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 옵션 그룹 삭제 메서드
  void _removeOptionGroups() {
    final sampleOptionGroups = _getSampleOptionGroups();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        final List<String> selectedGroupIds = [];
        
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: const Row(
                children: [
                  Icon(Icons.remove_circle, color: Colors.red, size: 28),
                  SizedBox(width: 12),
                  Text(
                    '옵션 그룹 삭제',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      '삭제할 옵션 그룹을 선택하세요',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 300),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: this._selectedOptionGroupIds.length,
                        itemBuilder: (context, index) {
                          final groupId = this._selectedOptionGroupIds[index];
                          final group = sampleOptionGroups.firstWhere(
                            (g) => g['id'] == groupId,
                            orElse: () => {
                              'id': groupId,
                              'groupName': '알 수 없는 그룹',
                              'options': [],
                            },
                          );
                          final isSelected = selectedGroupIds.contains(groupId);
                          
                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isSelected ? Colors.red : Colors.grey[300]!,
                                width: isSelected ? 2 : 1,
                              ),
                              color: isSelected ? Colors.red[50] : Colors.white,
                            ),
                            child: CheckboxListTile(
                              value: isSelected,
                              onChanged: (bool? value) {
                                setState(() {
                                  if (value == true) {
                                    selectedGroupIds.add(groupId);
                                  } else {
                                    selectedGroupIds.remove(groupId);
                                  }
                                });
                              },
                              activeColor: Colors.red,
                              title: Text(
                                group['groupName'],
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: isSelected ? Colors.red[800] : Colors.black87,
                                ),
                              ),
                              subtitle: Text(
                                '${(group['options'] as List).length}개 옵션',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isSelected ? Colors.red[600] : Colors.grey[600],
                                ),
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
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
                ElevatedButton(
                  onPressed: selectedGroupIds.isNotEmpty
                      ? () {
                          showDialog(
                            context: context,
                            builder: (BuildContext context) {
                              return AlertDialog(
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                title: const Text(
                                  '옵션 그룹 삭제 확인',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                content: Text(
                                  '선택한 ${selectedGroupIds.length}개 옵션 그룹을 삭제하시겠습니까?\n\n삭제된 옵션 그룹은 다시 추가할 수 있습니다.',
                                  style: const TextStyle(fontSize: 16),
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(context).pop(),
                                    child: const Text('취소'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () {
                                      setState(() {
                                        for (final groupId in selectedGroupIds) {
                                          this._selectedOptionGroupIds.remove(groupId);
                                        }
                                        _hasChanges = true;
                                      });
                                      Navigator.of(context).pop(); // 확인 다이얼로그 닫기
                                      Navigator.of(context).pop(); // 삭제 다이얼로그 닫기
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('${selectedGroupIds.length}개 옵션 그룹이 삭제되었습니다.'),
                                          backgroundColor: Colors.red,
                                        ),
                                      );
                                    },
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.red,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: const Text(
                                      '삭제',
                                      style: TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        }
                      : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: Text(
                    '삭제 (${selectedGroupIds.length})',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showImageChangeDialog() {
    final TextEditingController urlController = TextEditingController(text: _imageUrl ?? '');

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Row(
            children: [
              Icon(Icons.image, color: Colors.orange, size: 28),
              SizedBox(width: 12),
              Text(
                '메뉴 사진 변경',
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
              const Text(
                '이미지 URL',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: urlController,
                decoration: InputDecoration(
                  hintText: 'https://example.com/image.jpg',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: const BorderSide(color: Colors.orange),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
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
                        '향후 업데이트에서 갤러리에서 직접 선택할 수 있는 기능이 추가됩니다.',
                        style: TextStyle(fontSize: 12),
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
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _imageUrl = urlController.text.isNotEmpty ? urlController.text : null;
                  _hasChanges = true;
                });
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                '적용',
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

  Widget _buildBottomButtons() {
    return Container(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        top: 16,
        bottom: MediaQuery.of(context).padding.bottom + 16,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => _showDeleteConfirmDialog(),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red, width: 2),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                '삭제',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            flex: 2,
            child: ElevatedButton(
              onPressed: _saveMenu,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text(
                '저장',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _handleBackButton() async {
    if (_hasChanges) {
      final bool? shouldPop = await _showExitConfirmDialog();
      if (shouldPop == true && mounted) {
        Navigator.of(context).pop();
      }
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<bool?> _showExitConfirmDialog() {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            '변경사항 저장',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            '변경된 내용이 있습니다.\n저장하지 않고 나가시겠습니까?',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('취소'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                '나가기',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  // 메뉴 그룹 추가
  void _addMenuGroups() {
    final availableGroups = _getSampleMenuGroups()
        .where((group) => !_selectedMenuGroupIds.contains(group['id']))
        .toList();

    if (availableGroups.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('추가할 수 있는 메뉴 그룹이 없습니다.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) {
        List<String> selectedIds = [];
        
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('메뉴 그룹 추가'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              content: SizedBox(
                width: 300,
                height: 400,
                child: Column(
                  children: [
                    const Text(
                      '추가할 메뉴 그룹을 선택하세요 (다중 선택 가능)',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        itemCount: availableGroups.length,
                        itemBuilder: (context, index) {
                          final group = availableGroups[index];
                          final isSelected = selectedIds.contains(group['id']);
                          
                          return CheckboxListTile(
                            title: Text(
                              group['groupName'],
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              group['description'],
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            value: isSelected,
                            onChanged: (bool? value) {
                              setDialogState(() {
                                if (value == true) {
                                  selectedIds.add(group['id']);
                                } else {
                                  selectedIds.remove(group['id']);
                                }
                              });
                            },
                            dense: true,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('취소'),
                ),
                ElevatedButton(
                  onPressed: selectedIds.isEmpty ? null : () {
                    setState(() {
                      _selectedMenuGroupIds.addAll(selectedIds);
                    });
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${selectedIds.length}개의 메뉴 그룹이 추가되었습니다.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: const Text('추가'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 메뉴 그룹 삭제
  void _removeMenuGroups() {
    if (_selectedMenuGroupIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('삭제할 메뉴 그룹이 없습니다.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final currentGroups = _getSampleMenuGroups()
        .where((group) => _selectedMenuGroupIds.contains(group['id']))
        .toList();

    showDialog(
      context: context,
      builder: (context) {
        List<String> selectedIds = [];
        
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('메뉴 그룹 삭제'),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              content: SizedBox(
                width: 300,
                height: 400,
                child: Column(
                  children: [
                    const Text(
                      '삭제할 메뉴 그룹을 선택하세요 (다중 선택 가능)',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: ListView.builder(
                        itemCount: currentGroups.length,
                        itemBuilder: (context, index) {
                          final group = currentGroups[index];
                          final isSelected = selectedIds.contains(group['id']);
                          
                          return CheckboxListTile(
                            title: Text(
                              group['groupName'],
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              group['description'],
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                            value: isSelected,
                            onChanged: (bool? value) {
                              setDialogState(() {
                                if (value == true) {
                                  selectedIds.add(group['id']);
                                } else {
                                  selectedIds.remove(group['id']);
                                }
                              });
                            },
                            dense: true,
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('취소'),
                ),
                ElevatedButton(
                  onPressed: selectedIds.isEmpty ? null : () {
                    setState(() {
                      _selectedMenuGroupIds.removeWhere((id) => selectedIds.contains(id));
                    });
                    Navigator.of(context).pop();
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('${selectedIds.length}개의 메뉴 그룹이 삭제되었습니다.'),
                        backgroundColor: Colors.green,
                      ),
                    );
                  },
                  child: const Text('삭제'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // 선택된 메뉴 그룹들을 표시하는 UI
  List<Widget> _buildSelectedMenuGroups() {
    return _selectedMenuGroupIds.map((groupId) {
      final group = _getSampleMenuGroups().firstWhere(
        (g) => g['id'] == groupId,
        orElse: () => {
          'id': groupId,
          'groupName': '알 수 없는 그룹',
          'description': '설명 없음',
        },
      );
      
      return Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blue[200]!),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                '그룹',
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: Colors.blue[700],
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    group['groupName'],
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                  if (group['description'] != null && group['description'].isNotEmpty)
                    Text(
                      group['description'],
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  void _showDeleteConfirmDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            '메뉴 삭제',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            '"${widget.menuItem.name}" 메뉴를 삭제하시겠습니까?\n\n이 작업은 되돌릴 수 없습니다.',
            style: const TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('취소'),
            ),
            ElevatedButton(
              onPressed: () {
                _deleteMenu();
                Navigator.of(context).pop(); // 다이얼로그 닫기
                Navigator.of(context).pop(); // 상세 페이지 닫기
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                '삭제',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  void _saveMenu() {
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    
    final updatedMenuItem = MenuItem(
      id: widget.menuItem.id,
      name: _nameController.text,
      price: double.tryParse(_priceController.text) ?? 0,
      description: _descriptionController.text.isNotEmpty ? _descriptionController.text : null,
      category: _selectedCategory,
      imageUrl: _imageUrl,
      status: widget.menuItem.status,
      // 옵션 그룹 정보도 저장해야 함 (현재는 샘플 데이터)
      options: [], 
    );

    menuProvider.updateMenuItem(updatedMenuItem);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('메뉴가 저장되었습니다.'),
        backgroundColor: Colors.green,
      ),
    );

    Navigator.of(context).pop();
  }

  void _deleteMenu() {
    final menuProvider = Provider.of<MenuProvider>(context, listen: false);
    menuProvider.deleteMenuItem(widget.menuItem.id);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('메뉴가 삭제되었습니다.'),
        backgroundColor: Colors.red,
      ),
    );
  }
}
