import 'package:flutter/material.dart';

import '../../core/design_system/garden_components.dart'
    show
        CategoryClayTile,
        GardenIcon,
        GardenIconData,
        GardenIcons,
        GardenPressable,
        GardenV6Context,
        GardenV6Tokens;
import '../../core/theme/garden_tokens.dart';

/// v6 «Iconly style» lane helpers for سلامت + من (fitness,
/// nutrition, profile, learning, coach, settings, onboarding,
/// premium, lock). The design-system v6 components
/// (MeshHero / BigCard / BlackPillButton / GradientProgressBar /
/// SegmentedPillToggle / CategoryClayTile / StatFact) are composed
/// directly by the pages; this file only adds what the DS does not
/// own: the clay asset paths, a clay image with an honest glyph
/// fallback, the category clay grid (owner food-grid reference),
/// a mesh panel for artwork heroes, and the equal-height quiet
/// pill that pairs with BlackPillButton (respectful-exit law).
///
/// No live blur anywhere here; every target is ≥48dp and every
/// label is Persian «تو» copy supplied by the caller.
abstract final class ClayAssets {
  static const broccoli = 'assets/images/clay/clay_broccoli.webp';
  static const carrot = 'assets/images/clay/clay_carrot.webp';
  static const apple = 'assets/images/clay/clay_apple.webp';
  static const waterBottle = 'assets/images/clay/clay_water_bottle.webp';
  static const dumbbell = 'assets/images/clay/clay_dumbbell.webp';
  static const runningShoe = 'assets/images/clay/clay_running_shoe.webp';
  static const heart = 'assets/images/clay/clay_heart.webp';
  static const sleepMoon = 'assets/images/clay/clay_sleep_moon.webp';
  static const sproutPot = 'assets/images/clay/clay_sprout_pot.webp';
  static const sun = 'assets/images/clay/clay_sun.webp';
  static const leaf = 'assets/images/clay/clay_leaf.webp';
  static const flame = 'assets/images/clay/clay_flame_streak.webp';
  static const waterDrop = 'assets/images/clay/clay_water_drop.webp';
  static const flower = 'assets/images/clay/clay_flower.webp';
  static const tree = 'assets/images/clay/clay_tree.webp';
  static const rainCloud = 'assets/images/clay/clay_rain_cloud.webp';
  static const calendar = 'assets/images/clay/clay_calendar.webp';
  static const clock = 'assets/images/clay/clay_clock.webp';
  static const goalMountain = 'assets/images/clay/clay_goal_mountain.webp';
  static const book = 'assets/images/clay/clay_book.webp';
  static const lotus = 'assets/images/clay/clay_lotus.webp';
  static const trophy = 'assets/images/clay/clay_trophy.webp';
  static const chatBubble = 'assets/images/clay/clay_chat_bubble.webp';
  static const quitShield = 'assets/images/clay/clay_quit_shield.webp';
}

/// One 3D clay object. Decorative by default (the tile/card label
/// carries the meaning); pass [semanticLabel] only when it stands
/// alone. A missing asset falls back to a garden glyph — never a
/// broken-image box.
class ClayImage extends StatelessWidget {
  const ClayImage(
    this.asset, {
    super.key,
    this.size = 64,
    this.semanticLabel,
    this.fallbackIcon = GardenIcons.ecoOutlined,
  });

  final String asset;
  final double size;
  final String? semanticLabel;
  final GardenIconData fallbackIcon;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    final image = Image.asset(
      asset,
      width: size,
      height: size,
      fit: BoxFit.contain,
      excludeFromSemantics: true,
      errorBuilder: (context, error, stack) =>
          GardenIcon(fallbackIcon, size: size * 0.62, color: v6.quietText),
    );
    if (semanticLabel == null) return ExcludeSemantics(child: image);
    return Semantics(image: true, label: semanticLabel, child: image);
  }
}

/// One entry of [V6ClayGrid].
class V6ClayTileData {
  const V6ClayTileData({
    required this.label,
    required this.asset,
    this.badgeLabel,
    this.selected = false,
    this.onTap,
    this.semanticLabel,
  });

  final String label;
  final String asset;

  /// Small corner tag with a REAL value only (count / percent).
  final String? badgeLabel;
  final bool selected;
  final VoidCallback? onTap;
  final String? semanticLabel;
}

/// Category clay grid like the owner's food card: clay objects on
/// soft ground discs with quiet labels, generous air, no frames.
/// Rows are built explicitly (not a shrink-wrapped GridView) so
/// 200% text grows the row instead of overflowing a fixed cell.
class V6ClayGrid extends StatelessWidget {
  const V6ClayGrid({super.key, required this.tiles, this.columns = 4});

