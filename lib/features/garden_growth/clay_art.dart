import 'package:flutter/material.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/theme/garden_tokens.dart';

/// v6 clay category art for the باغ / ترک / چالش‌ها lane.
///
/// The 24 clay renders live in `assets/images/clay/` (manifest:
/// CLAY-ICONS.md, all in pubspec). This helper is the one place
/// the lane names them, so a missing/failed decode falls back to
/// the matching garden glyph instead of a broken image — never a
/// fake picture, never a crash.
abstract final class GardenClay {
  static const String sproutPot = 'assets/images/clay/clay_sprout_pot.webp';
  static const String sun = 'assets/images/clay/clay_sun.webp';
  static const String leaf = 'assets/images/clay/clay_leaf.webp';
  static const String flameStreak = 'assets/images/clay/clay_flame_streak.webp';
  static const String waterDrop = 'assets/images/clay/clay_water_drop.webp';
  static const String flower = 'assets/images/clay/clay_flower.webp';
  static const String tree = 'assets/images/clay/clay_tree.webp';
  static const String rainCloud = 'assets/images/clay/clay_rain_cloud.webp';
  static const String trophy = 'assets/images/clay/clay_trophy.webp';
  static const String quitShield = 'assets/images/clay/clay_quit_shield.webp';
  static const String book = 'assets/images/clay/clay_book.webp';
  static const String lotus = 'assets/images/clay/clay_lotus.webp';
  static const String apple = 'assets/images/clay/clay_apple.webp';
  static const String runningShoe = 'assets/images/clay/clay_running_shoe.webp';
  static const String waterBottle = 'assets/images/clay/clay_water_bottle.webp';
  static const String goalMountain =
      'assets/images/clay/clay_goal_mountain.webp';
  static const String heart = 'assets/images/clay/clay_heart.webp';
  static const String calendar = 'assets/images/clay/clay_calendar.webp';
}

/// One clay object at [size]dp, decorative by default (the text
/// beside it carries the meaning); pass [semanticLabel] only when
/// the object itself is the fact.
class ClayArt extends StatelessWidget {
  const ClayArt({
    super.key,
    required this.asset,
    required this.fallbackIcon,
    this.size = 64,
    this.semanticLabel,
  });

  final String asset;
  final GardenIconData fallbackIcon;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    final art = SizedBox.square(
      dimension: size,
      child: Image.asset(
        asset,
        fit: BoxFit.contain,
        excludeFromSemantics: true,
        errorBuilder: (context, error, stackTrace) => Center(
          child: GardenIcon(
            fallbackIcon,
            size: size * 0.62,
            color: v6.quietText,
          ),
        ),
      ),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: art);
    return Semantics(label: semanticLabel, child: art);
  }
}

/// Soft ground well a 3D plant / clay object stands in (v6
/// radius-28 tile ground, borderless). [warm] is the thirsty
/// highlight: a gentle peach wash, never a warning colour.
class ClayWell extends StatelessWidget {
  const ClayWell({
    super.key,
    required this.child,
    this.height = 132,
    this.warm = false,
  });

  final Widget child;
  final double height;
  final bool warm;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        color: warm
            ? Color.alphaBlend(
                v6.meshGlowPeach.withValues(alpha: v6.isDark ? 0.22 : 0.28),
                v6.tileGround,
              )
            : v6.tileGround,
        borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
      ),
      child: Center(child: child),
    );
  }
}

/// Small quiet pill (stage / thirsty / protected / premium …).
/// Text is always v6 onCard/quiet on the stone track — measured
/// pairs, never colour-alone meaning.
class GardenV6Pill extends StatelessWidget {
  const GardenV6Pill({super.key, required this.label, this.icon});

  final String label;
  final GardenIconData? icon;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Container(
      constraints: const BoxConstraints(minHeight: 32),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: v6.segmentTrack,
        borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCapsule),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            GardenIcon(icon, size: GardenIcon.small, color: v6.quietText),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: v6
                  .quietLabelStyle(tokens, color: v6.onCard)
                  .copyWith(fontWeight: FontWeight.w600, fontSize: 12.5),
            ),
          ),
        ],
      ),
    );
  }
}
