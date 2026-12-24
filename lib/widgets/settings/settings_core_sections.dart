import 'package:material_ui/material_ui.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

class SelectedAppsRow extends StatelessWidget {
  final String summary;
  final VoidCallback onTap;

  const SelectedAppsRow({
    super.key,
    required this.summary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.settingsSelectedApps,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    summary,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13.5, color: p.inkSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Icon(Icons.chevron_right_rounded, color: p.inkTertiary, size: 22),
          ],
        ),
      ),
    );
  }
}

class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.instance,
      builder: (context, currentMode, _) {
        return Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              _ThemeOption(
                label: l10n.settingsThemeSystem,
                mode: ThemeMode.system,
                current: currentMode,
              ),
              _ThemeOption(
                label: l10n.settingsThemeLight,
                mode: ThemeMode.light,
                current: currentMode,
              ),
              _ThemeOption(
                label: l10n.settingsThemeDark,
                mode: ThemeMode.dark,
                current: currentMode,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String label;
  final ThemeMode mode;
  final ThemeMode current;

  const _ThemeOption({
    required this.label,
    required this.mode,
    required this.current,
  });

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final selected = mode == current;

    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        excludeSemantics: true,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => ThemeController.instance.setThemeMode(mode),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 48),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? p.surfaceMuted : Colors.transparent,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: selected ? p.ink : p.inkSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class BreathingDelaySection extends StatelessWidget {
  final int delaySeconds;
  final ValueChanged<int> onChanged;

  const BreathingDelaySection({
    super.key,
    required this.delaySeconds,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.settingsBreathingDelay,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.ink,
                ),
              ),
              Text(
                l10n.settingsSecondsValue(delaySeconds),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.accent,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            l10n.settingsBreathingDelayHint,
            style: TextStyle(fontSize: 13.5, height: 1.4, color: p.inkSecondary),
          ),
          const SizedBox(height: 8),
          Slider(
            value: delaySeconds.toDouble(),
            min: 1,
            max: 30,
            divisions: 29,
            onChanged: (value) => onChanged(value.toInt()),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('1s', style: TextStyle(fontSize: 12, color: p.inkTertiary)),
                Text(
                  '30s',
                  style: TextStyle(fontSize: 12, color: p.inkTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class TimeLimitsSection extends StatelessWidget {
  final List<int> selectedOptions;
  final ValueChanged<int> onToggleOption;

  const TimeLimitsSection({
    super.key,
    required this.selectedOptions,
    required this.onToggleOption,
  });

  static const List<int> availableMinutes = [2, 5, 10, 15, 20, 30];

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.settingsTimeLimitDesc,
            style: TextStyle(fontSize: 13.5, color: p.inkSecondary),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: availableMinutes.map((minutes) {
              final isSelected = selectedOptions.contains(minutes);
              final label = l10n.settingsMinutesChip(minutes);
              return Semantics(
                button: true,
                selected: isSelected,
                label: label,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => onToggleOption(minutes),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 160),
                    constraints: const BoxConstraints(
                      minHeight: 48,
                      minWidth: 48,
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? p.accent : p.canvas,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Center(
                      widthFactor: 1.0,
                      heightFactor: 1.0,
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: isSelected ? p.onAccent : p.inkSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}

class PauseOnLeaveRow extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  const PauseOnLeaveRow({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.settingsPauseOnLeaveTitle,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.settingsPauseOnLeaveDesc,
                style: TextStyle(fontSize: 13, color: p.inkSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}

class OptionalPermissionsBlock extends StatelessWidget {
  final bool notificationGranted;
  final bool exactAlarmGranted;
  final VoidCallback onRequestNotification;
  final VoidCallback onRequestExactAlarm;

  const OptionalPermissionsBlock({
    super.key,
    required this.notificationGranted,
    required this.exactAlarmGranted,
    required this.onRequestNotification,
    required this.onRequestExactAlarm,
  });

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.settingsOptionalPermissions,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: p.ink,
          ),
        ),
        if (!notificationGranted) ...[
          const SizedBox(height: 12),
          _OptionalPermissionRow(
            title: l10n.permissionsNotificationsTitle,
            description: l10n.permissionsNotificationsDesc,
            onEnable: onRequestNotification,
          ),
        ],
        if (!exactAlarmGranted) ...[
          const SizedBox(height: 12),
          _OptionalPermissionRow(
            title: l10n.permissionsExactAlarmsTitle,
            description: l10n.permissionsExactAlarmsDesc,
            onEnable: onRequestExactAlarm,
          ),
        ],
      ],
    );
  }
}

class _OptionalPermissionRow extends StatelessWidget {
  final String title;
  final String description;
  final VoidCallback onEnable;

  const _OptionalPermissionRow({
    required this.title,
    required this.description,
    required this.onEnable,
  });

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w500,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                description,
                style: TextStyle(fontSize: 12.5, color: p.inkSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        TextButton(
          onPressed: onEnable,
          style: TextButton.styleFrom(
            foregroundColor: p.accent,
            backgroundColor: p.surfaceMuted,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: const StadiumBorder(),
          ),
          child: Text(l10n.enable),
        ),
      ],
    );
  }
}

class ResetStatsRow extends StatelessWidget {
  final VoidCallback onReset;

  const ResetStatsRow({super.key, required this.onReset});

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l10n.settingsResetStatsTitle,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                l10n.settingsResetStatsDesc,
                style: TextStyle(fontSize: 13, color: p.inkSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        TextButton(
          onPressed: onReset,
          style: TextButton.styleFrom(
            foregroundColor: p.warning,
            backgroundColor: p.surfaceMuted,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            shape: const StadiumBorder(),
          ),
          child: Text(l10n.reset),
        ),
      ],
    );
  }
}

class DigitalWellbeingNote extends StatelessWidget {
  const DigitalWellbeingNote({super.key});

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.settingsDigitalWellbeingTitle,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: p.inkSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          l10n.settingsDigitalWellbeingDesc,
          style: TextStyle(fontSize: 13, height: 1.45, color: p.inkTertiary),
        ),
      ],
    );
  }
}
