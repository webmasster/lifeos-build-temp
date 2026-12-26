import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_learning_coach.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import '../coach/v6_lane_widgets.dart';
import 'learning_controller.dart';
import 'learning_repository.dart';
import 'path_detail_page.dart';
import 'path_editor_sheet.dart';

/// Learning tab — Living Garden «من», v6 «Iconly style»: a mesh
/// hero carrying real study minutes as the giant number, clay
/// book/tree/trophy category tiles, StatFact facts and white
/// radius-32 BigCards. Paths, today's spaced-repetition reviews
/// and report cards, all from the real local database; empty
/// states are honest. Presentation only — path/quiz/SRS flows
/// are unchanged.
class LearningPage extends ConsumerWidget {
  const LearningPage({super.key});

  void _openEditor(BuildContext context, [LearningPath? path]) {
    showGardenChromeSheet<void>(
      context,
      builder: (_) => PathEditorSheet(path: path),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final section = ref.watch(selectedLearningSectionProvider);
    final async = ref.watch(learningControllerProvider);
    final tokens = context.garden;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: GardenPageBackground(
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            tokens.pageMargin,
            tokens.spacingLg,
            tokens.pageMargin,
            // + floating-dock clearance (see app_shell).
            tokens.spacingXxl + MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            async.when(
              loading: () => const GardenSkeleton(),
              error: (e, _) => GardenEmptyState(
                title: s.lcLoadFailedTitle,
                message: s.loadError,
                actionLabel: s.lcRetry,
                onAction: () =>
                    ref.read(learningControllerProvider.notifier).refresh(),
              ),
              data: (state) => GardenEntrance(
                child: _TreeHero(
                  state: state,
                  section: section,
                  onSection: (value) =>
                      ref.read(selectedLearningSectionProvider.notifier).state =
                          value,
                ),
              ),
            ),
            SizedBox(height: tokens.spacingLg),
            GardenEntrance(
              index: 1,
              child: SegmentedPillToggle<int>(
                values: const [0, 1, 2],
                labels: [
                  s.lcLearningPaths,
                  s.lcLearningReviews,
                  s.lcLearningReport,
                ],
                selected: section,
                onChanged: (value) =>
                    ref.read(selectedLearningSectionProvider.notifier).state =
                        value,
              ),
            ),
            SizedBox(height: tokens.spacingLg),
            async.when(
              loading: () => const SizedBox.shrink(),
              error: (e, _) => const SizedBox.shrink(),
              data: (state) {
                if (section == 1) return _ReviewsSection(state: state);
                if (section == 2) {
                  return _ReportSection(
                    cards: state.reportCards,
                    onAdd: () => _openEditor(context),
                  );
                }
                return _PathsSection(
                  state: state,
                  onAdd: () => _openEditor(context),
                  onEdit: (p) => _openEditor(context, p),
                  onOpen: (p) => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => PathDetailPage(pathId: p.id),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
      // Lifted above the floating dock overlay (see app_shell).
      floatingActionButton: section == 0
          ? Padding(
              padding: EdgeInsets.only(bottom: gardenFabBottomPadding(context)),
              child: GardenProminentFab(
                label: s.lcAddPath,
                icon: GardenIcons.addRounded,
                onPressed: () => _openEditor(context),
              ),
            )
          : null,
    );
  }
}

/// v6 mesh hero (real study minutes) + clay category tiles +
/// StatFact facts from real report cards.
class _TreeHero extends ConsumerWidget {
  const _TreeHero({
    required this.state,
    required this.section,
    required this.onSection,
  });

  final LearningState state;
  final int section;
  final ValueChanged<int> onSection;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final studyMinutes = state.reportCards.fold<int>(
      0,
      (sum, c) => sum + c.totalStudyMinutes,
    );
    final completedSteps = state.reportCards.fold<int>(
      0,
      (sum, c) => sum + c.completedSteps,
    );
    final totalSteps = state.reportCards.fold<int>(
      0,
      (sum, c) => sum + c.totalSteps,
    );

    // v8 declutter: no StatFact bento repeating the tile badges
    // (paths/reviews counts) and hero progress.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MeshHero(
          eyebrow: s.lcLearning,
          trailing: ClayImage(
            ClayAssets.book,
            size: 56,
            semanticLabel: s.lcLearningBookSemantic,
          ),
          value: s.lcMinutesValue(gardenFaNum(studyMinutes, s)),
          label: studyMinutes > 0 ? s.lcStudySoFar : s.lcPlantFirstBranch,
          child: GradientProgressBar(
            value: totalSteps > 0 ? completedSteps / totalSteps : 0,
            semanticLabel: s.lcStepsDoneSemantic(
              gardenFaNum(completedSteps, s),
              gardenFaNum(totalSteps, s),
            ),
          ),
        ),
        SizedBox(height: tokens.cardGap),
        BigCard(
          child: V6ClayGrid(
            columns: 3,
            tiles: [
              V6ClayTileData(
                label: s.lcLearningPaths,
                asset: ClayAssets.book,
                badgeLabel: gardenFaNum(state.paths.length, s),
                selected: section == 0,
                onTap: () => onSection(0),
              ),
              V6ClayTileData(
                label: s.lcLearningReviews,
                asset: ClayAssets.clock,
                badgeLabel: state.dueReviews.isEmpty
                    ? null
                    : gardenFaNum(state.dueReviews.length, s),
                selected: section == 1,
                onTap: () => onSection(1),
              ),
              V6ClayTileData(
                label: s.lcLearningReport,
                asset: ClayAssets.trophy,
                selected: section == 2,
                onTap: () => onSection(2),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PathsSection extends ConsumerWidget {
  const _PathsSection({
    required this.state,
    required this.onAdd,
    required this.onEdit,
    required this.onOpen,
  });

  final LearningState state;
  final VoidCallback onAdd;
  final void Function(LearningPath) onEdit;
  final void Function(LearningPath) onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    if (state.paths.isEmpty) {
      return GardenEmptyState(
        title: s.lcNoBranchYet,
        message: s.lcNoPaths,
        actionLabel: s.lcAddPath,
        onAction: onAdd,
      );
    }
    final cards = {for (final c in state.reportCards) c.path.id: c};
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final path in state.paths) ...[
          _PathCard(
            path: path,
            card: cards[path.id],
            onOpen: () => onOpen(path),
            onEdit: () => onEdit(path),
          ),
          SizedBox(height: tokens.cardGap),
        ],
      ],
    );
  }
}

class _PathCard extends ConsumerWidget {
  const _PathCard({
    required this.path,
    required this.card,
    required this.onOpen,
    required this.onEdit,
  });

  final LearningPath path;
  final PathReportCard? card;
  final VoidCallback onOpen;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final theme = Theme.of(context);
    final tokens = context.garden;
    final completed = card?.completedSteps ?? 0;
    final total = card?.totalSteps ?? 0;
    // No semanticLabel here: it would ExcludeSemantics the edit
    // button inside the card. Title + progress text stay readable.
    return GardenGlassSection(
      onTap: onOpen,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (total > 0)
            GardenProgressRing(
              completed: completed,
              total: total,
              size: GardenSpace.s48 + GardenSpace.s24,
            )
          else
            DecoratedBox(
              decoration: BoxDecoration(
                color: tokens.successText.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              child: SizedBox(
                width: GardenSpace.s48 + GardenSpace.s24,
                height: GardenSpace.s48 + GardenSpace.s24,
                child: GardenIcon(
                  GardenIcons.ecoOutlined,
                  color: tokens.successText,
                  size: tokens.spacingXxxl,
                ),
              ),
            ),
          SizedBox(width: tokens.spacingMd),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        path.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          height: 1.6,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onEdit,
                      icon: const GardenIcon(GardenIcons.editOutlined),
                      tooltip: s.lcEditPath,
                      constraints: const BoxConstraints(
                        minWidth: 48,
                        minHeight: 48,
                      ),
                    ),
                  ],
                ),
                if (path.description.isNotEmpty)
                  Text(
                    path.description,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: tokens.mutedText,
                      height: 1.8,
                    ),
                  ),
                SizedBox(height: tokens.spacingSm),
                Text(
                  total == 0
                      ? s.lcPathNoSteps
                      : s.lcStepsOf(
                          gardenFaNum(completed, s),
                          gardenFaNum(total, s),
                        ),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: tokens.mutedText,
                    height: 1.7,
                  ),
                ),
                if (total > 0) ...[
                  SizedBox(height: tokens.spacingSm),
                  GardenProgressLine(
                    fraction: completed / total,
                    color: tokens.successText,
                    semanticLabel: s.lcPathProgressSemantic(
                      path.title,
                      gardenFaNum(completed, s),
                      gardenFaNum(total, s),
                    ),
                  ),
                ],
                if (card != null && card!.streakDays > 0) ...[
                  SizedBox(height: tokens.spacingXs),
                  GardenPillTag(
                    label: s.lcStreakDays(gardenFaNum(card!.streakDays, s)),
                    icon: GardenIcons.localFireDepartmentOutlined,
                    color: tokens.warningText,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReviewsSection extends ConsumerWidget {
  const _ReviewsSection({required this.state});

  final LearningState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    if (state.dueReviews.isEmpty) {
      // Reviews only exist once a path has steps; the CTA takes
      // the user to the paths section to start one.
      return GardenEmptyState(
        title: s.lcNoReviewsToday,
        message: s.lcNoReviewsDue,
        actionLabel: s.lcLearningPaths,
        onAction: () =>
            ref.read(selectedLearningSectionProvider.notifier).state = 0,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final due in state.dueReviews) ...[
          GardenGlassSection(
            padding: EdgeInsets.zero,
            child: ListTile(
              minTileHeight: 56,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: GardenSpace.s16,
                vertical: GardenSpace.s8,
              ),
              leading: GardenRowLeading(
                icon: GardenIcons.replayOutlined,
                color: tokens.warningText,
              ),
              title: Text(due.step.title),
              subtitle: Text(due.pathTitle),
              trailing: GardenButton(
                label: s.lcMarkReviewDone,
                kind: GardenButtonKind.secondary,
                onPressed: () async {
                  await ref
                      .read(learningRepositoryProvider)
                      .markReviewDone(due.step.id);
                  await ref.read(learningControllerProvider.notifier).refresh();
                },
              ),
            ),
          ),
          SizedBox(height: tokens.cardGap),
        ],
      ],
    );
  }
}

class _ReportSection extends ConsumerWidget {
  const _ReportSection({required this.cards, required this.onAdd});

