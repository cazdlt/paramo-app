package com.kolibrika.paramo

import org.junit.Assert.assertEquals
import org.junit.Assert.assertFalse
import org.junit.Assert.assertTrue
import org.junit.Test

class MonitorConfigTest {

    @Test
    fun jsonRoundTripPreservesAllFields() {
        val original = MonitorConfig(
            selectedApps = setOf("com.instagram.android", "com.zhiliaoapp.musically"),
            appNames = mapOf(
                "com.instagram.android" to "Instagram",
                "com.zhiliaoapp.musically" to "TikTok"
            ),
            delaySeconds = 12,
            mindfulMessage = "Respira profundo",
            backgroundColor = 0xFF102030.toInt(),
            timeLimitOptions = listOf(5, 15, 30),
            timeExpiredMessage = "Tiempo cumplido",
            isMonitoring = true,
            pauseTimerOnLeave = true
        )

        val json = MonitorConfig.toJsonString(original)
        val parsed = MonitorConfig.fromJsonString(json)

        assertEquals(original, parsed)
    }

    @Test
    fun delaySecondsIsClampedBetween1And30() {
        val tooLow = MonitorConfig.fromJsonString("""{"delaySeconds": 0}""")
        val negative = MonitorConfig.fromJsonString("""{"delaySeconds": -5}""")
        val tooHigh = MonitorConfig.fromJsonString("""{"delaySeconds": 99}""")
        val missing = MonitorConfig.fromJsonString("""{}""")

        assertEquals(1, tooLow.delaySeconds)
        assertEquals(1, negative.delaySeconds)
        assertEquals(30, tooHigh.delaySeconds)
        assertEquals(5, missing.delaySeconds)
    }

    @Test
    fun corruptOrEmptyJsonFallsBackToDefaults() {
        val empty = MonitorConfig.fromJsonString("")
        val blank = MonitorConfig.fromJsonString("   ")
        val corrupt = MonitorConfig.fromJsonString("{not-valid-json")

        val expected = MonitorConfig()
        assertEquals(expected, empty)
        assertEquals(expected, blank)
        assertEquals(expected, corrupt)
        assertFalse(corrupt.isMonitoring)
        assertEquals(MonitorConfig.DEFAULT_TIME_LIMIT_OPTIONS, corrupt.timeLimitOptions)
    }

    @Test
    fun blankOrDefaultMessagesResolveToLocalizedDefaults() {
        val localizedMindful = "Haz una pausa antes de abrir esta app."
        val localizedExpired = "Se acabó el tiempo."

        val blankJson = """{"mindfulMessage": "   ", "timeExpiredMessage": ""}"""
        val fromBlank = MonitorConfig.fromJsonString(
            jsonString = blankJson,
            defaultMindfulMessage = localizedMindful,
            defaultTimeExpiredMessage = localizedExpired
        )
        assertEquals(localizedMindful, fromBlank.mindfulMessage)
        assertEquals(localizedExpired, fromBlank.timeExpiredMessage)

        val defaultConstJson = MonitorConfig.toJsonString(
            MonitorConfig(
                mindfulMessage = MonitorConfig.DEFAULT_MINDFUL_MESSAGE,
                timeExpiredMessage = MonitorConfig.DEFAULT_TIME_EXPIRED_MESSAGE
            )
        )
        val fromDefaultConst = MonitorConfig.fromJsonString(
            jsonString = defaultConstJson,
            defaultMindfulMessage = localizedMindful,
            defaultTimeExpiredMessage = localizedExpired
        )
        assertEquals(localizedMindful, fromDefaultConst.mindfulMessage)
        assertEquals(localizedExpired, fromDefaultConst.timeExpiredMessage)
    }

    @Test
    fun customMessagesArePreservedWhenLocalizedDefaultsDiffer() {
        val json = """{"mindfulMessage": "Custom pause", "timeExpiredMessage": "Custom expired"}"""
        val parsed = MonitorConfig.fromJsonString(
            jsonString = json,
            defaultMindfulMessage = "Localized mindful",
            defaultTimeExpiredMessage = "Localized expired"
        )

        assertEquals("Custom pause", parsed.mindfulMessage)
        assertEquals("Custom expired", parsed.timeExpiredMessage)
        assertTrue(parsed.selectedApps.isEmpty())
    }
}
