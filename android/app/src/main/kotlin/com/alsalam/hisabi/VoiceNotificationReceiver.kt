package com.alsalam.hisabi

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/** Brings the notification back after a reboot, an update or a swipe. */
class VoiceNotificationReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            ACTION_REPOST -> VoiceNotification.show(context)
        }
    }

    companion object {
        const val ACTION_REPOST = "com.alsalam.hisabi.REPOST_VOICE_NOTIFICATION"
    }
}
