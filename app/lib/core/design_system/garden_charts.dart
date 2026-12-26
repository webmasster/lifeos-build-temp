import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../l10n/app_locale.dart';
import '../l10n/strings_remnants.dart';
import '../theme/garden_tokens.dart';
import 'garden_internal.dart';

/// Circular progress with a Persian fraction (۳/۵) in the centre
/// (DESIGN_SYSTEM.md 7). The track uses the outline token, which
/// keeps >= 3:1 against both mist and forest backgrounds; the fill
/// animates softly and settles instantly under reduce motion.
class GardenProgressRing extends StatelessWidget {
  const GardenProgressRing({
    super.key,
    required this.completed,
    required this.total,
    this.label,
    this.size,
  }) : assert(total > 0, 'total must be positive');

  final int completed;
  final int total;

  /// Caption under the ring; also part of the semantic label.
  final String? label;

  /// Outer diameter; defaults to three extra-extra-large steps.
  final double? size;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final diameter = size ?? tokens.spacingXxxl * 3;
    final fraction = total == 0 ? 0.0 : (completed / total).clamp(0.0, 1.0);
    final strings = gardenStringsOf(context);
    final fractionText =
        '${strings.number(completed)}/${strings.number(total)}';

    return Semantics(
      container: true,
      label: [
        if (label != null) label,
        strings.rmCountOf
            .replaceAll('{done}', strings.number(completed))
            .replaceAll('{total}', strings.number(total)),
      ].join(strings.rmListJoiner),
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: diameter,
              height: diameter,
              child: TweenAnimationBuilder<double>(
                tween: Tween(end: fraction),
                duration: gardenMotion(context, tokens.motionSlow),
                curve: tokens.motionCurve,
                builder: (context, value, _) => CustomPaint(
                  painter: _RingPainter(
                    fraction: value,
                    // v3 sunken track well.
                    trackColor: tokens.surfaceSunken,
                    // Outline variant alone is too faint on mist, so
                    // the track ring is stroked with outline at low
                    // alpha over it; see painter.
                    trackStrokeColor: tokens.outline,
                    fillColor: tokens.primary,
                    // v2 gradient arc: moss growing into pine
                    // (amber tip when the day is complete).
                    fillGradient: [
                      tokens.moss400,
                      tokens.isDark ? tokens.moss400 : tokens.pine600,
                    ],
                    tipColor: fraction >= 1 ? tokens.amber : null,
                    strokeWidth: tokens.spacingSm,
                  ),
                  child: Center(
                    child: Text(
                      fractionText,
                      style: tokens.subtitleStyle().copyWith(
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                        fontFeatures: GardenType.tabular,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            if (label != null) ...[
              SizedBox(height: tokens.spacingSm),
              Text(
                label!,
                textAlign: TextAlign.center,
                style: gardenBodyStyle(
                  context,
                  textTheme.bodyMedium,
                ).copyWith(color: tokens.mutedText, height: 1.6),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.fraction,
    required this.trackColor,
    required this.trackStrokeColor,
    required this.fillColor,
    required this.strokeWidth,
    this.fillGradient,
    this.tipColor,
  });

  final double fraction;
  final Color trackColor;
  final Color trackStrokeColor;
  final Color fillColor;
  final double strokeWidth;
  final List<Color>? fillGradient;
  final Color? tipColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(strokeWidth / 2);
    // Track: soft filled ring plus a hairline outline so the empty
    // portion still reads at >= 3:1 on light backgrounds.
    canvas.drawArc(
      arcRect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );
    canvas.drawArc(
      arcRect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackStrokeColor.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    if (fraction > 0) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      if (fillGradient != null && fillGradient!.length >= 2) {
        paint.shader = SweepGradient(
          startAngle: -math.pi / 2,
          endAngle: math.pi * 3 / 2,
          colors: fillGradient!,
        ).createShader(arcRect);
      } else {
        paint.color = fillColor;
      }
      canvas.drawArc(
        arcRect,
        -math.pi / 2,
        math.pi * 2 * fraction,
        false,
        paint,
      );
      // Specular highlight along the filled arc's upper rim (v3).
      canvas.drawArc(
        arcRect.deflate(strokeWidth * 0.28),
        -math.pi / 2,
        math.pi * 2 * fraction,
        false,
        Paint()
          ..color = Colors.white.withValues(alpha: 0.35)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.2
          ..strokeCap = StrokeCap.round,
      );
      if (tipColor != null) {
        final angle = -math.pi / 2 + math.pi * 2 * fraction;
        final tip =
            arcRect.center +
            Offset(math.cos(angle), math.sin(angle)) * (arcRect.width / 2);
        canvas.drawCircle(
          tip,
          strokeWidth * 0.72,
          Paint()..color = tipColor!.withValues(alpha: 0.35),
        );
        canvas.drawCircle(tip, strokeWidth / 2, Paint()..color = tipColor!);
      }
    }
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.fraction != fraction ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.fillColor != fillColor ||
      oldDelegate.strokeWidth != strokeWidth ||
      oldDelegate.tipColor != tipColor;
}

/// Shared validation for the weekly charts: values are 0..1
/// fractions, labels are supplied Saturday-first by the caller
/// (Persian week), and the highlighted index is "today".
void _validateChart(
  List<double> values,
  List<String> labels,
  int? highlightedIndex,
) {
  assert(
    values.length == labels.length,
    'values and labels must have the same length',
  );
  assert(values.isNotEmpty, 'chart needs at least one value');
  assert(
    values.every((v) => v >= 0 && v <= 1),
    'chart values must be fractions between 0 and 1',
  );
  assert(
    highlightedIndex == null ||
        (highlightedIndex >= 0 && highlightedIndex < values.length),
    'highlightedIndex out of range',
  );
  // A seven-label chart is a week and must start on Saturday;
  // the caller supplies localized weekday labels Saturday-first,
  // so no single-language label can be asserted here.
}

String _chartSummary(
  AppStrings strings,
  String? semanticLabel,
  List<double> values,
  List<String> labels,
  int? highlightedIndex,
) {
  if (semanticLabel != null) return semanticLabel;
  final parts = [
    for (var i = 0; i < values.length; i++)
      '${labels[i]} ${gardenPercent(strings, values[i])}'
          '${i == highlightedIndex ? ' (${strings.today})' : ''}',
  ];
  return '${strings.rmChart}: ${parts.join(strings.rmListJoiner)}';
}

/// Capsule bar chart (DESIGN_SYSTEM.md 7). Today is amber with a
/// terracotta edge so it reads on light surfaces; other bars use the
/// text-safe moss variant on light (raw moss is 2.67:1 on mist and
/// banned there) and moss itself on dark.
class GardenCapsuleBarChart extends StatelessWidget {
  const GardenCapsuleBarChart({
    super.key,
    required this.values,
    required this.labels,
    this.highlightedIndex,
    this.semanticLabel,
    this.height,
  });

  /// Fractions between 0 and 1.
  final List<double> values;

  /// Saturday-first for weekly charts, e.g. شنبه … جمعه.
  final List<String> labels;
  final int? highlightedIndex;
  final String? semanticLabel;

  /// Bar-zone height; defaults to four extra-extra-large steps.
  final double? height;

  @override
  Widget build(BuildContext context) {
    _validateChart(values, labels, highlightedIndex);
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final barZone = height ?? tokens.spacingXxxl * 4;
    final duration = gardenMotion(context, tokens.motionSlow);
    final barColor = tokens.isDark ? tokens.moss400 : tokens.mossText;
    final strings = gardenStringsOf(context);

    return Semantics(
      container: true,
      label: _chartSummary(
        strings,
        semanticLabel,
        values,
        labels,
        highlightedIndex,
      ),
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: barZone,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var i = 0; i < values.length; i++)
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: tokens.spacingXs,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              gardenPercent(strings, values[i]),
                              maxLines: 1,
                              style:
                                  gardenBodyStyle(
                                    context,
                                    textTheme.bodySmall,
                                  ).copyWith(
                                    color: i == highlightedIndex
                                        ? tokens.terracottaText
                                        : tokens.mutedText,
                                    fontWeight: i == highlightedIndex
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    height: 1.4,
                                  ),
                            ),
                            SizedBox(height: tokens.spacingXs),
                            // Track capsule with the value capsule
                            // growing inside it. Expanded + fractional
                            // height so 200% text (taller percent
                            // labels) shrinks bars instead of
                            // overflowing the fixed bar zone.
                            Expanded(
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: [
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      // v3 sunken track well.
                                      color: tokens.surfaceSunken,
                                      borderRadius: BorderRadius.circular(
                                        tokens.radiusCapsule,
                                      ),
                                    ),
                                    child: SizedBox(
                                      width: tokens.spacingLg,
                                      height: double.infinity,
                                    ),
                                  ),
                                  SizedBox(
                                    width: tokens.spacingLg,
                                    height: double.infinity,
                                    child: AnimatedFractionallySizedBox(
                                      duration: duration,
                                      curve: tokens.motionCurve,
                                      alignment: Alignment.bottomCenter,
                                      heightFactor: values[i].clamp(0.04, 1.0),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          // v3 gradient capsule with a
                                          // specular rim.
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Color.lerp(
                                                i == highlightedIndex
                                                    ? tokens.amber
                                                    : barColor,
                                                Colors.white,
                                                0.18,
                                              )!,
                                              i == highlightedIndex
                                                  ? tokens.amber
                                                  : barColor,
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            tokens.radiusCapsule,
                                          ),
                                          // No hairline border.
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: gardenBodyStyle(context, textTheme.bodySmall)
                          .copyWith(
                            color: i == highlightedIndex
                                ? tokens.onSurface
                                : tokens.mutedText,
                            fontWeight: i == highlightedIndex
                                ? FontWeight.w700
                                : FontWeight.w500,
                            height: 1.5,
                          ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Soft area chart: a smoothed line with a translucent fill and an
/// amber marker on today (DESIGN_SYSTEM.md 7). Drawn with
/// [CustomPaint]; the reveal animation collapses under reduce motion.
class GardenSoftAreaChart extends StatelessWidget {
  const GardenSoftAreaChart({
    super.key,
    required this.values,
    required this.labels,
    this.highlightedIndex,
    this.semanticLabel,
    this.height,
  });

  /// Fractions between 0 and 1.
  final List<double> values;

  /// Saturday-first for weekly charts, e.g. شنبه … جمعه.
  final List<String> labels;
  final int? highlightedIndex;
  final String? semanticLabel;

  /// Plot height; defaults to three extra-extra-large steps plus a
  /// large step.
  final double? height;

  @override
  Widget build(BuildContext context) {
    _validateChart(values, labels, highlightedIndex);
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final plotHeight = height ?? tokens.spacingXxxl * 3 + tokens.spacingLg;

    return Semantics(
      container: true,
      label: _chartSummary(
        gardenStringsOf(context),
        semanticLabel,
        values,
        labels,
        highlightedIndex,
      ),
      child: ExcludeSemantics(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            RepaintBoundary(
              child: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0, end: 1),
                duration: gardenMotion(context, tokens.motionSlow),
                curve: tokens.motionCurve,
                builder: (context, reveal, _) => CustomPaint(
                  size: Size(double.infinity, plotHeight),
                  painter: _AreaPainter(
                    values: values,
                    highlightedIndex: highlightedIndex,
                    reveal: reveal,
                    lineColor: tokens.primary,
                    fillTop: tokens.primary.withValues(alpha: 0.28),
                    fillBottom: tokens.primary.withValues(alpha: 0.03),
                    markerColor: tokens.amber,
                    markerRingColor: tokens.surface,
                    gridColor: tokens.outlineVariant.withValues(alpha: 0.5),
                    // Intrinsic chart stroke (documented exception to
                    // token-only sizing).
                    strokeWidth: 2.5,
                    markerRadius: tokens.spacingSm,
                    topInset: tokens.spacingMd,
                    sideInset: tokens.spacingLg,
                  ),
                ),
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            Row(
              children: [
                for (var i = 0; i < labels.length; i++)
                  Expanded(
                    child: Text(
                      labels[i],
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: gardenBodyStyle(context, textTheme.bodySmall)
                          .copyWith(
                            color: i == highlightedIndex
                                ? tokens.onSurface
                                : tokens.mutedText,
                            fontWeight: i == highlightedIndex
                                ? FontWeight.w700
                                : FontWeight.w500,
                            height: 1.5,
                          ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AreaPainter extends CustomPainter {
  const _AreaPainter({
    required this.values,
    required this.highlightedIndex,
    required this.reveal,
    required this.lineColor,
    required this.fillTop,
    required this.fillBottom,
    required this.markerColor,
    required this.markerRingColor,
    required this.gridColor,
    required this.strokeWidth,
    required this.markerRadius,
    required this.topInset,
    required this.sideInset,
  });

  final List<double> values;
  final int? highlightedIndex;
  final double reveal;
  final Color lineColor;
  final Color fillTop;
  final Color fillBottom;
  final Color markerColor;
  final Color markerRingColor;
  final Color gridColor;
  final double strokeWidth;
  final double markerRadius;
  final double topInset;
  final double sideInset;

  List<Offset> _points(Size size) {
    final plotHeight = size.height - topInset;
    final stepX = values.length == 1
        ? 0.0
        : (size.width - sideInset * 2) / (values.length - 1);
    return [
      for (var i = 0; i < values.length; i++)
        Offset(
          // RTL: the first (Saturday) point sits at the right edge.
          size.width - sideInset - stepX * i,
          topInset + plotHeight * (1 - values[i].clamp(0.0, 1.0)),
        ),
    ];
  }

  Path _smoothPath(List<Offset> points) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (var i = 0; i < points.length - 1; i++) {
      final p0 = points[math.max(0, i - 1)];
      final p1 = points[i];
      final p2 = points[i + 1];
      final p3 = points[math.min(points.length - 1, i + 2)];
      // Catmull-Rom to cubic Bezier conversion.
      final c1 = Offset(
        p1.dx + (p2.dx - p0.dx) / 6,
        p1.dy + (p2.dy - p0.dy) / 6,
      );
      final c2 = Offset(
        p2.dx - (p3.dx - p1.dx) / 6,
        p2.dy - (p3.dy - p1.dy) / 6,
      );
      path.cubicTo(c1.dx, c1.dy, c2.dx, c2.dy, p2.dx, p2.dy);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // Faint baseline grid.
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1;
    for (final fraction in [0.0, 0.5, 1.0]) {
      final y = topInset + (size.height - topInset) * fraction;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final points = _points(size);
    final line = _smoothPath(points);

    canvas.save();
    // Reveal sweeps from the start edge (right in RTL).
    canvas.clipRect(
      Rect.fromLTRB(size.width * (1 - reveal), 0, size.width, size.height),
    );

    final fill = Path.from(line)
      ..lineTo(points.last.dx, size.height)
      ..lineTo(points.first.dx, size.height)
      ..close();
    canvas.drawPath(
      fill,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [fillTop, fillBottom],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      line,
      Paint()
        ..color = lineColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    canvas.restore();

    if (highlightedIndex != null && reveal >= 1) {
      final center = points[highlightedIndex!];
      canvas.drawCircle(
        center,
        markerRadius + strokeWidth,
        Paint()..color = markerRingColor,
      );
      canvas.drawCircle(center, markerRadius, Paint()..color = markerColor);
    }
  }

  @override
  bool shouldRepaint(_AreaPainter oldDelegate) =>
      oldDelegate.values != values ||
      oldDelegate.highlightedIndex != highlightedIndex ||
      oldDelegate.reveal != reveal ||
      oldDelegate.lineColor != lineColor;
}
