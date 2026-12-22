package com.kolibrika.paramo

import android.app.AlarmManager
import android.app.AppOpsManager
import android.app.KeyguardManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageEvents
import android.app.usage.UsageEventsQuery
import android.app.usage.UsageStatsManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.Handler
import android.os.HandlerThread
import android.os.IBinder
import android.os.Looper
import android.os.PowerManager
import android.os.Process
import android.provider.Settings
import android.util.Log
import androidx.core.app.NotificationCompat

data class SessionData(
    var expiresAtMillis: Long,
    var packageName: String,
    var appName: String,
    var isPaused: Boolean = false,
    var remainingMillisWhenPaused: Long = 0L,
    var pausedByScreenOff: Boolean = false,
    var activeSegmentStartMillis: Long = 0L
)

class AppMonitorService : Service() {

    @Volatile
    private var config: MonitorConfig = MonitorConfig()
    @Volatile
    private var isMonitoringActive = false
    @Volatile
    private var isDelayScreenActive = false
    private var currentDelayPackage: String? = null
    private var delayScreenStartTime: Long = 0L
    private var receiversRegistered = false
    @Volatile
    private var isPolling = false
    @Volatile
    private var isUsageAccessMissing = false
    @Volatile
    private var isOverlayPermissionMissing = false
    @Volatile
    private var pendingCursorReset = false
    @Volatile
    private var lastForegroundPackage: String? = null
    @Volatile
    private var cachedImePackage: String? = null
    private var lastResumedEventTime: Long = 0L
    private val seenPackagesAtLastTime = HashSet<String>()
    private var wasKeyguardLocked = false
    private val ignoredPackages = setOf("com.android.systemui")
    private lateinit var mainHandler: Handler
    private lateinit var powerManager: PowerManager
    private lateinit var keyguardManager: KeyguardManager
    private var pollThread: HandlerThread? = null
    private var pollHandler: Handler? = null
    private var usageStatsManager: UsageStatsManager? = null
    private var sessionSwitchPill: SessionSwitchPill? = null
    @Volatile
    var timeLimitedSession: SessionData? = null

    companion object {
        private const val TAG = "AppMonitorService"
        private const val NOTIFICATION_ID = 1001
        private const val ALARM_REQUEST_CODE = 2001
        private const val CHANNEL_ID = "AppMonitorChannel_v2"
        private const val OLD_CHANNEL_ID = "AppMonitorChannel"
        private const val POLL_IDLE_INTERVAL_MS = 250L
        private const val POLL_LOCKED_INTERVAL_MS = 500L
        private const val POLL_SESSION_INTERVAL_MS = 1000L
        private const val INITIAL_LOOKBACK_MS = 2000L

        const val ACTION_START_MONITORING = "com.kolibrika.paramo.START_MONITORING"
        const val ACTION_STOP_MONITORING = "com.kolibrika.paramo.STOP_MONITORING"
        const val ACTION_RELOAD_CONFIG = "com.kolibrika.paramo.RELOAD_CONFIG"
        const val ACTION_CLEAR_STUCK_STATE = "com.kolibrika.paramo.CLEAR_STUCK_STATE"

        @Volatile
        private var instance: AppMonitorService? = null

        fun getInstance(): AppMonitorService? = instance

        fun isUsageAccessGranted(context: Context): Boolean {
            val appOps = context.getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
            val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                appOps.unsafeCheckOpNoThrow(
                    AppOpsManager.OPSTR_GET_USAGE_STATS,
                    Process.myUid(),
                    context.packageName
                )
            } else {
                @Suppress("DEPRECATION")
                appOps.checkOpNoThrow(
                    AppOpsManager.OPSTR_GET_USAGE_STATS,
                    Process.myUid(),
                    context.packageName
                )
            }
            return mode == AppOpsManager.MODE_ALLOWED
        }

