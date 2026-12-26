import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/focus/focus_logic.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_fitness_focus.dart';
import '../../core/logic/dates.dart';
import '../../core/notifications/notification_policy.dart'
    show GardenNotificationCopy;
import '../../core/notifications/notification_service.dart';
import '../../core/settings/app_settings.dart';
import '../tasks/task_models.dart';
import '../tasks/tasks_controller.dart' show notificationServiceProvider;
import 'focus_repository.dart';

/// Which section of the focus tab is shown: 0 = timer,
/// 1 = stats, 2 = history, 3 = settings.
final selectedFocusSectionProvider = StateProvider<int>((ref) => 0);

/// Everything the focus tab renders, from real data only.
/// The timer itself is wall-clock based: [startedAt] + [endsAt]
/// (or [pausedRemainingSeconds]) are the source of truth; the UI
/// ticker only refreshes the display while the app is open.
///
/// For a paused Flow phase, [pausedRemainingSeconds] holds the
/// ELAPSED seconds at pause (Flow counts up, so there is no
/// "remaining"); for countdown phases it holds the remaining
/// seconds. The controller knows the phase, so it interprets the
/// value correctly.
class FocusTimerState {
  const FocusTimerState({
    this.loading = true,
    required this.settings,
    this.phase = FocusPhase.idle,
    this.status = FocusTimerStatus.idle,
    this.startedAt,
    this.endsAt,
    this.pausedRemainingSeconds,
    this.plannedMinutes = defaultFocusMinutes,
    this.sessionDbId,
    this.taskId,
    this.taskTitle,
    this.taskProjectId,
    this.taskGoalId,
    this.pendingBreak = false,
    this.pendingLongBreak = false,
    this.todaySessions = 0,
    this.todayMinutes = 0,
    this.streak = 0,
    this.sessions = const [],
    this.weekStats = const [],
    this.weekTotalMinutes = 0,
    this.bestDayMinutes = 0,
    this.groveTrees = 0,
    this.groveMinutes = 0,
    this.currentInterruptions = const [],
    this.recentInterruptions = const [],
    this.monthStats,
    this.perTaskStats = const [],
    this.purpose = PomodoroPurpose.focus,
    this.purposeLabel,
    this.perPurposeStats = const [],
    this.leftAppDuringFocus = false,
    this.error,
  });

  final bool loading;
  final FocusSettings settings;
  final FocusPhase phase;
  final FocusTimerStatus status;
  final DateTime? startedAt;
  final DateTime? endsAt;
  final int? pausedRemainingSeconds;
  final int plannedMinutes;
  final String? sessionDbId;
  final String? taskId;
  final String? taskTitle;
  final String? taskProjectId;
  final String? taskGoalId;

  /// A focus session finished and the break is waiting to start.
  final bool pendingBreak;
  final bool pendingLongBreak;

  /// Today's progress (completed focus/flow sessions + minutes).
  final int todaySessions;
  final int todayMinutes;
  final int streak;
  final List<FocusSession> sessions;
  final List<FocusDayStat> weekStats;
  final int weekTotalMinutes;
  final int bestDayMinutes;

  /// Focus grove totals over ALL session rows (see
  /// FocusRepository.groveStats): planted trees + total minutes.
  final int groveTrees;
  final int groveMinutes;

  /// Interruptions logged in the CURRENT session.
  final List<FocusInterruption> currentInterruptions;

  /// Latest interruptions across sessions (review list).
  final List<FocusInterruption> recentInterruptions;

  /// Last-30-days aggregates for the stats section.
  final FocusRangeStats? monthStats;

  /// Per-task actuals, most-focused first.
  final List<FocusTaskStat> perTaskStats;

  /// What the next (or running) Pomodoro is for. Idle: the
  /// user's selected purpose, initialised from the persisted
  /// default. Running/paused: the purpose stored on the session
  /// row, restored after an app kill exactly as started.
  final PomodoroPurpose purpose;

  /// Free-text label when [purpose] is custom, else null.
  final String? purposeLabel;

  /// Per-purpose breakdown (last 30 days) for the stats section.
  final List<PomodoroPurposeStat> perPurposeStats;

  /// Strict mode: the app was backgrounded during this focus
  /// session (already logged as an interruption).
  final bool leftAppDuringFocus;

  /// The last load error, if [refresh] failed (B-07). The other
  /// controllers surface failures as `AsyncValue.error`; this
  /// controller keeps its plain state type (the page reads
  /// `FocusTimerState`), so the error is carried on the state
  /// instead of being swallowed. Null on success.
  final Object? error;

  bool get isIdle => status == FocusTimerStatus.idle;
  bool get isRunning => status == FocusTimerStatus.running;
  bool get isPaused => status == FocusTimerStatus.paused;

  /// Countdown phases (focus / breaks) have an end time.
  bool get isCountdown =>
      phase == FocusPhase.focus ||
      phase == FocusPhase.shortBreak ||
      phase == FocusPhase.longBreak ||
      phase == FocusPhase.flowBreak;

