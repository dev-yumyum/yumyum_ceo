import 'package:flutter/material.dart';

enum RestaurantMode {
  operating('영업중', '운영중', Color(0xFF4CAF50)), // 초록색
  preparing('준비중', '준비중', Color(0xFFFF9800)), // 주황색  
  closed('영업종료', '영업종료', Color(0xFFF44336)); // 빨간색

  const RestaurantMode(this.korean, this.english, this.color);
  final String korean;
  final String english;
  final Color color;
}

class Restaurant {
  final String id;
  final String name;
  final String storeId; // 매장 ID 추가
  final String openTime;
  final String closeTime;
  final RestaurantMode mode;
  final String address;
  final String phoneNumber;
  final double rating;
  final int reviewCount;

  const Restaurant({
    required this.id,
    required this.name,
    required this.storeId,
    required this.openTime,
    required this.closeTime,
    required this.mode,
    required this.address,
    required this.phoneNumber,
    this.rating = 0.0,
    this.reviewCount = 0,
  });

  String get operatingHours => '$openTime ~ $closeTime';
  
  String get modeDisplayKorean => mode.korean;
  String get modeDisplayEnglish => mode.english;
  Color get modeColor => mode.color;

  bool get isOperating => mode == RestaurantMode.operating;
  bool get isPreparing => mode == RestaurantMode.preparing;
  bool get isClosed => mode == RestaurantMode.closed;

  Restaurant copyWith({
    String? id,
    String? name,
    String? storeId,
    String? openTime,
    String? closeTime,
    RestaurantMode? mode,
    String? address,
    String? phoneNumber,
    double? rating,
    int? reviewCount,
  }) {
    return Restaurant(
      id: id ?? this.id,
      name: name ?? this.name,
      storeId: storeId ?? this.storeId,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
      mode: mode ?? this.mode,
      address: address ?? this.address,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      rating: rating ?? this.rating,
      reviewCount: reviewCount ?? this.reviewCount,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'storeId': storeId,
    'openTime': openTime,
    'closeTime': closeTime,
    'mode': mode.name,
    'address': address,
    'phoneNumber': phoneNumber,
    'rating': rating,
    'reviewCount': reviewCount,
  };

  factory Restaurant.fromJson(Map<String, dynamic> json) => Restaurant(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    storeId: json['storeId'] ?? '',
    openTime: json['openTime'] ?? '',
    closeTime: json['closeTime'] ?? '',
    mode: RestaurantMode.values.firstWhere(
      (mode) => mode.name == json['mode'],
      orElse: () => RestaurantMode.operating,
    ),
    address: json['address'] ?? '',
    phoneNumber: json['phoneNumber'] ?? '',
    rating: (json['rating'] ?? 0.0).toDouble(),
    reviewCount: json['reviewCount'] ?? 0,
  );
}