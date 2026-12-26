import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/strings_remnants.dart';
import '../theme/garden_tokens.dart';
import 'garden_animated_icon.dart';
import 'garden_icons.dart';
import 'garden_internal.dart';
import 'garden_pressable.dart';
import 'garden_v6_tokens.dart';

/// v6 «Iconly style» components (owner references 2026-12-13).
/// Additive: v5 components keep serving existing pages; page
/// workers compose new screens from these.
///
/// The language, in one screen: a mesh-gradient hero (peach dawn
/// -> sage -> teal) carrying ONE giant number and a quiet label,
/// a white radius-32 borderless card floating over it with one
/// fact, a teal->deep gradient progress bar, and a black pill
/// CTA. Category entries are 3D clay objects on a soft ground
/// disc with a quiet label under them. Dark mode: deep warm
/// charcoal cards, muted mesh, cream pill inversion.
///
/// Every component: >= 48dp targets, Persian semantics, RTL by
/// construction (directional alignment only), reduce-motion
/// collapses animation to the end state, text survives 200%.

/// Mesh-gradient hero: gradient + radial glows + giant number +
/// quiet label, with an optional frosted segmented pill above
/// the number and a [child] slot under it (progress, CTA row).
///
/// [value] is pre-formatted by the caller (Persian digits, units)
/// so the hero never invents data. [semanticLabel] should carry
/// the full spoken fact; the visual number/label are excluded
/// from semantics when it is given.
class MeshHero extends StatelessWidget {
  const MeshHero({
    super.key,
    required this.value,
    this.label,
    this.eyebrow,
    this.trailing,
    this.segments,
    this.selectedSegment = 0,
    this.onSegmentChanged,
    this.child,
    this.semanticLabel,
    this.padding = const EdgeInsets.fromLTRB(24, 24, 24, 28),
  }) : assert(
         segments == null || onSegmentChanged != null,
         'segments need onSegmentChanged',
       );

  /// The giant number, e.g. «۷ ساعت ۴۳» or «۵۳٪».
  final String value;

  /// Quiet label under the number, e.g. «میانگین ۷ روز گذشته».
  final String? label;

  /// Quiet label above the segments/number, e.g. «مجموع امروز».
  final String? eyebrow;

  /// Optional corner slot (avatar, bell) at the top end.
  final Widget? trailing;

  /// Optional frosted segmented pill labels (2-3).
  final List<String>? segments;
  final int selectedSegment;
  final ValueChanged<int>? onSegmentChanged;

  /// Slot under the label (progress bar, stat row, CTA).
  final Widget? child;
  final String? semanticLabel;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (eyebrow != null || trailing != null)
          Row(
            children: [
              if (eyebrow != null)
                Expanded(
                  child: Text(
                    eyebrow!,
                    style: v6.quietLabelStyle(tokens, color: v6.onMeshQuiet),
                  ),
                )
              else
                const Spacer(),
              ?trailing,
            ],
          ),
        if (segments != null) ...[
          const SizedBox(height: 16),
          SegmentedPillToggle<int>(
            values: [for (var i = 0; i < segments!.length; i++) i],
            labels: segments!,
            selected: selectedSegment,
            onChanged: onSegmentChanged!,
            onMesh: true,
          ),
        ],
        const SizedBox(height: 20),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            value,
            style: v6.giantNumberStyle(tokens),
            textAlign: TextAlign.center,
            maxLines: 1,
          ),
        ),
        if (label != null) ...[
          const SizedBox(height: 8),
          Text(
            label!,
            style: v6.quietLabelStyle(tokens, color: v6.onMeshQuiet),
            textAlign: TextAlign.center,
          ),
        ],
        if (child != null) ...[const SizedBox(height: 24), child!],
      ],
    );
    return Semantics(
      container: true,
      label: semanticLabel,
      child: semanticLabel == null
          ? _meshSurface(context, v6, padding, content)
          : ExcludeSemantics(
              child: _meshSurface(context, v6, padding, content),
            ),
    );
  }

  Widget _meshSurface(
    BuildContext context,
    GardenV6Tokens v6,
    EdgeInsetsGeometry padding,
    Widget content,
  ) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(GardenV6Tokens.radiusHero),
      child: CustomPaint(
        painter: _MeshPainter(
          v6,
          rtl: Directionality.of(context) == TextDirection.rtl,
        ),
        child: Padding(padding: padding, child: content),
      ),
    );
  }
}

/// Paints the mesh: base gradient, two radial glows (peach at the
/// top-start, teal at the bottom-end, direction-aware so RTL
/// mirrors the dawn), and a soft centre scrim that keeps the
/// text zone at the measured stop contrast. Blob alpha is capped
/// by the contrast contract in garden_v6_tokens.dart.
class _MeshPainter extends CustomPainter {
  const _MeshPainter(this.v6, {required this.rtl});

