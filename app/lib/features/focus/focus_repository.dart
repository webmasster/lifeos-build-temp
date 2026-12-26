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
    this.strictMode = false,
    this.vibrateOnEnd = true,
    this.defaultPurpose = PomodoroPurpose.focus,
    this.defaultPurposeLabel,
  });

  factory FocusSettings.defaults() => const FocusSettings(
    focusMinutes: defaultFocusMinutes,
    shortBreakMinutes: defaultShortBreakMinutes,
    longBreakMinutes: defaultLongBreakMinutes,
    sessionsBeforeLong: defaultSessionsBeforeLong,
    // Classic law auto-sequence by default (Pomofocus/Focus
    // To-Do pattern): break starts itself, next focus starts
    // itself; both remain user-toggleable in settings.
    autoStartBreak: true,
    autoStartFocus: true,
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

  /// Strict mode: leaving the app mid-focus is recorded as an
  /// interruption and warned about on return. Honest scope: the
  /// app cannot block other apps; it only notices and logs.
  final bool strictMode;

  /// Vibrate (haptic) when a phase ends in-app. The system alarm
  /// notification always vibrates per its channel.
  final bool vibrateOnEnd;

  /// What new Pomodoro sessions are for by default (v14). The
  /// user picks it on the timer page; it persists here so the
  /// next session starts with the same purpose.
  final PomodoroPurpose defaultPurpose;

  /// Free-text label when [defaultPurpose] is custom, else null.
  final String? defaultPurposeLabel;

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
    bool? strictMode,
    bool? vibrateOnEnd,
    PomodoroPurpose? defaultPurpose,
    String? defaultPurposeLabel,
    bool clearDefaultPurposeLabel = false,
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
      strictMode: strictMode ?? this.strictMode,
      vibrateOnEnd: vibrateOnEnd ?? this.vibrateOnEnd,
      defaultPurpose: defaultPurpose ?? this.defaultPurpose,
      defaultPurposeLabel: clearDefaultPurposeLabel
          ? null
          : (defaultPurposeLabel ?? this.defaultPurposeLabel),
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
    this.voidReason,
    this.purpose = PomodoroPurpose.focus,
    this.purposeLabel,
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

  /// VoidReason name when status is 'voided', else null.
  final String? voidReason;

  /// What this session is for (v14): study, work, exercise, …
  /// Break rows carry the purpose of the session they belong to,
  /// so a break never loses its context in history.
  final PomodoroPurpose purpose;

  /// Free-text label when [purpose] is custom, else null.
  final String? purposeLabel;
  final DateTime createdAt;

  bool get isRunning => status == 'running' || status == 'paused';
  bool get isFinished =>
      status == 'complete' ||
      status == 'partial' ||
      status == 'skipped' ||
      status == 'voided';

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

/// One logged interruption during a focus session.
class FocusInterruption {
  const FocusInterruption({
    required this.id,
    required this.sessionId,
    required this.kind,
    required this.note,
    required this.createdAt,
  });

  final String id;
  final String? sessionId;
  final InterruptionKind kind;
  final String note;
  final DateTime createdAt;
}

/// Aggregates over a day range; see [FocusRepository.rangeStats].
class FocusRangeStats {
  const FocusRangeStats({
    required this.days,
    required this.minutes,
    required this.complete,
    required this.partial,
    required this.voided,
    required this.internalInterruptions,
    required this.externalInterruptions,
    required this.bestHour,
  });

  final int days;
  final int minutes;
  final int complete;
  final int partial;
  final int voided;
  final int internalInterruptions;
  final int externalInterruptions;

  /// Hour of day (0-23) with most focus minutes; -1 when none.
  final int bestHour;

  int get interruptions => internalInterruptions + externalInterruptions;
  double get rate =>
      completionRate(complete: complete, partial: partial, voided: voided);
}

/// Actual pomodoros/minutes for one task.
class FocusTaskStat {
  const FocusTaskStat({
    required this.taskId,
    required this.title,
    required this.sessions,
    required this.minutes,
  });

  final String taskId;
  final String title;
  final int sessions;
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
      voidReason: row.data.containsKey('void_reason')
          ? row.readNullable<String>('void_reason')
          : null,
      purpose: parsePomodoroPurpose(
        row.data.containsKey('purpose')
            ? row.readNullable<String>('purpose')
            : null,
      ),
      purposeLabel: row.data.containsKey('purpose_label')
          ? row.readNullable<String>('purpose_label')
          : null,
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
      strictMode: row.data.containsKey('strict_mode')
          ? row.read<int>('strict_mode') == 1
          : false,
      vibrateOnEnd: row.data.containsKey('vibrate_on_end')
          ? row.read<int>('vibrate_on_end') == 1
          : true,
      defaultPurpose: parsePomodoroPurpose(
        row.data.containsKey('default_purpose')
            ? row.readNullable<String>('default_purpose')
            : null,
      ),
      defaultPurposeLabel: row.data.containsKey('default_purpose_label')
          ? row.readNullable<String>('default_purpose_label')
          : null,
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
      strictMode: settings.strictMode,
      vibrateOnEnd: settings.vibrateOnEnd,
      defaultPurpose: settings.defaultPurpose,
      defaultPurposeLabel: normalizePurposeLabel(
        settings.defaultPurpose,
        settings.defaultPurposeLabel,
      ),
    );
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customInsert(
      'INSERT INTO focus_settings (id, focus_minutes, '
      'short_break_minutes, long_break_minutes, sessions_before_long, '
      'auto_start_break, auto_start_focus, daily_goal_sessions, mode, '
      'cycle_completed, strict_mode, vibrate_on_end, '
      'default_purpose, default_purpose_label, updated_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?) '
      'ON CONFLICT(id) DO UPDATE SET focus_minutes = '
      'excluded.focus_minutes, short_break_minutes = '
      'excluded.short_break_minutes, long_break_minutes = '
      'excluded.long_break_minutes, sessions_before_long = '
      'excluded.sessions_before_long, auto_start_break = '
      'excluded.auto_start_break, auto_start_focus = '
      'excluded.auto_start_focus, daily_goal_sessions = '
      'excluded.daily_goal_sessions, mode = excluded.mode, '
      'cycle_completed = excluded.cycle_completed, '
      'strict_mode = excluded.strict_mode, '
      'vibrate_on_end = excluded.vibrate_on_end, '
      'default_purpose = excluded.default_purpose, '
      'default_purpose_label = excluded.default_purpose_label, '
      'updated_at = excluded.updated_at',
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
        Variable.withInt(clamped.strictMode ? 1 : 0),
        Variable.withInt(clamped.vibrateOnEnd ? 1 : 0),
        Variable.withString(clamped.defaultPurpose.name),
        Variable<String>(clamped.defaultPurposeLabel),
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
    PomodoroPurpose purpose = PomodoroPurpose.focus,
    String? purposeLabel,
  }) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final id = newLocalId();
    final start = startedAt ?? DateTime.now();
    await _db.customInsert(
      'INSERT INTO focus_sessions (id, type, task_id, project_id, '
      'goal_id, task_title_snapshot, phase, started_at, ends_at, '
      'ended_at, planned_minutes, real_minutes, status, '
      'paused_remaining_seconds, distractions, note, created_at, '
      'deleted_at, purpose, purpose_label) VALUES (?, ?, ?, ?, ?, '
      "?, ?, ?, ?, NULL, ?, NULL, 'running', NULL, 0, NULL, ?, "
      'NULL, ?, ?)',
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
        Variable.withString(purpose.name),
        Variable<String>(normalizePurposeLabel(purpose, purposeLabel)),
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
    String? note,
    String? voidReason,
  }) async {
    final end = endedAt ?? DateTime.now();
    await _db.customUpdate(
      'UPDATE focus_sessions SET status = ?, ended_at = ?, '
      'real_minutes = ?, note = COALESCE(?, note), '
      'void_reason = COALESCE(?, void_reason) WHERE id = ?',
      variables: [
        Variable.withString(status),
        Variable.withInt(end.millisecondsSinceEpoch),
        Variable.withInt(realMinutes < 0 ? 0 : realMinutes),
        Variable<String>(note),
        Variable<String>(voidReason),
        Variable.withString(id),
      ],
    );
    return (await getSession(id)) ??
        (throw StateError('focus session $id not found after finish'));
  }

  /// Past sessions, newest first (finished and in-progress).
  /// Optionally filtered to one [purpose] (and, for custom, one
  /// [purposeLabel]) so history can answer "show my exercise
  /// pomodoros" without scanning everything.
  Future<List<FocusSession>> listSessions({
    int limit = 50,
    PomodoroPurpose? purpose,
    String? purposeLabel,
  }) async {
    final label = purpose == null
        ? null
        : normalizePurposeLabel(purpose, purposeLabel);
    final rows = await _db
        .customSelect(
          'SELECT * FROM focus_sessions WHERE deleted_at IS NULL '
          '${purpose == null ? '' : 'AND purpose = ? '}'
          '${label == null ? '' : 'AND purpose_label = ? '}'
          // rowid breaks started_at ties (ms precision): two sessions
          // started in the same millisecond must still list newest
          // first deterministically — that is what failed CI run
          // 48849338108 (549/550) after the P0 fixes.
          'ORDER BY started_at DESC, rowid DESC LIMIT ?',
          variables: [
            if (purpose != null) Variable.withString(purpose.name),
            if (label != null) Variable.withString(label),
            Variable.withInt(limit),
          ],
        )
        .get();
    return rows.map(_sessionFromRow).toList();
  }

  /// Per-purpose breakdown over the last [days] local days
  /// (finished focus/flow rows only; breaks never count as
  /// purpose time). Custom purposes break down per label.
  Future<List<PomodoroPurposeStat>> perPurposeStats({int days = 30}) async {
    final today = dayEpoch(DateTime.now());
    final window = localDayWindowMs(today - (days - 1));
    final end = localDayWindowMs(today).endMs;
    final rows = await _db
        .customSelect(
          'SELECT purpose, purpose_label, status, real_minutes '
          "FROM focus_sessions WHERE type IN ('focus', 'flow') "
          'AND deleted_at IS NULL '
          "AND status IN ('complete', 'partial', 'voided') "
          'AND started_at >= ? AND started_at < ?',
          variables: [Variable.withInt(window.startMs), Variable.withInt(end)],
        )
        .get();
    return aggregatePurposeStats([
      for (final row in rows)
        (
          purpose: row.readNullable<String>('purpose') ?? 'focus',
          purposeLabel: row.readNullable<String>('purpose_label'),
          status: row.read<String>('status'),
          realMinutes: row.readNullable<int>('real_minutes'),
        ),
    ]);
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

  // ---------- Interruptions (Cirillo log) ----------

  /// Records one interruption against the running session and
  /// bumps its distractions counter. The note is the "write it
  /// down, don't act on it" capture.
  Future<FocusInterruption> addInterruption({
    required String sessionId,
    required InterruptionKind kind,
    String note = '',
  }) async {
    final id = newLocalId();
    final now = DateTime.now();
    await _db.transaction(() async {
      await _db.customInsert(
        'INSERT INTO focus_interruptions (id, session_id, kind, '
        'note, created_at, deleted_at) VALUES (?, ?, ?, ?, ?, NULL)',
        variables: [
          Variable.withString(id),
          Variable.withString(sessionId),
          Variable.withString(kind.name),
          Variable.withString(note.trim()),
          Variable.withInt(now.millisecondsSinceEpoch),
        ],
      );
      await _db.customUpdate(
        'UPDATE focus_sessions SET distractions = distractions + 1 '
        'WHERE id = ?',
        variables: [Variable.withString(sessionId)],
      );
    });
    return FocusInterruption(
      id: id,
      sessionId: sessionId,
      kind: kind,
      note: note.trim(),
      createdAt: now,
    );
  }

  Future<List<FocusInterruption>> interruptionsForSession(
    String sessionId,
  ) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM focus_interruptions WHERE session_id = ? '
          'AND deleted_at IS NULL ORDER BY created_at ASC, rowid ASC',
          variables: [Variable.withString(sessionId)],
        )
        .get();
    return rows.map(_interruptionFromRow).toList();
  }

  /// Recent interruptions across sessions, newest first (the
  /// review list: what keeps pulling you away).
  Future<List<FocusInterruption>> recentInterruptions({int limit = 30}) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM focus_interruptions WHERE deleted_at IS NULL '
          'ORDER BY created_at DESC, rowid DESC LIMIT ?',
          variables: [Variable.withInt(limit)],
        )
        .get();
    return rows.map(_interruptionFromRow).toList();
  }

  FocusInterruption _interruptionFromRow(QueryRow row) {
    return FocusInterruption(
      id: row.read<String>('id'),
      sessionId: row.readNullable<String>('session_id'),
      kind: row.read<String>('kind') == 'external'
          ? InterruptionKind.external
          : InterruptionKind.internal,
      note: row.read<String>('note'),
      createdAt: DateTime.fromMillisecondsSinceEpoch(
        row.read<int>('created_at'),
      ),
    );
  }

  // ---------- Rich stats ----------

  /// Aggregates over the last [days] local days (1 = today,
  /// 7 = week, 30 = month): focus minutes, complete/partial/
  /// voided counts, interruptions by kind, best hour of day
  /// (most focus minutes started in that hour; -1 when none).
  Future<FocusRangeStats> rangeStats(int days) async {
    final today = dayEpoch(DateTime.now());
    final window = localDayWindowMs(today - (days - 1));
    final end = localDayWindowMs(today).endMs;
    final rows = await _db
        .customSelect(
          "SELECT status, real_minutes, started_at FROM focus_sessions "
          "WHERE type IN ('focus', 'flow') AND deleted_at IS NULL "
          "AND status IN ('complete', 'partial', 'voided', 'skipped') "
          'AND started_at >= ? AND started_at < ?',
          variables: [Variable.withInt(window.startMs), Variable.withInt(end)],
        )
        .get();
    var minutes = 0, complete = 0, partial = 0, voided = 0;
    final byHour = List<int>.filled(24, 0);
    for (final row in rows) {
      final status = row.read<String>('status');
      final real = row.readNullable<int>('real_minutes') ?? 0;
      if (status == 'complete') complete++;
      if (status == 'partial') partial++;
      if (status == 'voided') voided++;
      if (status == 'complete' || status == 'partial') {
        minutes += real;
        final hour = DateTime.fromMillisecondsSinceEpoch(
          row.read<int>('started_at'),
        ).hour;
        byHour[hour] += real;
      }
    }
    var bestHour = -1, bestHourMinutes = 0;
    for (var h = 0; h < 24; h++) {
      if (byHour[h] > bestHourMinutes) {
        bestHourMinutes = byHour[h];
        bestHour = h;
      }
    }
    final intRows = await _db
        .customSelect(
          'SELECT kind, COUNT(*) AS c FROM focus_interruptions '
          'WHERE deleted_at IS NULL AND created_at >= ? '
          'AND created_at < ? GROUP BY kind',
          variables: [Variable.withInt(window.startMs), Variable.withInt(end)],
        )
        .get();
    var internal = 0, external = 0;
    for (final row in intRows) {
      if (row.read<String>('kind') == 'external') {
        external = row.read<int>('c');
      } else {
        internal = row.read<int>('c');
      }
    }
    return FocusRangeStats(
      days: days,
      minutes: minutes,
      complete: complete,
      partial: partial,
      voided: voided,
      internalInterruptions: internal,
      externalInterruptions: external,
      bestHour: bestHour,
    );
  }

  /// Per-task actuals (completed+partial pomodoros + minutes),
  /// most-focused first. Title from the session snapshot so
  /// deleted tasks still read honestly.
  Future<List<FocusTaskStat>> perTaskStats({int limit = 10}) async {
    final rows = await _db
        .customSelect(
          "SELECT task_id, task_title_snapshot, COUNT(*) AS c, "
          "COALESCE(SUM(real_minutes), 0) AS m FROM focus_sessions "
          "WHERE type IN ('focus', 'flow') AND task_id IS NOT NULL "
          "AND status IN ('complete', 'partial') "
          'AND deleted_at IS NULL '
          'GROUP BY task_id ORDER BY m DESC LIMIT ?',
          variables: [Variable.withInt(limit)],
        )
        .get();
    return [
      for (final row in rows)
        FocusTaskStat(
          taskId: row.read<String>('task_id'),
          title: row.readNullable<String>('task_title_snapshot') ?? '',
          sessions: row.read<int>('c'),
          minutes: row.read<int>('m'),
        ),
    ];
  }

  /// Explicit per-task pomodoro estimate (null = derive from
  /// estimated minutes). Stored on the task row (v13 column).
  Future<int?> taskPomodoroEstimate(String taskId) async {
    final rows = await _db
        .customSelect(
          'SELECT estimated_pomodoros FROM tasks WHERE id = ?',
          variables: [Variable.withString(taskId)],
        )
        .get();
    if (rows.isEmpty) return null;
    return rows.first.readNullable<int>('estimated_pomodoros');
  }

  Future<void> setTaskPomodoroEstimate(String taskId, int? value) async {
    await _db.customUpdate(
      'UPDATE tasks SET estimated_pomodoros = ? WHERE id = ?',
      variables: [
        Variable<int>(value?.clamp(1, 99)),
        Variable.withString(taskId),
      ],
    );
  }

  /// Deletes all focus rows (used by "delete local data").
  /// One transaction: a partial wipe must never leave settings
  /// without sessions or vice versa (B-04).
  Future<void> deleteAllFocusData() async {
    await _db.transaction(() async {
      await _db.customUpdate('DELETE FROM focus_interruptions');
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
