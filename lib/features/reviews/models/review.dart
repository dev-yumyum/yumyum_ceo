class ReviewUser {
  final String id;
  final String nickname;
  final String? profileImageUrl;

  const ReviewUser({
    required this.id,
    required this.nickname,
    this.profileImageUrl,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'nickname': nickname,
    'profileImageUrl': profileImageUrl,
  };

  factory ReviewUser.fromJson(Map<String, dynamic> json) => ReviewUser(
    id: json['id'] ?? '',
    nickname: json['nickname'] ?? '',
    profileImageUrl: json['profileImageUrl'],
  );
}

class OrderedMenuItem {
  final String menuId;
  final String menuName;
  final int quantity;
  final double price;

  const OrderedMenuItem({
    required this.menuId,
    required this.menuName,
    required this.quantity,
    required this.price,
  });

  Map<String, dynamic> toJson() => {
    'menuId': menuId,
    'menuName': menuName,
    'quantity': quantity,
    'price': price,
  };

  factory OrderedMenuItem.fromJson(Map<String, dynamic> json) => OrderedMenuItem(
    menuId: json['menuId'] ?? '',
    menuName: json['menuName'] ?? '',
    quantity: json['quantity'] ?? 0,
    price: (json['price'] ?? 0.0).toDouble(),
  );
}

class Review {
  final String id;
  final ReviewUser user;
  final String orderId;
  final List<OrderedMenuItem> orderedItems;
  final int rating; // 1-5 별점
  final String reviewText;
  final DateTime createdAt;
  final String? reply;
  final DateTime? repliedAt;

  const Review({
    required this.id,
    required this.user,
    required this.orderId,
    required this.orderedItems,
    required this.rating,
    required this.reviewText,
    required this.createdAt,
    this.reply,
    this.repliedAt,
  });

  Review copyWith({
    String? id,
    ReviewUser? user,
    String? orderId,
    List<OrderedMenuItem>? orderedItems,
    int? rating,
    String? reviewText,
    DateTime? createdAt,
    String? reply,
    DateTime? repliedAt,
  }) {
    return Review(
      id: id ?? this.id,
      user: user ?? this.user,
      orderId: orderId ?? this.orderId,
      orderedItems: orderedItems ?? this.orderedItems,
      rating: rating ?? this.rating,
      reviewText: reviewText ?? this.reviewText,
      createdAt: createdAt ?? this.createdAt,
      reply: reply ?? this.reply,
      repliedAt: repliedAt ?? this.repliedAt,
    );
  }

  // 답글이 있는지 확인
  bool get hasReply => reply != null && reply!.isNotEmpty;

  // 별점을 문자열로 표시 (⭐⭐⭐⭐⭐)
  String get starDisplay => '⭐' * rating + '☆' * (5 - rating);

  Map<String, dynamic> toJson() => {
    'id': id,
    'user': user.toJson(),
    'orderId': orderId,
    'orderedItems': orderedItems.map((item) => item.toJson()).toList(),
    'rating': rating,
    'reviewText': reviewText,
    'createdAt': createdAt.toIso8601String(),
    'reply': reply,
    'repliedAt': repliedAt?.toIso8601String(),
  };

  factory Review.fromJson(Map<String, dynamic> json) => Review(
    id: json['id'] ?? '',
    user: ReviewUser.fromJson(json['user'] ?? {}),
    orderId: json['orderId'] ?? '',
    orderedItems: (json['orderedItems'] as List<dynamic>?)
        ?.map((item) => OrderedMenuItem.fromJson(item as Map<String, dynamic>))
        .toList() ?? const [],
    rating: json['rating'] ?? 5,
    reviewText: json['reviewText'] ?? '',
    createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    reply: json['reply'],
    repliedAt: json['repliedAt'] != null 
        ? DateTime.tryParse(json['repliedAt']) 
        : null,
  );
}
