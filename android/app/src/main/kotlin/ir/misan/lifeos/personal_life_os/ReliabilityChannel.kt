package ir.misan.lifeos.personal_life_os

import android.app.Activity
import android.app.AlarmManager
import android.app.NotificationManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * MethodChannel `ir.misan.lifeos/reliability` (Phase 1.6): the
 * native half of reminder reliability. Dart side:
 * `lib/core/notifications/reminder_reliability.dart`.
 *
 * Answers, with SDK guards so a future minSdk drop to 24/26 stays
 * safe (current minSdk is 31):
 *  - `getStatus`: SDK, manufacturer/brand/model, OEM ROM property
 *    hints, notifications enabled, `canScheduleExactAlarms()`
 *    (API 31+; true below, where the restriction does not exist),
 *    `canUseFullScreenIntent()` (API 34+; true below),
 *    `isIgnoringBatteryOptimizations()` (API 23+).
 *  - Settings deep links for each special access, each with a
 *    fallback to the app-details page, returning whether a screen
 *    was actually opened. The Dart UI shows manual steps when a
 *    call returns false instead of pretending it worked.
 *
 * Battery optimisation deliberately opens the system allow-list
 * screen (`ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS`) and NOT
 * the direct request prompt: that prompt needs the sensitive
 * `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS` permission, which this
 * app does not declare (store-policy risk, no need).
 *
 * NOT proven on a real device (no device in this VM): OEM
 * autostart component names vary by ROM version — every attempt
 * is try/catch with the app-details fallback, and the Dart page
 * always shows the manual steps next to the button.
 */
object ReliabilityChannel {

    private const val CHANNEL_NAME = "ir.misan.lifeos/reliability"