        fun isOverlayPermissionGranted(context: Context): Boolean {
            return Build.VERSION.SDK_INT < Build.VERSION_CODES.M || Settings.canDrawOverlays(context)
        }
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
        mainHandler = Handler(Looper.getMainLooper())
        powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        keyguardManager = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
        sessionSwitchPill = SessionSwitchPill(this)
        pollThread = HandlerThread("MonitorPoller", Process.THREAD_PRIORITY_BACKGROUND).apply {
            start()
        }
        pollHandler = Handler(pollThread!!.looper)
        config = MonitorConfig.load(this)
        refreshDefaultImePackage()
        createNotificationChannel()
        registerReceivers()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        Log.d(TAG, "onStartCommand with action: ${intent?.action}")

        try {
            when (intent?.action) {
                null -> {
                    config = MonitorConfig.load(this)
                    if (config.isMonitoring) {
                        isMonitoringActive = true
                        startForegroundService()
                        startPollingIfInteractive()
                    } else {
                        stopSelf()
                        return START_NOT_STICKY
                    }
                }

                ACTION_START_MONITORING -> {
                    config = MonitorConfig.load(this)
                    isMonitoringActive = true
                    startForegroundService()
                    updateNotification()
                    startPollingIfInteractive()
                }

                ACTION_STOP_MONITORING -> {
                    stopMonitoring()
                    stopSelf()
                    return START_NOT_STICKY
                }

                ACTION_RELOAD_CONFIG -> {
                    config = MonitorConfig.load(this)
                    if (!isMonitoringActive) {
                        isMonitoringActive = true
                        startForegroundService()
                    }
                    updateNotification()
                    if (config.selectedApps.isEmpty()) {
                        stopPolling()
                    } else {
                        startPollingIfInteractive()
                    }
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Error in onStartCommand: ${e.message}")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                stopSelf()
                return START_NOT_STICKY
            }
        }

        return START_STICKY
    }

