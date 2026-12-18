import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import '../services/app_monitor_service.dart';
import '../theme/app_theme.dart';

class PermissionsScreen extends StatefulWidget {
  final VoidCallback onPermissionsGranted;

  const PermissionsScreen({super.key, required this.onPermissionsGranted});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen>
    with WidgetsBindingObserver {
  bool _accessibilityGranted = false;
  bool _overlayGranted = false;
  bool _notificationGranted = false;
  bool _exactAlarmGranted = false;
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkAllPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkAllPermissions(showLoading: false);
    }
  }

  Future<void> _checkAllPermissions({bool showLoading = true}) async {
    if (showLoading) {
      setState(() => _isChecking = true);
    }

    final accessibility = await AppMonitorService.isAccessibilityEnabled();
    final overlay = await Permission.systemAlertWindow.isGranted;
    final notification = await Permission.notification.isGranted;
    final exactAlarm = await Permission.scheduleExactAlarm.isGranted;

    if (!mounted) return;

    setState(() {
      _accessibilityGranted = accessibility;
      _overlayGranted = overlay;
      _notificationGranted = notification;
      _exactAlarmGranted = exactAlarm;
      _isChecking = false;
    });

    if (_accessibilityGranted &&
        _overlayGranted &&
        _notificationGranted &&
        _exactAlarmGranted) {
      widget.onPermissionsGranted();
    }
  }

  Future<void> _requestAccessibilityPermission() async {
    final p = MistPalette.of(context);
    final accepted = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: p.surface,
          title: Text(
            'Accessibility Service Disclosure',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: p.ink,
            ),
          ),
          content: Text(
            'Extra Mind Time uses the Android AccessibilityService API solely to detect when you open one of the apps you selected so it can show your mindful pause screen.\n\n'
            '• It does not read screen content, text, or passwords.\n'
            '• It does not collect, store externally, or share any personal data.\n'
            '• All settings and usage statistics remain locally on your device.',
            style: TextStyle(
              fontSize: 14,
              height: 1.45,
              color: p.inkSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Continue to Settings'),
            ),
          ],
        );
      },
    );

    if (accepted != true) return;

    try {
      await AppMonitorService.openAccessibilitySettings();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error opening accessibility settings: $e')),
        );
      }
    }
  }

  Future<void> _requestExactAlarmPermission() async {
    await Permission.scheduleExactAlarm.request();
    await _checkAllPermissions(showLoading: false);
  }

  Future<void> _requestOverlayPermission() async {
    final status = await Permission.systemAlertWindow.request();
    if (status.isGranted) {
      await _checkAllPermissions(showLoading: false);
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Display over other apps is required to show pauses'),
        ),
      );
    }
  }

  Future<void> _requestNotificationPermission() async {
    await Permission.notification.request();
    await _checkAllPermissions(showLoading: false);
  }

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final grantedCount = [
      _accessibilityGranted,
      _overlayGranted,
      _notificationGranted,
      _exactAlarmGranted,
    ].where((v) => v).length;

    return Scaffold(
      body: SafeArea(
        child: _isChecking
            ? Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: p.accent,
                  ),
                ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 32, 24, 32),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerLeft,
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            center: const Alignment(-0.3, -0.3),
                            colors: [p.accentSoft, p.statusActive],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      'Welcome to Extra Mind Time',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Allow these four Android permissions so pauses can appear smoothly when you open a selected app.',
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.5,
                        color: p.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '$grantedCount of 4 ready',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.accent,
                      ),
                    ),
                    const SizedBox(height: 24),
                    _buildPermissionItem(
                      p,
                      title: 'Accessibility Service',
                      description:
                          'Detects when you open selected apps instantly without background polling.',
                      hint:
                          'If greyed out on Android 13+, open App Info -> 3-dot menu -> Allow restricted settings.',
                      isGranted: _accessibilityGranted,
                      onRequest: _requestAccessibilityPermission,
                    ),
                    const SizedBox(height: 12),
                    _buildPermissionItem(
                      p,
                      title: 'Display Over Other Apps',
                      description:
                          'Shows the mindful pause screen before a monitored app opens.',
                      isGranted: _overlayGranted,
                      onRequest: _requestOverlayPermission,
                    ),
                    const SizedBox(height: 12),
                    _buildPermissionItem(
                      p,
                      title: 'Notifications',
                      description:
                          'Keeps the lightweight monitoring service active and shows your remaining time.',
                      isGranted: _notificationGranted,
                      onRequest: _requestNotificationPermission,
                    ),
                    const SizedBox(height: 12),
                    _buildPermissionItem(
                      p,
                      title: 'Exact Alarms',
                      description:
                          'Triggers your time limit reminder right when your session ends.',
                      isGranted: _exactAlarmGranted,
                      onRequest: _requestExactAlarmPermission,
                    ),
                    if (grantedCount == 4) ...[
                      const SizedBox(height: 28),
                      FilledButton(
                        onPressed: widget.onPermissionsGranted,
                        child: const Text('Continue'),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildPermissionItem(
    MistPalette p, {
    required String title,
    required String description,
    String? hint,
    required bool isGranted,
    required VoidCallback onRequest,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              if (isGranted)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: p.surfaceMuted,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.check_rounded,
                        size: 14,
                        color: p.statusActive,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Ready',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: p.statusActive,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: TextStyle(
              fontSize: 13.5,
              height: 1.45,
              color: p.inkSecondary,
            ),
          ),
          if (hint != null && !isGranted) ...[
            const SizedBox(height: 8),
            Text(
              hint,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.4,
                color: p.inkTertiary,
              ),
            ),
          ],
          if (!isGranted) ...[
            const SizedBox(height: 14),
            OutlinedButton(onPressed: onRequest, child: const Text('Enable')),
          ],
        ],
      ),
    );
  }
}
