import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme/app_theme.dart';

class MonitorSettings {
  final List<String> selectedApps;
  final Map<String, String> appNames;
  final Map<String, String> iconPaths;
  final int delaySeconds;
  final String? mindfulMessage;
  final Color backgroundColor;
  final List<int> timeLimitOptions;
  final String? timeExpiredMessage;
  final bool pauseTimerOnLeave;
  final bool isMonitoring;
  final bool hasSeenIntro;
  final bool optionalPermissionsBannerDismissed;

  const MonitorSettings({
    this.selectedApps = const [],
    this.appNames = const {},
    this.iconPaths = const {},
    this.delaySeconds = SettingsRepository.defaultDelaySeconds,
    this.mindfulMessage,
    this.backgroundColor = AppTheme.defaultPauseColor,
    this.timeLimitOptions = SettingsRepository.defaultTimeLimitOptions,
    this.timeExpiredMessage,
    this.pauseTimerOnLeave = false,
    this.isMonitoring = false,
    this.hasSeenIntro = false,
    this.optionalPermissionsBannerDismissed = false,
  });
}

class SettingsRepository {
  static const String selectedAppsKey = 'selected_apps';
  static const String appNamesKey = 'app_names';
  static const String iconPathsKey = 'app_icon_paths';
  static const String delaySecondsKey = 'delay_seconds';
  static const String mindfulMessageKey = 'mindful_message';
  static const String backgroundColorKey = 'background_color';
  static const String timeLimitOptionsKey = 'time_limit_options';
  static const String timeExpiredMessageKey = 'time_expired_message';
  static const String pauseTimerOnLeaveKey = 'pause_timer_on_leave';
  static const String isMonitoringKey = 'is_monitoring';
  static const String hasSeenIntroKey = 'has_seen_intro';
  static const String optionalPermissionsBannerDismissedKey =
      'optional_permissions_banner_dismissed';

  static const int minDelaySeconds = 1;
  static const int maxDelaySeconds = 30;
  static const int defaultDelaySeconds = 5;
  static const int maxTimeLimitOptions = 3;
  static const List<int> defaultTimeLimitOptions = [2, 5, 10];

  static int normalizeDelaySeconds(int value) {
    return value.clamp(minDelaySeconds, maxDelaySeconds);
  }

  static List<int> normalizeTimeLimitOptions(List<int> options) {
    final normalized = options.where((value) => value > 0).toSet().toList()
      ..sort();
    if (normalized.isEmpty) {
      return List<int>.from(defaultTimeLimitOptions);
    }
    if (normalized.length > maxTimeLimitOptions) {
      return normalized.sublist(0, maxTimeLimitOptions);
    }
    return normalized;
  }

  static Future<MonitorSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final selectedApps = _decodeStringList(prefs.getString(selectedAppsKey));
    final rawAppNames = _decodeStringMap(prefs.getString(appNamesKey));
    final storedIconPaths = _decodeStringMap(prefs.getString(iconPathsKey));
    final appNames = <String, String>{};
    final iconPaths = <String, String>{...storedIconPaths};
    for (final entry in rawAppNames.entries) {
      if (entry.key.endsWith('_icon')) {
        final pkg = entry.key.substring(0, entry.key.length - 5);
        if (pkg.isNotEmpty && entry.value.isNotEmpty) {
          iconPaths.putIfAbsent(pkg, () => entry.value);
        }
      } else {
        appNames[entry.key] = entry.value;
      }
    }
    final rawDelay = prefs.getInt(delaySecondsKey) ?? defaultDelaySeconds;
    final delaySeconds = normalizeDelaySeconds(rawDelay);
    final mindfulMessage = prefs.getString(mindfulMessageKey);
    final backgroundColorValue =
        prefs.getInt(backgroundColorKey) ??
        AppTheme.defaultPauseColor.toARGB32();
    final timeLimitOptions = _decodeIntList(
      prefs.getString(timeLimitOptionsKey),
    );
    final timeExpiredMessage = prefs.getString(timeExpiredMessageKey);
    final pauseTimerOnLeave = prefs.getBool(pauseTimerOnLeaveKey) ?? false;
    final isMonitoring = prefs.getBool(isMonitoringKey) ?? false;
    final hasSeenIntro = prefs.getBool(hasSeenIntroKey) ?? false;
    final optionalPermissionsBannerDismissed =
        prefs.getBool(optionalPermissionsBannerDismissedKey) ?? false;

