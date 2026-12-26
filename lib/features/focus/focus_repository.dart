import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/focus/focus_logic.dart';
import '../../core/logic/dates.dart';
import '../../data/database/app_database.dart';
import '../tasks/task_repository.dart' show newLocalId;

/// Focus settings: one row (id 'default'). Intervals are clamped to
/// the REVIEW.md §5 ranges on save, never rejected.
class FocusSettings {
  const FocusSettings({
    required this.focusMinutes,
    required this.shortBreakMinutes,
    required this.longBreakMinutes,
    required this.sessionsBeforeLong,
    required this.autoStartBreak,
    required this.autoStartFocus,
    required this.dailyGoalSessions,
    required this.mode,
    required this.cycleCompleted,
  });

  factory FocusSettings.defaults() => const FocusSettings(
    focusMinutes: defaultFocusMinutes,
    shortBreakMinutes: defaultShortBreakMinutes,
    longBreakMinutes: defaultLongBreakMinutes,
    sessionsBeforeLong: defaultSessionsBeforeLong,
    autoStartBreak: true,
    autoStartFocus: false,
    dailyGoalSessions: defaultDailyGoalSessions,
    mode: FocusMode.pomodoro,
    cycleCompleted: 0,
  );

  final int focusMinutes;
  final int shortBreakMinutes;
  final int longBreakMinutes;
  final int sessionsBeforeLong;
  final bool autoStartBreak;
  final bool autoStartFocus;
  final int dailyGoalSessions;
  final FocusMode mode;

  /// Focus sessions completed since the last long break. Lives here
  /// (not in memory) so the cycle survives an app restart.
  final int cycleCompleted;

  FocusSettings copyWith({
    int? focusMinutes,
    int? shortBreakMinutes,
    int? longBreakMinutes,
    int? sessionsBeforeLong,
    bool? autoStartBreak,
    bool? autoStartFocus,
    int? dailyGoalSessions,
    FocusMode? mode,
    int? cycleCompleted,
  }) {
    return FocusSettings(
      focusMinutes: focusMinutes ?? this.focusMinutes,
      shortBreakMinutes: shortBreakMinutes ?? this.shortBreakMinutes,
      longBreakMinutes: longBreakMinutes ?? this.longBreakMinutes,
      sessionsBeforeLong: sessionsBeforeLong ?? this.sessionsBeforeLong,
      autoStartBreak: autoStartBreak ?? this.autoStartBreak,
      autoStartFocus: autoStartFocus ?? this.autoStartFocus,
      dailyGoalSessions: dailyGoalSessions ?? this.dailyGoalSessions,
      mode: mode ?? this.mode,
      cycleCompleted: cycleCompleted ?? this.cycleCompleted,
    );
  }
}

/// One focus/break session. The row IS the wall-clock store for a
/// running phase: [phase], [startedAt], [endsAt] and
/// [pausedRemainingSeconds] let the timer resume exactly after an
/// app restart (REVIEW.md §4.1 — the wall clock is the source of
/// truth, never Dart ticks in the background).
class FocusSession {
  const FocusSession({
    required this.id,
    required this.type,
    this.taskId,
    this.projectId,
    this.goalId,
    this.taskTitleSnapshot,
    required this.phase,
    required this.startedAt,
    this.endsAt,
    this.endedAt,
    required this.plannedMinutes,
    this.realMinutes,
    required this.status,
    this.pausedRemainingSeconds,
    required this.distractions,
    this.note,
    required this.createdAt,
  });

  /// 'focus' | 'break' | 'flow'.
  final String type;
  final String id;
  final String? taskId;
  final String? projectId;
  final String? goalId;
  final String? taskTitleSnapshot;

  /// FocusPhase name ('focus', 'shortBreak', 'longBreak',
  /// 'flowFocus', 'flowBreak') while running/paused.
  final String phase;
  final DateTime startedAt;
  final DateTime? endsAt;
  final DateTime? endedAt;

  /// Planned length in minutes (flow sessions: 0 — they count up).
  final int plannedMinutes;

  /// Real length in minutes, set when the session ends.
  final int? realMinutes;

  /// 'running' | 'paused' | 'complete' | 'partial' | 'skipped'.
  final String status;
  final int? pausedRemainingSeconds;

  /// Distraction taps during the session (6-ب adds the button;
  /// the column exists now so history is forward-compatible).
  final int distractions;
  final String? note;
  final DateTime createdAt;

  bool get isRunning => status == 'running' || status == 'paused';
  bool get isFinished =>
      status == 'complete' || status == 'partial' || status == 'skipped';

