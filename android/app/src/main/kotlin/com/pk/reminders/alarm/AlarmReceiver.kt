package com.pk.reminders.alarm

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log

/**
 * Receives the scheduled alarm. AlarmManager delivers a broadcast to the app
 * process at the set time, which is allowed to start the tone and post the
 * full-screen alarm notification even when the phone is locked or the app is
 * in the background. (An activity launched straight from the alarm is blocked
 * by Android's background-activity-start rules.)
 */
class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != AlarmScheduler.ACTION_FIRE) return
        val id = intent.getIntExtra(AlarmRinger.EXTRA_ID, 0)
        val title = intent.getStringExtra(AlarmRinger.EXTRA_TITLE) ?: "Reminder"
        Log.i("AlarmReceiver", "Alarm fired for reminder $id")
        // No tone: the Settings choice rings, not the reminder's copy.
        AlarmRinger.start(context, id, title, null)
    }
}
