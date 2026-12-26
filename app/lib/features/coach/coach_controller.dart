import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/coach/coach_models.dart';
import '../../core/coach/coach_thresholds.dart';
import '../../core/coach/rules.dart';
import '../../core/coach/sessions.dart';
import '../../core/coach/weekly_report.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/logic/dates.dart';
import '../../core/settings/app_settings.dart';
import '../../data/database/app_database.dart';
import '../habits/habits_controller.dart';
import '../quit/quit_controller.dart';
import '../quit/quit_repository.dart';
import '../tasks/task_models.dart';
import '../tasks/tasks_controller.dart';
import 'coach_repository.dart';

/// Which section of the coach tab is shown: 0 = session,
/// 1 = goals, 2 = weekly report. The dashboard goals card sets
/// this to 1 before switching to the coach tab.
final selectedCoachSectionProvider = StateProvider<int>((ref) => 0);

final coachRepositoryProvider = Provider<CoachRepository>((ref) {
  return CoachRepository(ref.watch(appDatabaseProvider));
});

/// Everything the coach tab renders, from real data only.
class CoachState {
  const CoachState({
    required this.data,
    required this.suggestions,
    required this.feedback,
    required this.morning,
    required this.midday,
    required this.evening,
    required this.report,
    required this.thresholds,
  });

  final CoachData data;

  /// Suggestions not yet answered today (dismissed ones are hidden
  /// until tomorrow).
  final List<CoachSuggestion> suggestions;

  /// Today's answers, by suggestion key.
  final Map<String, String> feedback;

  final CoachSessionDraft morning;
  final CoachSessionDraft midday;
  final CoachSessionDraft evening;
  final WeeklyReport report;
  final CoachThresholds thresholds;
}

/// Loads the coach snapshot, evaluates the rules, and persists
/// session history + suggestion feedback.
class CoachController extends StateNotifier<AsyncValue<CoachState>> {
  CoachController(this._ref) : super(const AsyncValue.loading()) {
    _ref.listen(tasksControllerProvider, (_, __) => refresh());
    _ref.listen(habitsControllerProvider, (_, __) => refresh());
    _ref.listen(settingsControllerProvider, (_, __) => refresh());
    _ref.listen(quitControllerProvider, (_, __) => refresh());
    _ref.listen(appLanguageProvider, (_, __) => refresh());
    refresh();
  }

  final Ref _ref;

  CoachThresholds get _thresholds {
    final s = _ref.read(settingsControllerProvider);
    return CoachThresholds(
      overloadBufferPercent: s.coachBufferPercent,
      mealsMinutes: s.coachMealsMinutes,
      commuteMinutes: s.coachCommuteMinutes,
      overdueDays: s.coachOverdueDays,
      habitRiskDays: s.coachHabitRiskDays,
    ).clamped();
  }

