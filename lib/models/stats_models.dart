enum StatsRange {
  today,
  week,
  month,
  all;

  String get label {
    switch (this) {
      case StatsRange.today:
        return 'Today';
      case StatsRange.week:
        return '7 days';
      case StatsRange.month:
        return '30 days';
      case StatsRange.all:
        return 'All time';
    }
  }

  int sinceMillis() {
    if (this == StatsRange.all) return 0;
    final now = DateTime.now();
    final startOfToday = DateTime(now.year, now.month, now.day);
    switch (this) {
      case StatsRange.today:
        return startOfToday.millisecondsSinceEpoch;
      case StatsRange.week:
        return startOfToday
            .subtract(const Duration(days: 6))
            .millisecondsSinceEpoch;
      case StatsRange.month:
        return startOfToday
            .subtract(const Duration(days: 29))
            .millisecondsSinceEpoch;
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

  String get label {
    switch (slot) {
      case 'morning':
        return 'Morning';
      case 'afternoon':
        return 'Afternoon';
      case 'evening':
        return 'Evening';
      default:
        return 'Night';
    }
  }

  String get hoursLabel {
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

  static String formatHour(int hour) {
    if (hour < 0 || hour > 23) return '';
    if (hour == 0) return '12 AM';
    if (hour < 12) return '$hour AM';
    if (hour == 12) return '12 PM';
    return '${hour - 12} PM';
  }
}
