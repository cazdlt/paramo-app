package com.kolibrika.extra_mind_time

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

class TimeExpirationReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context?, intent: Intent?) {
        Log.d("TimeExpirationReceiver", "Expiration alarm fired")
        AppMonitorService.getInstance()?.onSessionExpired()
    }
}
