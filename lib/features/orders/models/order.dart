enum OrderStatus {
  pending('대기중'),
  preparing('조리중'),
  ready('조리완료'),
  pickedUp('픽업완료'),
  delivered('픽업완료'),
  cancelled('주문취소');

  const OrderStatus(this.displayName);
  final String displayName;
}

enum PaymentStatus {
  pending('결제대기'),
  completed('결제완료'),
  cancelled('결제취소'),
  refunded('환불완료');

  const PaymentStatus(this.displayName);
  final String displayName;
}

class MenuOption {
  final String name;
  final String value;
  final double additionalPrice;

  const MenuOption({
    required this.name,
    required this.value,
    this.additionalPrice = 0.0,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'value': value,
    'additionalPrice': additionalPrice,
  };

  factory MenuOption.fromJson(Map<String, dynamic> json) => MenuOption(
    name: json['name'] ?? '',
    value: json['value'] ?? '',
    additionalPrice: (json['additionalPrice'] ?? 0.0).toDouble(),
  );
}

class OrderItem {
  final String id;
  final String name;
  final int quantity;
  final double basePrice; // 기본 가격
  final List<MenuOption> options;

  const OrderItem({
    required this.id,
    required this.name,
    required this.quantity,
    required this.basePrice,
    this.options = const [],
  });

  // 옵션 가격을 포함한 개별 아이템 가격
  double get unitPrice {
    final optionsPrice = options.fold<double>(0.0, (sum, option) => sum + option.additionalPrice);
    return basePrice + optionsPrice;
  }

  // 총 가격 (수량 * 개별 가격)
  double get totalPrice => unitPrice * quantity;

  // 구 price getter (호환성 유지)
  double get price => basePrice;

  // 옵션 문자열 표시
  String get optionsText {
    if (options.isEmpty) return '';
    return options.map((option) => '${option.name}: ${option.value}').join(', ');
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'basePrice': basePrice,
    'options': options.map((option) => option.toJson()).toList(),
  };

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    quantity: json['quantity'] ?? 0,
    basePrice: (json['basePrice'] ?? json['price'] ?? 0.0).toDouble(), // 기존 price도 지원
    options: (json['options'] as List<dynamic>? ?? [])
        .map((option) => option is String 
            ? MenuOption(name: 'option', value: option) 
            : MenuOption.fromJson(option))
        .toList(),
  );
}

class Order {
  final String id;
  final String customerName;
  final String customerPhone;
  final String address;
  final List<OrderItem> items;
  final double totalAmount;
  final double deliveryFee;
  final OrderStatus status;
  final PaymentStatus paymentStatus;
  final DateTime createdAt;
  final DateTime? acceptedAt; // 접수 시간
  final DateTime? completedAt;
  final String? notes;

  const Order({
    required this.id,
    required this.customerName,
    required this.customerPhone,
    required this.address,
    required this.items,
    required this.totalAmount,
    required this.deliveryFee,
    required this.status,
    required this.paymentStatus,
    required this.createdAt,
    this.acceptedAt,
    this.completedAt,
    this.notes,
  });

  double get finalAmount => totalAmount + deliveryFee;
  
  bool get isCompleted => status == OrderStatus.delivered;
  bool get isCancelled => status == OrderStatus.cancelled;
  bool get isPaid => paymentStatus == PaymentStatus.completed;

  String get orderTimeString {
    final now = DateTime.now();
    final difference = now.difference(createdAt);
    
    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}분 전';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}시간 전';
    } else {
      return '${createdAt.month}/${createdAt.day}';
    }
  }

  Order copyWith({
    String? id,
    String? customerName,
    String? customerPhone,
    String? address,
    List<OrderItem>? items,
    double? totalAmount,
    double? deliveryFee,
    OrderStatus? status,
    PaymentStatus? paymentStatus,
    DateTime? createdAt,
    DateTime? acceptedAt,
    DateTime? completedAt,
    String? notes,
  }) {
    return Order(
      id: id ?? this.id,
      customerName: customerName ?? this.customerName,
      customerPhone: customerPhone ?? this.customerPhone,
      address: address ?? this.address,
      items: items ?? this.items,
      totalAmount: totalAmount ?? this.totalAmount,
      deliveryFee: deliveryFee ?? this.deliveryFee,
      status: status ?? this.status,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      createdAt: createdAt ?? this.createdAt,
      acceptedAt: acceptedAt ?? this.acceptedAt,
      completedAt: completedAt ?? this.completedAt,
      notes: notes ?? this.notes,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'customerName': customerName,
    'customerPhone': customerPhone,
    'address': address,
    'items': items.map((item) => item.toJson()).toList(),
    'totalAmount': totalAmount,
    'deliveryFee': deliveryFee,
    'status': status.name,
    'paymentStatus': paymentStatus.name,
    'createdAt': createdAt.toIso8601String(),
    'acceptedAt': acceptedAt?.toIso8601String(),
    'completedAt': completedAt?.toIso8601String(),
    'notes': notes,
  };

  factory Order.fromJson(Map<String, dynamic> json) => Order(
    id: json['id'] ?? '',
    customerName: json['customerName'] ?? '',
    customerPhone: json['customerPhone'] ?? '',
    address: json['address'] ?? '',
    items: (json['items'] as List<dynamic>? ?? [])
        .map((item) => OrderItem.fromJson(item))
        .toList(),
    totalAmount: (json['totalAmount'] ?? 0.0).toDouble(),
    deliveryFee: (json['deliveryFee'] ?? 0.0).toDouble(),
    status: OrderStatus.values.firstWhere(
      (status) => status.name == json['status'],
      orElse: () => OrderStatus.pending,
    ),
    paymentStatus: PaymentStatus.values.firstWhere(
      (status) => status.name == json['paymentStatus'],
      orElse: () => PaymentStatus.pending,
    ),
    createdAt: DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
    acceptedAt: json['acceptedAt'] != null ? DateTime.parse(json['acceptedAt']) : null,
    completedAt: json['completedAt'] != null ? DateTime.parse(json['completedAt']) : null,
    notes: json['notes'],
  );
}
