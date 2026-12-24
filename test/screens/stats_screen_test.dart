import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paramo/l10n/app_localizations.dart';
import 'package:paramo/screens/stats_screen.dart';
import 'package:paramo/services/app_monitor_service.dart';
import 'package:paramo/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final capturedRanges = <int>[];
  Map<String, dynamic> Function(int sinceMillis) statsResponder = (_) =>
      const <String, dynamic>{};

  setUp(() {
    capturedRanges.clear();
    statsResponder = (_) => const <String, dynamic>{};

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AppMonitorService.platform, (call) async {
          if (call.method == 'getStats') {
            final args = Map<Object?, Object?>.from(call.arguments as Map);
            final sinceMillis = args['sinceMillis'] as int;
            capturedRanges.add(sinceMillis);
            return statsResponder(sinceMillis);
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AppMonitorService.platform, null);
  });

  Widget buildTestApp() {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        GlobalMaterialLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: const StatsScreen(
        iconPaths: {'com.example.social': ''},
      ),
    );
  }

  testWidgets('shows empty state when there is no activity', (tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('No activity yet'), findsOneWidget);
    expect(capturedRanges, hasLength(1));
  });

  testWidgets('renders overview, limit respect, peak hours, and apps breakdown', (
    tester,
  ) async {
    statsResponder = (_) => {
      'avoidedCount': 3,
      'continuedCount': 1,
      'mindfulPauseMs': 25000,
      'appUsageMs': 180000,
      'limitRespectedCount': 2,
      'limitExtendedCount': 1,
      'peakHour': 20,
      'peakHourAttempts': 2,
      'timeSlots': [
        {'slot': 'morning', 'attempts': 1, 'avoided': 1},
        {'slot': 'afternoon', 'attempts': 1, 'avoided': 1},
        {'slot': 'evening', 'attempts': 2, 'avoided': 1},
        {'slot': 'night', 'attempts': 0, 'avoided': 0},
      ],
      'apps': [
        {
          'packageName': 'com.example.social',
          'appName': 'Social',
          'avoidedCount': 3,
          'continuedCount': 1,
          'mindfulPauseMs': 25000,
          'usageMs': 180000,
          'limitRespectedCount': 2,
          'limitExtendedCount': 1,
        },
      ],
    };

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('3'), findsOneWidget);
    expect(find.text('25s'), findsOneWidget);
    expect(find.text('3m'), findsOneWidget);
    expect(find.text('67%'), findsOneWidget);
    expect(find.text('Social'), findsOneWidget);
    expect(find.text('Evening'), findsOneWidget);
    expect(find.text('75% skipped'), findsOneWidget);
  });

  testWidgets('reloads stats when switching range to All time', (tester) async {
    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(capturedRanges, hasLength(1));
    expect(capturedRanges.first, greaterThan(0));

    await tester.tap(find.text('All time'));
    await tester.pumpAndSettle();

    expect(capturedRanges, hasLength(2));
    expect(capturedRanges.last, 0);
  });
}
