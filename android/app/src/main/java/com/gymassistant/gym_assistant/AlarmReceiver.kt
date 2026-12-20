package com.gymassistant.gym_assistant

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import org.json.JSONArray
import org.json.JSONObject

class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val id = intent?.getStringExtra("alarm_id") ?: return
        val alarm = AlarmScheduler.findAlarm(context, id) ?: return
        if (!alarm.optBoolean("enabled", true)) return

        if (alarm.optBoolean("skipNext", false)) {
            AlarmScheduler.markSkipped(context, alarm)
            AlarmScheduler.scheduleNext(context, alarm)
            return
        }

        val repeats = alarm.optJSONArray("repeat") ?: JSONArray()
        if (repeats.length() > 0) {
            AlarmScheduler.scheduleNext(context, alarm)
        }
        AlarmScheduler.setActiveAlarm(context, id)
        AlarmRingingService.start(context, alarm)
        MainActivity.sendAlarmStarted(id)
    }
}