  /// Seconds left for a countdown phase at [now]; 0 when idle,
  /// paused (use [pausedRemainingSeconds]) or counting up.
  int remainingSecondsAt(DateTime now) {
    if (status == FocusTimerStatus.paused) {
      return pausedRemainingSeconds ?? 0;
    }
    if (status != FocusTimerStatus.running || endsAt == null) return 0;
    return remainingSeconds(endsAt: endsAt!, now: now);
  }

  /// Seconds elapsed in the current phase at [now]. For a paused
  /// Flow phase this is the frozen elapsed time at pause.
  int elapsedSecondsAt(DateTime now) {
    if (startedAt == null) return 0;
    if (status == FocusTimerStatus.paused) {
      if (phase == FocusPhase.flowFocus) {
        return pausedRemainingSeconds ?? 0;
      }
      return plannedMinutes * 60 - (pausedRemainingSeconds ?? 0);
    }
    return elapsedSeconds(startedAt: startedAt!, now: now);
  }

  FocusTimerState copyWith({
    bool? loading,
    FocusSettings? settings,
    FocusPhase? phase,
    FocusTimerStatus? status,
    DateTime? startedAt,
    bool clearStartedAt = false,
    DateTime? endsAt,
    bool clearEndsAt = false,
    int? pausedRemainingSeconds,
    bool clearPausedRemaining = false,
    int? plannedMinutes,
    String? sessionDbId,
    bool clearSessionDbId = false,
    String? taskId,
    bool clearTask = false,
    String? taskTitle,
    String? taskProjectId,
    String? taskGoalId,
    bool? pendingBreak,
    bool? pendingLongBreak,
    int? todaySessions,
    int? todayMinutes,
    int? streak,
    List<FocusSession>? sessions,
    List<FocusDayStat>? weekStats,
    int? weekTotalMinutes,
    int? bestDayMinutes,
    int? groveTrees,
    int? groveMinutes,
    List<FocusInterruption>? currentInterruptions,
    List<FocusInterruption>? recentInterruptions,
    FocusRangeStats? monthStats,
    List<FocusTaskStat>? perTaskStats,
    PomodoroPurpose? purpose,
    String? purposeLabel,
    bool clearPurposeLabel = false,
    List<PomodoroPurposeStat>? perPurposeStats,
    bool? leftAppDuringFocus,
    Object? error,
    bool clearError = false,
  }) {
    return FocusTimerState(
      loading: loading ?? this.loading,
      settings: settings ?? this.settings,
      phase: phase ?? this.phase,
      status: status ?? this.status,
      startedAt: clearStartedAt ? null : (startedAt ?? this.startedAt),
      endsAt: clearEndsAt ? null : (endsAt ?? this.endsAt),
      pausedRemainingSeconds: clearPausedRemaining
          ? null
          : (pausedRemainingSeconds ?? this.pausedRemainingSeconds),
      plannedMinutes: plannedMinutes ?? this.plannedMinutes,
      sessionDbId: clearSessionDbId ? null : (sessionDbId ?? this.sessionDbId),
      taskId: clearTask ? null : (taskId ?? this.taskId),
      taskTitle: clearTask ? null : (taskTitle ?? this.taskTitle),
      taskProjectId: clearTask ? null : (taskProjectId ?? this.taskProjectId),
      taskGoalId: clearTask ? null : (taskGoalId ?? this.taskGoalId),
      pendingBreak: pendingBreak ?? this.pendingBreak,
      pendingLongBreak: pendingLongBreak ?? this.pendingLongBreak,
      todaySessions: todaySessions ?? this.todaySessions,
      todayMinutes: todayMinutes ?? this.todayMinutes,
      streak: streak ?? this.streak,
      sessions: sessions ?? this.sessions,
      weekStats: weekStats ?? this.weekStats,
      weekTotalMinutes: weekTotalMinutes ?? this.weekTotalMinutes,
      bestDayMinutes: bestDayMinutes ?? this.bestDayMinutes,
      groveTrees: groveTrees ?? this.groveTrees,
      groveMinutes: groveMinutes ?? this.groveMinutes,
      currentInterruptions: currentInterruptions ?? this.currentInterruptions,
      recentInterruptions: recentInterruptions ?? this.recentInterruptions,
      monthStats: monthStats ?? this.monthStats,
      perTaskStats: perTaskStats ?? this.perTaskStats,
      purpose: purpose ?? this.purpose,
      purposeLabel: clearPurposeLabel
          ? null
          : (purposeLabel ?? this.purposeLabel),
      perPurposeStats: perPurposeStats ?? this.perPurposeStats,
      leftAppDuringFocus: leftAppDuringFocus ?? this.leftAppDuringFocus,
      error: clearError ? null : (error ?? this.error),
    );
  }
}

