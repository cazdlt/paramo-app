import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import '../l10n/app_localizations.dart';
import '../services/app_monitor_service.dart';
import '../theme/app_theme.dart';

enum _PermissionStep { usageAccess, overlay, notifications, exactAlarms }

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
  bool _isChecking = true;

  List<_PermissionStep> _steps = [];
  int _currentIndex = 0;
  _PermissionStep? _waitingForStep;
  bool _showStillOffHint = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeSteps();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refreshOnResume();
    }
  }

  Future<void> _readStatuses() async {
    _usageAccessGranted = await AppMonitorService.isUsageAccessGranted();
    _overlayGranted = await Permission.systemAlertWindow.isGranted;
    _notificationGranted = await Permission.notification.isGranted;
    _exactAlarmGranted = await Permission.scheduleExactAlarm.isGranted;
  }

  bool _isGranted(_PermissionStep step) {
    switch (step) {
      case _PermissionStep.usageAccess:
        return _usageAccessGranted;
      case _PermissionStep.overlay:
        return _overlayGranted;
      case _PermissionStep.notifications:
        return _notificationGranted;
      case _PermissionStep.exactAlarms:
        return _exactAlarmGranted;
    }
  }

  bool _isRequired(_PermissionStep step) {
    return step == _PermissionStep.usageAccess ||
        step == _PermissionStep.overlay;
  }

  Future<void> _initializeSteps() async {
    await _readStatuses();
    if (!mounted) return;

    final pending = _PermissionStep.values
        .where((step) => !_isGranted(step))
        .toList();

    if (pending.isEmpty) {
      widget.onPermissionsGranted();
      return;
    }

    setState(() {
      _steps = pending;
      _currentIndex = 0;
      _isChecking = false;
    });
  }

  Future<void> _refreshOnResume() async {
    if (_steps.isEmpty || _currentIndex >= _steps.length) return;
    final current = _steps[_currentIndex];
    final wasWaiting = _waitingForStep == current;

    await _readStatuses();
    if (!mounted) return;

    if (_isGranted(current)) {
      _waitingForStep = null;
      _showStillOffHint = false;
      _advanceToNextUngranted();
      return;
    }

    if (wasWaiting) {
      setState(() {
        _waitingForStep = null;
        _showStillOffHint = _isRequired(current);
      });
    }
  }

  void _advanceToNextUngranted() {
    var nextIndex = _currentIndex + 1;
    while (nextIndex < _steps.length && _isGranted(_steps[nextIndex])) {
      nextIndex++;
    }

    if (nextIndex >= _steps.length) {
      if (_usageAccessGranted && _overlayGranted) {
        widget.onPermissionsGranted();
        return;
      }
      final remainingRequired = _steps
          .where((s) => _isRequired(s) && !_isGranted(s))
          .toList();
      if (remainingRequired.isNotEmpty) {
        setState(() {
          _steps = remainingRequired;
          _currentIndex = 0;
          _showStillOffHint = true;
        });
      }
      return;
    }

    setState(() {
      _currentIndex = nextIndex;
      _showStillOffHint = false;
      _waitingForStep = null;
    });
  }

  Future<void> _requestCurrentPermission(_PermissionStep step) async {
    setState(() {
      _showStillOffHint = false;
      _waitingForStep = step;
    });

    switch (step) {
      case _PermissionStep.usageAccess:
        try {
          await AppMonitorService.openUsageAccessSettings();
        } catch (e) {
          if (!mounted) return;
          final l10n = AppLocalizations.of(context)!;
          setState(() => _waitingForStep = null);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.permissionsUsageAccessError('$e'))),
          );
        }
        break;
      case _PermissionStep.overlay:
        final status = await Permission.systemAlertWindow.request();
        if (!mounted) return;
        await _readStatuses();
        if (!mounted) return;
        if (status.isGranted || _overlayGranted) {
          _waitingForStep = null;
          _advanceToNextUngranted();
        } else {
          setState(() {
            _waitingForStep = null;
            _showStillOffHint = true;
          });
        }
        break;
      case _PermissionStep.notifications:
        await Permission.notification.request();
        if (!mounted) return;
        await _readStatuses();
        if (!mounted) return;
        _waitingForStep = null;
        if (_notificationGranted) {
          _advanceToNextUngranted();
        }
        break;
      case _PermissionStep.exactAlarms:
        await Permission.scheduleExactAlarm.request();
        if (!mounted) return;
        await _readStatuses();
        if (!mounted) return;
        _waitingForStep = null;
        if (_exactAlarmGranted) {
          _advanceToNextUngranted();
        }
        break;
    }
  }

  void _skipCurrentStep() {
    _waitingForStep = null;
    _showStillOffHint = false;
    _advanceToNextUngranted();
  }

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (_isChecking || _steps.isEmpty) {
      return Scaffold(
        body: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: p.accent),
          ),
        ),
      );
    }

    final step = _steps[_currentIndex];
    final isRequired = _isRequired(step);
    final total = _steps.length;
    final currentNumber = _currentIndex + 1;
    final progress = currentNumber / total;

    final String title;
    final String description;
    final String hint;
    final String? stillOffMessage;
    final String ctaLabel;
    final IconData icon;

    switch (step) {
      case _PermissionStep.usageAccess:
        title = l10n.permissionsUsageAccessTitle;
        description = l10n.permissionsUsageAccessDesc;
        hint = l10n.permissionsUsageAccessHint;
        stillOffMessage = l10n.permissionsUsageAccessStillOff;
        ctaLabel = l10n.permissionsEnableAction;
        icon = Icons.visibility_outlined;
        break;
      case _PermissionStep.overlay:
        title = l10n.permissionsOverlayTitle;
        description = l10n.permissionsOverlayDesc;
        hint = l10n.permissionsOverlayHint;
        stillOffMessage = l10n.permissionsOverlayStillOff;
        ctaLabel = l10n.permissionsEnableAction;
        icon = Icons.layers_outlined;
        break;
      case _PermissionStep.notifications:
        title = l10n.permissionsNotificationsTitle;
        description = l10n.permissionsNotificationsDesc;
        hint = l10n.permissionsNotificationsHint;
        stillOffMessage = null;
        ctaLabel = l10n.permissionsGrantAction;
        icon = Icons.notifications_none_rounded;
        break;
      case _PermissionStep.exactAlarms:
        title = l10n.permissionsExactAlarmsTitle;
        description = l10n.permissionsExactAlarmsDesc;
        hint = l10n.permissionsExactAlarmsHint;
        stillOffMessage = null;
        ctaLabel = l10n.permissionsEnableAction;
        icon = Icons.alarm_outlined;
        break;
    }

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 28),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 52,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text(
                            l10n.permissionsStepProgress(currentNumber, total),
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: p.inkSecondary,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isRequired ? p.surfaceMuted : p.surface,
                              borderRadius: BorderRadius.circular(999),
                              border: isRequired
                                  ? null
                                  : Border.all(color: p.divider),
                            ),
                            child: Text(
                              isRequired
                                  ? l10n.permissionsRequiredBadge
                                  : l10n.permissionsOptionalBadge,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: isRequired ? p.accent : p.inkSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: progress,
                          minHeight: 4,
                          backgroundColor: p.divider,
                          color: p.accent,
                        ),
                      ),
                      const SizedBox(height: 36),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          width: 52,
                          height: 52,
                          decoration: BoxDecoration(
                            color: p.surfaceMuted,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(icon, size: 26, color: p.accent),
                        ),
                      ),
                      const SizedBox(height: 22),
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        description,
                        style: TextStyle(
                          fontSize: 15.5,
                          height: 1.5,
                          color: p.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: p.divider),
                        ),
                        child: Text(
                          hint,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.5,
                            color: p.ink,
                          ),
                        ),
                      ),
                      if (_showStillOffHint && stillOffMessage != null) ...[
                        const SizedBox(height: 14),
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: p.warning.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: p.warning.withValues(alpha: 0.35),
                            ),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.info_outline_rounded,
                                size: 18,
                                color: p.warning,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  stillOffMessage,
                                  style: TextStyle(
                                    fontSize: 13.5,
                                    height: 1.45,
                                    color: p.ink,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const Spacer(),
                      const SizedBox(height: 28),
                      FilledButton(
                        onPressed: () => _requestCurrentPermission(step),
                        child: Text(ctaLabel),
                      ),
                      if (!isRequired) ...[
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _skipCurrentStep,
                          style: TextButton.styleFrom(
                            foregroundColor: p.inkSecondary,
                          ),
                          child: Text(l10n.permissionsSkip),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
