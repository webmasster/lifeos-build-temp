import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/focus/focus_logic.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_fitness_focus.dart';
import '../../core/theme/garden_tokens.dart';
import '../tasks/program_garden_widgets.dart';
import 'focus_controller.dart';
import 'focus_repository.dart';

/// Focus growth (Forest pattern, wither-free): during a focus
/// session a plant visibly grows through the five garden stages,
/// mapped to elapsed/planned time. Presentation only — the timer
/// stays wall-clock based in [FocusController]; this file only
/// reads elapsed seconds the controller already computes.
///
/// Wither-free law (same as habit plants): pausing or leaving
/// early PAUSES growth. The plant never wilts, shrinks or dies,
/// and the copy says so. A completed focus/flow session «plants»
/// the tree into the focus grove (see [FocusGroveCard]), derived
/// from the real `focus_sessions` records — no new storage.

/// Fraction of the planned session at which stages 2..5 begin.
///
/// * stage 1 «دانه»            — 0% .. <10%
/// * stage 2 «جوانه»           — 10% .. <35%
/// * stage 3 «نهال»            — 35% .. <65%
/// * stage 4 «گیاه در حال رشد» — 65% .. <90%
/// * stage 5 «گل‌داده»         — 90% .. 100%
///
/// The sprout comes early (a visible reward for starting) and the
/// bloom lands near the end, so finishing the session is what
/// plants a fully grown tree.
const List<double> focusGrowthStageThresholds = [0.10, 0.35, 0.65, 0.90];

/// Growth fraction 0..1 for [elapsedSeconds] of a session planned
/// for [plannedMinutes]. Clamped: overtime (or a +5 extension
/// mid-flight) never pushes past a full bloom, and a non-positive
/// plan (Flow counts up with plannedMinutes 0 — callers pass the
/// configured focus interval as the growth block) yields 0.
double focusGrowthFraction({
  required int elapsedSeconds,
  required int plannedMinutes,
}) {
  final totalSeconds = plannedMinutes * 60;
  if (totalSeconds <= 0 || elapsedSeconds <= 0) return 0;
  return (elapsedSeconds / totalSeconds).clamp(0.0, 1.0);
}

/// Plant stage for a growth [fraction] (see
/// [focusGrowthStageThresholds]). Monotonic: a larger fraction
/// never yields a smaller stage.
PlantStage focusStageForFraction(double fraction) {
  final clamped = fraction.clamp(0.0, 1.0);
  var stage = PlantStage.seed;
  for (var i = 0; i < focusGrowthStageThresholds.length; i++) {
    if (clamped >= focusGrowthStageThresholds[i]) {
      stage = PlantStage.values[i + 1];
    }
  }
  return stage;
}

/// Growth fraction for the controller's current phase at [now].
///
/// * Pomodoro focus: elapsed / planned minutes. Paused elapsed is
///   frozen by the controller, so growth pauses with it.
/// * Flow focus: elapsed / one configured focus interval, capped
///   at a full bloom — a long flow keeps its bloomed tree, it
///   never resets or wilts.
/// * Breaks / pending break: the tree was planted (1.0).
/// * Idle: a fresh seed (0.0).
double focusGrowthFractionForState(FocusTimerState state, DateTime now) {
  return switch (state.phase) {
    FocusPhase.focus => focusGrowthFraction(
      elapsedSeconds: state.elapsedSecondsAt(now),
      plannedMinutes: state.plannedMinutes,
    ),
    FocusPhase.flowFocus => focusGrowthFraction(
      elapsedSeconds: state.elapsedSecondsAt(now),
      plannedMinutes: state.settings.focusMinutes,
    ),
    FocusPhase.shortBreak ||
    FocusPhase.longBreak ||
    FocusPhase.flowBreak => 1.0,
    FocusPhase.idle => state.pendingBreak ? 1.0 : 0.0,
  };
}

/// Grove totals derived from real session records. A «planted
/// tree» is one COMPLETED focus/flow session; total minutes count
/// every finished focus/flow session's real minutes (partial
/// sessions included — those minutes were real, they just did not
/// plant a tree). Breaks and skipped sessions never count. This
/// mirrors [FocusRepository.groveStats] (the SQL aggregate over
/// ALL rows; the in-memory session list is capped at 50).
({int plantedTrees, int totalMinutes}) aggregateFocusGrove(
  Iterable<FocusSession> sessions,
) {
  var trees = 0;
  var minutes = 0;
  for (final session in sessions) {
    if (session.type != 'focus' && session.type != 'flow') continue;
    if (session.status == 'complete') trees++;
    if (session.countsAsFocus) minutes += session.realMinutes ?? 0;
  }
  return (plantedTrees: trees, totalMinutes: minutes);
}

/// The growing plant inside the timer card. Owns a 1-second ticker
/// ONLY while a session runs (same contract as the countdown
/// display — the page never rebuilds per second). Stage changes
/// cross-fade + spring inside [PlantGrowth], which already
/// collapses to an instant swap under reduce-motion /
/// performance mode.
class FocusGrowthView extends ConsumerStatefulWidget {
  const FocusGrowthView({super.key, required this.state});

