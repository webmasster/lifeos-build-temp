import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_learning_coach.dart';
// v3 dedupe: the section header and skeleton below are thin
// adapters over the design-system versions (the barrel hides the
// DS names because this file's adapters keep the richer local API
// — icon/caption, rows/hero — for سلامت + من and the surfaces
// that import them from here: paywall, challenges, onboarding).
import '../../core/design_system/garden_controls.dart' as ds_controls;
import '../../core/design_system/garden_skeleton.dart' as ds_skeleton;
import '../../core/theme/garden_effects.dart';
import '../../core/theme/garden_tokens.dart';
import 'v6_lane_widgets.dart' show V6QuietPillButton;

/// Shared Living Garden presentation helpers for the سلامت + من
/// surfaces (fitness, nutrition, profile, learning, coach, settings).
///
/// These live under coach/ only because Step 4b ownership does not
/// include core/design_system; the coordinator may relocate this file
/// into the design system without API changes. Everything here is
/// presentation-only: no database access, no invented data. The one
/// read is the mood check-in history that Step 3 already persists in
/// SharedPreferences (see [loadGardenMoodHistory]).
///
/// v6 «Iconly style» (2026-12-13): the shared kit below is now a
/// thin adapter over the design-system v6 components — white /
/// deep-charcoal radius-32 borderless [BigCard] sections, black
/// pill primary actions, teal→deep [GradientProgressBar] — so every
/// سلامت + من surface speaks one language while page APIs (and
/// their tests) stay unchanged. [darkLandscape] is kept for API
/// compatibility; the v6 ground already follows the theme.

/// v6 page ground: warm stone in light, deep warm charcoal in
/// dark — the quiet field the white radius-32 cards float on.
/// No gradient diorama behind text (contrast), no live blur.
class GardenPageBackground extends StatelessWidget {
  const GardenPageBackground({
    super.key,
    required this.child,
    this.darkLandscape = false,
  });

  final Widget child;
  final bool darkLandscape;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: v6.isDark
              ? [v6.meshBase, v6.tileGround]
              : [v6.tileGround, v6.card],
        ),
      ),
      child: child,
    );
  }
}

