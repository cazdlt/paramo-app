import 'dart:async';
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
  bool _showingStep1Success = false;
  Timer? _advanceTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeSteps();
  }

  @override
  void dispose() {
    _advanceTimer?.cancel();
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
      if (current == _PermissionStep.usageAccess && _hasPendingAfterCurrent()) {
        setState(() => _showingStep1Success = true);
        _advanceTimer?.cancel();
        _advanceTimer = Timer(const Duration(milliseconds: 750), () {
          if (!mounted) return;
          _showingStep1Success = false;
          _advanceToNextUngranted();
        });
        return;
      }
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

  bool _hasPendingAfterCurrent() {
    for (var i = _currentIndex + 1; i < _steps.length; i++) {
      if (!_isGranted(_steps[i])) return true;
    }
    return false;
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
    final showStep1Anchor =
        step == _PermissionStep.overlay &&
        _steps.contains(_PermissionStep.usageAccess) &&
        _usageAccessGranted;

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
                        child: TweenAnimationBuilder<double>(
                          tween: Tween<double>(end: progress),
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.easeOutCubic,
                          builder: (context, value, _) {
                            return LinearProgressIndicator(
                              value: value,
                              minHeight: 4,
                              backgroundColor: p.divider,
                              color: p.accent,
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 28),
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 260),
                          switchInCurve: Curves.easeOutCubic,
                          switchOutCurve: Curves.easeInCubic,
                          transitionBuilder: (child, animation) {
                            final offset = Tween<Offset>(
                              begin: const Offset(0.04, 0),
                              end: Offset.zero,
                            ).animate(animation);
                            return FadeTransition(
                              opacity: animation,
                              child: SlideTransition(
                                position: offset,
                                child: child,
                              ),
                            );
                          },
                          child: _showingStep1Success
                              ? _StepSuccessView(
                                  key: const ValueKey('step1_success'),
                                  palette: p,
                                  message: l10n.permissionsStep1Done,
                                )
                              : Column(
                                  key: ValueKey('step_${step.name}'),
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    if (showStep1Anchor) ...[
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 9,
                                        ),
                                        decoration: BoxDecoration(
                                          color: p.surfaceMuted,
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.check_circle_rounded,
                                              size: 16,
                                              color: p.accent,
                                            ),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                l10n.permissionsUsageAccessTitle,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w500,
                                                  color: p.inkSecondary,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 22),
                                    ] else
                                      const SizedBox(height: 16),
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: Container(
                                        width: 52,
                                        height: 52,
                                        decoration: BoxDecoration(
                                          color: p.surfaceMuted,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          icon,
                                          size: 26,
                                          color: p.accent,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 22),
                                    Text(
                                      title,
                                      style: Theme.of(
                                        context,
                                      ).textTheme.headlineMedium,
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
                                        crossAxisAlignment:
                                            CrossAxisAlignment.stretch,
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
                                                    text: l10n
                                                        .permissionsOverlayHintBefore,
                                                  ),
                                                  TextSpan(
                                                    text: l10n.appName,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text: l10n
                                                        .permissionsOverlayHintAfter,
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
                                          if (step == _PermissionStep.overlay)
                                            _OverlayTwoStepHint(
                                              palette: p,
                                              appName: l10n.appName,
                                              step1Label: l10n
                                                  .permissionsOverlayStep1Label,
                                              step2Label: l10n
                                                  .permissionsOverlayStep2Label,
                                              step3Label: l10n
                                                  .permissionsOverlayStep3Label,
                                              backChipLabel:
                                                  l10n.permissionsGoBackChip,
                                            )
                                          else
                                            _UsageAccessTwoStepHint(
                                              palette: p,
                                              appName: l10n.appName,
                                              step1Label: l10n
                                                  .permissionsUsageAccessStep1Label,
                                              step2Label: l10n
                                                  .permissionsUsageAccessStep2Label,
                                              backChipLabel:
                                                  l10n.permissionsGoBackChip,
                                            ),
                                        ],
                                      ),
                                    ),
                                    if (_showStillOffHint) ...[
                                      const SizedBox(height: 14),
                                      Container(
                                        padding: const EdgeInsets.all(14),
                                        decoration: BoxDecoration(
                                          color: p.warning.withValues(
                                            alpha: 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                          border: Border.all(
                                            color: p.warning.withValues(
                                              alpha: 0.35,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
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
                                      onPressed: () =>
                                          _requestCurrentPermission(step),
                                      child: Text(l10n.permissionsEnableAction),
                                    ),
                                  ],
                                ),
                        ),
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

class _StepSuccessView extends StatelessWidget {
  final MistPalette palette;
  final String message;

  const _StepSuccessView({
    super.key,
    required this.palette,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: palette.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check_rounded, size: 30, color: palette.accent),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w600,
              color: palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _UsageAccessTwoStepHint extends StatelessWidget {
  final MistPalette palette;
  final String appName;
  final String step1Label;
  final String step2Label;
  final String backChipLabel;

  const _UsageAccessTwoStepHint({
    required this.palette,
    required this.appName,
    required this.step1Label,
    required this.step2Label,
    required this.backChipLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          step1Label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: palette.inkSecondary,
          ),
        ),
        const SizedBox(height: 6),
        _SwitchVisualHint(palette: palette, appName: appName),
        const SizedBox(height: 12),
        Text(
          step2Label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: palette.inkSecondary,
          ),
        ),
        const SizedBox(height: 6),
        _ReturnToAppHint(
          palette: palette,
          appName: appName,
          backChipLabel: backChipLabel,
        ),
      ],
    );
  }
}

class _OverlayTwoStepHint extends StatelessWidget {
  final MistPalette palette;
  final String appName;
  final String step1Label;
  final String step2Label;
  final String step3Label;
  final String backChipLabel;

  const _OverlayTwoStepHint({
    required this.palette,
    required this.appName,
    required this.step1Label,
    required this.step2Label,
    required this.step3Label,
    required this.backChipLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          step1Label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: palette.inkSecondary,
          ),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: palette.canvas,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              _PlaceholderAppRow(palette: palette, widthFactor: 0.45),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: palette.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: palette.accentSoft),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: palette.accent,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Icon(
                        Icons.spa_outlined,
                        size: 14,
                        color: palette.onAccent,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        appName,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: palette.ink,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: palette.accent,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              _PlaceholderAppRow(palette: palette, widthFactor: 0.35),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          step2Label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: palette.inkSecondary,
          ),
        ),
        const SizedBox(height: 6),
        _SwitchVisualHint(palette: palette, appName: appName),
        const SizedBox(height: 12),
        Text(
          step3Label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: palette.inkSecondary,
          ),
        ),
        const SizedBox(height: 6),
        _ReturnToAppHint(
          palette: palette,
          appName: appName,
          backChipLabel: backChipLabel,
        ),
      ],
    );
  }
}

class _ReturnToAppHint extends StatelessWidget {
  final MistPalette palette;
  final String appName;
  final String backChipLabel;

  const _ReturnToAppHint({
    required this.palette,
    required this.appName,
    required this.backChipLabel,
  });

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
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: palette.surface,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: palette.divider),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.arrow_back_rounded,
                  size: 14,
                  color: palette.accent,
                ),
                const SizedBox(width: 4),
                Text(
                  backChipLabel,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: palette.ink,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Icon(
            Icons.arrow_forward_rounded,
            size: 14,
            color: palette.inkTertiary,
          ),
          const SizedBox(width: 10),
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: palette.accent,
              borderRadius: BorderRadius.circular(7),
            ),
            child: Icon(
              Icons.spa_outlined,
              size: 14,
              color: palette.onAccent,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              appName,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: palette.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlaceholderAppRow extends StatelessWidget {
  final MistPalette palette;
  final double widthFactor;

  const _PlaceholderAppRow({required this.palette, required this.widthFactor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Row(
        children: [
          Container(
            width: 20,
            height: 20,
            decoration: BoxDecoration(
              color: palette.divider,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: widthFactor,
              child: Container(
                height: 8,
                decoration: BoxDecoration(
                  color: palette.divider,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ),
        ],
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
