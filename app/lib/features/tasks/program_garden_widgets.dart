import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import 'task_models.dart';
import 'tasks_controller.dart';

/// Shared Living Garden presentation pieces for برنامه (tasks,
/// calendar, goals, focus), rebuilt in v6 «Iconly style»
/// (2026-12-13): mesh-gradient hero with one giant real number,
/// white radius-32 borderless [BigCard]s, gradient progress,
/// black pill CTA, 3D clay category objects. Presentation only:
/// providers, the database and business logic are untouched, and
/// every public API below keeps its v5 signature (new hero inputs
/// are optional) so coach/challenges keep compiling unchanged.
///
/// No live `BackdropFilter` is created anywhere in this file
/// except the editor sheet's existing chrome blur (the modal half
/// of the two-blur budget).

/// The nature metaphor painted behind each program hero.
enum ProgramHeroArt {
  /// Tasks: a stone path with seedlings (مسیر سنگفرش).
  stonePath,

  /// Calendar: a stone sundial in a clearing.
  sundial,

  /// Goals: distant mountains and a lantern at the summit.
  mountain,

  /// Focus: a river with still-water ripples.
  river,
}

/// Standard program-page scroll padding (v3 rhythm): pageMargin
/// (20) sides, one 16 step on top, and the shell-published dock
/// clearance (`MediaQuery.padding.bottom`) plus one 24 step below
/// so the last row rests clear of the floating dock. Pushed routes
/// (goal detail) publish only the gesture inset there, which is
/// exactly the clearance they need.
EdgeInsets programPagePadding(BuildContext context) {
  final tokens = context.garden;
  return EdgeInsets.fromLTRB(
    tokens.pageMargin,
    GardenSpace.s16,
    tokens.pageMargin,
    MediaQuery.paddingOf(context).bottom + GardenSpace.s24,
  );
}

/// Editor sheet scaffold (v6): radius-32 top corners matching
/// [BigCard], the ONE live-blur modal layer (dock + sheet = the
/// two-BackdropFilter budget), quiet handle, one title, one warm
/// subtitle line, then the form. Callers present it with a
/// transparent modal background and no Material drag handle so
/// this surface IS the sheet.
class GardenProgramSheet extends StatelessWidget {
  const GardenProgramSheet({
    super.key,
    required this.title,
    required this.subtitle,
    required this.children,
  });

