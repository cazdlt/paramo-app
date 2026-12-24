package com.kolibrika.paramo

import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import android.util.LruCache
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.kolibrika.paramo/monitor"
    private val executor: ExecutorService = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())
    private val iconCache = object : LruCache<String, ByteArray>(4 * 1024 * 1024) {
        override fun sizeOf(key: String, value: ByteArray): Int = value.size
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startMonitoring" -> {
                    try {
                        val config = MonitorConfig.fromFlutterPrefs(this).copy(isMonitoring = true)
                        MonitorConfig.save(this, config)
                        if (sendServiceAction(AppMonitorService.ACTION_START_MONITORING)) {
                            result.success(true)
                        } else {
                            result.error("SERVICE_ERROR", "Failed to start monitoring service", null)
                        }
                    } catch (e: Exception) {
                        result.error("SERVICE_ERROR", e.message, null)
                    }
                }

                "stopMonitoring" -> {
                    try {
                        val config = MonitorConfig.fromFlutterPrefs(this).copy(isMonitoring = false)
                        MonitorConfig.save(this, config)
                        if (stopMonitoringService()) {
                            result.success(true)
                        } else {
                            result.error("SERVICE_ERROR", "Failed to stop monitoring service", null)
                        }
                    } catch (e: Exception) {
                        result.error("SERVICE_ERROR", e.message, null)
                    }
                }

                "syncConfig" -> {
                    try {
                        val config = MonitorConfig.fromFlutterPrefs(this)
                        MonitorConfig.save(this, config)
                        if (config.isMonitoring && !sendServiceAction(AppMonitorService.ACTION_RELOAD_CONFIG)) {
                            result.error("CONFIG_ERROR", "Failed to reload monitoring service config", null)
                        } else {
                            result.success(true)
                        }
                    } catch (e: Exception) {
                        result.error("CONFIG_ERROR", e.message, null)
                    }
                }

                "isUsageAccessGranted" -> {
                    try {
                        result.success(AppMonitorService.isUsageAccessGranted(this))
                    } catch (e: Exception) {
                        result.error("USAGE_ACCESS_ERROR", e.message, null)
                    }
                }

                "openUsageAccessSettings" -> {
                    try {
                        val intent = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
                            data = Uri.parse("package:$packageName")
                            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        }
                        try {
                            startActivity(intent)
                        } catch (_: Exception) {
                            val fallback = Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).apply {
                                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                            }
                            startActivity(fallback)
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("SETTINGS_ERROR", e.message, null)
                    }
                }

                "getLaunchableApps" -> {
                    loadLaunchableApps(result)
                }

                "getAppIcon" -> {
                    val pkg = call.argument<String>("packageName")
                    loadAppIcon(pkg, result)
                }

                "getStats" -> {
                    val sinceMillis = call.argument<Number>("sinceMillis")?.toLong() ?: 0L
                    loadStats(sinceMillis, result)
                }

                "resetStats" -> {
                    resetStats(result)
                }

                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun loadLaunchableApps(result: MethodChannel.Result) {
        executor.execute {
            try {
                val pm = packageManager
                val queryIntent = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
                val resolveInfos = pm.queryIntentActivities(queryIntent, 0)
                val seenPackages = HashSet<String>(resolveInfos.size)
                val apps = ArrayList<Map<String, String>>(resolveInfos.size)

                for (info in resolveInfos) {
                    val pkg = info.activityInfo?.packageName ?: continue
                    if (pkg.isEmpty() || pkg == packageName || !seenPackages.add(pkg)) {
                        continue
                    }
                    val label = info.loadLabel(pm).toString().ifEmpty { pkg }
                    apps.add(mapOf("packageName" to pkg, "name" to label))
                }

                apps.sortBy { it["name"]?.lowercase() ?: "" }
                mainHandler.post { result.success(apps) }
            } catch (e: Exception) {
                Log.e("MainActivity", "Failed to load launchable apps: ${e.message}")
                mainHandler.post { result.error("APPS_ERROR", e.message, null) }
            }
        }
    }

    private fun loadAppIcon(pkg: String?, result: MethodChannel.Result) {
        if (pkg.isNullOrEmpty()) {
            result.success(null)
            return
        }

        val cached = iconCache.get(pkg)
        if (cached != null) {
            result.success(cached)
            return
        }

        executor.execute {
            try {
                val drawable = packageManager.getApplicationIcon(pkg)
                val size = 96
                val bitmap = Bitmap.createBitmap(size, size, Bitmap.Config.ARGB_8888)
                val canvas = Canvas(bitmap)
                drawable.setBounds(0, 0, size, size)
                drawable.draw(canvas)

                val stream = ByteArrayOutputStream()
                bitmap.compress(Bitmap.CompressFormat.PNG, 100, stream)
                bitmap.recycle()

                val bytes = stream.toByteArray()
                iconCache.put(pkg, bytes)
                mainHandler.post { result.success(bytes) }
            } catch (e: Exception) {
                mainHandler.post { result.success(null) }
            }
        }
    }

    private fun loadStats(sinceMillis: Long, result: MethodChannel.Result) {
        executor.execute {
            try {
                val data = StatsDatabase.getInstance(this).queryStats(sinceMillis)
                mainHandler.post { result.success(data) }
            } catch (e: Exception) {
                Log.e("MainActivity", "Failed to load stats: ${e.message}")
                mainHandler.post { result.error("STATS_ERROR", e.message, null) }
            }
        }
    }

    private fun resetStats(result: MethodChannel.Result) {
        executor.execute {
            try {
                StatsDatabase.getInstance(this).clearAll()
                mainHandler.post { result.success(true) }
            } catch (e: Exception) {
                Log.e("MainActivity", "Failed to reset stats: ${e.message}")
                mainHandler.post { result.error("STATS_ERROR", e.message, null) }
            }
        }
    }

    private fun sendServiceAction(actionName: String): Boolean {
        val intent = Intent(this, AppMonitorService::class.java).apply {
            action = actionName
        }
        return try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
            true
        } catch (e: Exception) {
            Log.e("MainActivity", "Failed to send service action $actionName: ${e.message}")
            false
        }
    }

    private fun stopMonitoringService(): Boolean {
        val intent = Intent(this, AppMonitorService::class.java).apply {
            action = AppMonitorService.ACTION_STOP_MONITORING
        }
        return try {
            startService(intent)
            true
        } catch (e: Exception) {
            Log.e("MainActivity", "Failed to stop monitoring service: ${e.message}")
            false
        }
    }

    override fun onDestroy() {
        executor.shutdown()
        super.onDestroy()
    }
}
