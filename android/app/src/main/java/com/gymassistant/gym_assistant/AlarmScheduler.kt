package com.gymassistant.gym_assistant

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import org.json.JSONArray
import org.json.JSONObject
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Date
import java.util.Locale

object AlarmScheduler {
    private const val PREFS = "gym_assistant_native_alarms"
    private const val KEY_ALARMS = "alarms_json"
    private const val KEY_PREFS = "alarm_prefs_json"
    private const val KEY_ACTIVE = "active_alarm_id"
    private const val KEY_PENDING_ACTION = "pending_native_alarm_action"

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun syncAlarms(context: Context, alarmsJson: String, prefsJson: String) {
        val p = prefs(context)
        p.edit().putString(KEY_ALARMS, alarmsJson).putString(KEY_PREFS, prefsJson).apply()
        val alarms = try { JSONArray(alarmsJson) } catch (_: Exception) { JSONArray() }
        val manager = context.getSystemService(AlarmManager::class.java)
        for (i in 0 until alarms.length()) {
            val item = alarms.optJSONObject(i) ?: continue
            cancelOne(context, manager, item.optString("id"))
        }
        for (i in 0 until alarms.length()) {
            val item = alarms.optJSONObject(i) ?: continue
            if (item.optBoolean("enabled", true)) scheduleNext(context, item)
        }
    }

