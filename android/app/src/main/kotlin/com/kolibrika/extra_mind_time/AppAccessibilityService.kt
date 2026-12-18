package com.kolibrika.extra_mind_time

import android.accessibilityservice.AccessibilityService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Build
import android.provider.Settings
import android.text.TextUtils
import android.util.Log
import android.view.accessibility.AccessibilityEvent

class AppAccessibilityService : AccessibilityService() {

    private var cachedImePackage: String? = null
    private val ignoredPackages = setOf("com.android.systemui")

    companion object {
        private const val TAG = "AppAccessibilitySvc"

        @Volatile
        private var lastForegroundPackage: String? = null

        fun resetLastForegroundPackage() {
            lastForegroundPackage = null
        }

        fun getLastForegroundPackage(): String? = lastForegroundPackage

        fun isEnabled(context: Context): Boolean {
            val expectedFull = "${context.packageName}/${AppAccessibilityService::class.java.name}"
            val expectedShort = "${context.packageName}/.${AppAccessibilityService::class.java.simpleName}"
            val expectedComponent = ComponentName(context, AppAccessibilityService::class.java)

            val enabledServices = Settings.Secure.getString(
                context.contentResolver,
                Settings.Secure.ENABLED_ACCESSIBILITY_SERVICES
            ) ?: return false

            val splitter = TextUtils.SimpleStringSplitter(':')
            splitter.setString(enabledServices)
            while (splitter.hasNext()) {
                val componentString = splitter.next()
                if (componentString.equals(expectedFull, ignoreCase = true) ||
                    componentString.equals(expectedShort, ignoreCase = true)
                ) {
                    return true
                }
                val parsed = ComponentName.unflattenFromString(componentString)
                if (parsed != null && parsed == expectedComponent) {
                    return true
                }
            }
            return false
        }
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        Log.d(TAG, "Accessibility service connected")
        refreshDefaultImePackage()

        val config = MonitorConfig.load(this)
        if (config.isMonitoring && AppMonitorService.getInstance() == null) {
            startMonitorServiceWithAction(AppMonitorService.ACTION_START_MONITORING)
        }
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        if (event == null || event.eventType != AccessibilityEvent.TYPE_WINDOW_STATE_CHANGED) {
            return
        }

        val pkg = event.packageName?.toString() ?: return
        if (pkg.isEmpty() || ignoredPackages.contains(pkg)) {
            return
        }

        val imePkg = cachedImePackage ?: refreshDefaultImePackage()
        if (imePkg != null && pkg == imePkg) {
            return
        }

        if (pkg == this.packageName) {
            lastForegroundPackage = pkg
            return
        }

        if (pkg == lastForegroundPackage) {
            return
        }

        lastForegroundPackage = pkg

        val service = AppMonitorService.getInstance()
        if (service != null) {
            service.onForegroundAppChanged(pkg)
            return
        }

        val config = MonitorConfig.load(this)
        if (config.isMonitoring) {
            val intent = Intent(this, AppMonitorService::class.java).apply {
                action = AppMonitorService.ACTION_FOREGROUND_APP_CHANGED
                putExtra("packageName", pkg)
            }
            startServiceSafe(intent)
        }
    }

    override fun onInterrupt() {
    }

    private fun refreshDefaultImePackage(): String? {
        val defaultIme = Settings.Secure.getString(
            contentResolver,
            Settings.Secure.DEFAULT_INPUT_METHOD
        )
        val pkg = defaultIme?.substringBefore('/')?.takeIf { it.isNotEmpty() }
        cachedImePackage = pkg
        return pkg
    }

    private fun startMonitorServiceWithAction(actionName: String) {
        val intent = Intent(this, AppMonitorService::class.java).apply {
            action = actionName
        }
        startServiceSafe(intent)
    }

    private fun startServiceSafe(intent: Intent) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                startForegroundService(intent)
            } else {
                startService(intent)
            }
        } catch (e: Exception) {
            Log.e(TAG, "Failed to start AppMonitorService: ${e.message}")
        }
    }
}
