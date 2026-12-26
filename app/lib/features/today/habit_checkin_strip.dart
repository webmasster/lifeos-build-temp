import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/personalization/personalization.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/l10n/app_locale.dart';
import '../habits/habit_repository.dart';
import '../habits/habits_controller.dart';
import '../hubs/garden_v2_kit.dart';

/// One-tap habit watering, above the fold on امروز.
///
/// The first thing under the living header is today's watering
/// row: one 3D plant per habit (v3 asset set — stage artwork, or
/// the thirsty plant when it is waiting for a drink), one tap to
/// water, tap again to undo, optimistic through the existing
/// [HabitsController.toggleToday]. The celebration burst and the
/// success haptic ride the tap; reduce-motion keeps the static
/// pill only.
///
/// Plant geometry (V3-ASSETS.md): every pot asset shares one
/// 640×640 canvas, pot rim 308px, pot bottom baseline y=600.
/// Rendered at 80dp the baseline sits 5dp above the artwork's
/// bottom edge in EVERY tile, so all pots rest on one line; the
/// soft ground-shadow ellipse is centred on that baseline.
/// Tiles are equal height (IntrinsicHeight + stretch) so titles
/// and status lines share baselines too, at any text scale.
///
/// Renders nothing while loading, on error, or with no habits —
/// the bento row below already reports those states honestly, and
/// an empty strip would push real content down for no value. The
/// section gap below the strip lives inside it, so the shrink
/// state leaves no double spacing on امروز.
class HabitCheckInStrip extends ConsumerWidget {
  const HabitCheckInStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final habits = ref.watch(habitsControllerProvider).valueOrNull;
    if (habits == null || habits.isEmpty) return const SizedBox.shrink();
    final tokens = context.garden;
    final gardenName = ref.watch(personalizationProvider).gardenName.trim();
    final done = habits.where((h) => h.todayDone).length;

    return Padding(
      padding: const EdgeInsets.only(bottom: GardenSpace.sectionGap),
      child: BigCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            GardenV2SectionHeader(
              compact: true,
              title: gardenName.isEmpty
                  ? strings.wateringToday
                  : '${strings.wateringToday} $gardenName',
              trailing: Text(
                '${strings.number(done)} ${strings.ofLabel} '
                '${strings.number(habits.length)}',
                style: context.gardenV6
                    .bigValueStyle(tokens)
                    .copyWith(fontSize: 20),
              ),
            ),
            const SizedBox(height: GardenSpace.sectionHeaderGap),
            GardenV2ProgressBar(
              value: habits.isEmpty ? 0 : done / habits.length,
              semanticLabel: strings.todayWateringProgress,
            ),
            const SizedBox(height: GardenSpace.s16),
            if (habits.length == 1)
              // One habit fills the card as a full-width row —
              // a lone 96dp tile left the card's other half void.
              _PlantTile(progress: habits.single, wide: true)
            else
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                // Tiles bleed to the card padding edge; the last
                // tile keeps 4dp of air so its shadow never clips.
                padding: const EdgeInsetsDirectional.only(end: GardenSpace.s4),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < habits.length; i++) ...[
                        if (i > 0) const SizedBox(width: GardenSpace.cardGap),
                        _PlantTile(progress: habits[i]),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// One habit's plant tile: 96dp wide in the strip, or a
/// full-width row ([wide]) when it is the only habit, so the
/// watering card never sits half-void. Whole tile is the ≥48dp
/// watering target. Done = primary tint wash + check status
/// (never a full glassProminent fill — that is reserved for the
/// screen's one primary action); thirsty = thirsty artwork +
/// terracotta status; waiting = stage artwork + muted status.
class _PlantTile extends ConsumerStatefulWidget {
  const _PlantTile({required this.progress, this.wide = false});

  final HabitProgress progress;
  final bool wide;

  @override
  ConsumerState<_PlantTile> createState() => _PlantTileState();
}

class _PlantTileState extends ConsumerState<_PlantTile> {
  bool _celebrating = false;
  Timer? _celebrationTimer;

  @override
  void dispose() {
    _celebrationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(appStringsProvider);
    final progress = widget.progress;
    final tokens = context.garden;
    final done = progress.todayDone;
    final plant = resolvePlantState(
      checkedDays: progress.checkedDays,
      targetPerWeek: progress.habit.targetPerWeek,
      createdAt: progress.habit.createdAt,
    );
    final thirsty = plant.thirsty && !done;
    final statusLabel = done
        ? strings.wateredDone
        : thirsty
        ? strings.plantThirstyShort
        : strings.plantWaitingWaterShort;
    final v6 = context.gardenV6;
    final statusColor = done
        ? v6.progressEnd
        : thirsty
        ? tokens.terracottaText
        : v6.quietText;
    final radius = BorderRadius.circular(GardenV6Tokens.radiusTile);
    final wide = widget.wide;

    // 80dp artwork: pot baseline 5dp above the bottom edge
    // (y=600/640), shadow ellipse centred on that baseline.
    final artwork = SizedBox(
      width: GardenSpace.s40 * 2,
      height: GardenSpace.s40 * 2,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(
            bottom: 0,
            child: Container(
              width: GardenSpace.s48,
              height: GardenSpace.s8,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: tokens.forest950.withValues(
                  alpha: tokens.isDark ? 0.45 : 0.16,
                ),
                boxShadow: [
                  BoxShadow(
                    color: tokens.forest950.withValues(
                      alpha: tokens.isDark ? 0.45 : 0.16,
                    ),
                    blurRadius: GardenSpace.s8,
                  ),
                ],
              ),
            ),
          ),
          PlantGrowth(
            stage: plant.stage,
            thirsty: thirsty,
            size: GardenSpace.s40 * 2,
            watering: _celebrating,
          ),
        ],
      ),
    );
    final title = Text(
      progress.habit.title,
      textAlign: wide ? TextAlign.start : TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: tokens
          .labelStyle(color: tokens.onSurface)
          .copyWith(
            fontSize: wide ? 18 : GardenType.body,
            fontWeight: FontWeight.w700,
            height: 1.6,
          ),
    );
    final statusRow = Row(
      mainAxisAlignment: wide
          ? MainAxisAlignment.start
          : MainAxisAlignment.center,
      children: [
        // Watering moment: the drop tilts as if pouring on the
        // tap that waters; done swaps to the traced check.
        // Instant under reduce-motion.
        AnimatedGardenIcon(
          icon: done ? GardenIcons.check : GardenIcons.waterDropOutlined,
          filledIcon: done ? null : GardenIcons.waterDrop,
          active: done,
          moment: done ? GardenIconMoment.check : GardenIconMoment.watering,
          trigger: _celebrating,
          size: GardenSpace.s16,
          color: statusColor,
          activeColor: statusColor,
        ),
        const SizedBox(width: GardenSpace.s4),
        Flexible(
          child: Text(
            statusLabel,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: tokens
                .labelStyle(color: statusColor)
                .copyWith(fontWeight: FontWeight.w700, height: 1.6),
          ),
        ),
      ],
    );