/// Focus timer controller: the wall-clock state machine.
///
/// * Start stores start time + duration in the database and schedules
///   the system alarm; the UI ticker only refreshes the display.
/// * Pause cancels the alarm and stores the remaining seconds.
/// * If the app is killed mid-phase, [refresh] restores the phase
///   from the database row — or completes it honestly when its end
///   time already passed while the app was closed.
class FocusController extends StateNotifier<FocusTimerState> {
  FocusController(this._ref)
    : super(FocusTimerState(settings: FocusSettings.defaults())) {
    refresh();
  }

  final Ref _ref;

  FocusRepository get _repo => _ref.read(focusRepositoryProvider);
  NotificationService get _notifications =>
      _ref.read(notificationServiceProvider);

  /// Phase 2 (F-00): the alarm carries the user's sound choice
  /// (Settings → alarmSound) and a payload (`focus_alarm:focus |
  /// break | snooze`) so the ringing page knows which phase ended.
  Future<void> _scheduleAlarm(
    DateTime at,
    String title,
    String body, {
    required String payload,
  }) {
    return _notifications.scheduleFocusAlarm(
      triggerAt: at,
      title: title,
      body: body,
      sound: _ref.read(settingsControllerProvider).alarmSound,
      payload: payload,
    );
  }

  Future<void> _cancelAlarm() => _notifications.cancelFocusAlarm();

  FocusPhase _phaseFromName(String name) {
    return FocusPhase.values.firstWhere(
      (p) => p.name == name,
      orElse: () => FocusPhase.focus,
    );
  }

  Future<void> refresh() async {
    try {
      final settings = await _repo.getSettings();
      final week = await _repo.last7Days();
      final restored = await _restoreRunningPhase(settings);
      // After restore: it may have completed a session that ended
      // while the app was closed, and that tree counts too.
      final grove = await _repo.groveStats();
      if (restored != null) {
        state = restored.copyWith(
          groveTrees: grove.plantedTrees,
          groveMinutes: grove.totalMinutes,
          perPurposeStats: await _repo.perPurposeStats(),
          clearError: true,
        );
        return;
      }
      state = state.copyWith(
        loading: false,
        settings: settings,
        todaySessions: await _repo.focusSessionsToday(),
        todayMinutes: await _repo.focusMinutesForDay(dayEpoch(DateTime.now())),
        streak: await _repo.focusStreak(),
        sessions: await _repo.listSessions(),
        weekStats: week,
        weekTotalMinutes: week.fold<int>(0, (sum, d) => sum + d.minutes),
        bestDayMinutes: week.isEmpty
            ? 0
            : week.map((d) => d.minutes).reduce((a, b) => a > b ? a : b),
        groveTrees: grove.plantedTrees,
        groveMinutes: grove.totalMinutes,
        recentInterruptions: await _repo.recentInterruptions(),
        monthStats: await _repo.rangeStats(30),
        perTaskStats: await _repo.perTaskStats(),
        purpose: settings.defaultPurpose,
        purposeLabel: settings.defaultPurposeLabel,
        clearPurposeLabel: settings.defaultPurposeLabel == null,
        perPurposeStats: await _repo.perPurposeStats(),
        clearError: true,
      );
    } catch (e) {
      // B-07: surface the failure on the state (like the sibling
      // controllers' AsyncValue.error) instead of silently leaving
      // a stale/empty tab. The page can read state.error.
      state = state.copyWith(loading: false, error: e);
    }
  }

