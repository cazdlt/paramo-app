import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paramo/services/settings_repository.dart';
import 'package:paramo/theme/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SettingsRepository', () {
    test('returns defaults when preferences are empty', () async {
      SharedPreferences.setMockInitialValues({});

      final settings = await SettingsRepository.load();

      expect(settings.selectedApps, isEmpty);
      expect(settings.appNames, isEmpty);
      expect(settings.delaySeconds, SettingsRepository.defaultDelaySeconds);
      expect(settings.mindfulMessage, isNull);
      expect(settings.backgroundColor, AppTheme.defaultPauseColor);
      expect(
        settings.timeLimitOptions,
        SettingsRepository.defaultTimeLimitOptions,
      );
      expect(settings.timeExpiredMessage, isNull);
      expect(settings.pauseTimerOnLeave, isFalse);
      expect(settings.isMonitoring, isFalse);
      expect(settings.hasSeenIntro, isFalse);
      expect(settings.optionalPermissionsBannerDismissed, isFalse);
    });

    test('saves and loads settings round-trip', () async {
      SharedPreferences.setMockInitialValues({});
      const input = MonitorSettings(
        selectedApps: ['com.instagram.android', 'com.reddit.frontpage'],
        appNames: {
          'com.instagram.android': 'Instagram',
          'com.reddit.frontpage': 'Reddit',
        },
        delaySeconds: 12,
        mindfulMessage: 'Breathe slowly',
        backgroundColor: Color(0xFF222D35),
        timeLimitOptions: [15, 5, 10],
        timeExpiredMessage: 'All done for now',
        pauseTimerOnLeave: true,
        isMonitoring: true,
      );

      await SettingsRepository.save(
        input,
        defaultMindfulMessage: 'Default mindful',
        defaultTimeExpiredMessage: 'Default expired',
      );
      final loaded = await SettingsRepository.load();

      expect(loaded.selectedApps, input.selectedApps);
      expect(loaded.appNames, input.appNames);
      expect(loaded.delaySeconds, 12);
      expect(loaded.mindfulMessage, 'Breathe slowly');
      expect(loaded.backgroundColor.toARGB32(), const Color(0xFF222D35).toARGB32());
      expect(loaded.timeLimitOptions, [5, 10, 15]);
      expect(loaded.timeExpiredMessage, 'All done for now');
      expect(loaded.pauseTimerOnLeave, isTrue);
      expect(loaded.isMonitoring, isTrue);
    });

    test('saves empty string when message matches default', () async {
      SharedPreferences.setMockInitialValues({});

      await SettingsRepository.save(
        const MonitorSettings(
          mindfulMessage: 'Default mindful',
          timeExpiredMessage: '  Default expired  ',
        ),
        defaultMindfulMessage: 'Default mindful',
        defaultTimeExpiredMessage: 'Default expired',
      );

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(SettingsRepository.mindfulMessageKey), '');
      expect(prefs.getString(SettingsRepository.timeExpiredMessageKey), '');
    });

    test('falls back safely on corrupted JSON', () async {
      SharedPreferences.setMockInitialValues({
        SettingsRepository.selectedAppsKey: '{not valid json',
        SettingsRepository.appNamesKey: '[1, 2, 3]',
        SettingsRepository.timeLimitOptionsKey: 'broken',
      });

      final settings = await SettingsRepository.load();

      expect(settings.selectedApps, isEmpty);
      expect(settings.appNames, isEmpty);
      expect(settings.iconPaths, isEmpty);
      expect(
        settings.timeLimitOptions,
        SettingsRepository.defaultTimeLimitOptions,
      );
    });

    test('migrates legacy _icon entries out of appNames into iconPaths', () async {
      SharedPreferences.setMockInitialValues({
        SettingsRepository.appNamesKey:
            '{"com.instagram.android":"Instagram","com.instagram.android_icon":"/tmp/ig.png","com.reddit.frontpage_icon":"/tmp/old.png"}',
        SettingsRepository.iconPathsKey:
            '{"com.reddit.frontpage":"/tmp/new.png"}',
      });

      final settings = await SettingsRepository.load();

      expect(settings.appNames, {'com.instagram.android': 'Instagram'});
      expect(settings.iconPaths, {
        'com.instagram.android': '/tmp/ig.png',
        'com.reddit.frontpage': '/tmp/new.png',
      });
    });

    test('clamps delaySeconds and normalizes timeLimitOptions', () async {
      SharedPreferences.setMockInitialValues({
        SettingsRepository.delaySecondsKey: 99,
        SettingsRepository.timeLimitOptionsKey: '[30, 5, 5, 20, 10, 0, -2]',
      });

      final high = await SettingsRepository.load();
      expect(high.delaySeconds, 30);
      expect(high.timeLimitOptions, [5, 10, 20]);

      SharedPreferences.setMockInitialValues({
        SettingsRepository.delaySecondsKey: 0,
        SettingsRepository.timeLimitOptionsKey: '[]',
      });

      final low = await SettingsRepository.load();
      expect(low.delaySeconds, 1);
      expect(
        low.timeLimitOptions,
        SettingsRepository.defaultTimeLimitOptions,
      );
    });
  });
}
