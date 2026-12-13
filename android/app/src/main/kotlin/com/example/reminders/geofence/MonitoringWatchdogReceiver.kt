package com.example.reminders.geofence

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log
import androidx.core.content.ContextCompat
import id.flutter.flutter_background_service.BackgroundService

/**
 * App-owned resurrection watchdog (Decision 8).
 *
 * The flutter_background_service plugin watchdog fires once, ~5 seconds after
 * service start, and returns START_NOT_STICKY, so a later memory kill is never
 * detected. This receiver instead re-arms itself on a minutes-scale cadence
 * while monitorable geofence specs exist: each firing tries to (re)start the
 * location foreground service and re-arms. It stops when no specs remain
 * (coordinator cleared them) or when AlarmManager denies scheduling.
 *
 * Fences themselves are owned by Play Services (NEVER_EXPIRE) and survive
 * process death, so the watchdog does not re-register them on every tick —
 * that would replay INITIAL_TRIGGER_ENTER. Re-registration stays with the
 * coordinator's fingerprint sync and the boot receiver.
 */
class MonitoringWatchdogReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        // Consume an expiry-aligned tick so rescheduling falls back to the
        // normal cadence instead of re-firing immediately forever.
        val nextAt = FlutterPrefs.readLong(context, "watchdog_next_at_ms")
        if (nextAt != null && nextAt <= System.currentTimeMillis()) {
            FlutterPrefs.remove(context, "watchdog_next_at_ms")
        }
        val specs = GeofenceManager.load(context)
        if (specs.isEmpty() && !keepAlive(context)) {
            Log.i(TAG, "No monitorable specs; watchdog stopping")
            return
        }
        Log.i(
            TAG,
            "Watchdog tick: ${specs.size} reminder(s) monitored" +
                " (snooze keep-alive=${keepAlive(context)}), respawning service",
        )
        try {
            ContextCompat.startForegroundService(
                context,
                Intent(context, BackgroundService::class.java),
            )
        } catch (e: Exception) {
            // Background FGS starts can be denied (Android 12+ / OEM). The next
            // tick retries; geofence detection is unaffected either way.
            Log.e(TAG, "Watchdog could not start monitor service", e)
            GeofenceManager.recordEvent(context, "Watchdog respawn failed: ${e.message}")
        }
        schedule(context)
    }

    companion object {
        private const val TAG = "MonitoringWatchdog"
        private const val REQUEST_CODE = 4211
        private const val INTERVAL_MS = 5 * 60 * 1000L

        /**
         * The coordinator sets this while a snooze is pending even when no
         * reminder is fence-monitorable. Without it the watchdog would disarm
         * during snooze-only periods and nothing would respawn the isolate to
         * fire the snooze timer after an OEM kill (the OS-scheduled snooze
         * notification alone proved unreliable on ColorOS).
         */
        fun keepAlive(context: Context): Boolean =
            FlutterPrefs.readBool(context, "watchdog_keep_alive") ?: false

        fun pendingIntent(context: Context): PendingIntent {
            val intent = Intent(context, MonitoringWatchdogReceiver::class.java)
            var flags = PendingIntent.FLAG_UPDATE_CURRENT
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                flags = flags or PendingIntent.FLAG_IMMUTABLE
            }
            return PendingIntent.getBroadcast(context, REQUEST_CODE, intent, flags)
        }

        /**
         * Arms (or, when no specs remain, cancels) the next watchdog tick.
         * Safe to call from every fence sync path; AlarmManager replaces the
         * pending alarm with FLAG_UPDATE_CURRENT.
         */
        fun schedule(context: Context) {
            val alarmManager = context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
                ?: return
            val pendingIntent = pendingIntent(context)
            if (GeofenceManager.load(context).isEmpty() && !keepAlive(context)) {
                alarmManager.cancel(pendingIntent)
                Log.i(TAG, "Watchdog disarmed (no specs)")
                return
            }
            val now = System.currentTimeMillis()
            var triggerAt = now + INTERVAL_MS
            // Align the next tick to the earliest pending snooze expiry when
            // one is imminent, so a snoozed alarm surfaces at its expiry
            // (plus any Doze window) instead of at the 5-minute cadence.
            val nextAt = FlutterPrefs.readLong(context, "watchdog_next_at_ms")
            if (keepAlive(context) && nextAt != null) {
                triggerAt = if (nextAt > now) minOf(triggerAt, nextAt) else now + 1000L
            }
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S &&
                    alarmManager.canScheduleExactAlarms()
                ) {
                    alarmManager.setExactAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        triggerAt,
                        pendingIntent,
                    )
                } else {
                    alarmManager.setAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        triggerAt,
                        pendingIntent,
                    )
                }
                Log.i(TAG, "Watchdog armed for +${INTERVAL_MS / 1000}s")
            } catch (e: SecurityException) {
                Log.e(TAG, "Watchdog scheduling denied", e)
            }
        }
    }
}
