import 'package:drift/drift.dart';

import '../../data/database/app_database.dart';
import '../coach/capacity.dart';
import '../coach/coach_models.dart';
import '../coach/coach_thresholds.dart';
import '../goals/goal_horizons.dart';
import '../logic/dates.dart';
import '../logic/habit_logic.dart';
import '../../features/coach/coach_repository.dart';
import '../../features/fitness/fitness_repository.dart';
import '../../features/goals/goal_repository.dart';
import '../../features/habits/habit_repository.dart';
import '../../features/learning/learning_repository.dart';
import '../../features/nutrition/nutrition_repository.dart';
import '../../features/quit/quit_repository.dart';
import '../../features/tasks/task_models.dart';
import '../../features/tasks/task_repository.dart';
import 'user_context.dart';

/// Builds the ONE [UserContext] every coach reads (Super Core,
/// Phase A).
///
/// The builder reads from the real repositories — never from the UI
/// and never from a second copy of the data. It is the only place
/// that knows how a [TaskItem] becomes a [CoachTaskInput] or how a
/// goal's live progress is computed, so the central coach and the
/// specialists can never disagree about the same day again.
///
/// Phase A note: the central coach and the specialists still build
/// their own old snapshots (`CoachData` / `SpecialistData`) and keep
/// working untouched. This builder runs alongside them; the
/// migration of the coaches to [UserContext] is Phase D.
class UserContextBuilder {
  UserContextBuilder(this._db);

  final AppDatabase _db;

  /// Builds the snapshot for [now] (defaults to right now).
  /// Every section is read from real rows; an empty module yields
  /// an empty section, never invented numbers.
  Future<UserContext> build({
    DateTime? now,
    CoachThresholds? thresholds,
  }) async {
    final moment = now ?? DateTime.now();
    final today = dayEpoch(moment);
    final weekStart = today - 6;
    final th = thresholds ?? const CoachThresholds();

    final profile = await _db.getLocalProfile();
    final wakeTime = profile?.wakeTime ?? '07:00';
    final sleepTime = profile?.sleepTime ?? '23:00';
    final capacity = dailyCapacityMinutes(
      wakeTime: wakeTime,
      sleepTime: sleepTime,
      thresholds: th,
    );

    final tasks = await TaskRepository(_db).listTasks();
    final allTaskInputs = tasks.map(_toCoachTask).toList();
    final todayTaskInputs = tasks
        .where((t) => t.dueAt != null && isSameDay(t.dueAt!, moment))
        .map(_toCoachTask)
        .toList();

    final habitRepo = HabitRepository(_db);
    final habitItems = await habitRepo.listHabits();
    final habitContexts = <HabitContextItem>[];
    for (final habit in habitItems) {
      final checked = await habitRepo.checkedDays(habit.id);
      habitContexts.add(
        HabitContextItem(
          id: habit.id,
          title: habit.title,
          domain: habit.domain,
          targetPerWeek: habit.targetPerWeek,
          streak: currentStreak(checked, now: moment),
          checkedDays: checked,
          todayDone: checked.contains(today),
          weeklyFraction: weeklyProgress(
            checkedDays: checked,
            targetPerWeek: habit.targetPerWeek,
            now: moment,
          ),
        ),
      );
    }

    final goalRepo = GoalRepository(_db);
    final goalItems = await goalRepo.listGoals();
    final goalContexts = <GoalContextItem>[];
    for (final goal in goalItems) {
      final progress = await goalRepo.progressFor(goal.id);
      final milestones = await goalRepo.listMilestones(goal.id);
      goalContexts.add(
        GoalContextItem(
          id: goal.id,
          title: goal.title,
          horizon: goal.horizon,
          parentId: goal.parentId,
          domain: goal.domain,
          targetDate: goal.targetDate,
          milestones: milestones,
          totalTasks: progress.totalTasks,
          completedTasks: progress.completedTasks,
          progressFraction: aggregateGoalProgress(
            milestones: milestones,
            totalTasks: progress.totalTasks,
            completedTasks: progress.completedTasks,
          ),
          childIds: goalItems
              .where((g) => g.parentId == goal.id)
              .map((g) => g.id)
              .toList(),
        ),
      );
    }

    final learningRepo = LearningRepository(_db);
    final paths = await learningRepo.listPaths();
    final due = await learningRepo.dueReviews(moment);
    final dueByTitle = <String, int>{};
    for (final review in due) {
      dueByTitle[review.pathTitle] =
          (dueByTitle[review.pathTitle] ?? 0) + 1;
    }
    final studyMinutes = await _studyMinutesByPath(weekStart);
    final learningContexts = <LearningContextItem>[];
    for (final path in paths) {
      final steps = await learningRepo.listSteps(path.id);
      learningContexts.add(
        LearningContextItem(
          pathId: path.id,
          title: path.title,
          domain: path.domain,
          stepsTotal: steps.length,
          stepsDone: steps.where((s) => s.completed).length,
          dueReviews: dueByTitle[path.title] ?? 0,
          studyMinutesLast7: studyMinutes[path.id] ?? 0,
        ),
      );
    }

    final quits = await QuitRepository(_db).quitCoachInputs(moment);

    final nutritionRepo = NutritionRepository(_db);
    final totals = await nutritionRepo.dailyTotals(today);
    final waterMl = await nutritionRepo.waterToday(today);
    final targets = await nutritionRepo.targets();
    final latestWeight = await nutritionRepo.latestWeight();
    final recentWeights =
        await nutritionRepo.listWeightLogs(sinceDayEpoch: weekStart);
    final weightAverage = recentWeights.length >= 2
        ? recentWeights.map((w) => w.weightKg).reduce((a, b) => a + b) /
            recentWeights.length
        : null;
    final nutrition = NutritionContext(
      kcalToday: totals.kcal,
      proteinToday: totals.protein,
      carbsToday: totals.carbs,
      fatToday: totals.fat,
      waterMlToday: waterMl,
      waterTargetMl: targets.waterMl,
      latestWeightKg: latestWeight?.weightKg,
      weight7DayAverageKg: weightAverage,
      foodLogsToday: totals.logCount,
      hasTargets:
          targets.hasCalorieTarget || targets.hasMacroTargets,
    );

    final fitnessRepo = FitnessRepository(_db);
    final activeRoutine = await fitnessRepo.activeRoutine();
    final sessions = await fitnessRepo.listSessions(limit: 50);
    final recentSessions = sessions
        .where(
          (s) =>
              s.isFinished && dayEpoch(s.startedAt) >= weekStart,
        )
        .toList();
    final fitness = FitnessContext(
      workoutsLast7: recentSessions.length,
      setsLast7: recentSessions.fold<int>(
        0,
        (sum, s) => sum + s.workingSetCount,
      ),
      activeRoutineName: activeRoutine?.name,
      lastWorkoutAt: recentSessions.isEmpty
          ? null
          : recentSessions
              .map((s) => s.startedAt)
              .reduce((a, b) => a.isAfter(b) ? a : b),
    );

    final coachRepo = CoachRepository(_db);
    final sessionsHeld = await coachRepo.sessionsHeldLast7Days();
    final feedbackCounts = await coachRepo.feedbackCountsLast7Days();
    final followUps = await _followUpsDue(today);
    final briefings = await _briefingCountLast7(weekStart);
    final coach = CoachHistoryContext(
      sessionsHeldThisWeek: sessionsHeld,
      suggestionsAcceptedLast7: feedbackCounts.accepted,
      suggestionsDismissedLast7: feedbackCounts.dismissed,
      followUpsDue: followUps,
      briefingsLast7: briefings,
    );

    return UserContext(
      now: moment,
      todayEpoch: today,
      wakeTime: wakeTime,
      sleepTime: sleepTime,
      dailyCapacityMinutes: capacity,
      allTasks: allTaskInputs,
      todayTasks: todayTaskInputs,
      habits: habitContexts,
      goals: goalContexts,
      learning: learningContexts,
      quits: quits,
      nutrition: nutrition,
      fitness: fitness,
      coach: coach,
    );
  }

