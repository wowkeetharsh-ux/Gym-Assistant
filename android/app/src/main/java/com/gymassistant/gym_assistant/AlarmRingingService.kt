package com.gymassistant.gym_assistant

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.ToneGenerator
import android.net.Uri
import android.media.RingtoneManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.speech.tts.TextToSpeech
import androidx.core.app.NotificationCompat
import org.json.JSONObject
import java.io.File
import java.util.Locale

class AlarmRingingService : Service(), TextToSpeech.OnInitListener {
    private var mediaPlayer: MediaPlayer? = null
    private var toneGenerator: ToneGenerator? = null
    private var toneRunnable: Runnable? = null
    private var volumeRampRunnable: Runnable? = null
    private var tts: TextToSpeech? = null
    private var vibrator: Vibrator? = null
    private val handler = Handler(Looper.getMainLooper())
    private var activeAlarm: JSONObject? = null
    private var initializedTts = false
    private var autoStopRunnable: Runnable? = null

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        tts = TextToSpeech(applicationContext, this).apply {
            if (Build.VERSION.SDK_INT >= 21) {
                setAudioAttributes(AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                    .build())
            }
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            ACTION_STOP -> { stopRinging(); stopSelf(); return START_NOT_STICKY }
            ACTION_START -> {
                val id = intent.getStringExtra("alarm_id") ?: ""
                val alarm = AlarmScheduler.findAlarm(this, id)
                if (alarm != null) startRinging(alarm)
            }
        }
        return START_STICKY
    }

    private fun startRinging(alarm: JSONObject) {
        if (activeAlarm?.optString("id") == alarm.optString("id")) return
        stopRinging()
        activeAlarm = alarm
        AlarmScheduler.setActiveAlarm(this, alarm.optString("id"))
        startForeground(NOTIFICATION_ID, buildNotification(alarm))
        acquireVibration(alarm)
        playAlarmAudio(alarm)
        speakAlarm(alarm)

        val autoStopMinutes = alarm.optInt("autoStop", 3)
        if (autoStopMinutes > 0) {
            autoStopRunnable = Runnable {
                val id = activeAlarm?.optString("id") ?: ""
                if (id.isNotBlank()) {
                    val payload = JSONObject().put("id", id).put("action", "DISMISS")
                    if (MainActivity.isActive()) {
                        MainActivity.sendAlarmAction(payload.toString())
                    } else {
                        AlarmScheduler.setPendingAction(this, payload)
                    }
                }
                stopRinging(); stopSelf()
            }
            handler.postDelayed(autoStopRunnable!!, autoStopMinutes.coerceIn(1, 60) * 60_000L)
        }
    }

    private fun playAlarmAudio(alarm: JSONObject) {
        val global = AlarmScheduler.alarmSettings(this).optInt("globalVolume", 70).coerceIn(0, 100)
        val perAlarm = alarm.optInt("volume", 70).coerceIn(0, 100)
        val targetVolume = (global / 100f) * (perAlarm / 100f)
        if (targetVolume <= 0f) return

        val audioSettings = AlarmScheduler.alarmSettings(this)
        val allowInSilent = audioSettings.optBoolean("silentMode", true)
        val audioManager = getSystemService(AUDIO_SERVICE) as AudioManager
        if (!allowInSilent && audioManager.ringerMode == AudioManager.RINGER_MODE_SILENT) return

        val customName = alarm.optString("nativeAudioFile", "")
        val sourceUri = if (customName.isNotBlank()) {
            val audio = File(File(filesDir, "alarm-audio"), customName)
            if (audio.exists()) Uri.fromFile(audio) else null
        } else null

        if (sourceUri == null && alarm.optString("sound", "wakeup") == "digital") {
            startDigitalTone(targetVolume)
            return
        }

        val defaultUri = when (alarm.optString("sound", "wakeup")) {
            "gentle" -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            "workout" -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
            else -> RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
        }
        val uri = sourceUri ?: defaultUri ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE) ?: return
        try {
            mediaPlayer = MediaPlayer().apply {
                setAudioAttributes(AudioAttributes.Builder().setUsage(AudioAttributes.USAGE_ALARM).setContentType(AudioAttributes.CONTENT_TYPE_MUSIC).build())
                setDataSource(this@AlarmRingingService, uri)
                isLooping = true
                setOnPreparedListener { player ->
                    val useHeadphones = alarm.optBoolean("headphones", audioSettings.optBoolean("headphones", true))
                    if (!useHeadphones && Build.VERSION.SDK_INT >= 23) {
                        val speaker = audioManager.getDevices(AudioManager.GET_DEVICES_OUTPUTS)
                            .firstOrNull { it.type == android.media.AudioDeviceInfo.TYPE_BUILTIN_SPEAKER }
                        if (speaker != null) player.setPreferredDevice(speaker)
                    }
                    if (alarm.optBoolean("gradual", true)) {
                        player.setVolume(0.02f, 0.02f)
                    } else {
                        player.setVolume(targetVolume, targetVolume)
                    }
                    player.start()
                    if (alarm.optBoolean("gradual", true)) startVolumeRamp(targetVolume)
                }
                prepareAsync()
            }
        } catch (_: Exception) {
            mediaPlayer?.release()
            mediaPlayer = null
        }
    }

    private fun startDigitalTone(targetVolume: Float) {
        try {
            val percent = (targetVolume * 100f).toInt().coerceIn(1, 100)
            toneGenerator = ToneGenerator(AudioManager.STREAM_ALARM, percent)
            val pattern = intArrayOf(ToneGenerator.TONE_PROP_BEEP, ToneGenerator.TONE_PROP_ACK, ToneGenerator.TONE_PROP_BEEP)
            var index = 0
            toneRunnable = object : Runnable {
                override fun run() {
                    val generator = toneGenerator ?: return
                    generator.startTone(pattern[index % pattern.size], 240)
                    index++
                    handler.postDelayed(this, 1050)
                }
            }
            handler.post(toneRunnable!!)
        } catch (_: Exception) { }
    }

    private fun startVolumeRamp(target: Float) {
        val started = System.currentTimeMillis()
        volumeRampRunnable = object : Runnable {
            override fun run() {
                val player = mediaPlayer ?: return
                val progress = ((System.currentTimeMillis() - started) / 5500f).coerceIn(0f, 1f)
                val volume = (0.02f + (target - 0.02f) * progress).coerceIn(0f, 1f)
                try { player.setVolume(volume, volume) } catch (_: Exception) { return }
                if (progress < 1f) handler.postDelayed(this, 250)
            }
        }
        handler.post(volumeRampRunnable!!)
    }

    private fun speakAlarm(alarm: JSONObject) {
        val settings = AlarmScheduler.alarmSettings(this)
        val audioManager = getSystemService(AUDIO_SERVICE) as AudioManager
        if (!settings.optBoolean("silentMode", true) && audioManager.ringerMode == AudioManager.RINGER_MODE_SILENT) return
        if (tts == null) tts = TextToSpeech(applicationContext, this)
        val label = alarm.optString("label", alarm.optString("purpose", "Alarm"))
        val voice = alarm.optString("voice", "male")
        val message = when (label.lowercase(Locale.ROOT)) {
            "wake up" -> "Good morning. It is time to wake up."
            "workout" -> "It is time for your workout. Let's get moving."
            "meal" -> "It is time for your meal."
            "water" -> "Time to drink some water."
            "sleep" -> "It is time to prepare for sleep."
            else -> "Your Gym Assistant reminder. $label."
        }
        if (initializedTts) speak(message, voice)
    }

    override fun onInit(status: Int) {
        if (status == TextToSpeech.SUCCESS) {
            initializedTts = true
            val voice = activeAlarm?.optString("voice", "male") ?: "male"
            speakAlarm(activeAlarm ?: return)
            tts?.setSpeechRate(0.94f)
            tts?.setPitch(if (voice == "female") 1.08f else 0.88f)
        }
    }

    private fun speak(message: String, voice: String) {
        val engine = tts ?: return
        engine.language = Locale.getDefault()
        engine.setSpeechRate(0.94f)
        engine.setPitch(if (voice == "female") 1.08f else 0.88f)
        if (Build.VERSION.SDK_INT >= 21) {
            engine.speak(message, TextToSpeech.QUEUE_FLUSH, null, "gym-assistant-alarm")
        } else {
            @Suppress("DEPRECATION")
            engine.speak(message, TextToSpeech.QUEUE_FLUSH, null)
        }
    }

    private fun acquireVibration(alarm: JSONObject) {
        if (!alarm.optBoolean("vibration", true)) return
        vibrator = if (Build.VERSION.SDK_INT >= 31) {
            getSystemService(VibratorManager::class.java).defaultVibrator
        } else {
            @Suppress("DEPRECATION") getSystemService(VIBRATOR_SERVICE) as Vibrator
        }
        try {
            if (Build.VERSION.SDK_INT >= 26) {
                vibrator?.vibrate(VibrationEffect.createWaveform(longArrayOf(0, 650, 280, 650, 650), 0))
            } else {
                @Suppress("DEPRECATION") vibrator?.vibrate(longArrayOf(0, 650, 280, 650, 650), 0)
            }
        } catch (_: Exception) { }
    }

    private fun buildNotification(alarm: JSONObject): Notification {
        val id = alarm.optString("id")
        val label = alarm.optString("label", alarm.optString("purpose", "Alarm"))
        val openIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val fullScreen = PendingIntent.getActivity(this, 901, openIntent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
        val dismissIntent = actionPendingIntent(id, "DISMISS", 902)
        val snoozeIntent = actionPendingIntent(id, "SNOOZE", 903)
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(android.R.drawable.ic_lock_idle_alarm)
            .setContentTitle(label)
            .setContentText("Gym Assistant alarm is ringing")
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setFullScreenIntent(fullScreen, true)
            .addAction(android.R.drawable.ic_media_pause, "Snooze ${alarm.optInt("snooze", 5)}m", snoozeIntent)
            .addAction(android.R.drawable.ic_menu_close_clear_cancel, "Dismiss", dismissIntent)
            .build()
    }

    private fun actionPendingIntent(id: String, action: String, requestCode: Int): PendingIntent {
        val intent = Intent(this, AlarmActionReceiver::class.java).apply {
            putExtra("alarm_id", id)
            putExtra("alarm_action", action)
        }
        return PendingIntent.getBroadcast(this, requestCode, intent, PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE)
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= 26) {
            val channel = NotificationChannel(CHANNEL_ID, "Gym Assistant Alarms", NotificationManager.IMPORTANCE_HIGH).apply {
                description = "Workout, meal, water, wake-up and sleep alarms"
                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                setSound(null, null)
                enableVibration(true)
            }
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
    }

    private fun stopRinging() {
        autoStopRunnable?.let { handler.removeCallbacks(it) }
        autoStopRunnable = null
        toneRunnable?.let { handler.removeCallbacks(it) }
        toneRunnable = null
        volumeRampRunnable?.let { handler.removeCallbacks(it) }
        volumeRampRunnable = null
        try { mediaPlayer?.stop() } catch (_: Exception) { }
        try { mediaPlayer?.release() } catch (_: Exception) { }
        mediaPlayer = null
        try { toneGenerator?.stopTone() } catch (_: Exception) { }
        try { toneGenerator?.release() } catch (_: Exception) { }
        toneGenerator = null
        try { tts?.stop() } catch (_: Exception) { }
        try { vibrator?.cancel() } catch (_: Exception) { }
        AlarmScheduler.setActiveAlarm(this, "")
        try { getSystemService(NotificationManager::class.java).cancel(NOTIFICATION_ID) } catch (_: Exception) { }
    }

    override fun onDestroy() {
        stopRinging()
        tts?.shutdown(); tts = null
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        private const val CHANNEL_ID = "gym_assistant_alarm_channel"
        private const val NOTIFICATION_ID = 15351
        private const val ACTION_START = "com.gymassistant.gym_assistant.START_ALARM"
        private const val ACTION_STOP = "com.gymassistant.gym_assistant.STOP_ALARM"

        fun start(context: Context, alarm: JSONObject) {
            val intent = Intent(context, AlarmRingingService::class.java).apply {
                action = ACTION_START
                putExtra("alarm_id", alarm.optString("id"))
            }
            try {
                if (Build.VERSION.SDK_INT >= 26) context.startForegroundService(intent) else context.startService(intent)
            } catch (_: Exception) { }
        }
    }
}
