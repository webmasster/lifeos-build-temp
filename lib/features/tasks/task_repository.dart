import 'package:drift/drift.dart';

import '../../core/logic/task_logic.dart';
import '../../data/database/app_database.dart';
import 'task_models.dart';

/// Unique-enough local id: epoch milliseconds + a process counter,
/// so two tasks created in the same millisecond still differ.
int _counter = 0;
String newLocalId() {
  _counter++;
  return '${DateTime.now().millisecondsSinceEpoch}_$_counter';
}

/// Binds a value — or SQL NULL when the value is null.
/// (Drift's typed factories cannot express NULL; `Variable(value)`
/// with a null value binds NULL.)
Variable _v(Object? value) => Variable(value);

TaskItem _taskFromRow(QueryRow row) {
  final dueMs = row.readNullable<int>('due_at');
  final completedMs = row.readNullable<int>('completed_at');
  return TaskItem(
    id: row.read<String>('id'),
    title: row.read<String>('title'),
    notes: row.readNullable<String>('notes'),
    dueAt: dueMs == null ? null : DateTime.fromMillisecondsSinceEpoch(dueMs),
    priority: row.read<int>('priority'),
    completed: row.read<String>('status') == 'done',
    completedAt: completedMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(completedMs),
    projectId: row.readNullable<String>('project_id'),
    notifyMinutesBefore: row.read<int>('notify_minutes_before'),
    estimatedMinutes: row.readNullable<int>('estimated_minutes'),
    goalId: row.readNullable<String>('goal_id'),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('updated_at')),
  );
}

ProjectItem _projectFromRow(QueryRow row) {
  return ProjectItem(
    id: row.read<String>('id'),
    name: row.read<String>('name'),
    colorIndex: row.read<int>('color_index'),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('updated_at')),
  );
}

/// Task + project persistence on top of the Drift v1 tables plus the
/// v2 columns (project_id, completed_at, notify_minutes_before) and
/// the `projects` table. All queries exclude soft-deleted rows.
class TaskRepository {
  TaskRepository(this._db);

  final AppDatabase _db;

  Future<List<TaskItem>> listTasks() async {
    final rows = await _db
        .customSelect('SELECT * FROM tasks WHERE deleted_at IS NULL')
        .get();
    final tasks = rows.map(_taskFromRow).toList();
    tasks.sort(
      (a, b) => compareTasks(
        dueA: a.dueAt,
        completedA: a.completed,
        priorityA: a.priority,
        dueB: b.dueAt,
        completedB: b.completed,
        priorityB: b.priority,
      ),
    );
    return tasks;
  }

