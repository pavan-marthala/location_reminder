package com.pk.reminders.alarm

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.VibrationEffect
import android.os.Vibrator
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import com.pk.reminders.MainActivity
import com.pk.reminders.geofence.FlutterPrefs
import java.io.File

/**
 * Rings an alarm: loops the tone with alarm audio attributes, vibrates, and
 * posts the alarm notification. Every alarm (scheduled, live, or geofence)
 * rings through here.
 *
 * The ring is owned by the app process, not by a foreground service. Starting a
 * foreground service during a cold start misses Android's 5-second deadline
 * (the main thread is busy starting Flutter), which crashes the app. The alarm
 * is started by MainActivity, which is in front, or by the monitor service
 * that already keeps the process alive.
 *
 * State lives in the Flutter shared-preferences file so Dart can read it:
 *  - `alarm_ringing_id`: reminder currently ringing (cleared when silenced)
 *  - `alarm_pending_id`: reminder whose alarm screen is still unhandled
 *  - `alarm_lock_ui_pending`: lets MainActivity show over the lock screen
 */
object AlarmRinger {
    private const val TAG = "AlarmRinger"
    const val ACTION_STOP = "com.pk.reminders.alarm.STOP"
    const val EXTRA_ID = "reminderId"
    const val EXTRA_TITLE = "title"
    const val EXTRA_TONE = "tone"

    const val KEY_RINGING = "alarm_ringing_id"
    const val KEY_PENDING = "alarm_pending_id"
    const val KEY_LOCK_UI = "alarm_lock_ui_pending"

    private const val CHANNEL_ID = "alarm_ring_v1"
    private const val CHANNEL_NAME = "Alarm ringing"
    private const val DEFAULT_RAW = "daybreak"
    private const val ASSET_PREFIX = "assets/"
    private const val AUTO_STOP_MS = 10L * 60L * 1000L

    private val handler = Handler(Looper.getMainLooper())
    private var player: MediaPlayer? = null
    private var ringingId = 0
    private var appContext: Context? = null
    private val autoStop = Runnable { appContext?.let { stop(it) } }

    /** Starts ringing [reminderId]. Calling again for the same reminder is a no-op. */
    fun start(context: Context, reminderId: Int, title: String, tonePath: String?) {
        val app = context.applicationContext
        appContext = app
        FlutterPrefs.writeLong(app, KEY_PENDING, reminderId.toLong())
        FlutterPrefs.writeLong(app, KEY_LOCK_UI, reminderId.toLong())

        postNotification(app, reminderId, title)

        if (player?.isPlaying == true && ringingId == reminderId) return
        ringingId = reminderId
        FlutterPrefs.writeLong(app, KEY_RINGING, reminderId.toLong())
        startTone(app, tonePath)
        startVibration(app)
        handler.removeCallbacks(autoStop)
        handler.postDelayed(autoStop, AUTO_STOP_MS)
    }

    /** Silences the ring and removes its notification. The alarm stays pending. */
    fun stop(context: Context) {
        handler.removeCallbacks(autoStop)
        releasePlayer()
        cancelVibration(context.applicationContext)
        if (ringingId != 0) {
            NotificationManagerCompat.from(context.applicationContext).cancel(ringingId)
        }
        ringingId = 0
        FlutterPrefs.remove(context.applicationContext, KEY_RINGING)
    }

    /** The user has dealt with the alarm screen (dismissed or snoozed). */
    fun acknowledge(context: Context) {
        stop(context)
        FlutterPrefs.remove(context.applicationContext, KEY_PENDING)
        FlutterPrefs.remove(context.applicationContext, KEY_LOCK_UI)
    }

    // --- Tone -------------------------------------------------------------

    private fun startTone(context: Context, tonePath: String?) {
        releasePlayer()
        val mp = MediaPlayer()
        try {
            mp.setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build(),
            )
            mp.isLooping = true
            setSource(context, mp, tonePath)
            mp.prepare()
            mp.start()
            player = mp
            Log.i(TAG, "Ringing reminder $ringingId")
        } catch (e: Exception) {
            Log.e(TAG, "Tone failed for '$tonePath', using default", e)
            mp.release()
            if (tonePath != null) startTone(context, null)
        }
    }

    /** Resolves the tone: a Flutter asset, a custom file, or the bundled default. */
    private fun setSource(context: Context, mp: MediaPlayer, tonePath: String?) {
        when {
            tonePath != null && tonePath.startsWith(ASSET_PREFIX) -> {
                // Flutter bundles assets under flutter_assets/. Copy once to a
                // cache file, because MediaPlayer cannot read compressed assets.
                val cached = File(context.cacheDir, tonePath.replace('/', '_'))
                if (!cached.exists()) {
                    context.assets.open("flutter_assets/$tonePath").use { input ->
                        cached.outputStream().use { input.copyTo(it) }
                    }
                }
                mp.setDataSource(cached.absolutePath)
            }
            tonePath != null && File(tonePath).exists() -> mp.setDataSource(tonePath)
            else -> mp.setDataSource(
                context,
                Uri.parse("android.resource://${context.packageName}/raw/$DEFAULT_RAW"),
            )
        }
    }

    private fun releasePlayer() {
        player?.let {
            try {
                if (it.isPlaying) it.stop()
            } catch (_: IllegalStateException) {
            }
            it.release()
        }
        player = null
    }

    // --- Vibration --------------------------------------------------------

    private fun startVibration(context: Context) {
        if (FlutterPrefs.readBool(context, "vibration_enabled") == false) return
        val vibrator = context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator ?: return
        val pattern = longArrayOf(0, 500, 1000)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator.vibrate(VibrationEffect.createWaveform(pattern, 0))
        } else {
            @Suppress("DEPRECATION")
            vibrator.vibrate(pattern, 0)
        }
    }

    private fun cancelVibration(context: Context) {
        (context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator)?.cancel()
    }

    // --- Notification -----------------------------------------------------

    private fun postNotification(context: Context, reminderId: Int, title: String) {
        ensureChannel(context)
        val openIntent = Intent(context, MainActivity::class.java).apply {
            action = AlarmScheduler.ACTION_FIRE
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra(EXTRA_ID, reminderId)
            putExtra(EXTRA_TITLE, title)
        }
        val openPi = PendingIntent.getActivity(context, reminderId, openIntent, piFlags())
        val stopIntent = Intent(context, MainActivity::class.java).apply {
            action = ACTION_STOP
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        val stopPi = PendingIntent.getActivity(context, reminderId, stopIntent, piFlags())

        val notification = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(context.applicationInfo.icon)
            .setContentTitle("Reminder: $title")
            .setContentText("You’re near your destination.")
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setContentIntent(openPi)
            .setFullScreenIntent(openPi, true)
            .addAction(0, "Stop", stopPi)
            .build()
        try {
            NotificationManagerCompat.from(context).notify(reminderId, notification)
        } catch (e: SecurityException) {
            Log.w(TAG, "Notification permission missing", e)
        }
    }

    private fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        // Sound and vibration come from the player, not the channel, so the
        // alarm never plays twice.
        val channel = NotificationChannel(CHANNEL_ID, CHANNEL_NAME, NotificationManager.IMPORTANCE_HIGH).apply {
            description = "Shown while a reminder alarm is ringing"
            setSound(null, AudioAttributes.Builder().build())
            enableVibration(false)
            lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
        }
        manager.createNotificationChannel(channel)
    }

    private fun piFlags(): Int {
        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) flags = flags or PendingIntent.FLAG_IMMUTABLE
        return flags
    }
}
