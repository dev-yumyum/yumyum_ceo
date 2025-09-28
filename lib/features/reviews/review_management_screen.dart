import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'models/review.dart';
import 'providers/review_provider.dart';
import '../../services/api_service.dart';

class ReviewManagementScreen extends StatelessWidget {
  const ReviewManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 1,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '리뷰 관리',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: Consumer<ReviewProvider>(
        builder: (context, reviewProvider, child) {
          final reviews = reviewProvider.reviews;
          
          if (reviews.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.rate_review, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    '아직 리뷰가 없습니다',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '고객들의 리뷰가 등록되면 여기에서 확인할 수 있어요',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // 리뷰 통계 헤더
              _buildReviewStats(reviewProvider),
              
              // 리뷰 목록
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: reviews.length,
                  itemBuilder: (context, index) {
                    final review = reviews[index];
                    return _ReviewCard(
                      review: review,
                      onReplySubmitted: (replyText) {
                        reviewProvider.addReply(review.id, replyText);
                      },
                      onReplyDeleted: () {
                        reviewProvider.removeReply(review.id);
                      },
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildReviewStats(ReviewProvider reviewProvider) {
    return Container(
      margin: const EdgeInsets.all(16),
      child: Row(
        children: [
          // 평균별점
          Expanded(
            child: _buildStatCard(
              title: '평균별점',
              value: reviewProvider.averageRating.toStringAsFixed(1),
              subtitle: '⭐' * reviewProvider.averageRating.round(),
              color: Colors.orange,
              onTap: () => reviewProvider.setFilter(ReviewFilter.all),
              isSelected: reviewProvider.currentFilter == ReviewFilter.all,
            ),
          ),
          const SizedBox(width: 8),
          
          // 전체리뷰
          Expanded(
            child: _buildStatCard(
              title: '전체리뷰',
              value: '${reviewProvider.totalReviewsCount}',
              subtitle: '리뷰',
              color: Colors.blue,
              onTap: () => reviewProvider.setFilter(ReviewFilter.all),
              isSelected: reviewProvider.currentFilter == ReviewFilter.all,
            ),
          ),
          const SizedBox(width: 8),
          
          // 답변리뷰
          Expanded(
            child: _buildStatCard(
              title: '답변리뷰',
              value: '${reviewProvider.repliedReviewsCount}',
              subtitle: '개',
              color: Colors.green,
              onTap: () => reviewProvider.setFilter(ReviewFilter.replied),
              isSelected: reviewProvider.currentFilter == ReviewFilter.replied,
            ),
          ),
          const SizedBox(width: 8),
          
          // 미답변리뷰
          Expanded(
            child: _buildStatCard(
              title: '미답변리뷰',
              value: '${reviewProvider.notRepliedReviewsCount}',
              subtitle: '개',
              color: Colors.red,
              onTap: () => reviewProvider.setFilter(ReviewFilter.notReplied),
              isSelected: reviewProvider.currentFilter == ReviewFilter.notReplied,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
    required bool isSelected,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.1) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color : Colors.grey[200]!,
            width: isSelected ? 2 : 1,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              spreadRadius: 1,
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        height: 110, // 고정 높이 설정
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center, // 중앙 정렬
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: isSelected ? color : Colors.grey[600],
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center, // 텍스트 중앙 정렬
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isSelected ? color : color,
              ),
              textAlign: TextAlign.center, // 텍스트 중앙 정렬
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 10,
                color: isSelected ? color : Colors.grey[500],
              ),
              textAlign: TextAlign.center, // 텍스트 중앙 정렬
              maxLines: 2, // 별점이 길어질 경우를 위해 최대 2줄
              overflow: TextOverflow.ellipsis, // 넘치면 생략
            ),
          ],
        ),
      ),
    );
  }
}

class _ReviewCard extends StatefulWidget {
  final Review review;
  final Function(String) onReplySubmitted;
  final VoidCallback onReplyDeleted;

  const _ReviewCard({
    required this.review,
    required this.onReplySubmitted,
    required this.onReplyDeleted,
  });

  @override
  State<_ReviewCard> createState() => _ReviewCardState();
}

class _ReviewCardState extends State<_ReviewCard> {
  final TextEditingController _replyController = TextEditingController();
  bool _isSubmitting = false;
  int? _userOrderCount;
  bool _isLoadingOrderCount = true;

  @override
  void initState() {
    super.initState();
    if (widget.review.hasReply) {
      _replyController.text = widget.review.reply!;
    }
    _loadUserOrderCount();
  }

  Future<void> _loadUserOrderCount() async {
    try {
      final orderData = await ApiService.getUserOrderCount(widget.review.user.id);
      if (mounted) {
        setState(() {
          _userOrderCount = orderData['orderCount'] ?? 0;
          _isLoadingOrderCount = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _userOrderCount = 0; // 오류시 0으로 기본값
          _isLoadingOrderCount = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _replyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            spreadRadius: 1,
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 프로필 (유저 정보, 날짜, 평점)
          _buildReviewHeader(),
          
          const Divider(height: 1),
          
          // 리뷰 사진
          _buildReviewImages(),
          
          // 리뷰 내용
          _buildReviewContent(),
          
          const Divider(height: 1),
          
          // 주문 내역
          _buildOrderInfo(),
          
          const Divider(height: 1),
          
          // 기존 답글 (있는 경우에만)
          if (widget.review.hasReply) _buildExistingReply(),
          
          // 사장님 답글 입력란 (항상 표시)
          _buildReplyInputField(),
        ],
      ),
    );
  }

  Widget _buildReviewHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          // 프로필 이미지
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.grey[200],
            backgroundImage: widget.review.user.profileImageUrl != null
                ? NetworkImage(widget.review.user.profileImageUrl!)
                : null,
            child: widget.review.user.profileImageUrl == null
                ? Icon(Icons.person, color: Colors.grey[600], size: 28)
                : null,
          ),
          
          const SizedBox(width: 12),
          
          // 유저명과 날짜
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      widget.review.user.nickname,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 평점 표시
                    Text(
                      widget.review.starDisplay,
                      style: const TextStyle(fontSize: 14),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      DateFormat('yyyy년 M월 d일 HH:mm').format(widget.review.createdAt),
                      style: TextStyle(
                        fontSize: 13,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // 주문횟수 표시
                    if (_isLoadingOrderCount)
                      SizedBox(
                        width: 12,
                        height: 12,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.grey[400],
                        ),
                      )
                    else
                      Text(
                        '주문횟수 ${_userOrderCount ?? 0}개',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewImages() {
    // Mock 이미지 데이터 (실제로는 review 모델에서 가져와야 함)
    final List<String> mockImages = [
      'https://via.placeholder.com/200x200?text=Food+1',
      'https://via.placeholder.com/200x200?text=Food+2',
    ];

    if (mockImages.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.camera_alt, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 6),
              const Text(
                '리뷰 사진',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 120,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: mockImages.length,
              itemBuilder: (context, index) {
                return Container(
                  margin: EdgeInsets.only(right: index < mockImages.length - 1 ? 12 : 0),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      mockImages[index],
                      width: 120,
                      height: 120,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          width: 120,
                          height: 120,
                          decoration: BoxDecoration(
                            color: Colors.grey[200],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey[400],
                            size: 40,
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderInfo() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.grey[50],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.restaurant_menu, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 6),
              const Text(
                '주문 메뉴',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...widget.review.orderedItems.map((item) => Padding(
            padding: const EdgeInsets.symmetric(vertical: 2),
            child: Row(
              children: [
                Text(
                  '• ${item.menuName}',
                  style: const TextStyle(
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
                Text(
                  ' x${item.quantity}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
                const Spacer(),
                Text(
                  '${_formatPrice(item.price.toInt())}원',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: Colors.black87,
                  ),
                ),
              ],
            ),
          )).toList(),
        ],
      ),
    );
  }

  Widget _buildReviewContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.chat_bubble_outline, size: 16, color: Colors.grey[600]),
              const SizedBox(width: 6),
              const Text(
                '리뷰',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.review.reviewText,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.black87,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExistingReply() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.orange[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.orange[200]!, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.store, size: 16, color: Colors.orange[700]),
              const SizedBox(width: 6),
              Text(
                '사장님 답글',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Colors.orange[700],
                ),
              ),
              const Spacer(),
              if (widget.review.repliedAt != null)
                Text(
                  DateFormat('M/d HH:mm').format(widget.review.repliedAt!),
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            widget.review.reply!,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReplyInputField() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.store, size: 16, color: Colors.orange[700]),
              const SizedBox(width: 6),
              Text(
                '사장님 답글',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.orange[700],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _replyController,
            maxLines: 4,
            decoration: InputDecoration(
              hintText: widget.review.hasReply 
                  ? '답글을 수정해주세요...' 
                  : '고객에게 정중하고 친근한 답글을 작성해주세요...',
              hintStyle: TextStyle(color: Colors.grey[400], fontSize: 14),
              filled: true,
              fillColor: Colors.orange[50],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.orange[200]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.orange[200]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.orange[400]!, width: 2),
              ),
              contentPadding: const EdgeInsets.all(16),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    setState(() {
                      if (widget.review.hasReply) {
                        _replyController.text = widget.review.reply!;
                      } else {
                        _replyController.clear();
                      }
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.grey[400]!),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text(
                    '취소',
                    style: TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _isSubmitting || _replyController.text.trim().isEmpty
                      ? null
                      : _submitReply,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          widget.review.hasReply ? '수정' : '저장',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }



  Future<void> _submitReply() async {
    if (_replyController.text.trim().isEmpty) return;

    setState(() {
      _isSubmitting = true;
    });

    try {
      await widget.onReplySubmitted(_replyController.text.trim());
      
      setState(() {
        _isSubmitting = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(widget.review.hasReply ? '답글이 수정되었습니다.' : '답글이 등록되었습니다.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _isSubmitting = false;
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('답글 저장에 실패했습니다. 다시 시도해주세요.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
  }
}

