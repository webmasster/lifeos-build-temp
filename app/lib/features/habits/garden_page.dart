import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/navigation/nav_model.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../challenges/challenges_page.dart';
import '../garden_growth/clay_art.dart';
import '../garden_growth/garden_plant_art.dart';
import '../garden_growth/reserve_drops.dart';
import '../hubs/garden_v2_kit.dart';
import '../today/living_header.dart';
import 'habit_repository.dart';
import 'habits_controller.dart';
import 'habits_page.dart';

/// The «باغ» page, v6 «Iconly style»: a mesh-gradient hero with
/// ONE giant real number (watered today / total), white radius-32
/// BigCards, each plant a 3D render on a soft well with a short
/// title, one bold watering-days number, one quiet line, reserve
/// drops visible, and a circular watering quick-action whose drop
/// morphs (AnimatedGardenIcon watering moment). Tap card or button
/// = today's real check-in, with Undo. A thirsty plant gets a soft
/// warm highlight and gentle copy — it waits for you, it never
/// dies, and nothing here is punitive.
///
/// [footer] is rendered under the garden in every state — the hub
/// passes the quit card there so ترک stays reachable from باغ even
/// while habits load or the garden is still empty.
class GardenPage extends ConsumerStatefulWidget {
  const GardenPage({super.key, this.footer, this.now});

  final Widget? footer;

  /// Clock seam for golden tests; production uses the device clock.
  final DateTime? now;

  @override
  ConsumerState<GardenPage> createState() => _GardenPageState();
}

class _GardenPageState extends ConsumerState<GardenPage> {
  AppStrings get strings => ref.read(appStringsProvider);
  String? _wateringId;
  Timer? _wateringTimer;

  @override
  void dispose() {
    _wateringTimer?.cancel();
    super.dispose();
  }


