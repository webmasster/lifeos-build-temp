import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/notifications/notification_scheduler.dart';
import '../../core/notifications/notification_service.dart';
import '../../core/settings/app_settings.dart';
import '../../core/logic/task_logic.dart';
import '../../data/database/app_database.dart';
import 'task_models.dart';
import 'task_repository.dart';

/// The active task-list filter, as a provider so the coach can
/// open the task list pre-filtered (e.g. overdue) when the user
/// accepts a suggestion.
final taskFilterProvider = StateProvider<TaskFilter>((ref) => TaskFilter.all);

final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  return TaskRepository(ref.watch(appDatabaseProvider));
});

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NoOpNotificationService(),
);

final notificationSchedulerProvider = Provider<NotificationScheduler>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return NotificationScheduler(
    ref.watch(notificationServiceProvider),
    NotificationStore(db),
  );
});

/// Holds the live task + project lists. Every mutation reloads from
/// the database and (re)schedules the task's reminder when
/// notifications are enabled.
class TasksController
    extends
        StateNotifier<
          AsyncValue<({List<TaskItem> tasks, List<ProjectItem> projects})>
        > {
  TasksController(this._ref) : super(const AsyncValue.loading()) {
    refresh();
  }

  final Ref _ref;

  TaskRepository get _repo => _ref.read(taskRepositoryProvider);
  NotificationScheduler get _scheduler =>
      _ref.read(notificationSchedulerProvider);

  bool get _notificationsEnabled =>
      _ref.read(settingsControllerProvider).notificationsEnabled;

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    try {
      final tasks = await _repo.listTasks();
      final projects = await _repo.listProjects();
      state = AsyncValue.data((tasks: tasks, projects: projects));
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> createTask({
    required String title,
    String? notes,
    DateTime? dueAt,
    int priority = 1,
    String? projectId,
    int notifyMinutesBefore = 0,
    int? estimatedMinutes,
    String? goalId,
  }) async {
    final task = await _repo.createTask(
      title: title,
      notes: notes,
      dueAt: dueAt,
      priority: priority,
      projectId: projectId,
      notifyMinutesBefore: notifyMinutesBefore,
      estimatedMinutes: estimatedMinutes,
      goalId: goalId,
    );
    await _scheduler.syncTaskReminder(
      task,
      notificationsEnabled: _notificationsEnabled,
    );
    await refresh();
  }

  /// Voice planning «ثبت همه»: creates the whole plan atomically
  /// (one DB transaction in the repository), syncs every
  /// reminder, and returns the created tasks so the caller can
  /// offer Undo-all.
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
    final tasks = await _repo.createTasksBatch(drafts);
    // Reminders are best-effort after the atomic create: a
    // scheduler failure must not report the save as failed —
    // the plan is already in the database and a retry would
    // duplicate it.
    for (final task in tasks) {
      try {
        await _scheduler.syncTaskReminder(
          task,
          notificationsEnabled: _notificationsEnabled,
        );
      } catch (_) {}
    }
    await refresh();
    return tasks;
  }

  /// Undo-all for [createTasksBatch]: soft-deletes the whole
  /// batch in one transaction and cancels its reminders.
  Future<void> deleteTasksBatch(List<TaskItem> tasks) async {
    await _repo.deleteTasksBatch([for (final t in tasks) t.id]);
    for (final task in tasks) {
      try {
        await _scheduler.cancelTaskReminder(task.id);
      } catch (_) {}
    }
    await refresh();
  }

  Future<void> updateTask(TaskItem task) async {
    await _repo.updateTask(task);
    await _scheduler.syncTaskReminder(
      task,
      notificationsEnabled: _notificationsEnabled,
    );
    await refresh();
  }

  Future<void> toggleComplete(TaskItem task) async {
    final updated = await _repo.toggleComplete(task);
    // A completed task needs no reminder; an un-completed one does.
    await _scheduler.syncTaskReminder(
      updated,
      notificationsEnabled: _notificationsEnabled,
    );
    await refresh();
  }

  Future<void> deleteTask(String id) async {
    await _repo.deleteTask(id);
    await _scheduler.cancelTaskReminder(id);
    await refresh();
  }

  /// Undo for [deleteTask]: restores the exact row and re-syncs
  /// its reminder (cancelled by the delete).
  Future<void> restoreTask(TaskItem task) async {
    await _repo.restoreTask(task.id);
    await _scheduler.syncTaskReminder(
      task,
      notificationsEnabled: _notificationsEnabled,
    );
    await refresh();
  }

  Future<void> createProject({required String name, int colorIndex = 0}) async {
    await _repo.createProject(name: name, colorIndex: colorIndex);
    await refresh();
  }

  Future<void> renameProject(ProjectItem project, String name) async {
    await _repo.renameProject(project, name);
    await refresh();
  }

  Future<void> deleteProject(String id) async {
    await _repo.deleteProject(id);
    await refresh();
  }

  /// Undo for [deleteProject].
  Future<void> restoreProject(String id) async {
    await _repo.restoreProject(id);
    await refresh();
  }

  /// Re-schedules all pending reminders (used when the notification
  /// setting is turned back on) or cancels them (when turned off).
  Future<void> applyNotificationSetting(bool enabled) async {
    if (!enabled) {
      await _scheduler.cancelAllReminders();
      return;
    }
    final value = state.valueOrNull;
    if (value == null) return;
    for (final task in value.tasks) {
      if (!task.completed) {
        await _scheduler.syncTaskReminder(task, notificationsEnabled: true);
      }
    }
  }
}

final tasksControllerProvider =
    StateNotifierProvider<
      TasksController,
      AsyncValue<({List<TaskItem> tasks, List<ProjectItem> projects})>
    >((ref) => TasksController(ref));
