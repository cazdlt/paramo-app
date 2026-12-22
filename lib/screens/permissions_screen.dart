import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import '../l10n/app_localizations.dart';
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
  bool _usageAccessGranted = false;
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

    final usageAccess = await AppMonitorService.isUsageAccessGranted();
    final overlay = await Permission.systemAlertWindow.isGranted;
    final notification = await Permission.notification.isGranted;
    final exactAlarm = await Permission.scheduleExactAlarm.isGranted;

    if (!mounted) return;

    setState(() {
      _usageAccessGranted = usageAccess;
      _overlayGranted = overlay;
      _notificationGranted = notification;
      _exactAlarmGranted = exactAlarm;
      _isChecking = false;
    });

    if (_usageAccessGranted && _overlayGranted) {
      if (_notificationGranted && _exactAlarmGranted) {
        widget.onPermissionsGranted();
      }
    }
  }

  Future<void> _requestUsageAccessPermission() async {
    try {
      await AppMonitorService.openUsageAccessSettings();
    } catch (e) {
      if (mounted) {
        final l10n = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.permissionsUsageAccessError('$e'))),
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
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.permissionsOverlayRequiredError)),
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
    final l10n = AppLocalizations.of(context)!;
    final requiredCount = [
      _usageAccessGranted,
      _overlayGranted,
    ].where((v) => v).length;

    final requiredReady = _usageAccessGranted && _overlayGranted;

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
                      l10n.permissionsTitle,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      l10n.permissionsSubtitle,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.5,
                        color: p.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      l10n.permissionsRequiredProgress(requiredCount),
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.accent,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      l10n.permissionsRequired,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildPermissionItem(
                      p,
                      l10n,
                      title: l10n.permissionsUsageAccessTitle,
                      description: l10n.permissionsUsageAccessDesc,
                      hint: l10n.permissionsUsageAccessHint,
                      isGranted: _usageAccessGranted,
                      onRequest: _requestUsageAccessPermission,
                    ),
                    const SizedBox(height: 12),
                    _buildPermissionItem(
                      p,
                      l10n,
                      title: l10n.permissionsOverlayTitle,
                      description: l10n.permissionsOverlayDesc,
                      isGranted: _overlayGranted,
                      onRequest: _requestOverlayPermission,
                    ),
                    const SizedBox(height: 22),
                    Text(
                      l10n.permissionsRecommended,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: p.inkSecondary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    _buildPermissionItem(
                      p,
                      l10n,
                      title: l10n.permissionsNotificationsTitle,
                      description: l10n.permissionsNotificationsDesc,
                      hint: l10n.permissionsNotificationsHint,
                      isGranted: _notificationGranted,
                      onRequest: _requestNotificationPermission,
                    ),
                    const SizedBox(height: 12),
                    _buildPermissionItem(
                      p,
                      l10n,
                      title: l10n.permissionsExactAlarmsTitle,
                      description: l10n.permissionsExactAlarmsDesc,
                      hint: l10n.permissionsExactAlarmsHint,
                      isGranted: _exactAlarmGranted,
                      onRequest: _requestExactAlarmPermission,
                    ),
                    if (requiredReady) ...[
                      const SizedBox(height: 28),
                      FilledButton(
                        onPressed: widget.onPermissionsGranted,
                        child: Text(
                          (_notificationGranted && _exactAlarmGranted)
                              ? l10n.continueAction
                              : l10n.continueWithoutOptional,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildPermissionItem(
    MistPalette p,
    AppLocalizations l10n, {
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
                        l10n.ready,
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
            OutlinedButton(onPressed: onRequest, child: Text(l10n.enable)),
          ],
        ],
      ),
    );
  }
}
