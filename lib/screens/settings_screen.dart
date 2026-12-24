import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import '../l10n/app_localizations.dart';
import '../services/app_monitor_service.dart';
import '../services/settings_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/section_header.dart';
import '../widgets/settings/pause_customization_section.dart';
import '../widgets/settings/settings_collapsible_card.dart';
import '../widgets/settings/settings_core_sections.dart';
import 'app_selection_screen.dart';

class SettingsScreen extends StatefulWidget {
  final List<String> selectedApps;
  final Map<String, String> appNames;
  final Map<String, String> iconPaths;
  final int delaySeconds;
  final String? mindfulMessage;
  final Color backgroundColor;
  final List<int> timeLimitOptions;
  final String? timeExpiredMessage;
  final bool pauseTimerOnLeave;

  const SettingsScreen({
    super.key,
    this.selectedApps = const [],
    this.appNames = const {},
    this.iconPaths = const {},
    this.delaySeconds = 5,
    this.mindfulMessage,
    this.backgroundColor = AppTheme.defaultPauseColor,
    this.timeLimitOptions = const [2, 5, 10],
    this.timeExpiredMessage,
    this.pauseTimerOnLeave = false,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen>
    with WidgetsBindingObserver {
  late List<String> _selectedApps;
  late Map<String, String> _appNames;
  late Map<String, String> _iconPaths;
  late int _delaySeconds;
  late TextEditingController _messageController;
  late Color _backgroundColor;
  late List<int> _timeLimitOptions;
  late TextEditingController _timeExpiredMessageController;
  late bool _pauseTimerOnLeave;
  bool _messagesInitialized = false;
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
    _iconPaths = Map<String, String>.from(widget.iconPaths);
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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_messagesInitialized) return;
    _messagesInitialized = true;
    final l10n = AppLocalizations.of(context)!;
    if (_messageController.text.isEmpty) {
      _messageController.text = l10n.defaultMindfulMessage;
    }
    if (_timeExpiredMessageController.text.isEmpty) {
      _timeExpiredMessageController.text = l10n.defaultTimeExpiredMessage;
    }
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
          iconPaths: _iconPaths,
        ),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      final apps = List<String>.from(result['selectedApps'] as List);
      final names = Map<String, String>.from(result['appNames'] as Map);
      final icons = result['iconPaths'] != null
          ? Map<String, String>.from(result['iconPaths'] as Map)
          : _iconPaths;
      setState(() {
        _selectedApps = apps;
        _appNames = names;
        _iconPaths = icons;
      });
    }
  }

  void _toggleTimeLimitOption(int minutes) {
    final l10n = AppLocalizations.of(context)!;
    setState(() {
      if (_timeLimitOptions.contains(minutes)) {
        _timeLimitOptions.remove(minutes);
      } else if (_timeLimitOptions.length < 3) {
        _timeLimitOptions.add(minutes);
        _timeLimitOptions.sort();
      } else {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.settingsMaxOptionsError)));
      }
    });
  }

  String _formatSelectedAppsSummary(AppLocalizations l10n) {
    if (_selectedApps.isEmpty) return l10n.settingsSelectedAppsNone;
    final names = _selectedApps.map((pkg) => _appNames[pkg] ?? pkg).toList();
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
      'iconPaths': _iconPaths,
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
              SelectedAppsRow(
                summary: _formatSelectedAppsSummary(l10n),
                onTap: _openAppSelection,
              ),
              const SizedBox(height: 24),
              SectionHeader(title: l10n.settingsAppearance),
              const SizedBox(height: 10),
              const ThemeModeSelector(),
              const SizedBox(height: 24),
              SectionHeader(title: l10n.settingsBreathDuration),
              const SizedBox(height: 10),
              BreathingDelaySection(
                delaySeconds: _delaySeconds,
                onChanged: (seconds) =>
                    setState(() => _delaySeconds = seconds),
              ),
              const SizedBox(height: 24),
              SectionHeader(title: l10n.settingsTimeLimitOptions),
              const SizedBox(height: 10),
              TimeLimitsSection(
                selectedOptions: _timeLimitOptions,
                onToggleOption: _toggleTimeLimitOption,
              ),
              const SizedBox(height: 24),
              SettingsCollapsibleCard(
                title: l10n.settingsCustomization,
                subtitle: l10n.settingsCustomizationDesc,
                expanded: _customizationExpanded,
                onToggle: () => setState(
                  () => _customizationExpanded = !_customizationExpanded,
                ),
                children: [
                  PauseLivePreview(
                    backgroundColor: _backgroundColor,
                    delaySeconds: _delaySeconds,
                    message: _messageController.text,
                  ),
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
                  PauseColorSwatches(
                    selectedColor: _backgroundColor,
                    onSelected: (color) =>
                        setState(() => _backgroundColor = color),
                  ),
                  const SizedBox(height: 20),
                  PauseMessagesFields(
                    messageController: _messageController,
                    timeExpiredMessageController: _timeExpiredMessageController,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SettingsCollapsibleCard(
                title: l10n.settingsAdvanced,
                subtitle: l10n.settingsAdvancedDesc,
                expanded: _advancedExpanded,
                onToggle: () =>
                    setState(() => _advancedExpanded = !_advancedExpanded),
                children: [
                  PauseOnLeaveRow(
                    value: _pauseTimerOnLeave,
                    onChanged: (value) =>
                        setState(() => _pauseTimerOnLeave = value),
                  ),
                  if (!_notificationGranted || !_exactAlarmGranted) ...[
                    const SizedBox(height: 16),
                    Divider(height: 1, color: p.divider),
                    const SizedBox(height: 16),
                    OptionalPermissionsBlock(
                      notificationGranted: _notificationGranted,
                      exactAlarmGranted: _exactAlarmGranted,
                      onRequestNotification: _requestNotificationPermission,
                      onRequestExactAlarm: _requestExactAlarmPermission,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Divider(height: 1, color: p.divider),
                  const SizedBox(height: 16),
                  ResetStatsRow(onReset: _confirmResetStats),
                  const SizedBox(height: 16),
                  Divider(height: 1, color: p.divider),
                  const SizedBox(height: 14),
                  const DigitalWellbeingNote(),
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
}
