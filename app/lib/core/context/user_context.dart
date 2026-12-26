/// The ONE snapshot every coach reads (Super Core, Phase A).
///
/// Today the central coach reads [CoachData] and the specialists
/// read a separate `SpecialistData`, each built from different
/// queries — so two coaches can disagree about the same day. From
/// Phase D on, every coach reads a [UserContext] built once by
/// [UserContextBuilder]: the same tasks, the same habits, the same
/// goals, the same 7-day windows. In Phase A the context is built
/// alongside the old snapshots (which keep working untouched); the
/// migration of the coaches to it is Phase D.
///
/// Everything in here is a plain value computed from real rows.
/// A section is empty when its module has no data — never filled
/// with invented numbers. [isEmpty] is true only when the whole app
/// has no user data at all (fresh install).
library;

import '../coach/coach_models.dart';
import '../goals/goal_horizons.dart';
import 'coach_domain.dart';

/// A goal as the coaches see it: horizon, parent, domain, milestones
/// and live progress (never stored — computed by the builder from
/// milestones + linked tasks via [aggregateGoalProgress]).
class GoalContextItem {
  const GoalContextItem({
    required this.id,
    required this.title,
    this.horizon,
    this.parentId,
    this.domain,
    this.targetDate,
    this.milestones = const [],
    required this.totalTasks,
    required this.completedTasks,
    required this.progressFraction,
    this.childIds = const [],
  });

  final String id;
  final String title;

  /// Null = no horizon chosen yet (pre-v8 goals).
  final GoalHorizon? horizon;

  /// Parent goal id, or null for a root goal.
  final String? parentId;
  final CoachDomain? domain;
  final DateTime? targetDate;
  final List<GoalMilestone> milestones;
  final int totalTasks;
  final int completedTasks;

  /// 0.0–1.0 from [aggregateGoalProgress].
  final double progressFraction;

  /// Direct children (goals whose parentId is this id).
  final List<String> childIds;

  bool get isComplete =>
      (totalTasks > 0 || milestones.isNotEmpty) && progressFraction >= 1.0;
}

/// A habit as the coaches see it, with its explicit domain.
class HabitContextItem {
  const HabitContextItem({
    required this.id,
    required this.title,
    this.domain,
    required this.targetPerWeek,
    required this.streak,
    required this.checkedDays,
    required this.todayDone,
    required this.weeklyFraction,
  });

  final String id;
  final String title;

  /// Null = not classified yet (pre-v8 habits, until Phase D).
  final CoachDomain? domain;
  final int targetPerWeek;
  final int streak;

  /// Day epochs with a check-in.
  final Set<int> checkedDays;
  final bool todayDone;

  /// 0.0–1.0 of this week's target.
  final double weeklyFraction;
}

/// A learning path as the coaches see it.
class LearningContextItem {
  const LearningContextItem({
    required this.pathId,
    required this.title,
    this.domain,
    required this.stepsTotal,
    required this.stepsDone,
    required this.dueReviews,
    required this.studyMinutesLast7,
  });

  final String pathId;
  final String title;

  /// Null = not classified yet (pre-v8 paths, until Phase D).
  final CoachDomain? domain;
  final int stepsTotal;
  final int stepsDone;

  /// Steps due for spaced-repetition review today.
  final int dueReviews;

  /// Study minutes logged in the last 7 days (today included).
  final int studyMinutesLast7;
}

/// Nutrition in the last 7 days, from real logs only.
class NutritionContext {
  const NutritionContext({
    required this.kcalToday,
    required this.proteinToday,
    required this.carbsToday,
    required this.fatToday,
    required this.waterMlToday,
    this.waterTargetMl,
    this.latestWeightKg,
    this.weight7DayAverageKg,
    required this.foodLogsToday,
    required this.hasTargets,
  });

  final double kcalToday;
  final double proteinToday;
  final double carbsToday;
  final double fatToday;

  /// Water logged today, in ml.
  final int waterMlToday;

  /// Daily water target in ml, or null when the user set none.
  final int? waterTargetMl;

  final double? latestWeightKg;

  /// Mean of the weights logged in the last 7 days, or null when
  /// fewer than 2 logs exist (a single log is not a trend).
  final double? weight7DayAverageKg;

  final int foodLogsToday;
  final bool hasTargets;
}

