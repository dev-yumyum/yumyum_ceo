import 'package:flutter/material.dart';
import '../models/store_info.dart';
import '../models/operating_hours.dart';

class StoreInfoProvider extends ChangeNotifier {
  StoreInfo _storeInfo = StoreInfo(
    basicInfo: BasicInfo(
      adminInfo: const AdminInfo(
        name: '홍길동',
        phoneNumber: '010-1234-5678',
      ),
      storeName: '얌얌식당',
      storeDescription: '정성껏 만든 맛있는 한식을 제공하는 얌얌식당입니다. 신선한 재료와 정통 레시피로 고객님께 최고의 맛을 선사합니다.',
      announcement: '11월 한정 특가 이벤트 진행 중! 김치찌개 + 공기밥 세트 9,000원',
      primaryCategory: '한식',
      additionalCategory: '찌개/탕',
      originInfo: '쌀: 국내산\n배추: 국내산\n돼지고기: 국내산\n두부: 국내산 콩',
      allergyInfo: '대두, 밀가루 포함\n견과류 알레르기 주의',
    ),
    locationInfo: LocationInfo(
      address: '서울특별시 강남구 역삼동 123-45',
      detailAddress: '얌얌빌딩 1층',
      phoneNumber: '02-1234-5678',
      findingTips: '역삼역 2번 출구에서 도보 5분 거리에 위치해 있습니다.\n건물 1층에 간판이 크게 보입니다.',
      findingTipsImageUrl: 'https://via.placeholder.com/300x200?text=Store+Location',
      parkingAvailability: ParkingAvailability.available,
      parkingDetails: '건물 지하 1층 주차장 이용 가능 (무료 2시간)',
    ),
    businessInfo: BusinessInfo(
      businessNumber: '123-45-67890',
      businessName: '얌얌식당',
      businessRegistrationUrl: 'https://via.placeholder.com/400x300?text=Business+Registration',
      bankAccountNumber: '1234-567-890123',
      accountHolderName: '홍길동',
      bankBookUrl: 'https://via.placeholder.com/400x300?text=Bank+Book',
      settlementBankName: '국민은행',
      settlementBusinessType: BusinessType.individual,
      settlementAccountNumber: '9876-543-210987',
      settlementAccountHolder: '홍길동',
      settlementAccountHolderBirthDate: '1980-01-15',
    ),
  );

  // 운영시간 정보
  OperatingHours _operatingHours = OperatingHours(
    is24Hours: false,
    dailyHours: [
      DailyOperatingHours(dayOfWeek: 0, openTime: const OperatingTime(hour: 9, minute: 0), closeTime: const OperatingTime(hour: 22, minute: 0)), // 월요일
      DailyOperatingHours(dayOfWeek: 1, openTime: const OperatingTime(hour: 9, minute: 0), closeTime: const OperatingTime(hour: 22, minute: 0)), // 화요일
      DailyOperatingHours(dayOfWeek: 2, openTime: const OperatingTime(hour: 9, minute: 0), closeTime: const OperatingTime(hour: 22, minute: 0)), // 수요일
      DailyOperatingHours(dayOfWeek: 3, openTime: const OperatingTime(hour: 9, minute: 0), closeTime: const OperatingTime(hour: 22, minute: 0)), // 목요일
      DailyOperatingHours(dayOfWeek: 4, openTime: const OperatingTime(hour: 9, minute: 0), closeTime: const OperatingTime(hour: 22, minute: 0)), // 금요일
      DailyOperatingHours(dayOfWeek: 5, openTime: const OperatingTime(hour: 9, minute: 0), closeTime: const OperatingTime(hour: 22, minute: 0)), // 토요일
      DailyOperatingHours(dayOfWeek: 6, openTime: const OperatingTime(hour: 9, minute: 0), closeTime: const OperatingTime(hour: 21, minute: 0)), // 일요일
    ],
    regularHolidays: [
      RegularHoliday(weekOfMonth: 2, dayOfWeek: 0, description: '매월 둘째주 월요일 정기휴무'),
    ],
    temporaryHolidays: [],
  );

  StoreInfo get storeInfo => _storeInfo;
  OperatingHours get operatingHours => _operatingHours;

