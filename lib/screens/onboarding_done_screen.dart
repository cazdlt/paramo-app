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
                onPressed: _goHome,
                child: Text(l10n.doneGoHome),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
