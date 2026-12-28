package com.example.reminders.geofence

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.net.Uri
import android.os.Build
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.NotificationManagerCompat
import com.example.reminders.MainActivity

/**
 * Posts the arrival alarm natively, from the geofence broadcast, so the sound
 * and full-screen presentation do not wait for the Flutter engine to start
 * (Decision 8). The Dart side uses the same notification id and channel, so
 * its later post/cancel replaces this notification instead of doubling it.
 */
object AlarmNotifier {
    private const val TAG = "AlarmNotifier"
    const val CHANNEL_ID = "alarm_channel_v2"
    private const val CHANNEL_NAME = "Alarms & Reminders"

    private fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = context.getSystemService(NotificationManager::class.java) ?: return
        if (manager.getNotificationChannel(CHANNEL_ID) != null) return
        val soundUri = Uri.parse("android.resource://${context.packageName}/raw/daybreak")
        val channel = NotificationChannel(
            CHANNEL_ID,
            CHANNEL_NAME,
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Channel for location-based reminders and alarm triggers"
            setSound(
                soundUri,
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build(),
            )
            enableVibration(true)
            lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
        }
        manager.createNotificationChannel(channel)
    }

    fun show(context: Context, reminderId: Int, reminderTitle: String) {
        try {
            // Signal MainActivity to present over the lock screen for this
            // alarm only (checked in onCreate/onNewIntent before Dart runs).
            FlutterPrefs.writeLong(context, "alarm_lock_ui_pending", reminderId.toLong())
            ensureChannel(context)

            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
                putExtra("reminderId", reminderId)
            }
            var piFlags = PendingIntent.FLAG_UPDATE_CURRENT
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                piFlags = piFlags or PendingIntent.FLAG_IMMUTABLE
            }
            val contentIntent = PendingIntent.getActivity(
                context,
                reminderId,
                launchIntent,
                piFlags,
            )

            val notification = NotificationCompat.Builder(context, CHANNEL_ID)
                .setSmallIcon(context.applicationInfo.icon)
                .setContentTitle("Reminder: $reminderTitle")
                .setContentText("You\u2019re near your destination.")
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .setCategory(NotificationCompat.CATEGORY_ALARM)
                .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
                .setFullScreenIntent(contentIntent, true)
                .setContentIntent(contentIntent)
                .setAutoCancel(true)
                .build()

            NotificationManagerCompat.from(context).notify(reminderId, notification)
            Log.i(TAG, "Native alarm notification posted for reminder $reminderId")
        } catch (e: Exception) {
            // Presentation must never break the hand-off: the pending envelope
            // and the foreground-service start still carry the arrival.
            Log.e(TAG, "Failed to post native alarm notification", e)
        }
    }
}
