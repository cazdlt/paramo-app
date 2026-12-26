package com.kolibrika.paramo

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertNotNull
import org.junit.Assert.assertNull
import org.junit.Assert.assertTrue
import org.junit.Test

class SessionManagerTest {

    private val appA = "com.instagram.android"
    private val appB = "com.zhiliaoapp.musically"
    private val otherApp = "com.android.settings"

    private fun baseConfig(pauseTimerOnLeave: Boolean = false): MonitorConfig {
        return MonitorConfig(
            selectedApps = setOf(appA, appB),
            appNames = mapOf(appA to "Instagram", appB to "TikTok"),
            delaySeconds = 5,
            backgroundColor = 0xFF1E2E27.toInt(),
            timeLimitOptions = listOf(2, 5, 10),
            isMonitoring = true,
            pauseTimerOnLeave = pauseTimerOnLeave
        )
    }

    @Test
    fun monitoredAppOpenTriggersDelayScreen() {
        val manager = SessionManager()
        val config = baseConfig()

        val actions = manager.onForegroundAppChanged(
            packageName = appA,
            config = config,
            now = 1_000L,
            isDeviceUnlockedAndInteractive = true
        )

        assertTrue(manager.isDelayScreenActive)
        assertEquals(listOf(SessionAction.ShowDelayScreen(appA)), actions)

        val duplicateActions = manager.onForegroundAppChanged(
            packageName = appA,
            config = config,
            now = 2_000L,
            isDeviceUnlockedAndInteractive = true
        )
        assertTrue(duplicateActions.isEmpty())
    }

    @Test
    fun continueWithTimeLimitCreatesActiveSessionAndSchedulesAlarm() {
        val manager = SessionManager()
        val config = baseConfig()

        manager.onForegroundAppChanged(appA, config, 1_000L, true)
        val actions = manager.onDelayFinished(
            packageName = appA,
            appName = "Instagram",
            timeLimitMinutes = 5,
            isStayingMindful = false,
            pauseDurationMs = 5_000L,
            config = config,
            now = 6_000L
        )

        assertFalse(manager.isDelayScreenActive)
        val session = manager.currentSession
        assertNotNull(session)
        assertEquals(appA, session!!.packageName)
        assertEquals("Instagram", session.appName)
        assertEquals(6_000L + 300_000L, session.expiresAtMillis)
        assertEquals(6_000L, session.activeSegmentStartMillis)
        assertFalse(session.isPaused)

        assertTrue(
            actions.contains(
                SessionAction.RecordPauseContinued(
                    packageName = appA,
                    appName = "Instagram",
                    pauseDurationMs = 5_000L,
                    timestamp = 6_000L
                )
            )
        )
        assertTrue(actions.contains(SessionAction.ScheduleExpirationAlarm(306_000L)))
        assertTrue(actions.contains(SessionAction.UpdateNotification))
    }

    @Test
    fun stayMindfulRecordsAvoidedWithoutCreatingSession() {
        val manager = SessionManager()
        val config = baseConfig()

        manager.onForegroundAppChanged(appA, config, 1_000L, true)
        val actions = manager.onDelayFinished(
            packageName = appA,
            appName = "Instagram",
            timeLimitMinutes = 0,
            isStayingMindful = true,
            pauseDurationMs = 3_000L,
            config = config,
            now = 4_000L
        )

        assertFalse(manager.isDelayScreenActive)
        assertNull(manager.currentSession)
        assertEquals(
            listOf(
                SessionAction.ResetLastForegroundIfMatches(appA),
                SessionAction.RecordPauseAvoided(
                    packageName = appA,
                    appName = "Instagram",
                    pauseDurationMs = 3_000L,
                    timestamp = 4_000L
                ),
                SessionAction.NudgePollIdle
            ),
            actions
        )
    }

