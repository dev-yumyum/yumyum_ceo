enum ParkingAvailability {
  available('주차 가능'),
  unavailable('주차 불가능');

  const ParkingAvailability(this.displayName);
  final String displayName;
}

enum BusinessType {
  individual('개인'),
  corporate('법인');

  const BusinessType(this.displayName);
  final String displayName;
}

class AdminInfo {
  final String name;
  final String phoneNumber;

  const AdminInfo({
    required this.name,
    required this.phoneNumber,
  });

  AdminInfo copyWith({
    String? name,
    String? phoneNumber,
  }) {
    return AdminInfo(
      name: name ?? this.name,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'phoneNumber': phoneNumber,
  };

  factory AdminInfo.fromJson(Map<String, dynamic> json) => AdminInfo(
    name: json['name'] ?? '',
    phoneNumber: json['phoneNumber'] ?? '',
  );
}

class BasicInfo {
  final AdminInfo adminInfo;
  final String storeName;
  final String storeDescription;
  final String announcement;
  final String primaryCategory;
  final String? additionalCategory;
  final String originInfo;
  final String allergyInfo;

  const BasicInfo({
    required this.adminInfo,
    required this.storeName,
    required this.storeDescription,
    required this.announcement,
    required this.primaryCategory,
    this.additionalCategory,
    required this.originInfo,
    required this.allergyInfo,
  });

  BasicInfo copyWith({
    AdminInfo? adminInfo,
    String? storeName,
    String? storeDescription,
    String? announcement,
    String? primaryCategory,
    String? additionalCategory,
    String? originInfo,
    String? allergyInfo,
  }) {
    return BasicInfo(
      adminInfo: adminInfo ?? this.adminInfo,
      storeName: storeName ?? this.storeName,
      storeDescription: storeDescription ?? this.storeDescription,
      announcement: announcement ?? this.announcement,
      primaryCategory: primaryCategory ?? this.primaryCategory,
      additionalCategory: additionalCategory ?? this.additionalCategory,
      originInfo: originInfo ?? this.originInfo,
      allergyInfo: allergyInfo ?? this.allergyInfo,
    );
  }

  Map<String, dynamic> toJson() => {
    'adminInfo': adminInfo.toJson(),
    'storeName': storeName,
    'storeDescription': storeDescription,
    'announcement': announcement,
    'primaryCategory': primaryCategory,
    'additionalCategory': additionalCategory,
    'originInfo': originInfo,
    'allergyInfo': allergyInfo,
  };

  factory BasicInfo.fromJson(Map<String, dynamic> json) => BasicInfo(
    adminInfo: AdminInfo.fromJson(json['adminInfo'] ?? {}),
    storeName: json['storeName'] ?? '',
    storeDescription: json['storeDescription'] ?? '',
    announcement: json['announcement'] ?? '',
    primaryCategory: json['primaryCategory'] ?? '',
    additionalCategory: json['additionalCategory'],
    originInfo: json['originInfo'] ?? '',
    allergyInfo: json['allergyInfo'] ?? '',
  );
}

class LocationInfo {
  final String address;
  final String detailAddress;
  final String phoneNumber;
  final String findingTips;
  final String? findingTipsImageUrl;
  final ParkingAvailability parkingAvailability;
  final String? parkingDetails;

  const LocationInfo({
    required this.address,
    required this.detailAddress,
    required this.phoneNumber,
    required this.findingTips,
    this.findingTipsImageUrl,
    required this.parkingAvailability,
    this.parkingDetails,
  });

  LocationInfo copyWith({
    String? address,
    String? detailAddress,
    String? phoneNumber,
    String? findingTips,
    String? findingTipsImageUrl,
    ParkingAvailability? parkingAvailability,
    String? parkingDetails,
  }) {
    return LocationInfo(
      address: address ?? this.address,
      detailAddress: detailAddress ?? this.detailAddress,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      findingTips: findingTips ?? this.findingTips,
      findingTipsImageUrl: findingTipsImageUrl ?? this.findingTipsImageUrl,
      parkingAvailability: parkingAvailability ?? this.parkingAvailability,
      parkingDetails: parkingDetails ?? this.parkingDetails,
    );
  }

  Map<String, dynamic> toJson() => {
    'address': address,
    'detailAddress': detailAddress,
    'phoneNumber': phoneNumber,
    'findingTips': findingTips,
    'findingTipsImageUrl': findingTipsImageUrl,
    'parkingAvailability': parkingAvailability.name,
    'parkingDetails': parkingDetails,
  };

  factory LocationInfo.fromJson(Map<String, dynamic> json) => LocationInfo(
    address: json['address'] ?? '',
    detailAddress: json['detailAddress'] ?? '',
    phoneNumber: json['phoneNumber'] ?? '',
    findingTips: json['findingTips'] ?? '',
    findingTipsImageUrl: json['findingTipsImageUrl'],
    parkingAvailability: ParkingAvailability.values.firstWhere(
      (type) => type.name == json['parkingAvailability'],
      orElse: () => ParkingAvailability.unavailable,
    ),
    parkingDetails: json['parkingDetails'],
  );
}

class BusinessInfo {
  final String businessNumber;
  final String businessName;
  final String? businessRegistrationUrl;
  final String bankAccountNumber;
  final String accountHolderName;
  final String? bankBookUrl;
  final String settlementBankName;
  final BusinessType settlementBusinessType;
  final String settlementAccountNumber;
  final String settlementAccountHolder;
  final String settlementAccountHolderBirthDate;

