package com.kolibrika.paramo

data class SessionData(
    val expiresAtMillis: Long,
    val packageName: String,
    val appName: String,
    val isPaused: Boolean = false,
    val remainingMillisWhenPaused: Long = 0L,
    val pausedByScreenOff: Boolean = false,
    val activeSegmentStartMillis: Long = 0L
)

sealed class SessionAction {
    data class FlushUsage(
        val packageName: String,
        val appName: String,
        val durationMs: Long,
        val timestamp: Long
    ) : SessionAction()

    data class RecordPauseAvoided(
        val packageName: String,
        val appName: String,
        val pauseDurationMs: Long,
        val timestamp: Long
    ) : SessionAction()

    data class RecordPauseContinued(
        val packageName: String,
        val appName: String,
        val pauseDurationMs: Long,
        val timestamp: Long
    ) : SessionAction()

    data class RecordLimitExtended(
        val packageName: String,
        val appName: String,
        val timestamp: Long
    ) : SessionAction()

    data class ScheduleExpirationAlarm(val expiresAtMillis: Long) : SessionAction()
    object CancelExpirationAlarm : SessionAction()
    object UpdateNotification : SessionAction()
    data class ShowSwitchPill(val remainingMillis: Long, val backgroundColor: Int) : SessionAction()
    object DismissSwitchPill : SessionAction()
    data class ShowDelayScreen(val packageName: String) : SessionAction()
    data class ShowTimeExpiredScreen(val session: SessionData) : SessionAction()
    data class ResetLastForegroundIfMatches(val packageName: String) : SessionAction()
    object NudgePollIdle : SessionAction()
}

class SessionManager {

    @Volatile
    var currentSession: SessionData? = null
        private set

    @Volatile
    var isDelayScreenActive: Boolean = false
        private set

    @Volatile
    var isDelayScreenConfirmed: Boolean = false
        private set

    private var currentDelayPackage: String? = null
    private var delayScreenStartTime: Long = 0L
    private var unconfirmedLaunchAttempts: Int = 0

    companion object {
        private const val DELAY_STUCK_TIMEOUT_MS = 60_000L
        private const val DELAY_UNCONFIRMED_TIMEOUT_MS = 1_500L
        private const val MAX_UNCONFIRMED_LAUNCH_ATTEMPTS = 3
    }

    @Synchronized
    fun clearDelayState() {
        isDelayScreenActive = false
        isDelayScreenConfirmed = false
        currentDelayPackage = null
        unconfirmedLaunchAttempts = 0
    }

    @Synchronized
    fun onDelayScreenPresented(packageName: String?) {
        if (isDelayScreenActive && (packageName == null || currentDelayPackage == packageName)) {
            isDelayScreenConfirmed = true
            unconfirmedLaunchAttempts = 0
        }
    }

    @Synchronized
    fun shouldRetryUnconfirmedDelay(packageName: String, now: Long): Boolean {
        return isDelayScreenActive &&
            !isDelayScreenConfirmed &&
            currentDelayPackage == packageName &&
            unconfirmedLaunchAttempts < MAX_UNCONFIRMED_LAUNCH_ATTEMPTS &&
            (now - delayScreenStartTime) > DELAY_UNCONFIRMED_TIMEOUT_MS
    }

