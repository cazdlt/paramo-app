import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class StepSuccessView extends StatelessWidget {
  final MistPalette palette;
  final String message;

  const StepSuccessView({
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

class UsageAccessTwoStepHint extends StatelessWidget {
  final MistPalette palette;
  final String appName;
  final String step1Label;
  final String step2Label;
  final String backChipLabel;

  const UsageAccessTwoStepHint({
    super.key,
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

class OverlayTwoStepHint extends StatelessWidget {
  final MistPalette palette;
  final String appName;
  final String step1Label;
  final String step2Label;
  final String step3Label;
  final String backChipLabel;

  const OverlayTwoStepHint({
    super.key,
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
