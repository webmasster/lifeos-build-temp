/// Day-level date helpers shared by tasks, habits and the calendar.
/// All "day" math uses local calendar days (midnight-to-midnight).
library;

/// Days since the Unix epoch, counted in local days.
/// Two DateTimes on the same local day have the same day epoch.
/// Computed from a fixed local reference date (not by dividing epoch
/// milliseconds) so daylight-saving days cannot shift the result.
int dayEpoch(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  return day.difference(DateTime(1970, 1, 1)).inDays;
}

/// Local midnight of the day [dayEpoch] refers to.
DateTime dateFromDayEpoch(int epoch) {
  return DateTime(1970, 1, 1).add(Duration(days: epoch));
}

/// Local midnight today.
DateTime startOfToday() {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day);
}

/// True when [a] and [b] fall on the same local day.
bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// True when [date] is today (local).
bool isToday(DateTime date) => isSameDay(date, DateTime.now());

/// True when [date] is strictly before today (local), ignoring time.
bool isBeforeToday(DateTime date) {
  return dayEpoch(date) < dayEpoch(DateTime.now());
}
