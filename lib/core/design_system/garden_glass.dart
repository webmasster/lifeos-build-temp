import 'package:flutter/material.dart';

import '../theme/garden_effects.dart';
import '../theme/garden_tokens.dart';
import 'garden_internal.dart';
import 'garden_liquid_glass.dart';
import 'garden_icons.dart';

/// Glass elevation tiers (DESIGN_SYSTEM.md 3). [floating] is reserved
/// for the dock and sheets; ordinary cards stay [base] or [raised].
enum GardenGlassElevation { base, raised, floating }

/// Content-glass card (v3 Liquid Glass): fake glass — layered
/// translucent gradient + specular edge over the pre-blurred
/// background, never a [BackdropFilter] at base/raised elevation.
/// [GardenGlassElevation.floating] uses the chrome recipe and is
/// the only tier that may opt into live blur via [liveBlur] — the
/// budget is two live blurs per screen including the dock, so
/// list cards must never opt in.
///
/// Text placed on this card must use semantic token colours
/// (`onSurface`, `mutedText`, `*Text` variants); the fill alone does
/// not guarantee contrast over bright imagery (DESIGN_SYSTEM.md 2.1).
class GardenGlassCard extends StatefulWidget {
  const GardenGlassCard({
    super.key,
    required this.child,
    this.elevation = GardenGlassElevation.base,
    this.onTap,
    this.padding,
    this.semanticLabel,
    this.liveBlur = false,
  });

  final Widget child;
  final GardenGlassElevation elevation;
  final VoidCallback? onTap;

  /// Inner padding; defaults to the large spacing token.
  final EdgeInsetsGeometry? padding;

  /// When set, the card is announced as one semantic node with this
  /// label (a button when [onTap] is present) and inner semantics are
  /// excluded. Leave null to let children speak for themselves.
  final String? semanticLabel;

  /// Opt-in live backdrop blur. Only honoured when
  /// `GardenEffects.liveBlurEnabled` is true.
  final bool liveBlur;

  @override
  State<GardenGlassCard> createState() => _GardenGlassCardState();
}

class _GardenGlassCardState extends State<GardenGlassCard> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (widget.onTap == null || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final radius = BorderRadius.circular(tokens.radiusCard);
    final animate = gardenAnimationsOn(context);

    Widget content = Padding(
      padding: widget.padding ?? EdgeInsets.all(tokens.spacingLg),
      child: widget.child,
    );
    if (widget.onTap != null) {
      // InkWell sits inside the surface so its ripple/focus paint
      // above the glass fill instead of behind it.
      content = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: widget.onTap,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          borderRadius: radius,
          splashColor: tokens.primary.withValues(alpha: 0.08),
          highlightColor: Colors.transparent,
          focusColor: tokens.focusRing.withValues(alpha: 0.14),
          child: content,
        ),
      );
    }

    // v3 material: base/raised = content glass (fake, no blur);
    // floating = chrome recipe, live blur only on explicit opt-in.
    // Press washes a primary tint into the glass (content-aware
    // tint) instead of drawing a hard border.
    Widget surface = GardenLiquidSurface(
      // Explicit liveBlur opt-in promotes the card to chrome
      // (v2 behaviour); floating is chrome by definition.
      level:
          widget.elevation == GardenGlassElevation.floating || widget.liveBlur
          ? GardenMaterialLevel.chrome
          : GardenMaterialLevel.content,
      radius: radius,
      tint: _pressed ? tokens.primary : null,
      liveBlur: widget.liveBlur,
      blurSigma: tokens.blurSheet,
      shadowLevel: switch (widget.elevation) {
        GardenGlassElevation.base => 1,
        GardenGlassElevation.raised => 2,
        GardenGlassElevation.floating => 3,
      },
      child: content,
    );

    // Press feedback: 98% spring scale (v3). Decorative only;
    // under reduce motion the tint wash remains.
    surface = AnimatedScale(
      scale: _pressed && animate ? 0.98 : 1,
      duration: gardenMotion(context, GardenMotion.press),
      curve: GardenMotion.springPress,
      child: surface,
    );

    if (widget.semanticLabel != null) {
      surface = Semantics(
        container: true,
        button: widget.onTap != null,
        label: widget.semanticLabel,
        onTap: widget.onTap,
        child: ExcludeSemantics(child: surface),
      );
    }

    return RepaintBoundary(child: surface);
  }
}