    @Synchronized
    fun onForegroundAppChanged(
        packageName: String,
        config: MonitorConfig,
        now: Long,
        isDeviceUnlockedAndInteractive: Boolean
    ): List<SessionAction> {
        val actions = mutableListOf<SessionAction>()
        if (!config.isMonitoring) {
            return actions
        }

        val existing = currentSession
        if (existing != null) {
            if (config.selectedApps.contains(packageName)) {
                val switchedApp = existing.packageName != packageName
                var updated = existing
                if (switchedApp) {
                    updated = flushUsageInto(updated, now, actions)
                    updated = updated.copy(
                        packageName = packageName,
                        appName = config.appNames[packageName] ?: packageName
                    )
                }

                if (updated.isPaused) {
                    if (updated.remainingMillisWhenPaused <= 0L) {
                        currentSession = null
                        actions.add(SessionAction.CancelExpirationAlarm)
                        actions.add(SessionAction.UpdateNotification)
                    } else {
                        val newExpiresAt = now + updated.remainingMillisWhenPaused
                        currentSession = updated.copy(
                            expiresAtMillis = newExpiresAt,
                            isPaused = false,
                            pausedByScreenOff = false,
                            remainingMillisWhenPaused = 0L,
                            activeSegmentStartMillis = now
                        )
                        actions.add(SessionAction.ScheduleExpirationAlarm(newExpiresAt))
                        actions.add(SessionAction.UpdateNotification)
                        if (switchedApp) {
                            actions.add(
                                SessionAction.ShowSwitchPill(
                                    remainingMillis = newExpiresAt - now,
                                    backgroundColor = config.backgroundColor
                                )
                            )
                        }
                    }
                } else if (now >= updated.expiresAtMillis) {
                    flushUsageInto(updated, now, actions)
                    currentSession = null
                    actions.add(SessionAction.CancelExpirationAlarm)
                    actions.add(SessionAction.UpdateNotification)
                } else {
                    val active = if (updated.activeSegmentStartMillis == 0L) {
                        updated.copy(activeSegmentStartMillis = now)
                    } else {
                        updated
                    }
                    currentSession = active
                    if (switchedApp) {
                        actions.add(SessionAction.UpdateNotification)
                        actions.add(
                            SessionAction.ShowSwitchPill(
                                remainingMillis = active.expiresAtMillis - now,
                                backgroundColor = config.backgroundColor
                            )
                        )
                    }
                }
            } else if (!existing.isPaused) {
                val flushed = flushUsageInto(existing, now, actions)
                if (config.pauseTimerOnLeave) {
                    val remaining = (flushed.expiresAtMillis - now).coerceAtLeast(0L)
                    currentSession = flushed.copy(
                        remainingMillisWhenPaused = remaining,
                        isPaused = true,
                        pausedByScreenOff = false
                    )
                    actions.add(SessionAction.CancelExpirationAlarm)
                    actions.add(SessionAction.UpdateNotification)
                } else if (now >= flushed.expiresAtMillis) {
                    currentSession = null
                    actions.add(SessionAction.CancelExpirationAlarm)
                    actions.add(SessionAction.UpdateNotification)
                } else {
                    currentSession = flushed
                }
            }
        }

        if (config.selectedApps.contains(packageName)) {
            val activeSession = currentSession
            val hasActiveTimeLimit = activeSession != null &&
                activeSession.packageName == packageName &&
                !activeSession.isPaused

            if (isDelayScreenActive && currentDelayPackage != packageName) {
                isDelayScreenActive = false
                isDelayScreenConfirmed = false
                unconfirmedLaunchAttempts = 0
            }

            val delayTimeoutMs = if (isDelayScreenConfirmed) {
                DELAY_STUCK_TIMEOUT_MS
            } else {
                DELAY_UNCONFIRMED_TIMEOUT_MS
            }
            if (isDelayScreenActive && (now - delayScreenStartTime) > delayTimeoutMs) {
                isDelayScreenActive = false
                isDelayScreenConfirmed = false
            }

            if (!isDelayScreenActive &&
                !hasActiveTimeLimit &&
                isDeviceUnlockedAndInteractive &&
                unconfirmedLaunchAttempts < MAX_UNCONFIRMED_LAUNCH_ATTEMPTS
            ) {
                isDelayScreenActive = true
                isDelayScreenConfirmed = false
                currentDelayPackage = packageName
                delayScreenStartTime = now
                unconfirmedLaunchAttempts += 1
                actions.add(SessionAction.ShowDelayScreen(packageName))
            }
        } else {
            if (isDelayScreenActive || unconfirmedLaunchAttempts > 0) {
                isDelayScreenActive = false
                isDelayScreenConfirmed = false
                currentDelayPackage = null
                unconfirmedLaunchAttempts = 0
            }
        }

        return actions
    }

    @Synchronized
    fun onDelayFinished(
        packageName: String?,
        appName: String?,
        timeLimitMinutes: Int,
        isStayingMindful: Boolean,
        pauseDurationMs: Long,
        config: MonitorConfig,
        now: Long
    ): List<SessionAction> {
        val actions = mutableListOf<SessionAction>()
        isDelayScreenActive = false
        isDelayScreenConfirmed = false
        currentDelayPackage = null
        unconfirmedLaunchAttempts = 0

        if (packageName == null) {
            return actions
        }
        val resolvedName = appName ?: config.appNames[packageName] ?: packageName

        if (isStayingMindful) {
            actions.add(SessionAction.ResetLastForegroundIfMatches(packageName))
            actions.add(
                SessionAction.RecordPauseAvoided(
                    packageName = packageName,
                    appName = resolvedName,
                    pauseDurationMs = pauseDurationMs,
                    timestamp = now
                )
            )
            actions.add(SessionAction.NudgePollIdle)
        } else if (timeLimitMinutes > 0) {
            actions.add(
                SessionAction.RecordPauseContinued(
                    packageName = packageName,
                    appName = resolvedName,
                    pauseDurationMs = pauseDurationMs,
                    timestamp = now
                )
            )
            val expiresAt = now + timeLimitMinutes * 60_000L
            currentSession = SessionData(
                expiresAtMillis = expiresAt,
                packageName = packageName,
                appName = resolvedName,
                activeSegmentStartMillis = now
            )
            actions.add(SessionAction.ScheduleExpirationAlarm(expiresAt))
            actions.add(SessionAction.UpdateNotification)
        }

        return actions
    }