/// A v6 [BigCard] section whose child may contain [ListTile]s.
/// Radius 32, borderless, soft shadow; [elevation] is accepted for
/// API compatibility and no longer changes the material (v6 has
/// one card). No live blur anywhere.
class GardenGlassSection extends StatelessWidget {
  const GardenGlassSection({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.semanticLabel,
    this.elevation = GardenGlassElevation.base,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final String? semanticLabel;
  final GardenGlassElevation elevation;

  @override
  Widget build(BuildContext context) {
    return BigCard(
      padding: padding ?? const EdgeInsets.all(GardenV6Tokens.cardPadding),
      onTap: onTap,
      semanticLabel: semanticLabel,
      child: Material(type: MaterialType.transparency, child: child),
    );
  }
}

/// Which code-drawn landscape stands in when a hero asset is absent.
enum GardenHeroMotif { river, tree, lantern, soil }

/// Hero artwork with a guaranteed fallback: the bundled WebP when it
/// exists, otherwise a token-coloured gradient landscape painted in
/// code. The hero assets (`assets/images/garden/hero_*.webp`) are not
/// in pubspec yet, so today every hero renders the fallback — the
/// layout, semantics and contrast are identical either way, and
/// dropping the files in later needs no code change.
class GardenHeroImage extends StatelessWidget {
  const GardenHeroImage({
    super.key,
    required this.assetPath,
    required this.semanticLabel,
    this.motif = GardenHeroMotif.tree,
    this.height = 160,
    this.borderRadius,
  });

  final String assetPath;
  final String semanticLabel;
  final GardenHeroMotif motif;
  final double height;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final radius = borderRadius ?? BorderRadius.circular(tokens.radiusCard);
    return Semantics(
      image: true,
      label: semanticLabel,
      child: ExcludeSemantics(
        child: RepaintBoundary(
          child: ClipRRect(
            borderRadius: radius,
            child: SizedBox(
              height: height,
              width: double.infinity,
              child: Image.asset(
                assetPath,
                fit: BoxFit.cover,
                // Decorative landscape: keep it out of the semantics
                // tree (the label above carries the meaning) and
                // never let a missing asset break the screen.
                excludeFromSemantics: true,
                errorBuilder: (context, error, stackTrace) => CustomPaint(
                  painter: _HeroFallbackPainter(tokens: tokens, motif: motif),
                  size: Size(double.infinity, height),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Token-gradient landscape: dawn sky, layered hills, and one motif
/// (river bend / branching tree / lantern tree / soil rows). All
/// colours come from [GardenTokens]; geometry is fractions of the
/// paint box.
class _HeroFallbackPainter extends CustomPainter {
  const _HeroFallbackPainter({required this.tokens, required this.motif});

  final GardenTokens tokens;
  final GardenHeroMotif motif;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final sky = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [tokens.forest800, tokens.pine600, tokens.sage200],
        stops: const [0, 0.55, 1],
      ).createShader(rect);
    canvas.drawRect(rect, sky);

    // Low sun, top-left light per DESIGN_SYSTEM.md section 10.
    final sunCenter = Offset(size.width * 0.22, size.height * 0.30);
    canvas.drawCircle(
      sunCenter,
      size.height * 0.30,
      Paint()..color = tokens.amber.withValues(alpha: 0.35),
    );
    canvas.drawCircle(
      sunCenter,
      size.height * 0.15,
      Paint()..color = tokens.amber,
    );

    // Layered hills, far to near.
    _hill(canvas, size, 0.58, tokens.moss400.withValues(alpha: 0.75));
    _hill(canvas, size, 0.72, tokens.pine600);
    _hill(canvas, size, 0.88, tokens.forest800);

    switch (motif) {
      case GardenHeroMotif.river:
        _river(canvas, size);
      case GardenHeroMotif.tree:
      case GardenHeroMotif.lantern:
        _tree(canvas, size, lantern: motif == GardenHeroMotif.lantern);
      case GardenHeroMotif.soil:
        _soilRows(canvas, size);
    }
  }

  void _hill(Canvas canvas, Size size, double base, Color color) {
    final path = Path()
      ..moveTo(0, size.height * base)
      ..quadraticBezierTo(
        size.width * 0.30,
        size.height * (base - 0.16),
        size.width * 0.55,
        size.height * base,
      )
      ..quadraticBezierTo(
        size.width * 0.80,
        size.height * (base + 0.10),
        size.width,
        size.height * (base - 0.04),
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _river(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.62, size.height * 0.62)
      ..cubicTo(
        size.width * 0.45,
        size.height * 0.74,
        size.width * 0.72,
        size.height * 0.84,
        size.width * 0.52,
        size.height,
      )
      ..lineTo(size.width * 0.72, size.height)
      ..cubicTo(
        size.width * 0.88,
        size.height * 0.86,
        size.width * 0.60,
        size.height * 0.76,
        size.width * 0.74,
        size.height * 0.62,
      )
      ..close();
    canvas.drawPath(path, Paint()..color = tokens.river);
    // Stepping stones across the bend.
    final stone = Paint()..color = tokens.sage200;
    for (var i = 0; i < 3; i++) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(
            size.width * (0.60 + i * 0.07),
            size.height * (0.82 + i * 0.05),
          ),
          width: size.width * 0.07,
          height: size.height * 0.045,
        ),
        stone,
      );
    }
  }

  void _tree(Canvas canvas, Size size, {required bool lantern}) {
    final base = Offset(size.width * 0.68, size.height * 0.94);
    final trunkPaint = Paint()
      ..color = tokens.forest950
      ..strokeWidth = size.height * 0.045
      ..strokeCap = StrokeCap.round;
    final crown = Offset(size.width * 0.68, size.height * 0.42);
    canvas.drawLine(base, crown, trunkPaint);
    // Branching limbs — the learning/coach metaphor.
    final branchPaint = Paint()
      ..color = tokens.forest950
      ..strokeWidth = size.height * 0.026
      ..strokeCap = StrokeCap.round;
    final limbs = <(double, double)>[
      (0.50, 0.30),
      (0.58, 0.20),
      (0.78, 0.22),
      (0.86, 0.34),
      (0.68, 0.14),
    ];
    for (final (x, y) in limbs) {
      final end = Offset(size.width * x, size.height * y);
      canvas.drawLine(
        Offset(size.width * 0.68, size.height * 0.52),
        end,
        branchPaint,
      );
      canvas.drawCircle(
        end,
        size.height * 0.085,
        Paint()..color = tokens.moss400,
      );
    }
    canvas.drawCircle(
      crown,
      size.height * 0.13,
      Paint()..color = tokens.pine600,
    );
    if (lantern) {
      final lamp = Offset(size.width * 0.84, size.height * 0.46);
      canvas.drawLine(
        Offset(size.width * 0.84, size.height * 0.36),
        lamp,
        branchPaint,
      );
      canvas.drawCircle(
        lamp,
        size.height * 0.11,
        Paint()..color = tokens.amber.withValues(alpha: 0.4),
      );
      canvas.drawCircle(
        lamp,
        size.height * 0.05,
        Paint()..color = tokens.amber,
      );
    }
  }

  void _soilRows(Canvas canvas, Size size) {
    final soil = Paint()..color = tokens.terracottaFillStrong;
    for (var i = 0; i < 4; i++) {
      final y = size.height * (0.80 + i * 0.055);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTRB(size.width * 0.08, y, size.width * 0.92, y + 5),
          const Radius.circular(GardenSpace.s4),
        ),
        soil,
      );
    }
    // Seedlings along the rows.
    final leaf = Paint()..color = tokens.moss400;
    for (var i = 0; i < 6; i++) {
      final x = size.width * (0.16 + i * 0.13);
      final y = size.height * (0.78 + (i % 2) * 0.055);
      canvas.drawCircle(Offset(x - 5, y - 6), 6, leaf);
      canvas.drawCircle(Offset(x + 5, y - 6), 6, leaf);
    }
  }

  @override
  bool shouldRepaint(_HeroFallbackPainter oldDelegate) =>
      oldDelegate.tokens != tokens || oldDelegate.motif != motif;
}

/// Localised number: integers plain, fractions one decimal, in
/// the digits of [strings] (Persian by default, so existing
/// callers keep their exact output).
String gardenFaNum(
  num value, [
  AppStrings strings = const AppStrings(AppLanguage.fa),
]) {
  final text = value % 1 == 0
      ? value.toInt().toString()
      : value.toStringAsFixed(1);
  // Persian/Arabic decimal separator ٫ (U+066B); comma for
  // es/de/fr; dot for English.
  final separator = switch (strings.language) {
    AppLanguage.fa || AppLanguage.ar => '٫',
    AppLanguage.en => '.',
    _ => ',',
  };
  return strings.digits(text.replaceAll('.', separator));
}

/// Saturday-first week labels (DESIGN_SYSTEM.md section 7),
/// Persian reference for not-yet-migrated callers; localised
/// surfaces use AppStrings.lcWeekLabels instead.
const List<String> gardenWeekLabels = [
  'شنبه',
  'یکشنبه',
  'دوشنبه',
  'سه‌شنبه',
  'چهارشنبه',
  'پنجشنبه',
  'جمعه',
];

/// Index of [date] inside its Saturday-first week: Saturday 0 …
/// Friday 6. (DateTime.weekday is Monday 1 … Sunday 7.)
int gardenWeekIndex(DateTime date) => (date.weekday + 1) % 7;

/// Local midnight of the Saturday that starts [date]'s week.
DateTime gardenWeekStartSaturday(DateTime date) {
  final day = DateTime(date.year, date.month, date.day);
  return day.subtract(Duration(days: gardenWeekIndex(day)));
}

/// Normalizes raw counts to 0..1 fractions of the busiest entry.
/// All-zero input stays all-zero (never a fabricated shape); the
/// caller labels the chart as relative so percentages stay honest.
List<double> gardenRelativeFractions(List<num> values) {
  final maxValue = values.fold<double>(
    0,
    (best, v) => math.max(best, v.toDouble()),
  );
  if (maxValue <= 0) return List.filled(values.length, 0);
  return [for (final v in values) (v / maxValue).clamp(0.0, 1.0)];
}

/// Mood check-in history read from the Step 3 store: one
/// SharedPreferences key per local day, `garden_mood_YYYY-MM-DD`,
/// value = [GardenMood.name] (see features/today/mood_store.dart).
/// Only days the user actually checked in are counted.
class GardenMoodHistory {
  const GardenMoodHistory({required this.counts, required this.days});

  /// Check-ins per mood over the window; every mood key present.
  final Map<GardenMood, int> counts;

  /// Window length in days that was inspected.
  final int days;

  int get total => counts.values.fold(0, (sum, n) => sum + n);

  /// Fewer than three check-ins cannot honestly be called a
  /// distribution — the UI shows an insufficient-data state instead.
  bool get hasEnoughData => total >= 3;

  GardenMood? get dominant {
    if (total == 0) return null;
    return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
  }
}

/// Counts raw stored values (mood names or nulls) into a history.
/// Unknown values are ignored, never guessed.
GardenMoodHistory countGardenMoods(
  Iterable<String?> storedValues, {
  required int days,
}) {
  final counts = {for (final mood in GardenMood.values) mood: 0};
  for (final value in storedValues) {
    for (final mood in GardenMood.values) {
      if (mood.name == value) counts[mood] = counts[mood]! + 1;
    }
  }
  return GardenMoodHistory(counts: counts, days: days);
}

/// Reads the last [days] days (today included) of mood check-ins.
/// Any storage failure yields an empty history — the report then
/// shows its honest insufficient-data state instead of crashing.
Future<GardenMoodHistory> loadGardenMoodHistory({
  int days = 28,
  DateTime? now,
  SharedPreferences? prefs,
}) async {
  try {
    final store = prefs ?? await SharedPreferences.getInstance();
    final today = now ?? DateTime.now();
    final values = <String?>[
      for (var back = 0; back < days; back++)
        store.getString(_moodKey(today.subtract(Duration(days: back)))),
    ];
    return countGardenMoods(values, days: days);
  } catch (_) {
    return countGardenMoods(const [], days: days);
  }
}

String _moodKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return 'garden_mood_${date.year}-$month-$day';
}

/// ------------------------------------------------------------------
/// R3 v2 presentation kit (سلامت + من + onboarding + paywall + lock).
///
/// One hierarchy language for every rebuilt surface, built only on
/// the garden tokens/components: an eyebrow pill, one Leila display
/// title per screen, quiet section headers, skeleton loading that
/// matches the final layout, a staggered entrance that fully
/// collapses under reduce-motion / performance mode, and primary /
/// quiet actions of equal prominence (no dark-pattern sizing).
/// No live blur is introduced anywhere here — the per-screen budget
/// stays with the floating dock and sheets.
/// ------------------------------------------------------------------

/// Screen header: eyebrow pill + Leila hero title + warm subtitle.
/// [onDark] forces the cream/sage pairing for forced-dark surfaces
/// (paywall hero, lock). At most one of these per screen — it is
/// the screen's one hero (v3: Leila, never Kaghaz for a title).
class GardenV2Header extends StatelessWidget {
  const GardenV2Header({
    super.key,
    required this.eyebrow,
    required this.eyebrowIcon,
    required this.title,
    this.subtitle,
    this.onDark = false,
    this.trailing,
  });

  final String eyebrow;
  final GardenIconData eyebrowIcon;
  final String title;
  final String? subtitle;
  final bool onDark;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Semantics(
      header: true,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // v5 compact header: eyebrow text (no pill),
                // title once in light Pinar.
                Text(
                  eyebrow,
                  style: tokens
                      .captionStyle(
                        color: onDark ? tokens.sage200 : tokens.mutedText,
                      )
                      .copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: GardenSpace.s4),
                Text(
                  title,
                  style: tokens
                      .titleStyle(
                        color: onDark ? tokens.cream : tokens.onBackground,
                      )
                      .copyWith(
                        fontSize: 25,
                        fontWeight: FontWeight.w600,
                        height: 1.5,
                      ),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: GardenSpace.s4),
                  Text(
                    subtitle!,
                    style: tokens
                        .bodySmallStyle(
                          color: onDark ? tokens.sage200 : tokens.mutedText,
                        )
                        .copyWith(height: 1.75),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: GardenSpace.s12),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// Quiet section header: title, optional honest caption, optional
/// trailing action (≥48dp). v3 dedupe: this is a thin adapter over
/// the design-system `GardenSectionHeader` (garden_controls.dart),
/// adding only the leading icon disc the سلامت + من sections use.
/// Rhythm is the caller's job: [GardenSpace.sectionGap] above,
/// [GardenSpace.sectionHeaderGap] below.
class GardenSectionHeader extends StatelessWidget {
  const GardenSectionHeader({
    super.key,
    required this.title,
    this.caption,
    this.icon,
    this.iconColor,
    this.actionLabel,
    this.onAction,
    this.trailing,
  });

  final String title;
  final String? caption;
  final GardenIconData? icon;
  final Color? iconColor;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Optional end-aligned status widget (e.g. a state icon),
  /// kept in the same row so headers align across cards.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final header = ds_controls.GardenSectionHeader(
      title: title,
      subtitle: caption,
      actionLabel: actionLabel,
      onAction: onAction,
    );
    if (icon == null && trailing == null) return header;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (icon != null) ...[
          GardenIconDisc(
            icon: icon!,
            color: iconColor ?? tokens.primary,
            size: GardenSpace.s40,
          ),
          // 40 disc + 16 gap = the ListTile leading column, so
          // section titles align with row labels below them.
          const SizedBox(width: GardenSpace.s16),
        ],
        Expanded(child: header),
        if (trailing != null) ...[
          const SizedBox(width: GardenSpace.s12),
          SizedBox(
            width: GardenSpace.s40,
            height: GardenSpace.s40,
            child: Center(child: trailing),
          ),
        ],
      ],
    );
  }
}

/// Staggered entrance: fade + 12dp rise, [index] steps of
/// [GardenMotion.staggerStep] (capped by [GardenMotion.staggerCap]).
/// Reduce-motion and performance mode render the child instantly —
/// content is never gated behind an animation.
class GardenEntrance extends StatefulWidget {
  const GardenEntrance({super.key, required this.child, this.index = 0});

