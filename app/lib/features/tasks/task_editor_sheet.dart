import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/logic/notification_logic.dart';
import '../../core/logic/task_logic.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../goals/goals_controller.dart';
import 'program_garden_widgets.dart';
import 'task_models.dart';
import 'tasks_controller.dart';

/// Estimated-time choices for a task (minutes). Null = the coach's
/// default (30 min).
const estimatedMinutesChoices = <int?>[null, 15, 30, 60, 90, 120];

/// Bottom sheet for creating / editing a task, in the Living Garden
/// language. Every field is real and unchanged from before: title
/// (required), due date (Jalali display, Gregorian picker), optional
/// time, priority, project, reminder, estimate, goal. Delete is
/// offered when editing: immediate, with SnackBar Undo.
class TaskEditorSheet extends ConsumerStatefulWidget {
  const TaskEditorSheet({
    super.key,
    this.task,
    this.presetDay,
    this.presetTime,
  });

  /// Null = create mode.
  final TaskItem? task;

  /// Pre-selected due day (from the calendar page).
  final DateTime? presetDay;

  /// Pre-selected due time (from the day timeline's quick-add in a
  /// free gap). Only used in create mode with [presetDay].
  final TimeOfDay? presetTime;

  @override
  ConsumerState<TaskEditorSheet> createState() => _TaskEditorSheetState();
}

