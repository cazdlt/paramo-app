package com.kolibrika.paramo

import android.content.ContentValues
import android.content.Context
import android.database.sqlite.SQLiteDatabase
import android.database.sqlite.SQLiteOpenHelper
import android.util.Log
import java.util.Calendar
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

class StatsDatabase private constructor(context: Context) :
    SQLiteOpenHelper(context.applicationContext, DATABASE_NAME, null, DATABASE_VERSION) {

    init {
        setWriteAheadLoggingEnabled(true)
    }

    override fun onConfigure(db: SQLiteDatabase) {
        super.onConfigure(db)
        db.rawQuery("PRAGMA busy_timeout = 3000", null).use { it.moveToFirst() }
    }

    override fun onCreate(db: SQLiteDatabase) {
        db.execSQL(
            """
            CREATE TABLE $TABLE_EVENTS (
                id INTEGER PRIMARY KEY AUTOINCREMENT,
                timestamp INTEGER NOT NULL,
                hour_of_day INTEGER NOT NULL,
                package_name TEXT NOT NULL,
                app_name TEXT NOT NULL,
                event_type TEXT NOT NULL,
                duration_ms INTEGER NOT NULL DEFAULT 0
            )
            """.trimIndent()
        )
        db.execSQL("CREATE INDEX idx_events_timestamp ON $TABLE_EVENTS(timestamp)")
    }

    override fun onUpgrade(db: SQLiteDatabase, oldVersion: Int, newVersion: Int) {
    }

    fun recordEventAsync(
        packageName: String,
        appName: String,
        eventType: String,
        durationMs: Long = 0L,
        timestamp: Long = System.currentTimeMillis()
    ) {
        writeExecutor.execute {
            recordEvent(packageName, appName, eventType, durationMs, timestamp)
        }
    }

    fun recordEvent(
        packageName: String,
        appName: String,
        eventType: String,
        durationMs: Long = 0L,
        timestamp: Long = System.currentTimeMillis()
    ) {
        try {
            val calendar = Calendar.getInstance().apply { timeInMillis = timestamp }
            val hour = calendar.get(Calendar.HOUR_OF_DAY)
            val values = ContentValues().apply {
                put("timestamp", timestamp)
                put("hour_of_day", hour)
                put("package_name", packageName)
                put("app_name", appName)
                put("event_type", eventType)
                put("duration_ms", durationMs.coerceAtLeast(0L))
            }
            writableDatabase.insert(TABLE_EVENTS, null, values)
        } catch (e: Exception) {
            Log.e(TAG, "Failed to record stats event $eventType: ${e.message}")
        }
    }

    fun queryStats(sinceMillis: Long): Map<String, Any> {
        val events = ArrayList<StatsEventRecord>()

        try {
            val db = readableDatabase
            val selection = if (sinceMillis > 0L) "timestamp >= ?" else null
            val selectionArgs = if (sinceMillis > 0L) arrayOf(sinceMillis.toString()) else null

            db.query(
                TABLE_EVENTS,
                arrayOf("hour_of_day", "package_name", "app_name", "event_type", "duration_ms"),
                selection,
                selectionArgs,
                null,
                null,
                "timestamp ASC"
            ).use { cursor ->
                while (cursor.moveToNext()) {
                    events.add(
                        StatsEventRecord(
                            hourOfDay = cursor.getInt(0),
                            packageName = cursor.getString(1),
                            appName = cursor.getString(2),
                            eventType = cursor.getString(3),
                            durationMs = cursor.getLong(4)
                        )
                    )
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, "Failed to query stats: ${e.message}")
        }

        return aggregateStatsEvents(events)
    }

    fun clearAll() {
        try {
            writableDatabase.delete(TABLE_EVENTS, null, null)
        } catch (e: Exception) {
            Log.e(TAG, "Failed to clear stats: ${e.message}")
        }
    }

    internal data class StatsEventRecord(
        val hourOfDay: Int,
        val packageName: String,
        val appName: String,
        val eventType: String,
        val durationMs: Long = 0L
    )

    companion object {
        private const val TAG = "StatsDatabase"
        private const val DATABASE_NAME = "mindful_stats.db"
        private const val DATABASE_VERSION = 1
        private const val TABLE_EVENTS = "events"

        const val EVENT_PAUSE_AVOIDED = "PAUSE_AVOIDED"
        const val EVENT_PAUSE_CONTINUED = "PAUSE_CONTINUED"
        const val EVENT_SESSION_USAGE = "SESSION_USAGE"
        const val EVENT_LIMIT_RESPECTED = "LIMIT_RESPECTED"
        const val EVENT_LIMIT_EXTENDED = "LIMIT_EXTENDED"

        private val writeExecutor: ExecutorService = Executors.newSingleThreadExecutor()

        @Volatile
        private var instance: StatsDatabase? = null

        internal fun slotIndexForHour(hour: Int): Int {
            return when (hour) {
                in 6..11 -> 0
                in 12..17 -> 1
                in 18..23 -> 2
                else -> 3
            }
        }

        internal fun aggregateStatsEvents(events: Iterable<StatsEventRecord>): Map<String, Any> {
            var avoidedCount = 0
            var continuedCount = 0
            var mindfulPauseMs = 0L
            var appUsageMs = 0L
            var limitRespectedCount = 0
            var limitExtendedCount = 0

            val hourAttempts = IntArray(24)
            val slotAttempts = IntArray(4)
            val slotAvoided = IntArray(4)

            data class AppAccumulator(
                val packageName: String,
                var appName: String,
                var avoidedCount: Int = 0,
                var continuedCount: Int = 0,
                var mindfulPauseMs: Long = 0L,
                var usageMs: Long = 0L,
                var limitRespectedCount: Int = 0,
                var limitExtendedCount: Int = 0
            )

            val appMap = LinkedHashMap<String, AppAccumulator>()

            for (event in events) {
                val hour = event.hourOfDay.coerceIn(0, 23)
                val duration = event.durationMs.coerceAtLeast(0L)

                val acc = appMap.getOrPut(event.packageName) {
                    AppAccumulator(event.packageName, event.appName)
                }
                if (event.appName.isNotEmpty()) {
                    acc.appName = event.appName
                }

                val slotIndex = slotIndexForHour(hour)

                when (event.eventType) {
                    EVENT_PAUSE_AVOIDED -> {
                        avoidedCount++
                        mindfulPauseMs += duration
                        acc.avoidedCount++
                        acc.mindfulPauseMs += duration
                        hourAttempts[hour]++
                        slotAttempts[slotIndex]++
                        slotAvoided[slotIndex]++
                    }

                    EVENT_PAUSE_CONTINUED -> {
                        continuedCount++
                        mindfulPauseMs += duration
                        acc.continuedCount++
                        acc.mindfulPauseMs += duration
                        hourAttempts[hour]++
                        slotAttempts[slotIndex]++
                    }

                    EVENT_SESSION_USAGE -> {
                        appUsageMs += duration
                        acc.usageMs += duration
                    }

                    EVENT_LIMIT_RESPECTED -> {
                        limitRespectedCount++
                        acc.limitRespectedCount++
                    }

                    EVENT_LIMIT_EXTENDED -> {
                        limitExtendedCount++
                        acc.limitExtendedCount++
                    }
                }
            }

            var peakHour = -1
            var peakHourAttempts = 0
            for (h in 0 until 24) {
                if (hourAttempts[h] > peakHourAttempts) {
                    peakHourAttempts = hourAttempts[h]
                    peakHour = h
                }
            }

            val appsList = appMap.values
                .sortedWith(
                    compareByDescending<AppAccumulator> { it.avoidedCount + it.continuedCount }
                        .thenByDescending { it.usageMs }
                        .thenBy { it.appName.lowercase() }
                )
                .map { acc ->
                    mapOf(
                        "packageName" to acc.packageName,
                        "appName" to acc.appName,
                        "avoidedCount" to acc.avoidedCount,
                        "continuedCount" to acc.continuedCount,
                        "mindfulPauseMs" to acc.mindfulPauseMs,
                        "usageMs" to acc.usageMs,
                        "limitRespectedCount" to acc.limitRespectedCount,
                        "limitExtendedCount" to acc.limitExtendedCount
                    )
                }

            val slotKeys = arrayOf("morning", "afternoon", "evening", "night")
            val timeSlots = ArrayList<Map<String, Any>>(4)
            for (i in 0 until 4) {
                timeSlots.add(
                    mapOf(
                        "slot" to slotKeys[i],
                        "attempts" to slotAttempts[i],
                        "avoided" to slotAvoided[i]
                    )
                )
            }

            return mapOf(
                "avoidedCount" to avoidedCount,
                "continuedCount" to continuedCount,
                "mindfulPauseMs" to mindfulPauseMs,
                "appUsageMs" to appUsageMs,
                "limitRespectedCount" to limitRespectedCount,
                "limitExtendedCount" to limitExtendedCount,
                "peakHour" to peakHour,
                "peakHourAttempts" to peakHourAttempts,
                "timeSlots" to timeSlots,
                "apps" to appsList
            )
        }

        fun getInstance(context: Context): StatsDatabase {
            return instance ?: synchronized(this) {
                instance ?: StatsDatabase(context).also { instance = it }
            }
        }
    }
}
