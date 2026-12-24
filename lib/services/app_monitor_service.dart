import 'dart:async';
import 'dart:collection';
import 'package:flutter/services.dart';
import '../models/stats_models.dart';
import 'settings_repository.dart';

class LaunchableApp {
  final String packageName;
  final String name;

  const LaunchableApp({required this.packageName, required this.name});
}

class AppMonitorService {
  static const platform = MethodChannel('com.kolibrika.paramo/monitor');
  static const int _maxIconCacheSize = 80;
  static final LinkedHashMap<String, Uint8List?> _iconCache =
      LinkedHashMap<String, Uint8List?>();

  static Future<bool> startMonitoring() async {
    try {
      final settings = await SettingsRepository.load();

      if (settings.selectedApps.isEmpty) {
        return false;
      }

      if (settings.delaySeconds < SettingsRepository.minDelaySeconds ||
          settings.delaySeconds > SettingsRepository.maxDelaySeconds) {
        return false;
      }

      final result = await platform.invokeMethod('startMonitoring');
      return result == true;
    } catch (e) {
      return false;
    }
  }

  static Future<void> stopMonitoring() async {
    try {
      await platform.invokeMethod('stopMonitoring');
    } catch (_) {}
  }

  static Future<void> syncConfig() async {
    try {
      await platform.invokeMethod('syncConfig');
    } catch (_) {}
  }

  static Future<bool> isUsageAccessGranted() async {
    try {
      return await platform.invokeMethod<bool>('isUsageAccessGranted') ?? false;
    } catch (_) {
      return false;
    }
  }

  static Future<void> openUsageAccessSettings() async {
    try {
      await platform.invokeMethod('openUsageAccessSettings');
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
      final cached = _iconCache.remove(packageName);
      _iconCache[packageName] = cached;
      return cached;
    }

    try {
      final bytes = await platform.invokeMethod<Uint8List>(
        'getAppIcon',
        {'packageName': packageName},
      );
      _cacheIcon(packageName, bytes);
      return bytes;
    } catch (_) {
      return null;
    }
  }

  static void _cacheIcon(String packageName, Uint8List? bytes) {
    _iconCache.remove(packageName);
    _iconCache[packageName] = bytes;
    while (_iconCache.length > _maxIconCacheSize) {
      _iconCache.remove(_iconCache.keys.first);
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
}
