class DailyStatistics {
  final DateTime date;
  final int totalOrders;
  final int completedOrders;
  final int cancelledOrders;
  final double totalRevenue;
  final double cancelledAmount;
  final double acceptanceRate;

  const DailyStatistics({
    required this.date,
    required this.totalOrders,
    required this.completedOrders,
    required this.cancelledOrders,
    required this.totalRevenue,
    required this.cancelledAmount,
    required this.acceptanceRate,
  });

  double get pendingRevenue => totalRevenue - cancelledAmount;
  
  String get formattedDate => '${date.month}/${date.day}';
  
  String get dayOfWeek {
    const days = ['월', '화', '수', '목', '금', '토', '일'];
    return days[date.weekday - 1];
  }

  factory DailyStatistics.empty(DateTime date) => DailyStatistics(
    date: date,
    totalOrders: 0,
    completedOrders: 0,
    cancelledOrders: 0,
    totalRevenue: 0,
    cancelledAmount: 0,
    acceptanceRate: 0,
  );

  Map<String, dynamic> toJson() => {
    'date': date.toIso8601String(),
    'totalOrders': totalOrders,
    'completedOrders': completedOrders,
    'cancelledOrders': cancelledOrders,
    'totalRevenue': totalRevenue,
    'cancelledAmount': cancelledAmount,
    'acceptanceRate': acceptanceRate,
  };

  factory DailyStatistics.fromJson(Map<String, dynamic> json) => DailyStatistics(
    date: DateTime.parse(json['date']),
    totalOrders: json['totalOrders'] ?? 0,
    completedOrders: json['completedOrders'] ?? 0,
    cancelledOrders: json['cancelledOrders'] ?? 0,
    totalRevenue: (json['totalRevenue'] ?? 0.0).toDouble(),
    cancelledAmount: (json['cancelledAmount'] ?? 0.0).toDouble(),
    acceptanceRate: (json['acceptanceRate'] ?? 0.0).toDouble(),
  );
}

class WeeklyStatistics {
  final DateTime startDate;
  final DateTime endDate;
  final List<DailyStatistics> dailyStats;

  const WeeklyStatistics({
    required this.startDate,
    required this.endDate,
    required this.dailyStats,
  });

  int get totalOrders => dailyStats.fold(0, (sum, stat) => sum + stat.totalOrders);
  
  int get completedOrders => dailyStats.fold(0, (sum, stat) => sum + stat.completedOrders);
  
  int get cancelledOrders => dailyStats.fold(0, (sum, stat) => sum + stat.cancelledOrders);
  
  double get totalRevenue => dailyStats.fold(0, (sum, stat) => sum + stat.totalRevenue);
  
  double get cancelledAmount => dailyStats.fold(0, (sum, stat) => sum + stat.cancelledAmount);
  
  double get acceptanceRate {
    if (totalOrders == 0) return 0;
    return (completedOrders / totalOrders) * 100;
  }

  double get pendingRevenue => totalRevenue - cancelledAmount;

  String get periodString => '${startDate.month}/${startDate.day} ~ ${endDate.month}/${endDate.day}';

  Map<String, dynamic> toJson() => {
    'startDate': startDate.toIso8601String(),
    'endDate': endDate.toIso8601String(),
    'dailyStats': dailyStats.map((stat) => stat.toJson()).toList(),
  };

  factory WeeklyStatistics.fromJson(Map<String, dynamic> json) => WeeklyStatistics(
    startDate: DateTime.parse(json['startDate']),
    endDate: DateTime.parse(json['endDate']),
    dailyStats: (json['dailyStats'] as List<dynamic>? ?? [])
        .map((stat) => DailyStatistics.fromJson(stat))
        .toList(),
  );
}