  // 기본 정보 업데이트
  Future<void> updateBasicInfo(BasicInfo basicInfo) async {
    _storeInfo = _storeInfo.copyWith(basicInfo: basicInfo);
    notifyListeners();
  }

  // 관리자 정보 업데이트 (휴대폰 인증 후)
  Future<void> updateAdminInfo(AdminInfo adminInfo) async {
    final updatedBasicInfo = _storeInfo.basicInfo.copyWith(adminInfo: adminInfo);
    _storeInfo = _storeInfo.copyWith(basicInfo: updatedBasicInfo);
    notifyListeners();
  }

  // 위치 정보 업데이트
  Future<void> updateLocationInfo(LocationInfo locationInfo) async {
    _storeInfo = _storeInfo.copyWith(locationInfo: locationInfo);
    notifyListeners();
  }

  // 사업자 정보 업데이트
  Future<void> updateBusinessInfo(BusinessInfo businessInfo) async {
    _storeInfo = _storeInfo.copyWith(businessInfo: businessInfo);
    notifyListeners();
  }

  // 주소 검색 (Mock 함수)
  Future<List<String>> searchAddress(String query) async {
    await Future.delayed(const Duration(milliseconds: 500)); // API 호출 시뮬레이션
    
    if (query.isEmpty) return [];
    
    // Mock 주소 데이터
    final mockAddresses = [
      '서울특별시 강남구 역삼동 123-45',
      '서울특별시 강남구 역삼동 678-90',
      '서울특별시 강남구 테헤란로 123',
      '서울특별시 강남구 강남대로 456',
      '서울특별시 강남구 논현동 789-12',
    ];
    
    return mockAddresses
        .where((address) => address.toLowerCase().contains(query.toLowerCase()))
        .toList();
  }

  // 휴대폰 인증 요청 (Mock 함수)
  Future<String> requestPhoneVerification(String phoneNumber) async {
    await Future.delayed(const Duration(milliseconds: 1000)); // API 호출 시뮬레이션
    
    // Mock 인증번호 생성
    final verificationCode = '123456';
    
    return verificationCode;
  }

  // 휴대폰 인증 확인 (Mock 함수)
  Future<bool> verifyPhoneCode(String phoneNumber, String code, String correctCode) async {
    await Future.delayed(const Duration(milliseconds: 500)); // API 호출 시뮬레이션
    
    return code == correctCode;
  }

  // 파일 업로드 (Mock 함수)
  Future<String> uploadFile(String filePath) async {
    await Future.delayed(const Duration(milliseconds: 1500)); // 업로드 시뮬레이션
    
    // Mock 업로드된 파일 URL 반환
    return 'https://via.placeholder.com/400x300?text=Uploaded+File';
  }

  // 은행 목록 가져오기
  List<String> getBankList() {
    return [
      '국민은행',
      '신한은행', 
      '우리은행',
      '하나은행',
      '농협은행',
      '기업은행',
      'SC제일은행',
      '씨티은행',
      '수협은행',
      '대구은행',
      '부산은행',
      '경남은행',
      '광주은행',
      '전북은행',
      '제주은행',
      '카카오뱅크',
      '케이뱅크',
      '토스뱅크',
    ];
  }

  // === 운영시간 관련 메서드 ===

  // 24시간 운영 설정
  void set24HoursOperation(bool is24Hours) {
    _operatingHours = _operatingHours.copyWith(is24Hours: is24Hours);
    
    if (is24Hours) {
      // 24시간 운영일 때는 모든 요일을 00:00 ~ 24:00으로 설정
      final updated24HoursDailyHours = _operatingHours.dailyHours.map((dailyHour) {
        return dailyHour.copyWith(
          openTime: const OperatingTime(hour: 0, minute: 0),
          closeTime: const OperatingTime(hour: 24, minute: 0),
          isClosed: false,
        );
      }).toList();
      
      _operatingHours = _operatingHours.copyWith(dailyHours: updated24HoursDailyHours);
    }
    
    notifyListeners();
  }

