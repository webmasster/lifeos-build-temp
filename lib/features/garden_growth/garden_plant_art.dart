import 'package:flutter/material.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/theme/garden_effects.dart';
import '../../core/theme/garden_tokens.dart';

/// v3 3D plant art presentation (LIQUID-GLASS-RESEARCH.md §10,
/// app/assets/images/garden/V3-ASSETS.md).
///
/// The v3 renders share one canvas contract: 640x640 transparent,
/// identical terracotta pot, pot bottom baseline at y=600. So at
/// any display [size] the pot baseline sits at `size * 600 / 640`
/// and every plant in a row stands on the same line — growth
/// reads as the plant growing, never the pot resizing. The
/// renders carry no baked shadow; [GardenPlantArt] paints the
/// soft ground-shadow ellipse under the baseline so the pot sits
/// on the card instead of floating over it.
///
/// No live blur anywhere here: the shadow is a radial gradient,
/// the celebration is scale/fade, both collapse under
/// reduce-motion / performance mode.

/// Watering-can render (thirsty affordance), bundled in
/// pubspec.yaml; [GardenAssetOrFallback] still guards the load.
const String gardenWateringCanAsset = 'assets/images/garden/watering_can.webp';

/// Flowering-burst render for watering / badge celebrations.
const String gardenCelebrationBloomAsset =
    'assets/images/garden/celebration_bloom.webp';

/// Pot baseline as a fraction of the square render (600/640).
const double gardenPotBaselineFraction = 600 / 640;

/// Soft ground-shadow ellipse centred on the pot baseline.
/// [width] is the plant's display size; the ellipse is wider
/// than the pot rim (308/640 of the canvas) and fades to nothing
/// at its edge, like light from the upper left in the renders.
class GardenGroundShadow extends StatelessWidget {
  const GardenGroundShadow({super.key, required this.width, this.dark = false});

  /// Display size of the plant render above the shadow.
  final double width;

  /// True on the dark forest scene (باغ), where the shadow must
  /// read against forest 800/950 instead of a light card.
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final ellipseWidth = width * 0.64;
    final ellipseHeight = width * 0.09;
    return ExcludeSemantics(
      child: SizedBox(
        width: ellipseWidth,
        height: ellipseHeight,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(
              Radius.elliptical(ellipseWidth / 2, ellipseHeight / 2),
            ),
            gradient: RadialGradient(
              colors: [
                tokens.forest950.withValues(alpha: dark ? 0.55 : 0.28),
                tokens.forest950.withValues(alpha: 0),
              ],
              stops: const [0.35, 1],
            ),
          ),
        ),
      ),
    );
  }
}

/// One 3D plant, large and crisp, standing on its ground shadow.
///
/// [thirsty] swaps to the thirsty render (via [PlantGrowth]) and
/// adds the watering-can affordance at the pot's side — the
/// whole card stays the tap target; the can is a visual cue,
/// never a separate small button. [watering] plays the
/// celebration bloom over the plant for the watering beat the
/// caller controls.
class GardenPlantArt extends StatelessWidget {
  const GardenPlantArt({
    super.key,
    required this.stage,
    required this.size,
    this.thirsty = false,
    this.watering = false,
    this.dark = false,
    this.semanticLabel,
  });

  final PlantStage stage;

  /// Square edge of the render in dp. Cards use 132, the island
  /// hero 208, list rows 72 — always a GardenSpace-friendly size
  /// so baselines align across a grid.
  final double size;
  final bool thirsty;
  final bool watering;
  final bool dark;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final canSize = size * 0.34;
    return SizedBox.square(
      dimension: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Ground shadow first: its centre sits on the pot
          // baseline (600/640), so every card's shadow line
          // aligns even when stages differ.
          Positioned(
            left: 0,
            right: 0,
            bottom: size * (1 - gardenPotBaselineFraction) - size * 0.045,
            child: Center(
              child: GardenGroundShadow(width: size, dark: dark),
            ),
          ),
          Positioned.fill(
            child: PlantGrowth(
              stage: stage,
              thirsty: thirsty,
              size: size,
              watering: watering,
              semanticLabel: semanticLabel,
            ),
          ),
          if (thirsty && !watering)
            PositionedDirectional(
              start: -GardenSpace.s4,
              bottom: size * (1 - gardenPotBaselineFraction),
              child: ExcludeSemantics(
                child: SizedBox.square(
                  dimension: canSize,
                  child: GardenAssetOrFallback(
                    assetPath: gardenWateringCanAsset,
                    fallback: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: tokens.river.withValues(alpha: 0.22),
                      ),
                      child: GardenIcon(
                        GardenIcons.waterDropOutlined,
                        size: canSize * 0.5,
                        color: dark ? tokens.cream : tokens.riverText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          if (watering)
            Positioned.fill(child: GardenCelebrationBloom(size: size)),
        ],
      ),
    );
  }
}

/// The empty pot, large and beautiful, on its ground shadow —
/// the empty-state hero for باغ / عادت‌ها / ترک.
class GardenEmptyPotArt extends StatelessWidget {
  const GardenEmptyPotArt({super.key, this.size = 192, this.dark = false});

  final double size;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: size,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: size * (1 - gardenPotBaselineFraction) - size * 0.045,
              child: Center(
                child: GardenGroundShadow(width: size, dark: dark),
              ),
            ),
            Positioned.fill(
              child: GardenAssetOrFallback(
                assetPath: gardenEmptyPotAsset,
                fallback: PlantGrowth(stage: PlantStage.seed, size: size),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Celebration bloom overlay: the flowering burst scales up over
/// the plant and settles, one shot. Reduce-motion / performance
/// mode renders nothing — the snackbar and the done badge carry
/// the success, motion is never the only signal.
class GardenCelebrationBloom extends StatelessWidget {
  const GardenCelebrationBloom({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final effects = GardenEffects.of(context);
    if (!effects.animationsEnabled ||
        effects.performanceModeActive ||
        MediaQuery.disableAnimationsOf(context)) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: ExcludeSemantics(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0, end: 1),
          duration: GardenMotion.celebration,
          curve: GardenMotion.enter,
          builder: (context, t, child) {
            // Bloom in fast, hold, then soften away so the grown
            // plant is what remains on screen.
            final opacity = t < 0.25
                ? t / 0.25
                : t > 0.75
                ? (1 - t) / 0.25
                : 1.0;
            return Opacity(
              opacity: opacity.clamp(0.0, 1.0),
              child: Transform.scale(
                scale: 0.72 + 0.36 * t,
                alignment: Alignment.bottomCenter,
                child: child,
              ),
            );
          },
          child: GardenAssetOrFallback(
            assetPath: gardenCelebrationBloomAsset,
            fallback: const SizedBox.shrink(),
          ),
        ),
      ),
    );
  }
}
