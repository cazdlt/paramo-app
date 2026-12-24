import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paramo/l10n/app_localizations.dart';
import 'package:paramo/screens/settings_screen.dart';
import 'package:paramo/theme/app_theme.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const permissionChannel = MethodChannel(
    'flutter.baseflow.com/permissions/methods',
  );

  setUp(() {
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
        .setMockMethodCallHandler(permissionChannel, null);
  });

  Widget buildTestApp({
    required Widget child,
  }) {
    return MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: const [
        ...AppLocalizations.localizationsDelegates,
        GlobalMaterialLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: AppTheme.light(),
      home: child,
    );
  }

  testWidgets('returns updated settings with localized default messages', (
    tester,
  ) async {
    Map<String, dynamic>? poppedResult;

    await tester.pumpWidget(
      buildTestApp(
        child: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () async {
                  poppedResult = await Navigator.push<Map<String, dynamic>>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const SettingsScreen(
                        selectedApps: ['com.example.social'],
                        appNames: {'com.example.social': 'Social'},
                        iconPaths: {'com.example.social': '/tmp/social.png'},
                        delaySeconds: 5,
                        timeLimitOptions: [2, 5, 10],
                      ),
                    ),
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();

    expect(find.text('Social'), findsOneWidget);

    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(poppedResult, isNotNull);
    expect(poppedResult!['selectedApps'], ['com.example.social']);
    expect(poppedResult!['iconPaths'], {'com.example.social': '/tmp/social.png'});
    expect(
      poppedResult!['mindfulMessage'],
      'Pause for a breath. Do you really want to open this?',
    );
    expect(
      poppedResult!['timeExpiredMessage'],
      "Time's up. Want to wrap up or add a few more minutes?",
    );
  });

  testWidgets('enforces max 3 time limit options and min 1 on save', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestApp(
        child: const SettingsScreen(
          selectedApps: ['com.example.social'],
          appNames: {'com.example.social': 'Social'},
          timeLimitOptions: [2, 5, 10],
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('15 min'));
    await tester.tap(find.text('15 min'));
    await tester.pumpAndSettle();
    expect(find.text('You can pick up to 3 options'), findsOneWidget);

    ScaffoldMessenger.of(
      tester.element(find.byType(SettingsScreen)),
    ).removeCurrentSnackBar();
    await tester.pumpAndSettle();

    for (final label in ['2 min', '5 min', '10 min']) {
      await tester.ensureVisible(find.text(label));
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }

    await tester.ensureVisible(find.text('Save changes'));
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(find.text('Keep at least one time limit'), findsOneWidget);
  });
}
