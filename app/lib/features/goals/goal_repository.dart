import 'package:drift/drift.dart';

import '../../core/context/coach_domain.dart';
import '../../core/goals/goal_horizons.dart';
import '../../data/database/app_database.dart';
import '../tasks/task_repository.dart' show newLocalId;
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// A goal (Phase 3; horizons + parent + domain added in Super Core,
/// Phase A — schema v8). Progress is never stored — it is computed
/// from the tasks linked to the goal (tasks.goal_id) and its
/// milestones, so it can never go stale or be invented.
class GoalItem {
  const GoalItem({
    required this.id,
    required this.title,
    this.targetDate,
    this.horizon,
    this.parentId,
    this.domain,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;

  /// Target date (local midnight), or null for "no target date".
  final DateTime? targetDate;

  /// Horizon (daily/weekly/monthly/quarterly/yearly), or null for
  /// goals created before v8 — never guessed.
  final GoalHorizon? horizon;

  /// Parent goal id, or null for a root goal.
  final String? parentId;

  /// Explicit domain, or null when not classified yet.
  final CoachDomain? domain;

  final DateTime createdAt;
  final DateTime updatedAt;

  GoalItem copyWith({
    String? title,
    DateTime? targetDate,
    bool clearTargetDate = false,
    GoalHorizon? horizon,
    bool clearHorizon = false,
    String? parentId,
    bool clearParentId = false,
    CoachDomain? domain,
    bool clearDomain = false,
  }) {
    return GoalItem(
      id: id,
      title: title ?? this.title,
      targetDate: clearTargetDate ? null : (targetDate ?? this.targetDate),
      horizon: clearHorizon ? null : (horizon ?? this.horizon),
      parentId: clearParentId ? null : (parentId ?? this.parentId),
      domain: clearDomain ? null : (domain ?? this.domain),
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

/// A goal with its live progress, computed from real linked tasks.
class GoalProgress {
  const GoalProgress({
    required this.goal,
    required this.totalTasks,
    required this.completedTasks,
  });

  final GoalItem goal;
  final int totalTasks;
  final int completedTasks;

  /// 0.0–1.0; 0 when the goal has no linked tasks yet.
  double get fraction => totalTasks == 0 ? 0.0 : completedTasks / totalTasks;

  bool get isComplete => totalTasks > 0 && completedTasks == totalTasks;
}

String? validateGoalTitle(
  String title, [
  AppStrings s = const AppStrings(AppLanguage.fa),
]) {
  if (title.trim().isEmpty) return s.smGoalTitleCannotBeEmpty;
  return null;
}

GoalItem _goalFromRow(QueryRow row) {
  final targetMs = row.readNullable<int>('target_date');
  return GoalItem(
    id: row.read<String>('id'),
    title: row.read<String>('title'),
    targetDate: targetMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(targetMs),
    horizon: GoalHorizonData.fromStorage(row.readNullable<String>('horizon')),
    parentId: row.readNullable<String>('parent_id'),
    domain: CoachDomainData.fromStorage(row.readNullable<String>('domain')),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('updated_at')),
  );
}

GoalMilestone _milestoneFromRow(QueryRow row) {
  final dueMs = row.readNullable<int>('due_date');
  return GoalMilestone(
    id: row.read<String>('id'),
    goalId: row.read<String>('goal_id'),
    title: row.read<String>('title'),
    targetValue: row.read<double>('target_value'),
    currentValue: row.read<double>('current_value'),
    dueDate: dueMs == null ? null : DateTime.fromMillisecondsSinceEpoch(dueMs),
    position: row.read<int>('position'),
  );
}

/// Goal persistence on the Drift v1 `goals` table. All queries
/// exclude soft-deleted rows.
class GoalRepository {
  GoalRepository(this._db);

  final AppDatabase _db;

  Future<List<GoalItem>> listGoals() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM goals WHERE deleted_at IS NULL '
          'ORDER BY created_at ASC',
        )
        .get();
    return rows.map(_goalFromRow).toList();
  }

  Future<GoalItem?> getGoal(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM goals WHERE id = ? AND deleted_at IS NULL',
          variables: [Variable.withString(id)],
        )
        .get();
    if (rows.isEmpty) return null;
    return _goalFromRow(rows.first);
  }

  Future<GoalItem> createGoal({
    required String title,
    DateTime? targetDate,
    GoalHorizon? horizon,
    String? parentId,
    CoachDomain? domain,
  }) async {
    final error = validateGoalTitle(title);
    if (error != null) throw ArgumentError(error);
    final now = DateTime.now();
    final goal = GoalItem(
      id: newLocalId(),
      title: title.trim(),
      targetDate: targetDate,
      horizon: horizon,
      parentId: parentId,
      domain: domain,
      createdAt: now,
      updatedAt: now,
    );
    await _db.customInsert(
      'INSERT INTO goals (id, title, target_date, horizon, parent_id, '
      'domain, created_at, updated_at, deleted_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, NULL)',
      variables: [
        Variable.withString(goal.id),
        Variable.withString(goal.title),
        Variable(goal.targetDate?.millisecondsSinceEpoch),
        Variable<String>(goal.horizon?.storage),
        Variable<String>(goal.parentId),
        Variable<String>(goal.domain?.storage),
        Variable.withInt(now.millisecondsSinceEpoch),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
    return goal;
  }

  Future<void> updateGoal(GoalItem goal) async {
    final error = validateGoalTitle(goal.title);
    if (error != null) throw ArgumentError(error);
    await _db.customUpdate(
      'UPDATE goals SET title = ?, target_date = ?, horizon = ?, '
      'parent_id = ?, domain = ?, updated_at = ? '
      'WHERE id = ? AND deleted_at IS NULL',
      variables: [
        Variable.withString(goal.title.trim()),
        Variable(goal.targetDate?.millisecondsSinceEpoch),
        Variable<String>(goal.horizon?.storage),
        Variable<String>(goal.parentId),
        Variable<String>(goal.domain?.storage),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(goal.id),
      ],
    );
  }

  /// Soft-deletes the goal; its tasks keep their goal_id but show
  /// under "no goal" until reassigned.
  Future<void> deleteGoal(String id) async {
    await _db.customUpdate(
      'UPDATE goals SET deleted_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(id),
      ],
    );
  }

  /// Undo for [deleteGoal]: clears the soft-delete marker, so the
  /// exact same row (id, timestamps, horizon, parent, domain)
  /// comes back. Linked tasks and milestones were never touched.
  Future<void> restoreGoal(String id) async {
    await _db.customUpdate(
      'UPDATE goals SET deleted_at = NULL WHERE id = ?',
      variables: [Variable.withString(id)],
    );
  }

  /// Progress for one goal, from its linked tasks (real data).
  Future<GoalProgress> progressFor(
    String goalId, [
    AppStrings s = const AppStrings(AppLanguage.fa),
  ]) async {
    final goal = await getGoal(goalId);
    if (goal == null) {
      throw ArgumentError(s.smGoalNotFound);
    }
    final rows = await _db
        .customSelect(
          'SELECT COUNT(*) AS total, '
          "SUM(CASE WHEN status = 'done' THEN 1 ELSE 0 END) AS done "
          'FROM tasks WHERE deleted_at IS NULL AND goal_id = ?',
          variables: [Variable.withString(goalId)],
        )
        .getSingle();
    return GoalProgress(
      goal: goal,
      totalTasks: rows.read<int>('total'),
      completedTasks: rows.readNullable<int>('done') ?? 0,
    );
  }

  /// Progress for every goal, in one query round-trip.
  Future<List<GoalProgress>> listWithProgress() async {
    final goals = await listGoals();
    final result = <GoalProgress>[];
    for (final goal in goals) {
      result.add(await progressFor(goal.id));
    }
    return result;
  }

  // ---------- Milestones (Super Core, Phase A — schema v8) ----------

  /// Live milestones of one goal, in position order.
  Future<List<GoalMilestone>> listMilestones(String goalId) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM goal_milestones WHERE goal_id = ? '
          'AND deleted_at IS NULL ORDER BY position ASC, created_at ASC',
          variables: [Variable.withString(goalId)],
        )
        .get();
    return rows.map(_milestoneFromRow).toList();
  }