class _TaskEditorSheetState extends ConsumerState<TaskEditorSheet> {
  AppStrings get strings => ref.read(appStringsProvider);
  late final TextEditingController _titleController;
  late final TextEditingController _notesController;
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  int _priority = 1;
  String? _projectId;
  int _reminder = 0;
  int? _estimatedMinutes;
  String? _goalId;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final task = widget.task;
    _titleController = TextEditingController(text: task?.title ?? '');
    _notesController = TextEditingController(text: task?.notes ?? '');
    if (task?.dueAt != null) {
      _dueDate = DateTime(
        task!.dueAt!.year,
        task.dueAt!.month,
        task.dueAt!.day,
      );
      _dueTime = TimeOfDay(hour: task.dueAt!.hour, minute: task.dueAt!.minute);
    } else if (widget.presetDay != null) {
      _dueDate = DateTime(
        widget.presetDay!.year,
        widget.presetDay!.month,
        widget.presetDay!.day,
      );
      _dueTime = widget.presetTime;
    }
    _priority = task?.priority ?? 1;
    _projectId = task?.projectId;
    _reminder = task?.notifyMinutesBefore ?? 0;
    _estimatedMinutes = task?.estimatedMinutes;
    _goalId = task?.goalId;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  DateTime? get _combinedDue {
    if (_dueDate == null) return null;
    return DateTime(
      _dueDate!.year,
      _dueDate!.month,
      _dueDate!.day,
      _dueTime?.hour ?? 9,
      _dueTime?.minute ?? 0,
    );
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dueDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
      locale: const Locale('fa', 'IR'),
    );
    if (picked != null) setState(() => _dueDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _dueTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) setState(() => _dueTime = picked);
  }

  Future<void> _save() async {
    final error = validateTaskTitle(_titleController.text);
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    final controller = ref.read(tasksControllerProvider.notifier);
    final due = _combinedDue;
    if (widget.task == null) {
      await controller.createTask(
        title: _titleController.text,
        notes: _notesController.text,
        dueAt: due,
        priority: _priority,
        projectId: _projectId,
        notifyMinutesBefore: _reminder,
        estimatedMinutes: _estimatedMinutes,
        goalId: _goalId,
      );
    } else {
      final existing = widget.task!;
      await controller.updateTask(
        existing.copyWith(
          title: _titleController.text.trim(),
          notes: _notesController.text.trim(),
          clearNotes: _notesController.text.trim().isEmpty,
          dueAt: due,
          clearDueAt: due == null,
          priority: _priority,
          projectId: _projectId,
          clearProjectId: _projectId == null,
          notifyMinutesBefore: _reminder,
          estimatedMinutes: _estimatedMinutes,
          clearEstimatedMinutes: _estimatedMinutes == null,
          goalId: _goalId,
          clearGoalId: _goalId == null,
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final task = widget.task!;
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(tasksControllerProvider.notifier);
    await controller.deleteTask(task.id);
    if (!mounted) return;
    Navigator.of(context).pop();
    showGardenUndoSnackBarOnMessenger(
      messenger,
      message: strings.todayTaskDeleted,
      onUndo: () => controller.restoreTask(task),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final projectsAsync = ref.watch(tasksControllerProvider);
    final projects = projectsAsync.valueOrNull?.projects ?? const [];
    final goalsAsync = ref.watch(goalsControllerProvider);
    final goals =
        goalsAsync.valueOrNull?.map((p) => p.goal).toList() ?? const [];
    return GardenProgramSheet(
      title: widget.task == null ? strings.addTask : strings.editTask,
      subtitle: widget.task == null
          ? strings.taskEditorNewSubtitle
          : strings.taskEditorEditSubtitle,
      children: [
        VoiceOrTypeField(
          controller: _titleController,
          style: tokens.bodyStyle(),
          decoration: InputDecoration(
            labelText: strings.taskTitleLabel,
            hintText: strings.taskTitleHint,
          ),
          textInputAction: TextInputAction.next,
          autofocus: widget.task == null,
        ),
        const SizedBox(height: GardenSpace.s16),
        VoiceOrTypeField(
          controller: _notesController,
          style: tokens.bodyStyle(),
          decoration: InputDecoration(labelText: strings.notesLabel),
          maxLines: 2,
        ),
        SizedBox(height: tokens.spacingLg),
        _PickerRow(
          icon: GardenIcons.eventOutlined,
          title: _dueDate == null
              ? strings.noDueDate
              : strings.language == AppLanguage.fa
                    ? '${strings.weekday(_dueDate!)}, ${formatJalali(_dueDate!)}'
                    : '${strings.weekday(_dueDate!)}, ${strings.date(_dueDate!)}',
          actionLabel: _dueDate == null ? strings.dueDate : null,
          clearTooltip: _dueDate == null ? null : strings.noDueDate,
          onTap: _pickDate,
          onClear: _dueDate == null
              ? null
              : () => setState(() {
                  _dueDate = null;
                  _dueTime = null;
                }),
        ),
        SizedBox(height: tokens.spacingSm),
        _PickerRow(
          icon: GardenIcons.scheduleOutlined,
          title: _dueTime == null
              ? strings.dueTime
              : strings.digits(formatTimeOfDay(_dueTime!.hour, _dueTime!.minute)),
          actionLabel: _dueTime == null ? strings.dueTime : null,
          clearTooltip: _dueTime == null ? null : strings.dueTime,
          // Time needs a date first — same rule as before, and
          // the disabled row says so instead of looking dead.
          subtitle: _dueDate == null ? strings.pickDateFirst : null,
          onTap: _dueDate == null ? null : _pickTime,
          onClear: _dueTime == null
              ? null
              : () => setState(() => _dueTime = null),
        ),
        SizedBox(height: tokens.spacingLg),
        Text(strings.priority, style: tokens.subtitleStyle()),
        const SizedBox(height: GardenSpace.s8),
        SegmentedPillToggle<int>(
          values: const [0, 1, 2],
          labels: [strings.priorityLow, strings.priorityMedium, strings.priorityHigh],
          selected: _priority,
          onChanged: (value) => setState(() => _priority = value),
        ),
        SizedBox(height: tokens.spacingLg),
        DropdownButtonFormField<String?>(
          initialValue: _projectId,
          isExpanded: true,
          decoration: InputDecoration(labelText: strings.projects),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(strings.projectNone),
            ),
            for (final p in projects)
              DropdownMenuItem<String?>(value: p.id, child: Text(p.name)),
          ],
          onChanged: (v) => setState(() => _projectId = v),
        ),
        SizedBox(height: tokens.spacingLg),
        DropdownButtonFormField<int>(
          initialValue: _reminder,
          isExpanded: true,
          decoration: InputDecoration(labelText: strings.reminder),
          items: [
            for (final m in reminderChoices)
              DropdownMenuItem<int>(value: m, child: Text(strings.reminderLabel(m))),
          ],
          onChanged: (v) => setState(() => _reminder = v ?? 0),
        ),
        SizedBox(height: tokens.spacingLg),
        DropdownButtonFormField<int?>(
          initialValue: _estimatedMinutes,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: strings.estimatedMinutesLabel,
          ),
          items: [
            for (final m in estimatedMinutesChoices)
              DropdownMenuItem<int?>(
                value: m,
                child: Text(
                  m == null
                      ? strings.estimatedMinutesDefault
                      : '${strings.number(m)} '
                            '${strings.minutesUnit}',
                ),
              ),
          ],
          onChanged: (v) => setState(() => _estimatedMinutes = v),
        ),
        SizedBox(height: tokens.spacingLg),
        DropdownButtonFormField<String?>(
          initialValue: _goalId,
          isExpanded: true,
          decoration: InputDecoration(labelText: strings.taskGoalLabel),
          items: [
            DropdownMenuItem<String?>(
              value: null,
              child: Text(strings.taskGoalNone),
            ),
            for (final g in goals)
              DropdownMenuItem<String?>(value: g.id, child: Text(g.title)),
          ],
          onChanged: (v) => setState(() => _goalId = v),
        ),
        if (_error != null) ...[
          const SizedBox(height: GardenSpace.s12),
          Semantics(
            liveRegion: true,
            child: Row(
              children: [
                GardenIcon(
                  GardenIcons.errorOutlineRounded,
                  size: GardenIcon.small,
                  color: tokens.berryText,
                ),
                const SizedBox(width: GardenSpace.s8),
                Expanded(
                  child: Text(
                    _error!,
                    style: tokens.bodyStyle(color: tokens.berryText),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: GardenSpace.s20),
        Row(
          children: [
            Expanded(
              child: BlackPillButton(
                label: strings.save,
                loading: _saving,
                onPressed: _save,
              ),
            ),
            if (widget.task != null) ...[
              const SizedBox(width: GardenSpace.s16),
              GardenButton(
                label: strings.delete,
                icon: GardenIcons.deleteOutline,
                kind: GardenButtonKind.danger,
                // Same-row law: match the 56dp save CTA.
                height: GardenV6Tokens.ctaHeight,
                onPressed: _saving ? null : _delete,
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Date/time picker row on a raised garden surface: icon disc,
/// current value, and either a pick action or a clear button.
/// Whole row is one >= 56dp target when enabled.
class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.clearTooltip,
    required this.onTap,
    required this.onClear,
  });

  final GardenIconData icon;
  final String title;
  final String? subtitle;
  final String? actionLabel;
  final String? clearTooltip;
  final VoidCallback? onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final enabled = onTap != null;
    // Quiet v6 ground row on the sheet (no blur).
    return Container(
      decoration: BoxDecoration(
        color: context.gardenV6.tileGround,
        borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
          splashColor: tokens.primary.withValues(alpha: 0.08),
          focusColor: tokens.focusRing.withValues(alpha: 0.12),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 64),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: GardenSpace.s16,
                vertical: GardenSpace.s8,
              ),
              child: Row(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: tokens.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: GardenIcon(
                        icon,
                        size: GardenIcon.small,
                        color: enabled
                            ? tokens.onPrimaryContainer
                            : tokens.mutedText,
                      ),
                    ),
                  ),
                  const SizedBox(width: GardenSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: tokens.bodyStyle(
                            color: enabled
                                ? tokens.onSurface
                                : tokens.mutedText,
                            weight: FontWeight.w600,
                          ),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: GardenSpace.s4),
                          Text(
                            subtitle!,
                            style: tokens.bodySmallStyle(
                              color: tokens.mutedText,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (onClear != null)
                    IconButton(
                      icon: const GardenIcon(
                        GardenIcons.closeRounded,
                        size: GardenIcon.small,
                      ),
                      tooltip: clearTooltip,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                      onPressed: onClear,
                    )
                  else if (actionLabel != null)
                    Text(
                      actionLabel!,
                      style: tokens
                          .labelStyle(
                            color: enabled ? tokens.primary : tokens.mutedText,
                          )
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