  final GardenV6Tokens v6;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(rect, Paint()..shader = v6.meshGradient.createShader(rect));
    void glow(Offset center, double radius, Color color, double alpha) {
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(center, radius, [
            color.withValues(alpha: alpha),
            color.withValues(alpha: 0),
          ]),
      );
    }

    final startX = rtl ? size.width : 0.0;
    final endX = rtl ? 0.0 : size.width;
    glow(
      Offset(startX + (rtl ? -40 : 40), -30),
      size.width * 0.75,
      v6.meshGlowPeach,
      v6.isDark ? 0.35 : 0.45,
    );
    glow(
      Offset(endX + (rtl ? 40 : -40), size.height + 30),
      size.width * 0.8,
      v6.meshGlowTeal,
      v6.isDark ? 0.30 : 0.40,
    );
    // Centre scrim: protects giant-number contrast from the glows.
    glow(
      Offset(size.width / 2, size.height / 2),
      size.width * 0.62,
      const Color(0xFF141412),
      v6.isDark ? 0.10 : 0.14,
    );
  }

  @override
  bool shouldRepaint(_MeshPainter old) => old.v6 != v6 || old.rtl != rtl;
}

/// The big white / deep-charcoal card: radius 32, borderless,
/// soft shadow, generous padding. One fact per card — compose
/// [StatFact] inside, or any single-purpose content.
class BigCard extends StatelessWidget {
  const BigCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(GardenV6Tokens.cardPadding),
    this.onTap,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    final radius = BorderRadius.circular(GardenV6Tokens.radiusCard);
    Widget card = Container(
      decoration: BoxDecoration(
        color: v6.card,
        borderRadius: radius,
        boxShadow: v6.softShadow,
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: radius,
            splashColor: v6.onCard.withValues(alpha: 0.05),
            highlightColor: Colors.transparent,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
    if (onTap != null) card = GardenPressable(child: card);
    if (semanticLabel != null) {
      card = Semantics(
        container: true,
        button: onTap != null,
        label: semanticLabel,
        onTap: onTap,
        child: ExcludeSemantics(child: card),
      );
    }
    return card;
  }
}

/// Black pill CTA (cream inversion in dark): full-width by
/// default, 56dp tall (alignment law), one per screen region.
/// Radius follows the law: full pill only when wide
/// (>= 3x height); a short button gets radius 20 so it never
/// reads as a fat oval (owner phone shot: quick-add «افزودن»).
/// [loading] swaps the label for a spinner without changing
/// size; a null [onPressed] renders the quiet disabled state
/// (still announced as a disabled button).
class BlackPillButton extends StatelessWidget {
  const BlackPillButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
    this.height = GardenV6Tokens.ctaHeight,
    this.radius,
  });

  final String label;
  final VoidCallback? onPressed;
  final GardenIconData? icon;
  final bool loading;
  final bool expand;

  /// Corner radius override. Default by the law: expanded
  /// (wide) = full pill, non-expanded (short) = radius 20.
  /// Pass [GardenV6Tokens.radiusButton] when an expanded button
  /// sits in a narrow slot (quick-add submit, half-row pair).
  /// Explicit, never LayoutBuilder — pairs live inside
  /// IntrinsicHeight, which cannot query a LayoutBuilder.
  final double? radius;

  /// Fixed height — never stretched by a parent row (the v6
  /// phone bug: IntrinsicHeight+stretch inflated this into a
  /// huge oval beside the quick-add field).
  final double height;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final enabled = onPressed != null && !loading;
    final disabled = onPressed == null && !loading;
    // Disabled reads as a quiet soft pill, never a washed-out
    // grey oval (v6 phone bug).
    final fill = disabled ? v6.tileGround : v6.cta;
    final fg = disabled ? v6.quietText : v6.onCta;
    Widget button = _surface(
      context,
      tokens,
      v6,
      BorderRadius.circular(
        radius ??
            (expand
                ? GardenV6Tokens.radiusCapsule
                : GardenV6Tokens.radiusButton),
      ),
      fill,
      fg,
      enabled,
      disabled,
    );
    button = GardenPressable(enabled: enabled, child: button);
    return expand ? SizedBox(width: double.infinity, child: button) : button;
  }

  Widget _surface(
    BuildContext context,
    GardenTokens tokens,
    GardenV6Tokens v6,
    BorderRadius radius,
    Color fill,
    Color fg,
    bool enabled,
    bool disabled,
  ) {
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: label,
      onTap: enabled ? onPressed : null,
      child: ExcludeSemantics(
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: radius,
            boxShadow: disabled ? null : v6.softShadow,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: enabled
                    ? () {
                        HapticFeedback.selectionClick();
                        onPressed!();
                      }
                    : null,
                borderRadius: radius,
                splashColor: v6.onCta.withValues(alpha: 0.12),
                highlightColor: Colors.transparent,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Center(
                    child: loading
                        ? SizedBox.square(
                            dimension: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.4,
                              color: fg,
                            ),
                          )
                        : Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (icon != null) ...[
                                GardenIcon(
                                  icon,
                                  size: GardenIcon.small,
                                  color: fg,
                                ),
                                const SizedBox(width: 8),
                              ],
                              Flexible(
                                child: Text(
                                  label,
                                  style: v6
                                      .ctaLabelStyle(tokens)
                                      .copyWith(color: fg),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textHeightBehavior: const TextHeightBehavior(
                                    applyHeightToFirstAscent: false,
                                    applyHeightToLastDescent: false,
                                  ),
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
    );
  }
}

/// Teal -> deep gradient progress bar on a quiet track. Animates
/// to [value] with the fluid curve; instant under reduce-motion.
/// Announced as a Persian percentage.
class GradientProgressBar extends StatelessWidget {
  const GradientProgressBar({
    super.key,
    required this.value,
    this.height = 8,
    this.semanticLabel,
  });

  /// 0..1 (clamped).
  final double value;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    final target = value.clamp(0.0, 1.0);
    return Semantics(
      container: true,
      label:
          semanticLabel ??
          '${gardenStringsOf(context).progressWord} '
              '${gardenPercent(gardenStringsOf(context), target)}',
      child: ExcludeSemantics(
        child: Container(
          height: height,
          decoration: BoxDecoration(
            color: v6.progressTrack,
            borderRadius: BorderRadius.circular(height),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween(end: target),
            duration: gardenMotion(context, GardenIconMotion.morph),
            curve: GardenIconMotion.fluid,
            builder: (context, animated, _) => FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: math.max(animated, 0.0),
              child: Container(
                decoration: BoxDecoration(
                  gradient: v6.progressGradient,
                  borderRadius: BorderRadius.circular(height),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Segmented pill toggle. On the mesh ([onMesh]) the track is
/// frosted white and the active pill is near-solid white with
/// dark text; on a card the track is quiet stone and the active
/// pill is the card colour lifted by shadow. The active pill
/// slides with the fluid curve (directional, RTL-safe).
class SegmentedPillToggle<T> extends StatelessWidget {
  const SegmentedPillToggle({
    super.key,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onChanged,
    this.onMesh = false,
    this.icons,
  }) : assert(values.length == labels.length),
       assert(values.length >= 2),
       assert(icons == null || icons.length == values.length);

  final List<T> values;
  final List<String> labels;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool onMesh;
  final List<GardenIconData>? icons;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final selectedIndex = math.max(values.indexOf(selected), 0);
    final duration = gardenMotion(context, GardenIconMotion.morph);
    final trackColor = onMesh
        ? Colors.white.withValues(alpha: 0.22)
        : v6.segmentTrack;
    final activeColor = onMesh
        ? Colors.white.withValues(alpha: 0.94)
        : v6.segmentActive;
    final activeText = v6.onSegmentActive;
    // Inactive label in onCard, not quietText: the track was
    // darkened so it reads on the page background (v8), and
    // quietText on it fell below AA.
    final inactiveText = onMesh ? v6.onMesh : v6.onCard;

    // Alignment law: fixed 48 segment, 4 inset on all sides,
    // concentric radii (track 28 / segment 24) — the active
    // pill can never sit unevenly in its bar.
    return Container(
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(GardenV6Tokens.radiusSegmentTrack),
      ),
      padding: const EdgeInsets.all(GardenV6Tokens.segmentInset),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final segmentWidth = constraints.maxWidth / values.length;
          return Stack(
            children: [
              AnimatedPositionedDirectional(
                duration: duration,
                curve: GardenIconMotion.fluid,
                start: selectedIndex * segmentWidth,
                top: 0,
                bottom: 0,
                width: segmentWidth,
                child: Container(
                  decoration: BoxDecoration(
                    color: activeColor,
                    borderRadius: BorderRadius.circular(
                      GardenV6Tokens.radiusSegment,
                    ),
                    boxShadow: onMesh ? null : v6.softShadow,
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < values.length; i++)
                    Expanded(
                      child: Semantics(
                        container: true,
                        button: true,
                        selected: values[i] == selected,
                        label: labels[i],
                        onTap: () => onChanged(values[i]),
                        child: ExcludeSemantics(
                          child: Material(
                            type: MaterialType.transparency,
                            child: InkWell(
                              onTap: () {
                                if (values[i] != selected) {
                                  HapticFeedback.selectionClick();
                                }
                                onChanged(values[i]);
                              },
                              borderRadius: BorderRadius.circular(
                                GardenV6Tokens.radiusSegment,
                              ),
                              splashColor: Colors.transparent,
                              highlightColor: Colors.transparent,
                              child: Container(
                                height: GardenV6Tokens.segmentHeight,
                                alignment: Alignment.center,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    if (icons != null) ...[
                                      GardenIcon(
                                        icons![i],
                                        size: GardenIcon.small,
                                        color: values[i] == selected
                                            ? activeText
                                            : inactiveText,
                                      ),
                                      const SizedBox(width: 8),
                                    ],
                                    Flexible(
                                      child: AnimatedDefaultTextStyle(
                                        duration: duration,
                                        curve: GardenIconMotion.fluid,
                                        style: v6
                                            .quietLabelStyle(tokens)
                                            .copyWith(
                                              color: values[i] == selected
                                                  ? activeText
                                                  : inactiveText,
                                              fontWeight: values[i] == selected
                                                  ? FontWeight.w600
                                                  : FontWeight.w500,
                                              fontSize: 14,
                                              height: 1.25,
                                              leadingDistribution:
                                                  TextLeadingDistribution.even,
                                            ),
                                        child: Text(
                                          labels[i],
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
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
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

/// Category clay tile: a 3D clay object (image slot) standing on
/// a soft ground disc, quiet label under it, optional count/tag
/// badge at the corner. Pass the rendered clay asset as [image]
/// (page/asset workers own the renders); until an asset exists,
/// [icon] renders the garden glyph in the same slot — never a
/// broken or fake image.
class CategoryClayTile extends StatelessWidget {
  const CategoryClayTile({
    super.key,
    required this.label,
    this.image,
    this.icon,
    this.badgeLabel,
    this.selected = false,
    this.onTap,
    this.semanticLabel,
  }) : assert(image != null || icon != null, 'tile needs image or icon');

  final String label;

  /// 3D clay render slot (sized to 64dp by the tile).
  final Widget? image;
  final GardenIconData? icon;

  /// Small tag at the object's corner, e.g. «زیاد» or a count.
  final String? badgeLabel;
  final bool selected;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    Widget tile = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Soft ground disc the clay object stands on.
            Positioned(
              bottom: 2,
              child: Container(
                width: 56,
                height: 14,
                decoration: BoxDecoration(
                  color: v6.tileGround,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            SizedBox(
              width: 72,
              height: 72,
              child: Center(
                child:
                    image ??
                    GardenIcon(
                      icon,
                      size: 40,
                      color: selected ? v6.dockActive : v6.quietText,
                    ),
              ),
            ),
            if (badgeLabel != null)
              PositionedDirectional(
                bottom: 6,
                end: -4,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: v6.badge,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    badgeLabel!,
                    style: v6
                        .quietLabelStyle(tokens, color: v6.onBadge)
                        .copyWith(fontSize: 11, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: v6
              .quietLabelStyle(tokens, color: selected ? v6.onCard : null)
              .copyWith(
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
    tile = Container(
      constraints: const BoxConstraints(minWidth: 88, minHeight: 88),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
      decoration: BoxDecoration(
        color: selected ? v6.tileGround : Colors.transparent,
        borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
      ),
      child: tile,
    );
    if (onTap != null) {
      tile = GardenPressable(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(GardenV6Tokens.radiusTile),
            splashColor: v6.onCard.withValues(alpha: 0.05),
            highlightColor: Colors.transparent,
            child: tile,
          ),
        ),
      );
    }
    return Semantics(
      container: true,
      button: onTap != null,
      selected: selected,
      label: semanticLabel ?? label,
      onTap: onTap,
      child: ExcludeSemantics(child: tile),
    );
  }
}

/// One fact per card: quiet label, big tabular value, optional
/// quiet caption and corner slot. Renders inside a [BigCard] by
/// default ([inCard]); set false to place inside an existing
/// card/hero.
class StatFact extends StatelessWidget {
  const StatFact({
    super.key,
    required this.label,
    required this.value,
    this.caption,
    this.trailing,
    this.inCard = true,
    this.semanticLabel,
  });

  final String label;

  /// Pre-formatted big value (Persian digits + unit).
  final String value;
  final String? caption;
  final Widget? trailing;
  final bool inCard;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(child: Text(label, style: v6.quietLabelStyle(tokens))),
            ?trailing,
          ],
        ),
        const SizedBox(height: 8),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(value, style: v6.bigValueStyle(tokens), maxLines: 1),
        ),
        if (caption != null) ...[
          const SizedBox(height: 8),
          Text(caption!, style: v6.quietLabelStyle(tokens)),
        ],
      ],
    );
    final body = inCard ? BigCard(child: content) : content;
    return Semantics(
      container: true,
      label:
          semanticLabel ??
          '$label: $value'
              '${caption == null ? '' : '${gardenStringsOf(context).rmListJoiner}$caption'}',
      child: ExcludeSemantics(child: body),
    );
  }
}
