import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import '../l10n/app_localizations.dart';
import '../models/stats_models.dart';
import '../services/app_monitor_service.dart';
import '../services/settings_repository.dart';
import '../theme/app_theme.dart';
import '../widgets/app_icon_badge.dart';
import '../widgets/section_header.dart';
import 'app_selection_screen.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  List<String> _selectedApps = [];
  Map<String, String> _appNames = {};
  Map<String, String> _iconPaths = {};
  int _delaySeconds = 5;
  String? _mindfulMessage;
  Color _backgroundColor = AppTheme.defaultPauseColor;
  List<int> _timeLimitOptions = [2, 5, 10];
  String? _timeExpiredMessage;
  bool _pauseTimerOnLeave = false;
  bool _isMonitoring = false;
  bool _isLoading = true;
  bool _notificationGranted = true;
  bool _exactAlarmGranted = true;
  bool _optionalBannerDismissed = false;
  MindfulStats _todayStats = const MindfulStats();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
    _loadTodayStats();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadTodayStats();
      _refreshOptionalPermissions();
    }
  }

  Future<void> _refreshOptionalPermissions() async {
    final notification = await Permission.notification.isGranted;
    final exactAlarm = await Permission.scheduleExactAlarm.isGranted;
    if (!mounted) return;
    setState(() {
      _notificationGranted = notification;
      _exactAlarmGranted = exactAlarm;
    });
  }

  Future<void> _dismissOptionalBanner() async {
    await SettingsRepository.setOptionalBannerDismissed(true);
    if (!mounted) return;
    setState(() => _optionalBannerDismissed = true);
  }

  Future<void> _requestNotificationPermission() async {
    await Permission.notification.request();
    await _refreshOptionalPermissions();
  }

  Future<void> _requestExactAlarmPermission() async {
    await Permission.scheduleExactAlarm.request();
    await _refreshOptionalPermissions();
  }

  Future<void> _loadTodayStats() async {
    final stats = await AppMonitorService.getStats(StatsRange.today);
    if (!mounted) return;
    setState(() => _todayStats = stats);
  }

  Future<void> _loadSettings() async {
    setState(() => _isLoading = true);

    final settings = await SettingsRepository.load();
    var monitoring = settings.isMonitoring;
    if (settings.selectedApps.isEmpty && monitoring) {
      monitoring = false;
      await SettingsRepository.setIsMonitoring(false);
      await AppMonitorService.stopMonitoring();
    }
    final notificationGranted = await Permission.notification.isGranted;
    final exactAlarmGranted = await Permission.scheduleExactAlarm.isGranted;

    if (!mounted) return;
    setState(() {
      _selectedApps = settings.selectedApps;
      _appNames = settings.appNames;
      _iconPaths = settings.iconPaths;
      _delaySeconds = settings.delaySeconds;
      _mindfulMessage = settings.mindfulMessage;
      _backgroundColor = settings.backgroundColor;
      _timeLimitOptions = settings.timeLimitOptions;
      _timeExpiredMessage = settings.timeExpiredMessage;
      _pauseTimerOnLeave = settings.pauseTimerOnLeave;
      _isMonitoring = monitoring;
      _optionalBannerDismissed = settings.optionalPermissionsBannerDismissed;
      _notificationGranted = notificationGranted;
      _exactAlarmGranted = exactAlarmGranted;
      _isLoading = false;
    });

    if (_isMonitoring) {
      final usageGranted = await AppMonitorService.isUsageAccessGranted();
      final overlayGranted = await Permission.systemAlertWindow.isGranted;
      if (usageGranted && overlayGranted) {
        await AppMonitorService.startMonitoring();
      }
    }
  }

  Future<void> _saveSettings() async {
    final l10n = AppLocalizations.of(context)!;
    final shouldStop = _selectedApps.isEmpty && _isMonitoring;
    if (shouldStop && mounted) {
      setState(() => _isMonitoring = false);
    }
    await SettingsRepository.save(
      MonitorSettings(
        selectedApps: _selectedApps,
        appNames: _appNames,
        iconPaths: _iconPaths,
        delaySeconds: _delaySeconds,
        mindfulMessage: _mindfulMessage,
        backgroundColor: _backgroundColor,
        timeLimitOptions: _timeLimitOptions,
        timeExpiredMessage: _timeExpiredMessage,
        pauseTimerOnLeave: _pauseTimerOnLeave,
        isMonitoring: shouldStop ? false : _isMonitoring,
      ),
      defaultMindfulMessage: l10n.defaultMindfulMessage,
      defaultTimeExpiredMessage: l10n.defaultTimeExpiredMessage,
    );
    await AppMonitorService.syncConfig();
    if (shouldStop) {
      await AppMonitorService.stopMonitoring();
    }
  }

  Future<void> _toggleMonitoring() async {
    final l10n = AppLocalizations.of(context)!;
    if (_selectedApps.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.homeSelectAtLeastOneApp)));
      }
      return;
    }

    if (_delaySeconds < 1 || _delaySeconds > 30) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.homeDelayRangeError)));
      }
      return;
    }

    setState(() => _isMonitoring = !_isMonitoring);
    await _saveSettings();

    if (_isMonitoring) {
      final success = await AppMonitorService.startMonitoring();
      if (!success && mounted) {
        setState(() => _isMonitoring = false);
        await _saveSettings();
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.homeStartMonitoringError)));
      } else if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.homeMindfulPauseActive)));
      }
    } else {
      await AppMonitorService.stopMonitoring();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.homeMindfulPausePaused)));
      }
    }
  }

  Future<void> _navigateToAppSelection() async {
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
      final nextApps = List<String>.from(result['selectedApps']);
      final nextNames = Map<String, String>.from(result['appNames']);
      final nextIcons = result['iconPaths'] != null
          ? Map<String, String>.from(result['iconPaths'] as Map)
          : _iconPaths;
      setState(() {
        _selectedApps = nextApps;
        _appNames = nextNames;
        _iconPaths = nextIcons;
      });
      await _saveSettings();
    }
  }

  Future<void> _navigateToSettings() async {
    final l10n = AppLocalizations.of(context)!;
    final effectiveMindful =
        (_mindfulMessage != null && _mindfulMessage!.isNotEmpty)
        ? _mindfulMessage!
        : l10n.defaultMindfulMessage;
    final effectiveTimeExpired =
        (_timeExpiredMessage != null && _timeExpiredMessage!.isNotEmpty)
        ? _timeExpiredMessage!
        : l10n.defaultTimeExpiredMessage;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(
          selectedApps: _selectedApps,
          appNames: _appNames,
          iconPaths: _iconPaths,
          delaySeconds: _delaySeconds,
          mindfulMessage: effectiveMindful,
          backgroundColor: _backgroundColor,
          timeLimitOptions: _timeLimitOptions,
          timeExpiredMessage: effectiveTimeExpired,
          pauseTimerOnLeave: _pauseTimerOnLeave,
        ),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        if (result['selectedApps'] != null) {
          _selectedApps = List<String>.from(result['selectedApps'] as List);
        }
        if (result['appNames'] != null) {
          _appNames = Map<String, String>.from(result['appNames'] as Map);
        }
        if (result['iconPaths'] != null) {
          _iconPaths = Map<String, String>.from(result['iconPaths'] as Map);
        }
        _delaySeconds = result['delaySeconds'] as int;
        _mindfulMessage = result['mindfulMessage'] as String;
        _backgroundColor = result['backgroundColor'] as Color;
        _timeLimitOptions = List<int>.from(result['timeLimitOptions'] as List);
        _timeExpiredMessage = result['timeExpiredMessage'] as String;
        _pauseTimerOnLeave = result['pauseTimerOnLeave'] as bool;
      });
      await _saveSettings();
    }
    await _loadTodayStats();
    await _refreshOptionalPermissions();
  }

  Future<void> _navigateToStats() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatsScreen(iconPaths: _iconPaths),
      ),
    );
    await _loadTodayStats();
  }

  @override
  Widget build(BuildContext context) {
    final p = MistPalette.of(context);
    final l10n = AppLocalizations.of(context)!;

    if (_isLoading) {
      return Scaffold(
        body: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2.5, color: p.accent),
          ),
        ),
      );
    }

    final appCount = _selectedApps.length;
    final statusSubtitle = _isMonitoring
        ? l10n.homeWatchingApps(appCount)
        : appCount == 0
        ? l10n.homeChooseAppsSubtitle
        : l10n.homeReadyForApps(appCount);

    return Scaffold(
      appBar: AppBar(
        title: Padding(
          padding: const EdgeInsets.only(left: 4),
          child: Text(l10n.appName),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: TextButton(
              onPressed: _navigateToSettings,
              style: TextButton.styleFrom(
                backgroundColor: p.surfaceMuted,
                foregroundColor: p.inkSecondary,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
                shape: const StadiumBorder(),
              ),
              child: Text(l10n.settings),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildStatusCard(p, l10n, statusSubtitle),
              if (!_optionalBannerDismissed &&
                  (!_notificationGranted || !_exactAlarmGranted)) ...[
                const SizedBox(height: 16),
                _buildOptionalPermissionsBanner(p, l10n),
              ],
              const SizedBox(height: 20),
              SectionHeader(
                title: l10n.today,
                actionLabel: l10n.stats,
                onAction: _navigateToStats,
              ),
              const SizedBox(height: 4),
              _buildTodayStatsCard(p, l10n),
              const SizedBox(height: 20),
              SectionHeader(
                title: l10n.homeMonitoredApps,
                actionLabel: _selectedApps.isEmpty ? l10n.add : l10n.edit,
                onAction: _navigateToAppSelection,
              ),
              const SizedBox(height: 4),
              _buildSelectedAppsSection(p, l10n),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(
    MistPalette p,
    AppLocalizations l10n,
    String subtitle,
  ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 280),
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.3, -0.3),
                    colors: _isMonitoring
                        ? [p.accentSoft, p.statusActive]
                        : [p.divider, p.statusIdle],
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _isMonitoring
                          ? l10n.homeMonitoringActive
                          : l10n.homeMonitoringOff,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        letterSpacing: -0.2,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 13.5, color: p.inkSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (_isMonitoring)
            OutlinedButton(
              onPressed: _toggleMonitoring,
              style: OutlinedButton.styleFrom(
                backgroundColor: p.surface,
                foregroundColor: p.ink,
                side: BorderSide(color: p.divider, width: 1),
              ),
              child: Text(l10n.homeStopMonitoring),
            )
          else
            FilledButton(
              onPressed: _selectedApps.isEmpty ? null : _toggleMonitoring,
              child: Text(l10n.homeStartMonitoring),
            ),
        ],
      ),
    );
  }

  Widget _buildOptionalPermissionsBanner(MistPalette p, AppLocalizations l10n) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 14, 14, 16),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: p.divider),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.homeOptionalBannerTitle,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: p.inkSecondary,
                  ),
                ),
              ),
              TextButton(
                onPressed: _dismissOptionalBanner,
                style: TextButton.styleFrom(
                  foregroundColor: p.inkTertiary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  l10n.homeOptionalBannerDismiss,
                  style: const TextStyle(fontSize: 12.5),
                ),
              ),
            ],
          ),
          if (!_notificationGranted) ...[
            const SizedBox(height: 10),
            _buildOptionalPermissionRow(
              p,
              title: l10n.permissionsNotificationsTitle,
              subtitle: l10n.homeOptionalNotificationsShort,
              actionLabel: l10n.enable,
              onPressed: _requestNotificationPermission,
            ),
          ],
          if (!_exactAlarmGranted) ...[
            const SizedBox(height: 10),
            _buildOptionalPermissionRow(
              p,
              title: l10n.permissionsExactAlarmsTitle,
              subtitle: l10n.homeOptionalExactAlarmsShort,
              actionLabel: l10n.enable,
              onPressed: _requestExactAlarmPermission,
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOptionalPermissionRow(
    MistPalette p, {
    required String title,
    required String subtitle,
    required String actionLabel,
    required VoidCallback onPressed,
  }) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                subtitle,
                style: TextStyle(fontSize: 12.5, color: p.inkSecondary),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        TextButton(
          onPressed: onPressed,
          style: TextButton.styleFrom(
            foregroundColor: p.accent,
            backgroundColor: p.surfaceMuted,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
            shape: const StadiumBorder(),
            minimumSize: Size.zero,
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(actionLabel, style: const TextStyle(fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildSelectedAppsSection(MistPalette p, AppLocalizations l10n) {
    if (_selectedApps.isEmpty) {
      return InkWell(
        onTap: _navigateToAppSelection,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: p.divider),
          ),
          child: Column(
            children: [
              Icon(Icons.apps_rounded, size: 28, color: p.inkTertiary),
              const SizedBox(height: 10),
              Text(
                l10n.homeNoAppsSelected,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                l10n.homeNoAppsSelectedHint,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13.5, color: p.inkSecondary),
              ),
            ],
          ),
        ),
      );
    }

    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: _selectedApps.map((packageName) {
        final name = _appNames[packageName] ?? packageName;
        return Container(
          padding: const EdgeInsets.fromLTRB(10, 8, 14, 8),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconBadge(
                iconPath: _iconPaths[packageName],
                size: 28,
                iconSize: 16,
              ),
              const SizedBox(width: 10),
              Flexible(
                child: Text(
                  name,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: p.ink,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildTodayStatsCard(MistPalette p, AppLocalizations l10n) {
    final brakePercent = (_todayStats.brakeRate * 100).round();
    final avoidedSub = _todayStats.totalAttempts == 0
        ? l10n.homeNoAttemptsYet
        : l10n.homePercentOfTotal(brakePercent, _todayStats.totalAttempts);

    return InkWell(
      onTap: _navigateToStats,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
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
                    l10n.homeEntriesAvoided,
                    style: TextStyle(fontSize: 12.5, color: p.inkSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_todayStats.avoidedCount}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.4,
                      color: p.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    avoidedSub,
                    style: TextStyle(fontSize: 12, color: p.inkTertiary),
                  ),
                ],
              ),
            ),
            Container(width: 1, height: 48, color: p.divider),
            const SizedBox(width: 18),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.homeMindfulTime,
                    style: TextStyle(fontSize: 12.5, color: p.inkSecondary),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    MindfulStats.formatDuration(_todayStats.mindfulPauseMs),
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w600,
                      letterSpacing: -0.4,
                      color: p.ink,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.homeInBreathTimeToday,
                    style: TextStyle(fontSize: 12, color: p.inkTertiary),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.inkTertiary, size: 22),
          ],
        ),
      ),
    );
  }
}
