import 'package:material_ui/material_ui.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

class PauseLivePreview extends StatelessWidget {
  final Color backgroundColor;
  final int delaySeconds;
  final String message;

  const PauseLivePreview({
    super.key,
    required this.backgroundColor,
    required this.delaySeconds,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLightBg = backgroundColor.computeLuminance() > 0.45;
    final fg = isLightBg ? const Color(0xFF1A2420) : const Color(0xFFECF2EE);
    final fgMuted = fg.withValues(alpha: 0.65);
    final haloColor = fg.withValues(alpha: 0.14);
    final centerGlow = Color.lerp(backgroundColor, fg, 0.10)!;
    final displayMessage = message.trim().isNotEmpty
        ? message.trim()
        : l10n.defaultMindfulMessage;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: RadialGradient(
          center: const Alignment(0, -0.25),
          radius: 1.0,
          colors: [centerGlow, backgroundColor],
        ),
      ),
      child: Column(
        children: [
          Text(
            l10n.settingsPreviewLabel,
            style: TextStyle(fontSize: 12, color: fgMuted),
          ),
          const SizedBox(height: 16),
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(shape: BoxShape.circle, color: haloColor),
            child: Center(
              child: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: fg.withValues(alpha: 0.16),
                ),
                child: Center(
                  child: Text(
                    '$delaySeconds',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w600,
                      color: fg,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            displayMessage,
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 15.5,
              height: 1.4,
              fontWeight: FontWeight.w500,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class PauseColorSwatches extends StatelessWidget {
  final Color selectedColor;
  final ValueChanged<Color> onSelected;

  const PauseColorSwatches({
    super.key,
    required this.selectedColor,
    required this.onSelected,
  });

  String _swatchName(AppLocalizations l10n, String id) {
    switch (id) {
      case 'deep_moss':
        return l10n.swatchDeepMoss;
      case 'pine_dusk':
        return l10n.swatchPineDusk;
      case 'slate_mist':
        return l10n.swatchSlateMist;
      case 'warm_stone':
        return l10n.swatchWarmStone;
      case 'clay_earth':
        return l10n.swatchClayEarth;
      case 'night_indigo':
        return l10n.swatchNightIndigo;
      case 'soft_moss':
        return l10n.swatchSoftMoss;
      case 'charcoal':
        return l10n.swatchCharcoal;
      default:
        return id;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: AppTheme.pauseSwatches.map((swatch) {
        final isSelected =
            selectedColor.toARGB32() == swatch.color.toARGB32();
        final name = _swatchName(l10n, swatch.id);
        return Semantics(
          button: true,
          selected: isSelected,
          label: name,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => onSelected(swatch.color),
            child: Tooltip(
              message: name,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 160),
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: swatch.color,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isSelected ? p.accent : p.divider,
                    width: isSelected ? 3 : 1,
                  ),
                ),
                child: isSelected
                    ? const Icon(
                        Icons.check_rounded,
                        color: Color(0xFFECF2EE),
                        size: 20,
                      )
                    : null,
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}

class PauseMessagesFields extends StatelessWidget {
  final TextEditingController messageController;
  final TextEditingController timeExpiredMessageController;

  const PauseMessagesFields({
    super.key,
    required this.messageController,
    required this.timeExpiredMessageController,
  });

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.settingsBreathingMessage,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: messageController,
          maxLines: 3,
          maxLength: 200,
          decoration: InputDecoration(hintText: l10n.defaultMindfulMessage),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.settingsTimeExpiredMessage,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: p.ink,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: timeExpiredMessageController,
          maxLines: 3,
          maxLength: 200,
          decoration: InputDecoration(hintText: l10n.defaultTimeExpiredMessage),
        ),
      ],
    );
  }
}