  const BusinessInfo({
    required this.businessNumber,
    required this.businessName,
    this.businessRegistrationUrl,
    required this.bankAccountNumber,
    required this.accountHolderName,
    this.bankBookUrl,
    required this.settlementBankName,
    required this.settlementBusinessType,
    required this.settlementAccountNumber,
    required this.settlementAccountHolder,
    required this.settlementAccountHolderBirthDate,
  });

  BusinessInfo copyWith({
    String? businessNumber,
    String? businessName,
    String? businessRegistrationUrl,
    String? bankAccountNumber,
    String? accountHolderName,
    String? bankBookUrl,
    String? settlementBankName,
    BusinessType? settlementBusinessType,
    String? settlementAccountNumber,
    String? settlementAccountHolder,
    String? settlementAccountHolderBirthDate,
  }) {
    return BusinessInfo(
      businessNumber: businessNumber ?? this.businessNumber,
      businessName: businessName ?? this.businessName,
      businessRegistrationUrl: businessRegistrationUrl ?? this.businessRegistrationUrl,
      bankAccountNumber: bankAccountNumber ?? this.bankAccountNumber,
      accountHolderName: accountHolderName ?? this.accountHolderName,
      bankBookUrl: bankBookUrl ?? this.bankBookUrl,
      settlementBankName: settlementBankName ?? this.settlementBankName,
      settlementBusinessType: settlementBusinessType ?? this.settlementBusinessType,
      settlementAccountNumber: settlementAccountNumber ?? this.settlementAccountNumber,
      settlementAccountHolder: settlementAccountHolder ?? this.settlementAccountHolder,
      settlementAccountHolderBirthDate: settlementAccountHolderBirthDate ?? this.settlementAccountHolderBirthDate,
    );
  }

  Map<String, dynamic> toJson() => {
    'businessNumber': businessNumber,
    'businessName': businessName,
    'businessRegistrationUrl': businessRegistrationUrl,
    'bankAccountNumber': bankAccountNumber,
    'accountHolderName': accountHolderName,
    'bankBookUrl': bankBookUrl,
    'settlementBankName': settlementBankName,
    'settlementBusinessType': settlementBusinessType.name,
    'settlementAccountNumber': settlementAccountNumber,
    'settlementAccountHolder': settlementAccountHolder,
    'settlementAccountHolderBirthDate': settlementAccountHolderBirthDate,
  };

  factory BusinessInfo.fromJson(Map<String, dynamic> json) => BusinessInfo(
    businessNumber: json['businessNumber'] ?? '',
    businessName: json['businessName'] ?? '',
    businessRegistrationUrl: json['businessRegistrationUrl'],
    bankAccountNumber: json['bankAccountNumber'] ?? '',
    accountHolderName: json['accountHolderName'] ?? '',
    bankBookUrl: json['bankBookUrl'],
    settlementBankName: json['settlementBankName'] ?? '',
    settlementBusinessType: BusinessType.values.firstWhere(
      (type) => type.name == json['settlementBusinessType'],
      orElse: () => BusinessType.individual,
    ),
    settlementAccountNumber: json['settlementAccountNumber'] ?? '',
    settlementAccountHolder: json['settlementAccountHolder'] ?? '',
    settlementAccountHolderBirthDate: json['settlementAccountHolderBirthDate'] ?? '',
  );
}

class StoreInfo {
  final BasicInfo basicInfo;
  final LocationInfo locationInfo;
  final BusinessInfo businessInfo;

  const StoreInfo({
    required this.basicInfo,
    required this.locationInfo,
    required this.businessInfo,
  });

  StoreInfo copyWith({
    BasicInfo? basicInfo,
    LocationInfo? locationInfo,
    BusinessInfo? businessInfo,
  }) {
    return StoreInfo(
      basicInfo: basicInfo ?? this.basicInfo,
      locationInfo: locationInfo ?? this.locationInfo,
      businessInfo: businessInfo ?? this.businessInfo,
    );
  }

  Map<String, dynamic> toJson() => {
    'basicInfo': basicInfo.toJson(),
    'locationInfo': locationInfo.toJson(),
    'businessInfo': businessInfo.toJson(),
  };

  factory StoreInfo.fromJson(Map<String, dynamic> json) => StoreInfo(
    basicInfo: BasicInfo.fromJson(json['basicInfo'] ?? {}),
    locationInfo: LocationInfo.fromJson(json['locationInfo'] ?? {}),
    businessInfo: BusinessInfo.fromJson(json['businessInfo'] ?? {}),
  );
}
