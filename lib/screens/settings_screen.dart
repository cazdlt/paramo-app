import 'package:material_ui/material_ui.dart';
import '../l10n/app_localizations.dart';
import '../services/app_monitor_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  final int delaySeconds;
  final String mindfulMessage;
  final Color backgroundColor;
  final List<int> timeLimitOptions;
  final String timeExpiredMessage;
  final bool pauseTimerOnLeave;

  const SettingsScreen({
    super.key,
    this.delaySeconds = 5,
    this.mindfulMessage =
        "Pause for a breath. Do you really want to open this?",
    this.backgroundColor = AppTheme.defaultPauseColor,
    this.timeLimitOptions = const [2, 5, 10],
    this.timeExpiredMessage =
        "Time's up. Want to wrap up or add a few more minutes?",
    this.pauseTimerOnLeave = false,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late int _delaySeconds;
  late TextEditingController _messageController;
  late Color _backgroundColor;
  late List<int> _timeLimitOptions;
  late TextEditingController _timeExpiredMessageController;
  late bool _pauseTimerOnLeave;

  @override
  void initState() {
    super.initState();
    _delaySeconds = widget.delaySeconds;
    _messageController = TextEditingController(text: widget.mindfulMessage)
      ..addListener(_onMessageChanged);
    _backgroundColor = widget.backgroundColor;
    _timeLimitOptions = List<int>.from(widget.timeLimitOptions);
    _timeExpiredMessageController = TextEditingController(
      text: widget.timeExpiredMessage,
    );
    _pauseTimerOnLeave = widget.pauseTimerOnLeave;
  }

  void _onMessageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _messageController.removeListener(_onMessageChanged);
    _messageController.dispose();
    _timeExpiredMessageController.dispose();
    super.dispose();
  }

  void _saveSettings() {
    final l10n = AppLocalizations.of(context)!;
    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsMindfulMessageRequired)),
      );
      return;
    }

    if (_timeExpiredMessageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.settingsTimeExpiredMessageRequired)),
      );
      return;
    }

    if (_timeLimitOptions.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.settingsMinOneTimeLimit)));
      return;
    }

    Navigator.pop(context, {
      'delaySeconds': _delaySeconds,
      'mindfulMessage': _messageController.text.trim(),
      'backgroundColor': _backgroundColor,
      'timeLimitOptions': _timeLimitOptions,
      'timeExpiredMessage': _timeExpiredMessageController.text.trim(),
      'pauseTimerOnLeave': _pauseTimerOnLeave,
    });
  }

  Future<void> _confirmResetStats() async {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          l10n.settingsResetDialogTitle,
          style: TextStyle(color: p.ink, fontWeight: FontWeight.w600),
        ),
        content: Text(
          l10n.settingsResetDialogBody,
          style: TextStyle(color: p.inkSecondary, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: p.warning),
            child: Text(l10n.reset),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;
    final success = await AppMonitorService.resetStats();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success ? l10n.settingsStatsCleared : l10n.settingsStatsResetError,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildLivePreview(p, l10n),
              const SizedBox(height: 24),
              _buildSectionTitle(p, l10n.settingsAppearance),
              const SizedBox(height: 10),
              _buildThemeSelector(p, l10n),
              const SizedBox(height: 24),
              _buildSectionTitle(p, l10n.settingsBreathDuration),
              const SizedBox(height: 10),
              _buildDelaySection(p, l10n),
              const SizedBox(height: 24),
              _buildSectionTitle(p, l10n.settingsTimeLimitOptions),
              const SizedBox(height: 10),
              _buildTimeLimitsSection(p, l10n),
              const SizedBox(height: 24),
              _buildSectionTitle(p, l10n.settingsScreenBackground),
              const SizedBox(height: 10),
              _buildColorSection(p, l10n),
              const SizedBox(height: 24),
              _buildSectionTitle(p, l10n.settingsMessages),
              const SizedBox(height: 10),
              _buildMessagesSection(p, l10n),
              const SizedBox(height: 24),
              _buildSectionTitle(p, l10n.settingsAdvanced),
              const SizedBox(height: 10),
              _buildAdvancedSection(p, l10n),
              const SizedBox(height: 24),
              _buildSectionTitle(p, l10n.settingsData),
              const SizedBox(height: 10),
              _buildDataSection(p, l10n),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _saveSettings,
                child: Text(l10n.settingsSaveChanges),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(MistPalette p, String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: p.inkSecondary,
        ),
      ),
    );
  }

  Widget _buildLivePreview(MistPalette p, AppLocalizations l10n) {
    final isLightBg = _backgroundColor.computeLuminance() > 0.45;
    final fg = isLightBg ? const Color(0xFF1A2420) : const Color(0xFFECF2EE);
    final fgMuted = fg.withValues(alpha: 0.65);
    final haloColor = fg.withValues(alpha: 0.14);
    final centerGlow = Color.lerp(_backgroundColor, fg, 0.10)!;
    final message = _messageController.text.trim().isNotEmpty
        ? _messageController.text.trim()
        : l10n.defaultMindfulMessage;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: RadialGradient(
          center: const Alignment(0, -0.25),
          radius: 1.0,
          colors: [centerGlow, _backgroundColor],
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
                    '$_delaySeconds',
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
            message,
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

  Widget _buildThemeSelector(MistPalette p, AppLocalizations l10n) {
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
              _themeOption(p, l10n.settingsThemeSystem, ThemeMode.system, currentMode),
              _themeOption(p, l10n.settingsThemeLight, ThemeMode.light, currentMode),
              _themeOption(p, l10n.settingsThemeDark, ThemeMode.dark, currentMode),
            ],
          ),
        );
      },
    );
  }

  Widget _themeOption(
    MistPalette p,
    String label,
    ThemeMode mode,
    ThemeMode current,
  ) {
    final selected = mode == current;
    return Expanded(
      child: GestureDetector(
        onTap: () => ThemeController.instance.setThemeMode(mode),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 11),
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
    );
  }

  Widget _buildDelaySection(MistPalette p, AppLocalizations l10n) {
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
                l10n.settingsSecondsValue(_delaySeconds),
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.accent,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Slider(
            value: _delaySeconds.toDouble(),
            min: 1,
            max: 30,
            divisions: 29,
            onChanged: (value) {
              setState(() => _delaySeconds = value.toInt());
            },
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

  Widget _buildTimeLimitsSection(MistPalette p, AppLocalizations l10n) {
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
            children: [2, 5, 10, 15, 20, 30].map((minutes) {
              final isSelected = _timeLimitOptions.contains(minutes);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (isSelected) {
                      _timeLimitOptions.remove(minutes);
                    } else if (_timeLimitOptions.length < 3) {
                      _timeLimitOptions.add(minutes);
                      _timeLimitOptions.sort();
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.settingsMaxOptionsError)),
                      );
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 160),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? p.accent : p.canvas,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    l10n.settingsMinutesChip(minutes),
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? p.onAccent : p.inkSecondary,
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

  Widget _buildColorSection(MistPalette p, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        children: AppTheme.pauseSwatches.map((swatch) {
          final isSelected =
              _backgroundColor.toARGB32() == swatch.color.toARGB32();
          return GestureDetector(
            onTap: () => setState(() => _backgroundColor = swatch.color),
            child: Tooltip(
              message: _swatchName(l10n, swatch.id),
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
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAdvancedSection(MistPalette p, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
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
          Switch(
            value: _pauseTimerOnLeave,
            onChanged: (value) => setState(() => _pauseTimerOnLeave = value),
          ),
        ],
      ),
    );
  }

  Widget _buildDataSection(MistPalette p, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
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
            onPressed: _confirmResetStats,
            style: TextButton.styleFrom(
              foregroundColor: p.warning,
              backgroundColor: p.surfaceMuted,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: const StadiumBorder(),
            ),
            child: Text(l10n.reset),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesSection(MistPalette p, AppLocalizations l10n) {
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
            l10n.settingsBreathingMessage,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: p.ink,
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _messageController,
            maxLines: 3,
            maxLength: 200,
            decoration: InputDecoration(
              hintText: l10n.defaultMindfulMessage,
            ),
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
            controller: _timeExpiredMessageController,
            maxLines: 3,
            maxLength: 200,
            decoration: InputDecoration(
              hintText: l10n.defaultTimeExpiredMessage,
            ),
          ),
        ],
      ),
    );
  }
}
