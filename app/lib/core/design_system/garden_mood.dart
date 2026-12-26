import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_locale.dart';
import '../l10n/strings_remnants.dart';
import '../theme/garden_tokens.dart';
import 'garden_internal.dart';
import 'garden_liquid_glass.dart';
import 'garden_pressable.dart';

/// Nature mood scale (DESIGN_SYSTEM.md 7-8, 10): custom vector line
/// icons instead of generic emoji — sun, leaf, cloud, rain, storm.
enum GardenMood { sun, leaf, cloud, rain, storm }

extension GardenMoodX on GardenMood {
  /// Persian reference label; display sites use [localizedLabel].
  String get label => localizedLabel(const AppStrings(AppLanguage.fa));

  /// Localized label shown under the glyph and announced to
  /// screen readers.
  String localizedLabel(AppStrings strings) => strings.rmMoodLabel(name);

  /// Filled disc colour when selected (DESIGN_SYSTEM.md 10). The
  /// glyph on the disc is always forest 950.
  Color discColor(GardenTokens tokens) => switch (this) {
    GardenMood.sun => tokens.amber,
    GardenMood.leaf => tokens.moss400,
    GardenMood.cloud => tokens.sage200,
    GardenMood.rain => tokens.river,
    GardenMood.storm => tokens.berry,
  };
}

/// Custom mood glyph: 24x24 geometry, 1.8px round-capped stroke,
/// single colour (DESIGN_SYSTEM.md 10). Geometry below is intrinsic
/// icon space, scaled to [size].
class GardenMoodIcon extends StatelessWidget {
  const GardenMoodIcon({
    super.key,
    required this.mood,
    this.size,
    this.color,
    this.semanticLabel,
  });

  final GardenMood mood;

  /// Glyph size; defaults to the extra-extra-large spacing step (24).
  final double? size;

  /// Stroke colour; defaults to the primary token (pine on light,
  /// moss on dark — the unselected treatment in the design).
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final glyphSize = size ?? tokens.spacingXxl;
    Widget glyph = CustomPaint(
      size: Size.square(glyphSize),
      painter: _MoodPainter(mood, color ?? tokens.primary),
    );
    if (semanticLabel != null) {
      glyph = Semantics(label: semanticLabel, child: glyph);
    } else {
      glyph = ExcludeSemantics(child: glyph);
    }
    return glyph;
  }
}

class _MoodPainter extends CustomPainter {
  const _MoodPainter(this.mood, this.color);

  final GardenMood mood;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / kGardenIconBox;
    canvas.scale(scale);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = kGardenIconStroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    switch (mood) {
      case GardenMood.sun:
        canvas.drawCircle(const Offset(12, 12), 4.2, paint);
        for (var i = 0; i < 8; i++) {
          final angle = i * math.pi / 4;
          final inner = Offset(
            12 + 6.8 * math.cos(angle),
            12 + 6.8 * math.sin(angle),
          );
          final outer = Offset(
            12 + 9.6 * math.cos(angle),
            12 + 9.6 * math.sin(angle),
          );
          canvas.drawLine(inner, outer, paint);
        }
      case GardenMood.leaf:
        final leaf = Path()
          ..moveTo(5, 19)
          ..cubicTo(5, 10, 10, 5, 19, 5)
          ..cubicTo(19, 14, 14, 19, 5, 19)
          ..close();
        canvas.drawPath(leaf, paint);
        canvas.drawLine(const Offset(5, 19), const Offset(16.5, 7.5), paint);
      case GardenMood.cloud:
        canvas.drawPath(_cloudPath(top: 5), paint);
      case GardenMood.rain:
        canvas.drawPath(_cloudPath(top: 3.5), paint);
        for (final x in [8.0, 12.0, 16.0]) {
          canvas.drawLine(Offset(x + 0.8, 17.5), Offset(x - 0.8, 20.8), paint);
        }
      case GardenMood.storm:
        canvas.drawPath(_cloudPath(top: 3.5), paint);
        final bolt = Path()
          ..moveTo(13.2, 14.5)
          ..lineTo(10.4, 18.6)
          ..lineTo(12.6, 18.6)
          ..lineTo(10.8, 22.2);
        canvas.drawPath(bolt, paint);
    }
  }

  /// Rounded cloud outline whose top sits at [top] in icon space.
  Path _cloudPath({required double top}) {
    final base = top + 11;
    return Path()
      ..moveTo(7, base)
      ..arcToPoint(
        Offset(7.6, top + 3.4),
        radius: const Radius.circular(4),
        clockwise: true,
      )
      ..arcToPoint(
        Offset(16.8, top + 4.6),
        radius: const Radius.circular(5.2),
        clockwise: true,
      )
      ..arcToPoint(
        Offset(17, base),
        radius: const Radius.circular(3.6),
        clockwise: true,
      )
      ..close();
  }

  @override
  bool shouldRepaint(_MoodPainter oldDelegate) =>
      oldDelegate.mood != mood || oldDelegate.color != color;
}

