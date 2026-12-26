import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_remnants.dart';
import '../../core/logic/dates.dart';
import '../../core/logic/task_logic.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../hubs/garden_v2_kit.dart';
import 'program_garden_widgets.dart';
import 'quick_add_bar.dart';
import 'task_editor_sheet.dart';
import 'task_models.dart';
import 'tasks_controller.dart';

/// The three garden segments of the task list (DESIGN_SYSTEM.md 7:
/// امروز/پیش رو/انجام‌شده). Every real task belongs to at least one:
///
/// * [today]: due today (done or not), plus open overdue work —
///   yesterday's unfinished stones are still on today's path.
/// * [upcoming]: open work due after today, plus open work with no
///   due date (it must not vanish just for having no date).
/// * [done]: completed work, any date.
enum _TaskSegment { today, upcoming, done }

/// Living Garden tasks page, v6 «Iconly style»: mesh hero with
/// today's remaining count as the giant number and the frosted
/// segmented pill (امروز/پیش رو/انجام‌شده) wired to real
/// filtering, NL quick-add + gradient progress in a BigCard,
/// project chips, radius-32 task rows with animated check,
/// swipe defer/delete + Undo, tap-to-toggle and an explicit
/// edit button, create/edit through the
/// existing sheet, project management preserved. All data is
/// the real controller state — nothing mocked, no dead controls.
class TasksPage extends ConsumerStatefulWidget {
  const TasksPage({super.key});

  @override
  ConsumerState<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends ConsumerState<TasksPage> {
  AppStrings get strings => ref.read(appStringsProvider);
  String? _projectId; // null = all projects
  _TaskSegment _segment = _TaskSegment.today;

  /// Coach deep-link: when another screen sets
  /// [TaskFilter.overdue] and routes here, the list shows overdue
  /// work only (inside the امروز segment) until the user clears it
  /// or picks a segment. The provider contract is preserved.
  bool _overdueOnly = false;

  @override
  void initState() {
    super.initState();
    _applyProviderFilter(ref.read(taskFilterProvider));
  }

  void _applyProviderFilter(TaskFilter filter) {
    switch (filter) {
      case TaskFilter.today:
        _segment = _TaskSegment.today;
        _overdueOnly = false;
      case TaskFilter.overdue:
        _segment = _TaskSegment.today;
        _overdueOnly = true;
      case TaskFilter.completed:
        _segment = _TaskSegment.done;
        _overdueOnly = false;
      case TaskFilter.all:
        // «همه» has no segment of its own any more; today's path is
        // the honest landing segment.
        _segment = _TaskSegment.today;
        _overdueOnly = false;
    }
  }

  void _selectSegment(_TaskSegment segment) {
    setState(() {
      _segment = segment;
      _overdueOnly = false;
    });
    // Keep the shared provider in step for other screens. Upcoming
    // has no legacy filter value; `all` is the closest truthful one
    // (it never hides work from a screen that reads it).
    ref.read(taskFilterProvider.notifier).state = switch (segment) {
      _TaskSegment.today => TaskFilter.today,
      _TaskSegment.upcoming => TaskFilter.all,
      _TaskSegment.done => TaskFilter.completed,
    };
  }

  bool _inSegment(TaskItem task, _TaskSegment segment) {
    return switch (segment) {
      _TaskSegment.today =>
        isDueToday(task.dueAt) ||
            (!task.completed &&
                task.dueAt != null &&
                isBeforeToday(task.dueAt!)),
      _TaskSegment.upcoming =>
        !task.completed &&
            (task.dueAt == null ||
                dayEpoch(task.dueAt!) > dayEpoch(DateTime.now())),
      _TaskSegment.done => task.completed,
    };
  }

  List<TaskItem> _visibleTasks(List<TaskItem> tasks) {
    var list = tasks.where((t) => _inSegment(t, _segment)).toList();
    if (_overdueOnly) {
      list = list
          .where((t) => isOverdue(dueAt: t.dueAt, completed: t.completed))
          .toList();
    }
    if (_projectId != null) {
      list = list.where((t) => t.projectId == _projectId).toList();
    }
    if (_segment == _TaskSegment.done) {
      // Most recently finished first; undated completions last.
      list.sort((a, b) {
        final aAt = a.completedAt;
        final bAt = b.completedAt;
        if (aAt == null && bAt == null) return 0;
        if (aAt == null) return 1;
        if (bAt == null) return -1;
        return bAt.compareTo(aAt);
      });
    } else {
      list.sort(
        (a, b) => compareTasks(
          dueA: a.dueAt,
          completedA: a.completed,
          priorityA: a.priority,
          dueB: b.dueAt,
          completedB: b.completed,
          priorityB: b.priority,
        ),
      );
    }
    return list;
  }

  int _segmentCount(List<TaskItem> tasks, _TaskSegment segment) {
    return tasks
        .where(
          (t) =>
              _inSegment(t, segment) &&
              (_projectId == null || t.projectId == _projectId),
        )
        .length;
  }

  Future<void> _openEditor({TaskItem? task, DateTime? presetDay}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // The sheet is chrome glass itself (GardenProgramSheet).
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => TaskEditorSheet(task: task, presetDay: presetDay),
    );
  }