    @Test
    fun switchingBetweenTwoMonitoredAppsKeepsSessionFlushesUsageAndShowsSwitchPill() {
        val manager = SessionManager()
        val config = baseConfig()

        manager.onDelayFinished(appA, "Instagram", 5, false, 5_000L, config, 10_000L)
        val switchActions = manager.onForegroundAppChanged(appB, config, 40_000L, true)

        val session = manager.currentSession
        assertNotNull(session)
        assertEquals(appB, session!!.packageName)
        assertEquals("TikTok", session.appName)
        assertEquals(310_000L, session.expiresAtMillis)
        assertEquals(40_000L, session.activeSegmentStartMillis)
        assertFalse(session.isPaused)

        assertEquals(
            listOf(
                SessionAction.FlushUsage(
                    packageName = appA,
                    appName = "Instagram",
                    durationMs = 30_000L,
                    timestamp = 40_000L
                ),
                SessionAction.UpdateNotification,
                SessionAction.ShowSwitchPill(
                    remainingMillis = 270_000L,
                    backgroundColor = config.backgroundColor
                )
            ),
            switchActions
        )
    }

    @Test
    fun leaveMonitoredAppWithPauseTimerOnLeaveTruePausesAndResumesOnReturn() {
        val manager = SessionManager()
        val config = baseConfig(pauseTimerOnLeave = true)

        manager.onDelayFinished(appA, "Instagram", 5, false, 5_000L, config, 10_000L)

        val leaveActions = manager.onForegroundAppChanged(otherApp, config, 70_000L, true)
        val paused = manager.currentSession
        assertNotNull(paused)
        assertTrue(paused!!.isPaused)
        assertFalse(paused.pausedByScreenOff)
        assertEquals(240_000L, paused.remainingMillisWhenPaused)
        assertEquals(0L, paused.activeSegmentStartMillis)
        assertTrue(
            leaveActions.contains(
                SessionAction.FlushUsage(appA, "Instagram", 60_000L, 70_000L)
            )
        )
        assertTrue(leaveActions.contains(SessionAction.CancelExpirationAlarm))
        assertTrue(leaveActions.contains(SessionAction.UpdateNotification))

        val returnActions = manager.onForegroundAppChanged(appA, config, 200_000L, true)
        val resumed = manager.currentSession
        assertNotNull(resumed)
        assertFalse(resumed!!.isPaused)
        assertEquals(440_000L, resumed.expiresAtMillis)
        assertEquals(200_000L, resumed.activeSegmentStartMillis)
        assertTrue(returnActions.contains(SessionAction.ScheduleExpirationAlarm(440_000L)))
        assertTrue(returnActions.contains(SessionAction.UpdateNotification))
        assertFalse(returnActions.any { it is SessionAction.ShowDelayScreen })
    }

    @Test
    fun leaveMonitoredAppWithPauseTimerOnLeaveFalseKeepsTimerRunning() {
        val manager = SessionManager()
        val config = baseConfig(pauseTimerOnLeave = false)

        manager.onDelayFinished(appA, "Instagram", 2, false, 5_000L, config, 10_000L)

        val leaveActions = manager.onForegroundAppChanged(otherApp, config, 40_000L, true)
        val sessionAfterLeave = manager.currentSession
        assertNotNull(sessionAfterLeave)
        assertFalse(sessionAfterLeave!!.isPaused)
        assertEquals(0L, sessionAfterLeave.activeSegmentStartMillis)
        assertEquals(
            listOf(SessionAction.FlushUsage(appA, "Instagram", 30_000L, 40_000L)),
            leaveActions
        )

        val returnBeforeExpiry = manager.onForegroundAppChanged(appA, config, 60_000L, true)
        assertTrue(returnBeforeExpiry.isEmpty())
        assertEquals(60_000L, manager.currentSession!!.activeSegmentStartMillis)

        manager.onForegroundAppChanged(otherApp, config, 80_000L, true)
        val returnAfterExpiry = manager.onForegroundAppChanged(appA, config, 200_000L, true)
        assertNull(manager.currentSession)
        assertTrue(returnAfterExpiry.contains(SessionAction.CancelExpirationAlarm))
        assertTrue(returnAfterExpiry.contains(SessionAction.UpdateNotification))
        assertTrue(returnAfterExpiry.contains(SessionAction.ShowDelayScreen(appA)))
    }

