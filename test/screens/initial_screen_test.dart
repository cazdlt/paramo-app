import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paramo/l10n/app_localizations.dart';
import 'package:paramo/main.dart';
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

  bool usageGranted = false;
  bool overlayGranted = false;

  setUp(() {
    usageGranted = false;
    overlayGranted = false;

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AppMonitorService.platform, (call) async {
          switch (call.method) {
            case 'isUsageAccessGranted':
              return usageGranted;
            case 'getStats':
              return <String, dynamic>{};
            case 'startMonitoring':
              return true;
            case 'stopMonitoring':
            case 'syncConfig':
              return null;
            default:
              return null;
          }
        });

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(permissionChannel, (call) async {
          if (call.method == 'checkPermissionStatus') {
            final permissionId = call.arguments as int?;
            if (permissionId == Permission.systemAlertWindow.value) {
              return overlayGranted
                  ? PermissionStatus.granted.index
                  : PermissionStatus.denied.index;
            }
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
      home: const InitialScreen(),
    );
  }

  testWidgets('routes to IntroScreen when intro has not been seen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.hasSeenIntroKey: false,
    });

    await tester.pumpWidget(buildTestApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const ValueKey('onboarding_intro')), findsOneWidget);
  });

  testWidgets('routes to PermissionsScreen repair when intro seen but permissions missing', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.hasSeenIntroKey: true,
    });
    usageGranted = false;
    overlayGranted = false;

    await tester.pumpWidget(buildTestApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const ValueKey('permissions_repair')), findsOneWidget);
  });

  testWidgets('routes to HomeScreen when intro seen and required permissions granted', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.hasSeenIntroKey: true,
    });
    usageGranted = true;
    overlayGranted = true;

    await tester.pumpWidget(buildTestApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.byKey(const ValueKey('home')), findsOneWidget);
  });
}
