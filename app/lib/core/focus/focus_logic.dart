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

/// What a Pomodoro session is FOR. Pomodoro is a standalone
/// timer, not only a focus/study tool: the user picks the purpose
/// (study, work, exercise, reading, … or a free-text custom
/// label) and every session row carries it, so history and stats
/// can break down by purpose. Stored as the enum [name] in
/// `focus_sessions.purpose` / `focus_settings.default_purpose`
/// (schema v14); [custom] carries the user's own text in the
/// sibling `purpose_label` / `default_purpose_label` column.
/// [focus] is the general-purpose default every pre-v14 row
/// migrates to.
enum PomodoroPurpose {
  focus,
  study,
  work,
  exercise,
  reading,
  writing,
  language,
  music,
  meditation,
  custom,
}

/// Parses a stored purpose name; unknown/legacy/null values fall
/// back to [PomodoroPurpose.focus] (the pre-v14 behaviour) rather
/// than throwing on old or hand-edited rows.
PomodoroPurpose parsePomodoroPurpose(String? name) {
  for (final purpose in PomodoroPurpose.values) {
    if (purpose.name == name) return purpose;
  }
  return PomodoroPurpose.focus;
}

/// Normalises a custom purpose label: trimmed, empty becomes
/// null, and a label only survives on [PomodoroPurpose.custom]
/// (switching back to a named purpose clears the free text, so a
/// stale label can never masquerade as the session's purpose).
String? normalizePurposeLabel(PomodoroPurpose purpose, String? label) {
  if (purpose != PomodoroPurpose.custom) return null;
  final trimmed = label?.trim() ?? '';
  return trimmed.isEmpty ? null : trimmed;
}

/// Aggregated stats for one purpose (custom purposes aggregate
/// per distinct label). [sessions] counts finished focus/flow
/// sessions that produced real minutes (complete + partial);
/// [minutes] sums their real minutes; [rate] is the completion
/// rate over complete + partial + voided, like [completionRate].
class PomodoroPurposeStat {
  const PomodoroPurposeStat({
    required this.purpose,
    this.purposeLabel,
    required this.sessions,
    required this.minutes,
    required this.complete,
    required this.partial,
    required this.voided,
  });

  final PomodoroPurpose purpose;

  /// The user's free-text label; only set for
  /// [PomodoroPurpose.custom].
  final String? purposeLabel;
  final int sessions;
  final int minutes;
  final int complete;
  final int partial;
  final int voided;

  double get rate =>
      completionRate(complete: complete, partial: partial, voided: voided);
}

