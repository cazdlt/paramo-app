import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';
import 'intro_screen.dart';

class OnboardingDoneScreen extends StatefulWidget {
  final String? firstAppName;
  final VoidCallback onDone;

  const OnboardingDoneScreen({
    super.key,
    required this.firstAppName,
    required this.onDone,
  });

  @override
  State<OnboardingDoneScreen> createState() => _OnboardingDoneScreenState();
}

class _OnboardingDoneScreenState extends State<OnboardingDoneScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathController;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _breathController.dispose();
    super.dispose();
  }

  Future<void> _goHome() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_seen_intro', true);
    if (!mounted) return;
    widget.onDone();
  }

  Future<void> _openPausePreview() async {
    await Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: true,
        transitionDuration: const Duration(milliseconds: 260),
        reverseTransitionDuration: const Duration(milliseconds: 200),
        pageBuilder: (context, animation, _) {
          return FadeTransition(
            opacity: animation,
            child: const _PausePreviewScreen(),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final appName = widget.firstAppName;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 3),
              Center(
                child: BreathingEmblem(
                  animation: _breathController,
                  palette: p,
                  size: 148,
                ),
              ),
              const SizedBox(height: 40),
              Text(
                l10n.doneTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  height: 1.18,
                  letterSpacing: -0.6,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  appName != null && appName.isNotEmpty
                      ? l10n.doneSubtitleWithApp(appName)
                      : l10n.doneSubtitleGeneric,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15.5,
                    height: 1.5,
                    color: p.inkSecondary,
                  ),
                ),
              ),
              const Spacer(flex: 4),
              FilledButton(
                onPressed: _openPausePreview,
                child: Text(l10n.doneTryPause),
              ),
              const SizedBox(height: 10),
              TextButton(
                onPressed: _goHome,
                style: TextButton.styleFrom(
                  foregroundColor: p.inkSecondary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
                child: Text(l10n.doneGoHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PausePreviewScreen extends StatefulWidget {
  const _PausePreviewScreen();

  @override
  State<_PausePreviewScreen> createState() => _PausePreviewScreenState();
}

class _PausePreviewScreenState extends State<_PausePreviewScreen>
    with SingleTickerProviderStateMixin {
  static const int _durationSeconds = 5;
  late final AnimationController _breathController;
  Timer? _timer;
  int _remaining = _durationSeconds;
  String? _outcomeMessage;

  @override
  void initState() {
    super.initState();
    _breathController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    )..repeat(reverse: true);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      if (_remaining <= 1) {
        timer.cancel();
        setState(() => _remaining = 0);
      } else {
        setState(() => _remaining--);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _breathController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const bg = AppTheme.defaultPauseColor;
    const fg = Color(0xFFECF2EE);
    final fgMuted = fg.withValues(alpha: 0.68);
    final centerGlow = Color.lerp(bg, fg, 0.12)!;
    final showChoices = _remaining == 0 && _outcomeMessage == null;

    return Scaffold(
      backgroundColor: bg,
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.2),
            radius: 1.05,
            colors: [centerGlow, bg],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close_rounded, color: fgMuted),
                  ),
                ),
                const Spacer(flex: 2),
                Center(
                  child: AnimatedBuilder(
                    animation: _breathController,
                    builder: (context, _) {
                      final eased = Curves.easeInOutSine.transform(
                        _breathController.value,
                      );
                      final outerSize = 148.0 + (22.0 * eased);
                      return SizedBox(
                        width: 184,
                        height: 184,
                        child: Center(
                          child: Container(
                            width: outerSize,
                            height: outerSize,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: fg.withValues(alpha: 0.08 + 0.05 * eased),
                            ),
                            child: Center(
                              child: Container(
                                width: 92,
                                height: 92,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: fg.withValues(alpha: 0.14),
                                  border: Border.all(
                                    color: fg.withValues(alpha: 0.25),
                                  ),
                                ),
                                child: Center(
                                  child: _remaining > 0
                                      ? Text(
                                          '$_remaining',
                                          style: const TextStyle(
                                            fontSize: 34,
                                            fontWeight: FontWeight.w600,
                                            color: fg,
                                            fontFeatures: [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                        )
                                      : const Icon(
                                          Icons.check_rounded,
                                          size: 36,
                                          color: fg,
                                        ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 36),
                Text(
                  _outcomeMessage ??
                      (showChoices
                          ? l10n.donePreviewHowLong
                          : l10n.defaultMindfulMessage),
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    height: 1.4,
                    fontWeight: FontWeight.w500,
                    color: fg,
                  ),
                ),
                const Spacer(flex: 3),
                if (showChoices) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [2, 5, 10].map((minutes) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _outcomeMessage = l10n.donePreviewResultMinutes(
                                minutes,
                              );
                            });
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: fg,
                            side: BorderSide(color: fg.withValues(alpha: 0.35)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                          ),
                          child: Text(l10n.settingsMinutesChip(minutes)),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () {
                      setState(() {
                        _outcomeMessage = l10n.donePreviewResultMindful;
                      });
                    },
                    style: FilledButton.styleFrom(
                      backgroundColor: fg,
                      foregroundColor: bg,
                    ),
                    child: Text(l10n.donePreviewStayMindful),
                  ),
                ] else if (_outcomeMessage != null)
                  FilledButton(
                    onPressed: () => Navigator.pop(context),
                    style: FilledButton.styleFrom(
                      backgroundColor: fg,
                      foregroundColor: bg,
                    ),
                    child: Text(l10n.donePreviewClose),
                  )
                else
                  const SizedBox(height: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
