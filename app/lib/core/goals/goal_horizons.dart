/// Goal horizons, milestones and decomposition (Super Core, Phase A).
///
/// Pure functions only — no database, no UI. Every number a coach or
/// a plan shows about a goal comes from here, so it is unit-tested
/// and can never be invented by a screen.
///
/// A goal's progress is NEVER stored: it is computed from its
/// milestones + linked tasks (see [aggregateGoalProgress]), exactly
/// like Phase 3 computes goal progress from tasks.
library;

import '../l10n/app_locale.dart';
import '../l10n/strings_remnants.dart';

/// The five horizons of the goal system (user brief §2):
/// daily / weekly / monthly / quarterly / yearly.
enum GoalHorizon { daily, weekly, monthly, quarterly, yearly }

extension GoalHorizonData on GoalHorizon {
  /// Nominal length of the horizon in days.
  int get days => switch (this) {
    GoalHorizon.daily => 1,
    GoalHorizon.weekly => 7,
    GoalHorizon.monthly => 30,
    GoalHorizon.quarterly => 90,
    GoalHorizon.yearly => 365,
  };

  /// Persian reference label; display sites use [label].
  String get faLabel => label(const AppStrings(AppLanguage.fa));

  /// Localized horizon label.
  String label(AppStrings strings) => strings.rmGoalHorizonLabel(name);

  /// Storage form (the `goals.horizon` column). Null in the column
  /// means "no horizon chosen yet" — never guessed.
  String get storage => name;

  static GoalHorizon? fromStorage(String? value) {
    if (value == null) return null;
    for (final h in GoalHorizon.values) {
      if (h.name == value) return h;
    }
    return null;
  }
}

/// Classifies a target date into a horizon by days from [now].
/// A date in the past or today is `daily`; the boundary is inclusive
/// (exactly 7 days out is still `weekly`, exactly 30 is `monthly`).
GoalHorizon horizonForTargetDate(DateTime target, {DateTime? now}) {
  final base = now ?? DateTime.now();
  final startOfBase = DateTime(base.year, base.month, base.day);
  final startOfTarget = DateTime(target.year, target.month, target.day);
  final days = startOfTarget.difference(startOfBase).inDays;
  if (days <= 1) return GoalHorizon.daily;
  if (days <= 7) return GoalHorizon.weekly;
  if (days <= 31) return GoalHorizon.monthly;
  if (days <= 92) return GoalHorizon.quarterly;
  return GoalHorizon.yearly;
}

/// The calendar window a horizon covers, starting today (local).
/// Used by Phase B when it derives a daily/weekly plan from a
/// longer-horizon goal.
({DateTime start, DateTime end}) horizonWindow(
  GoalHorizon horizon, {
  DateTime? now,
}) {
  final base = now ?? DateTime.now();
  final start = DateTime(base.year, base.month, base.day);
  return (start: start, end: start.add(Duration(days: horizon.days)));
}

/// One measurable milestone of a goal.
///
/// A milestone is a number, not a sentence: `targetValue` is the
/// amount to reach (pages read, kilometres run, lessons finished…)
/// and `currentValue` is how much is done. Progress is always
/// `current / target`, clamped to 0..1.
class GoalMilestone {
  const GoalMilestone({
    required this.id,
    required this.goalId,
    required this.title,
    required this.targetValue,
    this.currentValue = 0,
    this.dueDate,
    this.position = 0,
  });

  final String id;
  final String goalId;
  final String title;

  /// Target amount (> 0; see [validateMilestoneTarget]).
  final double targetValue;

  /// Amount done so far (0..targetValue).
  final double currentValue;

  final DateTime? dueDate;

  /// Order inside the goal.
  final int position;

  /// 0.0–1.0; 0 when the target is not a positive number.
  double get fraction {
    if (targetValue <= 0) return 0.0;
    return (currentValue / targetValue).clamp(0.0, 1.0);
  }

