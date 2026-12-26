import 'package:flutter/material.dart';

import '../theme/garden_tokens.dart';
import 'garden_controls.dart';
import 'garden_glass.dart';
import 'garden_internal.dart';
import 'garden_liquid_glass.dart';

/// Breakout hero (DESIGN_SYSTEM.md 7): a nature image escapes above
/// the top edge of a deep forest card, its lower edge dissolving into
/// the card through a mask applied to the image itself (never a
/// separate gradient overlay). Reserved for detail headers and
/// onboarding — never dense list cards.
///
/// The card is always forest 800 with cream/sage text (10.87:1 and
/// 8.68:1) in both brightness modes, per the reference mapping.
class BreakoutHero extends StatelessWidget {
  const BreakoutHero({
    super.key,
    required this.image,
    required this.title,
    this.subtitle,
    this.tag,
    this.height,
    this.onTap,
    this.semanticLabel,
    this.decorativeTitle = false,
  });

  /// Hero artwork. Transparent-background renders break out best;
  /// opaque photos still get the bottom dissolve mask.
  final Widget image;
  final String title;
  final String? subtitle;

  /// Optional capsule tag shown above the title.
  final String? tag;

  /// Height of the image zone (the part above + overlapping the
  /// card). Defaults to five extra-extra-large spacing steps.
  final double? height;

  final VoidCallback? onTap;
  final String? semanticLabel;

  /// Render the title in the decorative Kaghaz face. v3 density
  /// guard: honoured only for a short title (<= 3 words); longer
  /// titles always render in Leila, whose forms stay legible at
  /// hero sizes. Kaghaz has no Persian digits; the token fallback
  /// chain covers them.
  final bool decorativeTitle;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final imageHeight = height ?? tokens.spacingXxxl * 5;
    // How far the image reaches down into the card before dissolving.
    final overlap = tokens.spacingXxxl * 2;
    final radius = BorderRadius.circular(tokens.radiusCard);

    final useDecorative =
        decorativeTitle && title.trim().split(RegExp(r'\s+')).length <= 3;
    final card = GardenLiquidSurface(
      // Deep forest card with specular rim (v3): prominent level
      // with a forest tint gives the gradient + edge treatment
      // while cream/sage text keeps its measured ratios.
      level: GardenMaterialLevel.prominent,
      tint: tokens.forest800,
      radius: radius,
      shadowLevel: 2,
      child: Padding(
        // Reserve the overlap zone so text never sits under the image.
        padding: EdgeInsets.fromLTRB(
          tokens.spacingXl,
          overlap + tokens.spacingLg,
          tokens.spacingXl,
          tokens.spacingXl,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (tag != null) ...[
              GardenPillTag(label: tag!, color: tokens.sage200, onDark: true),
              SizedBox(height: tokens.spacingMd),
            ],
            Text(
              title,
              style: useDecorative
                  ? tokens.decorativeWordStyle(color: tokens.cream)
                  : tokens.headlineStyle(color: tokens.cream),
            ),
            if (subtitle != null) ...[
              SizedBox(height: tokens.spacingSm),
              SizedBox(height: tokens.spacingLg),
              Text(
                subtitle!,
                style: gardenBodyStyle(
                  context,
                  textTheme.bodyMedium,
                ).copyWith(color: tokens.sage200, height: 1.7),
              ),
            ],
          ],
        ),
      ),
    );

    Widget hero = Stack(
      clipBehavior: Clip.none,
      children: [
        // The card starts below the breakout zone.
        Padding(
          padding: EdgeInsets.only(top: imageHeight - overlap),
          child: card,
        ),
        Positioned(
          top: 0,
          left: tokens.spacingLg,
          right: tokens.spacingLg,
          height: imageHeight,
          child: ShaderMask(
            // Dissolve the image's own lower edge into the card.
            shaderCallback: (bounds) => LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                tokens.cream,
                tokens.cream,
                tokens.cream.withValues(alpha: 0),
              ],
              stops: const [0, 0.72, 1],
            ).createShader(bounds),
            blendMode: BlendMode.dstIn,
            child: image,
          ),
        ),
      ],
    );

    if (onTap != null) {
      hero = Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          splashColor: tokens.sage200.withValues(alpha: 0.12),
          highlightColor: Colors.transparent,
          focusColor: tokens.sage200.withValues(alpha: 0.16),
          child: hero,
        ),
      );
    }

    return RepaintBoundary(
      child: Semantics(
        container: true,
        button: onTap != null,
        label:
            semanticLabel ?? [title, if (subtitle != null) subtitle].join('، '),
        onTap: onTap,
        child: ExcludeSemantics(child: hero),
      ),
    );
  }
}

