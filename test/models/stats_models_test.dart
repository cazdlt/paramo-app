import 'package:flutter_test/flutter_test.dart';
import 'package:paramo/models/stats_models.dart';

void main() {
  group('StatsRange.sinceMillis', () {
    test('returns 0 for all', () {
      expect(StatsRange.all.sinceMillis(now: DateTime(2026, 6, 15, 14, 30)), 0);
    });

    test('computes local midnight boundaries using calendar days', () {
      final now = DateTime(2026, 3, 10, 18, 45, 12);

      expect(
        StatsRange.today.sinceMillis(now: now),
        DateTime(2026, 3, 10).millisecondsSinceEpoch,
      );
      expect(
        StatsRange.week.sinceMillis(now: now),
        DateTime(2026, 3, 4).millisecondsSinceEpoch,
      );
      expect(
        StatsRange.month.sinceMillis(now: now),
        DateTime(2026, 2, 9).millisecondsSinceEpoch,
      );
    });
  });

  group('MindfulStats', () {
    test('fromMap parses fields and filters empty package names', () {
      final stats = MindfulStats.fromMap({
        'avoidedCount': 6,
        'continuedCount': 4,
        'mindfulPauseMs': 55000,
        'appUsageMs': 180000,
        'limitRespectedCount': 3,
        'limitExtendedCount': 1,
        'peakHour': 21,
        'peakHourAttempts': 5,
        'timeSlots': [
          {'slot': 'evening', 'attempts': 5, 'avoided': 3},
        ],
        'apps': [
          {
            'packageName': 'com.example.social',
            'appName': 'Social',
            'avoidedCount': 6,
            'continuedCount': 4,
            'mindfulPauseMs': 55000,
            'usageMs': 180000,
            'limitRespectedCount': 3,
            'limitExtendedCount': 1,
          },
          {
            'packageName': '',
            'appName': 'Ignored',
            'avoidedCount': 1,
            'continuedCount': 0,
          },
        ],
      });

      expect(stats.totalAttempts, 10);
      expect(stats.brakeRate, closeTo(0.6, 0.0001));
      expect(stats.totalLimitDecisions, 4);
      expect(stats.limitRespectRate, closeTo(0.75, 0.0001));
      expect(stats.peakHour, 21);
      expect(stats.peakHourAttempts, 5);
      expect(stats.hasActivity, isTrue);
      expect(stats.timeSlots, hasLength(1));
      expect(stats.apps, hasLength(1));
      expect(stats.apps.first.packageName, 'com.example.social');
      expect(stats.apps.first.brakeRate, closeTo(0.6, 0.0001));
    });

    test('handles zero totals safely', () {
      const stats = MindfulStats();
      expect(stats.totalAttempts, 0);
      expect(stats.brakeRate, 0.0);
      expect(stats.totalLimitDecisions, 0);
      expect(stats.limitRespectRate, 0.0);
      expect(stats.hasActivity, isFalse);
    });

    test('formatDuration formats seconds, minutes, and hours', () {
      expect(MindfulStats.formatDuration(0), '0s');
      expect(MindfulStats.formatDuration(400), '0s');
      expect(MindfulStats.formatDuration(5000), '5s');
      expect(MindfulStats.formatDuration(60000), '1m');
      expect(MindfulStats.formatDuration(95000), '1m 35s');
      expect(MindfulStats.formatDuration(3600000), '1h');
      expect(MindfulStats.formatDuration(5400000), '1h 30m');
    });

    test('formatHour supports 12h and 24h formats', () {
      expect(MindfulStats.formatHour(-1), '');
      expect(MindfulStats.formatHour(24), '');

      expect(MindfulStats.formatHour(0), '12 AM');
      expect(MindfulStats.formatHour(9), '9 AM');
      expect(MindfulStats.formatHour(12), '12 PM');
      expect(MindfulStats.formatHour(19), '7 PM');

      expect(MindfulStats.formatHour(0, use24Hour: true), '00:00');
      expect(MindfulStats.formatHour(9, use24Hour: true), '09:00');
      expect(MindfulStats.formatHour(12, use24Hour: true), '12:00');
      expect(MindfulStats.formatHour(19, use24Hour: true), '19:00');
    });
  });

  group('TimeSlotStats.hoursLabel', () {
    test('supports 12h and 24h labels', () {
      const morning = TimeSlotStats(slot: 'morning', attempts: 2, avoided: 1);
      const afternoon = TimeSlotStats(
        slot: 'afternoon',
        attempts: 1,
        avoided: 0,
      );
      const evening = TimeSlotStats(slot: 'evening', attempts: 3, avoided: 2);
      const night = TimeSlotStats(slot: 'night', attempts: 0, avoided: 0);

      expect(morning.hoursLabel(), '6 AM – 12 PM');
      expect(afternoon.hoursLabel(), '12 PM – 6 PM');
      expect(evening.hoursLabel(), '6 PM – 12 AM');
      expect(night.hoursLabel(), '12 AM – 6 AM');

      expect(morning.hoursLabel(use24Hour: true), '06:00 – 12:00');
      expect(afternoon.hoursLabel(use24Hour: true), '12:00 – 18:00');
      expect(evening.hoursLabel(use24Hour: true), '18:00 – 00:00');
      expect(night.hoursLabel(use24Hour: true), '00:00 – 06:00');
    });
  });
}