  /// Restores an in-progress phase from the database, or completes
  /// it honestly when its end time passed while the app was closed.
  /// Returns the restored state, or null when nothing was running.
  Future<FocusTimerState?> _restoreRunningPhase(FocusSettings settings) async {
    final running = await _repo.getRunningSession();
    if (running == null) return null;
    final now = DateTime.now();
    final phase = _phaseFromName(running.phase);
    final base = state.copyWith(
      loading: false,
      settings: settings,
      phase: phase,
      startedAt: running.startedAt,
      endsAt: running.endsAt,
      pausedRemainingSeconds: running.pausedRemainingSeconds,
      plannedMinutes: running.plannedMinutes,
      sessionDbId: running.id,
      taskId: running.taskId,
      taskTitle: running.taskTitleSnapshot,
      taskProjectId: running.projectId,
      taskGoalId: running.goalId,
      purpose: running.purpose,
      purposeLabel: running.purposeLabel,
      clearPurposeLabel: running.purposeLabel == null,
    );
    if (running.status == 'paused') {
      return base.copyWith(status: FocusTimerStatus.paused);
    }
    // Flow focus counts up — no end time, restore as running.
    if (phase == FocusPhase.flowFocus) {
      return base.copyWith(status: FocusTimerStatus.running);
    }
    if (running.endsAt != null && running.endsAt!.isAfter(now)) {
      // Still running: re-schedule the alarm (it may have been
      // lost when the app was killed) and resume the display.
      await _scheduleAlarm(
        running.endsAt!,
        phase == FocusPhase.focus
            ? GardenNotificationCopy.focusDone.title
            : GardenNotificationCopy.breakDone.title,
        phase == FocusPhase.focus
            ? GardenNotificationCopy.focusDone.body
            : GardenNotificationCopy.breakDone.body,
        payload: phase == FocusPhase.focus
            ? 'focus_alarm:focus'
            : 'focus_alarm:break',
      );
      return base.copyWith(status: FocusTimerStatus.running);
    }
    // The phase ended while the app was closed: the alarm fired,
    // so the session counts as complete with its planned minutes.
    await _repo.finishSession(
      running.id,
      status: 'complete',
      realMinutes: running.plannedMinutes,
      endedAt: running.endsAt,
    );
    await _cancelAlarm();
    if (phase == FocusPhase.focus) {
      final cycle = settings.cycleCompleted + 1;
      final saved = await _repo.saveSettings(
        settings.copyWith(cycleCompleted: cycle),
      );
      final next = nextPhaseAfterFocus(
        completedFocusInCycle: cycle,
        sessionsBeforeLong: settings.sessionsBeforeLong,
      );
      final fresh = await _loadStats(base.copyWith(settings: saved));
      return fresh.copyWith(
        phase: FocusPhase.idle,
        status: FocusTimerStatus.idle,
        clearStartedAt: true,
        clearEndsAt: true,
        clearSessionDbId: true,
        pendingBreak: true,
        pendingLongBreak: next == FocusPhase.longBreak,
      );
    }
    if (phase == FocusPhase.longBreak) {
      final saved = await _repo.saveSettings(
        settings.copyWith(cycleCompleted: 0),
      );
      return (await _loadStats(base.copyWith(settings: saved))).copyWith(
        phase: FocusPhase.idle,
        status: FocusTimerStatus.idle,
        clearStartedAt: true,
        clearEndsAt: true,
        clearSessionDbId: true,
      );
    }
    return (await _loadStats(base)).copyWith(
      phase: FocusPhase.idle,
      status: FocusTimerStatus.idle,
      clearStartedAt: true,
      clearEndsAt: true,
      clearSessionDbId: true,
    );
  }

  Future<FocusTimerState> _loadStats(FocusTimerState base) async {
    final week = await _repo.last7Days();
    final grove = await _repo.groveStats();
    return base.copyWith(
      todaySessions: await _repo.focusSessionsToday(),
      todayMinutes: await _repo.focusMinutesForDay(dayEpoch(DateTime.now())),
      streak: await _repo.focusStreak(),
      sessions: await _repo.listSessions(),
      weekStats: week,
      weekTotalMinutes: week.fold<int>(0, (sum, d) => sum + d.minutes),
      bestDayMinutes: week.isEmpty
          ? 0
          : week.map((d) => d.minutes).reduce((a, b) => a > b ? a : b),
      groveTrees: grove.plantedTrees,
      groveMinutes: grove.totalMinutes,
      recentInterruptions: await _repo.recentInterruptions(),
      monthStats: await _repo.rangeStats(30),
      perTaskStats: await _repo.perTaskStats(),
      perPurposeStats: await _repo.perPurposeStats(),
    );
  }

  // ---------- Task + mode (idle only) ----------

  void selectTask(TaskItem? task) {
    if (!state.isIdle) return;
    if (task == null) {
      state = state.copyWith(clearTask: true);
      return;
    }
    state = state.copyWith(
      taskId: task.id,
      taskTitle: task.title,
      taskProjectId: task.projectId,
      taskGoalId: task.goalId,
    );
  }

  Future<void> setMode(FocusMode mode) async {
    if (!state.isIdle) return;
    final saved = await _repo.saveSettings(state.settings.copyWith(mode: mode));
    state = state.copyWith(settings: saved);
  }

  /// Picks what the next Pomodoro is for (idle only, like mode)
  /// and persists it as the default, so the choice survives an
  /// app restart and the following sessions keep the purpose
  /// until the user changes it. A custom [label] is stored only
  /// for [PomodoroPurpose.custom].
  Future<void> setPurpose(PomodoroPurpose purpose, {String? label}) async {
    if (!state.isIdle) return;
    final normalized = normalizePurposeLabel(purpose, label);
    // Dynamic rhythm: picking a purpose applies its preset
    // (classic 25/5/15×4 for study/work/exercise/…), unless the
    // user has a custom rhythm — custom intervals are never
    // silently overwritten.
    final current = state.settings;
    final isPresetRhythm =
        matchingPreset(
          focusMinutes: current.focusMinutes,
          shortBreakMinutes: current.shortBreakMinutes,
          longBreakMinutes: current.longBreakMinutes,
          sessionsBeforeLong: current.sessionsBeforeLong,
        ) !=
        null;
    final preset = purposePreset(purpose);
    final saved = await _repo.saveSettings(
      current.copyWith(
        defaultPurpose: purpose,
        defaultPurposeLabel: normalized,
        clearDefaultPurposeLabel: normalized == null,
        focusMinutes: isPresetRhythm ? preset.focusMinutes : null,
        shortBreakMinutes: isPresetRhythm ? preset.shortBreakMinutes : null,
        longBreakMinutes: isPresetRhythm ? preset.longBreakMinutes : null,
        sessionsBeforeLong: isPresetRhythm ? preset.sessionsBeforeLong : null,
      ),
    );
    state = state.copyWith(
      settings: saved,
      purpose: purpose,
      purposeLabel: normalized,
      clearPurposeLabel: normalized == null,
    );
  }