/// Small capsule label (the NATURE-style tag of DESIGN_SYSTEM.md 7).
///
/// [color] tints fill, border, icon and text. On light surfaces pass a
/// text-safe token (`mossText`, `terracottaText`, `riverText`,
/// `berryText`, `primary`); raw moss/terracotta/river fills fail AA as
/// small text on mist.
///
/// On a dark scene (hero artwork, the living header, the garden
/// island) pass [onDark]: the pill then carries its own dark forest
/// glass fill in BOTH themes instead of the theme's content glass,
/// which is near-white in light mode and washed light sage/cream
/// text out to white-on-light. With [onDark], [color] is the
/// foreground only and must stay light (`sage200` 8.68:1, `cream`
/// 10.87:1 on forest 800); it defaults to cream.
class GardenPillTag extends StatelessWidget {
  const GardenPillTag({
    super.key,
    required this.label,
    this.icon,
    this.color,
    this.onDark = false,
  });

  final String label;
  final GardenIconData? icon;
  final Color? color;

  /// Dark-scene variant: forest 800→950 translucent glass fill with
  /// a sage specular border, identical in light and dark themes.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final tint = onDark ? (color ?? tokens.cream) : (color ?? tokens.primary);
    final textTheme = Theme.of(context).textTheme;

    // Alignment law (tag role): fixed 32dp height, radius 16,
    // 12dp side padding, 16 icon + 6 gap, label centred.
    final content = SizedBox(
      height: 32,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              GardenIcon(icon, size: 16, color: tint),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textHeightBehavior: const TextHeightBehavior(
                  applyHeightToFirstAscent: false,
                  applyHeightToLastDescent: false,
                ),
                style: gardenBodyStyle(context, textTheme.labelMedium).copyWith(
                  color: tint,
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                  height: 1.25,
                  leadingDistribution: TextLeadingDistribution.even,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (!onDark) {
      return GardenLiquidSurface(
        level: GardenMaterialLevel.content,
        radius: BorderRadius.circular(tokens.radiusCapsule),
        tint: tint,
        shadowLevel: 0,
        child: content,
      );
    }

    // Dark forest glass: translucent enough to belong to the scene
    // behind it, opaque enough that sage/cream text keeps AA over
    // the brightest mound/hero pixel. Reduce-transparency /
    // performance mode renders it fully opaque, like every other
    // glass surface.
    final opaque = GardenEffects.of(context).opaqueGlass;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(tokens.radiusCapsule),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            tokens.forest800.withValues(alpha: opaque ? 1 : 0.88),
            tokens.forest950.withValues(alpha: opaque ? 1 : 0.94),
          ],
        ),
        // No hairline border (owner hard rule).
        boxShadow: [
          BoxShadow(
            color: tokens.forest950.withValues(alpha: 0.35),
            blurRadius: tokens.spacingMd,
            offset: Offset(0, tokens.spacingXs),
          ),
        ],
      ),
      child: content,
    );
  }
}

/// Motivational quote on glass, set in the display (naskh) face at
/// >= 20dp with line-height >= 1.8 (DESIGN_SYSTEM.md 4 and 7).
class GardenQuoteCard extends StatelessWidget {
  const GardenQuoteCard({super.key, required this.quote, this.attribution});

  final String quote;
  final String? attribution;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;