/// Empty state: an empty terracotta pot waiting to be planted, an
/// invitation, and always a call to action (DESIGN_SYSTEM.md 7).
class GardenEmptyState extends StatelessWidget {
  const GardenEmptyState({
    super.key,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.illustration,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Custom illustration; defaults to the code-drawn empty pot.
  final Widget? illustration;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final illustrationSize = tokens.spacingXxxl * 3.5;

    return Padding(
      padding: EdgeInsets.all(tokens.spacingXl),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child:
                illustration ??
                CustomPaint(
                  size: Size.square(illustrationSize),
                  painter: _EmptyPotPainter(tokens),
                ),
          ),
          SizedBox(height: tokens.spacingLg),
          Text(
            title,
            textAlign: TextAlign.center,
            style: tokens.headlineStyle(),
          ),
          SizedBox(height: tokens.spacingSm),
          Text(
            message,
            textAlign: TextAlign.center,
            style: gardenBodyStyle(
              context,
              textTheme.bodyMedium,
            ).copyWith(color: tokens.mutedText, height: 1.8),
          ),
          if (actionLabel != null && onAction != null) ...[
            SizedBox(height: tokens.spacingXl),
            GardenButton(label: actionLabel!, onPressed: onAction),
          ],
        ],
      ),
    );
  }
}

/// Code-drawn empty pot: terracotta body, dark soil, a small wooden
/// marker and one hopeful dashed sprout outline. Geometry is
/// intrinsic illustration space (fractions of the paint box).
class _EmptyPotPainter extends CustomPainter {
  const _EmptyPotPainter(this.tokens);

  final GardenTokens tokens;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Soft ground shadow.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.92),
        width: w * 0.62,
        height: h * 0.07,
      ),
      Paint()..color = tokens.glassShadow,
    );

    // Dashed sprout outline rising from the soil (hope, not yet grown).
    final sprout = Paint()
      ..color = tokens.outline
      ..style = PaintingStyle.stroke
      ..strokeWidth = kGardenIconStroke
      ..strokeCap = StrokeCap.round;
    final stem = Path()
      ..moveTo(w * 0.5, h * 0.52)
      ..quadraticBezierTo(w * 0.5, h * 0.36, w * 0.5, h * 0.26);
    _drawDashed(canvas, stem, sprout);
    final leafLeft = Path()
      ..moveTo(w * 0.5, h * 0.34)
      ..quadraticBezierTo(w * 0.36, h * 0.34, w * 0.33, h * 0.2)
      ..quadraticBezierTo(w * 0.47, h * 0.2, w * 0.5, h * 0.34);
    _drawDashed(canvas, leafLeft, sprout);
    final leafRight = Path()
      ..moveTo(w * 0.5, h * 0.28)
      ..quadraticBezierTo(w * 0.64, h * 0.28, w * 0.67, h * 0.14)
      ..quadraticBezierTo(w * 0.53, h * 0.14, w * 0.5, h * 0.28);
    _drawDashed(canvas, leafRight, sprout);

    // Wooden plant marker.
    final marker = Paint()..color = tokens.terracottaFillStrong;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.63, h * 0.4, w * 0.035, h * 0.16),
        Radius.circular(w * 0.015),
      ),
      marker,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.585, h * 0.35, w * 0.13, h * 0.075),
        Radius.circular(w * 0.02),
      ),
      marker,
    );

    // Soil.
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.55),
        width: w * 0.56,
        height: h * 0.09,
      ),
      Paint()..color = tokens.forest950,
    );

    // Pot rim and tapered body.
    final pot = Paint()..color = tokens.terracotta;
    final rim = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.2, h * 0.52, w * 0.6, h * 0.1),
      Radius.circular(w * 0.03),
    );
    canvas.drawRRect(rim, pot);
    final body = Path()
      ..moveTo(w * 0.24, h * 0.62)
      ..lineTo(w * 0.76, h * 0.62)
      ..lineTo(w * 0.68, h * 0.9)
      ..quadraticBezierTo(w * 0.5, h * 0.94, w * 0.32, h * 0.9)
      ..close();
    canvas.drawPath(body, Paint()..color = tokens.terracottaFillStrong);
    // Rim highlight line.
    canvas.drawLine(
      Offset(w * 0.23, h * 0.555),
      Offset(w * 0.77, h * 0.555),
      Paint()
        ..color = tokens.cream.withValues(alpha: 0.45)
        ..strokeWidth = kGardenIconStroke
        ..strokeCap = StrokeCap.round,
    );
  }

  void _drawDashed(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 4.0;
      const gap = 3.5;
      while (distance < metric.length) {
        final end = (distance + dash).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_EmptyPotPainter oldDelegate) =>
      oldDelegate.tokens != tokens;
}