  // ---------- Start ----------

  Future<void> startFocus() async {
    if (!state.isIdle) return;
    final settings = state.settings;
    final now = DateTime.now();
    final endsAt = now.add(Duration(minutes: settings.focusMinutes));
    final id = await _repo.startSession(
      type: 'focus',
      phase: FocusPhase.focus,
      taskId: state.taskId,
      projectId: state.taskProjectId,
      goalId: state.taskGoalId,
      taskTitleSnapshot: state.taskTitle,
      purpose: state.purpose,
      purposeLabel: state.purposeLabel,
      plannedMinutes: settings.focusMinutes,
      endsAt: endsAt,
      startedAt: now,
    );
    await _scheduleAlarm(
      endsAt,
      GardenNotificationCopy.focusDone.title,
      state.taskTitle == null
          ? GardenNotificationCopy.focusDone.body
          : _ref.read(appStringsProvider).ffFocusDoneTaskBody(state.taskTitle!),
      payload: 'focus_alarm:focus',
    );
    state = state.copyWith(
      phase: FocusPhase.focus,
      status: FocusTimerStatus.running,
      startedAt: now,
      endsAt: endsAt,
      plannedMinutes: settings.focusMinutes,
      sessionDbId: id,
      pendingBreak: false,
      pendingLongBreak: false,
      currentInterruptions: const [],
      leftAppDuringFocus: false,
    );
  }

  Future<void> startBreak() async {
    if (!state.isIdle || !state.pendingBreak) return;
    final settings = state.settings;
    final isLong = state.pendingLongBreak;
    final minutes = isLong
        ? settings.longBreakMinutes
        : settings.shortBreakMinutes;
    final phase = isLong ? FocusPhase.longBreak : FocusPhase.shortBreak;
    final now = DateTime.now();
    final endsAt = now.add(Duration(minutes: minutes));
    final id = await _repo.startSession(
      type: 'break',
      phase: phase,
      taskId: state.taskId,
      projectId: state.taskProjectId,
      goalId: state.taskGoalId,
      taskTitleSnapshot: state.taskTitle,
      purpose: state.purpose,
      purposeLabel: state.purposeLabel,
      plannedMinutes: minutes,
      endsAt: endsAt,
      startedAt: now,
    );
    await _scheduleAlarm(
      endsAt,
      GardenNotificationCopy.breakDone.title,
      GardenNotificationCopy.breakDone.body,
      payload: 'focus_alarm:break',
    );
    state = state.copyWith(
      phase: phase,
      status: FocusTimerStatus.running,
      startedAt: now,
      endsAt: endsAt,
      plannedMinutes: minutes,
      sessionDbId: id,
      pendingBreak: false,
      pendingLongBreak: false,
    );
  }

  Future<void> startFlowFocus() async {
    if (!state.isIdle) return;
    final now = DateTime.now();
    final id = await _repo.startSession(
      type: 'flow',
      phase: FocusPhase.flowFocus,
      taskId: state.taskId,
      projectId: state.taskProjectId,
      goalId: state.taskGoalId,
      taskTitleSnapshot: state.taskTitle,
      purpose: state.purpose,
      purposeLabel: state.purposeLabel,
      plannedMinutes: 0,
      startedAt: now,
    );
    state = state.copyWith(
      phase: FocusPhase.flowFocus,
      status: FocusTimerStatus.running,
      startedAt: now,
      clearEndsAt: true,
      plannedMinutes: 0,
      sessionDbId: id,
      pendingBreak: false,
      pendingLongBreak: false,
    );
  }

