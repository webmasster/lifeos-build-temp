import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/goals/goal_horizons.dart';
import '../../core/logic/dates.dart';
import '../../core/theme/garden_tokens.dart';
import '../hubs/garden_v2_kit.dart';
import '../tasks/program_garden_widgets.dart';
import 'goal_detail_page.dart';
import 'goal_editor_sheet.dart';
import 'goal_repository.dart';
import 'goals_controller.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Living Garden goals list, v6 «Iconly style»: mesh hero with
/// the active-goal count as the giant number, honest
/// active/complete label, black pill add, and one white
/// radius-32 card per real goal — clay mountain, big percent,
/// gradient progress. Tapping a goal opens [GoalDetailPage];
/// adding uses the existing [GoalEditorSheet].
class GoalsPage extends ConsumerWidget {
  const GoalsPage({super.key});

  Future<void> _openEditor(BuildContext context, WidgetRef ref) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => const GoalEditorSheet(),
    );
    await ref.read(goalsControllerProvider.notifier).refresh();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final goalsAsync = ref.watch(goalsControllerProvider);

    return GardenProgramBackground(
      child: RefreshIndicator(
        onRefresh: () => ref.read(goalsControllerProvider.notifier).refresh(),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: programPagePadding(context),
          children: [
            GardenV2Entrance(
              index: 0,
              child: GardenHeroHeader(
                assetPath: 'assets/images/garden/hero_goal.webp',
                art: ProgramHeroArt.mountain,
                tag: s.navPlan,
                title: s.smGoals3,
                subtitle: _heroSubtitle(s, goalsAsync),
                // Giant number = active goals, real count.
                // Unit included: a lone giant «۰» reads as a
                // tiny dot in Pinar (v8 screenshot).
                value: goalsAsync.when(
                  loading: () => '…',
                  error: (_, __) => '—',
                  data: (goals) => s.smGoals.smArgs([
                    s.number(goals.where((g) => !g.isComplete).length),
                  ]),
                ),
                trailing: programClayImage('goal_mountain', size: 56),
              ),
            ),
            const SizedBox(height: GardenSpace.cardGap),
            // No section header (v8): the hero already titles
            // the page. Add button only when goals exist — the
            // empty state carries its own action.
            if (goalsAsync.valueOrNull?.isNotEmpty ?? false)
              GardenV2Entrance(
                index: 1,
                child: BlackPillButton(
                  label: s.smAddGoal,
                  icon: GardenIcons.addRounded,
                  onPressed: () => _openEditor(context, ref),
                ),
              ),
            const SizedBox(height: GardenSpace.sectionHeaderGap),
            goalsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: GardenSpace.s16),
                child: GardenV2Skeleton(rows: 4),
              ),
              error: (_, __) => GardenProgramError(
                onRetry: () =>
                    ref.read(goalsControllerProvider.notifier).refresh(),
              ),
              data: (goals) {
                if (goals.isEmpty) {
                  return BigCard(
                    child: GardenEmptyState(
                      illustration: programClayImage('goal_mountain', size: 96),
                      title: s.smYouHaveNotChosenAPeakYet,
                      message: s.smNoGoals,
                      actionLabel: s.smAddGoal,
                      onAction: () => _openEditor(context, ref),
                    ),
                  );
                }
                return Column(
                  children: [
                    for (var i = 0; i < goals.length; i++) ...[
                      GardenV2Entrance(
                        index: 2 + i,
                        child: _GoalCard(progress: goals[i]),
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

  String _heroSubtitle(
    AppStrings s,
    AsyncValue<List<GoalProgress>> goalsAsync,
  ) {
    return goalsAsync.when(
      loading: () => s.hubLoading,
      error: (_, __) => s.loadError,
      data: (goals) {
        if (goals.isEmpty) {
          return s.smChooseYourFirstPeakYourGardenGrows;
        }
        final active = goals.where((g) => !g.isComplete).length;
        final complete = goals.length - active;
        if (complete == 0) {
          return s.smPeaksAheadOfYouOneByOne.smArgs([s.number(active)]);
        }
        return s.smPeaksOnTheWayAndYouConquered.smArgs([
          s.number(active),
          s.number(complete),
        ]);
      },
    );
  }
}

/// One goal on glass: progress ring, title, honest status, target
/// date with days left, horizon tag when the goal has one.
class _GoalCard extends ConsumerWidget {
  const _GoalCard({required this.progress});

  final GoalProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final goal = progress.goal;
    final status = progress.isComplete
        ? s.smGoalCompleteLabel
        : progress.totalTasks == 0
        ? s.smGoalNoLinkedTasks
        : '${s.number(progress.completedTasks)} ${s.ofLabel} '
              '${s.number(progress.totalTasks)} ${s.navTasks}';
    final targetLine = goal.targetDate == null
        ? null
        : '${s.smGoalTargetDate}: ${s.smDate(goal.targetDate!)}'
              '${_daysLeftSuffix(s, goal.targetDate!)}';

    void openDetail() => Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => GoalDetailPage(progress: progress),
      ),
    );
    final v6 = context.gardenV6;
    final percent = (progress.fraction * 100).round();
    return BigCard(
      onTap: openDetail,
      semanticLabel: [
        goal.title,
        status,
        if (targetLine != null) targetLine,
      ].join(s.smCommaSpace),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              programClayImage(
                progress.isComplete ? 'flower' : 'goal_mountain',
                size: 64,
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      goal.title,
                      style: tokens
                          .titleStyle(color: v6.onCard)
                          .copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: GardenSpace.s4),
                    Text(
                      status,
                      style: v6
                          .quietLabelStyle(
                            tokens,
                            color: progress.isComplete ? v6.progressEnd : null,
                          )
                          .copyWith(
                            fontWeight: progress.isComplete
                                ? FontWeight.w700
                                : FontWeight.w500,
                          ),
                    ),
                    if (targetLine != null) ...[
                      const SizedBox(height: GardenSpace.s4),
                      Text(targetLine, style: v6.quietLabelStyle(tokens)),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: GardenSpace.s8),
              // Big honest percent; «—» when no linked tasks.
              Text(
                progress.totalTasks == 0
                    ? '—'
                    : s.smPercentValue.smArgs([s.number(percent)]),
                style: v6.bigValueStyle(tokens).copyWith(fontSize: 24),
              ),
            ],
          ),
          if (progress.totalTasks > 0) ...[
            const SizedBox(height: GardenSpace.s16),
            GradientProgressBar(
              value: progress.fraction,
              semanticLabel: s.smProgressOfGoal.smArgs([goal.title]),
            ),
          ],
          if (goal.horizon != null) ...[
            const SizedBox(height: GardenSpace.s12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: GardenPillTag(
                label: goal.horizon!.label(s),
                icon: GardenIcons.terrainOutlined,
                color: v6.quietText,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _daysLeftSuffix(AppStrings s, DateTime target) {
    final days = dayEpoch(target) - dayEpoch(DateTime.now());
    if (days > 1) return s.smDaysLeft.smArgs([s.number(days)]);
    if (days == 1) return s.smTomorrow;
    if (days == 0) return s.smToday2;
    return s.smPastItsDate;
  }
}
