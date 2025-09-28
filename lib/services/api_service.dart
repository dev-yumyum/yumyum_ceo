import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:5001/api';
  
  // HTTP 헤더
  static Map<String, String> get headers => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  // GET 요청
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      print('API 요청: $baseUrl$endpoint'); // 디버그 로그
      final response = await http.get(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );
      print('API 응답 상태: ${response.statusCode}'); // 디버그 로그
      return _handleResponse(response);
    } catch (e) {
      print('API 오류: $e'); // 디버그 로그
      throw ApiException('네트워크 오류: $e');
    }
  }

  // POST 요청
  static Future<Map<String, dynamic>> post(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('네트워크 오류: $e');
    }
  }

  // PUT 요청
  static Future<Map<String, dynamic>> put(String endpoint, Map<String, dynamic> data) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
        body: jsonEncode(data),
      );
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('네트워크 오류: $e');
    }
  }

  // DELETE 요청
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl$endpoint'),
        headers: headers,
      );
      return _handleResponse(response);
    } catch (e) {
      throw ApiException('네트워크 오류: $e');
    }
  }

  // 응답 처리
  static Map<String, dynamic> _handleResponse(http.Response response) {
    final Map<String, dynamic> data = jsonDecode(response.body);
    
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return data;
    } else {
      throw ApiException(data['message'] ?? '서버 오류가 발생했습니다');
    }
  }

  // ==================== 레스토랑 API ====================
  
  // 레스토랑 정보 조회
  static Future<Map<String, dynamic>> getRestaurant() async {
    final response = await get('/restaurant');
    return response['data'];
  }

  // 레스토랑 정보 수정
  static Future<void> updateRestaurant(Map<String, dynamic> data) async {
    await put('/restaurant', data);
  }

  // 영업 상태 변경
  static Future<void> updateRestaurantStatus(bool isOpen) async {
    await put('/restaurant/status', {'isOpen': isOpen});
  }

  // ==================== 메뉴 API ====================
  
  // 메뉴 목록 조회
  static Future<List<Map<String, dynamic>>> getMenuItems([String? category]) async {
    String endpoint = '/menu';
    if (category != null) {
      endpoint += '?category=$category';
    }
    final response = await get(endpoint);
    return List<Map<String, dynamic>>.from(response['data']);
  }

  // 메뉴 추가
  static Future<Map<String, dynamic>> addMenuItem(Map<String, dynamic> data) async {
    final response = await post('/menu', data);
    return response['data'];
  }

  // 메뉴 수정
  static Future<void> updateMenuItem(String id, Map<String, dynamic> data) async {
    await put('/menu/$id', data);
  }

  // 메뉴 삭제
  static Future<void> deleteMenuItem(String id) async {
    await delete('/menu/$id');
  }

  // 품절 처리
  static Future<void> toggleSoldOut(String id, bool isSoldOut) async {
    await put('/menu/$id/sold-out', {'isSoldOut': isSoldOut});
  }

  // ==================== 주문 API ====================
  
  // 주문 목록 조회
  static Future<List<Map<String, dynamic>>> getOrders([String? status]) async {
    String endpoint = '/orders';
    if (status != null) {
      endpoint += '?status=$status';
    }
    final response = await get(endpoint);
    return List<Map<String, dynamic>>.from(response['data']);
  }

  // 주문 상세 조회
  static Future<Map<String, dynamic>> getOrderDetail(String id) async {
    final response = await get('/orders/$id');
    return response['data'];
  }

  // 주문 상태 변경
  static Future<void> updateOrderStatus(String id, String status) async {
    await put('/orders/$id/status', {'status': status});
  }

  // 진행 중인 주문 조회
  static Future<List<Map<String, dynamic>>> getActiveOrders() async {
    final response = await get('/orders/active/list');
    return List<Map<String, dynamic>>.from(response['data']);
  }

  // 일일 통계 조회
  static Future<Map<String, dynamic>> getDailyStats([String? date]) async {
    String endpoint = '/orders/statistics/daily';
    if (date != null) {
      endpoint += '?date=$date';
    }
    final response = await get(endpoint);
    return response['data'];
  }

  // 유저별 주문횟수 조회
  static Future<Map<String, dynamic>> getUserOrderCount(String userId) async {
    final response = await get('/orders/user/$userId/count');
    return response['data'];
  }

  // ==================== 리뷰 API ====================
  
  // 리뷰 목록 조회
  static Future<List<Map<String, dynamic>>> getReviews([int? rating]) async {
    String endpoint = '/reviews';
    if (rating != null) {
      endpoint += '?rating=$rating';
    }
    final response = await get(endpoint);
    return List<Map<String, dynamic>>.from(response['data']);
  }

  // 리뷰 답글 작성
  static Future<void> addReviewResponse(String reviewId, String content) async {
    await post('/reviews/$reviewId/response', {'content': content});
  }

  // 리뷰 통계 조회
  static Future<Map<String, dynamic>> getReviewStats() async {
    final response = await get('/reviews/statistics/summary');
    return response['data'];
  }
}

// API 예외 클래스
class ApiException implements Exception {
  final String message;
  
  ApiException(this.message);
  
  @override
  String toString() => 'ApiException: $message';
}
