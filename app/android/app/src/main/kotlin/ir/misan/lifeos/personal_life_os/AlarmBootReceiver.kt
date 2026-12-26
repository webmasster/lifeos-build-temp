package ir.misan.lifeos.personal_life_os

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugins.GeneratedPluginRegistrant
import io.flutter.view.FlutterCallbackInformation
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Alarm re-schedule receiver (Phase 2 T-01c; Phase 1.6 widened it
 * beyond boot).
 *
 * The platform drops all scheduled notifications on reboot, and
 * flutter_local_notifications ships no receiver of its own. This
 * receiver restores alarms itself: it runs the Dart
 * `bootRescheduleAlarms` entrypoint in a headless FlutterEngine,
 * which re-schedules every reminder the local database still
 * marks 'scheduled' (plus future 'unsupported' ones) and re-arms
 * the focus alarm from the running session. The Dart work is
 * idempotent (stable notification ids), so every trigger below
 * runs the same full re-schedule:
 *
 *  - BOOT_COMPLETED / QUICKBOOT_POWERON — alarms are gone.
 *  - TIME_SET — wall clock jumped; re-anchor trigger instants.
 *  - TIMEZONE_CHANGED — re-resolve the local zone, then re-arm.
 *  - MY_PACKAGE_REPLACED — app updated; some OEMs drop alarms.
 *
 * All four are exempt from the Android 8+ implicit-broadcast
 * restrictions for manifest receivers (TIME_SET/TIMEZONE_CHANGED
 * are on the official exemption list; MY_PACKAGE_REPLACED is
 * delivered to the replaced app itself). LOCKED_BOOT_COMPLETED is
 * deliberately NOT handled: the database lives in
 * credential-encrypted storage and cannot be opened before the
 * user unlocks the phone; BOOT_COMPLETED covers the unlock case.
 *
 * The Dart callback handle is registered by main.dart on every
 * launch (SharedPreferences key `boot_reschedule_callback_handle`,
 * stored by the shared_preferences plugin under
 * `flutter.boot_reschedule_callback_handle` in
 * `FlutterSharedPreferences`). Until the user has launched the app
 * once with the new APK, the handle is absent and the receiver
 * does nothing — the startup re-sync in main.dart remains the
 * fallback. The triggering action + time are stamped into the
 * same preferences file (`flutter.last_alarm_reschedule_*`) so
 * the reliability page can show the last restore and its reason.
 *
 * TIME_SET and TIMEZONE_CHANGED often arrive together; a static
 * guard coalesces overlapping runs into at most one extra pass
 * instead of racing two headless engines on the same database.
 *
 * Best-effort by design: everything is try/catch, the work runs on
 * a background thread with `goAsync()`, and a failure can never
 * crash boot. The headless engine is given 8 seconds (the Dart
 * work is: open DB, re-schedule, exit) and then destroyed.
 *
 * NOT proven on a real device (no device in this VM): the receiver
 * wiring, the callback-handle round-trip, and the headless engine
 * start are all untested until the user reboots / changes the
 * clock with the new APK. Keep the action set in sync with
 * AndroidManifest.xml and `alarmRescheduleReasonFromAction` in
 * boot_reschedule.dart.
 */
class AlarmBootReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        if (action !in RESCHEDULE_ACTIONS) return
        stampReason(context, action)
        if (!RUNNING.compareAndSet(false, true)) {
            // A run is already in flight (e.g. TIME_SET right
            // before TIMEZONE_CHANGED): ask it for one more pass
            // so the final state wins, then return.
            RERUN_REQUESTED.set(true)
            return
        }
        val pending = goAsync()
        Thread {
            try {
                do {
                    RERUN_REQUESTED.set(false)
                    runHeadlessReschedule(context)
                } while (RERUN_REQUESTED.get())
            } catch (_: Exception) {
                // Best-effort only: a receiver must never crash.
            } finally {
                RUNNING.set(false)
                pending.finish()
            }
        }.start()
    }

    private fun stampReason(context: Context, action: String) {
        try {
            context.getSharedPreferences(
                "FlutterSharedPreferences",
                Context.MODE_PRIVATE,
            ).edit()
                .putString("flutter.last_alarm_reschedule_reason", action)
                .putLong(
                    "flutter.last_alarm_reschedule_at_ms",
                    System.currentTimeMillis(),
                )
                .apply()
        } catch (_: Exception) {
            // Diagnostics only; never block the re-schedule.
        }
    }

    private fun runHeadlessReschedule(context: Context) {
        var engine: FlutterEngine? = null
        try {
            val prefs = context.getSharedPreferences(
                "FlutterSharedPreferences",
                Context.MODE_PRIVATE,
            )
            val handle = prefs.getLong(
                "flutter.boot_reschedule_callback_handle",
                -1L,
            )
            if (handle == -1L) return
            val appContext = context.applicationContext
            engine = FlutterEngine(appContext)
            GeneratedPluginRegistrant.registerWith(engine)
            val info =
                FlutterCallbackInformation.lookupCallbackInformation(handle)
            val loader = FlutterInjector.instance().flutterLoader()
            engine.dartExecutor.executeDartCallback(
                DartExecutor.DartCallback(
                    appContext.assets,
                    loader.findAppBundlePath(),
                    info,
                ),
            )
            // Let the Dart callback run (open DB, re-schedule,
            // exit) before destroying the engine.
            Thread.sleep(8000)
        } catch (_: Exception) {
            // Best-effort only: a receiver must never crash boot.
        } finally {
            try {
                engine?.destroy()
            } catch (_: Exception) {
            }
        }
    }

    companion object {
        private val RUNNING = AtomicBoolean(false)
        private val RERUN_REQUESTED = AtomicBoolean(false)

        private val RESCHEDULE_ACTIONS = setOf(
            Intent.ACTION_BOOT_COMPLETED,
            // Some OEMs send a quick-boot variant instead of (or
            // in addition to) BOOT_COMPLETED.
            "android.intent.action.QUICKBOOT_POWERON",
            "com.htc.intent.action.QUICKBOOT_POWERON",
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
        )
    }
}