/// Fitness in the last 7 days, from real sessions only.
class FitnessContext {
  const FitnessContext({
    required this.workoutsLast7,
    required this.setsLast7,
    this.activeRoutineName,
    this.lastWorkoutAt,
  });

  /// Finished workout sessions in the last 7 days.
  final int workoutsLast7;

  /// Working sets logged in those sessions.
  final int setsLast7;
  final String? activeRoutineName;
  final DateTime? lastWorkoutAt;
}

/// One pending coach follow-up: a suggestion the user accepted (or
/// ignored) that is due to be checked again.
class CoachFollowUpItem {
  const CoachFollowUpItem({
    required this.id,
    required this.suggestionKey,
    required this.dueDayEpoch,
    required this.status,
    this.nextAction,
  });

  final String id;
  final String suggestionKey;
  final int dueDayEpoch;

  /// 'pending' | 'done' | 'dismissed'.
  final String status;

  /// What the coach will do next (e.g. 'shrink' — offer a smaller
  /// version of the suggestion). Null = not decided yet.
  final String? nextAction;
}

/// Coach history as the coaches see it.
class CoachHistoryContext {
  const CoachHistoryContext({
    required this.sessionsHeldThisWeek,
    required this.suggestionsAcceptedLast7,
    required this.suggestionsDismissedLast7,
    required this.followUpsDue,
    required this.briefingsLast7,
  });

  /// Sessions held in the last 7 days, by type.
  final Map<String, int> sessionsHeldThisWeek;
  final int suggestionsAcceptedLast7;
  final int suggestionsDismissedLast7;

  /// Follow-ups whose due day is today or earlier.
  final List<CoachFollowUpItem> followUpsDue;

  /// Head Coach briefings stored in the last 7 days (0 in Phase A —
  /// briefings are written from Phase D on).
  final int briefingsLast7;
}

/// The unified snapshot. Built by `UserContextBuilder` from the real
/// repositories; read-only for every coach.
class UserContext {
  const UserContext({
    required this.now,
    required this.todayEpoch,
    required this.wakeTime,
    required this.sleepTime,
    required this.dailyCapacityMinutes,
    required this.allTasks,
    required this.todayTasks,
    required this.habits,
    required this.goals,
    required this.learning,
    required this.quits,
    required this.nutrition,
    required this.fitness,
    required this.coach,
  });

  final DateTime now;

  /// Day epoch of [now] (see core/logic/dates.dart).
  final int todayEpoch;

  /// Profile wake/sleep times as 'HH:MM'.
  final String wakeTime;
  final String sleepTime;

  /// Usable minutes today (audit formula), or 0 when unknown.
  final int dailyCapacityMinutes;

  /// All live tasks (for overdue streaks and weekly trends).
  final List<CoachTaskInput> allTasks;

  /// Open + completed tasks due today.
  final List<CoachTaskInput> todayTasks;

  final List<HabitContextItem> habits;
  final List<GoalContextItem> goals;
  final List<LearningContextItem> learning;

  /// Quit-tracker facts (empty when the module has no quits).
  final List<CoachQuitInput> quits;

  final NutritionContext nutrition;
  final FitnessContext fitness;
  final CoachHistoryContext coach;

  /// True when the app holds no user data at all: no tasks, no
  /// habits, no goals, no learning paths, no quits, no food/weight/
  /// water logs and no workouts. A fresh install is empty; a single
  /// check-in makes it non-empty.
  bool get isEmpty =>
      allTasks.isEmpty &&
      habits.isEmpty &&
      goals.isEmpty &&
      learning.isEmpty &&
      quits.isEmpty &&
      nutrition.foodLogsToday == 0 &&
      nutrition.waterMlToday == 0 &&
      nutrition.latestWeightKg == null &&
      fitness.workoutsLast7 == 0 &&
      coach.sessionsHeldThisWeek.isEmpty;

  /// Open tasks that are overdue (due before today, not completed).
  int get overdueOpenTasks => allTasks
      .where(
        (t) =>
            !t.completed &&
            t.dueDayEpoch != null &&
            t.dueDayEpoch! < todayEpoch,
      )
      .length;

  /// Habits with a live streak.
  int get habitsWithStreak =>
      habits.where((h) => h.streak > 0).length;
}
