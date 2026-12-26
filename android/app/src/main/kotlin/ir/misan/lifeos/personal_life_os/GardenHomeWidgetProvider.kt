package ir.misan.lifeos.personal_life_os

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import java.util.Calendar

/**
 * «باغ زنده» home-screen widget (Track A3): today's remaining
 * tasks, habits still thirsty (watering shortcut), and a focus
 * shortcut, in the garden palette (dark forest glass, cream/sage
 * text — see `res/layout/widget_garden_home.xml` and the
 * `widget_*` drawables).
 *
 * Data: reads ONLY the last summary Flutter published into the
 * `lifeos_home_widget` prefs file (see [HomeWidgetChannel]).
 * Nothing is computed from the database here. Freshness is
 * therefore last-known, and the layout says so («آخرین
 * به‌روزرسانی» + time). If the stored day is not today — the app
 * was not opened since midnight — counts are hidden («—»)
 * instead of presenting yesterday's numbers as today's; the
 * 30-minute `updatePeriodMillis` re-render picks the rollover up
 * on its own. There is deliberately no live timer in the widget.
 *
 * Taps: tasks card / header -> امروز, habits card -> باغ
 * (watering), focus button -> تمرکز page ready to start (never
 * auto-starts a session; see the Dart bridge doc). Each tap is a
 * PendingIntent to [MainActivity] carrying
 * [HomeWidgetContract.EXTRA_TARGET]; routing happens in Dart.
 *
 * minSdk is 24. APIs used: RemoteViews / PendingIntent
 * FLAG_IMMUTABLE (API 23+) — all safe without guards.
 */
class GardenHomeWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        for (id in appWidgetIds) {
            appWidgetManager.updateAppWidget(id, buildViews(context))
        }
    }

    private fun buildViews(context: Context): RemoteViews {
        val views = RemoteViews(context.packageName, R.layout.widget_garden_home)
        val prefs = context.getSharedPreferences(
            HomeWidgetContract.PREFS_NAME,
            Context.MODE_PRIVATE,
        )
        val hasData = prefs.getBoolean(HomeWidgetContract.KEY_HAS_DATA, false)
        val storedDay = prefs.getInt(HomeWidgetContract.KEY_DAY_EPOCH, -1)
        val isToday = hasData && storedDay == todayDayEpoch()

        if (isToday) {
            val tasks = prefs.getInt(
                HomeWidgetContract.KEY_TASKS_REMAINING,
                0,
            ).coerceAtLeast(0)
            val habitsRemaining = prefs.getInt(
                HomeWidgetContract.KEY_HABITS_REMAINING,
                0,
            ).coerceAtLeast(0)
            val habitsTotal = prefs.getInt(
                HomeWidgetContract.KEY_HABITS_TOTAL,
                0,
            ).coerceAtLeast(0)
            views.setTextViewText(R.id.widget_tasks_count, toFa(tasks))
            views.setTextViewText(
                R.id.widget_tasks_label,
                if (tasks == 0) "کار امروز تمومه" else "کار باقی‌ماندهٔ امروز",
            )
            views.setTextViewText(
                R.id.widget_habits_count,
                toFa(habitsRemaining),
            )
            views.setTextViewText(
                R.id.widget_habits_label,
                when {
                    habitsTotal == 0 -> "هنوز عادتی نداری"
                    habitsRemaining == 0 -> "همه سیرابن"
                    else -> "آبیاری عادت‌ها"
                },
            )
            val updatedAt = prefs.getLong(
                HomeWidgetContract.KEY_UPDATED_AT_MILLIS,
                0L,
            )
            views.setTextViewText(
                R.id.widget_updated,
                if (updatedAt > 0L) {
                    "آخرین به‌روزرسانی: ${formatTimeFa(updatedAt)}"
                } else {
                    ""
                },
            )
        } else {
            // No publish yet, or the stored summary is from a
            // previous day: show no counts rather than wrong ones.
            views.setTextViewText(R.id.widget_tasks_count, "—")
            views.setTextViewText(R.id.widget_tasks_label, "کارهای امروز")
            views.setTextViewText(R.id.widget_habits_count, "—")
            views.setTextViewText(R.id.widget_habits_label, "آبیاری عادت‌ها")
            views.setTextViewText(
                R.id.widget_updated,
                "برای دیدن باغت، اپ را باز کن",
            )
        }

        views.setOnClickPendingIntent(
            R.id.widget_header,
            targetPendingIntent(context, HomeWidgetContract.TARGET_TODAY, 101),
        )
        views.setOnClickPendingIntent(
            R.id.widget_tasks_card,
            targetPendingIntent(context, HomeWidgetContract.TARGET_TODAY, 102),
        )
        views.setOnClickPendingIntent(
            R.id.widget_habits_card,
            targetPendingIntent(context, HomeWidgetContract.TARGET_GARDEN, 103),
        )
        views.setOnClickPendingIntent(
            R.id.widget_focus_button,
            targetPendingIntent(context, HomeWidgetContract.TARGET_FOCUS, 104),
        )
        return views
    }

    /**
     * One PendingIntent per tap area. Extras do not participate in
     * PendingIntent identity, so each area gets its own request
     * code AND a distinct data URI; otherwise all four taps would
     * collapse into whichever target was created first.
     */
    private fun targetPendingIntent(
        context: Context,
        target: String,
        requestCode: Int,
    ): PendingIntent {
        val intent = Intent(context, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
            data = Uri.parse("lifeos://home-widget/$target")
            putExtra(HomeWidgetContract.EXTRA_TARGET, target)
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                Intent.FLAG_ACTIVITY_CLEAR_TOP or
                Intent.FLAG_ACTIVITY_SINGLE_TOP
        }
        return PendingIntent.getActivity(
            context,
            requestCode,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    companion object {
        /**
         * Local days since 1970-01-01, matching Dart's `dayEpoch`
         * (local calendar days, DST-safe): both sides derive it
         * from the local year/month/day, never from raw epoch
         * milliseconds divided by a day.
         */
        internal fun todayDayEpoch(now: Calendar = Calendar.getInstance()): Int {
            val day = Calendar.getInstance().apply {
                clear()
                set(
                    now.get(Calendar.YEAR),
                    now.get(Calendar.MONTH),
                    now.get(Calendar.DAY_OF_MONTH),
                )
            }
            val epoch = Calendar.getInstance().apply {
                clear()
                set(1970, Calendar.JANUARY, 1)
            }
            val millisPerDay = 24L * 60L * 60L * 1000L
            // Truncating division mirrors Dart's Duration.inDays
            // exactly. Agreement with the Dart side is what the
            // staleness check needs, even in zones whose UTC
            // offset changed since 1970.
            return ((day.timeInMillis - epoch.timeInMillis) / millisPerDay)
                .toInt()
        }

        /** Persian numerals (۰۱۲۳۴۵۶۷۸۹) for widget text. */
        internal fun toFa(value: Int): String = toFaText(value.toString())

        private fun toFaText(text: String): String {
            val digits = charArrayOf('۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹')
            return text.map { ch ->
                if (ch in '0'..'9') digits[ch - '0'] else ch
            }.joinToString("")
        }

        /** Local HH:mm with Persian numerals, e.g. «۱۴:۳۰». */
        internal fun formatTimeFa(millis: Long): String {
            val cal = Calendar.getInstance().apply { timeInMillis = millis }
            val hh = cal.get(Calendar.HOUR_OF_DAY).toString().padStart(2, '0')
            val mm = cal.get(Calendar.MINUTE).toString().padStart(2, '0')
            return toFaText("$hh:$mm")
        }
    }
}
