import 'package:flutter/material.dart';
import '../models/review.dart';

enum ReviewFilter { all, replied, notReplied }

class ReviewProvider extends ChangeNotifier {
  List<Review> _reviews = [];
  ReviewFilter _currentFilter = ReviewFilter.all;

  List<Review> get reviews {
    switch (_currentFilter) {
      case ReviewFilter.all:
        return _reviews;
      case ReviewFilter.replied:
        return _reviews.where((review) => review.hasReply).toList();
      case ReviewFilter.notReplied:
        return _reviews.where((review) => !review.hasReply).toList();
    }
  }

  ReviewFilter get currentFilter => _currentFilter;

  ReviewProvider() {
    _generateMockReviews();
  }

  // Mock 리뷰 데이터 생성
  void _generateMockReviews() {
    final now = DateTime.now();
    
    _reviews = [
      Review(
        id: 'rev_001',
        user: const ReviewUser(
          id: 'user_001',
          nickname: '김맛있어',
          profileImageUrl: 'https://i.pravatar.cc/100?img=1',
        ),
        orderId: 'order_001',
        orderedItems: const [
          OrderedMenuItem(
            menuId: 'menu_001',
            menuName: '김치찌개',
            quantity: 1,
            price: 9000,
          ),
          OrderedMenuItem(
            menuId: 'menu_002',
            menuName: '공기밥',
            quantity: 2,
            price: 1000,
          ),
        ],
        rating: 5,
        reviewText: '정말 맛있었어요! 김치찌개가 진짜 얼큰하고 맛있네요. 다음에도 또 주문할게요 😊',
        createdAt: now.subtract(const Duration(hours: 2)),
        reply: '맛있게 드셨다니 정말 기뻐요! 다음에도 맛있는 음식으로 준비하겠습니다 🙏',
        repliedAt: now.subtract(const Duration(hours: 1)),
      ),
      Review(
        id: 'rev_002',
        user: const ReviewUser(
          id: 'user_002',
          nickname: '밥도둑',
          profileImageUrl: 'https://i.pravatar.cc/100?img=2',
        ),
        orderId: 'order_002',
        orderedItems: const [
          OrderedMenuItem(
            menuId: 'menu_003',
            menuName: '순두부찌개',
            quantity: 1,
            price: 8500,
          ),
        ],
        rating: 4,
        reviewText: '순두부가 부드럽고 좋았어요. 다만 조금 더 매웠으면 좋겠어요.',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      Review(
        id: 'rev_003',
        user: const ReviewUser(
          id: 'user_003',
          nickname: '한식러버',
          profileImageUrl: 'https://i.pravatar.cc/100?img=3',
        ),
        orderId: 'order_003',
        orderedItems: const [
          OrderedMenuItem(
            menuId: 'menu_004',
            menuName: '제육볶음',
            quantity: 1,
            price: 12000,
          ),
          OrderedMenuItem(
            menuId: 'menu_005',
            menuName: '된장찌개',
            quantity: 1,
            price: 7000,
          ),
        ],
        rating: 5,
        reviewText: '제육볶음이 정말 맛있어요! 매운 정도도 딱 좋고, 된장찌개랑 같이 먹으니 완벽했습니다. 양도 푸짐해요 👍',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      Review(
        id: 'rev_004',
        user: const ReviewUser(
          id: 'user_004',
          nickname: '야식대장',
          profileImageUrl: 'https://i.pravatar.cc/100?img=4',
        ),
        orderId: 'order_004',
        orderedItems: const [
          OrderedMenuItem(
            menuId: 'menu_006',
            menuName: '치킨',
            quantity: 1,
            price: 18000,
          ),
        ],
        rating: 3,
        reviewText: '치킨이 좀 딱딱했어요. 다음에는 더 바삭하게 해주세요.',
        createdAt: now.subtract(const Duration(days: 1, hours: 3)),
      ),
      Review(
        id: 'rev_005',
        user: const ReviewUser(
          id: 'user_005',
          nickname: '홍길동',
          profileImageUrl: 'https://i.pravatar.cc/100?img=5',
        ),
        orderId: 'order_005',
        orderedItems: const [
          OrderedMenuItem(
            menuId: 'menu_007',
            menuName: '비빔냉면',
            quantity: 1,
            price: 9500,
          ),
          OrderedMenuItem(
            menuId: 'menu_008',
            menuName: '만두',
            quantity: 1,
            price: 5000,
          ),
        ],
        rating: 4,
        reviewText: '비빔냉면 맛있어요! 면발이 쫄깃하고 양념이 딱 좋네요. 만두도 바삭바삭해서 좋았습니다.',
        createdAt: now.subtract(const Duration(days: 2)),
        reply: '좋은 리뷰 감사합니다! 항상 신선한 재료로 정성껏 만들고 있어요 😊',
        repliedAt: now.subtract(const Duration(days: 1, hours: 20)),
      ),
      Review(
        id: 'rev_006',
        user: const ReviewUser(
          id: 'user_006',
          nickname: '맛집탐험가',
          profileImageUrl: 'https://i.pravatar.cc/100?img=6',
        ),
        orderId: 'order_006',
        orderedItems: const [
          OrderedMenuItem(
            menuId: 'menu_009',
            menuName: '떡볶이',
            quantity: 2,
            price: 4500,
          ),
        ],
        rating: 5,
        reviewText: '떡볶이 진짜 맛있어요! 매콤달콤하고 떡도 쫄깃해서 너무 좋아요. 양도 많아서 둘이서 배불리 먹었습니다 ❤️',
        createdAt: now.subtract(const Duration(days: 3)),
      ),
    ];

    // 최신순으로 정렬
    _reviews.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  // 답글 추가/수정
  Future<void> addReply(String reviewId, String replyText) async {
    final reviewIndex = _reviews.indexWhere((review) => review.id == reviewId);
    
    if (reviewIndex != -1) {
      _reviews[reviewIndex] = _reviews[reviewIndex].copyWith(
        reply: replyText.trim(),
        repliedAt: DateTime.now(),
      );
      
      notifyListeners();
    }
  }

  // 답글 삭제
  Future<void> removeReply(String reviewId) async {
    final reviewIndex = _reviews.indexWhere((review) => review.id == reviewId);
    
    if (reviewIndex != -1) {
      _reviews[reviewIndex] = _reviews[reviewIndex].copyWith(
        reply: null,
        repliedAt: null,
      );
      
      notifyListeners();
    }
  }

  // 평균 평점 계산
  double get averageRating {
    if (_reviews.isEmpty) return 0.0;
    final totalRating = _reviews.fold(0, (sum, review) => sum + review.rating);
    return totalRating / _reviews.length;
  }

  // 답글 달린 리뷰 개수
  int get repliedReviewsCount => _reviews.where((review) => review.hasReply).length;

  // 미답변 리뷰 개수
  int get notRepliedReviewsCount => _reviews.where((review) => !review.hasReply).length;

  // 전체 리뷰 개수
  int get totalReviewsCount => _reviews.length;

  // 특정 평점의 리뷰 개수
  int getReviewsCountByRating(int rating) {
    return _reviews.where((review) => review.rating == rating).length;
  }

  // 필터 설정
  void setFilter(ReviewFilter filter) {
    if (_currentFilter != filter) {
      _currentFilter = filter;
      notifyListeners();
    }
  }
}