  final String title;
  final String subtitle;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return GardenLiquidSurface(
      level: GardenMaterialLevel.chrome,
      blurSigma: tokens.blurSheet,
      radius: const BorderRadius.vertical(
        top: Radius.circular(GardenV6Tokens.radiusCard),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s12,
            GardenSpace.page,
            GardenSpace.s20 + MediaQuery.viewInsetsOf(context).bottom,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: ExcludeSemantics(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: v6.faintText.withValues(alpha: 0.55),
                        borderRadius: BorderRadius.circular(
                          GardenV6Tokens.radiusCapsule,
                        ),
                      ),
                      child: const SizedBox(
                        width: GardenSpace.s40,
                        height: GardenSpace.s4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: GardenSpace.s12),
                Text(
                  title,
                  style: tokens
                      .titleStyle(color: v6.onCard)
                      .copyWith(fontSize: 20, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: GardenSpace.s4),
                Text(subtitle, style: v6.quietLabelStyle(tokens)),
                const SizedBox(height: GardenSpace.s20),
                ...children,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// v6 page ground: one quiet warm stone wash (light) / deep warm
/// charcoal (dark) so white / charcoal [BigCard]s float on it by
/// shadow alone — the reference's flat ground, no diorama, no
/// gradient competing with the mesh hero.
class GardenProgramBackground extends StatelessWidget {
  const GardenProgramBackground({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    return ColoredBox(
      color: v6.isDark ? context.garden.background : v6.segmentTrack,
      child: child,
    );
  }
}

/// One 3D clay category object (assets/images/clay, manifest in
/// CLAY-ICONS.md), sized by the caller. Decorative by default:
/// the tile/card label next to it carries the meaning, so it is
/// excluded from semantics. A missing asset renders nothing —
/// never a broken-image glyph.
Widget programClayImage(String name, {double size = 64}) {
  return ExcludeSemantics(
    child: Image.asset(
      'assets/images/clay/clay_$name.webp',
      width: size,
      height: size,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) =>
          SizedBox(width: size, height: size),
    ),
  );
}

/// Program-page hero, v6: [MeshHero] carrying ONE giant real
/// number ([value], pre-formatted Persian digits by the caller),
/// a quiet eyebrow («tag · title») and one quiet label line
/// ([subtitle]). Optional frosted [segments] where real segments
/// exist, optional clay object in the corner slot, optional
/// [child] under the number (gradient progress / black pill).
///
/// [assetPath]/[art] are kept in the signature for call-site
/// compatibility; the mesh replaces the photographic band, so
/// they no longer paint. Callers that pass no [value] get the
/// title as the giant line — every برنامه page passes a real
/// number, so that path is only a safety net.
class GardenHeroHeader extends StatelessWidget {
  const GardenHeroHeader({
    super.key,
    required this.assetPath,
    required this.art,
    required this.tag,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.value,
    this.segments,
    this.selectedSegment = 0,
    this.onSegmentChanged,
    this.child,
    this.semanticLabel,
  });

  final String assetPath;
  final ProgramHeroArt art;
  final String tag;
  final String title;
  final String subtitle;

  /// Optional corner slot (clay object / real action).
  final Widget? trailing;

  /// The giant number, e.g. «۳» remaining or «۵۳٪». Real data only.
  final String? value;
  final List<String>? segments;
  final int selectedSegment;
  final ValueChanged<int>? onSegmentChanged;
  final Widget? child;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: MeshHero(
        value: value ?? title,
        eyebrow: '$tag · $title',
        label: subtitle,
        trailing: trailing,
        segments: segments,
        selectedSegment: selectedSegment,
        onSegmentChanged: onSegmentChanged,
        semanticLabel: semanticLabel,
        child: child,
      ),
    );
  }
}

/// The artwork layer itself: token gradient, the asset when it
/// exists, and the painted metaphor over/under it. Also used as the
/// `image` of a [BreakoutHero] on the goal detail page, where the
/// hero's own mask dissolves its lower edge.
class GardenHeroArtwork extends StatelessWidget {
  const GardenHeroArtwork({
    super.key,
    required this.assetPath,
    required this.art,
  });

  final String assetPath;
  final ProgramHeroArt art;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final sky = switch (art) {
      ProgramHeroArt.stonePath => [
        tokens.sage200,
        tokens.moss400,
        tokens.pine600,
      ],
      ProgramHeroArt.sundial => [tokens.mist50, tokens.sage200, tokens.moss400],
      ProgramHeroArt.mountain => [
        tokens.sage200,
        tokens.pine600,
        tokens.forest950,
      ],
      ProgramHeroArt.river => [tokens.sage200, tokens.river, tokens.pine600],
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: sky,
            ),
          ),
        ),
        Image.asset(
          assetPath,
          fit: BoxFit.cover,
          // Missing/undecodable asset → keep the painted metaphor.
          errorBuilder: (context, error, stackTrace) => const SizedBox.shrink(),
        ),
        CustomPaint(
          painter: _ProgramArtPainter(tokens: tokens, art: art),
        ),
      ],
    );
  }
}

/// Code-painted metaphor silhouettes. Geometry is intrinsic
/// illustration space (fractions of the paint box); colours are
/// tokens only. Painted over the asset as a soft foreground layer,
/// and alone it is the full fallback scene.
class _ProgramArtPainter extends CustomPainter {
  const _ProgramArtPainter({required this.tokens, required this.art});

  final GardenTokens tokens;
  final ProgramHeroArt art;

  @override
  void paint(Canvas canvas, Size size) {
    switch (art) {
      case ProgramHeroArt.stonePath:
        _paintStonePath(canvas, size);
      case ProgramHeroArt.sundial:
        _paintSundial(canvas, size);
      case ProgramHeroArt.mountain:
        _paintMountain(canvas, size);
      case ProgramHeroArt.river:
        _paintRiver(canvas, size);
    }
  }

