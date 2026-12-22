import 'dart:convert';
import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/app_monitor_service.dart';
import '../theme/app_theme.dart';
import 'app_selection_screen.dart';

class IntroScreen extends StatefulWidget {
  final VoidCallback onComplete;

  const IntroScreen({super.key, required this.onComplete});

  @override
  State<IntroScreen> createState() => _IntroScreenState();
}

class _IntroScreenState extends State<IntroScreen>
    with SingleTickerProviderStateMixin {
  static const String prefKeyHasSeenIntro = 'has_seen_intro';

  late final AnimationController _breathController;
  bool _isBusy = false;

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

  Future<void> _chooseApps() async {
    if (_isBusy) return;
    setState(() => _isBusy = true);

    try {
      final result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => const AppSelectionScreen(selectedApps: []),
        ),
      );

      if (!mounted) return;

      if (result != null && result is Map<String, dynamic>) {
        final selectedApps = List<String>.from(result['selectedApps'] ?? []);
        final appNames = Map<String, String>.from(result['appNames'] ?? {});

        if (selectedApps.isNotEmpty) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('selected_apps', json.encode(selectedApps));
          await prefs.setString('app_names', json.encode(appNames));
          await prefs.setBool('is_monitoring', true);
          await prefs.setBool(prefKeyHasSeenIntro, true);
          await AppMonitorService.syncConfig();
          await AppMonitorService.startMonitoring();

          if (!mounted) return;
          widget.onComplete();
          return;
        }
      }
    } finally {
      if (mounted) {
        setState(() => _isBusy = false);
      }
    }
  }

  Future<void> _skipIntro() async {
    if (_isBusy) return;
    setState(() => _isBusy = true);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefKeyHasSeenIntro, true);

    if (!mounted) return;
    widget.onComplete();
  }

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);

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
                      const SizedBox(height: 8),
                      Center(
                        child: _BreathingEmblem(
                          animation: _breathController,
                          palette: p,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'HOW PÁRAMO WORKS',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.4,
                          color: p.accentSoft,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'A quiet pause before the scroll.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w600,
                          height: 1.18,
                          letterSpacing: -0.5,
                          color: p.ink,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Everything runs locally on your phone. No accounts, no tracking, no hard lockouts.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14.5,
                          height: 1.5,
                          color: p.inkSecondary,
                        ),
                      ),
                      const SizedBox(height: 28),
                      Container(
                        decoration: BoxDecoration(
                          color: p.surface,
                          borderRadius: BorderRadius.circular(24),
                          border: Border.all(
                            color: p.divider.withValues(alpha: 0.7),
                          ),
                        ),
                        child: Column(
                          children: [
                            _buildStepRow(
                              p,
                              number: '01',
                              title: 'Pick apps that pull you in',
                              description:
                                  'Choose the social, video, or news apps you want to open with intention.',
                            ),
                            Divider(
                              height: 1,
                              indent: 62,
                              endIndent: 20,
                              color: p.divider,
                            ),
                            _buildStepRow(
                              p,
                              number: '02',
                              title: 'Take a short breath',
                              description:
                                  'A brief breathing screen appears first to interrupt autopilot.',
                            ),
                            Divider(
                              height: 1,
                              indent: 62,
                              endIndent: 20,
                              color: p.divider,
                            ),
                            _buildStepRow(
                              p,
                              number: '03',
                              title: 'Decide your time',
                              description:
                                  'Step away or set a quick session limit with a gentle reminder when time is up.',
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      const SizedBox(height: 28),
                      FilledButton(
                        onPressed: _isBusy ? null : _chooseApps,
                        child: const Text('Choose apps to monitor'),
                      ),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _isBusy ? null : _skipIntro,
                        style: TextButton.styleFrom(
                          foregroundColor: p.inkSecondary,
                        ),
                        child: const Text('Skip for now'),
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

  Widget _buildStepRow(
    MistPalette p, {
    required String number,
    required String title,
    required String description,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 18, 20, 18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: p.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Text(
              number,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: p.accent,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.42,
                    color: p.inkSecondary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BreathingEmblem extends StatelessWidget {
  final Animation<double> animation;
  final MistPalette palette;

  const _BreathingEmblem({required this.animation, required this.palette});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 112,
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

    final outerRadius = maxRadius * (0.82 + 0.16 * progress);
    final midRadius = maxRadius * (0.58 + 0.12 * progress);
    final coreRadius = maxRadius * (0.34 + 0.06 * progress);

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
