/// Plain models for tasks and projects (Phase 2).
/// The Drift v1 table classes cannot gain the new v2 columns without
/// regenerating app_database.g.dart, so repositories map raw SQL rows
/// into these models instead.
library;

/// A task. [dueAt] is null for "no due date". [completed] mirrors the
/// `status` column ('open'/'done') and [completedAt].
class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    this.notes,
    this.dueAt,
    this.priority = 1,
    this.completed = false,
    this.completedAt,
    this.projectId,
    this.notifyMinutesBefore = 0,
    this.estimatedMinutes,
    this.goalId,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String title;
  final String? notes;
  final DateTime? dueAt;

  /// 0 = low, 1 = medium, 2 = high.
  final int priority;
  final bool completed;
  final DateTime? completedAt;
  final String? projectId;

  /// Minutes before [dueAt] to remind; 0 = no reminder.
  final int notifyMinutesBefore;

  /// Estimated length in minutes (Phase 3, coach capacity).
  /// Null = default (30 min) in the coach's calculation.
  final int? estimatedMinutes;

  /// Linked goal id (Phase 3), or null for "no goal".
  final String? goalId;

  final DateTime createdAt;
  final DateTime updatedAt;

  TaskItem copyWith({
    String? title,
    String? notes,
    bool clearNotes = false,
    DateTime? dueAt,
    bool clearDueAt = false,
    int? priority,
    bool? completed,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    String? projectId,
    bool clearProjectId = false,
    int? notifyMinutesBefore,
    int? estimatedMinutes,
    bool clearEstimatedMinutes = false,
    String? goalId,
    bool clearGoalId = false,
  }) {
    return TaskItem(
      id: id,
      title: title ?? this.title,
      notes: clearNotes ? null : (notes ?? this.notes),
      dueAt: clearDueAt ? null : (dueAt ?? this.dueAt),
      priority: priority ?? this.priority,
      completed: completed ?? this.completed,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      projectId: clearProjectId ? null : (projectId ?? this.projectId),
      notifyMinutesBefore: notifyMinutesBefore ?? this.notifyMinutesBefore,
      estimatedMinutes: clearEstimatedMinutes
          ? null
          : (estimatedMinutes ?? this.estimatedMinutes),
      goalId: clearGoalId ? null : (goalId ?? this.goalId),
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

/// A project. [colorIndex] picks one of [projectPalette] (0..5).
class ProjectItem {
  const ProjectItem({
    required this.id,
    required this.name,
    this.colorIndex = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final int colorIndex;
  final DateTime createdAt;
  final DateTime updatedAt;
}

/// Project colours — indices into the module palette (solid colours,
/// never gradients). Values are ARGB hex, resolved in the UI layer
/// through [projectColorValues] in the tasks feature. These names
/// are the Persian reference; display uses
/// `strings.rmProjectColor(index)`.
const projectPaletteNames = <String>[
  'آبی',
  'سبز',
  'فیروزه‌ای',
  'کهربایی',
  'صورتی',
  'قرمز',
];

/// ARGB values matching the design-system module palette.
const projectColorValues = <int>[
  0xFF2563EB, // cobalt blue
  0xFF15803D, // forest green
  0xFF0D9488, // teal
  0xFFD97706, // amber
  0xFFE11D48, // rose
  0xFFDC2626, // red
];
