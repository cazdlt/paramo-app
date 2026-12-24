package com.kolibrika.paramo

import android.content.Context
import android.util.Log
import org.json.JSONArray
import org.json.JSONObject
import java.io.File

data class MonitorConfig(
    val selectedApps: Set<String> = emptySet(),
    val appNames: Map<String, String> = emptyMap(),
    val delaySeconds: Int = 5,
    val mindfulMessage: String = DEFAULT_MINDFUL_MESSAGE,
    val backgroundColor: Int = DEFAULT_BACKGROUND_COLOR,
    val timeLimitOptions: List<Int> = DEFAULT_TIME_LIMIT_OPTIONS,
    val timeExpiredMessage: String = DEFAULT_TIME_EXPIRED_MESSAGE,
    val isMonitoring: Boolean = false,
    val pauseTimerOnLeave: Boolean = false
) {
    companion object {
        private const val TAG = "MonitorConfig"
        private const val CONFIG_FILE_NAME = "monitor_config.json"
        private const val CONFIG_TMP_FILE_NAME = "monitor_config.json.tmp"
        private const val FLUTTER_PREFS_NAME = "FlutterSharedPreferences"

        const val DEFAULT_MINDFUL_MESSAGE =
            "Pause for a breath. Do you really want to open this?"
        const val DEFAULT_TIME_EXPIRED_MESSAGE =
            "Time's up. Want to wrap up or add a few more minutes?"
        const val DEFAULT_BACKGROUND_COLOR = 0xFF1E2E27.toInt()
        val DEFAULT_TIME_LIMIT_OPTIONS = listOf(2, 5, 10)

        fun toJsonString(config: MonitorConfig): String {
            val json = JSONObject().apply {
                put("selectedApps", JSONArray(config.selectedApps.toList()))
                put("appNames", JSONObject(config.appNames))
                put("delaySeconds", config.delaySeconds.coerceIn(1, 30))
                put("mindfulMessage", config.mindfulMessage)
                put("backgroundColor", config.backgroundColor)
                put("timeLimitOptions", JSONArray(config.timeLimitOptions))
                put("timeExpiredMessage", config.timeExpiredMessage)
                put("isMonitoring", config.isMonitoring)
                put("pauseTimerOnLeave", config.pauseTimerOnLeave)
            }
            return json.toString()
        }

        fun fromJsonString(
            jsonString: String,
            defaultMindfulMessage: String = DEFAULT_MINDFUL_MESSAGE,
            defaultTimeExpiredMessage: String = DEFAULT_TIME_EXPIRED_MESSAGE
        ): MonitorConfig {
            return fromJsonStringOrNull(
                jsonString = jsonString,
                defaultMindfulMessage = defaultMindfulMessage,
                defaultTimeExpiredMessage = defaultTimeExpiredMessage
            ) ?: MonitorConfig(
                mindfulMessage = defaultMindfulMessage,
                timeExpiredMessage = defaultTimeExpiredMessage
            )
        }

        fun fromJsonStringOrNull(
            jsonString: String,
            defaultMindfulMessage: String = DEFAULT_MINDFUL_MESSAGE,
            defaultTimeExpiredMessage: String = DEFAULT_TIME_EXPIRED_MESSAGE
        ): MonitorConfig? {
            if (jsonString.isBlank()) {
                return null
            }
            return try {
                val json = JSONObject(jsonString)

                val selectedApps = mutableSetOf<String>()
                val appsArray = json.optJSONArray("selectedApps")
                if (appsArray != null) {
                    for (i in 0 until appsArray.length()) {
                        val pkg = appsArray.optString(i, "")
                        if (pkg.isNotEmpty()) {
                            selectedApps.add(pkg)
                        }
                    }
                }

                val appNames = mutableMapOf<String, String>()
                val namesObj = json.optJSONObject("appNames")
                if (namesObj != null) {
                    val keys = namesObj.keys()
                    while (keys.hasNext()) {
                        val key = keys.next()
                        appNames[key] = namesObj.optString(key, "")
                    }
                }

                val timeLimitOptions = mutableListOf<Int>()
                val optionsArray = json.optJSONArray("timeLimitOptions")
                if (optionsArray != null) {
                    for (i in 0 until optionsArray.length()) {
                        timeLimitOptions.add(optionsArray.optInt(i, 5))
                    }
                }

                MonitorConfig(
                    selectedApps = selectedApps,
                    appNames = appNames,
                    delaySeconds = json.optInt("delaySeconds", 5).coerceIn(1, 30),
                    mindfulMessage = resolveMessage(
                        value = json.optString("mindfulMessage", ""),
                        defaultConstant = DEFAULT_MINDFUL_MESSAGE,
                        localizedDefault = defaultMindfulMessage
                    ),
                    backgroundColor = json.optInt("backgroundColor", DEFAULT_BACKGROUND_COLOR),
                    timeLimitOptions = if (timeLimitOptions.isNotEmpty()) {
                        timeLimitOptions
                    } else {
                        DEFAULT_TIME_LIMIT_OPTIONS
                    },
                    timeExpiredMessage = resolveMessage(
                        value = json.optString("timeExpiredMessage", ""),
                        defaultConstant = DEFAULT_TIME_EXPIRED_MESSAGE,
                        localizedDefault = defaultTimeExpiredMessage
                    ),
                    isMonitoring = json.optBoolean("isMonitoring", false),
                    pauseTimerOnLeave = json.optBoolean("pauseTimerOnLeave", false)
                )
            } catch (_: Exception) {
                null
            }
        }

        fun resolveMessage(
            value: String?,
            defaultConstant: String,
            localizedDefault: String
        ): String {
            return if (value.isNullOrBlank() || value == defaultConstant) {
                localizedDefault
            } else {
                value
            }
        }

        private fun normalizeMessageForStorage(
            value: String,
            defaultConstant: String,
            localizedDefault: String
        ): String {
            return if (value.isBlank() || value == defaultConstant || value == localizedDefault) {
                ""
            } else {
                value
            }
        }

        fun save(context: Context, config: MonitorConfig) {
            try {
                val localizedMindful = context.getString(R.string.default_mindful_message)
                val localizedExpired = context.getString(R.string.default_time_expired_message)
                val storageConfig = config.copy(
                    mindfulMessage = normalizeMessageForStorage(
                        config.mindfulMessage,
                        DEFAULT_MINDFUL_MESSAGE,
                        localizedMindful
                    ),
                    timeExpiredMessage = normalizeMessageForStorage(
                        config.timeExpiredMessage,
                        DEFAULT_TIME_EXPIRED_MESSAGE,
                        localizedExpired
                    )
                )
                val serialized = toJsonString(storageConfig)

                val tmpFile = File(context.filesDir, CONFIG_TMP_FILE_NAME)
                val targetFile = File(context.filesDir, CONFIG_FILE_NAME)
                tmpFile.writeText(serialized, Charsets.UTF_8)
                if (!tmpFile.renameTo(targetFile)) {
                    targetFile.writeText(serialized, Charsets.UTF_8)
                    tmpFile.delete()
                }
            } catch (e: Exception) {
                Log.e(TAG, "Failed to save monitor config: ${e.message}")
            }
        }

        fun load(context: Context): MonitorConfig {
            val file = File(context.filesDir, CONFIG_FILE_NAME)
            if (file.exists()) {
                try {
                    val content = file.readText(Charsets.UTF_8)
                    val parsed = fromJsonStringOrNull(
                        jsonString = content,
                        defaultMindfulMessage = context.getString(R.string.default_mindful_message),
                        defaultTimeExpiredMessage = context.getString(R.string.default_time_expired_message)
                    )
                    if (parsed != null) {
                        return parsed
                    }
                } catch (e: Exception) {
                    Log.e(TAG, "Failed to load monitor config JSON: ${e.message}")
                }
            }

            val migrated = fromFlutterPrefs(context)
            save(context, migrated)
            return migrated
        }

        fun fromFlutterPrefs(context: Context): MonitorConfig {
            return try {
                val prefs = context.getSharedPreferences(FLUTTER_PREFS_NAME, Context.MODE_PRIVATE)
                val selectedApps = parseStringArray(prefs.getString("flutter.selected_apps", null)).toSet()
                val appNames = parseStringMap(prefs.getString("flutter.app_names", null))
                val delaySeconds = prefs.getLong("flutter.delay_seconds", 5L).toInt().coerceIn(1, 30)
                val mindfulMessage = resolveMessage(
                    value = prefs.getString("flutter.mindful_message", null),
                    defaultConstant = DEFAULT_MINDFUL_MESSAGE,
                    localizedDefault = context.getString(R.string.default_mindful_message)
                )
                val backgroundColor = prefs.getLong(
                    "flutter.background_color",
                    DEFAULT_BACKGROUND_COLOR.toLong()
                ).toInt()
                val timeLimitOptions = parseIntArray(prefs.getString("flutter.time_limit_options", null))
                    .ifEmpty { DEFAULT_TIME_LIMIT_OPTIONS }
                val timeExpiredMessage = resolveMessage(
                    value = prefs.getString("flutter.time_expired_message", null),
                    defaultConstant = DEFAULT_TIME_EXPIRED_MESSAGE,
                    localizedDefault = context.getString(R.string.default_time_expired_message)
                )
                val isMonitoring = prefs.getBoolean("flutter.is_monitoring", false)
                val pauseTimerOnLeave = prefs.getBoolean("flutter.pause_timer_on_leave", false)

                MonitorConfig(
                    selectedApps = selectedApps,
                    appNames = appNames,
                    delaySeconds = delaySeconds,
                    mindfulMessage = mindfulMessage,
                    backgroundColor = backgroundColor,
                    timeLimitOptions = timeLimitOptions,
                    timeExpiredMessage = timeExpiredMessage,
                    isMonitoring = isMonitoring,
                    pauseTimerOnLeave = pauseTimerOnLeave
                )
            } catch (e: Exception) {
                Log.e(TAG, "Failed to read FlutterSharedPreferences: ${e.message}")
                MonitorConfig()
            }
        }

        private fun parseStringArray(json: String?): List<String> {
            if (json.isNullOrEmpty()) return emptyList()
            return try {
                val array = JSONArray(json)
                val result = ArrayList<String>(array.length())
                for (i in 0 until array.length()) {
                    val value = array.optString(i, "")
                    if (value.isNotEmpty()) {
                        result.add(value)
                    }
                }
                result
            } catch (e: Exception) {
                emptyList()
            }
        }

        private fun parseIntArray(json: String?): List<Int> {
            if (json.isNullOrEmpty()) return emptyList()
            return try {
                val array = JSONArray(json)
                val result = ArrayList<Int>(array.length())
                for (i in 0 until array.length()) {
                    result.add(array.optInt(i))
                }
                result
            } catch (e: Exception) {
                emptyList()
            }
        }

        private fun parseStringMap(json: String?): Map<String, String> {
            if (json.isNullOrEmpty()) return emptyMap()
            return try {
                val obj = JSONObject(json)
                val result = HashMap<String, String>(obj.length())
                val keys = obj.keys()
                while (keys.hasNext()) {
                    val key = keys.next()
                    result[key] = obj.optString(key, "")
                }
                result
            } catch (e: Exception) {
                emptyMap()
            }
        }
    }
}
