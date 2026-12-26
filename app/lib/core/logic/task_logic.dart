import 'dates.dart';

/// Task priority: 0 = low, 1 = medium, 2 = high.
enum TaskPriority { low, medium, high }

/// Filters shown on the tasks page.
enum TaskFilter { all, today, overdue, completed }

/// True when a not-completed task's due date is before today.
bool isOverdue({required DateTime? dueAt, required bool completed}) {
  if (completed || dueAt == null) return false;
  return isBeforeToday(dueAt);
}

/// True when a task is due today (local), regardless of completion.
bool isDueToday(DateTime? dueAt) {
  if (dueAt == null) return false;
  return isToday(dueAt);
}

/// Validates a task title: non-empty after trimming.
String? validateTaskTitle(String title) {
  if (title.trim().isEmpty) return 'عنوان وظیفه نمی‌تواند خالی باشد.';
  return null;
}

/// Sort key for the task list: overdue first, then by due time
/// (no due date last), then by priority (high first).
int compareTasks({
  required DateTime? dueA,
  required bool completedA,
  required int priorityA,
  required DateTime? dueB,
  required bool completedB,
  required int priorityB,
}) {
  final overdueA = isOverdue(dueAt: dueA, completed: completedA);
  final overdueB = isOverdue(dueAt: dueB, completed: completedB);
  if (overdueA != overdueB) return overdueA ? -1 : 1;
  if (completedA != completedB) return completedA ? 1 : -1;
  if (dueA == null && dueB != null) return 1;
  if (dueA != null && dueB == null) return -1;
  if (dueA != null && dueB != null) {
    final byDue = dueA.compareTo(dueB);
    if (byDue != 0) return byDue;
  }
  return priorityB.compareTo(priorityA);
}
