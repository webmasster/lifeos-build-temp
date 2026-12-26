import 'package:shamsi_date/shamsi_date.dart';

import 'dates.dart';

/// Streak = number of consecutive days with a check-in, counting back
/// from today. A streak is NOT broken in the morning before today's
/// check-in: if today is not checked yet, counting starts from
/// yesterday. [checkedDays] holds day epochs (see dates.dart).
int currentStreak(Set<int> checkedDays, {DateTime? now}) {
  final today = dayEpoch(now ?? DateTime.now());
  var cursor = checkedDays.contains(today) ? today : today - 1;
  var streak = 0;
  while (checkedDays.contains(cursor)) {
    streak++;
    cursor--;
  }
  return streak;
}

/// Completions in the current Jalali week (Saturday to Friday).
/// [weekStart] is the day epoch of the Saturday that starts this week.
int jalaliWeekStartEpoch({DateTime? now}) {
  final today = now ?? DateTime.now();
  final jalali = Jalali.fromDateTime(today);
  // Jalali weekDay: 1 = Saturday … 7 = Friday.
  return dayEpoch(today) - (jalali.weekDay - 1);
}

/// Completions in the current Jalali week, from [checkedDays].
int completionsThisWeek(Set<int> checkedDays, {DateTime? now}) {
  final start = jalaliWeekStartEpoch(now: now);
  final today = dayEpoch(now ?? DateTime.now());
  var count = 0;
  for (var d = start; d <= today; d++) {
    if (checkedDays.contains(d)) count++;
  }
  return count;
}

/// Weekly progress as a 0.0–1.0 fraction of [targetPerWeek].
/// A target of 0 or less means "every day" (target = 7).
double weeklyProgress({
  required Set<int> checkedDays,
  required int targetPerWeek,
  DateTime? now,
}) {
  final target = targetPerWeek <= 0 ? 7 : targetPerWeek;
  final done = completionsThisWeek(checkedDays, now: now);
  if (done >= target) return 1.0;
  return done / target;
}