  final Widget child;
  final int index;

  @override
  State<GardenEntrance> createState() => _GardenEntranceState();
}

class _GardenEntranceState extends State<GardenEntrance> {
  bool _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _shown = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final effects = GardenEffects.of(context);
    if (!effects.animationsEnabled || effects.performanceModeActive) {
      return widget.child;
    }
    final delay = GardenMotion.staggerDelay(widget.index);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: _shown ? 1 : 0),
      duration: tokens.motionSlow + delay,
      curve: tokens.motionCurve,
      builder: (context, value, child) {
        // The delay is folded into the curve window: hold at 0 for
        // the stagger fraction, then ease in.
        final total = (tokens.motionSlow + delay).inMilliseconds;
        final start = total == 0 ? 0.0 : delay.inMilliseconds / total;
        final t = ((value - start) / (1 - start)).clamp(0.0, 1.0);
        return Opacity(
          opacity: t,
          child: Transform.translate(
            offset: Offset(0, 12 * (1 - t)),
            child: child,
          ),
        );
      },
      child: widget.child,
    );
  }
}

/// Layout-matching page skeleton: hero block, bento pair, then
/// [rows] tiles. v3 dedupe: composed from the design-system
/// skeleton pieces (garden_skeleton.dart) — sunken wells with a
/// slow opacity breath that collapses under reduce-motion /
/// performance mode. Announced once as loading, with this
/// surface's warmer label.
class GardenSkeleton extends ConsumerWidget {
  const GardenSkeleton({super.key, this.rows = 3, this.hero = true});

