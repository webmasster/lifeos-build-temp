import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_locale.dart';
import '../l10n/strings_remnants.dart';
import '../logic/dates.dart';
import '../theme/garden_tokens.dart';
import 'garden_internal.dart';

/// Plant growth component + habit-to-plant mapping
/// (DESIGN_SYSTEM.md 1, 7 and 10).
///
/// Coordinator wiring still owed: export this file from
/// `garden_components.dart` and declare the plant / empty-pot /
/// hero assets in `pubspec.yaml`. Until then every asset below
/// degrades to a token-painted fallback, never a broken image.

/// Thirsty artwork. Deliberate override of the DESIGN_SYSTEM.md 10
/// subject line ("wilting … one falling leaf"): a thirsty plant
/// stays alive and upright — slightly muted, dry soil, waiting for
/// a drink. It never wilts, droops to death or is punished, and no
/// copy in the app may suggest otherwise.
const String gardenPlantThirstyAsset =
    'assets/images/garden/plant_thirsty.webp';

/// Empty-pot artwork for empty states (DESIGN_SYSTEM.md 10).
const String gardenEmptyPotAsset = 'assets/images/garden/empty_pot.webp';

/// The five growth stages, seed to bloom (DESIGN_SYSTEM.md 1).
enum PlantStage { seed, sprout, sapling, growing, blooming }

extension PlantStageData on PlantStage {
  /// 1-based stage number, matching the asset file names.
  int get number => index + 1;

  String get assetPath => 'assets/images/garden/plant_stage_$number.webp';

  /// Warm Persian reference stage name; display sites use
  /// [localizedLabel].
  String get label => localizedLabel(const AppStrings(AppLanguage.fa));

  /// Localized stage name shown on plant cards (the lookup
  /// already lives in app_locale).
  String localizedLabel(AppStrings strings) => strings.plantStageLabel(index);
}

/// Total check-ins at which stages 2..5 begin.
///
/// The rule (exact, from real `habit_logs` rows only — the set of
/// checked day epochs, no new storage):
///
/// * stage 1 «دانه»            — 0..2 total check-ins
/// * stage 2 «جوانه»           — 3..6
/// * stage 3 «نهال»            — 7..13
/// * stage 4 «گیاه در حال رشد» — 14..29
/// * stage 5 «گل‌داده»         — 30 or more
///
/// Growth is cumulative and never regresses: missing days can make
/// a plant thirsty, never smaller. A daily habit blooms after
/// about a month; a weekly-target habit blooms after the same
/// number of real check-ins, just spread over more weeks.
const List<int> plantStageThresholds = [3, 7, 14, 30];

/// Stage for a lifetime [totalCheckIns] count. See
/// [plantStageThresholds] for the exact rule.
PlantStage plantStageForTotalCheckIns(int totalCheckIns) {
  var stage = PlantStage.seed;
  for (var i = 0; i < plantStageThresholds.length; i++) {
    if (totalCheckIns >= plantStageThresholds[i]) {
      stage = PlantStage.values[i + 1];
    }
  }
  return stage;
}

/// Resolved plant state for one habit, computed from real data.
@immutable
class PlantState {
  const PlantState({
    required this.stage,
    required this.thirsty,
    required this.totalCheckIns,
    required this.daysSinceLastCheckIn,
    required this.checkInsToNextStage,
  });

  final PlantStage stage;

  /// True when the plant is waiting for a drink. See
  /// [resolvePlantState] for the exact grace rule. Thirst is a
  /// gentle nudge only: the stage never drops because of it.
  final bool thirsty;

  /// Lifetime check-in days (size of the checked-days set).
  final int totalCheckIns;

  /// Whole days since the most recent check-in, or since the
  /// habit was created when it has never been checked in.
  final int daysSinceLastCheckIn;

  /// Check-ins still needed for the next stage, or null when the
  /// plant is already blooming.
  final int? checkInsToNextStage;
}

