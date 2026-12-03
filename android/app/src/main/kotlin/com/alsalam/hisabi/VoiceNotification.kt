package com.alsalam.hisabi

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat

/**
 * The always-on notification with a microphone button that opens the
 * record-only screen, even when the phone is locked.
 */
object VoiceNotification {
    private const val CHANNEL_ID = "quick_voice"
    private const val NOTIFICATION_ID = 1001
    private const val PREFS = "hisabi_quick_voice"
    private const val KEY_ENABLED = "enabled"
    private const val KEY_LAST_TEXT = "last_text"
    private const val DEFAULT_TEXT = "اضغط الميكروفون لتسجيل دين أو دفعة"

    private fun prefs(context: Context) =
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun isEnabled(context: Context): Boolean =
        prefs(context).getBoolean(KEY_ENABLED, false)

    fun setEnabled(context: Context, enabled: Boolean) {
        prefs(context).edit().putBoolean(KEY_ENABLED, enabled).apply()
        if (enabled) show(context) else hide(context)
    }

    /** Shows "تم الحفظ: …" in the notification. */
    fun showSaved(context: Context, text: String) {
        prefs(context).edit().putString(KEY_LAST_TEXT, text).apply()
        if (isEnabled(context)) show(context)
    }

    fun hide(context: Context) {
        NotificationManagerCompat.from(context).cancel(NOTIFICATION_ID)
    }

    /** Posts (or refreshes) the notification if it is enabled. */
    fun show(context: Context) {
        if (!isEnabled(context)) return
        ensureChannel(context)
        val record = PendingIntent.getActivity(
            context,
            1,
            Intent(context, LockVoiceActivity::class.java)
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        // If the owner swipes it away, put it back (it is meant to stay).
        val repost = PendingIntent.getBroadcast(
            context,
            2,
            Intent(context, VoiceNotificationReceiver::class.java)
                .setAction(VoiceNotificationReceiver.ACTION_REPOST),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val text = prefs(context).getString(KEY_LAST_TEXT, null) ?: DEFAULT_TEXT
        val notification = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_mic)
            .setContentTitle("حسابي · تسجيل بالصوت")
            .setContentText(text)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            .setSilent(true)
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setContentIntent(record)
            .setDeleteIntent(repost)
            .addAction(R.drawable.ic_stat_mic, "تسجيل بالصوت", record)
            .build()
        try {
            NotificationManagerCompat.from(context).notify(NOTIFICATION_ID, notification)
        } catch (_: SecurityException) {
            // Notification permission not granted yet.
        }
    }

    private fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            CHANNEL_ID,
            "التسجيل السريع",
            NotificationManager.IMPORTANCE_DEFAULT,
        ).apply {
            description = "زر الميكروفون في الإشعار وعلى شاشة القفل"
            lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
            setSound(null, null)
            enableVibration(false)
            setShowBadge(false)
        }
        context.getSystemService(NotificationManager::class.java)
            .createNotificationChannel(channel)
    }
}