  Future<TaskItem?> getTask(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM tasks WHERE id = ? AND deleted_at IS NULL',
          variables: [Variable.withString(id)],
        )
        .get();
    if (rows.isEmpty) return null;
    return _taskFromRow(rows.first);
  }

  Future<TaskItem> createTask({
    required String title,
    String? notes,
    DateTime? dueAt,
    int priority = 1,
    String? projectId,
    int notifyMinutesBefore = 0,
    int? estimatedMinutes,
    String? goalId,
  }) async {
    final error = validateTaskTitle(title);
    if (error != null) throw ArgumentError(error);
    final now = DateTime.now();
    final task = TaskItem(
      id: newLocalId(),
      title: title.trim(),
      notes: notes?.trim().isEmpty == true ? null : notes?.trim(),
      dueAt: dueAt,
      priority: priority,
      projectId: projectId,
      notifyMinutesBefore: notifyMinutesBefore,
      estimatedMinutes: estimatedMinutes,
      goalId: goalId,
      createdAt: now,
      updatedAt: now,
    );
    await _db.customInsert(
      'INSERT INTO tasks (id, title, notes, due_at, priority, status, '
      'created_at, updated_at, deleted_at, project_id, completed_at, '
      'notify_minutes_before, estimated_minutes, goal_id) '
      'VALUES (?, ?, ?, ?, ?, ?, ?, ?, NULL, ?, NULL, ?, ?, ?)',
      variables: [
        _v(task.id),
        _v(task.title),
        _v(task.notes),
        _v(task.dueAt?.millisecondsSinceEpoch),
        _v(task.priority),
        _v('open'),
        _v(now.millisecondsSinceEpoch),
        _v(now.millisecondsSinceEpoch),
        _v(task.projectId),
        _v(task.notifyMinutesBefore),
        _v(task.estimatedMinutes),
        _v(task.goalId),
      ],
    );
    return task;
  }

  /// Creates many tasks in ONE database transaction (voice
  /// planning «ثبت همه»): either the whole plan lands or none of
  /// it does — a failure halfway never leaves a half-plan behind.
  /// Returns the created tasks in input order.
  Future<List<TaskItem>> createTasksBatch(
    List<
      ({
        String title,
        String? notes,
        DateTime? dueAt,
        int priority,
        int? estimatedMinutes,
      })
    >
    drafts,
  ) async {
    for (final draft in drafts) {
      final error = validateTaskTitle(draft.title);
      if (error != null) throw ArgumentError(error);
    }
    final now = DateTime.now();
    final tasks = [
      for (final draft in drafts)
        TaskItem(
          id: newLocalId(),
          title: draft.title.trim(),
          notes: draft.notes?.trim().isEmpty == true
              ? null
              : draft.notes?.trim(),
          dueAt: draft.dueAt,
          priority: draft.priority,
          estimatedMinutes: draft.estimatedMinutes,
          createdAt: now,
          updatedAt: now,
        ),
    ];
    await _db.transaction(() async {
      for (final task in tasks) {
        await _db.customInsert(
          'INSERT INTO tasks (id, title, notes, due_at, priority, status, '
          'created_at, updated_at, deleted_at, project_id, completed_at, '
          'notify_minutes_before, estimated_minutes, goal_id) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?, NULL, NULL, NULL, 0, ?, NULL)',
          variables: [
            _v(task.id),
            _v(task.title),
            _v(task.notes),
            _v(task.dueAt?.millisecondsSinceEpoch),
            _v(task.priority),
            _v('open'),
            _v(now.millisecondsSinceEpoch),
            _v(now.millisecondsSinceEpoch),
            _v(task.estimatedMinutes),
          ],
        );
      }
    });
    return tasks;
  }

  /// Soft-deletes many tasks in one transaction — the Undo-all
  /// counterpart of [createTasksBatch].
  Future<void> deleteTasksBatch(List<String> ids) async {
    if (ids.isEmpty) return;
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    await _db.transaction(() async {
      for (final id in ids) {
        await _db.customUpdate(
          'UPDATE tasks SET deleted_at = ? WHERE id = ?',
          variables: [Variable.withInt(nowMs), Variable.withString(id)],
        );
      }
    });
  }

  Future<void> updateTask(TaskItem task) async {
    final error = validateTaskTitle(task.title);
    if (error != null) throw ArgumentError(error);
    final now = DateTime.now();
    await _db.customUpdate(
      'UPDATE tasks SET title = ?, notes = ?, due_at = ?, priority = ?, '
      'status = ?, updated_at = ?, project_id = ?, completed_at = ?, '
      'notify_minutes_before = ?, estimated_minutes = ?, goal_id = ? '
      'WHERE id = ? AND deleted_at IS NULL',
      variables: [
        _v(task.title.trim()),
        _v(task.notes),
        _v(task.dueAt?.millisecondsSinceEpoch),
        _v(task.priority),
        _v(task.completed ? 'done' : 'open'),
        _v(now.millisecondsSinceEpoch),
        _v(task.projectId),
        _v(task.completedAt?.millisecondsSinceEpoch),
        _v(task.notifyMinutesBefore),
        _v(task.estimatedMinutes),
        _v(task.goalId),
        _v(task.id),
      ],
    );
  }

  /// Toggles completion; sets/clears completed_at accordingly.
  Future<TaskItem> toggleComplete(TaskItem task) async {
    final now = DateTime.now();
    final updated = task.completed
        ? task.copyWith(completed: false, clearCompletedAt: true)
        : task.copyWith(completed: true, completedAt: now);
    await updateTask(updated);
    return updated;
  }

  /// Soft-deletes: the row stays in the database (recoverable from a
  /// backup) but disappears from every list.
  Future<void> deleteTask(String id) async {
    await _db.customUpdate(
      'UPDATE tasks SET deleted_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(id),
      ],
    );
  }

  /// Undo for [deleteTask]: clears the soft-delete marker, so the
  /// exact same row (id, timestamps, completed state, links)
  /// comes back — no recreated copy with a new identity.
  Future<void> restoreTask(String id) async {
    await _db.customUpdate(
      'UPDATE tasks SET deleted_at = NULL WHERE id = ?',
      variables: [Variable.withString(id)],
    );
  }

  Future<List<TaskItem>> tasksDueOn(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = start.add(const Duration(days: 1));
    final rows = await _db
        .customSelect(
          'SELECT * FROM tasks WHERE deleted_at IS NULL '
          'AND due_at IS NOT NULL AND due_at >= ? AND due_at < ?',
          variables: [
            Variable.withInt(start.millisecondsSinceEpoch),
            Variable.withInt(end.millisecondsSinceEpoch),
          ],
        )
        .get();
    final tasks = rows.map(_taskFromRow).toList();
    tasks.sort(
      (a, b) => compareTasks(
        dueA: a.dueAt,
        completedA: a.completed,
        priorityA: a.priority,
        dueB: b.dueAt,
        completedB: b.completed,
        priorityB: b.priority,
      ),
    );
    return tasks;
  }

  /// Days (local midnights) in [from]..[to] that have at least one task.
  Future<Set<DateTime>> daysWithTasks(DateTime from, DateTime to) async {
    final rows = await _db
        .customSelect(
          'SELECT DISTINCT due_at FROM tasks WHERE deleted_at IS NULL '
          'AND due_at IS NOT NULL AND due_at >= ? AND due_at < ?',
          variables: [
            Variable.withInt(from.millisecondsSinceEpoch),
            Variable.withInt(to.millisecondsSinceEpoch),
          ],
        )
        .get();
    return rows
        .map((r) => DateTime.fromMillisecondsSinceEpoch(r.read<int>('due_at')))
        .map((d) => DateTime(d.year, d.month, d.day))
        .toSet();
  }

  /// Live tasks linked to one goal (Phase 3 progress).
  Future<List<TaskItem>> tasksForGoal(String goalId) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM tasks WHERE deleted_at IS NULL AND goal_id = ?',
          variables: [Variable.withString(goalId)],
        )
        .get();
    final tasks = rows.map(_taskFromRow).toList();
    tasks.sort(
      (a, b) => compareTasks(
        dueA: a.dueAt,
        completedA: a.completed,
        priorityA: a.priority,
        dueB: b.dueAt,
        completedB: b.completed,
        priorityB: b.priority,
      ),
    );
    return tasks;
  }

  // --- Projects -------------------------------------------------------

  Future<List<ProjectItem>> listProjects() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM projects WHERE deleted_at IS NULL '
          'ORDER BY created_at ASC',
        )
        .get();
    return rows.map(_projectFromRow).toList();
  }

  Future<ProjectItem> createProject({
    required String name,
    int colorIndex = 0,
  }) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('نام پروژه نمی‌تواند خالی باشد.');
    }
    final now = DateTime.now();
    final project = ProjectItem(
      id: newLocalId(),
      name: trimmed,
      colorIndex: colorIndex % projectColorValues.length,
      createdAt: now,
      updatedAt: now,
    );
    await _db.customInsert(
      'INSERT INTO projects (id, name, color_index, created_at, updated_at, '
      'deleted_at) VALUES (?, ?, ?, ?, ?, NULL)',
      variables: [
        _v(project.id),
        _v(project.name),
        _v(project.colorIndex),
        _v(now.millisecondsSinceEpoch),
        _v(now.millisecondsSinceEpoch),
      ],
    );
    return project;
  }

  Future<void> renameProject(ProjectItem project, String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError('نام پروژه نمی‌تواند خالی باشد.');
    }
    await _db.customUpdate(
      'UPDATE projects SET name = ?, updated_at = ? '
      'WHERE id = ? AND deleted_at IS NULL',
      variables: [
        Variable.withString(trimmed),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(project.id),
      ],
    );
  }

  /// Soft-deletes the project; its tasks keep their project_id but
  /// show under "بدون پروژه" until reassigned.
  Future<void> deleteProject(String id) async {
    await _db.customUpdate(
      'UPDATE projects SET deleted_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(id),
      ],
    );
  }

  /// Undo for [deleteProject]: the exact same project row comes
  /// back, and its tasks (which kept their project_id) belong to
  /// it again.
  Future<void> restoreProject(String id) async {
    await _db.customUpdate(
      'UPDATE projects SET deleted_at = NULL WHERE id = ?',
      variables: [Variable.withString(id)],
    );
  }
}
