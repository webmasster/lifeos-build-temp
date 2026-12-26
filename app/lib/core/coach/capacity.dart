import '../l10n/app_locale.dart';
import '../l10n/strings_learning_coach.dart';
import 'coach_models.dart';
import 'coach_thresholds.dart';

/// Daily capacity, from the audit's formula:
///
///   capacity = (waking minutes − meals − commute) × (1 − buffer%)
///
/// Waking minutes come from the profile's wake/sleep times. Sleep
/// before wake (e.g. wake 07:00, sleep 23:00) is the normal case;
/// a sleep time earlier than wake is read as "after midnight".
int dailyCapacityMinutes({
  required String wakeTime,
  required String sleepTime,
  required CoachThresholds thresholds,
}) {
  final wake = _minutesOfDay(wakeTime);
  final sleepRaw = _minutesOfDay(sleepTime);
  // Invalid stored times (should not happen — the profile form
  // validates them) mean "unknown capacity": return 0 so the
  // overload rule stays silent instead of inventing a number.
  if (wake == null || sleepRaw == null) return 0;
  var sleep = sleepRaw;
  if (sleep <= wake) sleep += 24 * 60;
  final waking = sleep - wake;
  final usable = waking - thresholds.mealsMinutes - thresholds.commuteMinutes;
  if (usable <= 0) return 0;
  final capacity = usable * (100 - thresholds.overloadBufferPercent) ~/ 100;
  return capacity < 0 ? 0 : capacity;
}

/// Estimated load of today's open tasks, in minutes. A task with no
/// estimate counts as [CoachThresholds.defaultTaskMinutes].
int estimatedLoadMinutes(
  List<CoachTaskInput> todayTasks,
  CoachThresholds thresholds,
) {
  var total = 0;
  for (final task in todayTasks) {
    if (task.completed) continue;
    total += task.estimatedMinutes ?? thresholds.defaultTaskMinutes;
  }
  return total;
}

/// Parses 'HH:MM' into minutes since midnight, or null when the
/// value is not a valid time.
int? _minutesOfDay(String value) {
  final parts = value.split(':');
  if (parts.length != 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return null;
  if (h < 0 || h > 23 || m < 0 || m > 59) return null;
  return h * 60 + m;
}

/// Formats minutes as «X ساعت و Y دقیقه» / «X دقیقه» in the
/// language of [strings] (Persian by default, so existing callers
/// and tests keep their exact output).
String formatMinutesFa(
  int minutes, [
  AppStrings strings = const AppStrings(AppLanguage.fa),
]) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  String num(int n) => strings.digits(n.toString());

  if (h == 0) return strings.lcMinutesValue(num(m));
  if (m == 0) return strings.lcHoursValue(num(h));
  return strings.lcHoursMinutesValue(num(h), num(m));
}