  bool get isComplete => targetValue > 0 && currentValue >= targetValue;

  GoalMilestone copyWith({
    String? title,
    double? targetValue,
    double? currentValue,
    DateTime? dueDate,
    bool clearDueDate = false,
    int? position,
  }) {
    return GoalMilestone(
      id: id,
      goalId: goalId,
      title: title ?? this.title,
      targetValue: targetValue ?? this.targetValue,
      currentValue: currentValue ?? this.currentValue,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      position: position ?? this.position,
    );
  }
}

/// Returns a stable `rm…` message key (resolve with
/// `strings.rmText(key)`), or null when valid.
String? validateMilestoneTitle(String title) {
  if (title.trim().isEmpty) return 'rmMilestoneTitleEmpty';
  return null;
}

String? validateMilestoneTarget(double targetValue) {
  if (targetValue <= 0) return 'rmMilestoneTargetPositive';
  return null;
}

/// Parent-goal progress from its milestones + linked tasks.
///
/// * Neither milestones nor tasks → 0.0 (an empty goal is 0%, never
///   "100% by default").
/// * Only one side present → that side's fraction.
/// * Both present → the plain average of the milestone fraction
///   (mean of the milestones' fractions) and the task fraction
///   (done / total). Both halves are real data, so no half can hide
///   the other.
double aggregateGoalProgress({
  required List<GoalMilestone> milestones,
  required int totalTasks,
  required int completedTasks,
}) {
  final hasMilestones = milestones.isNotEmpty;
  final hasTasks = totalTasks > 0;
  if (!hasMilestones && !hasTasks) return 0.0;
  final taskFraction = hasTasks
      ? (completedTasks / totalTasks).clamp(0.0, 1.0)
      : 0.0;
  if (!hasMilestones) return taskFraction;
  final milestoneFraction =
      milestones.map((m) => m.fraction).reduce((a, b) => a + b) /
      milestones.length;
  if (!hasTasks) return milestoneFraction;
  return (milestoneFraction + taskFraction) / 2;
}

/// One draft task produced by decomposing a milestone.
/// A draft is a proposal: Phase B shows it for the user to confirm
/// or edit — the planner never creates real tasks by itself.
class TaskDraft {
  const TaskDraft({
    required this.title,
    required this.milestoneId,
    required this.targetValue,
    required this.position,
  });

  final String title;
  final String milestoneId;

  /// The measurable chunk this draft covers (same unit as the
  /// milestone's target).
  final double targetValue;

  /// Order inside the milestone (0-based).
  final int position;
}

/// Splits a measurable milestone into [chunks] equal, measurable
/// pieces — the "big goal → small measurable tasks" step of the
/// brief. Each piece keeps the milestone's unit, so progress stays
/// computable: finishing piece *i* moves the milestone by exactly
/// `target / chunks`.
///
/// Titles are numbered in the caller's language (`بخش ۱ از ۴` in
/// Persian) so the drafts read naturally in the UI; [strings]
/// defaults to Persian for existing callers/tests. A milestone
/// with no positive target cannot be decomposed (there is
/// nothing to split).
List<TaskDraft> decomposeMilestone(
  GoalMilestone milestone, {
  int chunks = 4,
  AppStrings strings = const AppStrings(AppLanguage.fa),
}) {
  if (chunks < 1) {
    throw ArgumentError('rmMilestoneChunksMin');
  }
  final targetError = validateMilestoneTarget(milestone.targetValue);
  if (targetError != null) throw ArgumentError(targetError);
  final perChunk = milestone.targetValue / chunks;
  return List.generate(
    chunks,
    (i) => TaskDraft(
      title: strings.rmMilestonePart
          .replaceAll('{title}', milestone.title)
          .replaceAll('{i}', strings.number(i + 1))
          .replaceAll('{n}', strings.number(chunks)),
      milestoneId: milestone.id,
      targetValue: perChunk,
      position: i,
    ),
  );
}