/// Maps real habit data to a [PlantState]. Pure: no database, no
/// hidden clock beyond the injectable [now].
///
/// [checkedDays] is the habit's set of checked day epochs (see
/// `dayEpoch`), [targetPerWeek] its 1..7 weekly target and
/// [createdAt] when the habit was created.
///
/// Thirsty rule (exact): never thirsty on a day already checked
/// in. Otherwise let `grace = ceil(7 / targetPerWeek) + 1` days —
/// the expected gap between check-ins for that target, plus one
/// forgiving day. The plant is thirsty only when the days since
/// the last check-in (or since creation, if never checked in)
/// exceed `grace`. Concretely: a daily habit (target 7) is
/// thirsty from the third day without a check-in (two full missed
/// days); target 3/week from day 5; target 1/week from day 9.
/// A brand-new seed is therefore never thirsty on arrival.
PlantState resolvePlantState({
  required Set<int> checkedDays,
  required int targetPerWeek,
  required DateTime createdAt,
  DateTime? now,
}) {
  final today = dayEpoch(now ?? DateTime.now());
  final total = checkedDays.length;
  final stage = plantStageForTotalCheckIns(total);

  int? lastCheckIn;
  for (final day in checkedDays) {
    if (day <= today && (lastCheckIn == null || day > lastCheckIn)) {
      lastCheckIn = day;
    }
  }
  final reference = lastCheckIn ?? dayEpoch(createdAt);
  final daysSince = today - reference;

  final target = targetPerWeek.clamp(1, 7);
  final graceDays = (7 / target).ceil() + 1;
  final thirsty = !checkedDays.contains(today) && daysSince > graceDays;

  final nextThreshold = stage == PlantStage.blooming
      ? null
      : plantStageThresholds[stage.index];

  return PlantState(
    stage: stage,
    thirsty: thirsty,
    totalCheckIns: total,
    daysSinceLastCheckIn: daysSince < 0 ? 0 : daysSince,
    checkInsToNextStage: nextThreshold == null
        ? null
        : math.max(0, nextThreshold - total),
  );
}

/// An asset image that can never render as a broken-image glyph:
/// while the asset is missing, undecodable or still loading, the
/// token-painted [fallback] shows instead. Assets are an
/// enhancement, never a dependency (same rule as the living
/// header scenery).
class GardenAssetOrFallback extends StatelessWidget {
  const GardenAssetOrFallback({
    super.key,
    required this.assetPath,
    required this.fallback,
    this.fit = BoxFit.contain,
  });

  final String assetPath;
  final Widget fallback;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      fit: fit,
      // Decorative here: callers own the semantics label.
      excludeFromSemantics: true,
      frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
        return frame == null ? fallback : child;
      },
      errorBuilder: (context, error, stackTrace) => fallback,
    );
  }
}

/// One habit's plant: stage artwork (or the painted fallback) with
/// a soft top light, a cross-fade + spring scale when the stage or
/// thirst changes, and an optional watering animation.
///
/// Thirsty rendering: stages 2..5 swap to the thirsty artwork and
/// every stage is slightly desaturated with dry soil in the
/// fallback — alive and upright, just muted. A thirsty seed keeps
/// its seed artwork (a seed waiting for its first drink).
///
/// Reduce motion (app setting or platform, via [GardenEffects]
/// helpers) collapses the switch to an instant swap and removes
/// the watering droplets entirely.
class PlantGrowth extends StatefulWidget {
  const PlantGrowth({
    super.key,
    required this.stage,
    this.thirsty = false,
    this.size = 120,
    this.semanticLabel,
    this.watering = false,
  });

  final PlantStage stage;
  final bool thirsty;

  /// Square edge of the plant artwork in dp.
  final double size;

  /// Announced label; defaults to the stage name plus a gentle
  /// thirst note when [thirsty].
  final String? semanticLabel;

  /// Flip to true right after a check-in to play the watering
  /// droplets once. The parent flips it back when done.
  final bool watering;

  @override
  State<PlantGrowth> createState() => _PlantGrowthState();
}

