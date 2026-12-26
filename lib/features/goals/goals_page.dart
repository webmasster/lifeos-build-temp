import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/goals/goal_horizons.dart';
import '../../core/l10n/fa_strings.dart';
import '../../core/logic/dates.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../hubs/garden_v2_kit.dart';
import '../tasks/program_garden_widgets.dart';
import 'goal_detail_page.dart';
import 'goal_editor_sheet.dart';
import 'goal_repository.dart';
import 'goals_controller.dart';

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
                tag: Fa.navPlan,
                title: Fa.goals,
                subtitle: _heroSubtitle(goalsAsync),
                // Giant number = active goals, real count.
                // Unit included: a lone giant «۰» reads as a
                // tiny dot in Pinar (v8 screenshot).
                value: goalsAsync.when(
                  loading: () => '…',
                  error: (_, __) => '—',
                  data: (goals) =>
                      '${programFaInt(goals.where((g) => !g.isComplete).length)} هدف',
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
                  label: Fa.addGoal,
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
                      title: 'هنوز قله‌ای انتخاب نکردی',
                      message: Fa.noGoals,
                      actionLabel: Fa.addGoal,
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

  String _heroSubtitle(AsyncValue<List<GoalProgress>> goalsAsync) {
    return goalsAsync.when(
      loading: () => Fa.hubLoading,
      error: (_, __) => Fa.loadError,
      data: (goals) {
        if (goals.isEmpty) {
          return 'اولین قله‌ت رو انتخاب کن؛ باغت از همین‌جا بزرگ می‌شه.';
        }
        final active = goals.where((g) => !g.isComplete).length;
        final complete = goals.length - active;
        if (complete == 0) {
          return '${programFaInt(active)} قله جلوته؛ '
              'یکی‌یکی، با قدم‌های کوچیک.';
        }
        return '${programFaInt(active)} قله در راهه و '
            '${programFaInt(complete)} تا رو فتح کردی. آفرین به تو.';
      },
    );
  }
}

/// One goal on glass: progress ring, title, honest status, target
/// date with days left, horizon tag when the goal has one.
class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.progress});

  final GoalProgress progress;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final goal = progress.goal;
    final status = progress.isComplete
        ? Fa.goalCompleteLabel
        : progress.totalTasks == 0
        ? Fa.goalNoLinkedTasks
        : '${programFaInt(progress.completedTasks)} ${Fa.ofLabel} '
              '${programFaInt(progress.totalTasks)} ${Fa.navTasks}';
    final targetLine = goal.targetDate == null
        ? null
        : '${Fa.goalTargetDate}: ${formatJalali(goal.targetDate!)}'
              '${_daysLeftSuffix(goal.targetDate!)}';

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
      ].join('، '),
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
                progress.totalTasks == 0 ? '—' : '${programFaInt(percent)}٪',
                style: v6.bigValueStyle(tokens).copyWith(fontSize: 24),
              ),
            ],
          ),
          if (progress.totalTasks > 0) ...[
            const SizedBox(height: GardenSpace.s16),
            GradientProgressBar(
              value: progress.fraction,
              semanticLabel: 'پیشرفت هدف «${goal.title}»',
            ),
          ],
          if (goal.horizon != null) ...[
            const SizedBox(height: GardenSpace.s12),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: GardenPillTag(
                label: goal.horizon!.faLabel,
                icon: GardenIcons.terrainOutlined,
                color: v6.quietText,
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _daysLeftSuffix(DateTime target) {
    final days = dayEpoch(target) - dayEpoch(DateTime.now());
    if (days > 1) return ' • ${programFaInt(days)} روز مونده';
    if (days == 1) return ' • فردا';
    if (days == 0) return ' • امروز';
    return ' • از تاریخش گذشته';
  }
}
