package com.kolibrika.paramo

import android.content.Intent
import android.os.Bundle
import android.util.Log

class DelayActivity : BasePauseActivity() {

    private var delayStartMillis: Long = 0L

    override fun onCreate(savedInstanceState: Bundle?) {
        delayStartMillis = System.currentTimeMillis()
        super.onCreate(savedInstanceState)
        AppMonitorService.getInstance()?.onDelayScreenPresented(targetPackageName)
    }

    override fun resolveMessage(fallbackConfig: Lazy<MonitorConfig>): String {
        return intent.getStringExtra("mindfulMessage")?.takeIf { it.isNotBlank() }
            ?: fallbackConfig.value.mindfulMessage
    }

    override fun resolveContextLabel(): String {
        return if (!targetAppName.isNullOrBlank()) {
            getString(R.string.delay_before_opening, targetAppName)
        } else {
            getString(R.string.delay_take_a_breath)
        }
    }

    override fun resolvePrimaryButtonText(): String = getString(R.string.delay_stay_mindful)

    override fun resolveOptionsLabel(): String = getString(R.string.delay_how_much_time)

    override fun resolveOptionButtonText(minutes: Int): String =
        getString(R.string.time_option_minutes, minutes)

    override fun resolveFinishedHaloLabel(): String = "0"

    override fun resolveFinishedHaloLabelSizeSp(): Float = 36f

    override fun resolveFinishedHintText(): String = getString(R.string.delay_choose_continue)

    override fun onIntentionalDismiss() {
        notifyDelayScreenFinished(isContinue = false)
    }

    override fun onTimeLimitSelected(minutes: Int) {
        Log.d("DelayActivity", "selectTimeLimit called: minutes=$minutes")
        notifyDelayScreenFinished(isContinue = true, timeLimitMinutes = minutes)
    }

    override fun onUnintentionalStop() {
        val service = AppMonitorService.getInstance()
        if (service != null) {
            service.onDelayScreenInterrupted()
        } else {
            val intent = Intent(AppMonitorService.ACTION_CLEAR_STUCK_STATE).setPackage(packageName)
            sendBroadcast(intent)
        }
    }

    private fun notifyDelayScreenFinished(isContinue: Boolean = false, timeLimitMinutes: Int = 0) {
        val pauseDurationMs = if (delayStartMillis > 0L) {
            (System.currentTimeMillis() - delayStartMillis).coerceIn(0L, 120_000L)
        } else {
            0L
        }

        val service = AppMonitorService.getInstance()
        if (service != null) {
            service.onDelayScreenFinished(
                packageName = targetPackageName,
                appName = targetAppName,
                timeLimitMinutes = timeLimitMinutes,
                isStayingMindful = !isContinue,
                pauseDurationMs = pauseDurationMs
            )
        } else {
            val intent = Intent(AppMonitorService.ACTION_CLEAR_STUCK_STATE).setPackage(packageName)
            sendBroadcast(intent)
        }
    }
}
