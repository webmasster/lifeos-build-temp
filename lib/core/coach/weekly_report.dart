import '../logic/dates.dart';
import 'coach_models.dart';

/// Aggregates a [WeeklyReport] from raw weekly counts.
/// Pure function: the caller (coach controller) counts from the
/// real database; this only packages the numbers and decides
/// whether the week is empty (honest empty state).
WeeklyReport buildWeeklyReport({
  required DateTime now,
  required int tasksCreated,
  required int tasksCompleted,
  required int tasksOverdueNow,
  required int habitCheckIns,
  required int habitsWithStreak,
  required Map<String, int> sessionsHeld,
  required int suggestionsAccepted,
  required int suggestionsDismissed,
  int quitSlipsLast7 = 0,
  int quitUrgesLast7 = 0,
  int quitMilestonesLast7 = 0,
}) {
  final today = dayEpoch(now);
  final weekStartEpoch = today - (jalaliWeekdayOf(now) - 1);
  return WeeklyReport(
    weekStart: dateFromDayEpoch(weekStartEpoch),
    weekEnd: dateFromDayEpoch(today),
    tasksCreated: tasksCreated,
    tasksCompleted: tasksCompleted,
    tasksOverdueNow: tasksOverdueNow,
    habitCheckIns: habitCheckIns,
    habitsWithStreak: habitsWithStreak,
    sessionsHeld: sessionsHeld,
    suggestionsAccepted: suggestionsAccepted,
    suggestionsDismissed: suggestionsDismissed,
    quitSlipsLast7: quitSlipsLast7,
    quitUrgesLast7: quitUrgesLast7,
    quitMilestonesLast7: quitMilestonesLast7,
  );
}

/// Jalali weekday: 1 = Saturday … 7 = Friday.
int jalaliWeekdayOf(DateTime date) {
  // Shamsi week starts Saturday; Dart weekday: 6 = Saturday.
  // Reimplemented here (no shamsi_date import) to keep this file
  // dependency-light: ((weekday + 1) % 7) + 1 maps
  // Sat(6)->1, Sun(7)->2, Mon(1)->3, Tue(2)->4, Wed(3)->5,
  // Thu(4)->6, Fri(5)->7.
  return ((date.weekday + 1) % 7) + 1;
}