  void _ridge(Canvas canvas, Size size, double base, Color color) {
    final path = Path()
      ..moveTo(0, size.height * base)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * (base - 0.20),
        size.width * 0.55,
        size.height * (base - 0.06),
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height * (base + 0.10),
        size.width,
        size.height * (base - 0.10),
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _paintStonePath(Canvas canvas, Size size) {
    _ridge(canvas, size, 0.78, tokens.pine600.withValues(alpha: 0.40));
    _ridge(canvas, size, 0.90, tokens.forest950.withValues(alpha: 0.55));
    // Stepping stones winding up the hill, shrinking with distance.
    final stone = Paint()..color = tokens.cream.withValues(alpha: 0.85);
    final centres = <Offset>[
      Offset(size.width * 0.50, size.height * 0.96),
      Offset(size.width * 0.44, size.height * 0.86),
      Offset(size.width * 0.52, size.height * 0.77),
      Offset(size.width * 0.47, size.height * 0.69),
      Offset(size.width * 0.52, size.height * 0.62),
    ];
    for (var i = 0; i < centres.length; i++) {
      final scale = 1.0 - i * 0.16;
      canvas.drawOval(
        Rect.fromCenter(
          center: centres[i],
          width: size.width * 0.16 * scale,
          height: size.height * 0.045 * scale,
        ),
        stone,
      );
    }
    // Seedlings beside the path: stem + two leaves.
    final leaf = Paint()
      ..color = tokens.sage200
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    for (final x in [0.24, 0.72, 0.34, 0.64]) {
      final baseY = size.height * (0.82 + (x * 37 % 1) * 0.10);
      final stemTop = Offset(size.width * x, baseY - size.height * 0.09);
      canvas.drawLine(Offset(size.width * x, baseY), stemTop, leaf);
      canvas.drawLine(
        stemTop,
        stemTop + Offset(-size.width * 0.035, -size.height * 0.035),
        leaf,
      );
      canvas.drawLine(
        stemTop,
        stemTop + Offset(size.width * 0.035, -size.height * 0.045),
        leaf,
      );
    }
  }

  void _paintSundial(Canvas canvas, Size size) {
    _ridge(canvas, size, 0.84, tokens.pine600.withValues(alpha: 0.35));
    _ridge(canvas, size, 0.94, tokens.forest950.withValues(alpha: 0.50));
    // Sun disc with soft rays, upper start side.
    final sunCentre = Offset(size.width * 0.78, size.height * 0.30);
    final ray = Paint()
      ..color = tokens.amber.withValues(alpha: 0.75)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4;
      final inner =
          sunCentre +
          Offset(math.cos(angle), math.sin(angle)) * size.height * 0.13;
      final outer =
          sunCentre +
          Offset(math.cos(angle), math.sin(angle)) * size.height * 0.19;
      canvas.drawLine(inner, outer, ray);
    }
    canvas.drawCircle(
      sunCentre,
      size.height * 0.10,
      Paint()..color = tokens.amber.withValues(alpha: 0.90),
    );
    // Sundial rings on the clearing.
    final dialCentre = Offset(size.width * 0.42, size.height * 0.74);
    final ring = Paint()
      ..color = tokens.cream.withValues(alpha: 0.80)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5;
    for (final r in [0.16, 0.11, 0.06]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: dialCentre,
          width: size.width * r * 2,
          height: size.height * r * 0.9,
        ),
        ring,
      );
    }
    canvas.drawLine(
      dialCentre,
      dialCentre + Offset(size.width * 0.05, -size.height * 0.16),
      Paint()
        ..color = tokens.cream
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  void _paintMountain(Canvas canvas, Size size) {
    // Far ridge, near ridge, summit lantern.
    final far = Path()
      ..moveTo(0, size.height * 0.78)
      ..lineTo(size.width * 0.30, size.height * 0.34)
      ..lineTo(size.width * 0.52, size.height * 0.62)
      ..lineTo(size.width * 0.74, size.height * 0.28)
      ..lineTo(size.width, size.height * 0.72)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      far,
      Paint()..color = tokens.pine600.withValues(alpha: 0.55),
    );
    _ridge(canvas, size, 0.92, tokens.forest950.withValues(alpha: 0.65));
    final lantern = Offset(size.width * 0.74, size.height * 0.24);
    canvas.drawCircle(
      lantern,
      size.height * 0.11,
      Paint()..color = tokens.amber.withValues(alpha: 0.28),
    );
    canvas.drawCircle(
      lantern,
      size.height * 0.045,
      Paint()..color = tokens.amber,
    );
    // Winding path of light toward the summit.
    final pathPaint = Paint()
      ..color = tokens.cream.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    final path = Path()
      ..moveTo(size.width * 0.46, size.height)
      ..quadraticBezierTo(
        size.width * 0.58,
        size.height * 0.72,
        size.width * 0.62,
        size.height * 0.52,
      )
      ..quadraticBezierTo(
        size.width * 0.66,
        size.height * 0.38,
        lantern.dx,
        lantern.dy + size.height * 0.05,
      );
    canvas.drawPath(path, pathPaint);
  }

  void _paintRiver(Canvas canvas, Size size) {
    _ridge(canvas, size, 0.66, tokens.pine600.withValues(alpha: 0.35));
    // Flowing bands.
    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.62 + i * 0.10);
      final band = Path()
        ..moveTo(0, y)
        ..quadraticBezierTo(
          size.width * 0.30,
          y - size.height * 0.07,
          size.width * 0.55,
          y,
        )
        ..quadraticBezierTo(
          size.width * 0.80,
          y + size.height * 0.07,
          size.width,
          y - size.height * 0.02,
        )
        ..lineTo(size.width, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        band,
        Paint()
          ..color = (i.isEven ? tokens.river : tokens.pine600).withValues(
            alpha: 0.30 + i * 0.13,
          ),
      );
    }
    // Still-water ripples around a moss stone.
    final stoneCentre = Offset(size.width * 0.68, size.height * 0.52);
    final ripple = Paint()
      ..color = tokens.cream.withValues(alpha: 0.75)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (final r in [0.07, 0.12, 0.17]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: stoneCentre + Offset(0, size.height * 0.05),
          width: size.width * r * 2,
          height: size.height * r * 0.55,
        ),
        ripple,
      );
    }
    canvas.drawOval(
      Rect.fromCenter(
        center: stoneCentre,
        width: size.width * 0.13,
        height: size.height * 0.09,
      ),
      Paint()..color = tokens.moss400,
    );
  }

  @override
  bool shouldRepaint(_ProgramArtPainter oldDelegate) =>
      oldDelegate.tokens != tokens || oldDelegate.art != art;
}