    @Test
    fun screenOffPausesSessionAndUnlockResumesIt() {
        val manager = SessionManager()
        val config = baseConfig(pauseTimerOnLeave = true)

        manager.onDelayFinished(appA, "Instagram", 5, false, 5_000L, config, 10_000L)

        val offActions = manager.onScreenOff(config, 70_000L)
        val paused = manager.currentSession
        assertNotNull(paused)
        assertTrue(paused!!.isPaused)
        assertTrue(paused.pausedByScreenOff)
        assertEquals(240_000L, paused.remainingMillisWhenPaused)
        assertTrue(offActions.contains(SessionAction.DismissSwitchPill))
        assertTrue(offActions.contains(SessionAction.FlushUsage(appA, "Instagram", 60_000L, 70_000L)))
        assertTrue(offActions.contains(SessionAction.CancelExpirationAlarm))
        assertTrue(offActions.contains(SessionAction.UpdateNotification))

        val unlockActions = manager.onUserUnlocked(150_000L)
        val resumed = manager.currentSession
        assertNotNull(resumed)
        assertFalse(resumed!!.isPaused)
        assertFalse(resumed.pausedByScreenOff)
        assertEquals(390_000L, resumed.expiresAtMillis)
        assertEquals(150_000L, resumed.activeSegmentStartMillis)
        assertEquals(
            listOf(
                SessionAction.ScheduleExpirationAlarm(390_000L),
                SessionAction.UpdateNotification
            ),
            unlockActions
        )
    }

    @Test
    fun sessionExpirationFlushesUsageAndShowsExpiredScreenOnlyWhenInForeground() {
        val manager = SessionManager()
        val config = baseConfig()

        manager.onDelayFinished(appA, "Instagram", 2, false, 5_000L, config, 10_000L)
        val foregroundExpireActions = manager.onSessionExpired(130_000L) { it == appA }

        assertNull(manager.currentSession)
        assertTrue(foregroundExpireActions.contains(SessionAction.DismissSwitchPill))
        assertTrue(
            foregroundExpireActions.contains(
                SessionAction.FlushUsage(appA, "Instagram", 120_000L, 130_000L)
            )
        )
        assertTrue(foregroundExpireActions.contains(SessionAction.CancelExpirationAlarm))
        assertTrue(foregroundExpireActions.contains(SessionAction.UpdateNotification))
        assertTrue(foregroundExpireActions.any { it is SessionAction.ShowTimeExpiredScreen })

        manager.onTimeLimitExtended(appA, "Instagram", 2, config, 135_000L)
        val backgroundExpireActions = manager.onSessionExpired(255_000L) { false }

        assertNull(manager.currentSession)
        assertFalse(backgroundExpireActions.any { it is SessionAction.ShowTimeExpiredScreen })
    }

    @Test
    fun monitoringStoppedFlushesAndClearsAllState() {
        val manager = SessionManager()
        val config = baseConfig()

        manager.onDelayFinished(appA, "Instagram", 5, false, 5_000L, config, 10_000L)
        val actions = manager.onMonitoringStopped(50_000L)

        assertNull(manager.currentSession)
        assertFalse(manager.isDelayScreenActive)
        assertEquals(
            listOf(
                SessionAction.DismissSwitchPill,
                SessionAction.FlushUsage(appA, "Instagram", 40_000L, 50_000L),
                SessionAction.CancelExpirationAlarm
            ),
            actions
        )
    }

    @Test
    fun timeLimitExtendedCreatesNewSessionAndIgnoresInvalidInputs() {
        val manager = SessionManager()
        val config = baseConfig()

        assertTrue(manager.onTimeLimitExtended(null, "Instagram", 5, config, 10_000L).isEmpty())
        assertTrue(manager.onTimeLimitExtended(appA, "Instagram", 0, config, 10_000L).isEmpty())
        assertNull(manager.currentSession)

        val actions = manager.onTimeLimitExtended(appA, null, 3, config, 20_000L)
        val session = manager.currentSession
        assertNotNull(session)
        assertEquals("Instagram", session!!.appName)
        assertEquals(200_000L, session.expiresAtMillis)
        assertEquals(
            listOf(
                SessionAction.RecordLimitExtended(appA, "Instagram", 20_000L),
                SessionAction.ScheduleExpirationAlarm(200_000L),
                SessionAction.UpdateNotification
            ),
            actions
        )
    }

