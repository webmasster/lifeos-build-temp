import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/focus/focus_logic.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_fitness_focus.dart';
import '../../core/theme/garden_tokens.dart';
import '../tasks/program_garden_widgets.dart';
import '../tasks/task_models.dart';
import '../tasks/tasks_controller.dart';
import 'focus_controller.dart';

/// Picks the task a focus session links to (optional — "no task"
/// is a real choice), in the Living Garden language. Shows the
/// estimated pomodoros for each open task, computed from
/// `TaskItem.estimatedMinutes` (no new column).
class TaskPickerSheet extends ConsumerWidget {
  const TaskPickerSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final focus = ref.watch(focusControllerProvider);
    final tasksAsync = ref.watch(tasksControllerProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      maxChildSize: 0.9,
      minChildSize: 0.4,
      builder: (context, scrollController) {
        // Chrome glass sheet (the modal live-blur layer).
        return GardenLiquidSurface(
          level: GardenMaterialLevel.chrome,
          blurSigma: tokens.blurSheet,
          radius: const BorderRadius.vertical(
            top: Radius.circular(GardenV6Tokens.radiusCard),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              GardenSpace.page,
              GardenSpace.s12,
              GardenSpace.page,
              GardenSpace.s20,
            ),
            child: ListView(
              controller: scrollController,
              children: [
                Center(
                  child: ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: tokens.mutedText.withValues(alpha: 0.5),
                        borderRadius: BorderRadius.circular(
                          tokens.radiusCapsule,
                        ),
                      ),
                      child: const SizedBox(
                        width: GardenSpace.s40,
                        height: GardenSpace.s4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: GardenSpace.s12),
                Text(
                  str.ffFocusPickTaskTitle,
                  style: tokens
                      .titleStyle(color: context.gardenV6.onCard)
                      .copyWith(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: GardenSpace.s4),
                Text(
                  str.ffFocusPickTaskSubtitle,
                  style: context.gardenV6.quietLabelStyle(tokens),
                ),
                const SizedBox(height: GardenSpace.s20),
                _PickRow(
                  icon: GardenIcons.doNotDisturbOutlined,
                  title: str.ffFocusNoTask,
                  subtitle: str.ffNoTaskSubtitle,
                  selected: focus.taskId == null,
                  onTap: () {
                    ref.read(focusControllerProvider.notifier).selectTask(null);
                    Navigator.of(context).pop();
                  },
                ),
                const SizedBox(height: GardenSpace.cardGap),
                tasksAsync.when(
                  loading: () => const GardenSkeletonRegion(
                    child: Column(
                      children: [
                        GardenSkeletonTile(),
                        SizedBox(height: GardenSpace.cardGap),
                        GardenSkeletonTile(),
                      ],
                    ),
                  ),
                  error: (_, __) => GardenProgramError(
                    onRetry: () =>
                        ref.read(tasksControllerProvider.notifier).refresh(),
                  ),
                  data: (data) {
                    final open = data.tasks.where((t) => !t.completed).toList();
                    if (open.isEmpty) {
                      return GardenEmptyState(
                        title: str.ffNoTaskOnPathTitle,
                        message: str.ffFocusNoOpenTasks,
                      );
                    }
                    return Column(
                      children: [
                        for (final task in open) ...[
                          _TaskRow(
                            task: task,
                            projects: data.projects,
                            focusMinutes: focus.settings.focusMinutes,
                            selected: focus.taskId == task.id,
                            onTap: () {
                              ref
                                  .read(focusControllerProvider.notifier)
                                  .selectTask(task);
                              Navigator.of(context).pop();
                            },
                          ),
                          const SizedBox(height: GardenSpace.cardGap),
                        ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _TaskRow extends ConsumerWidget {
  const _TaskRow({
    required this.task,
    required this.projects,
    required this.focusMinutes,
    required this.selected,
    required this.onTap,
  });

  final TaskItem task;
  final List<ProjectItem> projects;
  final int focusMinutes;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
    final estimate = estimatedPomodoros(
      estimatedMinutes: task.estimatedMinutes,
      focusMinutes: focusMinutes,
    );
    final project = task.projectId == null
        ? null
        : projects.where((p) => p.id == task.projectId).firstOrNull;
    return _PickRow(
      icon: GardenIcons.ecoOutlined,
      title: task.title,
      subtitle: [
        if (project != null) project.name,
        '≈ ${str.ffInt(estimate)} ${str.ffFocusSessionsUnit}',
        if (task.dueAt != null) str.ffDateLong(task.dueAt!),
      ].join(' • '),
      selected: selected,
      onTap: onTap,
    );
  }
}

/// One selectable row on glass: icon disc, title, subtitle, and a
/// check disc when selected. Announced as a selected/unselected
/// button; whole row is the >= 56dp target.
class _PickRow extends ConsumerWidget {
  const _PickRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final GardenIconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
    final tokens = context.garden;
    return Semantics(
      container: true,
      button: true,
      selected: selected,
      label: '$title${str.ffListJoin}$subtitle',
      onTap: onTap,
      child: BigCard(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          horizontal: GardenSpace.s16,
          vertical: GardenSpace.s12,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: selected
                      ? context.gardenV6.cta
                      : context.gardenV6.tileGround,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: AnimatedGardenIcon(
                    icon: selected ? GardenIcons.check : icon,
                    active: selected,
                    moment: GardenIconMoment.check,
                    size: GardenIcon.small,
                    color: selected
                        ? context.gardenV6.onCta
                        : context.gardenV6.quietText,
                    activeColor: context.gardenV6.onCta,
                  ),
                ),
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: tokens.subtitleStyle()),
                    const SizedBox(height: GardenSpace.s4),
                    Text(
                      subtitle,
                      style: tokens
                          .bodySmallStyle(color: tokens.mutedText)
                          .copyWith(fontFeatures: GardenType.tabular),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
