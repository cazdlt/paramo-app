import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import '../l10n/app_localizations.dart';
import '../services/app_monitor_service.dart';
import '../services/settings_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import 'app_selection_screen.dart';

class SettingsScreen extends StatefulWidget {
  final List<String> selectedApps;
  final Map<String, String> appNames;
  final int delaySeconds;
  final String mindfulMessage;
  final Color backgroundColor;
  final List<int> timeLimitOptions;
  final String timeExpiredMessage;
  final bool pauseTimerOnLeave;

  const SettingsScreen({
    super.key,
    this.selectedApps = const [],
    this.appNames = const {},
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

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  late List<String> _selectedApps;
  late Map<String, String> _appNames;
  late int _delaySeconds;
  late TextEditingController _messageController;
  late Color _backgroundColor;
  late List<int> _timeLimitOptions;
  late TextEditingController _timeExpiredMessageController;
  late bool _pauseTimerOnLeave;
  bool _customizationExpanded = false;
  bool _advancedExpanded = false;
  bool _notificationGranted = true;
  bool _exactAlarmGranted = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _selectedApps = List<String>.from(widget.selectedApps);
    _appNames = Map<String, String>.from(widget.appNames);
    _delaySeconds = widget.delaySeconds;
    _messageController = TextEditingController(text: widget.mindfulMessage)
      ..addListener(_onMessageChanged);
    _backgroundColor = widget.backgroundColor;
    _timeLimitOptions = List<int>.from(widget.timeLimitOptions);
    _timeExpiredMessageController = TextEditingController(
      text: widget.timeExpiredMessage,
    );
    _pauseTimerOnLeave = widget.pauseTimerOnLeave;
    _checkOptionalPermissions();
  }

  void _onMessageChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _messageController.removeListener(_onMessageChanged);
    _messageController.dispose();
    _timeExpiredMessageController.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkOptionalPermissions();
    }
  }

  Future<void> _checkOptionalPermissions() async {
    final notification = await Permission.notification.isGranted;
    final exactAlarm = await Permission.scheduleExactAlarm.isGranted;
    if (!mounted) return;
    setState(() {
      _notificationGranted = notification;
      _exactAlarmGranted = exactAlarm;
    });
  }

  Future<void> _requestNotificationPermission() async {
    await Permission.notification.request();
    await _checkOptionalPermissions();
  }

  Future<void> _requestExactAlarmPermission() async {
    await Permission.scheduleExactAlarm.request();
    await _checkOptionalPermissions();
  }

  Future<void> _openAppSelection() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AppSelectionScreen(
          selectedApps: _selectedApps,
          appNames: _appNames,
        ),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      final apps = List<String>.from(result['selectedApps'] as List);
      final names = Map<String, String>.from(result['appNames'] as Map);
      setState(() {
        _selectedApps = apps;
        _appNames = names;
      });
    }
  }

  String _formatSelectedAppsSummary(AppLocalizations l10n) {
    if (_selectedApps.isEmpty) return l10n.settingsSelectedAppsNone;
    final names = _selectedApps
        .map((pkg) => _appNames[pkg] ?? pkg)
        .toList();
    if (names.length <= 2) return names.join(', ');
    return l10n.settingsSelectedAppsAndMore(
      names.take(2).join(', '),
      names.length - 2,
    );
  }

  Future<void> _saveSettings() async {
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

    if (_selectedApps.isEmpty) {
      final isMonitoring = await SettingsRepository.loadIsMonitoring();
      if (isMonitoring) {
        await SettingsRepository.setIsMonitoring(false);
        await AppMonitorService.stopMonitoring();
      }
    }

    if (!mounted) return;
    Navigator.pop(context, {
      'selectedApps': _selectedApps,
      'appNames': _appNames,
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
              _buildSelectedAppsRow(p, l10n),
              const SizedBox(height: 24),
              SectionHeader(title: l10n.settingsAppearance),
              const SizedBox(height: 10),
              _buildThemeSelector(p, l10n),
              const SizedBox(height: 24),
              SectionHeader(title: l10n.settingsBreathDuration),
              const SizedBox(height: 10),
              _buildDelaySection(p, l10n),
              const SizedBox(height: 24),
              SectionHeader(title: l10n.settingsTimeLimitOptions),
              const SizedBox(height: 10),
              _buildTimeLimitsSection(p, l10n),
              const SizedBox(height: 24),
              _buildCollapsibleCard(
                p,
                title: l10n.settingsCustomization,
                subtitle: l10n.settingsCustomizationDesc,
                expanded: _customizationExpanded,
                onToggle: () => setState(
                  () => _customizationExpanded = !_customizationExpanded,
                ),
                children: [
                  _buildLivePreview(p, l10n),
                  const SizedBox(height: 20),
                  Text(
                    l10n.settingsScreenBackground,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: p.ink,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _buildColorSwatches(p, l10n),
                  const SizedBox(height: 20),
                  _buildMessagesFields(p, l10n),
                ],
              ),
              const SizedBox(height: 12),
              _buildCollapsibleCard(
                p,
                title: l10n.settingsAdvanced,
                subtitle: l10n.settingsAdvancedDesc,
                expanded: _advancedExpanded,
                onToggle: () =>
                    setState(() => _advancedExpanded = !_advancedExpanded),
                children: [
                  _buildPauseOnLeaveRow(p, l10n),
                  if (!_notificationGranted || !_exactAlarmGranted) ...[
                    const SizedBox(height: 16),
                    Divider(height: 1, color: p.divider),
                    const SizedBox(height: 16),
                    _buildOptionalPermissionsBlock(p, l10n),
                  ],
                  const SizedBox(height: 16),
                  Divider(height: 1, color: p.divider),
                  const SizedBox(height: 16),
                  _buildResetStatsRow(p, l10n),
                  const SizedBox(height: 16),
                  Divider(height: 1, color: p.divider),
                  const SizedBox(height: 14),
                  _buildDigitalWellbeingNote(p, l10n),
                ],
              ),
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

  Widget _buildSelectedAppsRow(MistPalette p, AppLocalizations l10n) {
    return InkWell(
      onTap: _openAppSelection,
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
                    _formatSelectedAppsSummary(l10n),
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
          const SizedBox(height: 6),
          Text(
            l10n.settingsBreathingDelayHint,
            style: TextStyle(fontSize: 13.5, height: 1.4, color: p.inkSecondary),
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
              final label = l10n.settingsMinutesChip(minutes);
              return Semantics(
                button: true,
                selected: isSelected,
                label: label,
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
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

  Widget _buildCollapsibleCard(
    MistPalette p, {
    required String title,
    required String subtitle,
    required bool expanded,
    required VoidCallback onToggle,
    required List<Widget> children,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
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
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 13,
                            color: p.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  AnimatedRotation(
                    turns: expanded ? 0.5 : 0,
                    duration: const Duration(milliseconds: 180),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: p.inkSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            Divider(height: 1, indent: 18, endIndent: 18, color: p.divider),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 16, 18, 18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildColorSwatches(MistPalette p, AppLocalizations l10n) {
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: AppTheme.pauseSwatches.map((swatch) {
        final isSelected =
            _backgroundColor.toARGB32() == swatch.color.toARGB32();
        final name = _swatchName(l10n, swatch.id);
        return Semantics(
          button: true,
          selected: isSelected,
          label: name,
          excludeSemantics: true,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _backgroundColor = swatch.color),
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

  Widget _buildPauseOnLeaveRow(MistPalette p, AppLocalizations l10n) {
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
        Switch(
          value: _pauseTimerOnLeave,
          onChanged: (value) => setState(() => _pauseTimerOnLeave = value),
        ),
      ],
    );
  }

  Widget _buildOptionalPermissionsBlock(MistPalette p, AppLocalizations l10n) {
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
        if (!_notificationGranted) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.permissionsNotificationsTitle,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.permissionsNotificationsDesc,
                      style: TextStyle(fontSize: 12.5, color: p.inkSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: _requestNotificationPermission,
                style: TextButton.styleFrom(
                  foregroundColor: p.accent,
                  backgroundColor: p.surfaceMuted,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: const StadiumBorder(),
                ),
                child: Text(l10n.enable),
              ),
            ],
          ),
        ],
        if (!_exactAlarmGranted) ...[
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.permissionsExactAlarmsTitle,
                      style: TextStyle(
                        fontSize: 14.5,
                        fontWeight: FontWeight.w500,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.permissionsExactAlarmsDesc,
                      style: TextStyle(fontSize: 12.5, color: p.inkSecondary),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              TextButton(
                onPressed: _requestExactAlarmPermission,
                style: TextButton.styleFrom(
                  foregroundColor: p.accent,
                  backgroundColor: p.surfaceMuted,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: const StadiumBorder(),
                ),
                child: Text(l10n.enable),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildResetStatsRow(MistPalette p, AppLocalizations l10n) {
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
    );
  }

  Widget _buildDigitalWellbeingNote(MistPalette p, AppLocalizations l10n) {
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

  Widget _buildMessagesFields(MistPalette p, AppLocalizations l10n) {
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
          controller: _messageController,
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
          controller: _timeExpiredMessageController,
          maxLines: 3,
          maxLength: 200,
          decoration: InputDecoration(hintText: l10n.defaultTimeExpiredMessage),
        ),
      ],
    );
  }
}
