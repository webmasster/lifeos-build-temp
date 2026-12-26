import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/billing/entitlement_controller.dart';
import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/logic/dates.dart';
import '../../core/theme/garden_tokens.dart';
import '../achievements/achievements_page.dart';
import '../garden_growth/clay_art.dart';
import '../garden_growth/garden_plant_art.dart';
import '../habits/habit_repository.dart';
import '../hubs/garden_v2_kit.dart';
import '../habits/habits_controller.dart';
import '../premium/premium_gate.dart';
import 'challenge_models.dart';
import 'challenge_store.dart';

/// Garden challenges page, v6 «Iconly style»: mesh hero with the
/// giant real count (active path days done, or completed paths),
/// clay category tiles per program, BigCards with gradient path
/// progress and BlackPill CTAs. Joining plants the habit in the
/// garden; the day-dot path fills from that habit's real
/// check-ins; leaving is free and the plant stays. First
/// challenge free, full library premium (challenge_models.dart).
class ChallengesPage extends ConsumerStatefulWidget {
  const ChallengesPage({super.key});

  @override
  ConsumerState<ChallengesPage> createState() => _ChallengesPageState();
}

class _ChallengesPageState extends ConsumerState<ChallengesPage> {
  AppStrings get strings => ref.read(appStringsProvider);
  bool _celebrating = false;

  (String, GardenIconData) _clayFor(String programId) => switch (programId) {
    'early-morning' => (GardenClay.sun, GardenIcons.wbTwilightOutlined),
    'daily-reading' => (GardenClay.book, GardenIcons.menuBookOutlined),
    'no-added-sugar' => (GardenClay.apple, GardenIcons.ecoOutlined),
    'daily-walk' => (
      GardenClay.runningShoe,
      GardenIcons.directionsWalkOutlined,
    ),
    'enough-water' => (GardenClay.waterDrop, GardenIcons.waterDropOutlined),
    'calm-breathing' => (GardenClay.lotus, GardenIcons.airOutlined),
    _ => (GardenClay.goalMountain, GardenIcons.routeOutlined),
  };

  bool get _isPremium =>
      ref.read(entitlementControllerProvider).isPremiumAt(DateTime.now());

