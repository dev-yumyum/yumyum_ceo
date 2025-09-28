import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/utils/logger.dart';
import '../../../services/api_service.dart';
import '../models/restaurant.dart';

class RestaurantProvider extends ChangeNotifier {
  Restaurant _restaurant = const Restaurant(
    id: '1',
    name: '얌얌식당',
    storeId: '654361', // 매장 ID 추가
    openTime: '오전 10:00',
    closeTime: '오후 09:30',
    mode: RestaurantMode.operating,
    address: '서울특별시 강남구 테헤란로 123',
    phoneNumber: '02-1234-5678',
    rating: 4.8,
    reviewCount: 1247,
  );

  SharedPreferences? _prefs;
  bool _isLoading = false;

  Restaurant get restaurant => _restaurant;
  bool get isLoading => _isLoading;

  RestaurantProvider() {
    _loadRestaurantData();
  }

  Future<void> _loadRestaurantData() async {
    try {
      _setLoading(true);
      _prefs = await SharedPreferences.getInstance();
      
      // 백엔드에서 레스토랑 정보 불러오기 시도
      try {
        final data = await ApiService.getRestaurant();
        _restaurant = _restaurant.copyWith(
          name: data['name'] ?? _restaurant.name,
          address: data['address'] ?? _restaurant.address,
          phoneNumber: data['phone'] ?? _restaurant.phoneNumber,
          rating: (data['rating'] ?? _restaurant.rating).toDouble(),
          mode: data['isOpen'] == true ? RestaurantMode.operating : RestaurantMode.closed,
        );
        Logger.info('백엔드에서 레스토랑 정보 로드 완료: ${_restaurant.name}');
      } catch (e) {
        Logger.error('백엔드 연결 실패, 로컬 데이터 사용', e);
        // 백엔드 실패시 기존 로직 실행
        final modeString = _prefs?.getString('restaurant_mode');
        if (modeString != null) {
          final mode = RestaurantMode.values.firstWhere(
            (mode) => mode.name == modeString,
            orElse: () => RestaurantMode.operating,
          );
          
          _restaurant = _restaurant.copyWith(mode: mode);
          Logger.info('레스토랑 모드 로드: ${mode.korean}');
        }
      }
    } catch (e) {
      Logger.error('레스토랑 데이터 로드 실패', e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> changeMode(RestaurantMode newMode) async {
    try {
      _setLoading(true);
      
      final updatedRestaurant = _restaurant.copyWith(mode: newMode);
      _restaurant = updatedRestaurant;
      notifyListeners();
      
      // 백엔드에 상태 변경 전송
      try {
        final isOpen = newMode == RestaurantMode.operating;
        await ApiService.updateRestaurantStatus(isOpen);
        Logger.success('백엔드에 영업모드 변경 전송 완료: ${newMode.korean}');
      } catch (e) {
        Logger.error('백엔드 상태 변경 실패, 로컬만 저장', e);
      }
      
      // SharedPreferences에 저장
      await _prefs?.setString('restaurant_mode', newMode.name);
      
      Logger.success('영업모드 변경: ${newMode.korean}');
    } catch (e) {
      Logger.error('영업모드 변경 실패', e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateOperatingHours({
    required String openTime,
    required String closeTime,
  }) async {
    try {
      _setLoading(true);
      
      final updatedRestaurant = _restaurant.copyWith(
        openTime: openTime,
        closeTime: closeTime,
      );
      
      _restaurant = updatedRestaurant;
      notifyListeners();
      
      await _saveRestaurantData();
      
      Logger.success('영업시간 변경: ${_restaurant.operatingHours}');
    } catch (e) {
      Logger.error('영업시간 변경 실패', e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateRestaurantInfo({
    String? name,
    String? address,
    String? phoneNumber,
  }) async {
    try {
      _setLoading(true);
      
      final updatedRestaurant = _restaurant.copyWith(
        name: name ?? _restaurant.name,
        address: address ?? _restaurant.address,
        phoneNumber: phoneNumber ?? _restaurant.phoneNumber,
      );
      
      _restaurant = updatedRestaurant;
      notifyListeners();
      
      await _saveRestaurantData();
      
      Logger.success('레스토랑 정보 업데이트 완료');
    } catch (e) {
      Logger.error('레스토랑 정보 업데이트 실패', e);
    } finally {
      _setLoading(false);
    }
  }

  Future<void> _saveRestaurantData() async {
    try {
      await _prefs?.setString('restaurant_data', _restaurant.toJson().toString());
    } catch (e) {
      Logger.error('레스토랑 데이터 저장 실패', e);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}