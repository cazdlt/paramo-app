import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:paramo/l10n/app_localizations.dart';
import 'package:paramo/screens/app_selection_screen.dart';
import 'package:paramo/services/app_monitor_service.dart';
import 'package:paramo/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const pathProviderChannel = MethodChannel('plugins.flutter.io/path_provider');

  setUp(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AppMonitorService.platform, (call) async {
          switch (call.method) {
            case 'getLaunchableApps':
              return [
                {'packageName': 'com.instagram.android', 'name': 'Instagram'},
                {'packageName': 'com.reddit.frontpage', 'name': 'Reddit'},
              ];
            case 'getAppIcon':
              return null;
            default:
              return null;
          }
        });
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, (call) async {
          if (call.method == 'getApplicationDocumentsDirectory') {
            return Directory.systemTemp.path;
          }
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(AppMonitorService.platform, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(pathProviderChannel, null);
  });

  Widget buildTestApp(Widget child) {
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

  testWidgets('filters apps by search and returns selected apps and iconPaths', (
    tester,
  ) async {
    Map<String, dynamic>? poppedResult;

    await tester.pumpWidget(
      buildTestApp(
        Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: FilledButton(
                onPressed: () async {
                  poppedResult = await Navigator.push<Map<String, dynamic>>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AppSelectionScreen(
                        selectedApps: ['com.instagram.android'],
                        appNames: {'com.instagram.android': 'Instagram'},
                        iconPaths: {'com.instagram.android': '/tmp/ig.png'},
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

    expect(find.text('Instagram'), findsOneWidget);
    expect(find.text('Reddit'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'red');
    await tester.pumpAndSettle();

    expect(find.text('Reddit'), findsOneWidget);
    expect(find.text('Instagram'), findsNothing);

    await tester.tap(find.text('Reddit'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Save (2)'));
    await tester.pumpAndSettle();

    expect(poppedResult, isNotNull);
    expect(
      poppedResult!['selectedApps'],
      containsAll(['com.instagram.android', 'com.reddit.frontpage']),
    );
    expect(poppedResult!['appNames'], {
      'com.instagram.android': 'Instagram',
      'com.reddit.frontpage': 'Reddit',
    });
    expect(poppedResult!['iconPaths'], {
      'com.instagram.android': '/tmp/ig.png',
    });
  });
}
