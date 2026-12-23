import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../l10n/app_localizations.dart';
import '../models/stats_models.dart';
import '../services/app_monitor_service.dart';
import '../theme/app_theme.dart';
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
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('optional_permissions_banner_dismissed', true);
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

    final prefs = await SharedPreferences.getInstance();

    final appsJson = prefs.getString('selected_apps');
    final apps = appsJson != null
        ? List<String>.from(json.decode(appsJson))
        : <String>[];

    final appNamesJson = prefs.getString('app_names');
    final appNames = appNamesJson != null
        ? Map<String, String>.from(json.decode(appNamesJson))
        : <String, String>{};

    final delay = prefs.getInt('delay_seconds') ?? 5;
    final message = prefs.getString('mindful_message');
    final backgroundColorValue =
        prefs.getInt('background_color') ??
        AppTheme.defaultPauseColor.toARGB32();
    final timeLimitOptionsJson = prefs.getString('time_limit_options');
    final timeLimitOptions = timeLimitOptionsJson != null
        ? List<int>.from(json.decode(timeLimitOptionsJson))
        : [2, 5, 10];
    final timeExpiredMessage = prefs.getString('time_expired_message');
    final pauseTimerOnLeave = prefs.getBool('pause_timer_on_leave') ?? false;
    final monitoring = prefs.getBool('is_monitoring') ?? false;
    final optionalBannerDismissed =
        prefs.getBool('optional_permissions_banner_dismissed') ?? false;
    final notificationGranted = await Permission.notification.isGranted;
    final exactAlarmGranted = await Permission.scheduleExactAlarm.isGranted;

    if (!mounted) return;
    setState(() {
      _selectedApps = apps;
      _appNames = appNames;
      _delaySeconds = delay;
      _mindfulMessage = message;
      _backgroundColor = Color(backgroundColorValue);
      _timeLimitOptions = timeLimitOptions;
      _timeExpiredMessage = timeExpiredMessage;
      _pauseTimerOnLeave = pauseTimerOnLeave;
      _isMonitoring = monitoring;
      _optionalBannerDismissed = optionalBannerDismissed;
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
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_apps', json.encode(_selectedApps));
    await prefs.setString('app_names', json.encode(_appNames));
    await prefs.setInt('delay_seconds', _delaySeconds);
    if (_mindfulMessage != null) {
      await prefs.setString('mindful_message', _mindfulMessage!);
    }
    await prefs.setInt('background_color', _backgroundColor.toARGB32());
    await prefs.setString('time_limit_options', json.encode(_timeLimitOptions));
    if (_timeExpiredMessage != null) {
      await prefs.setString('time_expired_message', _timeExpiredMessage!);
    }
    await prefs.setBool('pause_timer_on_leave', _pauseTimerOnLeave);
    await prefs.setBool('is_monitoring', _isMonitoring);
    await AppMonitorService.syncConfig();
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
        ),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
        _selectedApps = List<String>.from(result['selectedApps']);
        _appNames = Map<String, String>.from(result['appNames']);
      });
      await _saveSettings();
    }
  }

  Future<void> _navigateToSettings() async {
    final l10n = AppLocalizations.of(context)!;
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(
          selectedApps: _selectedApps,
          appNames: _appNames,
          delaySeconds: _delaySeconds,
          mindfulMessage: _mindfulMessage ?? l10n.defaultMindfulMessage,
          backgroundColor: _backgroundColor,
          timeLimitOptions: _timeLimitOptions,
          timeExpiredMessage:
              _timeExpiredMessage ?? l10n.defaultTimeExpiredMessage,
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
        _delaySeconds = result['delaySeconds'] as int;
        _mindfulMessage = result['mindfulMessage'] as String;
        _backgroundColor = result['backgroundColor'] as Color;
        _timeLimitOptions = List<int>.from(result['timeLimitOptions'] as List);
        _timeExpiredMessage = result['timeExpiredMessage'] as String;
        _pauseTimerOnLeave = result['pauseTimerOnLeave'] as bool;
      });
      await _saveSettings();
    } else {
      final prefs = await SharedPreferences.getInstance();
      final appsJson = prefs.getString('selected_apps');
      final appNamesJson = prefs.getString('app_names');
      if (mounted && appsJson != null) {
        setState(() {
          _selectedApps = List<String>.from(json.decode(appsJson));
          _appNames = appNamesJson != null
              ? Map<String, String>.from(json.decode(appNamesJson))
              : <String, String>{};
        });
      }
    }
    await _loadTodayStats();
    await _refreshOptionalPermissions();
  }

  Future<void> _navigateToStats() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => StatsScreen(appNames: _appNames),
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
              const SizedBox(height: 28),
              _buildSectionHeader(
                p,
                title: l10n.today,
                actionLabel: l10n.stats,
                onAction: _navigateToStats,
              ),
              const SizedBox(height: 12),
              _buildTodayStatsCard(p, l10n),
              const SizedBox(height: 28),
              _buildSectionHeader(
                p,
                title: l10n.homeMonitoredApps,
                actionLabel: _selectedApps.isEmpty ? l10n.add : l10n.edit,
                onAction: _navigateToAppSelection,
              ),
              const SizedBox(height: 12),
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

  Widget _buildSectionHeader(
    MistPalette p, {
    required String title,
    required String actionLabel,
    required VoidCallback onAction,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: p.inkSecondary,
            ),
          ),
          GestureDetector(
            onTap: onAction,
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
              child: Text(
                actionLabel,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: p.accent,
                ),
              ),
            ),
          ),
        ],
      ),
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
              _buildAppIcon(packageName, p),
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

  Widget _buildAppIcon(String packageName, MistPalette p) {
    final iconPath = _appNames['${packageName}_icon'];

    if (iconPath != null && iconPath.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.file(
          File(iconPath),
          width: 28,
          height: 28,
          cacheWidth: 96,
          cacheHeight: 96,
          gaplessPlayback: true,
          errorBuilder: (context, error, stackTrace) {
            return _fallbackIcon(p);
          },
        ),
      );
    }

    return _fallbackIcon(p);
  }

  Widget _fallbackIcon(MistPalette p) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: p.surfaceMuted,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(Icons.apps_rounded, size: 16, color: p.inkSecondary),
    );
  }
}
