/// Spaced repetition for learning-path steps (Phase 4).
///
/// Simple, transparent interval schedule: when a step is completed
/// it becomes due for review after 1 day, then 3, 7, 14 and 30 days.
/// Each completed review advances one level (capped at the last
/// interval). All math is in day epochs (see core/logic/dates.dart),
/// so the functions are pure and unit-testable.
library;

/// Review intervals in days, by review level (0..4).
/// Level 5 means "graduated": the step stays on the 30-day interval.
const reviewIntervals = <int>[1, 3, 7, 14, 30];

/// Highest review level (index into [reviewIntervals]).
const maxReviewLevel = 4;

/// Day epoch on which a step completed on [completedDayEpoch] at
/// review [level] becomes due for review again.
int nextReviewDay(int completedDayEpoch, int level) {
  final clamped = level.clamp(0, maxReviewLevel);
  return completedDayEpoch + reviewIntervals[clamped];
}

/// Day epoch after a review done on [reviewDayEpoch] at [level]:
/// the interval for the *next* level applies.
int nextReviewDayAfterReview(int reviewDayEpoch, int level) {
  final nextLevel = (level + 1).clamp(0, maxReviewLevel);
  return reviewDayEpoch + reviewIntervals[nextLevel];
}

/// The review level after a completed review (capped at
/// [maxReviewLevel]).
int advanceReviewLevel(int level) =>
    (level + 1).clamp(0, maxReviewLevel);

/// True when a step whose next review is [nextReviewDayEpoch] is due
/// on [todayEpoch] (due today or overdue — never early).
bool isReviewDue(int? nextReviewDayEpoch, int todayEpoch) {
  if (nextReviewDayEpoch == null) return false;
  return nextReviewDayEpoch <= todayEpoch;
}

/// Consecutive days of learning activity ending today (or yesterday,
/// so a streak is not lost before today's first session).
/// [activityDays] are day epochs with any learning activity: a study
/// log, a completed step, or a completed review.
int learningStreakDays(Set<int> activityDays, DateTime now) {
  final today = _dayEpoch(now);
  var cursor = activityDays.contains(today) ? today : today - 1;
  var streak = 0;
  while (activityDays.contains(cursor)) {
    streak++;
    cursor--;
    if (streak > 365) break;
  }
  return streak;
}

int _dayEpoch(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  return day.difference(DateTime(1970, 1, 1)).inDays;
}
