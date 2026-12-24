enum StatsRange {
  today,
  week,
  month,
  all;

  int sinceMillis({DateTime? now}) {
    if (this == StatsRange.all) return 0;
    final reference = now ?? DateTime.now();
    switch (this) {
      case StatsRange.today:
        return DateTime(
          reference.year,
          reference.month,
          reference.day,
        ).millisecondsSinceEpoch;
      case StatsRange.week:
        return DateTime(
          reference.year,
          reference.month,
          reference.day - 6,
        ).millisecondsSinceEpoch;
      case StatsRange.month:
        return DateTime(
          reference.year,
          reference.month,
          reference.day - 29,
        ).millisecondsSinceEpoch;
      case StatsRange.all:
        return 0;
    }
  }
}

class TimeSlotStats {
  final String slot;
  final int attempts;
  final int avoided;

  const TimeSlotStats({
    required this.slot,
    required this.attempts,
    required this.avoided,
  });

  String hoursLabel({bool use24Hour = false}) {
    if (use24Hour) {
      switch (slot) {
        case 'morning':
          return '06:00 – 12:00';
        case 'afternoon':
          return '12:00 – 18:00';
        case 'evening':
          return '18:00 – 00:00';
        default:
          return '00:00 – 06:00';
      }
    }
    switch (slot) {
      case 'morning':
        return '6 AM – 12 PM';
      case 'afternoon':
        return '12 PM – 6 PM';
      case 'evening':
        return '6 PM – 12 AM';
      default:
        return '12 AM – 6 AM';
    }
  }

  factory TimeSlotStats.fromMap(Map<dynamic, dynamic> map) {
    return TimeSlotStats(
      slot: map['slot']?.toString() ?? 'night',
      attempts: (map['attempts'] as num?)?.toInt() ?? 0,
      avoided: (map['avoided'] as num?)?.toInt() ?? 0,
    );
  }
}

class AppUsageStats {
  final String packageName;
  final String appName;
  final int avoidedCount;
  final int continuedCount;
  final int mindfulPauseMs;
  final int usageMs;
  final int limitRespectedCount;
  final int limitExtendedCount;

  const AppUsageStats({
    required this.packageName,
    required this.appName,
    required this.avoidedCount,
    required this.continuedCount,
    required this.mindfulPauseMs,
    required this.usageMs,
    required this.limitRespectedCount,
    required this.limitExtendedCount,
  });

  int get totalAttempts => avoidedCount + continuedCount;

  double get brakeRate =>
      totalAttempts == 0 ? 0.0 : avoidedCount / totalAttempts;

  factory AppUsageStats.fromMap(Map<dynamic, dynamic> map) {
    return AppUsageStats(
      packageName: map['packageName']?.toString() ?? '',
      appName: map['appName']?.toString() ?? '',
      avoidedCount: (map['avoidedCount'] as num?)?.toInt() ?? 0,
      continuedCount: (map['continuedCount'] as num?)?.toInt() ?? 0,
      mindfulPauseMs: (map['mindfulPauseMs'] as num?)?.toInt() ?? 0,
      usageMs: (map['usageMs'] as num?)?.toInt() ?? 0,
      limitRespectedCount: (map['limitRespectedCount'] as num?)?.toInt() ?? 0,
      limitExtendedCount: (map['limitExtendedCount'] as num?)?.toInt() ?? 0,
    );
  }
}

class MindfulStats {
  final int avoidedCount;
  final int continuedCount;
  final int mindfulPauseMs;
  final int appUsageMs;
  final int limitRespectedCount;
  final int limitExtendedCount;
  final int peakHour;
  final int peakHourAttempts;
  final List<TimeSlotStats> timeSlots;
  final List<AppUsageStats> apps;

  const MindfulStats({
    this.avoidedCount = 0,
    this.continuedCount = 0,
    this.mindfulPauseMs = 0,
    this.appUsageMs = 0,
    this.limitRespectedCount = 0,
    this.limitExtendedCount = 0,
    this.peakHour = -1,
    this.peakHourAttempts = 0,
    this.timeSlots = const [],
    this.apps = const [],
  });

  int get totalAttempts => avoidedCount + continuedCount;

  double get brakeRate =>
      totalAttempts == 0 ? 0.0 : avoidedCount / totalAttempts;

  int get totalLimitDecisions => limitRespectedCount + limitExtendedCount;

  double get limitRespectRate =>
      totalLimitDecisions == 0 ? 0.0 : limitRespectedCount / totalLimitDecisions;

  bool get hasActivity =>
      totalAttempts > 0 || appUsageMs > 0 || totalLimitDecisions > 0;

  factory MindfulStats.fromMap(Map<dynamic, dynamic> map) {
    final rawSlots = map['timeSlots'] as List<dynamic>? ?? const [];
    final rawApps = map['apps'] as List<dynamic>? ?? const [];

    return MindfulStats(
      avoidedCount: (map['avoidedCount'] as num?)?.toInt() ?? 0,
      continuedCount: (map['continuedCount'] as num?)?.toInt() ?? 0,
      mindfulPauseMs: (map['mindfulPauseMs'] as num?)?.toInt() ?? 0,
      appUsageMs: (map['appUsageMs'] as num?)?.toInt() ?? 0,
      limitRespectedCount: (map['limitRespectedCount'] as num?)?.toInt() ?? 0,
      limitExtendedCount: (map['limitExtendedCount'] as num?)?.toInt() ?? 0,
      peakHour: (map['peakHour'] as num?)?.toInt() ?? -1,
      peakHourAttempts: (map['peakHourAttempts'] as num?)?.toInt() ?? 0,
      timeSlots: rawSlots
          .whereType<Map<dynamic, dynamic>>()
          .map(TimeSlotStats.fromMap)
          .toList(),
      apps: rawApps
          .whereType<Map<dynamic, dynamic>>()
          .map(AppUsageStats.fromMap)
          .where((a) => a.packageName.isNotEmpty)
          .toList(),
    );
  }

  static String formatDuration(int durationMs) {
    final totalSeconds = (durationMs / 1000).round();
    if (totalSeconds <= 0) return '0s';
    if (totalSeconds < 60) return '${totalSeconds}s';
    final totalMinutes = totalSeconds ~/ 60;
    final remSeconds = totalSeconds % 60;
    if (totalMinutes < 60) {
      return remSeconds == 0 ? '${totalMinutes}m' : '${totalMinutes}m ${remSeconds}s';
    }
    final hours = totalMinutes ~/ 60;
    final remMinutes = totalMinutes % 60;
    return remMinutes == 0 ? '${hours}h' : '${hours}h ${remMinutes}m';
  }

  static String formatHour(int hour, {bool use24Hour = false}) {
    if (hour < 0 || hour > 23) return '';
    if (use24Hour) {
      return '${hour.toString().padLeft(2, '0')}:00';
    }
    if (hour == 0) return '12 AM';
    if (hour < 12) return '$hour AM';
    if (hour == 12) return '12 PM';
    return '${hour - 12} PM';
  }
}
