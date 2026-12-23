import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import '../l10n/app_localizations.dart';
import '../services/app_monitor_service.dart';
import '../theme/app_theme.dart';

enum _PermissionStep { usageAccess, overlay }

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
  }

  bool _isGranted(_PermissionStep step) {
    switch (step) {
      case _PermissionStep.usageAccess:
        return _usageAccessGranted;
      case _PermissionStep.overlay:
        return _overlayGranted;
    }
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
        _showStillOffHint = true;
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
      final remaining = _PermissionStep.values
          .where((s) => !_isGranted(s))
          .toList();
      if (remaining.isNotEmpty) {
        setState(() {
          _steps = remaining;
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
    }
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
    final total = _steps.length;
    final currentNumber = _currentIndex + 1;
    final progress = currentNumber / total;

    final String title;
    final String description;
    final String stillOffMessage;
    final IconData icon;

    switch (step) {
      case _PermissionStep.usageAccess:
        title = l10n.permissionsUsageAccessTitle;
        description = l10n.permissionsUsageAccessDesc;
        stillOffMessage = l10n.permissionsUsageAccessStillOff;
        icon = Icons.visibility_outlined;
        break;
      case _PermissionStep.overlay:
        title = l10n.permissionsOverlayTitle;
        description = l10n.permissionsOverlayDesc;
        stillOffMessage = l10n.permissionsOverlayStillOff;
        icon = Icons.layers_outlined;
        break;
    }

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight - 56,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.permissionsStepProgress(currentNumber, total),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: p.inkSecondary,
                        ),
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
                      const SizedBox(height: 44),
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
                      const SizedBox(height: 24),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: p.divider),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (step == _PermissionStep.overlay)
                              Text.rich(
                                TextSpan(
                                  style: TextStyle(
                                    fontSize: 14.5,
                                    height: 1.5,
                                    color: p.ink,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: l10n.permissionsOverlayHintBefore,
                                    ),
                                    TextSpan(
                                      text: l10n.appName,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    TextSpan(
                                      text: l10n.permissionsOverlayHintAfter,
                                    ),
                                  ],
                                ),
                              )
                            else
                              Text(
                                l10n.permissionsUsageAccessHint,
                                style: TextStyle(
                                  fontSize: 14.5,
                                  height: 1.5,
                                  color: p.ink,
                                ),
                              ),
                            const SizedBox(height: 16),
                            _SwitchVisualHint(palette: p, appName: l10n.appName),
                          ],
                        ),
                      ),
                      if (_showStillOffHint) ...[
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
                        child: Text(l10n.permissionsEnableAction),
                      ),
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

class _SwitchVisualHint extends StatelessWidget {
  final MistPalette palette;
  final String appName;

  const _SwitchVisualHint({required this.palette, required this.appName});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: palette.canvas,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.spa_outlined,
              size: 16,
              color: palette.onAccent,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              appName,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: palette.ink,
              ),
            ),
          ),
          Container(
            width: 40,
            height: 22,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Align(
              alignment: Alignment.centerRight,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: palette.onAccent,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