  /// Ends a Flow focus phase to take a break: the earned budget
  /// (5 min per 25 min of focus) becomes a countdown break.
  /// With no budget earned yet, the session just ends.
  Future<void> takeFlowBreak() async {
    if (state.phase != FocusPhase.flowFocus || state.sessionDbId == null) {
      return;
    }
    final now = DateTime.now();
    final elapsedMinutes = state.elapsedSecondsAt(now) ~/ 60;
    await _repo.finishSession(
      state.sessionDbId!,
      status: 'complete',
      realMinutes: elapsedMinutes,
      endedAt: now,
    );
    final budget = flowBreakBudgetMinutes(
      focusElapsedMinutes: elapsedMinutes,
      focusMinutes: state.settings.focusMinutes,
      shortBreakMinutes: state.settings.shortBreakMinutes,
    );
    final fresh = await _loadStats(state);
    if (budget <= 0) {
      state = fresh.copyWith(
        phase: FocusPhase.idle,
        status: FocusTimerStatus.idle,
        clearStartedAt: true,
        clearSessionDbId: true,
      );
      return;
    }
    final endsAt = now.add(Duration(minutes: budget));
    final id = await _repo.startSession(
      type: 'break',
      phase: FocusPhase.flowBreak,
      taskId: state.taskId,
      projectId: state.taskProjectId,
      goalId: state.taskGoalId,
      taskTitleSnapshot: state.taskTitle,
      purpose: state.purpose,
      purposeLabel: state.purposeLabel,
      plannedMinutes: budget,
      endsAt: endsAt,
      startedAt: now,
    );
    await _scheduleAlarm(
      endsAt,
      GardenNotificationCopy.breakDone.title,
      GardenNotificationCopy.breakDone.body,
      payload: 'focus_alarm:break',
    );
    state = fresh.copyWith(
      phase: FocusPhase.flowBreak,
      status: FocusTimerStatus.running,
      startedAt: now,
      endsAt: endsAt,
      plannedMinutes: budget,
      sessionDbId: id,
    );
  }

  /// Dismisses a pending break (the user chose not to rest now).
  /// A dismissed long break still resets the cycle — the next
  /// focus session starts a fresh cycle.
  Future<void> skipPendingBreak() async {
    if (!state.isIdle || !state.pendingBreak) return;
    var saved = state.settings;
    if (state.pendingLongBreak) {
      saved = await _repo.saveSettings(
        state.settings.copyWith(cycleCompleted: 0),
      );
    }
    state = state.copyWith(
      settings: saved,
      pendingBreak: false,
      pendingLongBreak: false,
    );
  }

  // ---------- Pause / resume / extend ----------

  Future<void> pause() async {
    if (!state.isRunning || state.sessionDbId == null) return;
    final now = DateTime.now();
    if (state.phase == FocusPhase.flowFocus) {
      // Flow counts up: freeze the count-up by storing the elapsed
      // seconds at pause (see the state doc comment).
      final elapsed = state.elapsedSecondsAt(now);
      await _repo.pauseSession(state.sessionDbId!, elapsed);
      state = state.copyWith(
        status: FocusTimerStatus.paused,
        pausedRemainingSeconds: elapsed,
      );
      return;
    }
    final remaining = state.remainingSecondsAt(now);
    await _cancelAlarm();
    await _repo.pauseSession(state.sessionDbId!, remaining);
    state = state.copyWith(
      status: FocusTimerStatus.paused,
      pausedRemainingSeconds: remaining,
    );
  }

  Future<void> resume() async {
    if (!state.isPaused || state.sessionDbId == null) return;
    final now = DateTime.now();
    if (state.phase == FocusPhase.flowFocus) {
      // Shift the start time forward so the count-up continues from
      // the frozen elapsed time, and persist the shift so a later
      // app kill restores the same value.
      final elapsed = state.pausedRemainingSeconds ?? 0;
      final newStart = now.subtract(Duration(seconds: elapsed));
      await _repo.shiftSessionStart(state.sessionDbId!, newStart);
      state = state.copyWith(
        status: FocusTimerStatus.running,
        startedAt: newStart,
        clearPausedRemaining: true,
      );
      return;
    }
    final remaining = state.pausedRemainingSeconds ?? 0;
    final endsAt = now.add(Duration(seconds: remaining));
    await _repo.resumeSession(state.sessionDbId!, endsAt);
    await _scheduleAlarm(
      endsAt,
      state.phase == FocusPhase.focus
          ? GardenNotificationCopy.focusDone.title
          : GardenNotificationCopy.breakDone.title,
      state.phase == FocusPhase.focus
          ? GardenNotificationCopy.focusDone.body
          : GardenNotificationCopy.breakDone.body,
      payload: state.phase == FocusPhase.focus
          ? 'focus_alarm:focus'
          : 'focus_alarm:break',
    );
    state = state.copyWith(
      status: FocusTimerStatus.running,
      endsAt: endsAt,
      clearPausedRemaining: true,
    );
  }

  Future<void> addFiveMinutes() async {
    if (state.sessionDbId == null || state.isIdle) return;
    if (state.phase == FocusPhase.flowFocus) return;
    final newPlanned = state.plannedMinutes + addMinutesStep;
    if (state.isRunning && state.endsAt != null) {
      final newEndsAt = state.endsAt!.add(
        const Duration(minutes: addMinutesStep),
      );
      await _repo.extendSession(
        state.sessionDbId!,
        newPlannedMinutes: newPlanned,
        newEndsAt: newEndsAt,
      );
      await _cancelAlarm();
      await _scheduleAlarm(
        newEndsAt,
        state.phase == FocusPhase.focus
            ? GardenNotificationCopy.focusDone.title
            : GardenNotificationCopy.breakDone.title,
        state.phase == FocusPhase.focus
            ? GardenNotificationCopy.focusDone.body
            : GardenNotificationCopy.breakDone.body,
        payload: state.phase == FocusPhase.focus
            ? 'focus_alarm:focus'
            : 'focus_alarm:break',
      );
      state = state.copyWith(plannedMinutes: newPlanned, endsAt: newEndsAt);
    } else if (state.isPaused) {
      final remaining =
          (state.pausedRemainingSeconds ?? 0) + addMinutesStep * 60;
      await _repo.extendSession(
        state.sessionDbId!,
        newPlannedMinutes: newPlanned,
        newPausedRemaining: remaining,
      );
      state = state.copyWith(
        plannedMinutes: newPlanned,
        pausedRemainingSeconds: remaining,
      );
    }
  }

