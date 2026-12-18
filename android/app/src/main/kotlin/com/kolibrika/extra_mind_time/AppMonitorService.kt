package com.kolibrika.extra_mind_time

import android.app.AlarmManager
import android.app.AppOpsManager
import android.app.KeyguardManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.app.usage.UsageEvents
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

    private var config: MonitorConfig = MonitorConfig()
    private var isMonitoringActive = false
    private var isDelayScreenActive = false
    private var currentDelayPackage: String? = null
    private var delayScreenStartTime: Long = 0L
    private var receiversRegistered = false
    private var isPolling = false
    private var lastProcessedEventTime: Long = 0L
    @Volatile
    private var lastForegroundPackage: String? = null
    private var cachedImePackage: String? = null
    private val ignoredPackages = setOf("com.android.systemui")
    private lateinit var mainHandler: Handler
    private var pollThread: HandlerThread? = null
    private var pollHandler: Handler? = null
    private var usageStatsManager: UsageStatsManager? = null
    var timeLimitedSession: SessionData? = null

    companion object {
        private const val TAG = "AppMonitorService"
        private const val NOTIFICATION_ID = 1001
        private const val ALARM_REQUEST_CODE = 2001
        private const val CHANNEL_ID = "AppMonitorChannel_v2"
        private const val OLD_CHANNEL_ID = "AppMonitorChannel"
        private const val POLL_IDLE_INTERVAL_MS = 400L
        private const val POLL_SESSION_INTERVAL_MS = 1000L

        const val ACTION_START_MONITORING = "com.kolibrika.extra_mind_time.START_MONITORING"
        const val ACTION_STOP_MONITORING = "com.kolibrika.extra_mind_time.STOP_MONITORING"
        const val ACTION_RELOAD_CONFIG = "com.kolibrika.extra_mind_time.RELOAD_CONFIG"
        const val ACTION_EXTEND_TIME = "com.kolibrika.extra_mind_time.EXTEND_TIME"
        const val ACTION_CLEAR_STUCK_STATE = "com.kolibrika.extra_mind_time.CLEAR_STUCK_STATE"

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
    }

    override fun onCreate() {
        super.onCreate()
        instance = this
        mainHandler = Handler(Looper.getMainLooper())
        usageStatsManager = getSystemService(Context.USAGE_STATS_SERVICE) as UsageStatsManager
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
                "App Monitoring Service",
                NotificationManager.IMPORTANCE_LOW
            ).apply {
                description = "Monitors app usage for mindful breaks"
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
            .setSmallIcon(android.R.drawable.ic_dialog_info)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)

        val session = timeLimitedSession
        if (session == null) {
            builder
                .setShowWhen(false)
                .setUsesChronometer(false)
                .setContentTitle("Extra Mind Time Active")
                .setContentText("Monitoring ${config.selectedApps.size} apps")
            return builder.build()
        }

        if (session.isPaused) {
            val remainingSeconds = (session.remainingMillisWhenPaused / 1000L).coerceAtLeast(0L)
            val minutes = remainingSeconds / 60L
            val seconds = (remainingSeconds % 60L).toString().padStart(2, '0')
            builder
                .setShowWhen(false)
                .setUsesChronometer(false)
                .setContentTitle("${session.appName} — Time Limit Paused")
                .setContentText("$minutes:$seconds remaining")
        } else {
            val extendIntent = Intent(ACTION_EXTEND_TIME).setPackage(packageName)
            val extendPendingIntent = PendingIntent.getBroadcast(
                this,
                0,
                extendIntent,
                pendingIntentFlags(PendingIntent.FLAG_UPDATE_CURRENT)
            )

            builder
                .setShowWhen(true)
                .setWhen(session.expiresAtMillis)
                .setUsesChronometer(true)
                .setChronometerCountDown(true)
                .setContentTitle("${session.appName} — Time Limit Active")
                .setContentText("Tap +1 min to extend")
                .addAction(android.R.drawable.ic_input_add, "+1 min", extendPendingIntent)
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
        timeLimitedSession?.let { flushSessionUsage(it, System.currentTimeMillis()) }
        isMonitoringActive = false
        isDelayScreenActive = false
        currentDelayPackage = null
        timeLimitedSession = null
        lastForegroundPackage = null
        cancelExpirationAlarm()
    }

    private fun startPollingIfInteractive() {
        if (!isMonitoringActive || !config.isMonitoring || config.selectedApps.isEmpty()) {
            return
        }
        val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        if (!powerManager.isInteractive) {
            return
        }
        val keyguardManager = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        if (keyguardManager.isKeyguardLocked) {
            return
        }
        startPolling()
    }

    private fun startPolling() {
        if (isPolling) return
        val handler = pollHandler ?: return
        isPolling = true
        lastProcessedEventTime = System.currentTimeMillis() - 1500L
        handler.post(pollRunnable)
    }

    private fun stopPolling() {
        if (!isPolling) return
        isPolling = false
        pollHandler?.removeCallbacks(pollRunnable)
    }

    private val pollRunnable = object : Runnable {
        override fun run() {
            if (!isPolling || !isMonitoringActive || !config.isMonitoring) {
                isPolling = false
                return
            }

            pollForegroundApp()

            val session = timeLimitedSession
            val interval = if (isDelayScreenActive || (session != null && !session.isPaused)) {
                POLL_SESSION_INTERVAL_MS
            } else {
                POLL_IDLE_INTERVAL_MS
            }
            pollHandler?.postDelayed(this, interval)
        }
    }

    private fun pollForegroundApp() {
        val manager = usageStatsManager ?: return
        val now = System.currentTimeMillis()
        val startTime = if (lastProcessedEventTime > 0L) lastProcessedEventTime else now - 1500L

        val usageEvents = try {
            manager.queryEvents(startTime, now)
        } catch (e: Exception) {
            Log.e(TAG, "queryEvents failed: ${e.message}")
            return
        } ?: return

        val resumedType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            UsageEvents.Event.ACTIVITY_RESUMED
        } else {
            @Suppress("DEPRECATION")
            UsageEvents.Event.MOVE_TO_FOREGROUND
        }

        val event = UsageEvents.Event()
        var latestPkg: String? = null
        val imePkg = cachedImePackage ?: refreshDefaultImePackage()

        while (usageEvents.hasNextEvent()) {
            usageEvents.getNextEvent(event)
            val eventTime = event.timeStamp
            if (eventTime <= lastProcessedEventTime) {
                continue
            }
            lastProcessedEventTime = eventTime

            if (event.eventType != resumedType) {
                continue
            }

            val pkg = event.packageName ?: continue
            if (pkg.isEmpty() || ignoredPackages.contains(pkg) || (imePkg != null && pkg == imePkg)) {
                continue
            }
            latestPkg = pkg
        }

        if (latestPkg != null && latestPkg != lastForegroundPackage) {
            lastForegroundPackage = latestPkg
            if (latestPkg != packageName) {
                mainHandler.post { onForegroundAppChanged(latestPkg) }
            }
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
            if (currentSession.packageName == packageName) {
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
                    }
                } else if (now >= currentSession.expiresAtMillis) {
                    flushSessionUsage(currentSession, now)
                    timeLimitedSession = null
                    cancelExpirationAlarm()
                    updateNotification()
                } else if (currentSession.activeSegmentStartMillis == 0L) {
                    currentSession.activeSegmentStartMillis = now
                }
            } else if (config.selectedApps.contains(packageName)) {
                flushSessionUsage(currentSession, now)
                timeLimitedSession = null
                cancelExpirationAlarm()
                updateNotification()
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

            if (!isDelayScreenActive && !hasActiveTimeLimit) {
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
        try {
            val appName = config.appNames[packageName] ?: packageName
            val intent = Intent(this, DelayActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP)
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
        try {
            val intent = Intent(this, TimeExpiredActivity::class.java).apply {
                addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                addFlags(Intent.FLAG_ACTIVITY_CLEAR_TOP)
                addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
                putExtra("packageName", session.packageName)
                putExtra("appName", session.appName)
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
            StatsDatabase.getInstance(this).recordEventAsync(
                packageName = packageName,
                appName = resolvedName,
                eventType = StatsDatabase.EVENT_PAUSE_AVOIDED,
                durationMs = pauseDurationMs,
                timestamp = now
            )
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
        flushSessionUsage(session, System.currentTimeMillis())
        timeLimitedSession = null
        cancelExpirationAlarm()
        updateNotification()
        if (isAppCurrentlyInForeground(session.packageName)) {
            showTimeExpiredScreen(session)
        }
    }

    private fun isAppCurrentlyInForeground(packageName: String): Boolean {
        val powerManager = getSystemService(Context.POWER_SERVICE) as PowerManager
        if (!powerManager.isInteractive) {
            return false
        }
        val keyguardManager = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
        if (keyguardManager.isKeyguardLocked) {
            return false
        }
        return lastForegroundPackage == packageName
    }

    fun onTimeExpiredClosed(packageName: String?, appName: String?) {
        if (packageName == null) {
            return
        }
        val resolvedName = appName ?: config.appNames[packageName] ?: packageName
        StatsDatabase.getInstance(this).recordEventAsync(
            packageName = packageName,
            appName = resolvedName,
            eventType = StatsDatabase.EVENT_LIMIT_RESPECTED
        )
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
            when (intent?.action) {
                ACTION_CLEAR_STUCK_STATE -> {
                    isDelayScreenActive = false
                    currentDelayPackage = null
                }

                ACTION_EXTEND_TIME -> {
                    val session = timeLimitedSession ?: return
                    StatsDatabase.getInstance(this@AppMonitorService).recordEventAsync(
                        packageName = session.packageName,
                        appName = session.appName,
                        eventType = StatsDatabase.EVENT_LIMIT_EXTENDED
                    )
                    if (session.isPaused) {
                        session.remainingMillisWhenPaused += 60_000L
                    } else {
                        session.expiresAtMillis += 60_000L
                        scheduleExpirationAlarm(session.expiresAtMillis)
                    }
                    updateNotification()
                }
            }
        }
    }

    private val screenStateReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            val now = System.currentTimeMillis()
            when (intent?.action) {
                Intent.ACTION_SCREEN_OFF -> {
                    stopPolling()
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
                    val keyguardManager = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
                    if (!keyguardManager.isKeyguardLocked) {
                        startPollingIfInteractive()
                    }
                }

                Intent.ACTION_USER_PRESENT -> {
                    startPollingIfInteractive()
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
            }
        }
    }

    private fun registerReceivers() {
        if (receiversRegistered) return

        try {
            val actionFilter = IntentFilter().apply {
                addAction(ACTION_CLEAR_STUCK_STATE)
                addAction(ACTION_EXTEND_TIME)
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
