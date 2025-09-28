class OperatingHours {
  final bool is24Hours;
  final List<DailyOperatingHours> dailyHours;
  final List<RegularHoliday> regularHolidays;
  final List<TemporaryHoliday> temporaryHolidays;

  const OperatingHours({
    required this.is24Hours,
    required this.dailyHours,
    required this.regularHolidays,
    required this.temporaryHolidays,
  });

  OperatingHours copyWith({
    bool? is24Hours,
    List<DailyOperatingHours>? dailyHours,
    List<RegularHoliday>? regularHolidays,
    List<TemporaryHoliday>? temporaryHolidays,
  }) {
    return OperatingHours(
      is24Hours: is24Hours ?? this.is24Hours,
      dailyHours: dailyHours ?? this.dailyHours,
      regularHolidays: regularHolidays ?? this.regularHolidays,
      temporaryHolidays: temporaryHolidays ?? this.temporaryHolidays,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'is24Hours': is24Hours,
      'dailyHours': dailyHours.map((x) => x.toJson()).toList(),
      'regularHolidays': regularHolidays.map((x) => x.toJson()).toList(),
      'temporaryHolidays': temporaryHolidays.map((x) => x.toJson()).toList(),
    };
  }

  factory OperatingHours.fromJson(Map<String, dynamic> json) {
    return OperatingHours(
      is24Hours: json['is24Hours'],
      dailyHours: List<DailyOperatingHours>.from(
        json['dailyHours']?.map((x) => DailyOperatingHours.fromJson(x)) ?? [],
      ),
      regularHolidays: List<RegularHoliday>.from(
        json['regularHolidays']?.map((x) => RegularHoliday.fromJson(x)) ?? [],
      ),
      temporaryHolidays: List<TemporaryHoliday>.from(
        json['temporaryHolidays']?.map((x) => TemporaryHoliday.fromJson(x)) ?? [],
      ),
    );
  }
}

class DailyOperatingHours {
  final int dayOfWeek; // 0: 월요일, 1: 화요일, ..., 6: 일요일
  final OperatingTime openTime;
  final OperatingTime closeTime;
  final bool isClosed; // 휴무 여부

  const DailyOperatingHours({
    required this.dayOfWeek,
    required this.openTime,
    required this.closeTime,
    this.isClosed = false,
  });

  String get dayName {
    const days = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];
    return days[dayOfWeek];
  }

  DailyOperatingHours copyWith({
    int? dayOfWeek,
    OperatingTime? openTime,
    OperatingTime? closeTime,
    bool? isClosed,
  }) {
    return DailyOperatingHours(
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      openTime: openTime ?? this.openTime,
      closeTime: closeTime ?? this.closeTime,
      isClosed: isClosed ?? this.isClosed,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'dayOfWeek': dayOfWeek,
      'openTime': {
        'hour': openTime.hour,
        'minute': openTime.minute,
      },
      'closeTime': {
        'hour': closeTime.hour,
        'minute': closeTime.minute,
      },
      'isClosed': isClosed,
    };
  }

  factory DailyOperatingHours.fromJson(Map<String, dynamic> json) {
    return DailyOperatingHours(
      dayOfWeek: json['dayOfWeek'],
      openTime: OperatingTime(
        hour: json['openTime']['hour'],
        minute: json['openTime']['minute'],
      ),
      closeTime: OperatingTime(
        hour: json['closeTime']['hour'],
        minute: json['closeTime']['minute'],
      ),
      isClosed: json['isClosed'] ?? false,
    );
  }
}

class RegularHoliday {
  final int weekOfMonth; // 1: 첫째주, 2: 둘째주, 3: 셋째주, 4: 넷째주
  final int dayOfWeek; // 0: 월요일, 1: 화요일, ..., 6: 일요일
  final String description;

  const RegularHoliday({
    required this.weekOfMonth,
    required this.dayOfWeek,
    required this.description,
  });

  String get weekName {
    const weeks = ['', '첫째주', '둘째주', '셋째주', '넷째주'];
    return weeks[weekOfMonth];
  }

  String get dayName {
    const days = ['월요일', '화요일', '수요일', '목요일', '금요일', '토요일', '일요일'];
    return days[dayOfWeek];
  }

  RegularHoliday copyWith({
    int? weekOfMonth,
    int? dayOfWeek,
    String? description,
  }) {
    return RegularHoliday(
      weekOfMonth: weekOfMonth ?? this.weekOfMonth,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'weekOfMonth': weekOfMonth,
      'dayOfWeek': dayOfWeek,
      'description': description,
    };
  }

  factory RegularHoliday.fromJson(Map<String, dynamic> json) {
    return RegularHoliday(
      weekOfMonth: json['weekOfMonth'],
      dayOfWeek: json['dayOfWeek'],
      description: json['description'],
    );
  }
}

class TemporaryHoliday {
  final DateTime date;
  final String description;

  const TemporaryHoliday({
    required this.date,
    required this.description,
  });

  TemporaryHoliday copyWith({
    DateTime? date,
    String? description,
  }) {
    return TemporaryHoliday(
      date: date ?? this.date,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'date': date.toIso8601String(),
      'description': description,
    };
  }

  factory TemporaryHoliday.fromJson(Map<String, dynamic> json) {
    return TemporaryHoliday(
      date: DateTime.parse(json['date']),
      description: json['description'],
    );
  }
}

class OperatingTime {
  final int hour;
  final int minute;

  const OperatingTime({required this.hour, required this.minute});

  String get formatted {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  OperatingTime copyWith({int? hour, int? minute}) {
    return OperatingTime(
      hour: hour ?? this.hour,
      minute: minute ?? this.minute,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is OperatingTime && runtimeType == other.runtimeType && hour == other.hour && minute == other.minute;

  @override
  int get hashCode => hour.hashCode ^ minute.hashCode;

  @override
  String toString() => formatted;
}
