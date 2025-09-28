import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../orders/providers/order_provider.dart';

class OperationalStatusWidget extends StatelessWidget {
  const OperationalStatusWidget({super.key});

  String _formatCurrency(double amount) {
    return '${amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}원';
  }

  String _formatTime(DateTime dateTime) {
    final hour = dateTime.hour;
    final minute = dateTime.minute;
    final period = hour >= 12 ? '오후' : '오전';
    final displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    return '$period ${displayHour.toString()}:${minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final now = DateTime.now();
        final todayOrders = orderProvider.todayOrders;
        final cancelledOrders = todayOrders.where((order) => order.isCancelled).toList();
        
        // 매출액 계산 (진행 중인 주문 포함)
        final totalRevenue = todayOrders.fold<double>(0.0, (sum, order) {
          if (!order.isCancelled) {
            return sum + order.finalAmount;
          }
          return sum;
        });
        
        // 주문 수 (진행 중인 주문 포함)
        final totalOrderCount = todayOrders.where((order) => !order.isCancelled).length;
        
        // 평균 주문 금액
        final averageAmount = totalOrderCount > 0 ? totalRevenue / totalOrderCount : 0.0;
        
        // 거절/취소 주문 금액
        final cancelledAmount = cancelledOrders.fold<double>(0.0, (sum, order) => sum + order.finalAmount);
        
        return Container(
          margin: const EdgeInsets.all(AppConstants.mediumPadding),
          padding: const EdgeInsets.all(AppConstants.mediumPadding),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 헤더: 오늘 현황 + 현재 시간
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    '오늘 현황',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  Text(
                    '${_formatTime(now)} 기준',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 20),
              
              // 매출액 (진행 중인 주문포함)
              _buildStatusItem(
                title: '매출액 (진행 중인 주문포함)',
                value: _formatCurrency(totalRevenue),
                valueStyle: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // 주문 수 (진행 중인 주문포함)
              _buildStatusItem(
                title: '주문 수 (진행 중인 주문포함)',
                value: '${totalOrderCount}건',
                valueStyle: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // 평균 주문 금액
              _buildStatusItem(
                title: '평균 주문 금액',
                value: _formatCurrency(averageAmount),
                valueStyle: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              
              const SizedBox(height: 16),
              
              // 거절/취소 주문
              _buildStatusItem(
                title: '거절/취소 주문',
                value: '${_formatCurrency(cancelledAmount)}, ${cancelledOrders.length}건',
                valueStyle: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              
              const SizedBox(height: 20),
              
              // 하단 안내 메시지
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '매일 오전 6시에 초기화 됩니다',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStatusItem({
    required String title,
    required String value,
    required TextStyle valueStyle,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.black87,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: valueStyle,
        ),
      ],
    );
  }
}