    return MonitorSettings(
      selectedApps: selectedApps,
      appNames: appNames,
      iconPaths: iconPaths,
      delaySeconds: delaySeconds,
      mindfulMessage: mindfulMessage,
      backgroundColor: Color(backgroundColorValue),
      timeLimitOptions: timeLimitOptions,
      timeExpiredMessage: timeExpiredMessage,
      pauseTimerOnLeave: pauseTimerOnLeave,
      isMonitoring: isMonitoring,
      hasSeenIntro: hasSeenIntro,
      optionalPermissionsBannerDismissed: optionalPermissionsBannerDismissed,
    );
  }

  static Future<void> save(
    MonitorSettings settings, {
    String? defaultMindfulMessage,
    String? defaultTimeExpiredMessage,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final normalizedDelay = normalizeDelaySeconds(settings.delaySeconds);
    final normalizedOptions = normalizeTimeLimitOptions(
      settings.timeLimitOptions,
    );

    await prefs.setString(selectedAppsKey, json.encode(settings.selectedApps));
    await prefs.setString(appNamesKey, json.encode(settings.appNames));
    await prefs.setString(iconPathsKey, json.encode(settings.iconPaths));
    await prefs.setInt(delaySecondsKey, normalizedDelay);

    final encodedMindful = _encodeMessage(
      settings.mindfulMessage,
      defaultMindfulMessage,
    );
    if (encodedMindful != null) {
      await prefs.setString(mindfulMessageKey, encodedMindful);
    }

    await prefs.setInt(backgroundColorKey, settings.backgroundColor.toARGB32());
    await prefs.setString(timeLimitOptionsKey, json.encode(normalizedOptions));

    final encodedTimeExpired = _encodeMessage(
      settings.timeExpiredMessage,
      defaultTimeExpiredMessage,
    );
    if (encodedTimeExpired != null) {
      await prefs.setString(timeExpiredMessageKey, encodedTimeExpired);
    }

    await prefs.setBool(pauseTimerOnLeaveKey, settings.pauseTimerOnLeave);
    await prefs.setBool(isMonitoringKey, settings.isMonitoring);
  }

  static Future<List<String>> loadSelectedApps() async {
    final prefs = await SharedPreferences.getInstance();
    return _decodeStringList(prefs.getString(selectedAppsKey));
  }

  static Future<Map<String, String>> loadAppNames() async {
    final prefs = await SharedPreferences.getInstance();
    return _decodeStringMap(prefs.getString(appNamesKey));
  }

  static Future<void> saveSelectedApps(
    List<String> apps,
    Map<String, String> appNames, {
    Map<String, String> iconPaths = const {},
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(selectedAppsKey, json.encode(apps));
    await prefs.setString(appNamesKey, json.encode(appNames));
    await prefs.setString(iconPathsKey, json.encode(iconPaths));
  }

  static Future<void> ensureOnboardingDefaults() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey(delaySecondsKey)) {
      await prefs.setInt(delaySecondsKey, defaultDelaySeconds);
    }
    if (!prefs.containsKey(timeLimitOptionsKey)) {
      await prefs.setString(
        timeLimitOptionsKey,
        json.encode(defaultTimeLimitOptions),
      );
    }
  }

  static Future<bool> loadIsMonitoring() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(isMonitoringKey) ?? false;
  }

  static Future<void> setIsMonitoring(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(isMonitoringKey, value);
  }

  static Future<bool> loadHasSeenIntro() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(hasSeenIntroKey) ?? false;
  }

  static Future<void> setHasSeenIntro(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(hasSeenIntroKey, value);
  }

  static Future<void> setOptionalBannerDismissed(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(optionalPermissionsBannerDismissedKey, value);
  }

  static String? _encodeMessage(String? value, String? defaultMessage) {
    if (value == null) return null;
    final trimmed = value.trim();
    if (trimmed.isEmpty) return '';
    if (defaultMessage != null && trimmed == defaultMessage.trim()) {
      return '';
    }
    return trimmed;
  }

  static List<String> _decodeStringList(String? raw) {
    if (raw == null || raw.isEmpty) return <String>[];
    try {
      final decoded = json.decode(raw);
      if (decoded is! List) return <String>[];
      return decoded
          .whereType<String>()
          .where((value) => value.isNotEmpty)
          .toList();
    } catch (_) {
      return <String>[];
    }
  }

  static Map<String, String> _decodeStringMap(String? raw) {
    if (raw == null || raw.isEmpty) return <String, String>{};
    try {
      final decoded = json.decode(raw);
      if (decoded is! Map) return <String, String>{};
      final result = <String, String>{};
      for (final entry in decoded.entries) {
        final key = entry.key;
        final value = entry.value;
        if (key is String && value is String) {
          result[key] = value;
        }
      }
      return result;
    } catch (_) {
      return <String, String>{};
    }
  }

  static List<int> _decodeIntList(String? raw) {
    if (raw == null || raw.isEmpty) {
      return List<int>.from(defaultTimeLimitOptions);
    }
    try {
      final decoded = json.decode(raw);
      if (decoded is! List) {
        return List<int>.from(defaultTimeLimitOptions);
      }
      final ints = decoded
          .whereType<num>()
          .map((value) => value.toInt())
          .toList();
      return normalizeTimeLimitOptions(ints);
    } catch (_) {
      return List<int>.from(defaultTimeLimitOptions);
    }
  }
}