  // ---------- Finish / skip / complete ----------

  /// Early finish: logs the REAL minutes, not zero (REVIEW.md §4.1).
  /// The cycle does not advance — the session was not completed.
  Future<void> finishEarly() async {
    if (state.sessionDbId == null || state.isIdle) return;
    if (state.phase != FocusPhase.focus &&
        state.phase != FocusPhase.flowFocus) {
      return;
    }
    final now = DateTime.now();
    final realMinutes = state.elapsedSecondsAt(now) ~/ 60;
    await _cancelAlarm();
    await _repo.finishSession(
      state.sessionDbId!,
      status: 'partial',
      realMinutes: realMinutes,
      endedAt: now,
    );
    final fresh = await _loadStats(state);
    state = fresh.copyWith(
      phase: FocusPhase.idle,
      status: FocusTimerStatus.idle,
      clearStartedAt: true,
      clearEndsAt: true,
      clearSessionDbId: true,
    );
  }

  /// Skips the current phase. A skipped focus session logs the real
  /// elapsed minutes but does not advance the cycle; a skipped break
  /// just ends it (a skipped long break still resets the cycle).
  Future<void> skipPhase() async {
    if (state.sessionDbId == null || state.isIdle) return;
    final now = DateTime.now();
    final realMinutes = state.elapsedSecondsAt(now) ~/ 60;
    await _cancelAlarm();
    await _repo.finishSession(
      state.sessionDbId!,
      status: 'skipped',
      realMinutes: realMinutes,
      endedAt: now,
    );
    var fresh = await _loadStats(state);
    if (state.phase == FocusPhase.longBreak) {
      final saved = await _repo.saveSettings(
        state.settings.copyWith(cycleCompleted: 0),
      );
      fresh = fresh.copyWith(settings: saved);
    }
    state = fresh.copyWith(
      phase: FocusPhase.idle,
      status: FocusTimerStatus.idle,
      clearStartedAt: true,
      clearEndsAt: true,
      clearSessionDbId: true,
      pendingBreak: false,
      pendingLongBreak: false,
    );
  }

  /// Called by the page ticker when a countdown phase hits zero.
  /// Idempotent: only completes when the phase is actually running
  /// and its remaining time is 0.
  Future<void> completePhase() async {
    if (!state.isRunning || state.sessionDbId == null) return;
    if (state.isCountdown && state.remainingSecondsAt(DateTime.now()) > 0) {
      return;
    }
    final now = DateTime.now();
    final phase = state.phase;
    final sessionId = state.sessionDbId!;
    if (state.settings.vibrateOnEnd) {
      HapticFeedback.heavyImpact();
    }
    await _cancelAlarm();
    await _repo.finishSession(
      sessionId,
      status: 'complete',
      realMinutes: state.plannedMinutes,
      endedAt: now,
    );
    if (phase == FocusPhase.focus) {
      final cycle = state.settings.cycleCompleted + 1;
      final saved = await _repo.saveSettings(
        state.settings.copyWith(cycleCompleted: cycle),
      );
      final next = nextPhaseAfterFocus(
        completedFocusInCycle: cycle,
        sessionsBeforeLong: state.settings.sessionsBeforeLong,
      );
      final fresh = await _loadStats(state.copyWith(settings: saved));
      state = fresh.copyWith(
        phase: FocusPhase.idle,
        status: FocusTimerStatus.idle,
        clearStartedAt: true,
        clearEndsAt: true,
        clearSessionDbId: true,
        pendingBreak: true,
        pendingLongBreak: next == FocusPhase.longBreak,
      );
      if (saved.autoStartBreak) {
        await startBreak();
      }
      return;
    }
    if (phase == FocusPhase.shortBreak ||
        phase == FocusPhase.longBreak ||
        phase == FocusPhase.flowBreak) {
      var saved = state.settings;
      if (phase == FocusPhase.longBreak) {
        saved = await _repo.saveSettings(
          state.settings.copyWith(cycleCompleted: 0),
        );
      }
      final fresh = await _loadStats(state.copyWith(settings: saved));
      state = fresh.copyWith(
        phase: FocusPhase.idle,
        status: FocusTimerStatus.idle,
        clearStartedAt: true,
        clearEndsAt: true,
        clearSessionDbId: true,
      );
      if (saved.autoStartFocus) {
        await startFocus();
      }
      return;
    }
  }