  final List<V6ClayTileData> tiles;
  final int columns;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var start = 0; start < tiles.length; start += columns) {
      final slice = tiles.skip(start).take(columns).toList();
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < columns; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: i < slice.length
                      ? CategoryClayTile(
                          label: slice[i].label,
                          image: ClayImage(slice[i].asset, size: 64),
                          badgeLabel: slice[i].badgeLabel,
                          selected: slice[i].selected,
                          onTap: slice[i].onTap,
                          semanticLabel: slice[i].semanticLabel,
                        )
                      : const SizedBox.shrink(),
                ),
              ],
            ],
          ),
        ),
      );
      if (start + columns < tiles.length) {
        rows.add(const SizedBox(height: 8));
      }
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: rows,
    );
  }
}

/// Mesh-gradient panel for artwork heroes (onboarding plant,
/// paywall showcase, lock): the v6 mesh stops + two soft glows,
/// radius 36, painted — zero BackdropFilter. Text placed on it
/// must use `context.gardenV6.onMesh` / `onMeshQuiet` (measured
/// ≥5.2:1 on every stop in light, cream on charcoal in dark).
class V6MeshPanel extends StatelessWidget {
  const V6MeshPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.height,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return ClipRRect(
      borderRadius: BorderRadius.circular(GardenV6Tokens.radiusHero),
      child: DecoratedBox(
        decoration: BoxDecoration(gradient: v6.meshGradient),
        child: Stack(
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: rtl
                        ? const Alignment(0.85, -0.9)
                        : const Alignment(-0.85, -0.9),
                    radius: 0.95,
                    colors: [
                      v6.meshGlowPeach.withValues(
                        alpha: v6.isDark ? 0.32 : 0.42,
                      ),
                      v6.meshGlowPeach.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: rtl
                        ? const Alignment(-0.9, 1)
                        : const Alignment(0.9, 1),
                    radius: 1,
                    colors: [
                      v6.meshGlowTeal.withValues(
                        alpha: v6.isDark ? 0.28 : 0.38,
                      ),
                      v6.meshGlowTeal.withValues(alpha: 0),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              height: height,
              width: double.infinity,
              child: Padding(padding: padding, child: child),
            ),
          ],
        ),
      ),
    );
  }
}

/// Quiet pill with the SAME 56dp height as BlackPillButton
/// (alignment law) — the respectful-exit pair («فعلاً نه»,
/// «قبلی», restore). Card ground, no border shouting, radius
/// by the button law (pill only when wide, else 20), label
/// wraps at 200% text instead of truncating. [onMesh] renders
/// the frosted-white variant.
class V6QuietPillButton extends StatelessWidget {
  const V6QuietPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.onMesh = false,
    this.expand = true,
    this.radius,
  });

  final String label;
  final VoidCallback? onPressed;
  final GardenIconData? icon;
  final bool onMesh;
  final bool expand;

  /// Radius override (law: expanded wide = pill, short/narrow
  /// slot = 20). Explicit — pairs live in IntrinsicHeight.
  final double? radius;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final enabled = onPressed != null;
    final fg = onMesh ? v6.onMesh : v6.onCard;
    Widget button = _surface(
      context,
      tokens,
      v6,
      fg,
      enabled,
      BorderRadius.circular(
        radius ??
            (expand
                ? GardenV6Tokens.radiusCapsule
                : GardenV6Tokens.radiusButton),
      ),
    );
    button = GardenPressable(enabled: enabled, child: button);
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  Widget _surface(
    BuildContext context,
    GardenTokens tokens,
    GardenV6Tokens v6,
    Color fg,
    bool enabled,
    BorderRadius radius,
  ) {
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: label,
      onTap: enabled ? onPressed : null,
      child: ExcludeSemantics(
        child: Opacity(
          opacity: enabled ? 1 : 0.45,
          child: Container(
            constraints: const BoxConstraints(
              minHeight: GardenV6Tokens.ctaHeight,
            ),
            decoration: BoxDecoration(
              color: onMesh ? Colors.white.withValues(alpha: 0.22) : v6.card,
              borderRadius: radius,
              boxShadow: onMesh ? null : v6.softShadow,
            ),
            child: ClipRRect(
              borderRadius: radius,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onPressed,
                  borderRadius: radius,
                  splashColor: fg.withValues(alpha: 0.08),
                  highlightColor: Colors.transparent,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    child: Center(
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (icon != null) ...[
                            GardenIcon(icon, size: 20, color: fg),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: Text(
                              label,
                              textAlign: TextAlign.center,
                              style: v6
                                  .ctaLabelStyle(tokens)
                                  .copyWith(color: fg),
                            ),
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
    );
  }
}
