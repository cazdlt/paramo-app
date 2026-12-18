import 'dart:async';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/stats_models.dart';

class LaunchableApp {
  final String packageName;
  final String name;

  const LaunchableApp({required this.packageName, required this.name});
}

class AppMonitorService {
  static const platform = MethodChannel('com.kolibrika.extra_mind_time/monitor');
  static bool _isMonitoring = false;
  static final Map<String, Uint8List?> _iconCache = {};

  static Future<bool> startMonitoring() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final appsJson = prefs.getString('selected_apps');
      final delaySeconds = prefs.getInt('delay_seconds') ?? 5;

      if (appsJson == null || appsJson == '[]') {
        return false;
      }

      if (delaySeconds < 1 || delaySeconds > 30) {
        return false;
      }

      final result = await platform.invokeMethod('startMonitoring');

      if (result == true) {
        _isMonitoring = true;
        return true;
      }
      return false;
    } catch (e) {
      return false;
    }
  }

  static Future<void> stopMonitoring() async {
    try {
      await platform.invokeMethod('stopMonitoring');
      _isMonitoring = false;
    } catch (_) {}
  }

  static Future<void> syncConfig() async {
    try {
      await platform.invokeMethod('syncConfig');
    } catch (_) {}
  }

  static Future<bool> isAccessibilityEnabled() async {
    try {
      return await platform.invokeMethod<bool>('isAccessibilityEnabled') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openAccessibilitySettings() async {
    try {
      await platform.invokeMethod('openAccessibilitySettings');
    } catch (_) {}
  }

  static Future<List<LaunchableApp>> getLaunchableApps() async {
    final rawList = await platform.invokeMethod<List<dynamic>>('getLaunchableApps');
    if (rawList == null) return [];

    return rawList
        .whereType<Map<dynamic, dynamic>>()
        .map(
          (item) => LaunchableApp(
            packageName: item['packageName']?.toString() ?? '',
            name: item['name']?.toString() ?? '',
          ),
        )
        .where((app) => app.packageName.isNotEmpty)
        .toList();
  }

  static Future<Uint8List?> getAppIcon(String packageName) async {
    if (_iconCache.containsKey(packageName)) {
      return _iconCache[packageName];
    }

    try {
      final bytes = await platform.invokeMethod<Uint8List>(
        'getAppIcon',
        {'packageName': packageName},
      );
      _iconCache[packageName] = bytes;
      return bytes;
    } catch (_) {
      return null;
    }
  }

  static Future<MindfulStats> getStats(StatsRange range) async {
    try {
      final raw = await platform.invokeMethod<Map<dynamic, dynamic>>(
        'getStats',
        {'sinceMillis': range.sinceMillis()},
      );
      if (raw == null) return const MindfulStats();
      return MindfulStats.fromMap(raw);
    } catch (_) {
      return const MindfulStats();
    }
  }

  static Future<bool> resetStats() async {
    try {
      return await platform.invokeMethod<bool>('resetStats') ?? false;
    } catch (_) {
      return false;
    }
  }

  static bool isMonitoring() {
    return _isMonitoring;
  }
}