    return SizedBox(
      width: wide ? double.infinity : GardenSpace.s48 * 2,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          GardenPressable(
            child: Semantics(
              container: true,
              button: true,
              checked: done,
              label:
                  '${progress.habit.title}, ${switch (plant.stage) {
                    PlantStage.seed => strings.plantStageSeed,
                    PlantStage.sprout => strings.plantStageSprout,
                    PlantStage.sapling => strings.plantStageSapling,
                    PlantStage.growing => strings.plantStageGrowing,
                    PlantStage.blooming => strings.plantStageBlooming,
                  }}, '
                  '${done
                      ? strings.wateredTodaySemantics
                      : thirsty
                      ? strings.plantThirstySemantics
                      : strings.notWateredTodaySemantics}',
              onTap: () => _toggle(ref),
              child: ExcludeSemantics(
                child: Container(
                  // v6 tile ground, tinted by state: the wash is
                  // the statement, the plant stays the hero.
                  decoration: BoxDecoration(
                    color: done
                        ? v6.tileGround
                        : thirsty
                        ? tokens.terracotta.withValues(alpha: 0.14)
                        : v6.tileGround.withValues(alpha: 0.55),
                    borderRadius: radius,
                  ),
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: () => _toggle(ref),
                      borderRadius: radius,
                      splashColor: tokens.primary.withValues(alpha: 0.1),
                      highlightColor: Colors.transparent,
                      focusColor: tokens.focusRing.withValues(alpha: 0.14),
                      child: Padding(
                        padding: EdgeInsets.all(
                          wide ? GardenSpace.s16 : GardenSpace.s8,
                        ),
                        child: wide
                            ? Row(
                                children: [
                                  artwork,
                                  const SizedBox(width: GardenSpace.s16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        title,
                                        Text(
                                          plant.stage.localizedLabel(strings),
                                          style: v6.quietLabelStyle(tokens),
                                        ),
                                        const SizedBox(height: GardenSpace.s4),
                                        statusRow,
                                      ],
                                    ),
                                  ),
                                ],
                              )
                            : Column(
                                children: [
                                  artwork,
                                  const SizedBox(height: GardenSpace.s8),
                                  Expanded(child: title),
                                  const SizedBox(height: GardenSpace.s4),
                                  statusRow,
                                ],
                              ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: GardenCelebrationBurst(
              active: _celebrating,
              label: strings.wateredDone,
            ),
          ),
        ],
      ),
    );
  }

  void _toggle(WidgetRef ref) {
    final progress = widget.progress;
    if (!progress.todayDone) {
      gardenSuccessHaptic();
      // Watering celebration: droplet/leaf burst + floating pill
      // for ~900ms (static pill under reduce-motion).
      setState(() => _celebrating = true);
      _celebrationTimer?.cancel();
      _celebrationTimer = Timer(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _celebrating = false);
      });
    }
    ref.read(habitsControllerProvider.notifier).toggleToday(progress);
  }
}