  CoachTaskInput _toCoachTask(TaskItem task) {
    return CoachTaskInput(
      dueDayEpoch: task.dueAt == null ? null : dayEpoch(task.dueAt!),
      completed: task.completed,
      completedDayEpoch:
          task.completedAt == null ? null : dayEpoch(task.completedAt!),
      estimatedMinutes: task.estimatedMinutes,
      createdDayEpoch: dayEpoch(task.createdAt),
      projectId: task.projectId,
    );
  }

  /// Study minutes in the last 7 days, by learning path.
  Future<Map<String, int>> _studyMinutesByPath(int weekStart) async {
    final rows = await _db
        .customSelect(
          'SELECT path_id, COALESCE(SUM(minutes), 0) AS m '
          'FROM study_logs WHERE day_epoch >= ? GROUP BY path_id',
          variables: [Variable.withInt(weekStart)],
        )
        .get();
    return {
      for (final row in rows)
        row.read<String>('path_id'): row.read<int>('m'),
    };
  }

  /// Pending follow-ups whose due day is today or earlier.
  /// Empty in Phase A (follow-ups are written from Phase D on) —
  /// the table is read anyway so the context is complete.
  Future<List<CoachFollowUpItem>> _followUpsDue(int today) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM coach_follow_ups '
          "WHERE status = 'pending' AND due_day <= ? "
          'ORDER BY due_day ASC',
          variables: [Variable.withInt(today)],
        )
        .get();
    return rows
        .map(
          (row) => CoachFollowUpItem(
            id: row.read<String>('id'),
            suggestionKey: row.read<String>('suggestion_key'),
            dueDayEpoch: row.read<int>('due_day'),
            status: row.read<String>('status'),
            nextAction: row.readNullable<String>('next_action'),
          ),
        )
        .toList();
  }

  /// Head Coach briefings stored in the last 7 days.
  Future<int> _briefingCountLast7(int weekStart) async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM coach_briefings '
          'WHERE day_epoch >= ?',
          variables: [Variable.withInt(weekStart)],
        )
        .getSingle();
    return row.read<int>('c');
  }
}