  /// All live milestones (used by the UserContext builder).
  Future<List<GoalMilestone>> listAllMilestones() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM goal_milestones WHERE deleted_at IS NULL '
          'ORDER BY goal_id ASC, position ASC, created_at ASC',
        )
        .get();
    return rows.map(_milestoneFromRow).toList();
  }

  /// Adds a measurable milestone to a goal.
  Future<GoalMilestone> addMilestone({
    required String goalId,
    required String title,
    required double targetValue,
    DateTime? dueDate,
    int position = 0,
  }) async {
    final titleError = validateMilestoneTitle(title);
    if (titleError != null) throw ArgumentError(titleError);
    final targetError = validateMilestoneTarget(targetValue);
    if (targetError != null) throw ArgumentError(targetError);
    final now = DateTime.now();
    final milestone = GoalMilestone(
      id: newLocalId(),
      goalId: goalId,
      title: title.trim(),
      targetValue: targetValue,
      dueDate: dueDate,
      position: position,
    );
    await _db.customInsert(
      'INSERT INTO goal_milestones (id, goal_id, title, target_value, '
      'current_value, due_date, position, created_at, updated_at, '
      'deleted_at) VALUES (?, ?, ?, ?, 0, ?, ?, ?, ?, NULL)',
      variables: [
        Variable.withString(milestone.id),
        Variable.withString(goalId),
        Variable.withString(milestone.title),
        Variable.withReal(targetValue),
        Variable(dueDate?.millisecondsSinceEpoch),
        Variable.withInt(position),
        Variable.withInt(now.millisecondsSinceEpoch),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
    return milestone;
  }

  /// Records progress on a milestone (clamped to 0..target).
  Future<GoalMilestone> updateMilestoneValue(
    String milestoneId,
    double currentValue, [
    AppStrings s = const AppStrings(AppLanguage.fa),
  ]) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM goal_milestones WHERE id = ? '
          'AND deleted_at IS NULL',
          variables: [Variable.withString(milestoneId)],
        )
        .get();
    if (rows.isEmpty) throw ArgumentError(s.smMilestoneNotFound);
    final current = _milestoneFromRow(rows.first);
    final clamped = currentValue.clamp(0.0, current.targetValue);
    await _db.customUpdate(
      'UPDATE goal_milestones SET current_value = ?, updated_at = ? '
      'WHERE id = ? AND deleted_at IS NULL',
      variables: [
        Variable.withReal(clamped),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(milestoneId),
      ],
    );
    return current.copyWith(currentValue: clamped);
  }

  /// Edits a milestone in place (title, target, current value,
  /// due date, position). Current value is clamped to 0..target,
  /// so lowering the target below the progress honestly completes
  /// the milestone instead of leaving it over 100%.
  Future<GoalMilestone> updateMilestone(GoalMilestone milestone) async {
    final titleError = validateMilestoneTitle(milestone.title);
    if (titleError != null) throw ArgumentError(titleError);
    final targetError = validateMilestoneTarget(milestone.targetValue);
    if (targetError != null) throw ArgumentError(targetError);
    final clampedCurrent = milestone.currentValue.clamp(
      0.0,
      milestone.targetValue,
    );
    final updated = milestone.copyWith(
      title: milestone.title.trim(),
      currentValue: clampedCurrent,
    );
    await _db.customUpdate(
      'UPDATE goal_milestones SET title = ?, target_value = ?, '
      'current_value = ?, due_date = ?, position = ?, '
      'updated_at = ? WHERE id = ? AND deleted_at IS NULL',
      variables: [
        Variable.withString(updated.title),
        Variable.withReal(updated.targetValue),
        Variable.withReal(updated.currentValue),
        Variable(updated.dueDate?.millisecondsSinceEpoch),
        Variable.withInt(updated.position),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(updated.id),
      ],
    );
    return updated;
  }

  /// Soft-deletes a milestone; the goal's other milestones and its
  /// linked tasks are untouched.
  Future<void> deleteMilestone(String id) async {
    await _db.customUpdate(
      'UPDATE goal_milestones SET deleted_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(id),
      ],
    );
  }

  /// Undo for [deleteMilestone]: the exact same row comes back
  /// (id, values, due date, position, timestamps).
  Future<void> restoreMilestone(String id) async {
    await _db.customUpdate(
      'UPDATE goal_milestones SET deleted_at = NULL WHERE id = ?',
      variables: [Variable.withString(id)],
    );
  }
}