class _PlantGrowthState extends State<PlantGrowth>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waterController;

  @override
  void initState() {
    super.initState();
    _waterController = AnimationController(
      vsync: this,
      // Two slow-motion beats: droplets fall, then the soil
      // ripple settles. Decorative only.
      duration: const Duration(milliseconds: 720),
    );
  }

  @override
  void didUpdateWidget(PlantGrowth oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.watering && !oldWidget.watering) {
      if (gardenAnimationsOn(context)) {
        _waterController.forward(from: 0);
      }
    }
  }

  @override
  void dispose() {
    _waterController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final animate = gardenAnimationsOn(context);
    final showThirstyArt = widget.thirsty && widget.stage != PlantStage.seed;
    final assetPath = showThirstyArt
        ? gardenPlantThirstyAsset
        : widget.stage.assetPath;

    Widget plant = GardenAssetOrFallback(
      assetPath: assetPath,
      fallback: CustomPaint(
        size: Size.square(widget.size),
        painter: _PlantFallbackPainter(
          tokens: tokens,
          stage: widget.stage,
          thirsty: widget.thirsty,
        ),
      ),
    );
    if (widget.thirsty) {
      // Slightly muted, never grey-dead: saturation 0.72.
      plant = ColorFiltered(
        colorFilter: const ColorFilter.matrix(<double>[
          0.82, 0.12, 0.04, 0, 0, //
          0.08, 0.86, 0.04, 0, 0, //
          0.06, 0.12, 0.80, 0, 0, //
          0, 0, 0, 1, 0,
        ]),
        child: plant,
      );
    }

    final strings = gardenStringsOf(context);
    final label =
        widget.semanticLabel ??
        (widget.thirsty
            ? strings.rmPlantThirsty.replaceAll(
                '{stage}',
                widget.stage.localizedLabel(strings),
              )
            : widget.stage.localizedLabel(strings));

    return RepaintBoundary(
      child: Semantics(
        container: true,
        image: true,
        label: label,
        child: ExcludeSemantics(
          child: SizedBox.square(
            dimension: widget.size,
            child: Stack(
              fit: StackFit.expand,
              children: [
                AnimatedSwitcher(
                  duration: animate ? tokens.motionSlow : Duration.zero,
                  // Linear here: the spring curve overshoots past 1,
                  // which is fine for scale but breaks opacity and
                  // any nested CurvedAnimation (t must stay in
                  // [0, 1]). Fade and scale apply their own curves
                  // to the raw animation below.
                  switchInCurve: Curves.linear,
                  switchOutCurve: tokens.motionCurve,
                  transitionBuilder: (child, animation) {
                    if (!animate) return child;
                    return FadeTransition(
                      opacity: CurvedAnimation(
                        parent: animation,
                        curve: tokens.motionCurve,
                      ),
                      child: ScaleTransition(
                        scale: Tween<double>(begin: 0.92, end: 1).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: tokens.springCurve,
                          ),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey<String>(
                      '${widget.stage.name}-${widget.thirsty}',
                    ),
                    child: plant,
                  ),
                ),
                if (animate)
                  IgnorePointer(
                    child: AnimatedBuilder(
                      animation: _waterController,
                      builder: (context, _) {
                        if (!_waterController.isAnimating &&
                            _waterController.value == 0) {
                          return const SizedBox.shrink();
                        }
                        return CustomPaint(
                          painter: _WateringPainter(
                            tokens: tokens,
                            progress: _waterController.value,
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Code-drawn plant used until (or unless) the stage artwork
/// loads: soft top-light glow, terracotta pot, soil (dry and pale
/// when thirsty), and a plant whose leaf count grows with the
/// stage — seed, sprout, sapling, budding, blooming. Geometry is
/// intrinsic illustration space (fractions of the paint box).
class _PlantFallbackPainter extends CustomPainter {
  const _PlantFallbackPainter({
    required this.tokens,
    required this.stage,
    required this.thirsty,
  });

  final GardenTokens tokens;
  final PlantStage stage;
  final bool thirsty;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft top light: a sage glow behind the plant.
    final glowRect = Rect.fromCircle(
      center: Offset(w * 0.5, h * 0.42),
      radius: w * 0.46,
    );
    canvas.drawCircle(
      glowRect.center,
      glowRect.width / 2,
      Paint()
        ..shader = RadialGradient(
          colors: [
            tokens.sage200.withValues(alpha: thirsty ? 0.16 : 0.30),
            tokens.sage200.withValues(alpha: 0),
          ],
        ).createShader(glowRect),
    );

    // Ground shadow under the pot.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.93),
        width: w * 0.58,
        height: h * 0.06,
      ),
      Paint()..color = tokens.glassShadow,
    );

    _paintPlant(canvas, size);
    _paintPot(canvas, size);
  }

  void _paintPot(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soil: dark and rich when watered, pale and dry when thirsty.
    final soilColor = thirsty
        ? Color.lerp(tokens.forest950, tokens.terracotta, 0.5)!
        : tokens.forest950;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.66),
        width: w * 0.54,
        height: h * 0.085,
      ),
      Paint()..color = soilColor,
    );
    if (thirsty) {
      // Two short dry-soil cracks — dry, not dead.
      final crack = Paint()
        ..color = tokens.cream.withValues(alpha: 0.35)
        ..strokeWidth = math.max(1, w * 0.008)
        ..strokeCap = StrokeCap.round;
      canvas.drawLine(
        Offset(w * 0.38, h * 0.665),
        Offset(w * 0.46, h * 0.655),
        crack,
      );
      canvas.drawLine(
        Offset(w * 0.56, h * 0.67),
        Offset(w * 0.64, h * 0.66),
        crack,
      );
    }

    // Rim and tapered body.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.21, h * 0.635, w * 0.58, h * 0.095),
        Radius.circular(w * 0.03),
      ),
      Paint()..color = tokens.terracotta,
    );
    final body = Path()
      ..moveTo(w * 0.25, h * 0.73)
      ..lineTo(w * 0.75, h * 0.73)
      ..lineTo(w * 0.675, h * 0.915)
      ..quadraticBezierTo(w * 0.5, h * 0.95, w * 0.325, h * 0.915)
      ..close();
    canvas.drawPath(body, Paint()..color = tokens.terracottaFillStrong);
    canvas.drawLine(
      Offset(w * 0.24, h * 0.67),
      Offset(w * 0.76, h * 0.67),
      Paint()
        ..color = tokens.cream.withValues(alpha: 0.4)
        ..strokeWidth = math.max(1, w * 0.01)
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintPlant(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final soilY = h * 0.66;

    if (stage == PlantStage.seed) {
      // A glossy seed resting on the soil, one cream root tip.
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.5, soilY - h * 0.035),
          width: w * 0.17,
          height: h * 0.12,
        ),
        Paint()..color = tokens.terracottaFillStrong,
      );
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.465, soilY - h * 0.065),
          width: w * 0.05,
          height: h * 0.035,
        ),
        Paint()..color = tokens.cream.withValues(alpha: 0.55),
      );
      final root = Path()
        ..moveTo(w * 0.5, soilY + h * 0.01)
        ..quadraticBezierTo(
          w * 0.52,
          soilY + h * 0.045,
          w * 0.56,
          soilY + h * 0.05,
        );
      canvas.drawPath(
        root,
        Paint()
          ..color = tokens.cream
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.2, w * 0.014)
          ..strokeCap = StrokeCap.round,
      );
      return;
    }

    // Stem height and leaf pairs grow with the stage.
    final stemTop = switch (stage) {
      PlantStage.sprout => h * 0.44,
      PlantStage.sapling => h * 0.32,
      PlantStage.growing => h * 0.24,
      PlantStage.blooming => h * 0.20,
      PlantStage.seed => soilY,
    };
    final leafPairs = stage.index; // sprout 1 … blooming 4
    final leafColor = thirsty
        ? Color.lerp(tokens.moss400, tokens.sage200, 0.45)!
        : tokens.moss400;
    final deepLeafColor = thirsty
        ? Color.lerp(tokens.pine600, tokens.sage200, 0.35)!
        : tokens.pine600;

    final stem = Path()
      ..moveTo(w * 0.5, soilY)
      ..quadraticBezierTo(w * 0.485, (soilY + stemTop) / 2, w * 0.5, stemTop);
    canvas.drawPath(
      stem,
      Paint()
        ..color = deepLeafColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = math.max(1.6, w * 0.02)
        ..strokeCap = StrokeCap.round,
    );

    for (var i = 0; i < leafPairs; i++) {
      final t = leafPairs == 1 ? 1.0 : i / (leafPairs - 1);
      final y = soilY - (soilY - stemTop) * (0.35 + 0.6 * t);
      final reach = w * (0.30 - 0.10 * t);
      final lift = h * (thirsty ? 0.045 : 0.11) * (1 - 0.4 * t);
      _leaf(canvas, Offset(w * 0.5, y), -reach, lift, leafColor);
      _leaf(canvas, Offset(w * 0.5, y - h * 0.02), reach, lift, deepLeafColor);
    }

    if (stage == PlantStage.growing) {
      // One small amber bud.
      canvas.drawCircle(
        Offset(w * 0.5, stemTop - h * 0.03),
        w * 0.045,
        Paint()..color = tokens.amber,
      );
    }
    if (stage == PlantStage.blooming) {
      _flower(canvas, Offset(w * 0.5, stemTop - h * 0.05), w * 0.085);
      _flower(
        canvas,
        Offset(w * 0.34, stemTop + h * 0.07),
        w * 0.055,
        berry: false,
      );
      _flower(canvas, Offset(w * 0.66, stemTop + h * 0.05), w * 0.06);
    }
  }

  /// One leaf from [base] reaching [dx] sideways and [lift] up.
  /// Thirsty leaves lift less but still point up — alive, waiting.
  void _leaf(Canvas canvas, Offset base, double dx, double lift, Color color) {
    final tip = Offset(base.dx + dx, base.dy - lift);
    final path = Path()
      ..moveTo(base.dx, base.dy)
      ..quadraticBezierTo(
        base.dx + dx * 0.55,
        base.dy - lift * 1.15,
        tip.dx,
        tip.dy,
      )
      ..quadraticBezierTo(
        base.dx + dx * 0.45,
        base.dy + lift * 0.25,
        base.dx,
        base.dy,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _flower(
    Canvas canvas,
    Offset center,
    double radius, {
    bool berry = true,
  }) {
    final petal = Paint()..color = berry ? tokens.berry : tokens.amber;
    for (var i = 0; i < 5; i++) {
      final angle = -math.pi / 2 + i * (2 * math.pi / 5);
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * radius * 0.72,
        radius * 0.55,
        petal,
      );
    }
    canvas.drawCircle(center, radius * 0.42, Paint()..color = tokens.cream);
  }

  @override
  bool shouldRepaint(_PlantFallbackPainter oldDelegate) =>
      oldDelegate.tokens != tokens ||
      oldDelegate.stage != stage ||
      oldDelegate.thirsty != thirsty;
}

/// Watering droplets falling to the soil plus one settling ripple.
/// [progress] runs 0..1 over the watering beat.
class _WateringPainter extends CustomPainter {
  const _WateringPainter({required this.tokens, required this.progress});

  final GardenTokens tokens;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final w = size.width;
    final h = size.height;
    final soilY = h * 0.66;

    // Droplets: staggered columns falling from above the plant.
    const columns = [-0.16, -0.07, 0.0, 0.08, 0.17];
    for (var i = 0; i < columns.length; i++) {
      final local = ((progress * 1.35) - i * 0.09).clamp(0.0, 1.0);
      if (local <= 0 || local >= 1) continue;
      final x = w * (0.5 + columns[i]);
      final y = h * 0.08 + (soilY - h * 0.08) * local;
      final alpha = (1 - local) * 0.85;
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: w * 0.028,
          height: h * 0.05,
        ),
        Paint()..color = tokens.river.withValues(alpha: alpha),
      );
    }

    // Ripple ring on the soil in the second half.
    final ripple = ((progress - 0.45) / 0.55).clamp(0.0, 1.0);
    if (ripple > 0) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(w * 0.5, soilY),
          width: w * (0.18 + 0.4 * ripple),
          height: h * (0.03 + 0.06 * ripple),
        ),
        Paint()
          ..color = tokens.river.withValues(alpha: (1 - ripple) * 0.6)
          ..style = PaintingStyle.stroke
          ..strokeWidth = math.max(1.2, w * 0.012),
      );
    }
  }

  @override
  bool shouldRepaint(_WateringPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.tokens != tokens;
}
