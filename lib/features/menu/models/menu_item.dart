// 메뉴 상태 enum
enum MenuStatus {
  available('판매중'),
  soldOutToday('오늘만품절'),
  hidden('숨김');

  const MenuStatus(this.displayName);
  final String displayName;
}

// 옵션 카테고리 모델
class OptionCategory {
  final String id;
  final String name;
  final bool isRequired;
  final int maxSelections; // 최대 선택 가능 개수 (0은 무제한)
  final List<MenuOption> options;

  const OptionCategory({
    required this.id,
    required this.name,
    required this.isRequired,
    this.maxSelections = 1,
    required this.options,
  });

  OptionCategory copyWith({
    String? id,
    String? name,
    bool? isRequired,
    int? maxSelections,
    List<MenuOption>? options,
  }) {
    return OptionCategory(
      id: id ?? this.id,
      name: name ?? this.name,
      isRequired: isRequired ?? this.isRequired,
      maxSelections: maxSelections ?? this.maxSelections,
      options: options ?? this.options,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'isRequired': isRequired,
      'maxSelections': maxSelections,
      'options': options.map((option) => option.toJson()).toList(),
    };
  }

  factory OptionCategory.fromJson(Map<String, dynamic> json) {
    return OptionCategory(
      id: json['id'] as String,
      name: json['name'] as String,
      isRequired: json['isRequired'] as bool,
      maxSelections: json['maxSelections'] as int? ?? 1,
      options: (json['options'] as List<dynamic>)
          .map((optionJson) => MenuOption.fromJson(optionJson as Map<String, dynamic>))
          .toList(),
    );
  }
}

// 메뉴 옵션 모델
class MenuOption {
  final String id;
  final String name;
  final double price;
  final bool isAvailable;

  const MenuOption({
    required this.id,
    required this.name,
    required this.price,
    this.isAvailable = true,
  });

  MenuOption copyWith({
    String? id,
    String? name,
    double? price,
    bool? isAvailable,
  }) {
    return MenuOption(
      id: id ?? this.id,
      name: name ?? this.name,
      price: price ?? this.price,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'price': price,
      'isAvailable': isAvailable,
    };
  }

  factory MenuOption.fromJson(Map<String, dynamic> json) {
    return MenuOption(
      id: json['id'] as String,
      name: json['name'] as String,
      price: (json['price'] as num).toDouble(),
      isAvailable: json['isAvailable'] as bool? ?? true,
    );
  }
}

// 메뉴 아이템 모델
class MenuItem {
  final String id;
  final String name;
  final String category;
  final double price;
  final String? description;
  final String? imageUrl;
  final MenuStatus status;
  final List<OptionCategory> options; // 옵션 카테고리 목록

  const MenuItem({
    required this.id,
    required this.name,
    required this.category,
    required this.price,
    this.description,
    this.imageUrl,
    this.status = MenuStatus.available,
    this.options = const [],
  });

  MenuItem copyWith({
    String? id,
    String? name,
    String? category,
    double? price,
    String? description,
    String? imageUrl,
    MenuStatus? status,
    List<OptionCategory>? options,
  }) {
    return MenuItem(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      price: price ?? this.price,
      description: description ?? this.description,
      imageUrl: imageUrl ?? this.imageUrl,
      status: status ?? this.status,
      options: options ?? this.options,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'price': price,
      'description': description,
      'imageUrl': imageUrl,
      'status': status.name,
      'options': options.map((option) => option.toJson()).toList(),
    };
  }

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String,
      name: json['name'] as String,
      category: json['category'] as String,
      price: (json['price'] as num).toDouble(),
      description: json['description'] as String?,
      imageUrl: json['imageUrl'] as String?,
      status: MenuStatus.values.firstWhere(
        (status) => status.name == json['status'],
        orElse: () => MenuStatus.available,
      ),
      options: (json['options'] as List<dynamic>?)
          ?.map((optionJson) => OptionCategory.fromJson(optionJson as Map<String, dynamic>))
          .toList() ?? [],
    );
  }
}