  final List<PathReportCard> cards;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    if (cards.isEmpty) {
      return GardenEmptyState(
        title: s.lcNoBranchYet,
        message: s.lcNoPaths,
        actionLabel: s.lcAddPath,
        onAction: onAdd,
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final card in cards) ...[
          _ReportCard(card: card),
          SizedBox(height: tokens.cardGap),
        ],
      ],
    );
  }
}

class _ReportCard extends ConsumerWidget {
  const _ReportCard({required this.card});

  final PathReportCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final theme = Theme.of(context);
    final tokens = context.garden;
    final best = card.bestScore == null
        ? '—'
        : '${gardenFaNum(card.bestScore!, s)}/${gardenFaNum(card.bestTotal!, s)}';
    final last = card.lastScore == null
        ? '—'
        : '${gardenFaNum(card.lastScore!, s)}/${gardenFaNum(card.lastTotal!, s)}';
    return GardenGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GardenSectionHeader(
            title: card.path.title,
            icon: GardenIcons.accountTreeOutlined,
            iconColor: tokens.successText,
          ),
          SizedBox(height: tokens.sectionHeaderGap),
          _ReportRow(
            s.lcReportStepsCompleted,
            s.lcOfTotal(
              gardenFaNum(card.completedSteps, s),
              gardenFaNum(card.totalSteps, s),
            ),
          ),
          _ReportRow(s.lcReportReviewsDone, gardenFaNum(card.reviewsDone, s)),
          _ReportRow(s.lcReportQuizAttempts, gardenFaNum(card.quizAttempts, s)),
          _ReportRow(s.lcReportBest, best),
          _ReportRow(s.lcReportLast, last),
          _ReportRow(s.lcReportStreak, gardenFaNum(card.streakDays, s)),
          _ReportRow(
            s.lcReportStudyMinutes,
            gardenFaNum(card.totalStudyMinutes, s),
          ),
          if (card.totalSteps == 0 && card.quizAttempts == 0)
            Padding(
              padding: EdgeInsets.only(top: tokens.spacingSm),
              child: Text(
                s.lcReportCardEmpty,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: tokens.mutedText,
                  height: 1.8,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ReportRow extends StatelessWidget {
  const _ReportRow(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Padding(
      padding: EdgeInsets.symmetric(vertical: tokens.spacingXs),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          // Fixed value column: report cards align as a table.
          SizedBox(
            width: GardenSpace.s40 + GardenSpace.s32,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: tokens.subtitleStyle(),
            ),
          ),
        ],
      ),
    );
  }
}