  // 특정 요일 운영시간 업데이트
  void updateDailyOperatingHours(int dayOfWeek, OperatingTime openTime, OperatingTime closeTime) {
    if (_operatingHours.is24Hours) return; // 24시간 운영일 때는 수정 불가
    
    final updatedDailyHours = _operatingHours.dailyHours.map((dailyHour) {
      if (dailyHour.dayOfWeek == dayOfWeek) {
        return dailyHour.copyWith(
          openTime: openTime,
          closeTime: closeTime,
        );
      }
      return dailyHour;
    }).toList();
    
    _operatingHours = _operatingHours.copyWith(dailyHours: updatedDailyHours);
    notifyListeners();
  }

  // 특정 요일 휴무 설정
  void setDayClosed(int dayOfWeek, bool isClosed) {
    if (_operatingHours.is24Hours) return; // 24시간 운영일 때는 수정 불가
    
    final updatedDailyHours = _operatingHours.dailyHours.map((dailyHour) {
      if (dailyHour.dayOfWeek == dayOfWeek) {
        return dailyHour.copyWith(isClosed: isClosed);
      }
      return dailyHour;
    }).toList();
    
    _operatingHours = _operatingHours.copyWith(dailyHours: updatedDailyHours);
    notifyListeners();
  }

  // 정기 휴무일 추가
  void addRegularHoliday(int weekOfMonth, int dayOfWeek, String description) {
    final newRegularHoliday = RegularHoliday(
      weekOfMonth: weekOfMonth,
      dayOfWeek: dayOfWeek,
      description: description,
    );
    
    final updatedRegularHolidays = [..._operatingHours.regularHolidays, newRegularHoliday];
    _operatingHours = _operatingHours.copyWith(regularHolidays: updatedRegularHolidays);
    notifyListeners();
  }

  // 정기 휴무일 삭제
  void removeRegularHoliday(int index) {
    if (index < 0 || index >= _operatingHours.regularHolidays.length) return;
    
    final updatedRegularHolidays = List<RegularHoliday>.from(_operatingHours.regularHolidays);
    updatedRegularHolidays.removeAt(index);
    _operatingHours = _operatingHours.copyWith(regularHolidays: updatedRegularHolidays);
    notifyListeners();
  }

  // 임시 휴무일 추가
  void addTemporaryHoliday(DateTime date, String description) {
    final newTemporaryHoliday = TemporaryHoliday(
      date: date,
      description: description,
    );
    
    final updatedTemporaryHolidays = [..._operatingHours.temporaryHolidays, newTemporaryHoliday];
    _operatingHours = _operatingHours.copyWith(temporaryHolidays: updatedTemporaryHolidays);
    notifyListeners();
  }

  // 임시 휴무일 삭제
  void removeTemporaryHoliday(int index) {
    if (index < 0 || index >= _operatingHours.temporaryHolidays.length) return;
    
    final updatedTemporaryHolidays = List<TemporaryHoliday>.from(_operatingHours.temporaryHolidays);
    updatedTemporaryHolidays.removeAt(index);
    _operatingHours = _operatingHours.copyWith(temporaryHolidays: updatedTemporaryHolidays);
    notifyListeners();
  }

  // 운영시간 저장
  Future<void> saveOperatingHours() async {
    await Future.delayed(const Duration(milliseconds: 500)); // API 호출 시뮬레이션
    // 실제로는 서버에 저장하는 로직
    notifyListeners();
  }

  // 시간 옵션 생성 (0~24시)
  List<int> getHourOptions() {
    return List.generate(25, (index) => index); // 0, 1, 2, ..., 24
  }

  // 종료시간 옵션 생성 (0~24시 + 익일 0~6시)
  List<int> getCloseHourOptions() {
    return List.generate(31, (index) => index); // 0, 1, 2, ..., 30 (30은 익일 06:00을 의미)
  }

  // 분 옵션 생성 (0~59분)
  List<int> getMinuteOptions() {
    return List.generate(60, (index) => index); // 0, 1, 2, ..., 59
  }

  // 주차 옵션 생성 (첫째주~넷째주)
  List<String> getWeekOptions() {
    return ['첫째주', '둘째주', '셋째주', '넷째주'];
  }

  // 요일 옵션 생성
  List<String> getDayOptions() {
    return ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];
  }
}