    private fun startForegroundService() {
        val notification = createNotification()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val notificationManager = getSystemService(NotificationManager::class.java)
            notificationManager.deleteNotificationChannel(OLD_CHANNEL_ID)
            val channel = NotificationChannel(
                CHANNEL_ID,
                getString(R.string.notification_channel_name),
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = getString(R.string.notification_channel_description)
                setShowBadge(false)
            }
            notificationManager.createNotificationChannel(channel)
        }
    }

    private fun createNotification(): Notification {
        val launchIntent = packageManager.getLaunchIntentForPackage(packageName)
        val pendingIntent = if (launchIntent != null) {
            PendingIntent.getActivity(this, 0, launchIntent, pendingIntentFlags())
        } else {
            null
        }

        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_paramo)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)

        val session = timeLimitedSession
        if (session == null) {
            if (isUsageAccessMissing || isOverlayPermissionMissing) {
                val title = when {
                    isUsageAccessMissing && isOverlayPermissionMissing ->
                        getString(R.string.notification_permissions_required)
                    isUsageAccessMissing ->
                        getString(R.string.notification_usage_access_required)
                    else ->
                        getString(R.string.notification_overlay_required)
                }
                val appCount = config.selectedApps.size
                builder
                    .setShowWhen(false)
                    .setUsesChronometer(false)
                    .setContentTitle(title)
                    .setContentText(
                        resources.getQuantityString(
                            R.plurals.notification_restore_monitoring,
                            appCount,
                            appCount
                        )
                    )
            } else {
                val appCount = config.selectedApps.size
                builder
                    .setShowWhen(false)
                    .setUsesChronometer(false)
                    .setContentTitle(getString(R.string.notification_active_title))
                    .setContentText(
                        resources.getQuantityString(
                            R.plurals.notification_monitoring_apps,
                            appCount,
                            appCount
                        )
                    )
            }
            return builder.build()
        }

        if (session.isPaused) {
            val remainingSeconds = (session.remainingMillisWhenPaused / 1000L).coerceAtLeast(0L)
            val minutes = remainingSeconds / 60L
            val seconds = (remainingSeconds % 60L).toString().padStart(2, '0')
            builder
                .setShowWhen(false)
                .setUsesChronometer(false)
                .setContentTitle(getString(R.string.notification_session_paused_title, session.appName))
                .setContentText(getString(R.string.time_remaining_value, minutes, seconds))
        } else {
            builder
                .setShowWhen(true)
                .setWhen(session.expiresAtMillis)
                .setUsesChronometer(true)
                .setChronometerCountDown(true)
                .setContentTitle(getString(R.string.notification_session_active_title, session.appName))
                .setContentText(getString(R.string.notification_time_remaining_label))
        }

        return builder.build()
    }

    fun updateNotification() {
        val notification = createNotification()
        val notificationManager = getSystemService(NotificationManager::class.java)
        notificationManager.notify(NOTIFICATION_ID, notification)
    }

    private fun stopMonitoring() {
        stopPolling()
        sessionSwitchPill?.dismiss()
        timeLimitedSession?.let { flushSessionUsage(it, System.currentTimeMillis()) }
        isMonitoringActive = false
        isDelayScreenActive = false
        currentDelayPackage = null
        timeLimitedSession = null
        lastForegroundPackage = null
        cancelExpirationAlarm()
    }

    private fun isDeviceUnlockedAndInteractive(): Boolean {
        return powerManager.isInteractive && !keyguardManager.isKeyguardLocked
    }

    private fun refreshPermissionStates() {
        val usageMissing = !isUsageAccessGranted(this)
        val overlayMissing = !isOverlayPermissionGranted(this)
        if (usageMissing != isUsageAccessMissing || overlayMissing != isOverlayPermissionMissing) {
            isUsageAccessMissing = usageMissing
            isOverlayPermissionMissing = overlayMissing
            if (isMonitoringActive) {
                mainHandler.post { updateNotification() }
            }
        }
    }

    private fun startPollingIfInteractive() {
        if (!isMonitoringActive || !config.isMonitoring || config.selectedApps.isEmpty()) {
            return
        }
        if (!powerManager.isInteractive) {
            return
        }
        startPolling()
    }

    private fun startPolling() {
        val handler = pollHandler ?: return
        refreshPermissionStates()
        if (isPolling) {
            nudgePoll()
            return
        }
        isPolling = true
        pendingCursorReset = true
        handler.removeCallbacks(pollRunnable)
        handler.post(pollRunnable)
    }

    private fun nudgePoll(delayMs: Long = 0L) {
        if (!isPolling) return
        val handler = pollHandler ?: return
        handler.removeCallbacks(pollRunnable)
        if (delayMs > 0L) {
            handler.postDelayed(pollRunnable, delayMs)
        } else {
            handler.post(pollRunnable)
        }
    }

    private fun stopPolling() {
        isPolling = false
        pollHandler?.removeCallbacks(pollRunnable)
    }

    private val pollRunnable = object : Runnable {
        override fun run() {
            if (!isPolling || !isMonitoringActive || !config.isMonitoring) {
                isPolling = false
                return
            }

            if (!powerManager.isInteractive) {
                isPolling = false
                return
            }

            if (keyguardManager.isKeyguardLocked) {
                wasKeyguardLocked = true
                pollHandler?.postDelayed(this, POLL_LOCKED_INTERVAL_MS)
                return
            }

            if (wasKeyguardLocked) {
                wasKeyguardLocked = false
                pendingCursorReset = true
                refreshPermissionStates()
                mainHandler.post { handleUserUnlocked() }
            }

            if (!isUsageAccessMissing && !isOverlayPermissionMissing) {
                pollForegroundApp()
            }

            if (!isPolling) {
                return
            }

            val session = timeLimitedSession
            val interval = if (isDelayScreenActive || (session != null && !session.isPaused)) {
                POLL_SESSION_INTERVAL_MS
            } else {
                POLL_IDLE_INTERVAL_MS
            }
            pollHandler?.postDelayed(this, interval)
        }
    }

    private fun queryResumedEvents(
        manager: UsageStatsManager,
        startTime: Long,
        endTime: Long,
        resumedType: Int
    ): UsageEvents? {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.VANILLA_ICE_CREAM) {
            val query = UsageEventsQuery.Builder(startTime, endTime)
                .setEventTypes(resumedType)
                .build()
            manager.queryEvents(query)
        } else {
            manager.queryEvents(startTime, endTime)
        }
    }

    private fun pollForegroundApp() {
        val manager = usageStatsManager ?: return
        val now = System.currentTimeMillis()
        if (pendingCursorReset) {
            pendingCursorReset = false
            lastResumedEventTime = now - INITIAL_LOOKBACK_MS
            seenPackagesAtLastTime.clear()
        }
        val startTime = if (lastResumedEventTime > 0L) lastResumedEventTime else now - INITIAL_LOOKBACK_MS
        if (startTime >= now) {
            return
        }

        val resumedType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            UsageEvents.Event.ACTIVITY_RESUMED
        } else {
            @Suppress("DEPRECATION")
            UsageEvents.Event.MOVE_TO_FOREGROUND
        }

        val usageEvents = try {
            queryResumedEvents(manager, startTime, now, resumedType)
        } catch (e: Exception) {
            Log.e(TAG, "queryEvents failed: ${e.message}")
            return
        } ?: return

        val event = UsageEvents.Event()
        val imePkg = cachedImePackage ?: refreshDefaultImePackage()
        var latestChangedPkg: String? = null

        while (usageEvents.hasNextEvent()) {
            usageEvents.getNextEvent(event)
            if (event.eventType != resumedType) {
                continue
            }

            val pkg = event.packageName ?: continue
            if (pkg.isEmpty() || ignoredPackages.contains(pkg) || (imePkg != null && pkg == imePkg)) {
                continue
            }

            val eventTime = event.timeStamp
            if (eventTime < lastResumedEventTime) {
                continue
            }
            if (eventTime == lastResumedEventTime) {
                if (seenPackagesAtLastTime.contains(pkg)) {
                    continue
                }
                seenPackagesAtLastTime.add(pkg)
            } else {
                lastResumedEventTime = eventTime
                seenPackagesAtLastTime.clear()
                seenPackagesAtLastTime.add(pkg)
            }

            if (pkg != lastForegroundPackage) {
                lastForegroundPackage = pkg
                latestChangedPkg = pkg
            }
        }

        val targetPkg = latestChangedPkg
        if (targetPkg != null && targetPkg != packageName && isDeviceUnlockedAndInteractive()) {
            mainHandler.post { onForegroundAppChanged(targetPkg) }
        }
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

    private fun flushSessionUsage(session: SessionData, now: Long) {
        if (!session.isPaused && session.activeSegmentStartMillis > 0L) {
            val elapsed = (now - session.activeSegmentStartMillis).coerceAtLeast(0L)
            session.activeSegmentStartMillis = 0L
            if (elapsed > 0L) {
                StatsDatabase.getInstance(this).recordEventAsync(
                    packageName = session.packageName,
                    appName = session.appName,
                    eventType = StatsDatabase.EVENT_SESSION_USAGE,
                    durationMs = elapsed,
                    timestamp = now
                )
            }
        }
    }

    fun onForegroundAppChanged(packageName: String) {
        if (!isMonitoringActive || !config.isMonitoring) {
            return
        }

        val now = System.currentTimeMillis()
        val currentSession = timeLimitedSession

        if (currentSession != null) {
            if (config.selectedApps.contains(packageName)) {
                val switchedApp = currentSession.packageName != packageName
                if (switchedApp) {
                    flushSessionUsage(currentSession, now)
                    currentSession.packageName = packageName
                    currentSession.appName = config.appNames[packageName] ?: packageName
                }

                if (currentSession.isPaused) {
                    if (currentSession.remainingMillisWhenPaused <= 0L) {
                        timeLimitedSession = null
                        cancelExpirationAlarm()
                        updateNotification()
                    } else {
                        currentSession.expiresAtMillis = now + currentSession.remainingMillisWhenPaused
                        currentSession.isPaused = false
                        currentSession.pausedByScreenOff = false
                        currentSession.remainingMillisWhenPaused = 0L
                        currentSession.activeSegmentStartMillis = now
                        scheduleExpirationAlarm(currentSession.expiresAtMillis)
                        updateNotification()
                        if (switchedApp) {
                            sessionSwitchPill?.show(
                                currentSession.expiresAtMillis - now,
                                config.backgroundColor
                            )
                        }
                    }
                } else if (now >= currentSession.expiresAtMillis) {
                    flushSessionUsage(currentSession, now)
                    timeLimitedSession = null
                    cancelExpirationAlarm()
                    updateNotification()
                } else {
                    if (currentSession.activeSegmentStartMillis == 0L) {
                        currentSession.activeSegmentStartMillis = now
                    }
                    if (switchedApp) {
                        updateNotification()
                        sessionSwitchPill?.show(
                            currentSession.expiresAtMillis - now,
                            config.backgroundColor
                        )
                    }
                }
            } else if (!currentSession.isPaused) {
                flushSessionUsage(currentSession, now)
                if (config.pauseTimerOnLeave) {
                    currentSession.remainingMillisWhenPaused =
                        (currentSession.expiresAtMillis - now).coerceAtLeast(0L)
                    currentSession.isPaused = true
                    currentSession.pausedByScreenOff = false
                    cancelExpirationAlarm()
                    updateNotification()
                } else if (now >= currentSession.expiresAtMillis) {
                    timeLimitedSession = null
                    cancelExpirationAlarm()
                    updateNotification()
                }
            }
        }

        if (config.selectedApps.contains(packageName)) {
            val activeSession = timeLimitedSession
            val hasActiveTimeLimit = activeSession != null &&
                activeSession.packageName == packageName &&
                !activeSession.isPaused

            if (isDelayScreenActive && currentDelayPackage != packageName) {
                isDelayScreenActive = false
            }

            if (isDelayScreenActive && (now - delayScreenStartTime) > 60_000L) {
                isDelayScreenActive = false
            }

            if (!isDelayScreenActive && !hasActiveTimeLimit && isDeviceUnlockedAndInteractive()) {
                isDelayScreenActive = true
                currentDelayPackage = packageName
                delayScreenStartTime = now
                showDelayScreen(packageName)
            }
        } else {
            if (isDelayScreenActive) {
                isDelayScreenActive = false
                currentDelayPackage = null
            }
        }
    }

    private fun scheduleExpirationAlarm(expiresAtMillis: Long) {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pendingIntent = createExpirationPendingIntent()

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                if (alarmManager.canScheduleExactAlarms()) {
                    alarmManager.setExactAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        expiresAtMillis,
                        pendingIntent
                    )
                } else {
                    alarmManager.setAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        expiresAtMillis,
                        pendingIntent
                    )
                }
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                alarmManager.setExactAndAllowWhileIdle(
                    AlarmManager.RTC_WAKEUP,
                    expiresAtMillis,
                    pendingIntent
                )
            } else {
                alarmManager.setExact(AlarmManager.RTC_WAKEUP, expiresAtMillis, pendingIntent)
            }
        } catch (e: Exception) {
            Log.e(TAG, "Failed to schedule expiration alarm: ${e.message}")
        }
    }

    private fun cancelExpirationAlarm() {
        val alarmManager = getSystemService(Context.ALARM_SERVICE) as AlarmManager
        alarmManager.cancel(createExpirationPendingIntent())
    }

    private fun createExpirationPendingIntent(): PendingIntent {
        val intent = Intent(this, TimeExpirationReceiver::class.java)
        return PendingIntent.getBroadcast(
            this,
            ALARM_REQUEST_CODE,
            intent,
            pendingIntentFlags(PendingIntent.FLAG_UPDATE_CURRENT)
        )
    }

    private fun showDelayScreen(packageName: String) {
        if (!isOverlayPermissionGranted(this)) {
            isOverlayPermissionMissing = true
            isDelayScreenActive = false
            currentDelayPackage = null
            updateNotification()
            return
        }
        try {
            val appName = config.appNames[packageName] ?: packageName
            val intent = Intent(this, DelayActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP)
                addFlags(Intent.FLAG_ACTIVITY_NO_ANIMATION)
                putExtra("packageName", packageName)
                putExtra("appName", appName)
                putExtra("delaySeconds", config.delaySeconds)
                putExtra("mindfulMessage", config.mindfulMessage)
                putExtra("backgroundColor", config.backgroundColor)
                putExtra("timeLimitOptions", config.timeLimitOptions.toIntArray())
            }
            startActivity(intent)
        } catch (e: Exception) {
            isDelayScreenActive = false
            currentDelayPackage = null
            Log.e(TAG, "Error showing delay screen: ${e.message}")
        }
    }

    private fun showTimeExpiredScreen(session: SessionData) {
        if (!isOverlayPermissionGranted(this)) {
            isOverlayPermissionMissing = true
            updateNotification()
            return
        }
        try {
            val intent = Intent(this, TimeExpiredActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP)
                addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
                addFlags(Intent.FLAG_ACTIVITY_NO_ANIMATION)
                putExtra("packageName", session.packageName)
                putExtra("appName", session.appName)
                putExtra("delaySeconds", config.delaySeconds)
                putExtra("message", config.timeExpiredMessage)
                putExtra("backgroundColor", config.backgroundColor)
                putExtra("timeLimitOptions", config.timeLimitOptions.toIntArray())
            }
            startActivity(intent)
        } catch (e: Exception) {
            Log.e(TAG, "Error showing time expired screen: ${e.message}")
        }
    }

    fun onDelayScreenFinished(
        packageName: String?,
        appName: String?,
        timeLimitMinutes: Int,
        isStayingMindful: Boolean,
        pauseDurationMs: Long = 0L
    ) {
        isDelayScreenActive = false
        currentDelayPackage = null

        val now = System.currentTimeMillis()
        if (packageName == null) {
            return
        }
        val resolvedName = appName ?: config.appNames[packageName] ?: packageName

        if (isStayingMindful) {
            if (lastForegroundPackage == packageName) {
                lastForegroundPackage = this.packageName
            }
            StatsDatabase.getInstance(this).recordEventAsync(
                packageName = packageName,
                appName = resolvedName,
                eventType = StatsDatabase.EVENT_PAUSE_AVOIDED,
                durationMs = pauseDurationMs,
                timestamp = now
            )
            nudgePoll(POLL_IDLE_INTERVAL_MS)
        } else if (timeLimitMinutes > 0) {
            StatsDatabase.getInstance(this).recordEventAsync(
                packageName = packageName,
                appName = resolvedName,
                eventType = StatsDatabase.EVENT_PAUSE_CONTINUED,
                durationMs = pauseDurationMs,
                timestamp = now
            )
            val expiresAt = now + timeLimitMinutes * 60_000L
            timeLimitedSession = SessionData(
                expiresAtMillis = expiresAt,
                packageName = packageName,
                appName = resolvedName,
                activeSegmentStartMillis = now
            )
            scheduleExpirationAlarm(expiresAt)
            updateNotification()
        }
    }

    fun onSessionExpired() {
        val session = timeLimitedSession ?: return
        if (session.isPaused) {
            return
        }
        sessionSwitchPill?.dismiss()
        flushSessionUsage(session, System.currentTimeMillis())
        timeLimitedSession = null
        cancelExpirationAlarm()
        updateNotification()
        if (isAppCurrentlyInForeground(session.packageName)) {
            showTimeExpiredScreen(session)
        }
    }

    private fun isAppCurrentlyInForeground(packageName: String): Boolean {
        if (!isDeviceUnlockedAndInteractive()) {
            return false
        }
        return lastForegroundPackage == packageName
    }

    fun onTimeExpiredClosed(packageName: String?, appName: String?) {
        if (packageName == null) {
            return
        }
        if (lastForegroundPackage == packageName) {
            lastForegroundPackage = this.packageName
        }
        val resolvedName = appName ?: config.appNames[packageName] ?: packageName
        StatsDatabase.getInstance(this).recordEventAsync(
            packageName = packageName,
            appName = resolvedName,
            eventType = StatsDatabase.EVENT_LIMIT_RESPECTED
        )
        nudgePoll(POLL_IDLE_INTERVAL_MS)
    }

    fun onTimeLimitExtended(packageName: String?, appName: String?, extraMinutes: Int) {
        if (packageName == null || extraMinutes <= 0) {
            return
        }
        val now = System.currentTimeMillis()
        val resolvedName = appName ?: config.appNames[packageName] ?: packageName
        StatsDatabase.getInstance(this).recordEventAsync(
            packageName = packageName,
            appName = resolvedName,
            eventType = StatsDatabase.EVENT_LIMIT_EXTENDED,
            timestamp = now
        )
        val expiresAt = now + extraMinutes * 60_000L
        timeLimitedSession = SessionData(
            expiresAtMillis = expiresAt,
            packageName = packageName,
            appName = resolvedName,
            activeSegmentStartMillis = now
        )
        scheduleExpirationAlarm(expiresAt)
        updateNotification()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onDestroy() {
        super.onDestroy()
        stopPolling()
        sessionSwitchPill?.dismiss()
        sessionSwitchPill = null
        pollThread?.quitSafely()
        pollThread = null
        pollHandler = null
        timeLimitedSession?.let { flushSessionUsage(it, System.currentTimeMillis()) }
        instance = null
        cancelExpirationAlarm()
        unregisterReceivers()
    }

    private val actionReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent?.action == ACTION_CLEAR_STUCK_STATE) {
                isDelayScreenActive = false
                currentDelayPackage = null
                nudgePoll(POLL_IDLE_INTERVAL_MS)
            }
        }
    }

    private fun handleUserUnlocked() {
        val now = System.currentTimeMillis()
        val session = timeLimitedSession ?: return
        if (session.isPaused && session.pausedByScreenOff) {
            if (session.remainingMillisWhenPaused <= 0L) {
                timeLimitedSession = null
                cancelExpirationAlarm()
                updateNotification()
            } else {
                session.expiresAtMillis = now + session.remainingMillisWhenPaused
                session.isPaused = false
                session.pausedByScreenOff = false
                session.remainingMillisWhenPaused = 0L
                session.activeSegmentStartMillis = now
                scheduleExpirationAlarm(session.expiresAtMillis)
                updateNotification()
            }
        } else if (!session.isPaused && now >= session.expiresAtMillis) {
            timeLimitedSession = null
            cancelExpirationAlarm()
            updateNotification()
        }
    }

    private val screenStateReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            val now = System.currentTimeMillis()
            when (intent?.action) {
                Intent.ACTION_SCREEN_OFF -> {
                    stopPolling()
                    sessionSwitchPill?.dismiss()
                    lastForegroundPackage = null
                    val session = timeLimitedSession ?: return
                    if (!session.isPaused) {
                        flushSessionUsage(session, now)
                        if (config.pauseTimerOnLeave) {
                            session.remainingMillisWhenPaused =
                                (session.expiresAtMillis - now).coerceAtLeast(0L)
                            session.isPaused = true
                            session.pausedByScreenOff = true
                            cancelExpirationAlarm()
                            updateNotification()
                        }
                    }
                }

                Intent.ACTION_SCREEN_ON -> {
                    if (!keyguardManager.isKeyguardLocked) {
                        handleUserUnlocked()
                    }
                    startPollingIfInteractive()
                }

                Intent.ACTION_USER_PRESENT -> {
                    handleUserUnlocked()
                    pendingCursorReset = true
                    startPollingIfInteractive()
                }
            }
        }
    }

    private fun registerReceivers() {
        if (receiversRegistered) return

        try {
            val actionFilter = IntentFilter().apply {
                addAction(ACTION_CLEAR_STUCK_STATE)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                registerReceiver(actionReceiver, actionFilter, Context.RECEIVER_NOT_EXPORTED)
            } else {
                registerReceiver(actionReceiver, actionFilter)
            }

            val screenFilter = IntentFilter().apply {
                addAction(Intent.ACTION_SCREEN_OFF)
                addAction(Intent.ACTION_SCREEN_ON)
                addAction(Intent.ACTION_USER_PRESENT)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                registerReceiver(screenStateReceiver, screenFilter, Context.RECEIVER_NOT_EXPORTED)
            } else {
                registerReceiver(screenStateReceiver, screenFilter)
            }
            receiversRegistered = true
        } catch (e: Exception) {
            Log.e(TAG, "Error registering receivers: ${e.message}")
        }
    }

    private fun unregisterReceivers() {
        if (!receiversRegistered) return
        try {
            unregisterReceiver(actionReceiver)
        } catch (e: Exception) {
            Log.e(TAG, "Error unregistering actionReceiver: ${e.message}")
        }
        try {
            unregisterReceiver(screenStateReceiver)
        } catch (e: Exception) {
            Log.e(TAG, "Error unregistering screenStateReceiver: ${e.message}")
        }
        receiversRegistered = false
    }

    private fun pendingIntentFlags(extraFlags: Int = 0): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            PendingIntent.FLAG_IMMUTABLE or extraFlags
        } else {
            extraFlags
        }
    }
}