  final int rows;
  final bool hero;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    final tokens = context.garden;
    return Semantics(
      container: true,
      liveRegion: true,
      label: strings.lcPreparingGarden,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (hero) ...[
              ds_skeleton.GardenSkeleton(
                height: GardenSpace.s40 * 4,
                radius: tokens.radiusCard,
              ),
              const SizedBox(height: GardenSpace.sectionGap),
            ],
            const ds_skeleton.GardenSkeletonBentoPair(),
            for (var i = 0; i < rows; i++) ...[
              const SizedBox(height: GardenSpace.cardGap),
              const ds_skeleton.GardenSkeletonTile(),
            ],
          ],
        ),
      ),
    );
  }
}

/// Two bento tiles side by side; stacked at 200%-class text scales
/// so numbers never squeeze (the rule every page used to copy).
class GardenBentoRow extends StatelessWidget {
  const GardenBentoRow({super.key, required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textScale = MediaQuery.textScalerOf(context).scale(1);
    if (textScale > 1.6) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          first,
          SizedBox(height: tokens.cardGap),
          second,
        ],
      );
    }
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(child: first),
          SizedBox(width: tokens.cardGap),
          Expanded(child: second),
        ],
      ),
    );
  }
}

/// v6 gradient progress (macros, path steps, trial): teal→deep
/// fill on a quiet track via [GradientProgressBar]. [color] is
/// accepted for API compatibility; v6 progress has one gradient
/// so every bar on a screen reads as the same language.
class GardenProgressLine extends StatelessWidget {
  const GardenProgressLine({
    super.key,
    required this.fraction,
    required this.semanticLabel,
    this.color,
    this.height = 8,
  });