/// Section title with an optional trailing action: v6 quiet
/// hierarchy — one 17dp semibold line, one quiet caption, no
/// eyebrow chrome competing with the hero.
class GardenSectionTitle extends StatelessWidget {
  const GardenSectionTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: tokens
                    .titleStyle(color: v6.onCard)
                    .copyWith(fontSize: 17, fontWeight: FontWeight.w700),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: GardenSpace.s4),
                Text(subtitle!, style: v6.quietLabelStyle(tokens)),
              ],
            ],
          ),
        ),
        if (trailing != null) ...[
          const SizedBox(width: GardenSpace.s12),
          trailing!,
        ],
      ],
    );
  }
}

/// Legacy filled style, kept only for surfaces that cannot use
/// [GardenButton] (the forced-dark alarm page builds its own).
/// New program code uses GardenButton: primary = the one
/// glassProminent action, secondary = neutral content glass.
ButtonStyle gardenFilledStyle(BuildContext context, {bool river = false}) {
  final tokens = context.garden;
  final textTheme = Theme.of(context).textTheme;
  return FilledButton.styleFrom(
    backgroundColor: river ? tokens.tertiary : tokens.primary,
    foregroundColor: river ? tokens.onTertiary : tokens.onPrimary,
    minimumSize: const Size(48, GardenV6Tokens.ctaHeight),
    padding: const EdgeInsets.symmetric(horizontal: 20),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(GardenV6Tokens.radiusButton),
    ),
    textStyle: textTheme.labelLarge?.copyWith(
      fontFamily: tokens.bodyFontFamily,
      fontFamilyFallback: tokens.bodyFontFamilyFallback,
      fontWeight: FontWeight.w700,
      height: 1.25,
      leadingDistribution: TextLeadingDistribution.even,
    ),
  );
}

/// Secondary capsule button style (48dp floor, borderless soft
/// fill — owner rule: no outline hairline).
ButtonStyle gardenOutlinedStyle(BuildContext context) {
  final tokens = context.garden;
  final textTheme = Theme.of(context).textTheme;
  return OutlinedButton.styleFrom(
    foregroundColor: tokens.onSurface,
    backgroundColor: tokens.surfaceSunken,
    side: BorderSide.none,
    minimumSize: const Size(48, GardenV6Tokens.secondaryHeight),
    padding: const EdgeInsets.symmetric(horizontal: 20),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(GardenV6Tokens.radiusButton),
    ),
    textStyle: textTheme.labelLarge?.copyWith(
      fontFamily: tokens.bodyFontFamily,
      fontFamilyFallback: tokens.bodyFontFamilyFallback,
      fontWeight: FontWeight.w700,
      height: 1.25,
      leadingDistribution: TextLeadingDistribution.even,
    ),
  );
}