  Future<void> _join(ChallengeProgram program) async {
    final controller = ref.read(challengeControllerProvider.notifier);
    var result = await controller.join(program, isPremium: _isPremium);
    if (!mounted) return;
    if (result == ChallengeJoinResult.premiumRequired) {
      await showPaywall(context, PaywallTrigger.challenges);
      if (!mounted || !_isPremium) return;
      result = await controller.join(program, isPremium: true);
      if (!mounted) return;
    }
    if (result == ChallengeJoinResult.habitCapReached) {
      final activeCount =
          ref.read(habitsControllerProvider).valueOrNull?.length ?? 0;
      final allowed = await guardHabitCreation(
        context,
        ref,
        activeHabitCount: activeCount,
      );
      if (!mounted || !allowed) return;
      result = await controller.join(program, isPremium: _isPremium);
      if (!mounted) return;
    }
    final message = switch (result) {
      ChallengeJoinResult.joined =>
        '${strings.pathStartedPlantPrefix} ${strings.programTitle(program.id)} '
            '${strings.pathStartedSuffix} ${strings.programHabit(program.id)} '
            '${strings.plantedInGardenSuffix}',
      ChallengeJoinResult.alreadyActive => strings.alreadyOnPath,
      ChallengeJoinResult.premiumRequired =>
        strings.pathPremiumFirstFree,
      ChallengeJoinResult.habitCapReached =>
        strings.freeGardenCapPremium,
    };
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _leave(ChallengeProgram program) async {
    await ref.read(challengeControllerProvider.notifier).leave(program.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${strings.leftPathPrefix} ${strings.programTitle(program.id)}'
          '${strings.leftPathPlantSuffix} ${strings.programHabit(program.id)} '
          '${strings.plantStaysDeleteSuffix}',
        ),
      ),
    );
  }

  Future<void> _checkIn(
    ChallengeProgram program,
    HabitProgress progress,
  ) async {
    try {
      await ref.read(habitsControllerProvider.notifier).checkInToday(progress);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.todayCheckinFailed)),
      );
      return;
    }
    final checkedDays = {...progress.checkedDays, dayEpoch(DateTime.now())};
    final newlyCompleted = await ref
        .read(challengeControllerProvider.notifier)
        .syncCompletion(program, checkedDays: checkedDays);
    if (!mounted) return;
    if (newlyCompleted) {
      await _celebrate(program);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${strings.wellDoneTodayPathPrefix} ${strings.programTitle(program.id)} '
            '${strings.recordedSuffix}',
          ),
        ),
      );
    }
  }

  Future<void> _celebrate(ChallengeProgram program) async {
    if (_celebrating || !mounted) return;
    _celebrating = true;
    await showDialog<void>(
      context: context,
      builder: (context) {
        final tokens = context.garden;
        final v6 = context.gardenV6;
        return AlertDialog(
          backgroundColor: v6.card,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCard),
          ),
          title: Text(
            '${strings.pathStartedPlantPrefix} ${strings.programTitle(program.id)} '
            '${strings.pathFinishedSuffix}',
            style: tokens.headlineStyle(color: v6.onCard),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  const GardenPlantArt(stage: PlantStage.blooming, size: 176),
                  const SizedBox.square(
                    dimension: 176,
                    child: GardenCelebrationBloom(size: 176),
                  ),
                  const PositionedDirectional(
                    bottom: 0,
                    end: 0,
                    child: ClayArt(
                      asset: GardenClay.trophy,
                      fallbackIcon: GardenIcons.emojiEventsOutlined,
                      size: 56,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: GardenSpace.s16),
              Text(
                '${strings.number(program.days)} ${strings.daysWithPlantSuffix} '
                '${strings.programHabit(program.id)} ${strings.bloomedPlantStaysSuffix}',
                textAlign: TextAlign.center,
                style: v6.quietLabelStyle(tokens),
              ),
            ],
          ),
          actions: [
            BlackPillButton(
              label: strings.greatWord,
              expand: false,
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
    _celebrating = false;
    await ref
        .read(challengeControllerProvider.notifier)
        .markCelebrationSeen(program.id);
  }

  void _maybeSyncCompletions(
    ChallengeState challenges,
    List<HabitProgress> habits,
  ) {
    for (final enrollment in challenges.enrollments) {
      final program = challengeProgramById(enrollment.programId);
      if (program == null) continue;
      if (enrollment.status == ChallengeStatus.completed &&
          !enrollment.celebrationSeen) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _celebrate(program);
        });
        return;
      }
      if (enrollment.status != ChallengeStatus.active) continue;
      final progress = habits
          .where((h) => h.habit.id == enrollment.habitId)
          .firstOrNull;
      if (progress == null) continue;
      final computed = challengeProgress(
        program: program,
        enrollment: enrollment,
        checkedDays: progress.checkedDays,
        todayEpoch: dayEpoch(DateTime.now()),
      );
      if (computed.isComplete) {
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (!mounted) return;
          final newly = await ref
              .read(challengeControllerProvider.notifier)
              .syncCompletion(program, checkedDays: progress.checkedDays);
          if (newly && mounted) await _celebrate(program);
        });
        return;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final challenges = ref.watch(challengeControllerProvider);
    final habitsAsync = ref.watch(habitsControllerProvider);
    final habits = habitsAsync.valueOrNull ?? const <HabitProgress>[];
    final isPremium = ref
        .watch(entitlementControllerProvider)
        .isPremiumAt(DateTime.now());
    if (challenges.loaded && habitsAsync.hasValue) {
      _maybeSyncCompletions(challenges, habits);
    }

    // Giant hero number from real data: active path progress if
    // any, else completed paths, else the library size to explore.
    final active = challenges.enrollments
        .where((e) => e.status == ChallengeStatus.active)
        .toList();
    String heroValue;
    String heroLabel;
    double heroFraction = 0;
    if (active.isNotEmpty) {
      final enrollment = active.first;
      final program = challengeProgramById(enrollment.programId);
      final habit = habits
          .where((h) => h.habit.id == enrollment.habitId)
          .firstOrNull;
      if (program != null && habit != null) {
        final progress = challengeProgress(
          program: program,
          enrollment: enrollment,
          checkedDays: habit.checkedDays,
          todayEpoch: dayEpoch(DateTime.now()),
        );
        heroValue =
            '${strings.number(progress.doneDays)} ${strings.ofLabel} ${strings.number(progress.totalDays)}';
        heroLabel =
            '${strings.heroDaysDonePathSuffix} ${strings.programTitle(program.id)} '
            '${strings.heroDonePathWaitsSuffix}';
        heroFraction = progress.fraction;
      } else {
        heroValue = strings.number(active.length);
        heroLabel = strings.heroActivePath;
      }
    } else if (challenges.completedProgramIds.isNotEmpty) {
      heroValue = strings.number(challenges.completedProgramIds.length);
      heroLabel = strings.heroBloomedWellDone;
      heroFraction = 1;
    } else {
      heroValue = strings.number(challengePrograms.length);
      heroLabel = strings.heroGrowthFirstFree;
    }

    return Scaffold(
      backgroundColor: tokens.background,
      body: Directionality(
        textDirection: strings.language.direction,
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              GardenSpace.page,
              GardenSpace.s16,
              GardenSpace.page,
              GardenSpace.s48,
            ),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Semantics(
                    container: true,
                    button: true,
                    label: strings.backWord,
                    onTap: () => Navigator.of(context).pop(),
                    child: ExcludeSemantics(
                      child: GardenPressable(
                        child: Material(
                          color: v6.card,
                          shape: const CircleBorder(),
                          child: InkWell(
                            customBorder: const CircleBorder(),
                            onTap: () => Navigator.of(context).pop(),
                            child: SizedBox.square(
                              dimension: GardenV6Tokens.secondaryHeight,
                              child: Center(
                                child: GardenIcon(
                                  GardenIcons.arrowForwardOutlined,
                                  color: v6.onCard,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: GardenSpace.s12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.gardenChallengesTitle,
                          style: tokens
                              .titleStyle(color: v6.onCard)
                              .copyWith(
                                fontSize: 28,
                                fontWeight: FontWeight.w700,
                                height: 1.4,
                              ),
                        ),
                        Text(
                          strings.pickPathStepHint,
                          style: v6.quietLabelStyle(tokens),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: GardenSpace.s20),
              MeshHero(
                eyebrow: strings.yourGrowthPathsEyebrow,
                value: heroValue,
                label: heroLabel,
                semanticLabel: '$heroValue; $heroLabel',
                child: GradientProgressBar(
                  value: heroFraction,
                  semanticLabel: strings.activePathProgress,
                ),
              ),
              if (!isPremium) ...[
                const SizedBox(height: GardenSpace.s12),
                Text(
                  challenges.firstJoinedProgramId == null
                      ? strings.firstChallengeFreeRestPremium
                      : strings.firstPathFreeReturnPremium,
                  style: v6.quietLabelStyle(tokens),
                ),
              ],
              // No clay-tile row (v8): it duplicated the program
              // cards below and its tiles were not tappable.
              const SizedBox(height: GardenSpace.cardGap),
              const AchievementsEntryCard(),
              const SizedBox(height: GardenSpace.sectionGap),
              if (!challenges.loaded || habitsAsync.isLoading)
                const GardenV2Skeleton(rows: 4)
              else
                for (var i = 0; i < challengePrograms.length; i++) ...[
                  GardenV2Entrance(
                    index: i + 1,
                    child: _programCard(
                      challengePrograms[i],
                      challenges: challenges,
                      habits: habits,
                      isPremium: isPremium,
                    ),
                  ),
                  if (i + 1 < challengePrograms.length)
                    const SizedBox(height: GardenSpace.cardGap),
                ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _programCard(
    ChallengeProgram program, {
    required ChallengeState challenges,
    required List<HabitProgress> habits,
    required bool isPremium,
  }) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final enrollment = challenges.enrollmentFor(program.id);
    final isActive = enrollment?.status == ChallengeStatus.active;
    final isCompleted =
        enrollment?.status == ChallengeStatus.completed ||
        challenges.completedProgramIds.contains(program.id);
    final locked = !canJoinChallengeLibrary(
      programId: program.id,
      isPremium: isPremium,
      firstJoinedProgramId: challenges.firstJoinedProgramId,
    );
    final habitProgress = enrollment == null
        ? null
        : habits.where((h) => h.habit.id == enrollment.habitId).firstOrNull;
    final progress = enrollment == null || habitProgress == null
        ? null
        : challengeProgress(
            program: program,
            enrollment: enrollment,
            checkedDays: habitProgress.checkedDays,
            todayEpoch: dayEpoch(DateTime.now()),
          );
    final fraction = progress?.fraction ?? 0.0;
    final stage = isCompleted
        ? PlantStage.blooming
        : !isActive
        ? PlantStage.seed
        : fraction >= 0.75
        ? PlantStage.growing
        : fraction >= 0.4
        ? PlantStage.sapling
        : fraction > 0
        ? PlantStage.sprout
        : PlantStage.seed;
    final (clayAsset, clayIcon) = _clayFor(program.id);

    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 96,
                child: ClayWell(
                  height: 96,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      GardenPlantArt(
                        stage: stage,
                        size: 88,
                        semanticLabel:
                            '${strings.pathPlantPrefix} ${strings.programTitle(program.id)}, '
                            '${strings.stageCommaWord} ${strings.plantStageLabel(stage.index)}',
                      ),
                      PositionedDirectional(
                        bottom: 2,
                        end: 2,
                        child: ClayArt(
                          asset: clayAsset,
                          fallbackIcon: clayIcon,
                          size: 36,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.programTitle(program.id),
                      style: tokens
                          .subtitleStyle(color: v6.onCard)
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 18),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          strings.number(program.days),
                          style: v6.bigValueStyle(tokens),
                        ),
                        const SizedBox(width: GardenSpace.s8),
                        Flexible(
                          child: Text(
                            strings.daySuffixWord,
                            style: v6.quietLabelStyle(tokens),
                          ),
                        ),
                      ],
                    ),
                    Wrap(
                      spacing: GardenSpace.s8,
                      runSpacing: GardenSpace.s4,
                      children: [
                        if (locked)
                          GardenV6Pill(
                            label: strings.premiumWord,
                            icon: GardenIcons.lockOutline,
                          ),
                        if (isActive)
                          GardenV6Pill(
                            label: strings.inProgressWord,
                            icon: GardenIcons.ecoOutlined,
                          ),
                        if (isCompleted && !isActive)
                          GardenV6Pill(
                            label: strings.bloomedWord,
                            icon: GardenIcons.localFloristOutlined,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: GardenSpace.s12),
          Text(strings.programSubtitle(program.id), style: v6.quietLabelStyle(tokens)),
          const SizedBox(height: GardenSpace.s4),
          Text(
            '${strings.thisPathPlantPrefix} ${strings.programHabit(program.id)}',
            style: v6.quietLabelStyle(tokens),
          ),
          if (isCompleted && !isActive) ...[
            const SizedBox(height: GardenSpace.s8),
            Row(
              children: [
                const ClayArt(
                  asset: GardenClay.flower,
                  fallbackIcon: GardenIcons.localFloristOutlined,
                  size: 28,
                ),
                const SizedBox(width: GardenSpace.s8),
                Expanded(
                  child: Text(
                    strings.completedBloomedPath,
                    style: v6
                        .quietLabelStyle(tokens, color: v6.onCard)
                        .copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ],
          if (isActive && enrollment != null) ...[
            const SizedBox(height: GardenSpace.s16),
            if (habitProgress == null)
              Text(
                strings.pathPlantDeletedHint,
                style: v6.quietLabelStyle(tokens),
              )
            else if (progress != null) ...[
              _PathDots(program: program, progress: progress),
              const SizedBox(height: GardenSpace.s12),
              GradientProgressBar(
                value: fraction,
                semanticLabel:
                    '${strings.pathProgressPrefix} ${strings.programTitle(program.id)}: '
                    '${strings.number(progress.doneDays)} ${strings.ofLabel} '
                    '${strings.number(progress.totalDays)} ${strings.dayUnit}',
              ),
              const SizedBox(height: GardenSpace.s8),
              Text(
                '${strings.number(progress.doneDays)} ${strings.ofLabel} '
                '${strings.number(progress.totalDays)} ${strings.daysDoneSuffix}'
                '${progress.todayDone ? strings.todayRecordedWellDoneSuffix : ''}',
                style: v6.quietLabelStyle(tokens),
              ),
            ],
            const SizedBox(height: GardenSpace.s16),
            if (habitProgress != null && !(progress?.todayDone ?? false)) ...[
              BlackPillButton(
                label: strings.didItTodayLabel,
                icon: GardenIcons.waterDropOutlined,
                onPressed: () => _checkIn(program, habitProgress),
              ),
              const SizedBox(height: GardenSpace.s8),
            ],
            GardenButton(
              label: strings.leavePathLabel,
              kind: GardenButtonKind.ghost,
              expand: true,
              onPressed: () => _leave(program),
            ),
          ] else ...[
            const SizedBox(height: GardenSpace.s16),
            BlackPillButton(
              label: locked
                  ? strings.startWithPremiumLabel
                  : enrollment == null
                  ? strings.startThisPathLabel
                  : strings.restartItLabel,
              icon: locked
                  ? GardenIcons.lockOutline
                  : GardenIcons.localFloristOutlined,
              onPressed: () => _join(program),
            ),
          ],
        ],
      ),
    );
  }
}

/// Day-dot path: filled from real check-ins, next dot ringed.
/// Decorative; summary text carries the meaning.
class _PathDots extends ConsumerWidget {
  const _PathDots({required this.program, required this.progress});

  final ChallengeProgram program;
  final ChallengeProgress progress;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Semantics(
      label:
          '${strings.pathStartedPlantPrefix} ${strings.programTitle(program.id)}: '
          '${strings.number(progress.doneDays)} '
          '${strings.ofLabel} ${strings.number(progress.totalDays)} ${strings.daysDoneSuffix}',
      child: ExcludeSemantics(
        child: Wrap(
          spacing: GardenSpace.s8,
          runSpacing: GardenSpace.s8,
          children: [
            for (var i = 0; i < progress.totalDays; i++)
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // Borderless: done = CTA disc + check, current
                  // day = deeper CTA wash + bold onCard numeral,
                  // future = segment track.
                  color: i < progress.doneDays
                      ? v6.cta
                      : i == progress.doneDays && !progress.isComplete
                      ? v6.cta.withValues(alpha: v6.isDark ? 0.32 : 0.18)
                      : v6.segmentTrack,
                ),
                child: Center(
                  child: i < progress.doneDays
                      ? GardenIcon(
                          GardenIcons.checkRounded,
                          size: 16,
                          color: v6.onCta,
                        )
                      : Text(
                          strings.number(i + 1),
                          style: v6
                              .quietLabelStyle(
                                tokens,
                                color:
                                    i == progress.doneDays &&
                                        !progress.isComplete
                                    ? v6.onCard
                                    : null,
                              )
                              .copyWith(
                                fontWeight:
                                    i == progress.doneDays &&
                                        !progress.isComplete
                                    ? FontWeight.w800
                                    : FontWeight.w700,
                                fontSize: 12,
                              ),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Entry card on the garden page (v6 BigCard + clay trophy).
class ChallengesEntryCard extends ConsumerWidget {
  const ChallengesEntryCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final challenges = ref.watch(challengeControllerProvider);
    final active = challenges.enrollments
        .where((e) => e.status == ChallengeStatus.active)
        .toList();
    final subtitle = active.isNotEmpty
        ? '${strings.onPathPrefix} ${strings.programTitle(active.first.programId)}'
              '${strings.continueItSuffix}'
        : challenges.completedProgramIds.isNotEmpty
        ? '${strings.number(challenges.completedProgramIds.length)} '
              '${strings.pathsBloomedPickNewSuffix}'
        : strings.paths721FirstFree;
    final stage = challenges.completedProgramIds.isNotEmpty
        ? PlantStage.blooming
        : active.isNotEmpty
        ? PlantStage.sapling
        : PlantStage.seed;
    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      onTap: () => Navigator.of(
        context,
      ).push(MaterialPageRoute<void>(builder: (_) => const ChallengesPage())),
      semanticLabel: '${strings.gardenChallengesTitle}. $subtitle',
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: ClayWell(
              height: 80,
              child: GardenPlantArt(stage: stage, size: 72),
            ),
          ),
          const SizedBox(width: GardenSpace.s12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.gardenChallengesTitle,
                  style: tokens
                      .subtitleStyle(color: v6.onCard)
                      .copyWith(fontWeight: FontWeight.w700, fontSize: 17),
                ),
                Text(subtitle, style: v6.quietLabelStyle(tokens)),
              ],
            ),
          ),
          const ClayArt(
            asset: GardenClay.trophy,
            fallbackIcon: GardenIcons.emojiEventsOutlined,
            size: 44,
          ),
          const SizedBox(width: GardenSpace.s4),
          GardenIcon(GardenIcons.chevronLeftOutlined, color: v6.quietText),
        ],
      ),
    );
  }
}