  /// 0..1, clamped.
  final double fraction;
  final String semanticLabel;
  final Color? color;
  final double height;

  @override
  Widget build(BuildContext context) {
    return GradientProgressBar(
      value: fraction,
      height: height,
      semanticLabel: semanticLabel,
    );
  }
}

/// Icon on a soft v6 ground disc — the one leading mark for
/// rows/tiles (borderless tileGround, glyph in the caller's
/// semantic colour).
class GardenIconDisc extends StatelessWidget {
  const GardenIconDisc({
    super.key,
    required this.icon,
    required this.color,
    this.size = 48,
  });

  final GardenIconData icon;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    final v6 = context.gardenV6;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: v6.tileGround,
        borderRadius: BorderRadius.circular(size * 0.38),
      ),
      child: SizedBox(
        width: size,
        height: size,
        child: GardenIcon(icon, color: color, size: size * 0.5),
      ),
    );
  }
}

/// Full-width primary action: the v6 [BlackPillButton] (60dp,
/// black pill / cream inversion in dark, one per screen region).
class GardenPrimaryAction extends StatelessWidget {
  const GardenPrimaryAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final GardenIconData? icon;

  @override
  Widget build(BuildContext context) {
    return BlackPillButton(label: label, icon: icon, onPressed: onPressed);
  }
}