  final FocusTimerState state;

  @override
  ConsumerState<FocusGrowthView> createState() => _FocusGrowthViewState();
}

class _FocusGrowthViewState extends ConsumerState<FocusGrowthView> {
  AppStrings get str => ref.read(appStringsProvider);

  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant FocusGrowthView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _syncTicker() {
    if (widget.state.isRunning && _ticker == null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!widget.state.isRunning && _ticker != null) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  String _caption(FocusTimerState state, PlantStage stage) {
    if (state.isPaused) {
      return str.ffGrowthPausedCaption;
    }
    if (state.isRunning &&
        (state.phase == FocusPhase.focus ||
            state.phase == FocusPhase.flowFocus)) {
      return str.ffGrowthRunningCaption(str.ffPlantStage(stage.index));
    }
    if (state.pendingBreak ||
        state.phase == FocusPhase.shortBreak ||
        state.phase == FocusPhase.longBreak ||
        state.phase == FocusPhase.flowBreak) {
      return str.ffGrowthPlantedCaption;
    }
    return str.ffGrowthIdleCaption;
  }

  @override
  Widget build(BuildContext context) {
    final str = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final state = widget.state;
    final fraction = focusGrowthFractionForState(state, DateTime.now());
    final stage = focusStageForFraction(fraction);
    final percent = str.ffInt((fraction * 100).round());

    return Column(
      children: [
        // Large 3D plant (plant_stage_1..5, pot baseline at
        // 600/640 of the canvas) over a soft ground shadow the
        // asset deliberately does not bake in.
        SizedBox(
          width: 184,
          height: 184,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                bottom: GardenSpace.s8,
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(tokens.radiusCapsule),
                      gradient: RadialGradient(
                        colors: [
                          tokens.forest950.withValues(
                            alpha: tokens.isDark ? 0.45 : 0.22,
                          ),
                          tokens.forest950.withValues(alpha: 0),
                        ],
                      ),
                    ),
                    child: const SizedBox(width: 112, height: 20),
                  ),
                ),
              ),
              PlantGrowth(
                stage: stage,
                size: 184,
                semanticLabel: str.ffGrowthSemantic(
                  str.ffPlantStage(stage.index),
                  percent,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: GardenSpace.s8),
        GardenPillTag(
          label: '${str.ffPlantStage(stage.index)} • ${str.ffPercent(percent)}',
          icon: GardenIcons.ecoOutlined,
          color: tokens.mossText,
        ),
        const SizedBox(height: GardenSpace.s8),
        Semantics(
          label: _caption(state, stage),
          child: ExcludeSemantics(
            child: Text(
              _caption(state, stage),
              textAlign: TextAlign.center,
              style: tokens.bodySmallStyle(color: tokens.mutedText),
            ),
          ),
        ),
      ],
    );
  }
}

/// The focus grove («بیشهٔ تمرکز»): every completed session's tree,
/// with the planted count and total focus minutes from real
/// session records ([FocusTimerState.groveTrees] /
/// [FocusTimerState.groveMinutes], aggregated over all rows by
/// the repository). At most [_maxShownTrees] trees are drawn; the
/// rest are counted in copy, never silently dropped.
class FocusGroveCard extends ConsumerWidget {
  const FocusGroveCard({super.key, required this.state});

  final FocusTimerState state;

  static const int _maxShownTrees = 24;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final trees = state.groveTrees;
    final shown = trees > _maxShownTrees ? _maxShownTrees : trees;
    final hidden = trees - shown;

    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenSectionTitle(
            title: str.ffGroveTitle,
            subtitle: trees == 0
                ? str.ffGroveEmptySubtitle
                : str.ffGroveSubtitle(
                    str.ffInt(trees),
                    str.ffInt(state.groveMinutes),
                  ),
          ),
          const SizedBox(height: GardenSpace.sectionHeaderGap),
          if (trees == 0)
            GardenEmptyState(
              title: str.ffGroveEmptyTitle,
              message: str.ffGroveEmptyBody,
            )
          else ...[
            Semantics(
              label: str.ffGroveSemantic(
                str.ffInt(trees),
                str.ffInt(state.groveMinutes),
              ),
              child: ExcludeSemantics(
                // Uniform 64dp trees on a 12dp grid: columns and
                // pot baselines align row after row.
                child: Wrap(
                  spacing: GardenSpace.s12,
                  runSpacing: GardenSpace.s12,
                  children: [
                    for (var i = 0; i < shown; i++)
                      const PlantGrowth(stage: PlantStage.blooming, size: 64),
                  ],
                ),
              ),
            ),
            if (hidden > 0) ...[
              const SizedBox(height: GardenSpace.s12),
              Text(
                str.ffGroveHiddenTrees(str.ffInt(hidden)),
                style: tokens.bodySmallStyle(color: tokens.mutedText),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