/// Pure per-purpose aggregation over finished focus/flow rows
/// (the repository feeds it real rows; break rows and
/// running/skipped rows are the caller's to exclude — skipped
/// rows passed in are ignored here too). Sorted by minutes
/// descending, then sessions descending, then purpose name, so
/// the breakdown order is stable.
List<PomodoroPurposeStat> aggregatePurposeStats(
  Iterable<
    ({String purpose, String? purposeLabel, String status, int? realMinutes})
  >
  rows,
) {
  final byKey =
      <
        String,
        ({
          PomodoroPurpose purpose,
          String? label,
          int complete,
          int partial,
          int voided,
          int minutes,
        })
      >{};
  for (final row in rows) {
    if (row.status != 'complete' &&
        row.status != 'partial' &&
        row.status != 'voided') {
      continue;
    }
    final purpose = parsePomodoroPurpose(row.purpose);
    final label = normalizePurposeLabel(purpose, row.purposeLabel);
    final key = '${purpose.name}\u0000${label ?? ''}';
    final current =
        byKey[key] ??
        (
          purpose: purpose,
          label: label,
          complete: 0,
          partial: 0,
          voided: 0,
          minutes: 0,
        );
    byKey[key] = (
      purpose: purpose,
      label: label,
      complete: current.complete + (row.status == 'complete' ? 1 : 0),
      partial: current.partial + (row.status == 'partial' ? 1 : 0),
      voided: current.voided + (row.status == 'voided' ? 1 : 0),
      minutes:
          current.minutes +
          (row.status == 'voided' ? 0 : (row.realMinutes ?? 0)),
    );
  }
  final stats = [
    for (final entry in byKey.values)
      PomodoroPurposeStat(
        purpose: entry.purpose,
        purposeLabel: entry.label,
        sessions: entry.complete + entry.partial,
        minutes: entry.minutes,
        complete: entry.complete,
        partial: entry.partial,
        voided: entry.voided,
      ),
  ];
  stats.sort((a, b) {
    final byMinutes = b.minutes.compareTo(a.minutes);
    if (byMinutes != 0) return byMinutes;
    final bySessions = b.sessions.compareTo(a.sessions);
    if (bySessions != 0) return bySessions;
    return a.purpose.name.compareTo(b.purpose.name);
  });
  return stats;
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

/// One-tap rhythms (classic Cirillo + the common deep-work
/// variant). Applying a preset only sets the three intervals;
/// every value stays individually adjustable afterwards.
class FocusPreset {
  const FocusPreset({
    required this.id,
    required this.focusMinutes,
    required this.shortBreakMinutes,
    required this.longBreakMinutes,
    required this.sessionsBeforeLong,
  });

  final String id;
  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int sessionsBeforeLong;
}

const List<FocusPreset> focusPresets = [
  FocusPreset(
    id: 'classic',
    focusMinutes: 25,
    shortBreakMinutes: 5,
    longBreakMinutes: 15,
    sessionsBeforeLong: 4,
  ),
  FocusPreset(
    id: 'deep',
    focusMinutes: 50,
    shortBreakMinutes: 10,
    longBreakMinutes: 30,
    sessionsBeforeLong: 4,
  ),
  FocusPreset(
    id: 'gentle',
    focusMinutes: 15,
    shortBreakMinutes: 3,
    longBreakMinutes: 10,
    sessionsBeforeLong: 4,
  ),
];

/// Dynamic rhythm per purpose (owner order 2026-12-25): the
/// classic Cirillo law — 25 focus → 5 break, ×4 → 15 long break —
/// is the exact default for focus/study/work/exercise/reading/
/// language/music/custom. Only meditation (gentle 15/3/10) and
/// writing (deep 50/10/30) adapt, because their work unit is
/// genuinely different; every interval stays user-adjustable
/// after the purpose is picked.
FocusPreset purposePreset(PomodoroPurpose purpose) => switch (purpose) {
  PomodoroPurpose.meditation => focusPresets[2],
  PomodoroPurpose.writing => focusPresets[1],
  _ => focusPresets[0],
};

/// The exact phase sequence of one full classic cycle: focus and
/// short break alternate, the long break closes the cycle after
/// [sessionsBeforeLong] focus sessions. This is the law the
/// auto-sequence engine follows; the UI cycle dots and the
/// next-phase preview render from the same sequence.
List<FocusPhase> pomodoroCycleSequence({required int sessionsBeforeLong}) {
  final sessions = clampSessionsBeforeLong(sessionsBeforeLong);
  return [
    for (var i = 1; i <= sessions; i++) ...[
      FocusPhase.focus,
      i == sessions ? FocusPhase.longBreak : FocusPhase.shortBreak,
    ],
  ];
}

/// The phase that follows [current] in the law sequence, given
/// how many focus sessions this cycle has completed. After the
/// long break the cycle restarts at focus.
FocusPhase nextPhaseInCycle({
  required FocusPhase current,
  required int completedFocusInCycle,
  required int sessionsBeforeLong,
}) => switch (current) {
  FocusPhase.focus => nextPhaseAfterFocus(
    completedFocusInCycle: completedFocusInCycle + 1,
    sessionsBeforeLong: sessionsBeforeLong,
  ),
  FocusPhase.shortBreak ||
  FocusPhase.longBreak ||
  FocusPhase.flowBreak => FocusPhase.focus,
  _ => FocusPhase.focus,
};

/// Seconds past the deadline (overtime), 0 while still inside
/// the phase. Deadline-based: computed from the stored [endsAt]
/// wall clock, so background/kill time counts honestly and the
/// timer never drifts with tick scheduling.
int overtimeSeconds({required DateTime endsAt, required DateTime now}) {
  final over = now.difference(endsAt).inSeconds;
  return over < 0 ? 0 : over;
}

/// The preset matching [settings] intervals exactly, or null when
/// the user has a custom rhythm.
FocusPreset? matchingPreset({
  required int focusMinutes,
  required int shortBreakMinutes,
  required int longBreakMinutes,
  required int sessionsBeforeLong,
}) {
  for (final preset in focusPresets) {
    if (preset.focusMinutes == focusMinutes &&
        preset.shortBreakMinutes == shortBreakMinutes &&
        preset.longBreakMinutes == longBreakMinutes &&
        preset.sessionsBeforeLong == sessionsBeforeLong) {
      return preset;
    }
  }
  return null;
}

/// Cirillo interruption kinds: internal = own thought/urge (write
/// it down, return to the task); external = someone/something
/// else (inform, negotiate, call back after the pomodoro).
enum InterruptionKind { internal, external }

/// Why a pomodoro was voided (abandoned before the ring). Stored
/// as the enum name; 'other' carries the free-text note.
enum VoidReason { interruption, wrongTask, tired, emergency, other }

/// Completion rate 0..1 over finished focus sessions: complete /
/// (complete + partial + voided). 0 when nothing finished yet.
double completionRate({
  required int complete,
  required int partial,
  required int voided,
}) {
  final total = complete + partial + voided;
  if (total <= 0) return 0;
  return complete / total;
}

/// Estimate-vs-actual verdict for one task: remaining pomodoros
/// (negative = overran the estimate), and whether the classic
/// rule says split the task (>5-7 pomodoros is too big).
({int remaining, bool shouldSplit}) estimateVerdict({
  required int estimatedPomodorosCount,
  required int actualPomodoros,
}) {
  return (
    remaining: estimatedPomodorosCount - actualPomodoros,
    shouldSplit: estimatedPomodorosCount > 7,
  );
}

/// Clamp helpers (one source of truth for the settings UI + repository).
int clampFocusMinutes(int value) =>
    value.clamp(minFocusMinutes, maxFocusMinutes);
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
  final minutes =
      remainingSessions * focusMinutes +
      (remainingSessions - 1) * shortBreakMinutes;
  return now.add(Duration(minutes: minutes));
}
