package com.pk.reminders

import android.app.AlarmManager
import android.app.KeyguardManager
import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.PowerManager
import android.provider.Settings
import android.view.WindowManager
import com.pk.reminders.alarm.AlarmRinger
import com.pk.reminders.alarm.AlarmScheduler
import com.pk.reminders.geofence.FlutterPrefs
import com.pk.reminders.geofence.GeofenceManager
import com.pk.reminders.geofence.GeofenceSpec
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.pk.reminders/background_protection"
    private val GEOFENCE_CHANNEL = "com.pk.reminders/geofence"
    private val ALARM_CHANNEL = "com.pk.reminders/alarm"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleAlarmFire(intent)
        // Lock-screen presentation is alarm-only: the native alarm poster
        // writes a pending signal before launching us via full-screen intent.
        // Normal launches while locked must require unlock.
        if (hasPendingAlarmSignal()) {
            applyAlarmLockScreenFlags()
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        handleAlarmFire(intent)
        if (hasPendingAlarmSignal()) {
            applyAlarmLockScreenFlags()
        }
    }

    /**
     * The alarm fired: this activity was launched by the alarm-clock
     * PendingIntent. Start ringing here, while the activity is in front, so
     * the ring service is never started from a frozen background process.
     */
    private fun handleAlarmFire(intent: Intent?) {
        when (intent?.action) {
            AlarmScheduler.ACTION_FIRE -> {
                val id = intent.getIntExtra(AlarmRinger.EXTRA_ID, 0)
                val title = intent.getStringExtra(AlarmRinger.EXTRA_TITLE) ?: "Reminder"
                val tone = intent.getStringExtra(AlarmRinger.EXTRA_TONE)
                // Handle each launch once, even if the activity is recreated.
                intent.action = null
                AlarmRinger.start(this, id, title, tone)
            }
            AlarmRinger.ACTION_STOP -> {
                intent.action = null
                AlarmRinger.stop(this)
            }
        }
    }

    private fun hasPendingAlarmSignal(): Boolean {
        val pendingId = FlutterPrefs.readLong(this, "alarm_lock_ui_pending")
        return pendingId != null && pendingId > 0L
    }

    private fun applyAlarmLockScreenFlags() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
            val keyguardManager = getSystemService(Context.KEYGUARD_SERVICE) as KeyguardManager
            try {
                keyguardManager.requestDismissKeyguard(this, null)
            } catch (e: Exception) {
                // Best effort: show-when-locked still presents the alarm.
            }
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            )
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }

    private fun clearAlarmLockScreen() {
        FlutterPrefs.remove(this, "alarm_lock_ui_pending")
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(false)
            setTurnScreenOn(false)
        } else {
            @Suppress("DEPRECATION")
            window.clearFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON
            )
        }
        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ALARM_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleAlarm" -> {
                    val id = (call.argument<Number>("id"))?.toInt() ?: 0
                    val title = call.argument<String>("title") ?: "Reminder"
                    val tone = call.argument<String>("tone")
                    val triggerAtMs = (call.argument<Number>("triggerAtMs"))?.toLong() ?: 0L
                    AlarmScheduler.schedule(this, id, title, tone, triggerAtMs)
                    result.success(true)
                }
                "cancelAlarm" -> {
                    val id = (call.argument<Number>("id"))?.toInt() ?: 0
                    AlarmScheduler.cancel(this, id)
                    result.success(true)
                }
                "startRinging" -> {
                    val id = (call.argument<Number>("id"))?.toInt() ?: 0
                    val title = call.argument<String>("title") ?: "Reminder"
                    val tone = call.argument<String>("tone")
                    AlarmRinger.start(this, id, title, tone)
                    result.success(true)
                }
                "stopRinging" -> {
                    AlarmRinger.acknowledge(this)
                    clearAlarmLockScreen()
                    result.success(true)
                }
                "startPreview" -> {
                    AlarmRinger.preview(this, call.argument<String>("tone"))
                    result.success(true)
                }
                "previewVibration" -> {
                    AlarmRinger.previewVibration(this, call.argument<String>("pattern"))
                    result.success(true)
                }
                "pendingAlarmId" -> {
                    result.success(FlutterPrefs.readLong(this, AlarmRinger.KEY_PENDING) ?: 0L)
                }
                else -> result.notImplemented()
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "isIgnoringBatteryOptimizations" -> {
                    result.success(isIgnoringBatteryOptimizations())
                }
                "requestBatteryOptimizationExemption" -> {
                    result.success(requestBatteryOptimizationExemption())
                }
                "openBatteryOptimizationSettings" -> {
                    result.success(openBatteryOptimizationSettings())
                }
                "openApplicationDetails" -> {
                    result.success(openApplicationDetails())
                }
                "getDeviceInfo" -> {
                    result.success(getDeviceInfo())
                }
                "openOppoAutoLaunchSettings" -> {
                    result.success(openOppoAutoLaunchSettings())
                }
                "openOppoAppBatterySettings" -> {
                    result.success(openOppoAppBatterySettings())
                }
                "canScheduleExactAlarms" -> {
                    result.success(canScheduleExactAlarms())
                }
                "clearAlarmLockScreen" -> {
                    clearAlarmLockScreen()
                    result.success(true)
                }
                "openAppPermissionSettings" -> {
                    val permission = call.argument<String>("permission")
                    result.success(openAppPermissionSettings(permission))
                }
                "canUseFullScreenIntent" -> {
                    result.success(canUseFullScreenIntent())
                }
                "openFullScreenIntentSettings" -> {
                    result.success(openFullScreenIntentSettings())
                }
                "openExactAlarmSettings" -> {
                    result.success(openExactAlarmSettings())
                }
                else -> {
                    result.notImplemented()
                }
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, GEOFENCE_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "sync" -> {
                    val args = call.arguments as? Map<*, *>
                    val rawList = args?.get("geofences") as? List<*>
                    val specs = rawList?.mapNotNull { parseGeofenceSpec(it) } ?: emptyList()
                    GeofenceManager.register(this, specs) { error ->
                        runOnUiThread {
                            if (error == null) {
                                result.success(specs.size)
                            } else {
                                result.error("geofence_error", error, null)
                            }
                        }
                    }
                }
                "clear" -> {
                    GeofenceManager.clear(this)
                    result.success(true)
                }
                "status" -> {
                    result.success(GeofenceManager.status(this))
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }

    private fun parseGeofenceSpec(raw: Any?): GeofenceSpec? {
        val map = raw as? Map<*, *> ?: return null
        val id = (map["id"] as? Number)?.toInt() ?: return null
        val latitude = (map["latitude"] as? Number)?.toDouble() ?: return null
        val longitude = (map["longitude"] as? Number)?.toDouble() ?: return null
        val radius = (map["radiusMeters"] as? Number)?.toDouble() ?: 150.0
        val title = map["title"] as? String ?: "Reminder"
        return GeofenceSpec(
            id = id,
            title = title,
            latitude = latitude,
            longitude = longitude,
            radiusMeters = radius,
        )
    }

    /**
     * Opens this app's permission screen directly. Order matters:
     *  1. Per-permission deep link (MANAGE_APP_PERMISSION) — lands on the
     *     Location page itself, where "Allow all the time" lives. This is
     *     what the onboarding button needs; App Info is NOT sufficient.
     *  2. Permission list for this app.
     *  3. Generic App Info (last resort).
     * The generic APPLICATION_DETAILS_SETTINGS intent has no handler on
     * some ColorOS builds (observed on CPH2491: query resolves to no
     * activity), which previously made the onboarding button a no-op.
     */
    private fun openAppPermissionSettings(permission: String? = null): Boolean {
        val candidates = mutableListOf<Intent>()
        if (!permission.isNullOrBlank()) {
            // The permission controller (incl. the Google/Oplus build on
            // CPH2491) reads android.intent.extra.PERMISSION_NAME /
            // PERMISSION_GROUP_NAME. Location's group is the reliable key:
            // ACCESS_FINE/COARSE/BACKGROUND all live under it.
            val group = when (permission) {
                "android.permission.ACCESS_FINE_LOCATION",
                "android.permission.ACCESS_COARSE_LOCATION",
                "android.permission.ACCESS_BACKGROUND_LOCATION",
                -> "android.permission-group.LOCATION"
                else -> null
            }
            if (group != null) {
                candidates.add(
                    Intent("android.intent.action.MANAGE_APP_PERMISSION").apply {
                        putExtra(Intent.EXTRA_PACKAGE_NAME, packageName)
                        putExtra("android.intent.extra.PERMISSION_GROUP_NAME", group)
                        putExtra("android.intent.extra.PERMISSION_NAME", permission)
                    },
                )
            }
            candidates.add(
                Intent("android.intent.action.MANAGE_APP_PERMISSION").apply {
                    putExtra(Intent.EXTRA_PACKAGE_NAME, packageName)
                    putExtra("android.intent.extra.PERMISSION_NAME", permission)
                },
            )
            candidates.add(
                Intent("android.intent.action.MANAGE_APP_PERMISSION").apply {
                    putExtra("package_name", packageName)
                    putExtra("permission_name", permission)
                },
            )
        }
        candidates.addAll(
            listOf<Intent>(
                Intent("android.intent.action.MANAGE_APP_PERMISSIONS").apply {
                    putExtra(Intent.EXTRA_PACKAGE_NAME, packageName)
                },
                Intent("android.settings.action.MANAGE_APP_PERMISSIONS").apply {
                    data = Uri.parse("package:$packageName")
                },
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = Uri.parse("package:$packageName")
                },
            ),
        )
        for (intent in candidates) {
            try {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                return true
            } catch (_: ActivityNotFoundException) {
                // Try the next candidate.
            } catch (_: Exception) {
            }
        }
        return false
    }

    /**
     * Whether the app may use full-screen intents (Android 14+ special
     * access). Without it, alarm notifications post as ordinary heads-ups
     * instead of taking over the lock screen.
     */
    private fun canUseFullScreenIntent(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            val manager = getSystemService(Context.NOTIFICATION_SERVICE) as? android.app.NotificationManager
            return manager?.canUseFullScreenIntent() ?: true
        }
        return true
    }

    private fun openFullScreenIntentSettings(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            return try {
                val intent = Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT).apply {
                    data = Uri.parse("package:$packageName")
                }
                startActivity(intent)
                true
            } catch (e: Exception) {
                openAppPermissionSettings()
            }
        }
        return true
    }

    private fun canScheduleExactAlarms(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val alarmManager = getSystemService(Context.ALARM_SERVICE) as? AlarmManager
            return alarmManager?.canScheduleExactAlarms() ?: false
        }
        return true
    }

    private fun openExactAlarmSettings(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            return try {
                val intent = Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                    data = Uri.parse("package:$packageName")
                }
                startActivity(intent)
                true
            } catch (e: Exception) {
                openApplicationDetails()
            }
        }
        return true
    }

    private fun isIgnoringBatteryOptimizations(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val powerManager = getSystemService(Context.POWER_SERVICE) as? PowerManager
            return powerManager?.isIgnoringBatteryOptimizations(packageName) ?: false
        }
        return true
    }

    private fun requestBatteryOptimizationExemption(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            if (isIgnoringBatteryOptimizations()) return true
            return try {
                val intent = Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                    data = Uri.parse("package:$packageName")
                }
                startActivity(intent)
                true
            } catch (e: Exception) {
                openBatteryOptimizationSettings()
            }
        }
        return true
    }

    private fun openBatteryOptimizationSettings(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            return try {
                val intent = Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                startActivity(intent)
                true
            } catch (e: Exception) {
                openApplicationDetails()
            }
        }
        return openApplicationDetails()
    }

    private fun openApplicationDetails(): Boolean {
        return try {
            val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                data = Uri.parse("package:$packageName")
            }
            startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }

    private fun getDeviceInfo(): Map<String, Any> {
        val manufacturer = Build.MANUFACTURER ?: ""
        val brand = Build.BRAND ?: ""
        val model = Build.MODEL ?: ""
        val sdkInt = Build.VERSION.SDK_INT

        val isOppoOrColorOS = isOppoOrColorOS(manufacturer, brand)

        return mapOf(
            "manufacturer" to manufacturer,
            "brand" to brand,
            "model" to model,
            "sdkInt" to sdkInt,
            "isOppoOrColorOS" to isOppoOrColorOS
        )
    }

    private fun isOppoOrColorOS(manufacturer: String, brand: String): Boolean {
        val m = manufacturer.lowercase()
        val b = brand.lowercase()
        if (m.contains("oppo") || m.contains("realme") || m.contains("oneplus") ||
            b.contains("oppo") || b.contains("realme") || b.contains("oneplus")) {
            return true
        }
        // Check system properties safely if reflection allows, or fallback
        try {
            val systemProperties = Class.forName("android.os.SystemProperties")
            val getMethod = systemProperties.getMethod("get", String::class.java)
            val oppoVer = getMethod.invoke(null, "ro.build.version.opporom") as? String
            val colorVer = getMethod.invoke(null, "ro.build.version.coloros") as? String
            if (!oppoVer.isNullOrEmpty() || !colorVer.isNullOrEmpty()) {
                return true
            }
        } catch (_: Exception) {}
        return false
    }

    private fun openOppoAutoLaunchSettings(): Boolean {
        // Safe list of candidate intents for ColorOS / RealmeUI / OxygenOS auto-launch settings
        val intents = listOf(
            Intent().setComponent(ComponentName("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity")),
            Intent().setComponent(ComponentName("com.coloros.safecenter", "com.coloros.safecenter.startupapp.StartupAppListActivity")),
            Intent().setComponent(ComponentName("com.oppo.safe", "com.oppo.safe.permission.startup.StartupAppListActivity")),
            Intent().setComponent(ComponentName("com.coloros.oppoguardelf", "com.coloros.powermanager.fuelgauge.PowerUsageModelActivity")),
            Intent().setComponent(ComponentName("com.coloros.safecenter", "com.coloros.safecenter.permission.startup.StartupAppListActivity"))
        )

        for (intent in intents) {
            try {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                return true
            } catch (_: ActivityNotFoundException) {
            } catch (_: Exception) {
            }
        }
        // Safe fallback if specific OEM activity not found
        return openApplicationDetails()
    }

    private fun openOppoAppBatterySettings(): Boolean {
        val intents = listOf(
            Intent().setComponent(ComponentName("com.coloros.oppoguardelf", "com.coloros.powermanager.fuelgauge.PowerConsumptionFeatureActivity")),
            Intent().setComponent(ComponentName("com.coloros.safecenter", "com.coloros.safecenter.permission.floatpage.FloatPageManagerActivity"))
        )

        for (intent in intents) {
            try {
                intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                startActivity(intent)
                return true
            } catch (_: Exception) {}
        }
        return openApplicationDetails()
    }
}

