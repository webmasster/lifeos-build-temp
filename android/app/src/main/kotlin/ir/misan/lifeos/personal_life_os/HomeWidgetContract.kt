package ir.misan.lifeos.personal_life_os

/**
 * Shared contract between the Flutter bridge
 * (`lib/core/home_widget/home_widget_bridge.dart`), the
 * MethodChannel handler ([HomeWidgetChannel]) and the widget
 * renderer ([GardenHomeWidgetProvider]). Keep the key names in
 * sync with `HomeWidgetSummary` on the Dart side.
 */
object HomeWidgetContract {

    /** Dedicated prefs file the widget reads; written only by
     *  [HomeWidgetChannel] from Flutter-published summaries. */
    const val PREFS_NAME = "lifeos_home_widget"

    const val KEY_HAS_DATA = "hasData"
    const val KEY_TASKS_REMAINING = "tasksRemaining"
    const val KEY_HABITS_REMAINING = "habitsRemaining"
    const val KEY_HABITS_TOTAL = "habitsTotal"
    const val KEY_UPDATED_AT_MILLIS = "updatedAtMillis"
    const val KEY_DAY_EPOCH = "dayEpoch"

    /** Launch-intent extra carrying the tap target. */
    const val EXTRA_TARGET = "ir.misan.lifeos.extra.HOME_WIDGET_TARGET"

    const val TARGET_TODAY = "today"
    const val TARGET_GARDEN = "garden"
    const val TARGET_FOCUS = "focus"

    val TARGETS = setOf(TARGET_TODAY, TARGET_GARDEN, TARGET_FOCUS)
}
