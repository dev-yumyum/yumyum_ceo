import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/logger.dart';
import '../../orders/providers/order_provider.dart';

class TodayStatsWidget extends StatelessWidget {
  const TodayStatsWidget({super.key});

  String _formatCurrency(double amount) {
    return '${amount.toStringAsFixed(0).replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    )}원';
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        return Column(
          children: [
            // 투데이 오더 & 취소된 주문
            Row(
              children: [
                // 투데이 오더
                Expanded(
                  child: _StatsCard(
                    title: '투데이 오더',
                    icon: Icons.shopping_bag,
                    iconColor: AppColors.primary,
                    backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                    mainValue: '${orderProvider.todayCompletedOrders}건',
                    subValue: _formatCurrency(orderProvider.todayTotalAmount),
                    onTap: () {
                      Logger.info('투데이 오더 클릭');
                      _showOrderDetails(context, '투데이 오더', orderProvider.todayCompletedOrders, orderProvider.todayTotalAmount);
                    },
                  ),
                ),
                const SizedBox(width: AppConstants.mediumPadding),
                
                // 취소된 주문
                Expanded(
                  child: _StatsCard(
                    title: '취소된 주문',
                    icon: Icons.cancel,
                    iconColor: AppColors.error,
                    backgroundColor: AppColors.error.withValues(alpha: 0.1),
                    mainValue: '${orderProvider.todayCancelledOrders}건',
                    subValue: _formatCurrency(orderProvider.todayCancelledAmount),
                    onTap: () {
                      Logger.info('취소된 주문 클릭');
                      _showOrderDetails(context, '취소된 주문', orderProvider.todayCancelledOrders, orderProvider.todayCancelledAmount);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.mediumPadding),
            
            // 입금예정금액
            _StatsCard(
              title: '입금예정금액',
              icon: Icons.account_balance_wallet,
              iconColor: AppColors.success,
              backgroundColor: AppColors.success.withValues(alpha: 0.1),
              mainValue: _formatCurrency(orderProvider.pendingRevenue),
              subValue: '완료된 주문 기준',
              isFullWidth: true,
              onTap: () {
                Logger.info('입금예정금액 클릭');
                _showRevenueDetails(context, orderProvider);
              },
            ),
          ],
        );
      },
    );
  }

  void _showOrderDetails(BuildContext context, String title, int count, double amount) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('주문 건수: $count건'),
            const SizedBox(height: 8),
            Text('총 금액: ${_formatCurrency(amount)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }

  void _showRevenueDetails(BuildContext context, OrderProvider orderProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('입금예정금액 상세'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('완료된 주문: ${orderProvider.todayCompletedOrders}건'),
            Text('총 주문금액: ${_formatCurrency(orderProvider.todayTotalAmount)}'),
            const Divider(),
            Text(
              '입금예정금액: ${_formatCurrency(orderProvider.pendingRevenue)}',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '* 결제 완료된 주문만 포함됩니다.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('확인'),
          ),
        ],
      ),
    );
  }
}

class _StatsCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color iconColor;
  final Color backgroundColor;
  final String mainValue;
  final String subValue;
  final bool isFullWidth;
  final VoidCallback? onTap;

  const _StatsCard({
    required this.title,
    required this.icon,
    required this.iconColor,
    required this.backgroundColor,
    required this.mainValue,
    required this.subValue,
    this.isFullWidth = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppConstants.mediumBorderRadius),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.mediumBorderRadius),
        child: Container(
          padding: const EdgeInsets.all(AppConstants.mediumPadding),
          width: isFullWidth ? double.infinity : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppConstants.smallPadding),
                    decoration: BoxDecoration(
                      color: backgroundColor,
                      borderRadius: BorderRadius.circular(AppConstants.smallBorderRadius),
                    ),
                    child: Icon(
                      icon,
                      color: iconColor,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: AppConstants.smallPadding),
                  Expanded(
                    child: Text(
                      title,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.grey600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.mediumPadding),
              Text(
                mainValue,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: iconColor,
                ),
              ),
              const SizedBox(height: AppConstants.smallPadding),
              Text(
                subValue,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.grey500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
