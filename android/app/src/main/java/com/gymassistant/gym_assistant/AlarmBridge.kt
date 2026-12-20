package com.gymassistant.gym_assistant

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import android.webkit.JavascriptInterface
import android.util.Base64
import java.io.File

class AlarmBridge(private val activity: MainActivity) {
    @JavascriptInterface
    fun syncAlarms(alarmsJson: String, prefsJson: String) {
        AlarmScheduler.syncAlarms(activity.applicationContext, alarmsJson, prefsJson)
    }

    @JavascriptInterface
    fun saveCustomAudio(key: String, originalName: String, base64Data: String): String {
        return try {
            val clean = key.replace(Regex("[^A-Za-z0-9_-]"), "_").take(72).ifBlank { "custom_alarm" }
            val ext = originalName.substringAfterLast('.', "m4a").lowercase().replace(Regex("[^a-z0-9]"), "").take(8).ifBlank { "m4a" }
            val bytes = Base64.decode(base64Data.substringAfter(","), Base64.DEFAULT)
            if (bytes.isEmpty() || bytes.size > 20 * 1024 * 1024) return ""
            val dir = File(activity.filesDir, "alarm-audio").apply { mkdirs() }
            val target = File(dir, "$clean.$ext")
            target.writeBytes(bytes)
            target.name
        } catch (_: Exception) {
            ""
        }
    }

    @JavascriptInterface
    fun requestExactAlarmPermission() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            try {
                val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM, Uri.parse("package:${activity.packageName}"))
                activity.runOnUiThread { activity.startActivity(intent) }
            } catch (_: Exception) { }
        }
    }

    @JavascriptInterface
    fun requestNotificationPermission() {
        if (Build.VERSION.SDK_INT >= 33) {
            activity.runOnUiThread {
                if (androidx.core.content.ContextCompat.checkSelfPermission(activity, android.Manifest.permission.POST_NOTIFICATIONS) == android.content.pm.PackageManager.PERMISSION_GRANTED) {
                    requestExactAlarmPermission()
                } else {
                    activity.requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 1001)
                }
            }
        } else {
            requestExactAlarmPermission()
        }
    }

    @JavascriptInterface
    fun ensureAlarmRinging(alarmId: String) {
        val alarm = AlarmScheduler.findAlarm(activity, alarmId) ?: return
        AlarmRingingService.start(activity, alarm)
    }

    @JavascriptInterface
    fun stopAlarmSound() {
        activity.stopService(Intent(activity, AlarmRingingService::class.java))
        AlarmScheduler.setActiveAlarm(activity, "")
    }

    @JavascriptInterface
    fun getActiveAlarmId(): String = AlarmScheduler.activeAlarmId(activity)

    @JavascriptInterface
    fun consumePendingAction(): String = AlarmScheduler.consumePendingAction(activity)

    @JavascriptInterface
    fun isNativeAndroid(): Boolean = true
}