/// One task row, v6: a white radius-32 [BigCard], the check as an
/// [AnimatedGardenIcon] stroke-draw moment (circle → traced check
/// on completion, soft spring, instant under reduce-motion), tap
/// toggles, swipe defers/deletes with caller-owned Undo, plus an
/// explicit 48dp round action inside the card end — edit on the
/// tasks/calendar pages, unlink on the goal detail.
class GardenProgramTaskRow extends StatelessWidget {
  const GardenProgramTaskRow({
    super.key,
    required this.task,
    this.subtitle,
    required this.onToggle,
    this.onDefer,
    this.onDelete,
    this.actionIcon,
    this.actionLabel,
    this.onAction,
  });

  final TaskItem task;
  final String? subtitle;
  final VoidCallback onToggle;
  final VoidCallback? onDefer;
  final VoidCallback? onDelete;
  final GardenIconData? actionIcon;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return V6TaskRow(
      title: task.title,
      subtitle: subtitle,
      completed: task.completed,
      dismissibleKey: ValueKey('program-task-${task.id}'),
      onToggle: onToggle,
      onDefer: onDefer,
      onDelete: onDelete,
      actionIcon: actionIcon,
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }
}

/// The v6 task row itself, shared by برنامه rows and the امروز
/// task list so the check moment feels identical everywhere.
class V6TaskRow extends ConsumerWidget {
  const V6TaskRow({
    super.key,
    required this.title,
    this.subtitle,
    required this.completed,
    required this.onToggle,
    this.onDefer,
    this.onDelete,
    this.dismissibleKey,
    this.actionIcon,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? subtitle;
  final bool completed;
  final VoidCallback onToggle;
  final VoidCallback? onDefer;
  final VoidCallback? onDelete;
  final Key? dismissibleKey;
  final GardenIconData? actionIcon;
  final String? actionLabel;
  final VoidCallback? onAction;

  DismissDirection get _direction {
    if (onDefer != null && onDelete != null) {
      return DismissDirection.horizontal;
    }
    if (onDefer != null) return DismissDirection.startToEnd;
    if (onDelete != null) return DismissDirection.endToStart;
    return DismissDirection.none;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final label = [
      title,
      if (subtitle != null && subtitle!.isNotEmpty) subtitle!,
      completed ? strings.taskDoneSemantics : strings.taskNotDoneSemantics,
    ].join(', ');

    void toggle() {
      gardenSuccessHaptic();
      onToggle();
    }

    final card = BigCard(
      // Alignment law: card inset 20 sides / 16 vertical (was
      // off-grid 14); check disc 48, edit touch 48 with a 20
      // glyph centred (never stretched), 12 separation.
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Semantics(
              container: true,
              button: true,
              checked: completed,
              label: label,
              onTap: toggle,
              child: ExcludeSemantics(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: toggle,
                    borderRadius: BorderRadius.circular(
                      GardenV6Tokens.radiusTile,
                    ),
                    splashColor: v6.onCard.withValues(alpha: 0.05),
                    highlightColor: Colors.transparent,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: Row(
                        children: [
                          // Check disc: quiet ground, traced check
                          // when done (stroke-draw moment).
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: completed ? v6.cta : v6.tileGround,
                              shape: BoxShape.circle,
                            ),
                            child: Center(
                              child: AnimatedGardenIcon(
                                icon: completed
                                    ? GardenIcons.check
                                    : GardenIcons.circle,
                                active: completed,
                                moment: GardenIconMoment.check,
                                size: GardenIcon.medium,
                                color: completed ? v6.onCta : v6.faintText,
                                activeColor: v6.onCta,
                              ),
                            ),
                          ),
                          const SizedBox(width: GardenSpace.s12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AnimatedDefaultTextStyle(
                                  duration: GardenIconMotion.check,
                                  curve: GardenIconMotion.fluid,
                                  style: tokens
                                      .bodyStyle(
                                        color: completed
                                            ? v6.quietText
                                            : v6.onCard,
                                      )
                                      .copyWith(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        height: 1.55,
                                        decoration: completed
                                            ? TextDecoration.lineThrough
                                            : TextDecoration.none,
                                        decorationColor: v6.quietText,
                                      ),
                                  child: Text(title),
                                ),
                                if (subtitle != null &&
                                    subtitle!.isNotEmpty) ...[
                                  const SizedBox(height: 4),
                                  Text(
                                    subtitle!,
                                    style: v6.quietLabelStyle(tokens),
                                  ),
                                ],
                              ],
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
          if (actionIcon != null && onAction != null) ...[
            const SizedBox(width: GardenSpace.s12),
            Semantics(
              container: true,
              button: true,
              label: actionLabel,
              onTap: onAction,
              child: ExcludeSemantics(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: onAction,
                    customBorder: const CircleBorder(),
                    splashColor: v6.onCard.withValues(alpha: 0.06),
                    highlightColor: Colors.transparent,
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: GardenIcon(
                        actionIcon,
                        size: GardenIcon.small,
                        color: v6.quietText,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );

    if (_direction == DismissDirection.none) return card;
    return Dismissible(
      key: dismissibleKey ?? ValueKey('v6-task-$title-${subtitle ?? ''}'),
      direction: _direction,
      // Caller owns removal + Undo; the row only reports intent
      // and always springs back, so nothing is ever lost here.
      confirmDismiss: (direction) async {
        HapticFeedback.mediumImpact();
        if (direction == DismissDirection.startToEnd) {
          onDefer?.call();
        } else {
          onDelete?.call();
        }
        return false;
      },
      background: _V6SwipeBackground(
        alignment: AlignmentDirectional.centerStart,
        color: v6.progressStart,
        foreground: Colors.white,
        icon: GardenIcons.scheduleRounded,
        label: strings.defer,
      ),
      secondaryBackground: _V6SwipeBackground(
        alignment: AlignmentDirectional.centerEnd,
        color: v6.badge,
        foreground: v6.onBadge,
        icon: GardenIcons.deleteOutlineRounded,
        label: strings.delete,
      ),
      child: card,
    );
  }
}

class _V6SwipeBackground extends StatelessWidget {
  const _V6SwipeBackground({
    required this.alignment,
    required this.color,
    required this.foreground,
    required this.icon,
    required this.label,
  });

  final AlignmentDirectional alignment;
  final Color color;
  final Color foreground;
  final GardenIconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Container(
      alignment: alignment,
      padding: const EdgeInsets.symmetric(horizontal: GardenSpace.s20),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(GardenV6Tokens.radiusCard),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GardenIcon(icon, size: GardenIcon.small, color: foreground),
          const SizedBox(width: GardenSpace.s8),
          Text(
            label,
            style: tokens
                .labelStyle(color: foreground)
                .copyWith(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// Honest load-error card with a real retry (never a dead end).
class GardenProgramError extends ConsumerWidget {
  const GardenProgramError({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              GardenIcon(
                GardenIcons.ecoOutlined,
                size: GardenIcon.medium,
                color: v6.badge,
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Text(
                  strings.loadError,
                  style: tokens.bodyStyle(color: v6.onCard),
                ),
              ),
            ],
          ),
          const SizedBox(height: GardenSpace.s16),
          BlackPillButton(label: strings.todayRetry, onPressed: onRetry),
        ],
      ),
    );
  }
}

/// Swipe-defer: real reschedule to tomorrow (same time) through the
/// existing update API. Undo writes the exact snapshot back (same
/// id, same everything). Same behaviour as the Today page.
Future<void> deferTaskWithUndo(
  BuildContext context,
  WidgetRef ref,
  TaskItem task,
) async {
  final strings = ref.read(appStringsProvider);
  final messenger = ScaffoldMessenger.of(context);
  final controller = ref.read(tasksControllerProvider.notifier);
  final due = task.dueAt ?? DateTime.now();
  final tomorrow = due.add(const Duration(days: 1));
  await controller.updateTask(task.copyWith(dueAt: tomorrow));
  showGardenUndoSnackBarOnMessenger(
    messenger,
    message: strings.todayTaskDeferred,
    onUndo: () => controller.updateTask(task),
  );
}

/// Swipe-delete: real (soft) delete, no confirmation. Undo
/// un-soft-deletes the exact same row — same id, timestamps,
/// completed state and links — and re-syncs its reminder.
Future<void> deleteTaskWithUndo(
  BuildContext context,
  WidgetRef ref,
  TaskItem task,
) async {
  final strings = ref.read(appStringsProvider);
  final messenger = ScaffoldMessenger.of(context);
  final controller = ref.read(tasksControllerProvider.notifier);
  await controller.deleteTask(task.id);
  showGardenUndoSnackBarOnMessenger(
    messenger,
    message: strings.todayTaskDeleted,
    onUndo: () => controller.restoreTask(task),
  );
}

/// Persian-digit integer for program copy.
String programFaInt(int value) => toPersianDigits(value.toString());