  // ---------- Interruptions / void / review / strict ----------

  /// Cirillo capture: write it down, stay on the task. Works
  /// while running or paused; the timer never stops for it.
  Future<void> logInterruption(
    InterruptionKind kind, {
    String note = '',
  }) async {
    if (state.sessionDbId == null || state.isIdle) return;
    final entry = await _repo.addInterruption(
      sessionId: state.sessionDbId!,
      kind: kind,
      note: note,
    );
    state = state.copyWith(
      currentInterruptions: [...state.currentInterruptions, entry],
      recentInterruptions: [entry, ...state.recentInterruptions],
    );
  }

  /// Void the current pomodoro (classic rule: an abandoned
  /// pomodoro does not count). Real minutes are kept for honesty,
  /// the cycle does not advance, the reason is recorded.
  Future<void> voidSession(VoidReason reason, {String note = ''}) async {
    if (state.sessionDbId == null || state.isIdle) return;
    final now = DateTime.now();
    final realMinutes = state.elapsedSecondsAt(now) ~/ 60;
    await _cancelAlarm();
    await _repo.finishSession(
      state.sessionDbId!,
      status: 'voided',
      realMinutes: realMinutes,
      endedAt: now,
      voidReason: reason.name,
      note: note.trim().isEmpty ? null : note.trim(),
    );
    final fresh = await _loadStats(state);
    state = fresh.copyWith(
      phase: FocusPhase.idle,
      status: FocusTimerStatus.idle,
      clearStartedAt: true,
      clearEndsAt: true,
      clearSessionDbId: true,
      pendingBreak: false,
      pendingLongBreak: false,
      currentInterruptions: const [],
      leftAppDuringFocus: false,
    );
  }

  /// Early finish with the review note (what got done / what
  /// pulled you away). Same partial accounting as finishEarly.
  Future<void> finishEarlyWithReview(String note) async {
    if (state.sessionDbId == null || state.isIdle) return;
    if (state.phase != FocusPhase.focus &&
        state.phase != FocusPhase.flowFocus) {
      return;
    }
    final now = DateTime.now();
    final realMinutes = state.elapsedSecondsAt(now) ~/ 60;
    await _cancelAlarm();
    await _repo.finishSession(
      state.sessionDbId!,
      status: 'partial',
      realMinutes: realMinutes,
      endedAt: now,
      note: note.trim().isEmpty ? null : note.trim(),
    );
    final fresh = await _loadStats(state);
    state = fresh.copyWith(
      phase: FocusPhase.idle,
      status: FocusTimerStatus.idle,
      clearStartedAt: true,
      clearEndsAt: true,
      clearSessionDbId: true,
      currentInterruptions: const [],
      leftAppDuringFocus: false,
    );
  }

  /// Review note on any finished session (history edit).
  Future<void> setSessionNote(String id, String note) async {
    final session = await _repo.getSession(id);
    if (session == null) return;
    await _repo.finishSession(
      id,
      status: session.status,
      realMinutes: session.realMinutes ?? 0,
      endedAt: session.endedAt,
      note: note.trim(),
    );
    await refresh();
  }

  /// Strict mode hook from the page lifecycle: the app went to
  /// background during a running focus phase. Logged once per
  /// leave as an external interruption; returns true when the
  /// page should warn on return.
  Future<bool> onAppBackgrounded() async {
    if (!state.settings.strictMode) return false;
    if (!state.isRunning ||
        (state.phase != FocusPhase.focus &&
            state.phase != FocusPhase.flowFocus)) {
      return false;
    }
    await logInterruption(InterruptionKind.external, note: 'strict:leave');
    state = state.copyWith(leftAppDuringFocus: true);
    return true;
  }

  void acknowledgeLeftApp() {
    if (state.leftAppDuringFocus) {
      state = state.copyWith(leftAppDuringFocus: false);
    }
  }

  /// Apply a one-tap rhythm preset (idle only, like mode).
  Future<void> applyPreset(FocusPreset preset) async {
    if (!state.isIdle) return;
    final saved = await _repo.saveSettings(
      state.settings.copyWith(
        focusMinutes: preset.focusMinutes,
        shortBreakMinutes: preset.shortBreakMinutes,
        longBreakMinutes: preset.longBreakMinutes,
        sessionsBeforeLong: preset.sessionsBeforeLong,
      ),
    );
    state = state.copyWith(settings: saved);
  }

  // ---------- History ----------

  Future<void> deleteSession(String id) async {
    await _repo.deleteSession(id);
    await refresh();
  }

  /// Undo for [deleteSession].
  Future<void> restoreSession(String id) async {
    await _repo.restoreSession(id);
    await refresh();
  }

  Future<void> saveSettings(FocusSettings settings) async {
    final saved = await _repo.saveSettings(settings);
    state = state.copyWith(settings: saved);
  }
}

final focusControllerProvider =
    StateNotifierProvider<FocusController, FocusTimerState>(
      (ref) => FocusController(ref),
    );