/// Quiet action with the SAME height/prominence as the primary —
/// the respectful-exit law (paywall «فعلاً نه», onboarding skip).
class GardenQuietAction extends StatelessWidget {
  const GardenQuietAction({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.onDark = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final GardenIconData? icon;
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    return V6QuietPillButton(
      label: label,
      icon: icon,
      onMesh: onDark,
      onPressed: onPressed,
    );
  }
}

/// The floating primary action (v6): a black pill with a visible
/// label — the screen's one black action, instead of a stock FAB.
/// Callers add dock clearance via `gardenFabBottomPadding`.
class GardenProminentFab extends StatelessWidget {
  const GardenProminentFab({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final GardenIconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return BlackPillButton(
      label: label,
      icon: icon,
      expand: false,
      onPressed: onPressed,
    );
  }
}

/// Aligned leading mark for settings/profile rows: a 40dp disc in
/// a fixed column, so icon, label, value and chevron line up
/// across every row of a group.
class GardenRowLeading extends StatelessWidget {
  const GardenRowLeading({super.key, required this.icon, this.color});

  final GardenIconData icon;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return GardenIconDisc(
      icon: icon,
      color: color ?? tokens.successText,
      size: GardenSpace.s40,
    );
  }
}

/// Chrome bottom sheet (v3) for the سلامت + من sheets, which
/// carry their own title/scroll (DraggableScrollableSheet) and so
/// cannot use `showGardenSheet` without doubling both. This wraps
/// the sheet body in the chrome material — live blur (the second
/// of the two allowed per screen, dock + sheet), specular edge,
/// sheet radius, drag handle — and renders opaque under
/// performance mode / reduce-transparency automatically.
/// Content keeps its own page-margin padding; do not put
/// faintText directly on the chrome.
Future<T?> showGardenChromeSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool useSafeArea = false,
  bool liveBlur = true,
}) {
  final tokens = context.garden;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: useSafeArea,
    backgroundColor: Colors.transparent,
    barrierColor: tokens.scrim,
    showDragHandle: false,
    builder: (sheetContext) {
      final sheetTokens = sheetContext.garden;
      return GardenLiquidSurface(
        level: GardenMaterialLevel.chrome,
        liveBlur: liveBlur,
        blurSigma: sheetTokens.blurSheet,
        radius: BorderRadius.vertical(
          top: Radius.circular(sheetTokens.radiusSheet),
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: GardenSpace.s8),
                child: Center(
                  child: Container(
                    width: GardenSpace.s40,
                    height: GardenSpace.s4,
                    decoration: BoxDecoration(
                      color: sheetTokens.mutedText.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(
                        sheetTokens.radiusCapsule,
                      ),
                    ),
                  ),
                ),
              ),
              Flexible(child: builder(sheetContext)),
            ],
          ),
        ),
      );
    },
  );
}