    fun scheduleNext(context: Context, alarm: JSONObject) {
        val id = alarm.optString("id")
        if (id.isBlank() || !alarm.optBoolean("enabled", true)) return
        val time = alarm.optString("time", "07:00")
        val parts = time.split(":")
        if (parts.size != 2) return
        val hour = parts[0].toIntOrNull() ?: return
        val minute = parts[1].toIntOrNull() ?: return
        val repeats = alarm.optJSONArray("repeat") ?: JSONArray()
        val triggerAt = nextTrigger(hour, minute, repeats, alarm.optString("oneTimeDate")) ?: return
        val requestCode = id.hashCode()
        val intent = Intent(context, AlarmReceiver::class.java).apply {
            action = "com.gymassistant.gym_assistant.ALARM_FIRE"
            putExtra("alarm_id", id)
        }
        val pi = PendingIntent.getBroadcast(
            context, requestCode, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        val manager = context.getSystemService(AlarmManager::class.java)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && manager.canScheduleExactAlarms()) {
                manager.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            } else {
                manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
            }
        } catch (_: SecurityException) {
            manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, triggerAt, pi)
        }
    }

    private fun nextTrigger(hour: Int, minute: Int, repeats: JSONArray, oneTimeDate: String): Long? {
        val now = System.currentTimeMillis()
        if (repeats.length() == 0) {
            val cal = Calendar.getInstance()
            if (oneTimeDate.isNotBlank()) {
                try {
                    val parsed = SimpleDateFormat("yyyy-MM-dd", Locale.US).parse(oneTimeDate) ?: return null
                    val date = Calendar.getInstance().apply {
                        time = parsed
                        set(Calendar.HOUR_OF_DAY, hour)
                        set(Calendar.MINUTE, minute)
                        set(Calendar.SECOND, 0)
                        set(Calendar.MILLISECOND, 0)
                    }
                    return date.timeInMillis.takeIf { it > now + 1000 }
                } catch (_: Exception) { return null }
            }
            cal.set(Calendar.HOUR_OF_DAY, hour); cal.set(Calendar.MINUTE, minute)
            cal.set(Calendar.SECOND, 0); cal.set(Calendar.MILLISECOND, 0)
            if (cal.timeInMillis <= now) cal.add(Calendar.DAY_OF_YEAR, 1)
            return cal.timeInMillis
        }

        val allowed = (0 until repeats.length()).mapNotNull { repeats.optInt(it, -1).takeIf { day -> day in 0..6 } }.toSet()
        if (allowed.isEmpty()) return null
        for (offset in 0..7) {
            val cal = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, offset)
                set(Calendar.HOUR_OF_DAY, hour)
                set(Calendar.MINUTE, minute)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            val jsDay = cal.get(Calendar.DAY_OF_WEEK) - 1
            if (jsDay in allowed && cal.timeInMillis > now + 1000) return cal.timeInMillis
        }
        return null
    }

    private fun cancelOne(context: Context, manager: AlarmManager, id: String) {
        if (id.isBlank()) return
        val intent = Intent(context, AlarmReceiver::class.java).apply { action = "com.gymassistant.gym_assistant.ALARM_FIRE" }
        val pi = PendingIntent.getBroadcast(context, id.hashCode(), intent, PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE)
        if (pi != null) manager.cancel(pi)
    }

    fun findAlarm(context: Context, id: String): JSONObject? {
        val alarms = try { JSONArray(prefs(context).getString(KEY_ALARMS, "[]")) } catch (_: Exception) { JSONArray() }
        for (i in 0 until alarms.length()) {
            val item = alarms.optJSONObject(i) ?: continue
            if (item.optString("id") == id) return item
        }
        return null
    }

    fun allAlarms(context: Context): JSONArray = try { JSONArray(prefs(context).getString(KEY_ALARMS, "[]")) } catch (_: Exception) { JSONArray() }

    fun alarmSettings(context: Context): JSONObject = try { JSONObject(prefs(context).getString(KEY_PREFS, "{}")) } catch (_: Exception) { JSONObject() }

    fun replaceAlarms(context: Context, alarms: JSONArray) {
        prefs(context).edit().putString(KEY_ALARMS, alarms.toString()).apply()
    }

    fun setActiveAlarm(context: Context, id: String) { prefs(context).edit().putString(KEY_ACTIVE, id).apply() }
    fun activeAlarmId(context: Context): String = prefs(context).getString(KEY_ACTIVE, "") ?: ""

    fun setPendingAction(context: Context, value: JSONObject) {
        prefs(context).edit().putString(KEY_PENDING_ACTION, value.toString()).apply()
    }

    fun consumePendingAction(context: Context): String {
        val p = prefs(context)
        val value = p.getString(KEY_PENDING_ACTION, "") ?: ""
        p.edit().remove(KEY_PENDING_ACTION).apply()
        return value
    }

    fun markSkipped(context: Context, alarm: JSONObject) {
        val alarms = allAlarms(context)
        for (i in 0 until alarms.length()) {
            val item = alarms.optJSONObject(i) ?: continue
            if (item.optString("id") == alarm.optString("id")) {
                item.put("skipNext", false)
                item.put("skipDate", SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date()))
            }
        }
        replaceAlarms(context, alarms)
    }

    fun addSnooze(context: Context, source: JSONObject, minutes: Int): JSONObject {
        val now = Calendar.getInstance().apply { add(Calendar.MINUTE, minutes.coerceIn(1, 180)) }
        val copy = JSONObject(source.toString())
        val id = source.optString("id") + "_native_snooze_" + System.currentTimeMillis().toString(36)
        copy.put("id", id)
        copy.put("time", String.format(Locale.US, "%02d:%02d", now.get(Calendar.HOUR_OF_DAY), now.get(Calendar.MINUTE)))
        copy.put("repeat", JSONArray())
        copy.put("oneTimeDate", SimpleDateFormat("yyyy-MM-dd", Locale.US).format(now.time))
        copy.put("label", (source.optString("label", source.optString("purpose", "Alarm")) + " (Snoozed)").take(36))
        copy.put("enabled", true)
        copy.put("skipNext", false)
        val alarms = allAlarms(context)
        alarms.put(copy)
        replaceAlarms(context, alarms)
        scheduleNext(context, copy)
        return copy
    }

    fun rescheduleAll(context: Context) {
        val alarms = allAlarms(context)
        val manager = context.getSystemService(AlarmManager::class.java)
        for (i in 0 until alarms.length()) {
            val item = alarms.optJSONObject(i) ?: continue
            cancelOne(context, manager, item.optString("id"))
        }
        for (i in 0 until alarms.length()) {
            val item = alarms.optJSONObject(i) ?: continue
            if (item.optBoolean("enabled", true)) scheduleNext(context, item)
        }
    }
}