    fun register(activity: Activity, flutterEngine: FlutterEngine) {
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME,
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "getStatus" -> result.success(status(activity))
                "openExactAlarmSettings" ->
                    result.success(openExactAlarmSettings(activity))
                "openFullScreenIntentSettings" ->
                    result.success(openFullScreenIntentSettings(activity))
                "openBatteryOptimizationSettings" ->
                    result.success(openBatteryOptimizationSettings(activity))
                "openAutostartSettings" ->
                    result.success(openAutostartSettings(activity))
                "openNotificationSettings" ->
                    result.success(openNotificationSettings(activity))
                "openAppSettings" ->
                    result.success(openAppSettings(activity))
                else -> result.notImplemented()
            }
        }
    }

    private fun status(context: Context): Map<String, Any?> {
        val notificationManager =
            context.getSystemService(Context.NOTIFICATION_SERVICE)
                as? NotificationManager
        val alarmManager =
            context.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
        val powerManager =
            context.getSystemService(Context.POWER_SERVICE) as? PowerManager
        return mapOf(
            "sdkInt" to Build.VERSION.SDK_INT,
            "manufacturer" to (Build.MANUFACTURER ?: ""),
            "brand" to (Build.BRAND ?: ""),
            "model" to (Build.MODEL ?: ""),
            "properties" to mapOf(
                // MIUI and HyperOS both set this.
                "miuiVersion" to systemProperty("ro.miui.ui.version.name"),
                "emuiVersion" to systemProperty("ro.build.version.emui"),
                "oplusRomVersion" to
                    systemProperty("ro.build.version.oplusrom"),
            ),
            "notificationsEnabled" to
                (notificationManager?.areNotificationsEnabled() ?: false),
            // Exact-alarm special access exists from Android 12
            // (API 31); below that every app may schedule exactly.
            "canScheduleExact" to
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    alarmManager?.canScheduleExactAlarms() ?: false
                } else {
                    true
                },
            // Full-screen-intent special access exists from
            // Android 14 (API 34); below that the declared
            // permission is enough.
            "canUseFullScreenIntent" to
                if (Build.VERSION.SDK_INT >=
                    Build.VERSION_CODES.UPSIDE_DOWN_CAKE
                ) {
                    notificationManager?.canUseFullScreenIntent() ?: false
                } else {
                    true
                },
            // API 23+; guarded anyway for a future minSdk drop.
            "ignoringBatteryOptimizations" to
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    powerManager?.isIgnoringBatteryOptimizations(
                        context.packageName,
                    ) ?: false
                } else {
                    true
                },
        )
    }

    /**
     * Reads a system property via the hidden `SystemProperties`
     * API. Best-effort: any failure (hidden-API enforcement on
     * some ROMs) returns null and brand detection falls back to
     * manufacturer/brand on the Dart side.
     */
    private fun systemProperty(key: String): String? {
        return try {
            val clazz = Class.forName("android.os.SystemProperties")
            val get = clazz.getMethod(
                "get",
                String::class.java,
                String::class.java,
            )
            (get.invoke(null, key, "") as? String)?.takeIf { it.isNotEmpty() }
        } catch (_: Exception) {
            null
        }
    }

    private fun packageUri(context: Context): Uri =
        Uri.fromParts("package", context.packageName, null)

    /** Tries [intent]; on any failure falls back to app details. */
    private fun openWithFallback(activity: Activity, intent: Intent): Boolean {
        return try {
            activity.startActivity(intent)
            true
        } catch (_: Exception) {
            openAppSettings(activity)
        }
    }

    private fun openAppSettings(activity: Activity): Boolean {
        return try {
            activity.startActivity(
                Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
                    data = packageUri(activity)
                },
            )
            true
        } catch (_: Exception) {
            false
        }
    }

    private fun openExactAlarmSettings(activity: Activity): Boolean {
        // ACTION_REQUEST_SCHEDULE_EXACT_ALARM is API 31+. Below
        // that there is nothing to grant; app details is the
        // closest honest destination.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) {
            return openAppSettings(activity)
        }
        return openWithFallback(
            activity,
            Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                data = packageUri(activity)
            },
        )
    }

    private fun openFullScreenIntentSettings(activity: Activity): Boolean {
        // ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT is API 34+.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            return openNotificationSettings(activity)
        }
        return openWithFallback(
            activity,
            Intent(Settings.ACTION_MANAGE_APP_USE_FULL_SCREEN_INTENT).apply {
                data = packageUri(activity)
            },
        )
    }

    private fun openBatteryOptimizationSettings(activity: Activity): Boolean {
        return openWithFallback(
            activity,
            Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
        )
    }

    private fun openNotificationSettings(activity: Activity): Boolean {
        // ACTION_APP_NOTIFICATION_SETTINGS is API 26+.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) {
            return openAppSettings(activity)
        }
        return openWithFallback(
            activity,
            Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName)
            },
        )
    }

    /**
     * Best-known OEM autostart / background-management screens,
     * tried in order. Component names drift between ROM versions,
     * so a miss is expected sometimes — the app-details fallback
     * plus the manual steps on the Dart page cover that.
     */
    private fun openAutostartSettings(activity: Activity): Boolean {
        val candidates = autostartComponents()
        for ((pkg, cls) in candidates) {
            try {
                activity.startActivity(
                    Intent().apply {
                        component = ComponentName(pkg, cls)
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    },
                )
                return true
            } catch (_: Exception) {
                // Not this ROM's screen; try the next candidate.
            }
        }
        return openAppSettings(activity)
    }

    private fun autostartComponents(): List<Pair<String, String>> {
        val manufacturer = (Build.MANUFACTURER ?: "").lowercase()
        val brand = (Build.BRAND ?: "").lowercase()
        val isXiaomi = manufacturer in setOf("xiaomi", "redmi", "poco") ||
            brand in setOf("xiaomi", "redmi", "poco", "blackshark") ||
            systemProperty("ro.miui.ui.version.name") != null
        val isHuawei = manufacturer in setOf("huawei", "honor") ||
            brand in setOf("huawei", "honor") ||
            systemProperty("ro.build.version.emui") != null
        val isOppo = manufacturer in setOf("oppo", "realme", "oneplus") ||
            brand in setOf("oppo", "realme", "oneplus") ||
            systemProperty("ro.build.version.oplusrom") != null
        val isVivo = manufacturer in setOf("vivo", "iqoo") ||
            brand in setOf("vivo", "iqoo")
        val isSamsung = manufacturer == "samsung" || brand == "samsung"

        return when {
            isXiaomi -> listOf(
                "com.miui.securitycenter" to
                    "com.miui.permcenter.autostart.AutoStartManagementActivity",
            )
            isHuawei -> listOf(
                "com.huawei.systemmanager" to
                    "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity",
                "com.huawei.systemmanager" to
                    "com.huawei.systemmanager.appcontrol.activity.StartupAppControlActivity",
                "com.huawei.systemmanager" to
                    "com.huawei.systemmanager.optimize.process.ProtectActivity",
            )
            isOppo -> listOf(
                "com.coloros.safecenter" to
                    "com.coloros.safecenter.permission.startup.StartupAppListActivity",
                "com.oppo.safe" to
                    "com.oppo.safe.permission.startup.StartupAppListActivity",
                "com.coloros.safecenter" to
                    "com.coloros.safecenter.startupapp.StartupAppListActivity",
            )
            isVivo -> listOf(
                "com.vivo.permissionmanager" to
                    "com.vivo.permissionmanager.activity.BgStartUpManagerActivity",
                "com.iqoo.secure" to
                    "com.iqoo.secure.ui.phoneoptimize.AddWhiteListActivity",
                "com.vivo.permissionmanager" to
                    "com.vivo.permissionmanager.activity.PurviewTabActivity",
            )
            isSamsung -> listOf(
                // Samsung has no autostart toggle; Device care's
                // battery screen is where sleeping-apps live.
                "com.samsung.android.lool" to
                    "com.samsung.android.sm.ui.battery.BatteryActivity",
                "com.samsung.android.sm" to
                    "com.samsung.android.sm.ui.battery.BatteryActivity",
            )
            else -> emptyList()
        }
    }
}
