package com.gymassistant.gym_assistant

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import org.json.JSONObject

class AlarmActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        val action = intent?.getStringExtra("alarm_action") ?: return
        val id = intent.getStringExtra("alarm_id") ?: ""
        val alarm = AlarmScheduler.findAlarm(context, id)
        var snoozed: JSONObject? = null

        if (action == "SNOOZE" && alarm != null) {
            snoozed = AlarmScheduler.addSnooze(context, alarm, alarm.optInt("snooze", 5).coerceAtLeast(1))
        }

        context.stopService(Intent(context, AlarmRingingService::class.java))
        AlarmScheduler.setActiveAlarm(context, "")

        val payload = JSONObject().apply {
            put("id", id)
            put("action", action)
            if (snoozed != null) put("snoozeAlarm", snoozed)
        }
        if (MainActivity.isActive()) {
            MainActivity.sendAlarmAction(payload.toString())
        } else {
            AlarmScheduler.setPendingAction(context, payload)
        }
    }
}
