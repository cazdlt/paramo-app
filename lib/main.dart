import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'l10n/app_localizations.dart';
import 'screens/permissions_screen.dart';
import 'screens/intro_screen.dart';
import 'screens/app_selection_screen.dart';
import 'screens/onboarding_done_screen.dart';
import 'screens/home_screen.dart';
import 'services/app_monitor_service.dart';
import 'services/settings_repository.dart';
import 'theme/app_theme.dart';
import 'widgets/smooth_switcher.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeController.instance.load();
  runApp(const MindfulTimeApp());
}

class MindfulTimeApp extends StatelessWidget {
  const MindfulTimeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance,
      builder: (context, themeMode, _) {
        return MaterialApp(
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appName,
          localizationsDelegates: const [
            ...AppLocalizations.localizationsDelegates,
            GlobalMaterialLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeMode,
          home: const InitialScreen(),
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

class InitialScreen extends StatefulWidget {
  const InitialScreen({super.key});

  @override
  State<InitialScreen> createState() => _InitialScreenState();
}

class _InitialScreenState extends State<InitialScreen> {
  bool _isLoading = true;
  bool _hasPermissions = false;
  bool _hasSeenIntro = false;
  bool _introPassed = false;
  bool _bridgePassed = false;
  bool _onboardingAppsSaved = false;
  String? _firstAppName;

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    setState(() => _isLoading = true);

    final usageAccessGranted = await AppMonitorService.isUsageAccessGranted();
    final overlayGranted = await Permission.systemAlertWindow.isGranted;
    final settings = await SettingsRepository.load();
    var hasSeenIntro = settings.hasSeenIntro;
    if (!hasSeenIntro && settings.selectedApps.isNotEmpty) {
      hasSeenIntro = true;
      await SettingsRepository.setHasSeenIntro(true);
    }

    if (!mounted) return;
    setState(() {
      _hasPermissions = usageAccessGranted && overlayGranted;
      _hasSeenIntro = hasSeenIntro;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      final p = MistPalette.of(context);
      return Scaffold(
        body: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: p.accent,
            ),
          ),
        ),
      );
    }

    final Widget screen;
    if (_hasSeenIntro && !_hasPermissions) {
      screen = PermissionsScreen(
        key: const ValueKey('permissions_repair'),
        onPermissionsGranted: () {
          setState(() {
            _hasPermissions = true;
          });
        },
      );
    } else if (!_hasSeenIntro) {
      if (!_introPassed && !_hasPermissions) {
        screen = IntroScreen(
          key: const ValueKey('onboarding_intro'),
          onContinue: () {
            setState(() {
              _introPassed = true;
            });
          },
        );
      } else if (!_bridgePassed && !_hasPermissions) {
        screen = PermissionsBridgeScreen(
          key: const ValueKey('onboarding_bridge'),
          onContinue: () {
            setState(() {
              _bridgePassed = true;
            });
          },
        );
      } else if (!_hasPermissions) {
        screen = PermissionsScreen(
          key: const ValueKey('onboarding_permissions'),
          onPermissionsGranted: () {
            setState(() {
              _hasPermissions = true;
            });
          },
        );
      } else if (!_onboardingAppsSaved) {
        screen = AppSelectionScreen(
          key: const ValueKey('onboarding_apps'),
          selectedApps: const [],
          isOnboarding: true,
          onOnboardingComplete: (firstAppName) {
            setState(() {
              _firstAppName = firstAppName;
              _onboardingAppsSaved = true;
            });
          },
        );
      } else {
        screen = OnboardingDoneScreen(
          key: const ValueKey('onboarding_done'),
          firstAppName: _firstAppName,
          onDone: () {
            setState(() {
              _hasSeenIntro = true;
            });
          },
        );
      }
    } else {
      screen = const HomeScreen(key: ValueKey('home'));
    }

    return SmoothSwitcher(child: screen);
  }
}