  Future<void> refresh() async {
    try {
      state = const AsyncValue.loading();
      state = AsyncValue.data(await _buildState());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<CoachState> _buildState() async {
    final db = _ref.read(appDatabaseProvider);
    final repo = _ref.read(coachRepositoryProvider);
    final thresholds = _thresholds;
    final now = DateTime.now();

    final tasksValue = _ref.read(tasksControllerProvider).valueOrNull;
    final habitsValue = _ref.read(habitsControllerProvider).valueOrNull;
    final tasks = tasksValue?.tasks ?? const [];
    final habits = habitsValue ?? const [];

    final profile = await db.getLocalProfile();
    final quitRepo = QuitRepository(db);
    final quitInputs = await quitRepo.quitCoachInputs(now);
    final data = CoachData(
      now: now,
      todayTasks: tasks
          .where((t) => t.dueAt != null && isSameDay(t.dueAt!, now))
          .map(_toCoachTask)
          .toList(),
      allTasks: tasks.map(_toCoachTask).toList(),
      habits: habits
          .map(
            (p) => CoachHabitInput(
              title: p.habit.title,
              streak: p.streak,
              checkedDays: p.checkedDays,
            ),
          )
          .toList(),
      wakeTime: profile?.wakeTime ?? '07:00',
      sleepTime: profile?.sleepTime ?? '23:00',
      sessionsHeldThisWeek: await repo.sessionsHeldLast7Days(),
      quits: quitInputs,
    );

    final strings = _ref.read(appStringsProvider);
    final allSuggestions = evaluateCoachRules(data, thresholds, strings);
    final feedback = <String, String>{};
    final visible = <CoachSuggestion>[];
    for (final s in allSuggestions) {
      final answer = await repo.feedbackForToday(s.key);
      if (answer != null) {
        feedback[s.key] = answer;
      } else {
        visible.add(s);
      }
    }

    final today = dayEpoch(now);
    final weekStart = today - 6;
    final createdLast7 = tasks
        .where((t) => dayEpoch(t.createdAt) >= weekStart)
        .length;
    final completedLast7 = tasks
        .where(
          (t) => t.completedAt != null && dayEpoch(t.completedAt!) >= weekStart,
        )
        .length;
    final overdueNow = tasks
        .where(
          (t) => !t.completed && t.dueAt != null && dayEpoch(t.dueAt!) < today,
        )
        .length;
    var checkInsLast7 = 0;
    var streaksActive = 0;
    for (final p in habits) {
      checkInsLast7 += p.checkedDays.where((d) => d >= weekStart).length;
      if (p.streak > 0) streaksActive++;
    }
    final counts = await repo.feedbackCountsLast7Days();
    final quitCounts = await quitRepo.weeklyQuitCounts(now);

    return CoachState(
      data: data,
      suggestions: visible,
      feedback: feedback,
      morning: buildMorningSession(data, thresholds, visible, strings),
      midday: buildMiddaySession(data, thresholds, visible, strings),
      evening: buildEveningSession(data, thresholds, visible, strings),
      report: buildWeeklyReport(
        now: now,
        tasksCreated: createdLast7,
        tasksCompleted: completedLast7,
        tasksOverdueNow: overdueNow,
        habitCheckIns: checkInsLast7,
        habitsWithStreak: streaksActive,
        sessionsHeld: data.sessionsHeldThisWeek,
        suggestionsAccepted: counts.accepted,
        suggestionsDismissed: counts.dismissed,
        quitSlipsLast7: quitCounts.slips,
        quitUrgesLast7: quitCounts.urges,
        quitMilestonesLast7: quitCounts.milestones,
      ),
      thresholds: thresholds,
    );
  }

  CoachTaskInput _toCoachTask(TaskItem task) {
    return CoachTaskInput(
      dueDayEpoch: task.dueAt == null ? null : dayEpoch(task.dueAt!),
      completed: task.completed,
      completedDayEpoch: task.completedAt == null
          ? null
          : dayEpoch(task.completedAt!),
      estimatedMinutes: task.estimatedMinutes,
      createdDayEpoch: dayEpoch(task.createdAt),
    );
  }

  /// Records that the user opened a session today (once per day per
  /// type — the repository is idempotent).
  Future<void> recordSession(String type) async {
    final value = state.valueOrNull;
    if (value == null) return;
    final draft = switch (type) {
      'morning' => value.morning,
      'midday' => value.midday,
      _ => value.evening,
    };
    final summary = draft.lines
        .map((l) => '${l.label}: ${l.value}')
        .join(' | ');
    await _ref.read(coachRepositoryProvider).recordSession(type, summary);
  }

  /// The user accepted a suggestion: remember it (for the weekly
  /// report) and hide it for the rest of today.
  Future<void> acceptSuggestion(CoachSuggestion suggestion) async {
    await _ref
        .read(coachRepositoryProvider)
        .recordFeedback(suggestion.key, action: 'accepted');
    await refresh();
  }

  /// The user dismissed a suggestion: remember it and do not show
  /// the same suggestion again today. Returns the answer it
  /// overwrote (for Undo), or null when there was none.
  Future<String?> dismissSuggestion(CoachSuggestion suggestion) async {
    final repo = _ref.read(coachRepositoryProvider);
    final previous = await repo.feedbackForToday(suggestion.key);
    await repo.recordFeedback(suggestion.key, action: 'dismissed');
    await refresh();
    return previous;
  }

  /// Undo for [dismissSuggestion]: the suggestion can show again
  /// today (or its previous answer is restored).
  Future<void> undoDismissSuggestion(
    CoachSuggestion suggestion, {
    required String? previousAction,
  }) async {
    await _ref
        .read(coachRepositoryProvider)
        .restoreFeedbackToday(suggestion.key, previousAction: previousAction);
    await refresh();
  }
}

final coachControllerProvider =
    StateNotifierProvider<CoachController, AsyncValue<CoachState>>(
      (ref) => CoachController(ref),
    );
