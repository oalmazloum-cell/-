package com.alsalam.hisabi

import android.app.Activity
import android.app.KeyguardManager
import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/** Dart ⇄ Android bridge for the quick-voice notification. */
object VoiceChannel {
    private const val NAME = "com.alsalam.hisabi/quick_voice"

    fun register(engine: FlutterEngine, activity: Activity) {
        val context = activity.applicationContext
        MethodChannel(engine.dartExecutor.binaryMessenger, NAME)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isEnabled" -> result.success(VoiceNotification.isEnabled(context))
                    "setEnabled" -> {
                        VoiceNotification.setEnabled(context, call.arguments as Boolean)
                        result.success(null)
                    }
                    "refresh" -> {
                        VoiceNotification.show(context)
                        result.success(null)
                    }
                    "showSaved" -> {
                        VoiceNotification.showSaved(context, call.arguments as String)
                        result.success(null)
                    }
                    "isDeviceLocked" -> {
                        val km = context.getSystemService(Context.KEYGUARD_SERVICE)
                            as KeyguardManager
                        result.success(km.isKeyguardLocked)
                    }
                    "close" -> {
                        activity.finish()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }
}