    @Test
    fun clearDelayStateAllowsRetriggeringDelayScreen() {
        val manager = SessionManager()
        val config = baseConfig()

        manager.onForegroundAppChanged(appA, config, 1_000L, true)
        assertTrue(manager.isDelayScreenActive)

        manager.clearDelayState()
        assertFalse(manager.isDelayScreenActive)

        val retryActions = manager.onForegroundAppChanged(appA, config, 2_000L, true)
        assertEquals(listOf(SessionAction.ShowDelayScreen(appA)), retryActions)
    }

    @Test
    fun monitoringDisabledOrLockedDeviceDoesNotTriggerDelayScreen() {
        val manager = SessionManager()
        val disabledConfig = baseConfig().copy(isMonitoring = false)

        assertTrue(manager.onForegroundAppChanged(appA, disabledConfig, 1_000L, true).isEmpty())
        assertFalse(manager.isDelayScreenActive)

        val lockedActions = manager.onForegroundAppChanged(appA, baseConfig(), 2_000L, false)
        assertTrue(lockedActions.isEmpty())
        assertFalse(manager.isDelayScreenActive)
    }

    @Test
    fun userUnlockedClearsSessionWhenExpiredWhileLocked() {
        val manager = SessionManager()
        val config = baseConfig(pauseTimerOnLeave = false)

        manager.onDelayFinished(appA, "Instagram", 2, false, 5_000L, config, 10_000L)
        manager.onScreenOff(config, 40_000L)

        val actions = manager.onUserUnlocked(200_000L)
        assertNull(manager.currentSession)
        assertEquals(
            listOf(
                SessionAction.CancelExpirationAlarm,
                SessionAction.UpdateNotification
            ),
            actions
        )
    }

    @Test
    fun unconfirmedDelayLaunchRetriesUpToCapThenResetsOnLeave() {
        val manager = SessionManager()
        val config = baseConfig()

        assertEquals(
            listOf(SessionAction.ShowDelayScreen(appA)),
            manager.onForegroundAppChanged(appA, config, 1_000L, true)
        )
        assertTrue(manager.isDelayScreenActive)
        assertFalse(manager.isDelayScreenConfirmed)
        assertFalse(manager.shouldRetryUnconfirmedDelay(appA, 2_000L))
        assertTrue(manager.shouldRetryUnconfirmedDelay(appA, 2_600L))

        assertEquals(
            listOf(SessionAction.ShowDelayScreen(appA)),
            manager.onForegroundAppChanged(appA, config, 2_600L, true)
        )
        assertTrue(manager.shouldRetryUnconfirmedDelay(appA, 4_200L))

        assertEquals(
            listOf(SessionAction.ShowDelayScreen(appA)),
            manager.onForegroundAppChanged(appA, config, 4_200L, true)
        )
        assertFalse(manager.shouldRetryUnconfirmedDelay(appA, 6_000L))
        assertTrue(manager.onForegroundAppChanged(appA, config, 6_000L, true).isEmpty())

        manager.onForegroundAppChanged(otherApp, config, 7_000L, true)
        assertEquals(
            listOf(SessionAction.ShowDelayScreen(appA)),
            manager.onForegroundAppChanged(appA, config, 8_000L, true)
        )
    }

    @Test
    fun confirmedDelayScreenDoesNotRetryBeforeStuckTimeout() {
        val manager = SessionManager()
        val config = baseConfig()

        manager.onForegroundAppChanged(appA, config, 1_000L, true)
        manager.onDelayScreenPresented(appA)

        assertTrue(manager.isDelayScreenActive)
        assertTrue(manager.isDelayScreenConfirmed)
        assertFalse(manager.shouldRetryUnconfirmedDelay(appA, 10_000L))
        assertTrue(manager.onForegroundAppChanged(appA, config, 10_000L, true).isEmpty())
    }
}
