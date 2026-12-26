// Pure Dart logic for the Focus (Pomodoro) module (sub-phase 6-الف).
//
// No Flutter imports, no Drift, no Riverpod — this file is importable by
// the repository layer and unit-testable with plain `dart test`.
//
// Spec: `research-pomodoro/REVIEW.md` §4.1 (cycle, controls, Flow mode,
// task linking) and §5 (defaults + allowed ranges).
//
// Honesty limits (REVIEW.md §0, §7 — non-negotiable):
// * The timer is a time-management tool, not therapy; no therapeutic
//   claims anywhere in the UI copy.
// * Background timing is best-effort: the wall clock is the source of
//   truth (start time + duration), never Dart ticks in the background.
//   On web there is no scheduled alarm at all — the tab must stay open.

import '../logic/dates.dart' show dateFromDayEpoch;

/// Local-midnight window for one [dayEpoch] day, as epoch
/// milliseconds: [startMs] is the local midnight that starts the day
/// (inclusive), [endMs] the local midnight that starts the next day
/// (exclusive).
///
/// "Today" stats MUST use this window, never `day * 86400000`:
/// that arithmetic is a UTC day window, so near midnight (and on
/// DST days everywhere) it counts sessions from the wrong local day
/// (B-02). The window is derived from [dateFromDayEpoch], which is
/// local-midnight based, so DST days keep their true length.
({int startMs, int endMs}) localDayWindowMs(int dayEpochValue) {
  final start = dateFromDayEpoch(dayEpochValue);
  final end = dateFromDayEpoch(dayEpochValue + 1);
  return (
    startMs: start.millisecondsSinceEpoch,
    endMs: end.millisecondsSinceEpoch,
  );
}

/// Timer phases. [idle] means no phase is running.
enum FocusPhase { idle, focus, shortBreak, longBreak, flowFocus, flowBreak }

/// Runtime status of the current phase.
enum FocusTimerStatus { idle, running, paused }

/// Focus timer mode: classic Pomodoro countdown, or Flow count-up.
enum FocusMode { pomodoro, flow }

/// Default intervals (REVIEW.md §5).
const int defaultFocusMinutes = 25;
const int defaultShortBreakMinutes = 5;
const int defaultLongBreakMinutes = 15;
const int defaultSessionsBeforeLong = 4;
const int defaultDailyGoalSessions = 4;

/// Allowed ranges (REVIEW.md §5). Clamped on save, never rejected.
const int minFocusMinutes = 5;
const int maxFocusMinutes = 90;
const int minShortBreakMinutes = 1;
const int maxShortBreakMinutes = 30;
const int minLongBreakMinutes = 5;
const int maxLongBreakMinutes = 60;
const int minSessionsBeforeLong = 2;
const int maxSessionsBeforeLong = 6;
const int minDailyGoalSessions = 1;
const int maxDailyGoalSessions = 12;

/// How many extra minutes one tap adds to the running phase.
const int addMinutesStep = 5;

/// Clamp helpers (one source of truth for the settings UI + repository).
int clampFocusMinutes(int value) => value.clamp(minFocusMinutes, maxFocusMinutes);
int clampShortBreakMinutes(int value) =>
    value.clamp(minShortBreakMinutes, maxShortBreakMinutes);
int clampLongBreakMinutes(int value) =>
    value.clamp(minLongBreakMinutes, maxLongBreakMinutes);
int clampSessionsBeforeLong(int value) =>
    value.clamp(minSessionsBeforeLong, maxSessionsBeforeLong);
int clampDailyGoalSessions(int value) =>
    value.clamp(minDailyGoalSessions, maxDailyGoalSessions);

/// Estimated pomodoros for a task (REVIEW.md §2.4): ceil of the
/// estimated minutes over one focus interval. A null estimate means
/// the coach default of 30 minutes. At least 1 — a task always takes
/// one session to start.
int estimatedPomodoros({
  required int? estimatedMinutes,
  required int focusMinutes,
}) {
  final minutes = estimatedMinutes ?? 30;
  final interval = focusMinutes <= 0 ? defaultFocusMinutes : focusMinutes;
  final estimate = (minutes / interval).ceil();
  return estimate < 1 ? 1 : estimate;
}

/// Which break follows a completed focus session: the long break
/// after every [sessionsBeforeLong] focus sessions in the cycle,
/// otherwise the short break.
FocusPhase nextPhaseAfterFocus({
  required int completedFocusInCycle,
  required int sessionsBeforeLong,
}) {
  if (completedFocusInCycle >= sessionsBeforeLong) {
    return FocusPhase.longBreak;
  }
  return FocusPhase.shortBreak;
}

/// Flow mode (Goodtime idea, REVIEW.md §2.9): every [focusMinutes]
/// of focus earns [shortBreakMinutes] of break budget.
/// 25 min focus at 25/5 -> 5; 50 -> 10; 24 -> 0.
int flowBreakBudgetMinutes({
  required int focusElapsedMinutes,
  required int focusMinutes,
  required int shortBreakMinutes,
}) {
  if (focusElapsedMinutes <= 0) return 0;
  final interval = focusMinutes <= 0 ? defaultFocusMinutes : focusMinutes;
  return (focusElapsedMinutes ~/ interval) * shortBreakMinutes;
}

/// Seconds left until [endsAt], never negative. The wall clock is
/// the source of truth — the caller passes DateTime.now().
int remainingSeconds({required DateTime endsAt, required DateTime now}) {
  final remaining = endsAt.difference(now).inSeconds;
  return remaining < 0 ? 0 : remaining;
}

/// Elapsed seconds since [startedAt], never negative.
int elapsedSeconds({required DateTime startedAt, required DateTime now}) {
  final elapsed = now.difference(startedAt).inSeconds;
  return elapsed < 0 ? 0 : elapsed;
}

/// Duration formatting: seconds -> 'mm:ss' (e.g. 90 -> '01:30',
/// 3600 -> '60:00'). Minutes are not capped at 59: a Flow session
/// can run past an hour and still reads '75:00'.
String formatTimerSeconds(int seconds) {
  final clamped = seconds < 0 ? 0 : seconds;
  final minutes = clamped ~/ 60;
  final remaining = clamped % 60;
  final mm = minutes.toString().padLeft(2, '0');
  final ss = remaining.toString().padLeft(2, '0');
  return '$mm:$ss';
}

/// Estimated finish time (Pomofocus idea, REVIEW.md §2.10): if the
/// user starts now, when do the [remainingSessions] focus sessions
/// end, counting one short break between sessions (the last session
/// needs no break after it)?
DateTime estimatedFinishTime({
  required DateTime now,
  required int remainingSessions,
  required int focusMinutes,
  required int shortBreakMinutes,
}) {
  if (remainingSessions <= 0) return now;
  final minutes = remainingSessions * focusMinutes +
      (remainingSessions - 1) * shortBreakMinutes;
  return now.add(Duration(minutes: minutes));
}
