import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paramo/l10n/app_localizations.dart';
import 'package:paramo/screens/home_screen.dart';
import 'package:paramo/services/app_monitor_service.dart';
import 'package:paramo/services/settings_repository.dart';
import 'package:paramo/theme/app_theme.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const permissionChannel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );

  final methodCalls = <String>[];

  setUp(() {
    methodCalls.clear();

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AppMonitorService.platform, (call) async {
          methodCalls.add(call.method);
          switch (call.method) {
            case 'getStats':
              return <String, dynamic>{};
            case 'startMonitoring':
              return true;
            case 'stopMonitoring':
            case 'syncConfig':
              return null;
            case 'isUsageAccessGranted':
              return true;
            default:
              return null;
          }
        });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionChannel, (call) async {
          if (call.method == 'checkPermissionStatus') {
            return PermissionStatus.granted.index;
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AppMonitorService.platform, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionChannel, null);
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
      home: const HomeScreen(),
    );
  }

  testWidgets('shows empty state and disables start button with no selected apps', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.selectedAppsKey: '[]',
      SettingsRepository.isMonitoringKey: true,
    });

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('No apps selected yet'), findsOneWidget);
    expect(find.text('Pauses off'), findsOneWidget);
    expect(methodCalls, contains('stopMonitoring'));

    final startButton = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Turn on pauses'),
    );
    expect(startButton.onPressed, isNull);
  });

  testWidgets('shows selected apps and toggles monitoring state', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.selectedAppsKey: json.encode([
        'com.instagram.android',
      ]),
      SettingsRepository.appNamesKey: json.encode({
        'com.instagram.android': 'Instagram',
      }),
      SettingsRepository.isMonitoringKey: false,
    });

    await tester.pumpWidget(buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Instagram'), findsOneWidget);
    expect(find.text('Pauses off'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Turn on pauses'));
    await tester.pumpAndSettle();

    expect(find.text('Pauses on'), findsOneWidget);
    expect(methodCalls, contains('startMonitoring'));

    await tester.tap(find.widgetWithText(OutlinedButton, 'Turn off'));
    await tester.pumpAndSettle();

    expect(find.text('Pauses off'), findsOneWidget);
    expect(methodCalls, contains('stopMonitoring'));
  });
}
