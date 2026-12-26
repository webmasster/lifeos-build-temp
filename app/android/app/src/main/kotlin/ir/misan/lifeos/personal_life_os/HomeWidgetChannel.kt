package ir.misan.lifeos.personal_life_os

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * MethodChannel `ir.misan.lifeos/home_widget` (Track A3): the
 * native half of the Android home-screen widget. Dart side:
 * `lib/core/home_widget/home_widget_bridge.dart`.
 *
 *  - `updateSummary`: stores the Flutter-computed summary in the
 *    dedicated `lifeos_home_widget` SharedPreferences file and
 *    broadcasts APPWIDGET_UPDATE so every placed widget re-reads
 *    it. Returns whether the summary was accepted.
 *  - `getInitialTarget`: cold-start widget tap target from the
 *    launch intent. The extra is consumed (removed) so the same
 *    tap can never re-route on a later read.
 *  - `openTarget` (native -> Dart): warm-start widget tap,
 *    forwarded from [MainActivity.onNewIntent].
 *
 * Freshness: this channel only ever stores what Flutter last
 * published (app start / resume / data change). Nothing here
 * computes counts natively — the database is SQLCipher-encrypted
 * and Dart-owned — so the widget honestly shows last-known
 * counts plus their publish time, and hides them when the stored
 * day is no longer today (see [GardenHomeWidgetProvider]).
 *
 * minSdk is 24; every API used here (SharedPreferences,
 * AppWidgetManager, explicit broadcasts) predates it, so no SDK
 * guards are needed in this file.
 */
object HomeWidgetChannel {

    private const val CHANNEL_NAME = "ir.misan.lifeos/home_widget"

    /** Live channel for native -> Dart `openTarget` calls. Set on
     *  engine configure; the engine and activity share a lifetime,
     *  so holding it here does not outlive the UI. */
    private var channel: MethodChannel? = null

    fun register(activity: Activity, flutterEngine: FlutterEngine) {
        val methodChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            CHANNEL_NAME,
        )
        channel = methodChannel
        methodChannel.setMethodCallHandler { call, result ->
            when (call.method) {
                "updateSummary" -> result.success(
                    updateSummary(activity, call.arguments as? Map<*, *>),
                )
                "getInitialTarget" ->
                    result.success(consumeInitialTarget(activity))
                else -> result.notImplemented()
            }
        }
    }

    /**
     * Forwards a warm-start widget tap to Dart. Called from
     * [MainActivity.onNewIntent] on the main thread, which is
     * where MethodChannel calls must happen. Unknown targets are
     * dropped: the app simply comes to the foreground.
     */
    fun handleNewIntent(intent: Intent?) {
        val target = intent?.getStringExtra(HomeWidgetContract.EXTRA_TARGET)
            ?: return
        if (target !in HomeWidgetContract.TARGETS) return
        channel?.invokeMethod("openTarget", target)
    }

    private fun consumeInitialTarget(activity: Activity): String? {
        val intent = activity.intent ?: return null
        val target = intent.getStringExtra(HomeWidgetContract.EXTRA_TARGET)
            ?: return null
        // Consume before returning: activity.intent survives
        // configuration changes, and the tap must route once.
        intent.removeExtra(HomeWidgetContract.EXTRA_TARGET)
        return target.takeIf { it in HomeWidgetContract.TARGETS }
    }

    private fun updateSummary(context: Context, args: Map<*, *>?): Boolean {
        if (args == null) return false
        fun readInt(key: String): Int =
            (args[key] as? Number)?.toInt()?.coerceAtLeast(0) ?: 0
        fun readLong(key: String): Long =
            (args[key] as? Number)?.toLong() ?: 0L

        val habitsTotal = readInt(HomeWidgetContract.KEY_HABITS_TOTAL)
        var habitsRemaining = readInt(HomeWidgetContract.KEY_HABITS_REMAINING)
        if (habitsTotal > 0 && habitsRemaining > habitsTotal) {
            habitsRemaining = habitsTotal
        }

        val prefs = context.getSharedPreferences(
            HomeWidgetContract.PREFS_NAME,
            Context.MODE_PRIVATE,
        )
        // commit(), not apply(): the widget process may read the
        // file immediately after the broadcast below, and apply()
        // writes asynchronously. The payload is five numbers, so
        // the synchronous write is negligible.
        val stored = prefs.edit()
            .putBoolean(HomeWidgetContract.KEY_HAS_DATA, true)
            .putInt(
                HomeWidgetContract.KEY_TASKS_REMAINING,
                readInt(HomeWidgetContract.KEY_TASKS_REMAINING),
            )
            .putInt(HomeWidgetContract.KEY_HABITS_REMAINING, habitsRemaining)
            .putInt(HomeWidgetContract.KEY_HABITS_TOTAL, habitsTotal)
            .putLong(
                HomeWidgetContract.KEY_UPDATED_AT_MILLIS,
                readLong(HomeWidgetContract.KEY_UPDATED_AT_MILLIS),
            )
            .putInt(
                HomeWidgetContract.KEY_DAY_EPOCH,
                readInt(HomeWidgetContract.KEY_DAY_EPOCH),
            )
            .commit()
        if (!stored) return false

        requestWidgetUpdate(context)
        return true
    }

    /**
     * Broadcasts APPWIDGET_UPDATE for every placed widget. The
     * explicit component intent stays inside this app, so the
     * receiver can remain `exported=false` in the manifest.
     */
    private fun requestWidgetUpdate(context: Context) {
        val manager = AppWidgetManager.getInstance(context)
        val ids = manager.getAppWidgetIds(
            ComponentName(context, GardenHomeWidgetProvider::class.java),
        )
        if (ids.isEmpty()) return
        val intent = Intent(context, GardenHomeWidgetProvider::class.java)
            .setAction(AppWidgetManager.ACTION_APPWIDGET_UPDATE)
            .putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
        context.sendBroadcast(intent)
    }
}