/// Chrome dialog (v3) with custom content: materializes (scale +
/// fade, instant under reduce-motion), chrome glass with live
/// blur, sheet radius, page-margin inset, keyboard-aware and
/// scrollable at 200% text. Actions sit in one aligned wrap —
/// pass a ghost cancel first and the one prominent/danger action
/// last. A dialog opened over a sheet must pass
/// `liveBlur: false` to stay inside the two-blur budget.
Future<T?> showGardenChromeDialog<T>(
  BuildContext context, {
  required String title,
  required Widget child,
  List<Widget> actions = const [],
  bool liveBlur = true,
  bool barrierDismissible = true,
  AppStrings strings = const AppStrings(AppLanguage.fa),
}) {
  final tokens = context.garden;
  final animate = GardenEffects.of(context).animationsEnabled;
  return showGeneralDialog<T>(
    context: context,
    barrierColor: tokens.scrim,
    barrierDismissible: barrierDismissible,
    barrierLabel: strings.lcClose,
    transitionDuration: animate ? GardenMotion.materialize : Duration.zero,
    transitionBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: GardenMotion.enter,
        reverseCurve: GardenMotion.exit,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 0.96, end: 1).animate(curved),
          child: child,
        ),
      );
    },
    pageBuilder: (dialogContext, animation, secondary) {
      final dialogTokens = dialogContext.garden;
      return Center(
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            dialogTokens.pageMargin,
            GardenSpace.s24,
            dialogTokens.pageMargin,
            GardenSpace.s24 + MediaQuery.viewInsetsOf(dialogContext).bottom,
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: GardenLiquidSurface(
              level: GardenMaterialLevel.chrome,
              liveBlur: liveBlur,
              radius: BorderRadius.circular(dialogTokens.radiusSheet),
              padding: const EdgeInsets.all(GardenSpace.s20),
              child: Material(
                type: MaterialType.transparency,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Semantics(
                        header: true,
                        child: Text(title, style: dialogTokens.titleStyle()),
                      ),
                      const SizedBox(height: GardenSpace.s12),
                      DefaultTextStyle(
                        style: dialogTokens.bodyStyle(),
                        child: child,
                      ),
                      if (actions.isNotEmpty) ...[
                        const SizedBox(height: GardenSpace.s20),
                        Wrap(
                          alignment: WrapAlignment.end,
                          spacing: GardenSpace.s8,
                          runSpacing: GardenSpace.s8,
                          children: actions,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
