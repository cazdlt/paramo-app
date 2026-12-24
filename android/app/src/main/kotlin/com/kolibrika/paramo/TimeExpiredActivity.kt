package com.kolibrika.paramo

class TimeExpiredActivity : BasePauseActivity() {

    override fun resolveMessage(fallbackConfig: Lazy<MonitorConfig>): String {
        return intent.getStringExtra("message")?.takeIf { it.isNotBlank() }
            ?: fallbackConfig.value.timeExpiredMessage
    }

    override fun resolveContextLabel(): String {
        return if (!targetAppName.isNullOrBlank()) {
            getString(R.string.expired_session_on, targetAppName)
        } else {
            getString(R.string.expired_time_complete)
        }
    }

    override fun resolvePrimaryButtonText(): String = getString(R.string.expired_close_app)

    override fun resolveOptionsLabel(): String = getString(R.string.expired_add_more_time)

    override fun resolveOptionButtonText(minutes: Int): String =
        getString(R.string.time_option_extend_minutes, minutes)

    override fun resolveFinishedHaloLabel(): String = "0:00"

    override fun resolveFinishedHaloLabelSizeSp(): Float = 22f

    override fun resolveFinishedHintText(): String = getString(R.string.expired_choose_action)

    override fun onIntentionalDismiss() {
        AppMonitorService.getInstance()?.onTimeExpiredClosed(targetPackageName, targetAppName)
    }

    override fun onTimeLimitSelected(minutes: Int) {
        AppMonitorService.getInstance()?.onTimeLimitExtended(targetPackageName, targetAppName, minutes)
    }
}
