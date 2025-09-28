import 'package:flutter/material.dart';
import '../models/restaurant.dart';

class RestaurantProvider extends ChangeNotifier {
  Restaurant? _restaurant;
  bool _isLoading = false;
  String? _error;

  Restaurant? get restaurant => _restaurant;
  bool get isLoading => _isLoading;
  String? get error => _error;

  RestaurantProvider() {
    _initializeRestaurant();
  }

  void _initializeRestaurant() {
    _restaurant = Restaurant(
      id: 'restaurant_001',
      name: '맛있는 한식당',
      storeId: 'STORE001',
      openTime: '09:00',
      closeTime: '22:00',
      mode: RestaurantMode.operating,
      address: '서울시 강남구 테헤란로 123번길 45',
      phoneNumber: '02-1234-5678',
      rating: 4.5,
      reviewCount: 127,
    );
    notifyListeners();
  }

  Future<void> updateRestaurant({
    String? name,
    String? storeId,
    String? openTime,
    String? closeTime,
    String? address,
    String? phoneNumber,
    RestaurantMode? mode,
  }) async {
    if (_restaurant == null) return;

    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 500)); // 네트워크 시뮬레이션

      _restaurant = _restaurant!.copyWith(
        name: name,
        storeId: storeId,
        openTime: openTime,
        closeTime: closeTime,
        address: address,
        phoneNumber: phoneNumber,
        mode: mode,
      );
      
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = '레스토랑 정보 업데이트에 실패했습니다.';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> toggleOperatingStatus() async {
    if (_restaurant == null) return;

    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 300)); // 네트워크 시뮬레이션

      final newMode = _restaurant!.isOperating 
          ? RestaurantMode.closed 
          : RestaurantMode.operating;
      
      _restaurant = _restaurant!.copyWith(
        mode: newMode,
      );
      
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = '영업 상태 변경에 실패했습니다.';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> changeMode(RestaurantMode newMode) async {
    if (_restaurant == null) return;

    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 300)); // 네트워크 시뮬레이션

      _restaurant = _restaurant!.copyWith(
        mode: newMode,
      );
      
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = '운영 모드 변경에 실패했습니다.';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateOperatingHours(String openTime, String closeTime) async {
    if (_restaurant == null) return;

    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 500)); // 네트워크 시뮬레이션

      _restaurant = _restaurant!.copyWith(
        openTime: openTime,
        closeTime: closeTime,
      );
      
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = '운영 시간 업데이트에 실패했습니다.';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<void> refresh() async {
    _setLoading(true);
    try {
      await Future.delayed(const Duration(milliseconds: 1000)); // 네트워크 시뮬레이션
      // 실제로는 서버에서 데이터를 다시 가져올 것
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = '데이터 새로고침에 실패했습니다.';
      notifyListeners();
    } finally {
      _setLoading(false);
    }
  }
}
