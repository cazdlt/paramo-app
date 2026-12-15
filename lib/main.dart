import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'screens/permissions_screen.dart';
import 'screens/home_screen.dart';
import 'services/app_monitor_service.dart';
import 'theme/app_theme.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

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
          navigatorKey: navigatorKey,
          title: 'Extra Mind Time',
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

  @override
  void initState() {
    super.initState();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    setState(() => _isLoading = true);

    final accessibilityGranted = await AppMonitorService.isAccessibilityEnabled();
    final overlayGranted = await Permission.systemAlertWindow.isGranted;

    setState(() {
      _hasPermissions = accessibilityGranted && overlayGranted;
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

    if (!_hasPermissions) {
      return PermissionsScreen(
        onPermissionsGranted: () {
          setState(() {
            _hasPermissions = true;
          });
        },
      );
    }

    return const HomeScreen();
  }
}
