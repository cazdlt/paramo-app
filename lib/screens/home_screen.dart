import 'dart:convert';
import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  String _mindfulMessage = "Take a moment to breathe and be present.";
  Color _backgroundColor = AppTheme.defaultPauseColor;
  List<int> _timeLimitOptions = [2, 5, 10];
  String _timeExpiredMessage =
      "Your mindful time is complete. How much more time would you like?";
  bool _pauseTimerOnLeave = false;
  bool _isMonitoring = false;
  bool _isLoading = true;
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
    }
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
    final message =
        prefs.getString('mindful_message') ??
        "Take a moment to breathe and be present.";
    final backgroundColorValue =
        prefs.getInt('background_color') ??
        AppTheme.defaultPauseColor.toARGB32();
    final timeLimitOptionsJson = prefs.getString('time_limit_options');
    final timeLimitOptions = timeLimitOptionsJson != null
        ? List<int>.from(json.decode(timeLimitOptionsJson))
        : [2, 5, 10];
    final timeExpiredMessage =
        prefs.getString('time_expired_message') ??
        "Your mindful time is complete. How much more time would you like?";
    final pauseTimerOnLeave = prefs.getBool('pause_timer_on_leave') ?? false;
    final monitoring = prefs.getBool('is_monitoring') ?? false;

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
      _isLoading = false;
    });

    if (_isMonitoring) {
      await AppMonitorService.startMonitoring();
    }
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_apps', json.encode(_selectedApps));
    await prefs.setString('app_names', json.encode(_appNames));
    await prefs.setInt('delay_seconds', _delaySeconds);
    await prefs.setString('mindful_message', _mindfulMessage);
    await prefs.setInt('background_color', _backgroundColor.toARGB32());
    await prefs.setString('time_limit_options', json.encode(_timeLimitOptions));
    await prefs.setString('time_expired_message', _timeExpiredMessage);
    await prefs.setBool('pause_timer_on_leave', _pauseTimerOnLeave);
    await prefs.setBool('is_monitoring', _isMonitoring);
    await AppMonitorService.syncConfig();
  }

  Future<void> _toggleMonitoring() async {
    if (_selectedApps.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select at least one app first')),
        );
      }
      return;
    }

    if (_delaySeconds < 1 || _delaySeconds > 30) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Delay must be between 1 and 30 seconds'),
          ),
        );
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
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Could not start monitoring. Check permissions and try again.',
            ),
          ),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Mindful pause active')));
      }
    } else {
      await AppMonitorService.stopMonitoring();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Mindful pause paused')));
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
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SettingsScreen(
          delaySeconds: _delaySeconds,
          mindfulMessage: _mindfulMessage,
          backgroundColor: _backgroundColor,
          timeLimitOptions: _timeLimitOptions,
          timeExpiredMessage: _timeExpiredMessage,
          pauseTimerOnLeave: _pauseTimerOnLeave,
        ),
      ),
    );

    if (result != null && result is Map<String, dynamic>) {
      setState(() {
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
        ? 'Watching $appCount ${appCount == 1 ? 'app' : 'apps'} quietly'
        : appCount == 0
        ? 'Choose apps to take a breath before opening'
        : 'Ready for $appCount ${appCount == 1 ? 'app' : 'apps'}';

    return Scaffold(
      appBar: AppBar(
        title: const Padding(
          padding: EdgeInsets.only(left: 4),
          child: Text('Páramo'),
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
              child: const Text('Settings'),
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
              _buildStatusCard(p, statusSubtitle),
              const SizedBox(height: 28),
              _buildSectionHeader(
                p,
                title: 'Today',
                actionLabel: 'Stats',
                onAction: _navigateToStats,
              ),
              const SizedBox(height: 12),
              _buildTodayStatsCard(p),
              const SizedBox(height: 28),
              _buildSectionHeader(
                p,
                title: 'Monitored apps',
                actionLabel: _selectedApps.isEmpty ? 'Add' : 'Edit',
                onAction: _navigateToAppSelection,
              ),
              const SizedBox(height: 12),
              _buildSelectedAppsSection(p),
              const SizedBox(height: 28),
              _buildSectionHeader(
                p,
                title: 'Breathing screen',
                actionLabel: 'Adjust',
                onAction: _navigateToSettings,
              ),
              const SizedBox(height: 12),
              _buildPauseSummaryCard(p),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(MistPalette p, String subtitle) {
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
                      _isMonitoring ? 'Monitoring active' : 'Monitoring off',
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
              child: const Text('Stop monitoring'),
            )
          else
            FilledButton(
              onPressed: _selectedApps.isEmpty ? null : _toggleMonitoring,
              child: const Text('Start monitoring'),
            ),
        ],
      ),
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

  Widget _buildSelectedAppsSection(MistPalette p) {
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
                'No apps selected yet',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: p.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Tap here to choose the apps you want a moment before opening.',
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

  Widget _buildTodayStatsCard(MistPalette p) {
    final brakePercent = (_todayStats.brakeRate * 100).round();
    final avoidedSub = _todayStats.totalAttempts == 0
        ? 'No attempts yet'
        : '$brakePercent% of ${_todayStats.totalAttempts}';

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
                    'Entries avoided',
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
                    'Mindful time',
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
                    'In breath time today',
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

  Widget _buildPauseSummaryCard(MistPalette p) {
    final limitsLabel = _timeLimitOptions.isEmpty
        ? 'No limits'
        : '${_timeLimitOptions.join(', ')} min';

    return InkWell(
      onTap: _navigateToSettings,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: p.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: _backgroundColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: p.divider, width: 1),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '$_delaySeconds ${_delaySeconds == 1 ? 'second' : 'seconds'} breath',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.ink,
                  ),
                ),
                const Spacer(),
                Text(
                  limitsLabel,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: p.inkSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              '"$_mindfulMessage"',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: p.inkSecondary,
              ),
            ),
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