  /// Counts toward focus time: a finished focus or flow session.
  bool get countsAsFocus =>
      (type == 'focus' || type == 'flow') &&
      (status == 'complete' || status == 'partial');
}

/// Grove totals over ALL session rows (the in-memory session list
/// is capped at 50, so the grove must aggregate in SQL).
/// [plantedTrees] counts completed focus/flow sessions;
/// [totalMinutes] sums real minutes of completed + partial
/// focus/flow sessions. Mirrors `aggregateFocusGrove`.
class FocusGroveStats {
  const FocusGroveStats({
    required this.plantedTrees,
    required this.totalMinutes,
  });

  final int plantedTrees;
  final int totalMinutes;
}

/// Focus minutes for one day (Jalali day via [dayEpoch]).
class FocusDayStat {
  const FocusDayStat({required this.dayEpoch, required this.minutes});

  final int dayEpoch;
  final int minutes;
}

/// Focus persistence on the Drift v9 tables. All queries exclude
/// soft-deleted rows. No network calls, ever.
class FocusRepository {
  FocusRepository(this._db);

  final AppDatabase _db;

  static const String _settingsId = 'default';

  FocusSession _sessionFromRow(QueryRow row) {
    return FocusSession(
      id: row.read<String>('id'),
      type: row.read<String>('type'),
      taskId: row.readNullable<String>('task_id'),
      projectId: row.readNullable<String>('project_id'),
      goalId: row.readNullable<String>('goal_id'),
      taskTitleSnapshot: row.readNullable<String>('task_title_snapshot'),
      phase: row.read<String>('phase'),
      startedAt: DateTime.fromMillisecondsSinceEpoch(
        row.read<int>('started_at'),
      ),
      endsAt: row.readNullable<int>('ends_at') == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.read<int>('ends_at')),
      endedAt: row.readNullable<int>('ended_at') == null
          ? null
          : DateTime.fromMillisecondsSinceEpoch(row.read<int>('ended_at')),
      plannedMinutes: row.read<int>('planned_minutes'),
      realMinutes: row.readNullable<int>('real_minutes'),
      status: row.read<String>('status'),
      pausedRemainingSeconds: row.readNullable<int>('paused_remaining_seconds'),
      distractions: row.read<int>('distractions'),
      note: row.readNullable<String>('note'),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.read<int>('created_at'),
      ),
    );
  }

  FocusSettings _settingsFromRow(QueryRow row) {
    return FocusSettings(
      focusMinutes: row.read<int>('focus_minutes'),
      shortBreakMinutes: row.read<int>('short_break_minutes'),
      longBreakMinutes: row.read<int>('long_break_minutes'),
      sessionsBeforeLong: row.read<int>('sessions_before_long'),
      autoStartBreak: row.read<int>('auto_start_break') == 1,
      autoStartFocus: row.read<int>('auto_start_focus') == 1,
      dailyGoalSessions: row.read<int>('daily_goal_sessions'),
      mode: row.read<String>('mode') == 'flow'
          ? FocusMode.flow
          : FocusMode.pomodoro,
      cycleCompleted: row.read<int>('cycle_completed'),
    );
  }

  // ---------- Settings ----------

  Future<FocusSettings> getSettings() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM focus_settings WHERE id = ?',
          variables: [Variable.withString(_settingsId)],
        )
        .get();
    if (rows.isEmpty) return FocusSettings.defaults();
    return _settingsFromRow(rows.first);
  }

  /// Saves settings with every interval clamped to the REVIEW.md §5
  /// ranges. The cycle counter is preserved unless [cycleCompleted]
  /// is passed explicitly.
  Future<FocusSettings> saveSettings(FocusSettings settings) async {
    final clamped = FocusSettings(
      focusMinutes: clampFocusMinutes(settings.focusMinutes),
      shortBreakMinutes: clampShortBreakMinutes(settings.shortBreakMinutes),
      longBreakMinutes: clampLongBreakMinutes(settings.longBreakMinutes),
      sessionsBeforeLong: clampSessionsBeforeLong(settings.sessionsBeforeLong),
      autoStartBreak: settings.autoStartBreak,
      autoStartFocus: settings.autoStartFocus,
      dailyGoalSessions: clampDailyGoalSessions(settings.dailyGoalSessions),
      mode: settings.mode,
      cycleCompleted: settings.cycleCompleted,
    );
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customInsert(
      'INSERT INTO focus_settings (id, focus_minutes, '
      'short_break_minutes, long_break_minutes, sessions_before_long, '
      'auto_start_break, auto_start_focus, daily_goal_sessions, mode, '
      'cycle_completed, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, '
      '?, ?) ON CONFLICT(id) DO UPDATE SET focus_minutes = '
      'excluded.focus_minutes, short_break_minutes = '
      'excluded.short_break_minutes, long_break_minutes = '
      'excluded.long_break_minutes, sessions_before_long = '
      'excluded.sessions_before_long, auto_start_break = '
      'excluded.auto_start_break, auto_start_focus = '
      'excluded.auto_start_focus, daily_goal_sessions = '
      'excluded.daily_goal_sessions, mode = excluded.mode, '
      'cycle_completed = excluded.cycle_completed, updated_at = '
      'excluded.updated_at',
      variables: [
        Variable.withString(_settingsId),
        Variable.withInt(clamped.focusMinutes),
        Variable.withInt(clamped.shortBreakMinutes),
        Variable.withInt(clamped.longBreakMinutes),
        Variable.withInt(clamped.sessionsBeforeLong),
        Variable.withInt(clamped.autoStartBreak ? 1 : 0),
        Variable.withInt(clamped.autoStartFocus ? 1 : 0),
        Variable.withInt(clamped.dailyGoalSessions),
        Variable.withString(
          clamped.mode == FocusMode.flow ? 'flow' : 'pomodoro',
        ),
        Variable.withInt(clamped.cycleCompleted),
        Variable.withInt(now),
      ],
    );
    return clamped;
  }

  /// Advances (or resets) the cycle counter without touching the
  /// intervals. Atomic: a single UPDATE, no read-modify-write, so
  /// two concurrent callers cannot lose each other's update (B-04).
  /// When no settings row exists yet, the defaults row is created
  /// first (with the requested counter) instead.
  Future<void> setCycleCompleted(int value) async {
    final affected = await _db.customUpdate(
      'UPDATE focus_settings SET cycle_completed = ? WHERE id = ?',
      variables: [Variable.withInt(value), Variable.withString(_settingsId)],
    );
    if (affected == 0) {
      await saveSettings(
        FocusSettings.defaults().copyWith(cycleCompleted: value),
      );
    }
  }

  // ---------- Sessions ----------

  /// Starts a phase and returns the new session id. For countdown
  /// phases [endsAt] is start + planned minutes; for Flow focus
  /// [endsAt] is null (it counts up) and [plannedMinutes] is 0.
  Future<String> startSession({
    required String type,
    required FocusPhase phase,
    String? taskId,
    String? projectId,
    String? goalId,
    String? taskTitleSnapshot,
    required int plannedMinutes,
    DateTime? endsAt,
    DateTime? startedAt,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = newLocalId();
    final start = startedAt ?? DateTime.now();
    await _db.customInsert(
      'INSERT INTO focus_sessions (id, type, task_id, project_id, '
      'goal_id, task_title_snapshot, phase, started_at, ends_at, '
      'ended_at, planned_minutes, real_minutes, status, '
      'paused_remaining_seconds, distractions, note, created_at, '
      'deleted_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, NULL, ?, NULL, '
      "'running', NULL, 0, NULL, ?, NULL)",
      variables: [
        Variable.withString(id),
        Variable.withString(type),
        Variable<String>(taskId),
        Variable<String>(projectId),
        Variable<String>(goalId),
        Variable<String>(taskTitleSnapshot),
        Variable.withString(phase.name),
        Variable.withInt(start.millisecondsSinceEpoch),
        Variable<int>(endsAt?.millisecondsSinceEpoch),
        Variable.withInt(plannedMinutes),
        Variable.withInt(now),
      ],
    );
    return id;
  }

  Future<FocusSession?> getSession(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM focus_sessions WHERE id = ? '
          'AND deleted_at IS NULL',
          variables: [Variable.withString(id)],
        )
        .get();
    if (rows.isEmpty) return null;
    return _sessionFromRow(rows.first);
  }

  /// The in-progress phase, if the app was closed mid-session.
  Future<FocusSession?> getRunningSession() async {
    final rows = await _db
        .customSelect(
          "SELECT * FROM focus_sessions WHERE status IN ('running', "
          "'paused') AND deleted_at IS NULL ORDER BY started_at DESC, "
          'rowid DESC LIMIT 1',
        )
        .get();
    if (rows.isEmpty) return null;
    return _sessionFromRow(rows.first);
  }

  /// Pauses a session. For countdown phases [remainingSeconds]
  /// is the seconds left; for a Flow focus phase it is the elapsed
  /// seconds at pause (Flow counts up — see the controller).
  Future<void> pauseSession(String id, int remainingSeconds) async {
    await _db.customUpdate(
      'UPDATE focus_sessions SET status = ?, ends_at = NULL, '
      'paused_remaining_seconds = ? WHERE id = ?',
      variables: [
        Variable.withString('paused'),
        Variable.withInt(remainingSeconds),
        Variable.withString(id),
      ],
    );
  }

  Future<void> resumeSession(String id, DateTime endsAt) async {
    await _db.customUpdate(
      'UPDATE focus_sessions SET status = ?, ends_at = ?, '
      'paused_remaining_seconds = NULL WHERE id = ?',
      variables: [
        Variable.withString('running'),
        Variable.withInt(endsAt.millisecondsSinceEpoch),
        Variable.withString(id),
      ],
    );
  }

  /// Moves a session's start time (Flow resume: the start shifts
  /// forward so the count-up continues from the frozen elapsed
  /// time, and a later app kill restores the same value).
  Future<void> shiftSessionStart(String id, DateTime newStartedAt) async {
    await _db.customUpdate(
      'UPDATE focus_sessions SET started_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(newStartedAt.millisecondsSinceEpoch),
        Variable.withString(id),
      ],
    );
  }

  /// Extends a running/paused phase by [extraMinutes] (the +5
  /// button). For a running phase [newEndsAt] is required; for a
  /// paused phase [newPausedRemaining] is required.
  Future<void> extendSession(
    String id, {
    required int newPlannedMinutes,
    DateTime? newEndsAt,
    int? newPausedRemaining,
  }) async {
    await _db.customUpdate(
      'UPDATE focus_sessions SET planned_minutes = ?, ends_at = ?, '
      'paused_remaining_seconds = ? WHERE id = ?',
      variables: [
        Variable.withInt(newPlannedMinutes),
        Variable<int>(newEndsAt?.millisecondsSinceEpoch),
        Variable<int>(newPausedRemaining),
        Variable.withString(id),
      ],
    );
  }

  /// Finishes a session with its real length in minutes.
  /// [status] is 'complete', 'partial' or 'skipped'.
  Future<FocusSession> finishSession(
    String id, {
    required String status,
    required int realMinutes,
    DateTime? endedAt,
  }) async {
    final end = endedAt ?? DateTime.now();
    await _db.customUpdate(
      'UPDATE focus_sessions SET status = ?, ended_at = ?, '
      'real_minutes = ? WHERE id = ?',
      variables: [
        Variable.withString(status),
        Variable.withInt(end.millisecondsSinceEpoch),
        Variable.withInt(realMinutes < 0 ? 0 : realMinutes),
        Variable.withString(id),
      ],
    );
    return (await getSession(id)) ??
        (throw StateError('focus session $id not found after finish'));
  }

  /// Past sessions, newest first (finished and in-progress).
  Future<List<FocusSession>> listSessions({int limit = 50}) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM focus_sessions WHERE deleted_at IS NULL '
          // rowid breaks started_at ties (ms precision): two sessions
          // started in the same millisecond must still list newest
          // first deterministically — that is what failed CI run
          // 48849338108 (549/550) after the P0 fixes.
          'ORDER BY started_at DESC, rowid DESC LIMIT ?',
          variables: [Variable.withInt(limit)],
        )
        .get();
    return rows.map(_sessionFromRow).toList();
  }

  Future<void> deleteSession(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customUpdate(
      'UPDATE focus_sessions SET deleted_at = ? WHERE id = ?',
      variables: [Variable.withInt(now), Variable.withString(id)],
    );
  }

  /// Undo for [deleteSession]: the exact same session row comes
  /// back.
  Future<void> restoreSession(String id) async {
    await _db.customUpdate(
      'UPDATE focus_sessions SET deleted_at = NULL WHERE id = ?',
      variables: [Variable.withString(id)],
    );
  }

  // ---------- Stats ----------

  /// Completed focus/flow sessions for one task (the "X از Y جلسه"
  /// counter). Partial sessions count — the minutes were real.
  Future<int> completedFocusForTask(String taskId) async {
    final row = await _db
        .customSelect(
          "SELECT COUNT(*) AS c FROM focus_sessions WHERE task_id = ? "
          "AND type IN ('focus', 'flow') AND status IN ('complete', "
          "'partial') AND deleted_at IS NULL",
          variables: [Variable.withString(taskId)],
        )
        .getSingle();
    return row.read<int>('c');
  }

  /// Focus minutes for one day (completed + partial focus/flow).
  /// The window is the LOCAL day (B-02): local midnight inclusive
  /// to next local midnight exclusive, via [localDayWindowMs].
  Future<int> focusMinutesForDay(int day) async {
    final window = localDayWindowMs(day);
    final row = await _db
        .customSelect(
          "SELECT COALESCE(SUM(real_minutes), 0) AS m FROM "
          "focus_sessions WHERE type IN ('focus', 'flow') AND status "
          "IN ('complete', 'partial') AND deleted_at IS NULL AND "
          'started_at >= ? AND started_at < ?',
          variables: [
            Variable.withInt(window.startMs),
            Variable.withInt(window.endMs),
          ],
        )
        .getSingle();
    return row.read<int>('m');
  }

  /// Completed focus/flow sessions today (local day, B-02).
  Future<int> focusSessionsToday() async {
    final window = localDayWindowMs(dayEpoch(DateTime.now()));
    final row = await _db
        .customSelect(
          "SELECT COUNT(*) AS c FROM focus_sessions WHERE type IN "
          "('focus', 'flow') AND status IN ('complete', 'partial') "
          'AND deleted_at IS NULL AND started_at >= ? '
          'AND started_at < ?',
          variables: [
            Variable.withInt(window.startMs),
            Variable.withInt(window.endMs),
          ],
        )
        .getSingle();
    return row.read<int>('c');
  }

  /// Focus minutes per day for the last 7 days, oldest first.
  /// The seven day queries are independent, so they run together
  /// (P2: was seven sequential round-trips).
  Future<List<FocusDayStat>> last7Days() async {
    final today = dayEpoch(DateTime.now());
    final minutes = await Future.wait([
      for (var i = 6; i >= 0; i--) focusMinutesForDay(today - i),
    ]);
    return [
      for (var i = 0; i < 7; i++)
        FocusDayStat(dayEpoch: today - 6 + i, minutes: minutes[i]),
    ];
  }

  /// Consecutive days (ending today or yesterday) with at least
  /// one finished focus/flow session. 0 when never focused.
  Future<int> focusStreak() async {
    final rows = await _db
        .customSelect(
          "SELECT started_at FROM focus_sessions WHERE type IN "
          "('focus', 'flow') AND status IN ('complete', 'partial') "
          'AND deleted_at IS NULL',
        )
        .get();
    if (rows.isEmpty) return 0;
    final days = rows
        .map(
          (r) => dayEpoch(
            DateTime.fromMillisecondsSinceEpoch(r.read<int>('started_at')),
          ),
        )
        .toSet();
    var cursor = dayEpoch(DateTime.now());
    var streak = 0;
    // A streak counts from today, or from yesterday when today
    // has no session yet.
    if (!days.contains(cursor)) cursor -= 1;
    while (days.contains(cursor)) {
      streak++;
      cursor -= 1;
    }
    return streak;
  }

  /// Focus grove totals over every (non-deleted) session row:
  /// one planted tree per completed focus/flow session, plus the
  /// total real focus minutes (completed + partial).
  Future<FocusGroveStats> groveStats() async {
    final row = await _db
        .customSelect(
          "SELECT "
          "SUM(CASE WHEN status = 'complete' THEN 1 ELSE 0 END) AS trees, "
          "COALESCE(SUM(CASE WHEN status IN ('complete', 'partial') "
          'THEN COALESCE(real_minutes, 0) ELSE 0 END), 0) AS minutes '
          "FROM focus_sessions WHERE type IN ('focus', 'flow') "
          'AND deleted_at IS NULL',
        )
        .getSingle();
    return FocusGroveStats(
      plantedTrees: row.readNullable<int>('trees') ?? 0,
      totalMinutes: row.read<int>('minutes'),
    );
  }

  /// Deletes all focus rows (used by "delete local data").
  /// One transaction: a partial wipe must never leave settings
  /// without sessions or vice versa (B-04).
  Future<void> deleteAllFocusData() async {
    await _db.transaction(() async {
      await _db.customUpdate('DELETE FROM focus_sessions');
      await _db.customUpdate('DELETE FROM focus_settings');
    });
  }
}

final focusRepositoryProvider = Provider<FocusRepository>((ref) {
  return FocusRepository(ref.watch(appDatabaseProvider));
});

/// Completed-session count for one task, shared by the two focus
/// page widgets that display it. As a provider it runs ONE query
/// per task while either widget is mounted; the old pair of
/// FutureBuilders each created the future in build, so every
/// rebuild fired two identical COUNT queries.
final completedFocusForTaskProvider = FutureProvider.autoDispose
    .family<int, String>((ref, taskId) {
      return ref.watch(focusRepositoryProvider).completedFocusForTask(taskId);
    });