  void _showSnack(
    ScaffoldMessengerState messenger,
    String message, {
    String? habitId,
  }) {
    final v6 = context.gardenV6;
    messenger
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: TextStyle(color: v6.onCta, height: 1.6),
          ),
          backgroundColor: v6.cta,
          behavior: SnackBarBehavior.floating,
          margin: gardenSnackBarMargin(context),
          duration: const Duration(seconds: 5),
          action: habitId == null
              ? null
              : SnackBarAction(
                  label: strings.todayUndo,
                  textColor: v6.onCta,
                  onPressed: () => _undoWatering(messenger, habitId),
                ),
        ),
      );
  }

  Future<void> _undoWatering(
    ScaffoldMessengerState messenger,
    String habitId,
  ) async {
    final current = ref.read(habitsControllerProvider).valueOrNull;
    final progress = current?.where((p) => p.habit.id == habitId).firstOrNull;
    if (progress == null || !progress.todayDone) return;
    try {
      await ref
          .read(habitsControllerProvider.notifier)
          .undoCheckInToday(progress);
    } catch (_) {
      _showSnack(messenger, strings.undoFailedRetry);
    }
  }

  /// Tap a plant = water it: today's real check-in, optimistic in
  /// the controller so the plant grows in place. Tapping an
  /// already-watered plant never silently unchecks it — it offers
  /// Undo in the snackbar instead.
  Future<void> _water(HabitProgress progress) async {
    final messenger = ScaffoldMessenger.of(context);
    if (progress.todayDone) {
      _showSnack(
        messenger,
        '${progress.habit.title} ${strings.plantWateredSatedSuffix}',
        habitId: progress.habit.id,
      );
      return;
    }
    setState(() => _wateringId = progress.habit.id);
    _wateringTimer?.cancel();
    _wateringTimer = Timer(const Duration(milliseconds: 950), () {
      if (mounted) setState(() => _wateringId = null);
    });
    try {
      await ref.read(habitsControllerProvider.notifier).checkInToday(progress);
      final updated = ref
          .read(habitsControllerProvider)
          .valueOrNull
          ?.where((p) => p.habit.id == progress.habit.id)
          .firstOrNull;
      final earnedDrop =
          updated != null &&
          updated.reserve.cumulativeWateringDays > 0 &&
          updated.reserve.cumulativeWateringDays % wateringDaysPerDrop == 0;
      _showSnack(
        messenger,
        earnedDrop
            ? '${strings.wellDonePrefix} ${progress.habit.title} '
                  '${strings.plantWateredReserveSuffix}'
            : '${strings.wellDonePrefix} ${progress.habit.title} '
                  '${strings.plantWateredSuffix}',
        habitId: progress.habit.id,
      );
    } catch (_) {
      _showSnack(messenger, strings.wateringSaveFailedRetry);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final habitsAsync = ref.watch(habitsControllerProvider);
    final now = widget.now ?? DateTime.now();
    final phase = gardenPhaseForHour(now.hour);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: ColoredBox(
        color: tokens.background,
        child: RefreshIndicator(
          color: context.gardenV6.progressEnd,
          backgroundColor: context.gardenV6.card,
          onRefresh: () =>
              ref.read(habitsControllerProvider.notifier).refresh(),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(
              GardenSpace.page,
              GardenSpace.s16,
              GardenSpace.page,
              GardenSpace.s48 + MediaQuery.paddingOf(context).bottom,
            ),
            children: [
              GardenV2Entrance(
                index: 0,
                child: _header(
                  context,
                  phase,
                  now,
                  showAdd: habitsAsync.valueOrNull?.isNotEmpty ?? true,
                ),
              ),
              const SizedBox(height: GardenSpace.s20),
              GardenV2Entrance(
                index: 1,
                child: habitsAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: GardenSpace.s16),
                    child: GardenV2Skeleton(rows: 4),
                  ),
                  error: (_, __) => _errorBlock(context),
                  data: (habits) => habits.isEmpty
                      ? _emptyGarden(context)
                      : _garden(context, habits, now),
                ),
              ),
              const SizedBox(height: GardenSpace.sectionGap),
              const GardenV2Entrance(index: 2, child: ChallengesEntryCard()),
              if (widget.footer != null) ...[
                const SizedBox(height: GardenSpace.cardGap),
                GardenV2Entrance(index: 3, child: widget.footer!),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _header(
    BuildContext context,
    GardenDayPhase phase,
    DateTime now, {
    required bool showAdd,
  }) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '${phase.label(ref.read(appStringsProvider))} · ${ref.read(appStringsProvider).language == AppLanguage.fa ? formatJalali(now) : ref.read(appStringsProvider).date(now)}',
          style: v6.quietLabelStyle(tokens),
        ),
        const SizedBox(height: GardenSpace.s4),
        Text(
          strings.navGarden,
          style: tokens
              .titleStyle(color: v6.onCard)
              .copyWith(fontSize: 30, fontWeight: FontWeight.w700, height: 1.4),
        ),
        if (showAdd) ...[
          const SizedBox(height: GardenSpace.s12),
          // In-flow labelled pill, not a stray floating circle
          // beside the title: the add-habit entry reads as an
          // action of this page, clear at a glance.
          Semantics(
            container: true,
            button: true,
            label: strings.plantFreshHabit,
            onTap: () => showHabitEditorDialog(context, ref),
            child: ExcludeSemantics(
              child: GardenPressable(
                child: Material(
                  color: v6.cta,
                  borderRadius: BorderRadius.circular(
                    GardenV6Tokens.radiusCapsule,
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(
                      GardenV6Tokens.radiusCapsule,
                    ),
                    onTap: () => showHabitEditorDialog(context, ref),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: GardenSpace.s16,
                          vertical: GardenSpace.s8,
                        ),
                        // Scales down instead of overflowing at
                        // 200% text; semantics carry the full label.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: AlignmentDirectional.centerStart,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              GardenIcon(
                                GardenIcons.add,
                                size: GardenIcon.medium,
                                color: v6.onCta,
                              ),
                              const SizedBox(width: GardenSpace.s8),
                              Text(
                                strings.plantFreshHabit,
                                maxLines: 1,
                                softWrap: false,
                                style: v6
                                    .ctaLabelStyle(tokens)
                                    .copyWith(fontSize: 14.5),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _errorBlock(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: GardenSpace.s24),
      child: GardenV2Error(
        onRetry: () => ref.read(habitsControllerProvider.notifier).refresh(),
      ),
    );
  }

  Widget _emptyGarden(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // One card, one line, one action (v8): the empty hero
        // («۰» reads as a tiny dot at giant size) plus a second
        // card repeating it was the heaviest stack on the page.
        BigCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Center(
                child: ClayArt(
                  asset: GardenClay.sproutPot,
                  fallbackIcon: GardenIcons.sprout,
                  size: 96,
                ),
              ),
              const SizedBox(height: GardenSpace.s16),
              Text(
                strings.gardenWaitingFirstSeed,
                textAlign: TextAlign.center,
                style: tokens
                    .titleStyle(color: v6.onCard)
                    .copyWith(fontSize: 20, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: GardenSpace.s8),
              Text(
                strings.pickSmallHabitHint,
                textAlign: TextAlign.center,
                style: v6.quietLabelStyle(tokens),
              ),
              const SizedBox(height: GardenSpace.s20),
              BlackPillButton(
                label: strings.plantFirstHabit,
                icon: GardenIcons.localFloristOutlined,
                onPressed: () => showHabitEditorDialog(context, ref),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _garden(
    BuildContext context,
    List<HabitProgress> habits,
    DateTime now,
  ) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final plants = [
      for (final p in habits)
        (
          progress: p,
          plant: resolvePlantState(
            checkedDays: p.checkedDays,
            targetPerWeek: p.habit.targetPerWeek,
            createdAt: p.habit.createdAt,
            now: now,
          ),
          protectedToday: p.reserve.protectsToday(now: now),
        ),
    ];
    final hero = plants.reduce((a, b) {
      final byStage = a.plant.stage.index.compareTo(b.plant.stage.index);
      if (byStage != 0) return byStage > 0 ? a : b;
      final byStreak = a.progress.streak.compareTo(b.progress.streak);
      if (byStreak != 0) return byStreak > 0 ? a : b;
      return a.plant.totalCheckIns >= b.plant.totalCheckIns ? a : b;
    });
    final doneToday = habits.where((p) => p.todayDone).length;
    final thirstyCount = plants
        .where(
          (e) => e.plant.thirsty && !e.protectedToday && !e.progress.todayDone,
        )
        .length;
    final reserveDrops = habits.fold<int>(
      0,
      (sum, p) => sum + p.reserve.balance,
    );
    final fraction = habits.isEmpty ? 0.0 : doneToday / habits.length;
    // Hero copy follows today's real watering, not the thirsty
    // grace: a plant inside its grace is not thirsty yet, but
    // «همه سیرابن» beside «۰ از ۱» was a contradiction.
    final waitingCount = habits.length - doneToday;
    final heroLabel = waitingCount == 0
        ? strings.allSatedGardenCalm
        : thirstyCount > 0
        ? '${strings.number(thirstyCount)} ${strings.plantsThirstyWaitingSuffix}'
        : '${strings.number(waitingCount)} ${strings.plantsWaitingWaterSuffix}';
    final heroSemanticState = waitingCount == 0
        ? strings.allPlantsSated
        : thirstyCount > 0
        ? '${strings.number(thirstyCount)} ${strings.plantsThirstySemanticSuffix}'
        : '${strings.number(waitingCount)} ${strings.plantsWaitingSemanticSuffix}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MeshHero(
          eyebrow: strings.wateringToday,
          value: '${strings.number(doneToday)} ${strings.ofLabel} ${strings.number(habits.length)}',
          label: heroLabel,
          semanticLabel:
              '${strings.todayWateredPlantsPrefix} ${strings.number(doneToday)} '
              '${strings.ofLabel} ${strings.number(habits.length)} '
              '${strings.plantsWateredSuffix}, $heroSemanticState, '
              '${strings.number(reserveDrops)} ${strings.reserveDropsYouHaveSuffix}',
          // Progress only (v8): reserve drops and streak live
          // on the plant cards below, not repeated here.
          child: GradientProgressBar(
            value: fraction,
            semanticLabel: strings.gardenWateringProgress,
          ),
        ),
        const SizedBox(height: GardenSpace.cardGap),
        // Hero plant + reserve explainer: one fact card.
        BigCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: 104,
                child: ClayWell(
                  height: 104,
                  warm: hero.plant.thirsty && !hero.protectedToday,
                  child: GardenPlantArt(
                    stage: hero.plant.stage,
                    thirsty: hero.plant.thirsty && !hero.protectedToday,
                    size: 96,
                    watering: _wateringId == hero.progress.habit.id,
                    semanticLabel:
                        '${strings.plantWord} ${hero.progress.habit.title}, '
                        '${strings.stageWord} ${strings.plantStageLabel(hero.plant.stage.index)}',
                  ),
                ),
              ),
              const SizedBox(width: GardenSpace.s16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(strings.leadingPlant, style: v6.quietLabelStyle(tokens)),
                    Text(
                      hero.progress.habit.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: tokens
                          .subtitleStyle(color: v6.onCard)
                          .copyWith(fontWeight: FontWeight.w700, fontSize: 18),
                    ),
                    Text(
                      '${strings.plantStageLabel(hero.plant.stage.index)}'
                      '${hero.progress.streak > 0 ? ' • ${strings.number(hero.progress.streak)} ${strings.streakSuffix}' : ''}',
                      style: v6.quietLabelStyle(tokens),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: GardenSpace.sectionGap),
        Text(
          strings.yourPlants,
          style: tokens
              .titleStyle(color: v6.onCard)
              .copyWith(fontSize: 20, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: GardenSpace.s16),
        LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(1);
            final columns = constraints.maxWidth >= 900
                ? 4
                : constraints.maxWidth >= 600
                ? 3
                : scale > 1.6 && constraints.maxWidth < 420
                ? 1
                : 2;
            final rows = <Widget>[];
            for (var start = 0; start < plants.length; start += columns) {
              final slice = plants.sublist(
                start,
                math.min(start + columns, plants.length),
              );
              rows.add(
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < columns; i++) ...[
                        if (i > 0) const SizedBox(width: GardenSpace.cardGap),
                        Expanded(
                          child: i < slice.length
                              ? GardenV2Entrance(
                                  index: 2 + start + i,
                                  child: _PlantCard(
                                    progress: slice[i].progress,
                                    plant: slice[i].plant,
                                    protectedToday: slice[i].protectedToday,
                                    watering:
                                        _wateringId ==
                                        slice[i].progress.habit.id,
                                    onTap: () => _water(slice[i].progress),
                                  ),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              );
              if (start + columns < plants.length) {
                rows.add(const SizedBox(height: GardenSpace.cardGap));
              }
            }
            return Column(children: rows);
          },
        ),
        const SizedBox(height: GardenSpace.s20),
        // Same-row law: equal-width, equal 48dp secondary pair
        // (was two 52dp OutlinedButtons of uneven width).
        Row(
          children: [
            Expanded(
              child: GardenButton(
                label: strings.addHabit,
                kind: GardenButtonKind.secondary,
                icon: GardenIcons.add,
                expand: true,
                onPressed: () => showHabitEditorDialog(context, ref),
              ),
            ),
            const SizedBox(width: GardenSpace.s12),
            Expanded(
              child: GardenButton(
                label: strings.manageHabits,
                kind: GardenButtonKind.secondary,
                icon: GardenIcons.tuneOutlined,
                expand: true,
                onPressed: () => goToPage(ref, NavPage.habits),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// One plant BigCard (radius 32): 3D plant on a soft well (warm
/// wash when thirsty), short title, one bold watering-days
/// number, one quiet line, stage progress, reserve drops, and the
/// circular watering quick-action. Whole card taps to water too.
class _PlantCard extends ConsumerWidget {
  const _PlantCard({
    required this.progress,
    required this.plant,
    required this.protectedToday,
    required this.watering,
    required this.onTap,
  });

  final HabitProgress progress;
  final PlantState plant;
  final bool protectedToday;
  final bool watering;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final done = progress.todayDone;
    final thirsty = plant.thirsty && !done && !protectedToday;
    final reserve = progress.reserve;

    final statusText = done
        ? strings.wateredTodayShort
        : protectedToday
        ? strings.reserveDropKeepingSated
        : thirsty
        ? strings.thirstyWantsSip
        : strings.tapToWater;

    final semanticLabel =
        '${strings.plantWord} ${progress.habit.title}, '
        '${strings.stageWord} ${strings.plantStageLabel(plant.stage.index)}, '
        '${strings.number(progress.streak)} ${strings.streakSuffix}, '
        '${strings.number(reserve.cumulativeWateringDays)} ${strings.wateringDaysSuffix}, '
        '${strings.number(reserve.balance)} ${strings.reserveDropsSuffix}, '
        '${done
            ? strings.wateredTodayTapUndo
            : protectedToday
            ? strings.reserveProtectedTapWater
            : thirsty
            ? strings.thirstyNeverDiesTapWater
            : strings.tapWaterToday}';

    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              ClayWell(
                height: 132,
                warm: thirsty,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    GardenPlantArt(
                      stage: plant.stage,
                      thirsty: thirsty,
                      size: 124,
                      watering: watering,
                    ),
                    Positioned.fill(
                      child: GardenCelebrationBurst(
                        active: watering,
                        label: strings.wellDoneWatered,
                      ),
                    ),
                  ],
                ),
              ),
              if (done)
                PositionedDirectional(
                  top: 8,
                  end: 8,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: v6.cta,
                      shape: BoxShape.circle,
                    ),
                    child: GardenIcon(
                      GardenIcons.checkRounded,
                      size: GardenIcon.small,
                      color: v6.onCta,
                    ),
                  ),
                ),
              if (thirsty)
                PositionedDirectional(
                  top: 8,
                  start: 8,
                  child: GardenV6Pill(
                    label: strings.thirstyWord,
                    icon: GardenIcons.waterDropOutlined,
                  ),
                ),
            ],
          ),
          const SizedBox(height: GardenSpace.s12),
          Text(
            progress.habit.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: tokens
                .subtitleStyle(color: v6.onCard)
                .copyWith(fontWeight: FontWeight.w700, fontSize: 17),
          ),
          const SizedBox(height: GardenSpace.s4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                strings.number(reserve.cumulativeWateringDays),
                style: v6.bigValueStyle(tokens),
              ),
              const SizedBox(width: GardenSpace.s8),
              Flexible(
                child: Text(strings.wateringDayWord, style: v6.quietLabelStyle(tokens)),
              ),
            ],
          ),
          // One quiet line (v8): stage, streak, reserve drops.
          // Steps-to-next and drop countdown stay in semantics.
          Text(
            '${strings.plantStageLabel(plant.stage.index)}'
            '${progress.streak > 0 ? ' • ${strings.number(progress.streak)} ${strings.streakSuffix}' : ''}'
            '${reserve.balance > 0 ? ' • ${strings.number(reserve.balance)} ${strings.reserveDropsSuffix}' : ''}',
            style: v6.quietLabelStyle(tokens),
          ),
          const SizedBox(height: GardenSpace.s12),
          GradientProgressBar(
            value: _stageProgress(plant),
            height: 6,
            semanticLabel: plant.checkInsToNextStage == null
                ? strings.growthCompleteBloomed
                : '${strings.growthProgressTo} '
                      '${strings.plantStageLabel(plant.stage.index + 1)}, '
                      '${strings.number(plant.checkInsToNextStage ?? 0)} '
                      '${strings.stepsRemainingSuffix}',
          ),
          const Spacer(),
          const SizedBox(height: GardenSpace.s12),
          Row(
            children: [
              Expanded(
                child: Text(
                  statusText,
                  style: v6
                      .quietLabelStyle(tokens, color: v6.onCard)
                      .copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: GardenSpace.s8),
              // Circular watering quick-action: drop morphs
              // outline -> filled with the watering spring.
              Semantics(
                container: true,
                button: true,
                label: semanticLabel,
                onTap: onTap,
                child: ExcludeSemantics(
                  child: GardenPressable(
                    child: Material(
                      color: done ? v6.segmentTrack : v6.cta,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onTap,
                        child: SizedBox.square(
                          dimension: 56,
                          child: Center(
                            child: AnimatedGardenIcon(
                              icon: GardenIcons.waterDropOutlined,
                              filledIcon: GardenIcons.waterDrop,
                              active: done || watering,
                              moment: GardenIconMoment.watering,
                              trigger: watering,
                              size: GardenIcon.large,
                              color: done ? v6.quietText : v6.onCta,
                              activeColor: done ? v6.quietText : v6.onCta,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  double _stageProgress(PlantState plant) {
    if (plant.stage == PlantStage.blooming) return 1;
    final prev = plant.stage.index == 0
        ? 0
        : plantStageThresholds[plant.stage.index - 1];
    final next = plantStageThresholds[plant.stage.index];
    if (next <= prev) return 1;
    return ((plant.totalCheckIns - prev) / (next - prev)).clamp(0.0, 1.0);
  }
}
