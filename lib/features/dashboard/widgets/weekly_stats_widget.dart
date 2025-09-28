import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_colors.dart';
import '../../../shared/models/statistics.dart';
import '../../orders/providers/order_provider.dart';

class WeeklyStatsWidget extends StatelessWidget {
  const WeeklyStatsWidget({super.key});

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
        final weeklyStats = orderProvider.getWeeklyStatistics();
        
        return Card(
          elevation: 4,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.mediumBorderRadius),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.mediumPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 헤더
                Row(
                  children: [
                    Icon(
                      Icons.calendar_today,
                      color: Theme.of(context).colorScheme.primary,
                      size: 24,
                    ),
                    const SizedBox(width: AppConstants.smallPadding),
                    Text(
                      '기간조회 (주간)',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      weeklyStats.periodString,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.grey600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.mediumPadding),
                const Divider(),
                const SizedBox(height: AppConstants.mediumPadding),
                
                // 주요 통계
                Row(
                  children: [
                    Expanded(
                      child: _StatItem(
                        title: '주문수락률',
                        value: '${weeklyStats.acceptanceRate.toStringAsFixed(1)}%',
                        subtitle: '${weeklyStats.completedOrders}/${weeklyStats.totalOrders}건',
                        color: AppColors.success,
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 60,
                      color: AppColors.grey300,
                    ),
                    Expanded(
                      child: _StatItem(
                        title: '총 주문건',
                        value: '${weeklyStats.totalOrders}건',
                        subtitle: '완료 ${weeklyStats.completedOrders}건',
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppConstants.mediumPadding),
                
                // 주간 수익
                Container(
                  padding: const EdgeInsets.all(AppConstants.mediumPadding),
                  decoration: BoxDecoration(
                    color: AppColors.info.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(AppConstants.mediumBorderRadius),
                    border: Border.all(color: AppColors.info.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.trending_up,
                        color: AppColors.info,
                        size: 24,
                      ),
                      const SizedBox(width: AppConstants.mediumPadding),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '주간 총 매출',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: AppColors.info,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatCurrency(weeklyStats.totalRevenue),
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                color: AppColors.info,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppConstants.mediumPadding),
                
                // 일별 통계 차트
                Text(
                  '일별 주문 현황',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppConstants.mediumPadding),
                _WeeklyChart(weeklyStats: weeklyStats),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final String title;
  final String value;
  final String subtitle;
  final Color color;

  const _StatItem({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppColors.grey600,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppConstants.smallPadding),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: color,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.grey500,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  final WeeklyStatistics weeklyStats;

  const _WeeklyChart({required this.weeklyStats});

  @override
  Widget build(BuildContext context) {
    final maxOrders = weeklyStats.dailyStats.isEmpty
        ? 1
        : weeklyStats.dailyStats
            .map((stat) => stat.totalOrders)
            .reduce((a, b) => a > b ? a : b)
            .toDouble();
    
    return Container(
      height: 120,
      padding: const EdgeInsets.all(AppConstants.smallPadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: weeklyStats.dailyStats.map((dailyStat) {
          final height = maxOrders == 0 ? 0.0 : (dailyStat.totalOrders / maxOrders) * 80;
          
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    '${dailyStat.totalOrders}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    width: double.infinity,
                    height: height,
                    decoration: BoxDecoration(
                      color: dailyStat.totalOrders == 0
                          ? AppColors.grey300
                          : AppColors.primary.withValues(alpha: 0.8),
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(4),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    dailyStat.dayOfWeek,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