/// Five-mood check-in row. Each option is a >= 48dp target with a
/// Persian label; the selected mood sits on its filled nature disc
/// with a forest glyph (DESIGN_SYSTEM.md 10).
class GardenMoodCheckIn extends StatelessWidget {
  const GardenMoodCheckIn({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final GardenMood? selected;
  final ValueChanged<GardenMood> onSelected;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final duration = gardenMotion(context, tokens.motionBase);

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final mood in GardenMood.values)
          Expanded(
            child: GardenPressable(
              child: Semantics(
                container: true,
                button: true,
                selected: mood == selected,
                label: gardenStringsOf(context).rmMoodSemantic.replaceAll(
                  '{mood}',
                  mood.localizedLabel(gardenStringsOf(context)),
                ),
                onTap: () => onSelected(mood),
                child: ExcludeSemantics(
                  child: Material(
                    type: MaterialType.transparency,
                    child: InkWell(
                      onTap: () {
                        HapticFeedback.selectionClick();
                        onSelected(mood);
                      },
                      borderRadius: BorderRadius.circular(tokens.radiusCard),
                      splashColor: tokens.primary.withValues(alpha: 0.1),
                      highlightColor: Colors.transparent,
                      focusColor: tokens.primary.withValues(alpha: 0.14),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: tokens.spacingSm,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Success pop on selection, same spring
                            // as GardenSuccessMark; instant under
                            // reduce-motion / performance mode.
                            AnimatedScale(
                              scale: mood == selected ? 1.08 : 1,
                              duration: duration,
                              curve: GardenMotion.springPress,
                              child: GardenLiquidSurface(
                                // Selected: tinted prominent disc;
                                // unselected: neutral content glass.
                                level: mood == selected
                                    ? GardenMaterialLevel.prominent
                                    : GardenMaterialLevel.content,
                                tint: mood == selected
                                    ? mood.discColor(tokens)
                                    : null,
                                radius: BorderRadius.circular(
                                  tokens.radiusCapsule,
                                ),
                                shadowLevel: mood == selected ? 2 : 0,
                                specular: false,
                                child: SizedBox(
                                  width: kGardenMinTouchTarget,
                                  height: kGardenMinTouchTarget,
                                  child: Center(
                                    child: GardenMoodIcon(
                                      mood: mood,
                                      color: mood == selected
                                          ? tokens.forest950
                                          : tokens.primary,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(height: tokens.spacingSm),
                            Text(
                              mood.localizedLabel(gardenStringsOf(context)),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style:
                                  gardenBodyStyle(
                                    context,
                                    textTheme.bodySmall,
                                  ).copyWith(
                                    color: mood == selected
                                        ? tokens.onSurface
                                        : tokens.mutedText,
                                    fontWeight: mood == selected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                    height: 1.5,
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
      ],
    );
  }
}
