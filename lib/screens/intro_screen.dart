import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

class IntroScreen extends StatefulWidget {
  final VoidCallback onContinue;

  const IntroScreen({super.key, required this.onContinue});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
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

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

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
                  size: 168,
                ),
              ),
              const SizedBox(height: 44),
              Text(
                l10n.introTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  height: 1.18,
                  letterSpacing: -0.6,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 14),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Text(
                  l10n.introSubtitle,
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
                onPressed: widget.onContinue,
                child: Text(l10n.introGetStarted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class PermissionsBridgeScreen extends StatelessWidget {
  final VoidCallback onContinue;

  const PermissionsBridgeScreen({super.key, required this.onContinue});

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(28, 32, 28, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Spacer(flex: 3),
              Center(
                child: Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: p.surfaceMuted,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.verified_user_outlined,
                    size: 28,
                    color: p.accent,
                  ),
                ),
              ),
              const SizedBox(height: 28),
              Text(
                l10n.introBridgeTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 27,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                  letterSpacing: -0.5,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  l10n.introBridgeSubtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.5,
                    color: p.inkSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 36),
              _JourneyIndicator(
                palette: p,
                labels: [
                  l10n.introBridgeStepPermissions,
                  l10n.introBridgeStepApps,
                  l10n.introBridgeStepDone,
                ],
                activeIndex: 0,
              ),
              const Spacer(flex: 4),
              FilledButton(
                onPressed: onContinue,
                child: Text(l10n.continueAction),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _JourneyIndicator extends StatelessWidget {
  final MistPalette palette;
  final List<String> labels;
  final int activeIndex;

  const _JourneyIndicator({
    required this.palette,
    required this.labels,
    required this.activeIndex,
  });

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[];
    for (var i = 0; i < labels.length; i++) {
      final isActive = i == activeIndex;
      children.add(
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
          decoration: BoxDecoration(
            color: isActive ? palette.surfaceMuted : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: isActive ? palette.accentSoft : palette.divider,
            ),
          ),
          child: Text(
            labels[i],
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
              color: isActive ? palette.accent : palette.inkTertiary,
            ),
          ),
        ),
      );
      if (i < labels.length - 1) {
        children.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Icon(
              Icons.arrow_forward_rounded,
              size: 14,
              color: palette.inkTertiary,
            ),
          ),
        );
      }
    }

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: children,
      ),
    );
  }
}

class BreathingEmblem extends StatelessWidget {
  final Animation<double> animation;
  final MistPalette palette;
  final double size;

  const BreathingEmblem({
    super.key,
    required this.animation,
    required this.palette,
    this.size = 112,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: AnimatedBuilder(
        animation: animation,
        builder: (context, _) {
          final eased = Curves.easeInOutSine.transform(animation.value);
          return CustomPaint(
            painter: _HaloPainter(progress: eased, palette: palette),
          );
        },
      ),
    );
  }
}

class _HaloPainter extends CustomPainter {
  final double progress;
  final MistPalette palette;

  const _HaloPainter({required this.progress, required this.palette});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final maxRadius = math.min(size.width, size.height) / 2;

    final outerRadius = maxRadius * (0.80 + 0.18 * progress);
    final midRadius = maxRadius * (0.56 + 0.12 * progress);
    final coreRadius = maxRadius * (0.31 + 0.06 * progress);

    final outerPaint = Paint()
      ..color = palette.accent.withValues(alpha: 0.08 + 0.04 * progress)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerRadius, outerPaint);

    final ringPaint = Paint()
      ..color = palette.accent.withValues(alpha: 0.22 + 0.1 * progress)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(center, midRadius, ringPaint);

    final corePaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.25, -0.25),
        colors: [palette.accentSoft, palette.accent],
      ).createShader(Rect.fromCircle(center: center, radius: coreRadius));
    canvas.drawCircle(center, coreRadius, corePaint);
  }

  @override
  bool shouldRepaint(_HaloPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.palette != palette;
  }
}
