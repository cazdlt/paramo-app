import 'package:material_ui/material_ui.dart';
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
    this.mindfulMessage = "Take a moment to breathe and be present.",
    this.backgroundColor = AppTheme.defaultPauseColor,
    this.timeLimitOptions = const [2, 5, 10],
    this.timeExpiredMessage =
        "Your mindful time is complete. How much more time would you like?",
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
    if (_messageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a mindful message')),
      );
      return;
    }

    if (_timeExpiredMessageController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a time expired message')),
      );
      return;
    }

    if (_timeLimitOptions.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one time limit option')),
      );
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
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Reset statistics?',
          style: TextStyle(color: p.ink, fontWeight: FontWeight.w600),
        ),
        content: Text(
          'This will permanently clear all recorded breaths, avoided opens, and app usage history.',
          style: TextStyle(color: p.inkSecondary, height: 1.45),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: p.warning),
            child: const Text('Reset'),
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
          success ? 'Statistics cleared' : 'Could not reset statistics',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildLivePreview(p),
              const SizedBox(height: 24),
              _buildSectionTitle(p, 'Appearance'),
              const SizedBox(height: 10),
              _buildThemeSelector(p),
              const SizedBox(height: 24),
              _buildSectionTitle(p, 'Breath duration'),
              const SizedBox(height: 10),
              _buildDelaySection(p),
              const SizedBox(height: 24),
              _buildSectionTitle(p, 'Time limit options'),
              const SizedBox(height: 10),
              _buildTimeLimitsSection(p),
              const SizedBox(height: 24),
              _buildSectionTitle(p, 'Screen background'),
              const SizedBox(height: 10),
              _buildColorSection(p),
              const SizedBox(height: 24),
              _buildSectionTitle(p, 'Messages'),
              const SizedBox(height: 10),
              _buildMessagesSection(p),
              const SizedBox(height: 24),
              _buildSectionTitle(p, 'Advanced'),
              const SizedBox(height: 10),
              _buildAdvancedSection(p),
              const SizedBox(height: 24),
              _buildSectionTitle(p, 'Data'),
              const SizedBox(height: 10),
              _buildDataSection(p),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: _saveSettings,
                child: const Text('Save changes'),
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

  Widget _buildLivePreview(MistPalette p) {
    final isLightBg = _backgroundColor.computeLuminance() > 0.45;
    final fg = isLightBg ? const Color(0xFF1A2420) : const Color(0xFFECF2EE);
    final fgMuted = fg.withValues(alpha: 0.65);
    final haloColor = fg.withValues(alpha: 0.14);
    final centerGlow = Color.lerp(_backgroundColor, fg, 0.10)!;
    final message = _messageController.text.trim().isNotEmpty
        ? _messageController.text.trim()
        : 'Take a moment to breathe and be present.';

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
            'Before opening app',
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

  Widget _buildThemeSelector(MistPalette p) {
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
              _themeOption(p, 'System', ThemeMode.system, currentMode),
              _themeOption(p, 'Light', ThemeMode.light, currentMode),
              _themeOption(p, 'Dark', ThemeMode.dark, currentMode),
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

  Widget _buildDelaySection(MistPalette p) {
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
                'Breathing delay',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.ink,
                ),
              ),
              Text(
                '$_delaySeconds ${_delaySeconds == 1 ? 'second' : 'seconds'}',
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

  Widget _buildTimeLimitsSection(MistPalette p) {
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
            'Choose up to 3 session durations shown after your breath.',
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
                        const SnackBar(
                          content: Text('Maximum 3 options allowed'),
                        ),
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
                    '$minutes min',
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

  Widget _buildColorSection(MistPalette p) {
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
              message: swatch.name,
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

  Widget _buildAdvancedSection(MistPalette p) {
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
                  'Pause timer when leaving app',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Freeze the countdown when you switch apps or lock your screen',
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

  Widget _buildDataSection(MistPalette p) {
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
                  'Reset statistics',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Clear all recorded breaths and usage stats',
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
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesSection(MistPalette p) {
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
            'Breathing message',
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
            decoration: const InputDecoration(
              hintText: 'Take a moment to breathe and be present.',
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Time expired message',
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
            decoration: const InputDecoration(
              hintText:
                  'Your mindful time is complete. How much more time would you like?',
            ),
          ),
        ],
      ),
    );
  }
}
