import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/goals/goal_horizons.dart';
import '../../core/logic/dates.dart';
import '../../core/theme/garden_tokens.dart';
import '../tasks/program_garden_widgets.dart';
import '../tasks/task_models.dart';
import '../tasks/tasks_controller.dart';
import 'goal_editor_sheet.dart';
import 'goal_repository.dart';
import 'goals_controller.dart';
import 'milestone_editor_sheet.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Goal detail, v6 «Iconly style»: mesh hero with the real
/// completion percent as the giant number, gradient progress in
/// a BigCard, real milestones with steppers wired to the
/// existing repository, the linked task list (toggle, swipe,
/// unlink inline), linking more tasks, edit. Progress is
/// computed from the database on every load — never stored,
/// never invented.
class GoalDetailPage extends ConsumerStatefulWidget {
  const GoalDetailPage({super.key, required this.progress});

  final GoalProgress progress;

  @override
  ConsumerState<GoalDetailPage> createState() => _GoalDetailPageState();
}

class _GoalDetailPageState extends ConsumerState<GoalDetailPage> {
  AppStrings get s => ref.read(appStringsProvider);

  /// Bumped after milestone/link mutations so the FutureBuilders
  /// re-read the database instead of showing stale rows.
  int _reloadTick = 0;

  void _reload() {
    if (mounted) setState(() => _reloadTick++);
  }