    return GardenGlassCard(
      elevation: GardenGlassElevation.raised,
      semanticLabel: attribution == null ? quote : '$quote — $attribution',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenIcon(
            GardenIcons.formatQuoteRounded,
            size: GardenIcon.large,
            color: tokens.primary,
          ),
          SizedBox(height: tokens.spacingSm),
          // Leila headline voice, generous leading for the quote.
          Text(quote, style: tokens.headlineStyle().copyWith(height: 1.8)),
          if (attribution != null) ...[
            SizedBox(height: tokens.spacingMd),
            Text(
              attribution!,
              style: gardenBodyStyle(
                context,
                textTheme.bodyMedium,
              ).copyWith(color: tokens.mutedText, height: 1.6),
            ),
          ],
        ],
      ),
    );
  }
}

/// Bento statistic tile: circular icon disc, large number, label and
/// an optional status line (DESIGN_SYSTEM.md 7). Only the big number
/// and short labels belong on bento glass — no body copy.
///
/// [color] tints the disc and status text; pass a text-safe token for
/// the status line (defaults to `successText`).
class GardenBentoStat extends StatelessWidget {
  const GardenBentoStat({
    super.key,
    required this.icon,
    required this.value,
    required this.label,
    this.status,
    this.color,
    this.onTap,
    this.semanticLabel,
  });

  final GardenIconData icon;

  /// Pre-formatted value (Persian digits are the caller's job, e.g.
  /// via `toPersianDigits`).
  final String value;
  final String label;
  final String? status;
  final Color? color;
  final VoidCallback? onTap;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final tint = color ?? tokens.successText;

    return GardenGlassCard(
      onTap: onTap,
      semanticLabel:
          semanticLabel ??
          [label, value, if (status != null) status].join('، '),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          GardenLiquidSurface(
            level: GardenMaterialLevel.content,
            radius: BorderRadius.circular(14),
            tint: tint,
            shadowLevel: 0,
            specular: false,
            child: SizedBox(
              width: 40,
              height: 40,
              child: GardenIcon(icon, size: 21, color: tint),
            ),
          ),
          SizedBox(height: tokens.spacingMd),
          Text(
            value,
            style: tokens.statStyle().copyWith(fontSize: 24, height: 1.3),
          ),
          SizedBox(height: tokens.spacingXs),
          Text(
            label,
            style: gardenBodyStyle(
              context,
              textTheme.bodyMedium,
            ).copyWith(color: tokens.mutedText, height: 1.6),
          ),
          if (status != null) ...[
            SizedBox(height: tokens.spacingXs),
            Text(
              status!,
              style: gardenBodyStyle(
                context,
                textTheme.bodySmall,
              ).copyWith(color: tokens.mutedText, height: 1.65),
            ),
          ],
        ],
      ),
    );
  }
}

/// Icon that mirrors itself in RTL when [mirror] is true.
///
/// Mirror directional glyphs: arrows (back/forward), chevrons,
/// reply/forward, undo/redo, exit/enter, trending and send.
/// Do NOT mirror: checkmarks, clocks, play/pause media controls,
/// search, settings and any symmetric or brand glyph — pass
/// `mirror: false` for those (the default true matches the common
/// navigation case; DESIGN_SYSTEM.md 10, AUDIT finding 14).
///
/// Glyphs whose [GardenIconData.mirror] is already true (most
/// Material arrows/chevrons) are flipped by the framework itself;
/// this widget detects that and does not flip them a second time.
class GardenDirectionalIcon extends StatelessWidget {
  const GardenDirectionalIcon({
    super.key,
    required this.icon,
    this.size,
    this.color,
    this.semanticLabel,
    this.mirror = true,
  });

  final GardenIconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  /// Flip horizontally under RTL. See class doc for which icons
  /// should and should not mirror.
  final bool mirror;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    Widget glyph = GardenIcon(
      icon,
      size: size ?? tokens.spacingXxl,
      color: color ?? tokens.onSurface,
      semanticLabel: semanticLabel,
    );
    if (mirror && isRtl && !icon.mirror) {
      glyph = Transform(
        alignment: Alignment.center,
        transform: Matrix4.diagonal3Values(-1, 1, 1),
        child: glyph,
      );
    }
    return glyph;
  }
}
