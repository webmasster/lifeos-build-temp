import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_locale.dart';
import '../theme/garden_tokens.dart';
import 'garden_glass.dart';
import 'garden_internal.dart';

/// Skeleton loading (v2, DESIGN_SYSTEM.md 13.5): placeholders that
/// match the real layouts (card, list tile, bento pair, chart,
/// hero) so content lands without layout jump. Shimmer is a slow
/// opacity breath on sunken wells — no gradient sweep, no blur —
/// and collapses to a static well under reduce-motion /
/// performance mode. Semantics: one live-region «در حال بارگذاری…»
/// node; the shapes themselves are excluded.
class GardenSkeleton extends StatefulWidget {
  const GardenSkeleton({super.key, this.width, this.height = 16, this.radius});

  final double? width;
  final double height;
  final double? radius;

  @override
  State<GardenSkeleton> createState() => _GardenSkeletonState();
}

class _GardenSkeletonState extends State<GardenSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (gardenAnimationsOn(context)) {
      if (!_controller.isAnimating) _controller.repeat(reverse: true);
    } else {
      _controller.stop();
      _controller.value = 0.5;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final alpha =
            0.55 + 0.45 * Curves.easeInOut.transform(_controller.value);
        final base = Color.lerp(
          tokens.surfaceSunken,
          tokens.outlineVariant,
          0.55,
        )!.withValues(alpha: alpha);
        return DecoratedBox(
          decoration: BoxDecoration(
            // Sunken well (v3): vertical gradient with a specular
            // top lip, blended toward the outline variant so
            // shapes read on any surface.
            color: base,
            borderRadius: BorderRadius.circular(
              widget.radius ?? tokens.radiusSmall,
            ),
          ),
          child: SizedBox(width: widget.width, height: widget.height),
        );
      },
    );
  }
}

/// Wraps a skeleton layout with the loading announcement.
class GardenSkeletonRegion extends StatelessWidget {
  const GardenSkeletonRegion({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    // Localized loading announcement (was hardcoded Persian);
    // falls back to Persian outside a ProviderScope (goldens).
    String label;
    try {
      label = ProviderScope.containerOf(
        context,
      ).read(appStringsProvider).loading;
    } catch (_) {
      label = const AppStrings(AppLanguage.fa).loading;
    }
    return Semantics(
      container: true,
      liveRegion: true,
      label: label,
      child: ExcludeSemantics(child: child),
    );
  }
}

/// Glass card skeleton: title line, two body lines, tag row.
/// Inner radii are concentric with the card (24 - 16 padding = 8).
class GardenSkeletonCard extends StatelessWidget {
  const GardenSkeletonCard({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final innerRadius = GardenRadius.concentric(
      tokens.radiusCard,
      tokens.spacingLg,
    );
    return GardenGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenSkeleton(
            width: 160,
            height: tokens.spacingXl,
            radius: innerRadius,
          ),
          SizedBox(height: tokens.spacingMd),
          const GardenSkeleton(height: 14),
          SizedBox(height: tokens.spacingSm),
          const GardenSkeleton(width: 220, height: 14),
          SizedBox(height: tokens.spacingLg),
          Row(
            children: [
              GardenSkeleton(
                width: 72,
                height: tokens.spacingXxl,
                radius: tokens.radiusCapsule,
              ),
              SizedBox(width: tokens.spacingSm),
              GardenSkeleton(
                width: 56,
                height: tokens.spacingXxl,
                radius: tokens.radiusCapsule,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Task/habit row skeleton: check disc + two lines.
class GardenSkeletonTile extends StatelessWidget {
  const GardenSkeletonTile({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return GardenGlassCard(
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacingLg,
        vertical: tokens.spacingMd,
      ),
      child: Row(
        children: [
          GardenSkeleton(
            width: kGardenMinTouchTarget,
            height: kGardenMinTouchTarget,
            radius: tokens.radiusCapsule,
          ),
          SizedBox(width: tokens.spacingMd),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                GardenSkeleton(width: 180, height: 15),
                SizedBox(height: 8),
                GardenSkeleton(width: 110, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Bento stat pair skeleton (matches GardenBentoStat footprint).
class GardenSkeletonBentoPair extends StatelessWidget {
  const GardenSkeletonBentoPair({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    Widget tile() => GardenGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenSkeleton(
            width: kGardenMinTouchTarget,
            height: kGardenMinTouchTarget,
            radius: tokens.radiusCapsule,
          ),
          SizedBox(height: tokens.spacingMd),
          GardenSkeleton(width: 64, height: tokens.spacingXxxl),
          SizedBox(height: tokens.spacingSm),
          const GardenSkeleton(width: 96, height: 13),
        ],
      ),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: tile()),
        SizedBox(width: tokens.cardGap),
        Expanded(child: tile()),
      ],
    );
  }
}

/// Weekly capsule-chart skeleton: seven bars, Saturday-first.
class GardenSkeletonChart extends StatelessWidget {
  const GardenSkeletonChart({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    const heights = [56.0, 84.0, 68.0, 104.0, 92.0, 120.0, 76.0];
    return GardenGlassCard(
      child: Column(
        children: [
          SizedBox(
            height: 128,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final h in heights)
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: tokens.spacingXs,
                      ),
                      child: GardenSkeleton(
                        height: h,
                        radius: tokens.radiusCapsule,
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SizedBox(height: tokens.spacingMd),
          const GardenSkeleton(width: 200, height: 12),
        ],
      ),
    );
  }
}

/// Whole-page skeleton (hero + bento + tiles) for first load.
class GardenSkeletonPage extends StatelessWidget {
  const GardenSkeletonPage({super.key});

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return GardenSkeletonRegion(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          GardenSkeleton(
            height: tokens.spacingXxxl * 5,
            radius: tokens.radiusCard,
          ),
          SizedBox(height: tokens.sectionGap),
          const GardenSkeletonBentoPair(),
          SizedBox(height: tokens.sectionGap),
          const GardenSkeletonTile(),
          SizedBox(height: tokens.cardGap),
          const GardenSkeletonTile(),
          SizedBox(height: tokens.cardGap),
          const GardenSkeletonTile(),
        ],
      ),
    );
  }
}