  Future<void> _linkTaskDialog(String goalId) async {
    final tasksValue = ref.read(tasksControllerProvider).valueOrNull;
    final unlinked = (tasksValue?.tasks ?? const [])
        .where((t) => t.goalId == null)
        .toList();
    if (unlinked.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(s.smGoalNoTasksToLink)));
      return;
    }
    final picked = await showDialog<TaskItem>(
      context: context,
      builder: (context) {
        final tokens = context.garden;
        // Chrome dialog (theme opaque chrome), grid insets.
        return AlertDialog(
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
            GardenSpace.s12,
            GardenSpace.s20,
            GardenSpace.s20,
          ),
          title: Text(s.smGoalLinkTask, style: tokens.titleStyle()),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final task in unlinked)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    minTileHeight: 56,
                    leading: GardenIcon(
                      task.completed
                          ? GardenIcons.checkCircleOutline
                          : GardenIcons.radioButtonUnchecked,
                      size: GardenIcon.medium,
                      color: tokens.primary,
                    ),
                    title: Text(task.title, style: tokens.bodyStyle()),
                    subtitle: task.dueAt == null
                        ? null
                        : Text(
                            s.smDate(task.dueAt!),
                            style: tokens.bodySmallStyle(
                              color: tokens.mutedText,
                            ),
                          ),
                    onTap: () => Navigator.of(context).pop(task),
                  ),
              ],
            ),
          ),
          actions: [
            GardenButton(
              label: s.cancel,
              kind: GardenButtonKind.secondary,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
    if (picked == null) return;
    await ref
        .read(tasksControllerProvider.notifier)
        .updateTask(picked.copyWith(goalId: goalId));
    await ref.read(goalsControllerProvider.notifier).refresh();
    _reload();
  }

  Future<void> _editGoal(GoalItem goal) async {
    final deleted = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => GoalEditorSheet(goal: goal),
    );
    await ref.read(goalsControllerProvider.notifier).refresh();
    if (!mounted) return;
    if (deleted == true) {
      // The goal is gone (Undo lives in the SnackBar); staying on
      // its detail page would show a ghost.
      Navigator.of(context).pop();
      return;
    }
    _reload();
  }

  Future<void> _openMilestoneEditor(
    GoalItem goal, {
    GoalMilestone? milestone,
    int nextPosition = 0,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => MilestoneEditorSheet(
        goalId: goal.id,
        milestone: milestone,
        nextPosition: nextPosition,
        onMutated: _reload,
      ),
    );
    await ref.read(goalsControllerProvider.notifier).refresh();
    _reload();
  }

  Future<void> _deleteMilestone(GoalMilestone milestone) async {
    final repo = ref.read(goalRepositoryProvider);
    await repo.deleteMilestone(milestone.id);
    await ref.read(goalsControllerProvider.notifier).refresh();
    _reload();
    if (!mounted) return;
    showGardenUndoSnackBar(
      context,
      message: s.smMilestoneDeletedMessage,
      onUndo: () async {
        await repo.restoreMilestone(milestone.id);
        await ref.read(goalsControllerProvider.notifier).refresh();
        _reload();
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    final goalsAsync = ref.watch(goalsControllerProvider);
    // Re-read live progress (the goal may have changed since this
    // page was opened).
    final live =
        goalsAsync.valueOrNull
            ?.where((p) => p.goal.id == widget.progress.goal.id)
            .firstOrNull ??
        widget.progress;
    final goal = live.goal;

    return Scaffold(
      backgroundColor: tokens.background,
      // Fake-chrome app bar (no live blur; dock+sheet keep budget).
      appBar: gardenAppBar(
        context: context,
        title: Text(
          goal.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: tokens.titleStyle(),
        ),
        actions: [
          GardenIconButton(
            icon: GardenIcons.editOutlined,
            semanticLabel: s.edit,
            filled: true,
            onPressed: () => _editGoal(goal),
          ),
          const SizedBox(width: GardenSpace.s8),
        ],
      ),
      body: GardenProgramBackground(
        child: ListView(
          padding: programPagePadding(context),
          children: [
            GardenHeroHeader(
              assetPath: 'assets/images/garden/hero_goal.webp',
              art: ProgramHeroArt.mountain,
              tag: goal.horizon?.label(s) ?? s.smGoals3,
              title: goal.title,
              subtitle: _heroSubtitle(live),
              // Giant number = real completion percent («—» when
              // no linked tasks yet, never a fake ۰٪).
              value: live.totalTasks == 0
                  ? '—'
                  : s.smPercentValue.smArgs([
                      s.number((live.fraction * 100).round()),
                    ]),
              trailing: programClayImage(
                live.isComplete ? 'trophy' : 'goal_mountain',
                size: 56,
              ),
            ),
            const SizedBox(height: GardenSpace.cardGap),
            _progressCard(context, live),
            const SizedBox(height: GardenSpace.sectionGap),
            _milestonesSection(context, goal),
            const SizedBox(height: GardenSpace.sectionGap),
            GardenSectionTitle(
              title: s.smGoalLinkedTasks,
              subtitle: s.smSmallStepsThatTakeYouToThe,
              trailing: TextButton.icon(
                onPressed: () => _linkTaskDialog(goal.id),
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                icon: const GardenIcon(
                  GardenIcons.link,
                  size: GardenIcon.small,
                ),
                label: Text(s.smGoalLinkTask),
              ),
            ),
            const SizedBox(height: GardenSpace.sectionHeaderGap),
            FutureBuilder<List<TaskItem>>(
              key: ValueKey('linked-$_reloadTick'),
              future: ref.read(taskRepositoryProvider).tasksForGoal(goal.id),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting &&
                    !snapshot.hasData) {
                  return const GardenSkeletonRegion(
                    child: Column(
                      children: [
                        GardenSkeletonTile(),
                        SizedBox(height: GardenSpace.cardGap),
                        GardenSkeletonTile(),
                      ],
                    ),
                  );
                }
                if (snapshot.hasError) {
                  return GardenProgramError(onRetry: _reload);
                }
                final linked = snapshot.data ?? const <TaskItem>[];
                if (linked.isEmpty) {
                  return BigCard(
                    child: GardenEmptyState(
                      illustration: programClayImage('sprout_pot', size: 80),
                      title: s.smYouHaveNotTakenAStepYet,
                      message: s.smGoalNoLinkedTasks,
                      actionLabel: s.smGoalLinkTask,
                      onAction: () => _linkTaskDialog(goal.id),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (final task in linked) ...[
                      GardenProgramTaskRow(
                        task: task,
                        subtitle: task.dueAt == null
                            ? null
                            : s.smDate(task.dueAt!),
                        onToggle: () async {
                          await ref
                              .read(tasksControllerProvider.notifier)
                              .toggleComplete(task);
                          await ref
                              .read(goalsControllerProvider.notifier)
                              .refresh();
                          _reload();
                        },
                        onDefer: () => deferTaskWithUndo(context, ref, task),
                        onDelete: () async {
                          await deleteTaskWithUndo(context, ref, task);
                          await ref
                              .read(goalsControllerProvider.notifier)
                              .refresh();
                          _reload();
                        },
                        actionIcon: GardenIcons.linkOff,
                        actionLabel: '${s.smTaskGoalNone} «${task.title}»',
                        onAction: () async {
                          final tasksController = ref.read(
                            tasksControllerProvider.notifier,
                          );
                          await tasksController.updateTask(
                            task.copyWith(clearGoalId: true),
                          );
                          await ref
                              .read(goalsControllerProvider.notifier)
                              .refresh();
                          _reload();
                          if (!context.mounted) return;
                          showGardenUndoSnackBar(
                            context,
                            message: s.smTaskUnlinkedMessage,
                            onUndo: () async {
                              await tasksController.updateTask(task);
                              await ref
                                  .read(goalsControllerProvider.notifier)
                                  .refresh();
                              _reload();
                            },
                          );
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
  }

  String _heroSubtitle(GoalProgress live) {
    if (live.isComplete) {
      return s.smYouReachedThePeakThisMountainIs;
    }
    if (live.totalTasks == 0) {
      return s.smThePeakIsSetNowConnectA;
    }
    final remaining = live.totalTasks - live.completedTasks;
    return s.smYouTookStepsOfStepsRemain.smArgs([
      s.number(live.completedTasks),
      s.number(live.totalTasks),
      s.number(remaining),
    ]);
  }

  Widget _progressCard(BuildContext context, GoalProgress live) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final goal = live.goal;
    // One fact per BigCard: quiet label, big done/total, gradient
    // progress, quiet target line. No linked tasks → no bar at
    // all; a 0/0 goal must not render a full (or fake) bar.
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StatFact(
            inCard: false,
            label: s.progressWord,
            value: s.smOf.smArgs([
              s.number(live.completedTasks),
              s.number(live.totalTasks),
            ]),
            caption: s.smTaskCompleted,
            trailing: programClayImage(
              live.isComplete ? 'flower' : 'sprout_pot',
              size: 56,
            ),
          ),
          if (live.totalTasks > 0) ...[
            const SizedBox(height: GardenSpace.s16),
            GradientProgressBar(
              value: live.fraction,
              semanticLabel: s.progressWord,
            ),
          ],
          if (goal.targetDate != null) ...[
            const SizedBox(height: GardenSpace.s12),
            Text(
              '${s.smGoalTargetDate}: ${s.smDate(goal.targetDate!)}'
              '${_daysLeftSuffix(goal.targetDate!)}',
              style: v6.quietLabelStyle(tokens),
            ),
          ],
          if (live.isComplete) ...[
            const SizedBox(height: GardenSpace.s12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: GardenPillTag(
                label: s.smGoalCompleteLabel,
                icon: GardenIcons.checkCircleOutline,
                color: v6.progressEnd,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _daysLeftSuffix(DateTime target) {
    final days = dayEpoch(target) - dayEpoch(DateTime.now());
    if (days > 1) return s.smDaysLeft.smArgs([s.number(days)]);
    if (days == 1) return s.smTomorrow;
    if (days == 0) return s.smToday2;
    return s.smPastItsDate;
  }

  Widget _milestonesSection(BuildContext context, GoalItem goal) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GardenSectionTitle(
          title: s.smMilestonesTitle,
          subtitle: s.smMilestonesSubtitle,
          trailing: TextButton.icon(
            onPressed: () => _openMilestoneEditor(goal),
            style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
            icon: const GardenIcon(
              GardenIcons.addRounded,
              size: GardenIcon.small,
            ),
            label: Text(s.smAddMilestone),
          ),
        ),
        const SizedBox(height: GardenSpace.sectionHeaderGap),
        FutureBuilder<List<GoalMilestone>>(
          key: ValueKey('milestones-$_reloadTick'),
          future: ref.read(goalRepositoryProvider).listMilestones(goal.id),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const GardenSkeletonRegion(
                child: Column(
                  children: [
                    GardenSkeletonTile(),
                    SizedBox(height: GardenSpace.cardGap),
                    GardenSkeletonTile(),
                  ],
                ),
              );
            }
            if (snapshot.hasError) {
              return GardenProgramError(onRetry: _reload);
            }
            final milestones = snapshot.data ?? const <GoalMilestone>[];
            if (milestones.isEmpty) {
              return BigCard(
                child: GardenEmptyState(
                  illustration: programClayImage('flower', size: 80),
                  title: s.smNoMarkerMidWayYet,
                  message: s.smNoMilestoneIsRecordedForThisGoal,
                  actionLabel: s.smAddMilestone,
                  onAction: () => _openMilestoneEditor(goal),
                ),
              );
            }
            final nextPosition =
                milestones
                    .map((m) => m.position)
                    .fold<int>(-1, (a, b) => a > b ? a : b) +
                1;
            return Column(
              children: [
                for (final milestone in milestones) ...[
                  _MilestoneCard(
                    milestone: milestone,
                    onStep: (delta) async {
                      await ref
                          .read(goalRepositoryProvider)
                          .updateMilestoneValue(
                            milestone.id,
                            milestone.currentValue + delta,
                          );
                      _reload();
                    },
                    onEdit: () => _openMilestoneEditor(
                      goal,
                      milestone: milestone,
                      nextPosition: nextPosition,
                    ),
                    onDelete: () => _deleteMilestone(milestone),
                  ),
                  const SizedBox(height: GardenSpace.cardGap),
                ],
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton.icon(
                    onPressed: () =>
                        _openMilestoneEditor(goal, nextPosition: nextPosition),
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    icon: const GardenIcon(
                      GardenIcons.addRounded,
                      size: GardenIcon.small,
                    ),
                    label: Text(s.smAddMilestone),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}

/// One milestone: real current/target values, percent, capsule
/// progress, −/+ steppers (48dp) wired to the repository's
/// clamped update, and edit/delete actions. Delete is immediate
/// with SnackBar Undo. No milestone is ever invented here.
class _MilestoneCard extends ConsumerWidget {
  const _MilestoneCard({
    required this.milestone,
    required this.onStep,
    required this.onEdit,
    required this.onDelete,
  });

  final GoalMilestone milestone;
  final ValueChanged<double> onStep;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  String _formatValue(AppStrings s, double value) {
    final text = value == value.roundToDouble()
        ? value.round().toString()
        : value.toStringAsFixed(1);
    return s.digits(text);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final percent = (milestone.fraction * 100).round();
    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // Animated flag: filled morph when the milestone
              // completes, soft spring, reduce-motion instant.
              AnimatedGardenIcon(
                icon: GardenIcons.flagOutlined,
                filledIcon: GardenIcons.flagRounded,
                active: milestone.isComplete,
                moment: GardenIconMoment.morph,
                size: GardenIcon.medium,
                color: tokens.terracottaText,
                activeColor: v6.progressEnd,
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Text(
                  milestone.title,
                  style: tokens
                      .subtitleStyle(color: v6.onCard)
                      .copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              const SizedBox(width: GardenSpace.s8),
              Text(
                s.smPercentValue.smArgs([s.number(percent)]),
                style: v6.bigValueStyle(tokens).copyWith(fontSize: 20),
              ),
              IconButton(
                icon: const GardenIcon(
                  GardenIcons.editOutlined,
                  size: GardenIcon.small,
                ),
                tooltip: '${s.smEditMilestone} «${milestone.title}»',
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: onEdit,
              ),
              IconButton(
                icon: const GardenIcon(
                  GardenIcons.deleteOutline,
                  size: GardenIcon.small,
                ),
                tooltip: '${s.delete} «${milestone.title}»',
                color: tokens.berryText,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: onDelete,
              ),
            ],
          ),
          const SizedBox(height: GardenSpace.s12),
          GradientProgressBar(
            value: milestone.fraction,
            semanticLabel: s.smProgressOfMarker.smArgs([milestone.title]),
          ),
          const SizedBox(height: GardenSpace.s8),
          Row(
            children: [
              Expanded(
                child: Text(
                  s.smOfWithSuffix.smArgs([
                    _formatValue(s, milestone.currentValue),
                    _formatValue(s, milestone.targetValue),
                    milestone.dueDate == null
                        ? ''
                        : ' • ${s.smDate(milestone.dueDate!)}',
                  ]),
                  style: v6.quietLabelStyle(tokens),
                ),
              ),
              IconButton(
                icon: const GardenIcon(
                  GardenIcons.removeOutlined,
                  size: GardenIcon.small,
                ),
                tooltip: s.smDecreaseByOneUnit,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: milestone.currentValue > 0 ? () => onStep(-1) : null,
              ),
              IconButton(
                icon: const GardenIcon(
                  GardenIcons.addOutlined,
                  size: GardenIcon.small,
                ),
                tooltip: s.smIncreaseByOneUnit,
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                onPressed: milestone.isComplete ? null : () => onStep(1),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
