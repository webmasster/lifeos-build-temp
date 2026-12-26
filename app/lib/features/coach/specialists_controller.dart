import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/coach/coach_models.dart';
import '../../core/coach/coach_thresholds.dart';
import '../../core/coach/specialists.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/logic/dates.dart';
import '../../core/settings/app_settings.dart';
import '../../data/database/app_database.dart';
import '../coach/coach_controller.dart';
import '../habits/habits_controller.dart';
import '../learning/learning_controller.dart';
import '../tasks/tasks_controller.dart';

/// Everything the specialist-coaches section renders.
class SpecialistsState {
  const SpecialistsState({required this.results, required this.feedback});

  final List<SpecialistCoachResult> results;

  /// Today's answers, by suggestion key.
  final Map<String, String> feedback;
}

/// Evaluates the eight specialist coaches over real data and
/// persists their suggestion feedback (reusing the Phase 3
/// suggestion_feedback table, keyed by suggestion key + day).
class SpecialistsController
    extends StateNotifier<AsyncValue<SpecialistsState>> {
  SpecialistsController(this._ref) : super(const AsyncValue.loading()) {
    _ref.listen(tasksControllerProvider, (_, __) => refresh());
    _ref.listen(habitsControllerProvider, (_, __) => refresh());
    _ref.listen(learningControllerProvider, (_, __) => refresh());
    _ref.listen(settingsControllerProvider, (_, __) => refresh());
    _ref.listen(appLanguageProvider, (_, __) => refresh());
    refresh();
  }

  final Ref _ref;

  Future<void> refresh() async {
    try {
      state = const AsyncValue.loading();
      state = AsyncValue.data(await _buildState());
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<SpecialistsState> _buildState() async {
    final db = _ref.read(appDatabaseProvider);
    final repo = _ref.read(coachRepositoryProvider);
    final learningRepo = _ref.read(learningRepositoryProvider);
    final settings = _ref.read(settingsControllerProvider);
    final thresholds = CoachThresholds(
      overloadBufferPercent: settings.coachBufferPercent,
      mealsMinutes: settings.coachMealsMinutes,
      commuteMinutes: settings.coachCommuteMinutes,
      overdueDays: settings.coachOverdueDays,
      habitRiskDays: settings.coachHabitRiskDays,
    ).clamped();
    final now = DateTime.now();
    final today = dayEpoch(now);

    final tasksValue = _ref.read(tasksControllerProvider).valueOrNull;
    final habitsValue = _ref.read(habitsControllerProvider).valueOrNull;
    final tasks = tasksValue?.tasks ?? const [];
    final projects = tasksValue?.projects ?? const [];
    final habits = habitsValue ?? const [];

    CoachTaskInput toInput(dynamic t) => CoachTaskInput(
      dueDayEpoch: t.dueAt == null ? null : dayEpoch(t.dueAt!),
      completed: t.completed,
      completedDayEpoch: t.completedAt == null
          ? null
          : dayEpoch(t.completedAt!),
      estimatedMinutes: t.estimatedMinutes,
      createdDayEpoch: dayEpoch(t.createdAt),
      projectId: t.projectId,
    );

    final projectInputs = <SpecialistProjectInput>[];
    for (final p in projects) {
      final open = tasks
          .where((t) => !t.completed && t.projectId == p.id)
          .toList();
      final overdue = open
          .where((t) => t.dueAt != null && dayEpoch(t.dueAt!) < today)
          .toList();
      int? oldest;
      for (final t in open) {
        final created = dayEpoch(t.createdAt);
        if (oldest == null || created < oldest) oldest = created;
      }
      projectInputs.add(
        SpecialistProjectInput(
          id: p.id,
          name: p.name,
          openTasks: open.map(toInput).toList(),
          overdueTasks: overdue.map(toInput).toList(),
          oldestOpenDay: oldest,
        ),
      );
    }

    final pathInputs = <SpecialistPathInput>[];
    final learningValue = _ref.read(learningControllerProvider).valueOrNull;
    if (learningValue != null) {
      for (final card in learningValue.reportCards) {
        final dueCount = (await learningRepo.dueReviews(
          now,
        )).where((d) => d.step.pathId == card.path.id).length;
        pathInputs.add(
          SpecialistPathInput(
            id: card.path.id,
            title: card.path.title,
            totalSteps: card.totalSteps,
            completedSteps: card.completedSteps,
            lastActivityDay: await learningRepo.lastActivityDay(card.path.id),
            reviewsDue: dueCount,
            studyDays: await learningRepo.studyDays(card.path.id),
          ),
        );
      }
    }

    final profile = await db.getLocalProfile();
    final data = SpecialistData(
      now: now,
      allTasks: tasks.map(toInput).toList(),
      habits: habits
          .map(
            (p) => CoachHabitInput(
              title: p.habit.title,
              streak: p.streak,
              checkedDays: p.checkedDays,
            ),
          )
          .toList(),
      paths: pathInputs,
      projects: projectInputs,
      wakeTime: profile?.wakeTime ?? '07:00',
      sleepTime: profile?.sleepTime ?? '23:00',
    );

    final allResults = evaluateSpecialistCoaches(
      data,
      thresholds,
      _ref.read(appStringsProvider),
    );
    final feedback = <String, String>{};
    final visible = <SpecialistCoachResult>[];
    for (final r in allResults) {
      final shown = <CoachSuggestion>[];
      for (final s in r.suggestions) {
        final answer = await repo.feedbackForToday(s.key);
        if (answer != null) {
          feedback[s.key] = answer;
        } else {
          shown.add(s);
        }
      }
      visible.add(
        SpecialistCoachResult(
          coach: r.coach,
          suggestions: shown,
          hasData: r.hasData,
        ),
      );
    }
    return SpecialistsState(results: visible, feedback: feedback);
  }

  Future<void> acceptSuggestion(CoachSuggestion suggestion) async {
    await _ref
        .read(coachRepositoryProvider)
        .recordFeedback(suggestion.key, action: 'accepted');
    await refresh();
  }

  Future<void> dismissSuggestion(CoachSuggestion suggestion) async {
    await _ref
        .read(coachRepositoryProvider)
        .recordFeedback(suggestion.key, action: 'dismissed');
    await refresh();
  }
}

final specialistsControllerProvider =
    StateNotifierProvider<SpecialistsController, AsyncValue<SpecialistsState>>(
      (ref) => SpecialistsController(ref),
    );