  Future<void> _manageProjects(List<ProjectItem> projects) async {
    final nameController = TextEditingController();
    var colorIndex = 0;
    await showDialog<void>(
      context: context,
      builder: (context) {
        final tokens = context.garden;
        return StatefulBuilder(
          // Chrome dialog: theme background is the opaque chrome
          // equivalent, sheet radius, grid insets.
          builder: (context, setDialogState) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(tokens.radiusSheet),
            ),
            insetPadding: const EdgeInsets.symmetric(
              horizontal: GardenSpace.page,
              vertical: GardenSpace.s24,
            ),
            titlePadding: const EdgeInsets.fromLTRB(
              GardenSpace.s20,
              GardenSpace.s20,
              GardenSpace.s20,
              GardenSpace.s12,
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: GardenSpace.s20,
            ),
            actionsPadding: const EdgeInsets.fromLTRB(
              GardenSpace.s20,
              GardenSpace.s16,
              GardenSpace.s20,
              GardenSpace.s20,
            ),
            title: Text(strings.projects, style: tokens.titleStyle()),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (projects.isEmpty)
                    Text(
                      strings.projectNone,
                      style: tokens.bodyStyle(color: tokens.mutedText),
                    )
                  else
                    for (final p in projects)
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        minTileHeight: 56,
                        leading: GardenIcon(
                          GardenIcons.circle,
                          color: Color(
                            projectColorValues[p.colorIndex.clamp(
                              0,
                              projectColorValues.length - 1,
                            )],
                          ),
                          size: GardenIcon.small,
                        ),
                        title: Text(p.name, style: tokens.bodyStyle()),
                        trailing: IconButton(
                          icon: const GardenIcon(GardenIcons.deleteOutline),
                          tooltip: strings.delete,
                          onPressed: () async {
                            // Immediate delete + Undo; the project's
                            // tasks keep their project_id, so Undo
                            // reattaches them exactly.
                            final messenger = ScaffoldMessenger.of(context);
                            final controller = ref.read(
                              tasksControllerProvider.notifier,
                            );
                            await controller.deleteProject(p.id);
                            if (_projectId == p.id && mounted) {
                              setState(() => _projectId = null);
                            }
                            if (context.mounted) {
                              Navigator.of(context).pop();
                            }
                            showGardenUndoSnackBarOnMessenger(
                              messenger,
                              message: strings.projectDeletedMessage,
                              onUndo: () => controller.restoreProject(p.id),
                            );
                          },
                        ),
                      ),
                  const SizedBox(height: GardenSpace.s20),
                  VoiceOrTypeField(
                    controller: nameController,
                    style: tokens.bodyStyle(),
                    decoration: InputDecoration(
                      labelText: strings.projectName,
                    ),
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setDialogState(() {}),
                  ),
                  const SizedBox(height: GardenSpace.s20),
                  Text(strings.projectColor, style: tokens.subtitleStyle()),
                  const SizedBox(height: GardenSpace.s12),
                  Wrap(
                    spacing: GardenSpace.s12,
                    runSpacing: GardenSpace.s12,
                    children: [
                      for (var i = 0; i < projectColorValues.length; i++)
                        Semantics(
                          button: true,
                          selected: colorIndex == i,
                          label: strings.rmProjectColor(i),
                          child: Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              onTap: () => setDialogState(() => colorIndex = i),
                              borderRadius: BorderRadius.circular(
                                tokens.radiusSmall,
                              ),
                              child: Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Color(projectColorValues[i]),
                                  borderRadius: BorderRadius.circular(
                                    tokens.radiusSmall,
                                  ),
                                  // Selected reads via the check
                                  // glyph below — no ring hairline.
                                ),
                                child: colorIndex == i
                                    ? GardenIcon(
                                        GardenIcons.check,
                                        color:
                                            Color(
                                                  projectColorValues[i],
                                                ).computeLuminance() >
                                                0.5
                                            ? tokens.forest950
                                            : tokens.cream,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              GardenButton(
                label: strings.cancel,
                kind: GardenButtonKind.secondary,
                height: GardenV6Tokens.ctaHeight,
                onPressed: () => Navigator.of(context).pop(),
              ),
              GardenButton(
                label: strings.addProject,
                onPressed: nameController.text.trim().isEmpty
                    ? null
                    : () async {
                        final name = nameController.text.trim();
                        await ref
                            .read(tasksControllerProvider.notifier)
                            .createProject(name: name, colorIndex: colorIndex);
                        if (context.mounted) Navigator.of(context).pop();
                      },
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final asyncState = ref.watch(tasksControllerProvider);

    // A coach deep-link can land while this page already exists in
    // the IndexedStack, so initState alone is not enough.
    ref.listen<TaskFilter>(taskFilterProvider, (previous, next) {
      if (previous == next) return;
      // Our own segment writes come back through here too; only a
      // genuinely external overdue request changes the view.
      if (next == TaskFilter.overdue && !_overdueOnly) {
        setState(() => _applyProviderFilter(next));
      }
    });

    return Scaffold(
      // Transparent: the garden gradient below is this page's ground.
      backgroundColor: Colors.transparent,
      body: GardenProgramBackground(
        child: asyncState.when(
          loading: () => _pageShell(
            context,
            subtitle: strings.hubLoading,
            children: const [
              Padding(
                padding: EdgeInsets.symmetric(vertical: GardenSpace.s16),
                child: GardenV2Skeleton(rows: 5),
              ),
            ],
          ),
          error: (e, _) => _pageShell(
            context,
            subtitle: strings.loadError,
            children: [
              GardenProgramError(
                onRetry: () =>
                    ref.read(tasksControllerProvider.notifier).refresh(),
              ),
            ],
          ),
          data: (value) => _dataPage(context, value.tasks, value.projects),
        ),
      ),
      // No page FAB: the dock's big «+» already lands here on the
      // quick-add bar (app_shell), and a second stacked black
      // circle read as a defect. Full-detail creation stays
      // reachable from the empty state's «وظیفه جدید» action.
    );
  }

  Widget _pageShell(
    BuildContext context, {
    required String subtitle,
    required List<Widget> children,
  }) {
    return ListView(
      padding: programPagePadding(context),
      children: [
        GardenHeroHeader(
          assetPath: 'assets/images/garden/hero_tasks.webp',
          art: ProgramHeroArt.stonePath,
          tag: strings.navPlan,
          title: strings.navTasks,
          subtitle: subtitle,
          value: subtitle == strings.hubLoading ? '…' : '—',
          trailing: programClayImage('book', size: 56),
        ),
        const SizedBox(height: GardenSpace.cardGap),
        ...children,
      ],
    );
  }

  Widget _dataPage(
    BuildContext context,
    List<TaskItem> allTasks,
    List<ProjectItem> projects,
  ) {
    final tokens = context.garden;
    final tasks = _visibleTasks(allTasks);
    final openToday = allTasks
        .where((t) => _inSegment(t, _TaskSegment.today) && !t.completed)
        .length;
    final overdue = allTasks
        .where((t) => isOverdue(dueAt: t.dueAt, completed: t.completed))
        .length;
    final subtitle = openToday == 0
        ? strings.tasksDayClear
        : overdue > 0
        ? '${strings.number(overdue)} ${strings.tasksOverdueFromYesterday}'
        : strings.tasksStepByStep;

    return ListView.builder(
      padding: programPagePadding(context),
      // Header block + one row per task.
      itemCount: tasks.length + 1,
      itemBuilder: (context, index) {
        if (index > 0) {
          final task = tasks[index - 1];
          final project = task.projectId == null
              ? null
              : projects.where((p) => p.id == task.projectId).firstOrNull;
          return Padding(
            padding: const EdgeInsets.only(bottom: GardenSpace.cardGap),
            child: GardenProgramTaskRow(
              task: task,
              subtitle: _taskSubtitle(task, project),
              onToggle: () => ref
                  .read(tasksControllerProvider.notifier)
                  .toggleComplete(task),
              onDefer: () => deferTaskWithUndo(context, ref, task),
              onDelete: () => deleteTaskWithUndo(context, ref, task),
              actionIcon: GardenIcons.editOutlined,
              actionLabel: '${strings.edit} ${task.title}',
              onAction: () => _openEditor(task: task),
            ),
          );
        }
        return GardenV2Entrance(
          index: 0,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GardenHeroHeader(
                assetPath: 'assets/images/garden/hero_tasks.webp',
                art: ProgramHeroArt.stonePath,
                tag: strings.navPlan,
                title: strings.navTasks,
                subtitle: subtitle,
                // Giant number = today's remaining, real count.
                value: strings.number(openToday),
                trailing: programClayImage('book', size: 56),
                segments: [strings.segmentToday, strings.segmentUpcoming, strings.segmentDone],
                selectedSegment: _segment.index,
                onSegmentChanged: (index) =>
                    _selectSegment(_TaskSegment.values[index]),
              ),
              const SizedBox(height: GardenSpace.cardGap),
              // Quick-add + today's gradient progress, one fact
              // per BigCard. The editor sheet stays reachable
              // from the empty state for full-detail creation.
              // Quick-add alone (v8): the done/total progress
              // repeated the hero count and the segment summary
              // below — one fact, once.
              const BigCard(child: QuickAddBar()),
              const SizedBox(height: GardenSpace.s16),
              Text(
                _segmentSummary(allTasks),
                style: context.gardenV6.quietLabelStyle(tokens),
              ),
              if (_overdueOnly) ...[
                const SizedBox(height: GardenSpace.s8),
                Row(
                  children: [
                    GardenPillTag(
                      label: strings.onlyOverdue,
                      icon: GardenIcons.scheduleRounded,
                      color: tokens.berryText,
                    ),
                    const SizedBox(width: GardenSpace.s8),
                    TextButton(
                      onPressed: () => _selectSegment(_TaskSegment.today),
                      style: TextButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: Text(strings.showAllToday),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: GardenSpace.s12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _ProjectChip(
                      label: strings.filterAll,
                      selected: _projectId == null,
                      onTap: () => setState(() => _projectId = null),
                    ),
                    for (final p in projects) ...[
                      const SizedBox(width: GardenSpace.s12),
                      _ProjectChip(
                        label: p.name,
                        selected: _projectId == p.id,
                        dotColor: Color(
                          projectColorValues[p.colorIndex.clamp(
                            0,
                            projectColorValues.length - 1,
                          )],
                        ),
                        onTap: () => setState(() => _projectId = p.id),
                      ),
                    ],
                    const SizedBox(width: GardenSpace.s12),
                    _ProjectChip(
                      label: strings.projects,
                      icon: GardenIcons.folderOutlined,
                      selected: false,
                      onTap: () => _manageProjects(projects),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: GardenSpace.cardGap),
              if (tasks.isEmpty)
                BigCard(
                  child: GardenEmptyState(
                    illustration: programClayImage(
                      _segment == _TaskSegment.done ? 'flower' : 'sprout_pot',
                      size: 88,
                    ),
                    title: switch (_segment) {
                      _TaskSegment.today => strings.emptyTodayTitle,
                      _TaskSegment.upcoming => strings.emptyUpcomingTitle,
                      _TaskSegment.done => strings.emptyDoneTitle,
                    },
                    message: switch (_segment) {
                      _TaskSegment.today => strings.emptyTodayMessage,
                      _TaskSegment.upcoming => strings.emptyUpcomingMessage,
                      _TaskSegment.done => strings.emptyDoneMessage,
                    },
                    actionLabel: strings.addTask,
                    onAction: () => _openEditor(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  String _segmentSummary(List<TaskItem> allTasks) {
    final today = _segmentCount(allTasks, _TaskSegment.today);
    final upcoming = _segmentCount(allTasks, _TaskSegment.upcoming);
    final done = _segmentCount(allTasks, _TaskSegment.done);
    return '${strings.segmentToday} ${strings.number(today)} • '
        '${strings.segmentUpcoming} ${strings.number(upcoming)} • '
        '${strings.segmentDone} ${strings.number(done)}';
  }

  String? _taskSubtitle(TaskItem task, ProjectItem? project) {
    final parts = <String>[];
    if (isOverdue(dueAt: task.dueAt, completed: task.completed)) {
      parts.add(strings.overdueLabel);
    }
    if (task.dueAt != null) {
      final due = task.dueAt!;
      parts.add(
        isToday(due)
            ? '${strings.segmentToday}, ${strings.digits(formatTimeOfDay(due.hour, due.minute))}'
            : strings.language == AppLanguage.fa
            ? '${strings.weekday(due)}, ${formatJalali(due)}'
                  '${due.hour != 0 || due.minute != 0 ? ', ${strings.digits(formatTimeOfDay(due.hour, due.minute))}' : ''}'
            : '${strings.weekday(due)}, ${strings.date(due)}'
                  '${due.hour != 0 || due.minute != 0 ? ', ${strings.digits(formatTimeOfDay(due.hour, due.minute))}' : ''}',
      );
    }
    if (project != null) parts.add(project.name);
    if (task.priority == 2) parts.add(strings.priorityHigh);
    return parts.isEmpty ? null : parts.join(' • ');
  }
}

/// Project filter chip, alignment law: 40dp visual height for
/// EVERY chip (selected «همه» and unselected «پروژه‌ها» rendered
/// at different heights in v6), 48dp touch box, radius 20,
/// 16dp side padding. Selected = black, unselected = white on
/// the stone ground, announced as a selected/unselected button.
class _ProjectChip extends StatelessWidget {
  const _ProjectChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.dotColor,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? dotColor;
  final GardenIconData? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final foreground = selected ? v6.onCta : v6.onCard;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: label,
      onTap: onTap,
      child: SizedBox(
        height: GardenV6Tokens.secondaryHeight,
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: Container(
            height: GardenV6Tokens.chipHeight,
            decoration: BoxDecoration(
              color: selected ? v6.cta : v6.card,
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusButton),
              boxShadow: v6.softShadow,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                borderRadius: BorderRadius.circular(
                  GardenV6Tokens.radiusButton,
                ),
                splashColor: tokens.primary.withValues(alpha: 0.10),
                focusColor: tokens.focusRing.withValues(alpha: 0.14),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: GardenSpace.s16,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (dotColor != null) ...[
                        GardenIcon(
                          GardenIcons.circle,
                          size: GardenSpace.s12,
                          color: dotColor,
                        ),
                        const SizedBox(width: GardenSpace.s8),
                      ],
                      if (icon != null) ...[
                        GardenIcon(
                          icon,
                          size: GardenIcon.small,
                          color: foreground,
                        ),
                        const SizedBox(width: GardenSpace.s8),
                      ],
                      Text(
                        label,
                        maxLines: 1,
                        textHeightBehavior: const TextHeightBehavior(
                          applyHeightToFirstAscent: false,
                          applyHeightToLastDescent: false,
                        ),
                        style: tokens
                            .labelStyle(color: foreground)
                            .copyWith(
                              fontSize: 14,
                              fontWeight: selected
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              height: 1.25,
                              leadingDistribution: TextLeadingDistribution.even,
                            ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