    @Synchronized
    fun onTimeLimitExtended(
        packageName: String?,
        appName: String?,
        extraMinutes: Int,
        config: MonitorConfig,
        now: Long
    ): List<SessionAction> {
        val actions = mutableListOf<SessionAction>()
        if (packageName == null || extraMinutes <= 0) {
            return actions
        }
        val resolvedName = appName ?: config.appNames[packageName] ?: packageName
        actions.add(
            SessionAction.RecordLimitExtended(
                packageName = packageName,
                appName = resolvedName,
                timestamp = now
            )
        )
        val expiresAt = now + extraMinutes * 60_000L
        currentSession = SessionData(
            expiresAtMillis = expiresAt,
            packageName = packageName,
            appName = resolvedName,
            activeSegmentStartMillis = now
        )
        actions.add(SessionAction.ScheduleExpirationAlarm(expiresAt))
        actions.add(SessionAction.UpdateNotification)
        return actions
    }

    @Synchronized
    fun onSessionExpired(
        now: Long,
        isSessionAppInForeground: (String) -> Boolean
    ): List<SessionAction> {
        val actions = mutableListOf<SessionAction>()
        val session = currentSession ?: return actions
        if (session.isPaused) {
            return actions
        }
        actions.add(SessionAction.DismissSwitchPill)
        flushUsageInto(session, now, actions)
        currentSession = null
        actions.add(SessionAction.CancelExpirationAlarm)
        actions.add(SessionAction.UpdateNotification)
        if (isSessionAppInForeground(session.packageName)) {
            actions.add(SessionAction.ShowTimeExpiredScreen(session))
        }
        return actions
    }

    @Synchronized
    fun onScreenOff(config: MonitorConfig, now: Long): List<SessionAction> {
        val actions = mutableListOf<SessionAction>()
        actions.add(SessionAction.DismissSwitchPill)
        val session = currentSession ?: return actions
        if (!session.isPaused) {
            val flushed = flushUsageInto(session, now, actions)
            if (config.pauseTimerOnLeave) {
                val remaining = (flushed.expiresAtMillis - now).coerceAtLeast(0L)
                currentSession = flushed.copy(
                    remainingMillisWhenPaused = remaining,
                    isPaused = true,
                    pausedByScreenOff = true
                )
                actions.add(SessionAction.CancelExpirationAlarm)
                actions.add(SessionAction.UpdateNotification)
            } else {
                currentSession = flushed
            }
        }
        return actions
    }

    @Synchronized
    fun onUserUnlocked(now: Long): List<SessionAction> {
        val actions = mutableListOf<SessionAction>()
        val session = currentSession ?: return actions
        if (session.isPaused && session.pausedByScreenOff) {
            if (session.remainingMillisWhenPaused <= 0L) {
                currentSession = null
                actions.add(SessionAction.CancelExpirationAlarm)
                actions.add(SessionAction.UpdateNotification)
            } else {
                val newExpiresAt = now + session.remainingMillisWhenPaused
                currentSession = session.copy(
                    expiresAtMillis = newExpiresAt,
                    isPaused = false,
                    pausedByScreenOff = false,
                    remainingMillisWhenPaused = 0L,
                    activeSegmentStartMillis = now
                )
                actions.add(SessionAction.ScheduleExpirationAlarm(newExpiresAt))
                actions.add(SessionAction.UpdateNotification)
            }
        } else if (!session.isPaused && now >= session.expiresAtMillis) {
            currentSession = null
            actions.add(SessionAction.CancelExpirationAlarm)
            actions.add(SessionAction.UpdateNotification)
        }
        return actions
    }

    @Synchronized
    fun onMonitoringStopped(now: Long): List<SessionAction> {
        val actions = mutableListOf<SessionAction>()
        actions.add(SessionAction.DismissSwitchPill)
        currentSession?.let { flushUsageInto(it, now, actions) }
        isDelayScreenActive = false
        isDelayScreenConfirmed = false
        currentDelayPackage = null
        unconfirmedLaunchAttempts = 0
        currentSession = null
        actions.add(SessionAction.CancelExpirationAlarm)
        return actions
    }

    private fun flushUsageInto(
        session: SessionData,
        now: Long,
        actions: MutableList<SessionAction>
    ): SessionData {
        if (!session.isPaused && session.activeSegmentStartMillis > 0L) {
            val elapsed = (now - session.activeSegmentStartMillis).coerceAtLeast(0L)
            if (elapsed > 0L) {
                actions.add(
                    SessionAction.FlushUsage(
                        packageName = session.packageName,
                        appName = session.appName,
                        durationMs = elapsed,
                        timestamp = now
                    )
                )
            }
            return session.copy(activeSegmentStartMillis = 0L)
        }
        return session
    }
}
