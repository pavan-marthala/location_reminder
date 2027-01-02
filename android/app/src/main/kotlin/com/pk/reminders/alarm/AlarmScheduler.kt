package com.pk.reminders.alarm

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build

/**
 * Schedules alarms at a wall-clock time with AlarmManager.setAlarmClock.
 *
 * Alarm-clock alarms fire through Doze and app freezing. The alarm targets
 * [AlarmReceiver] (a broadcast), not an activity: Android blocks activity
 * launches from the background, but a broadcast can start the ring and post
 * the full-screen alarm notification.
 */
object AlarmScheduler {
    /** Action carried by the scheduled alarm intent. */
    const val ACTION_FIRE = "com.pk.reminders.alarm.FIRE"

    private fun piFlags(): Int {
        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) flags = flags or PendingIntent.FLAG_IMMUTABLE
        return flags
    }

    private fun fireIntent(context: Context): Intent =
        Intent(context, AlarmReceiver::class.java).apply { action = ACTION_FIRE }

    fun schedule(context: Context, reminderId: Int, title: String, tone: String?, triggerAtMs: Long) {
        val alarmManager = context.getSystemService(AlarmManager::class.java)
        val intent = fireIntent(context).apply {
            putExtra(AlarmRinger.EXTRA_ID, reminderId)
            putExtra(AlarmRinger.EXTRA_TITLE, title)
            putExtra(AlarmRinger.EXTRA_TONE, tone)
        }
        val pi = PendingIntent.getBroadcast(context, reminderId, intent, piFlags())
        alarmManager.setAlarmClock(AlarmManager.AlarmClockInfo(triggerAtMs, pi), pi)
    }

    fun cancel(context: Context, reminderId: Int) {
        val alarmManager = context.getSystemService(AlarmManager::class.java)
        val existing = PendingIntent.getBroadcast(
            context,
            reminderId,
            fireIntent(context),
            piFlags() or PendingIntent.FLAG_NO_CREATE,
        )
        if (existing != null) {
            alarmManager.cancel(existing)
            existing.cancel()
        }
    }
}
