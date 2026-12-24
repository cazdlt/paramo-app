package com.kolibrika.paramo

import com.kolibrika.paramo.StatsDatabase.StatsEventRecord
import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class StatsDatabaseTest {

    @Test
    fun slotIndexForHourMapsAllDayBoundaries() {
        assertEquals(3, StatsDatabase.slotIndexForHour(0))
        assertEquals(3, StatsDatabase.slotIndexForHour(5))
        assertEquals(0, StatsDatabase.slotIndexForHour(6))
        assertEquals(0, StatsDatabase.slotIndexForHour(11))
        assertEquals(1, StatsDatabase.slotIndexForHour(12))
        assertEquals(1, StatsDatabase.slotIndexForHour(17))
        assertEquals(2, StatsDatabase.slotIndexForHour(18))
        assertEquals(2, StatsDatabase.slotIndexForHour(23))
    }

    @Test
    @Suppress("UNCHECKED_CAST")
    fun aggregateEmptyEventsReturnsZeroesAndEmptyApps() {
        val result = StatsDatabase.aggregateStatsEvents(emptyList())

        assertEquals(0, result["avoidedCount"])
        assertEquals(0, result["continuedCount"])
        assertEquals(0L, result["mindfulPauseMs"])
        assertEquals(0L, result["appUsageMs"])
        assertEquals(0, result["limitRespectedCount"])
        assertEquals(0, result["limitExtendedCount"])
        assertEquals(-1, result["peakHour"])
        assertEquals(0, result["peakHourAttempts"])

        val apps = result["apps"] as List<Map<String, Any>>
        assertTrue(apps.isEmpty())

        val slots = result["timeSlots"] as List<Map<String, Any>>
        assertEquals(4, slots.size)
        assertEquals("morning", slots[0]["slot"])
        assertEquals("afternoon", slots[1]["slot"])
        assertEquals("evening", slots[2]["slot"])
        assertEquals("night", slots[3]["slot"])
    }

    @Test
    @Suppress("UNCHECKED_CAST")
    fun aggregateEventsComputesTotalsPeakHourSlotsAndAppSorting() {
        val events = listOf(
            StatsEventRecord(9, "com.a", "Alpha", StatsDatabase.EVENT_PAUSE_AVOIDED, 5000L),
            StatsEventRecord(14, "com.b", "Beta", StatsDatabase.EVENT_PAUSE_AVOIDED, 4000L),
            StatsEventRecord(14, "com.b", "Beta New", StatsDatabase.EVENT_PAUSE_CONTINUED, 6000L),
            StatsEventRecord(14, "com.b", "", StatsDatabase.EVENT_SESSION_USAGE, 120000L),
            StatsEventRecord(20, "com.b", "Beta New", StatsDatabase.EVENT_LIMIT_RESPECTED, 0L),
            StatsEventRecord(2, "com.c", "Gamma", StatsDatabase.EVENT_SESSION_USAGE, 30000L),
            StatsEventRecord(2, "com.c", "Gamma", StatsDatabase.EVENT_LIMIT_EXTENDED, 0L),
            StatsEventRecord(99, "com.a", "Alpha", StatsDatabase.EVENT_PAUSE_CONTINUED, -100L)
        )

        val result = StatsDatabase.aggregateStatsEvents(events)

        assertEquals(2, result["avoidedCount"])
        assertEquals(2, result["continuedCount"])
        assertEquals(15000L, result["mindfulPauseMs"])
        assertEquals(150000L, result["appUsageMs"])
        assertEquals(1, result["limitRespectedCount"])
        assertEquals(1, result["limitExtendedCount"])
        assertEquals(14, result["peakHour"])
        assertEquals(2, result["peakHourAttempts"])

        val slots = result["timeSlots"] as List<Map<String, Any>>
        assertEquals(1, slots[0]["attempts"])
        assertEquals(1, slots[0]["avoided"])
        assertEquals(2, slots[1]["attempts"])
        assertEquals(1, slots[1]["avoided"])
        assertEquals(1, slots[2]["attempts"])
        assertEquals(0, slots[2]["avoided"])
        assertEquals(0, slots[3]["attempts"])
        assertEquals(0, slots[3]["avoided"])

        val apps = result["apps"] as List<Map<String, Any>>
        assertEquals(3, apps.size)
        assertEquals("com.b", apps[0]["packageName"])
        assertEquals("Beta New", apps[0]["appName"])
        assertEquals(1, apps[0]["avoidedCount"])
        assertEquals(1, apps[0]["continuedCount"])
        assertEquals(10000L, apps[0]["mindfulPauseMs"])
        assertEquals(120000L, apps[0]["usageMs"])
        assertEquals(1, apps[0]["limitRespectedCount"])
        assertEquals("com.a", apps[1]["packageName"])
        assertEquals(5000L, apps[1]["mindfulPauseMs"])
        assertEquals("com.c", apps[2]["packageName"])
        assertEquals(1, apps[2]["limitExtendedCount"])
    }

    @Test
    fun peakHourTieKeepsEarliestHour() {
        val events = listOf(
            StatsEventRecord(19, "com.a", "Alpha", StatsDatabase.EVENT_PAUSE_AVOIDED, 1000L),
            StatsEventRecord(8, "com.a", "Alpha", StatsDatabase.EVENT_PAUSE_CONTINUED, 1000L)
        )

        val result = StatsDatabase.aggregateStatsEvents(events)

        assertEquals(8, result["peakHour"])
        assertEquals(1, result["peakHourAttempts"])
    }
}
