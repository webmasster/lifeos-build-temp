import 'package:flutter/material.dart';

/// Living Garden icon system v4 (owner verdict 2026-12-13: the
/// generic Material glyphs read low-quality and inconsistent),
/// refined in v6 «Iconly style» (owner references 2026-12-13).
///
/// One professionally drawn vector set for the whole app — no
/// raster icons, no icon font. Every glyph is geometry on a
/// 24x24 grid with a uniform 2.1 stroke (v6: bolder, rounder,
/// simpler silhouettes than v4's 1.9), round caps and joins,
/// optically balanced inside a ~20px live area, so icons stay
/// crisp at every size and DPI and share one visual weight next
/// to Persian text. Geometry is our own drawing throughout —
/// the references set the language (bold rounded outline, solid
/// filled pair, broken-circle face, notched-door home), never
/// copied paths.
///
/// Identity glyphs are garden-drawn: sunrise (امروز), calendar-
/// check (برنامه), sprout (باغ), heart-pulse (سلامت), person
/// (من), watering drop, flame streak, level/badge marks.
/// Outline and filled variants are designed as pairs; the dock
/// uses outline at rest and filled when selected.
///
/// Glyph geometry uses a tiny path DSL parsed once and cached:
/// `M x y` move, `L x y` line, `C x1 y1 x2 y2 x y` cubic,
/// `Q cx cy x y` quadratic, `Z` close, `O cx cy r` circle,
/// `E cx cy rx ry` ellipse, `R x y w h r` rounded rect,
/// `D cx cy r` filled dot. A glyph may also carry a fill
/// silhouette ([GardenIconData.fill]) plus clear-detail strokes
/// ([GardenIconData.clear]) knocked out of the fill, which is
/// how filled variants keep their inner detail (check inside a
/// filled circle, keyhole inside a filled lock, …).
class GardenIconData {
  const GardenIconData(
    this.stroke, {
    this.fill,
    this.clear,
    this.mirror = false,
    this.name = '',
  });

  /// Stroke geometry (the outline drawing).
  final String stroke;

  /// Optional filled silhouette drawn under [stroke].
  final String? fill;

  /// Detail strokes erased from [fill] (filled variants only).
  final String? clear;

  /// Flip horizontally under RTL (directional glyphs: arrows,
  /// chevrons, reply/undo/send, backspace, skip).
  final bool mirror;

  /// Debug/semantics name, never shown in UI.
  final String name;

  @override
  String toString() => 'GardenIconData($name)';
}

/// Renders a [GardenIconData] glyph as crisp vector geometry.
///
/// API-compatible with the subset of Material `Icon` this app
/// uses: size/color fall back to [IconTheme], then to the
/// ambient text style, exactly like `Icon` does. Directional
/// glyphs mirror under RTL. Sizes follow the strict scale
/// 16/20/24/28 ([tiny]/[small]/[medium]/[large]).
class GardenIcon extends StatelessWidget {
  const GardenIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.semanticLabel,
    this.textDirection,
    this.strokeWidth,
    this.drawProgress = 1,
  });

  /// Null renders an empty box of [size], like Material `Icon`.
  final GardenIconData? icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;
  final TextDirection? textDirection;

  /// Stroke override in grid units; defaults to [stroke]. Only
  /// for optical correction at very large sizes — the set's law
  /// is one uniform weight.
  final double? strokeWidth;

  /// 0..1 stroke-draw progress (v6 animated icons): the outline
  /// geometry is revealed along its path length, the fill fades
  /// in with it. 1 (default) is the finished glyph.
  final double drawProgress;

  /// Strict icon size scale (dp).
  static const double tiny = 16;
  static const double small = 20;
  static const double medium = 24;
  static const double large = 28;

  /// Uniform stroke weight in the 24-unit grid (v6 Iconly
  /// language: bolder and rounder than v4's 1.9).
  static const double stroke = 2.1;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final glyphSize = size ?? theme.size ?? medium;
    final glyphColor =
        color ?? theme.color ?? DefaultTextStyle.of(context).style.color;
    final direction =
        textDirection ?? Directionality.maybeOf(context) ?? TextDirection.ltr;
    final data = icon;
    if (data == null) return SizedBox.square(dimension: glyphSize);
    Widget glyph = CustomPaint(
      size: Size.square(glyphSize),
      painter: _GardenIconPainter(
        data,
        glyphColor ?? const Color(0xFF000000),
        mirror: data.mirror && direction == TextDirection.rtl,
        strokeWidth: strokeWidth ?? stroke,
        drawProgress: drawProgress.clamp(0.0, 1.0),
      ),
    );
    if (semanticLabel != null) {
      glyph = Semantics(label: semanticLabel, child: glyph);
    } else {
      glyph = ExcludeSemantics(child: glyph);
    }
    // Alignment law: the glyph NEVER stretches to a tight
    // parent box (v6 task-row pencil rendered 48dp instead of
    // 20 inside its 48 touch box). Centre at exact size; the
    // box may grow, the glyph does not.
    return Center(widthFactor: 1, heightFactor: 1, child: glyph);
  }
}

class _GardenIconPainter extends CustomPainter {
  const _GardenIconPainter(
    this.data,
    this.color, {
    required this.mirror,
    required this.strokeWidth,
    required this.drawProgress,
  });

  final GardenIconData data;
  final Color color;
  final bool mirror;
  final double strokeWidth;
  final double drawProgress;

  /// Reveals [path] along its length for stroke-draw animation.
  /// Closed subpaths (circles, rounded rects) draw from their
  /// start point, which reads as the outline being traced.
  Path _partial(Path path, double progress) {
    if (progress >= 1) return path;
    final out = Path();
    for (final metric in path.computeMetrics()) {
      out.addPath(metric.extractPath(0, metric.length * progress), Offset.zero);
    }
    return out;
  }

  static final Map<String, Path> _cache = {};

  static Path _path(String dsl) => _cache.putIfAbsent(dsl, () => _parse(dsl));

  static List<String> _tokenize(String dsl) => RegExp(
    r'[MLCQZODER]|-?\d*\.?\d+',
  ).allMatches(dsl).map((m) => m.group(0)!).toList();

  static Path _parse(String dsl) {
    final path = Path();
    final tokens = _tokenize(dsl);
    var i = 0;
    double next() => double.parse(tokens[i++]);
    while (i < tokens.length) {
      final cmd = tokens[i++];
      switch (cmd) {
        case 'M':
          path.moveTo(next(), next());
        case 'L':
          path.lineTo(next(), next());
        case 'C':
          path.cubicTo(next(), next(), next(), next(), next(), next());
        case 'Q':
          path.quadraticBezierTo(next(), next(), next(), next());
        case 'Z':
          path.close();
        case 'O':
          final cx = next(), cy = next(), r = next();
          path.addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
        case 'E':
          final cx = next(), cy = next(), rx = next(), ry = next();
          path.addOval(
            Rect.fromCenter(
              center: Offset(cx, cy),
              width: rx * 2,
              height: ry * 2,
            ),
          );
        case 'R':
          final x = next(), y = next(), w = next(), h = next(), r = next();
          path.addRRect(
            RRect.fromRectAndRadius(
              Rect.fromLTWH(x, y, w, h),
              Radius.circular(r),
            ),
          );
        case 'D':
          final cx = next(), cy = next(), r = next();
          // Dots are drawn filled even in stroke geometry; they
          // are emitted as their own subpath and filled by the
          // painter pass that handles them (see paint()).
          path.addOval(Rect.fromCircle(center: Offset(cx, cy), radius: r));
        default:
          throw FormatException('Unknown garden icon command: $cmd');
      }
    }
    return path;
  }

  /// Splits DSL into (stroke geometry, dot geometry) so dots can
  /// be filled while the rest is stroked.
  static (String, String) _splitDots(String dsl) {
    if (!dsl.contains('D')) return (dsl, '');
    final tokens = _tokenize(dsl);
    final stroke = StringBuffer();
    final dots = StringBuffer();
    var i = 0;
    while (i < tokens.length) {
      final cmd = tokens[i];
      final arity = switch (cmd) {
        'M' || 'L' || 'Q' => cmd == 'Q' ? 4 : 2,
        'C' => 6,
        'Z' => 0,
        'O' || 'D' => 3,
        'E' => 4,
        'R' => 5,
        _ => 0,
      };
      final chunk = tokens.sublist(i, i + 1 + arity).join(' ');
      if (cmd == 'D') {
        dots.write('$chunk ');
      } else {
        stroke.write('$chunk ');
      }
      i += 1 + arity;
    }
    return (stroke.toString().trim(), dots.toString().trim());
  }

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    canvas.save();
    if (mirror) {
      canvas.translate(size.width, 0);
      canvas.scale(-scale, scale);
    } else {
      canvas.scale(scale, scale);
    }
    final strokePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..isAntiAlias = true;
    // During a stroke-draw the silhouette fades in with the trace
    // instead of popping under a half-drawn outline.
    final fillPaint = Paint()
      ..color = drawProgress >= 1
          ? color
          : color.withValues(alpha: color.a * drawProgress)
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final fill = data.fill;
    final clear = data.clear;
    if (fill != null && clear != null) {
      // Knock the detail out of the silhouette.
      canvas.saveLayer(const Rect.fromLTWH(0, 0, 24, 24), Paint());
      canvas.drawPath(_path(fill), fillPaint);
      final clearPaint = Paint()
        ..blendMode = BlendMode.clear
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true;
      final (clearStroke, clearDots) = _splitDots(clear);
      if (clearStroke.isNotEmpty) {
        canvas.drawPath(_path(clearStroke), clearPaint);
      }
      if (clearDots.isNotEmpty) {
        canvas.drawPath(
          _path(clearDots),
          Paint()
            ..blendMode = BlendMode.clear
            ..style = PaintingStyle.fill
            ..isAntiAlias = true,
        );
      }
      canvas.restore();
    } else if (fill != null) {
      canvas.drawPath(_path(fill), fillPaint);
    }

    final (strokeDsl, dotDsl) = _splitDots(data.stroke);
    if (strokeDsl.isNotEmpty) {
      canvas.drawPath(_partial(_path(strokeDsl), drawProgress), strokePaint);
    }
    if (dotDsl.isNotEmpty && drawProgress > 0.5) {
      canvas.drawPath(_path(dotDsl), fillPaint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_GardenIconPainter old) =>
      old.data != data ||
      old.color != color ||
      old.mirror != mirror ||
      old.strokeWidth != strokeWidth ||
      old.drawProgress != drawProgress;
}

/// The garden icon set. Names keep the old Material identifiers
/// where a glyph replaces one, so call sites read the same; the
/// drawing is entirely ours. Identity glyphs (dock tabs,
/// watering, streak, level) are garden-drawn.
abstract final class GardenIcons {
  // ---- Identity: dock tabs (outline / filled pairs) ----

  /// امروز — sunrise over the garden horizon.
  static const sunrise = GardenIconData(
    'M6.5 17 C6.5 13.8 9 11.5 12 11.5 C15 11.5 17.5 13.8 17.5 17 '
    'M12 4.8 L12 7.3 M5.3 7.8 L7 9.5 M18.7 7.8 L17 9.5 '
    'M3.5 20.5 L20.5 20.5',
    name: 'sunrise',
  );
  static const sunriseFilled = GardenIconData(
    'M12 4.8 L12 7.3 M5.3 7.8 L7 9.5 M18.7 7.8 L17 9.5 '
    'M3.5 20.5 L20.5 20.5',
    fill: 'M6.5 17 C6.5 13.8 9 11.5 12 11.5 C15 11.5 17.5 13.8 17.5 17 Z',
    name: 'sunriseFilled',
  );

  /// برنامه — calendar with a done check (v6: rounder 3.5
  /// corners, simpler silhouette).
  static const plan = GardenIconData(
    'R4 5 16 15.5 3.5 M4 10.2 L20 10.2 M8.2 3.2 L8.2 6.8 '
    'M15.8 3.2 L15.8 6.8 M8.8 15.4 L11 17.6 L15.4 13.2',
    name: 'plan',
  );
  static const planFilled = GardenIconData(
    'M8.2 3.2 L8.2 6.8 M15.8 3.2 L15.8 6.8',
    fill: 'R4 5 16 15.5 3.5',
    clear: 'M4 10.2 L20 10.2 M8.8 15.4 L11 17.6 L15.4 13.2',
    name: 'planFilled',
  );

  /// باغ — two-leaf sprout on a ground line.
  static const sprout = GardenIconData(
    'M12 21 L12 11.5 '
    'M12 11.5 C12 7.8 9.6 5.2 5.6 5 C5.8 9 8.2 11.5 12 11.5 Z '
    'M12 9.8 C12 6.4 14.2 4.2 17.9 4 C17.8 7.7 15.6 9.8 12 9.8 Z '
    'M4.8 21 L19.2 21',
    name: 'sprout',
  );
  static const sproutFilled = GardenIconData(
    'M12 21 L12 11.5 M4.8 21 L19.2 21',
    fill:
        'M12 11.5 C12 7.8 9.6 5.2 5.6 5 C5.8 9 8.2 11.5 12 11.5 Z '
        'M12 9.8 C12 6.4 14.2 4.2 17.9 4 C17.8 7.7 15.6 9.8 12 9.8 Z',
    name: 'sproutFilled',
  );

  /// سلامت — heart with a pulse line.
  static const heartPulse = GardenIconData(
    'M12 20.3 C6.5 16.8 3.5 13.4 3.5 9.6 C3.5 6.7 5.7 4.5 8.4 4.5 '
    'C10 4.5 11.3 5.3 12 6.5 C12.7 5.3 14 4.5 15.6 4.5 '
    'C18.3 4.5 20.5 6.7 20.5 9.6 C20.5 13.4 17.5 16.8 12 20.3 Z '
    'M6.3 12 L9.3 12 L10.8 9.6 L12.9 14.2 L14.4 12 L17.7 12',
    name: 'heartPulse',
  );
  static const heartPulseFilled = GardenIconData(
    '',
    fill:
        'M12 20.3 C6.5 16.8 3.5 13.4 3.5 9.6 C3.5 6.7 5.7 4.5 8.4 4.5 '
        'C10 4.5 11.3 5.3 12 6.5 C12.7 5.3 14 4.5 15.6 4.5 '
        'C18.3 4.5 20.5 6.7 20.5 9.6 C20.5 13.4 17.5 16.8 12 20.3 Z',
    clear: 'M6.3 12 L9.3 12 L10.8 9.6 L12.9 14.2 L14.4 12 L17.7 12',
    name: 'heartPulseFilled',
  );

  /// من — person.
  static const personOutlined = GardenIconData(
    'O12 8 3.6 M5 20.5 C5.8 16.8 8.6 15 12 15 C15.4 15 18.2 16.8 19 20.5',
    name: 'personOutlined',
  );
  static const person = GardenIconData(
    '',
    fill:
        'O12 8 3.7 '
        'M4.8 21 C5.6 16.6 8.6 14.6 12 14.6 C15.4 14.6 18.4 16.6 19.2 21 Z',
    name: 'person',
  );

  // ---- Nature / identity marks ----

  static const ecoOutlined = GardenIconData(
    'M19.5 4.5 C12 4.8 6 8.5 5.2 15.5 C5 17.5 5.6 19 6.2 19.6 '
    'C12.5 19.8 18.8 15.5 19.5 4.5 Z '
    'M6.2 19.6 C9 14.5 13 9.8 18 6.2',
    name: 'ecoOutlined',
  );
  static const eco = GardenIconData(
    '',
    fill:
        'M19.5 4.5 C12 4.8 6 8.5 5.2 15.5 C5 17.5 5.6 19 6.2 19.6 '
        'C12.5 19.8 18.8 15.5 19.5 4.5 Z',
    clear: 'M6.2 19.6 C9 14.5 13 9.8 18 6.2',
    name: 'eco',
  );

  /// Watering drop.
  static const waterDropOutlined = GardenIconData(
    'M12 3.5 C12 3.5 6 10.2 6 14.8 C6 18.2 8.7 20.8 12 20.8 '
    'C15.3 20.8 18 18.2 18 14.8 C18 10.2 12 3.5 12 3.5 Z '
    'M9.3 14.8 C9.3 16.6 10.4 17.9 12 18.3',
    name: 'waterDropOutlined',
  );
  static const waterDrop = GardenIconData(
    '',
    fill:
        'M12 3.5 C12 3.5 6 10.2 6 14.8 C6 18.2 8.7 20.8 12 20.8 '
        'C15.3 20.8 18 18.2 18 14.8 C18 10.2 12 3.5 12 3.5 Z',
    clear: 'M9.3 14.8 C9.3 16.6 10.4 17.9 12 18.3',
    name: 'waterDrop',
  );

  /// Streak flame with inner flame.
  static const localFireDepartmentOutlined = GardenIconData(
    'M12 21 C8.2 21 5.5 18.2 5.5 14.8 C5.5 11.5 8 9.3 9.8 6.8 '
    'C10.6 5.7 11.3 4.5 11.7 3.2 C14.3 5.3 15.5 7.8 15.4 10.3 '
    'C16.3 9.6 17 8.7 17.4 7.6 C18.3 9.4 18.8 11.4 18.8 13.6 '
    'C18.8 17.8 15.8 21 12 21 Z '
    'M12 21 C10.2 21 8.8 19.6 8.8 17.8 C8.8 16 10.2 14.8 11.4 13.4 '
    'C12 12.7 12.4 12 12.6 11.2 C14 12.6 15 14.4 15 16.4 '
    'C15 19 13.7 21 12 21 Z',
    name: 'flame',
  );

  /// Tulip (habits/florist).
  static const localFloristOutlined = GardenIconData(
    'M7 4 C7 9 8.5 12 12 12 C15.5 12 17 9 17 4 '
    'C15 5.5 13.5 5.8 12 4.2 C10.5 5.8 9 5.5 7 4 Z '
    'M12 12 L12 21 '
    'M12 17.5 C9.5 17.5 7.8 16.2 7.2 14 C9.7 14 11.4 15.3 12 17.5 Z',
    name: 'tulip',
  );
  static const localFlorist = GardenIconData(
    'M12 12 L12 21',
    fill:
        'M7 4 C7 9 8.5 12 12 12 C15.5 12 17 9 17 4 '
        'C15 5.5 13.5 5.8 12 4.2 C10.5 5.8 9 5.5 7 4 Z '
        'M12 17.5 C9.5 17.5 7.8 16.2 7.2 14 C9.7 14 11.4 15.3 12 17.5 Z',
    name: 'tulipFilled',
  );

  static const wbSunnyOutlined = GardenIconData(
    'O12 12 4 '
    'M12 2.8 L12 5 M12 19 L12 21.2 M2.8 12 L5 12 M19 12 L21.2 12 '
    'M5.2 5.2 L6.8 6.8 M17.2 17.2 L18.8 18.8 '
    'M18.8 5.2 L17.2 6.8 M6.8 17.2 L5.2 18.8',
    name: 'sun',
  );
  static const wbSunny = GardenIconData(
    'M12 2.8 L12 5 M12 19 L12 21.2 M2.8 12 L5 12 M19 12 L21.2 12 '
    'M5.2 5.2 L6.8 6.8 M17.2 17.2 L18.8 18.8 '
    'M18.8 5.2 L17.2 6.8 M6.8 17.2 L5.2 18.8',
    fill: 'O12 12 4.2',
    name: 'sunFilled',
  );

  /// Moon (v6 direct model): one fat crescent, no inner detail.
  static const nightlightOutlined = GardenIconData(
    'M19.8 15.2 C17.6 18.2 13.9 19.8 10.4 18.9 '
    'C6.4 17.9 3.9 14.4 4.4 10.3 C4.8 6.8 7.4 4.1 10.9 3.4 '
    'C9.2 5.2 8.5 7.6 9 10 C9.6 13.2 12.2 15.4 15.4 15.8 '
    'C17 16 18.5 15.8 19.8 15.2 Z',
    name: 'moon',
  );
  static const moonFilled = GardenIconData(
    '',
    fill:
        'M19.8 15.2 C17.6 18.2 13.9 19.8 10.4 18.9 '
        'C6.4 17.9 3.9 14.4 4.4 10.3 C4.8 6.8 7.4 4.1 10.9 3.4 '
        'C9.2 5.2 8.5 7.6 9 10 C9.6 13.2 12.2 15.4 15.4 15.8 '
        'C17 16 18.5 15.8 19.8 15.2 Z',
    name: 'moonFilled',
  );
  static const moonOutlined = nightlightOutlined;
  static const darkModeOutlined = nightlightOutlined;
  static const darkModeFilled = moonFilled;
  static const bedtimeOutlined = GardenIconData(
    'M17.8 15.8 C15.6 17.9 12.6 19 9.7 18.4 C6.3 17.7 4 15 4.3 11.6 '
    'C4.5 8.5 6.6 6 9.7 5.3 C8.2 6.9 7.5 9 7.9 11.2 '
    'C8.3 14.1 10.6 16.1 13.5 16.5 C15.1 16.7 16.7 16.5 17.8 15.8 Z '
    'M18.8 3.2 L19.2 4.9 L20.9 5.3 L19.2 5.7 L18.8 7.4 '
    'L18.4 5.7 L16.7 5.3 L18.4 4.9 Z',
    name: 'bedtime',
  );

  static const wbTwilightOutlined = GardenIconData(
    'M6.5 16.5 C6.5 13.3 9 11 12 11 C15 11 17.5 13.3 17.5 16.5 '
    'M12 5.5 L12 8 M5.3 8.3 L7 10 M18.7 8.3 L17 10 '
    'M3.5 16.5 L20.5 16.5 M6.5 20.3 L17.5 20.3',
    name: 'twilight',
  );
  static const wbTwilight = wbTwilightOutlined;
  static const lightModeOutlined = wbSunnyOutlined;

  // ---- Theme-mode family (v8 redraw, owner shot 2026-12-14):
  // the v5 sun/moon-over-a-leaf blob read broken at segment
  // size. Now three plain Iconly-language glyphs on the shared
  // 24 grid / 2.1 stroke, optically matched: a clean sun with
  // eight rays, one fat crescent (no star), and a half-filled
  // contrast circle for «سیستم». Used only by the Settings
  // appearance control and its header.
  static const themeLightGarden = GardenIconData(
    'O12 12 4.8 '
    'M12 2.6 L12 5.6 M12 18.4 L12 21.4 '
    'M2.6 12 L5.6 12 M18.4 12 L21.4 12 '
    'M5.4 5.4 L7.5 7.5 M16.5 16.5 L18.6 18.6 '
    'M18.6 5.4 L16.5 7.5 M7.5 16.5 L5.4 18.6',
    name: 'themeLightGarden',
  );
  static const themeDarkGarden = GardenIconData(
    'M19.8 15.2 C17.6 18.2 13.9 19.8 10.4 18.9 '
    'C6.4 17.9 3.9 14.4 4.4 10.3 C4.8 6.8 7.4 4.1 10.9 3.4 '
    'C9.2 5.2 8.5 7.6 9 10 C9.6 13.2 12.2 15.4 15.4 15.8 '
    'C17 16 18.5 15.8 19.8 15.2 Z',
    name: 'themeDarkGarden',
  );

  /// System = monitor (Vercel Geist / Linear convention): the
  /// device decides. Replaces the half-filled circle, which
  /// read as a broken glyph at small sizes (owner, v9).
  static const themeSystemGarden = GardenIconData(
    'M6 4.5 L18 4.5 C19.4 4.5 20.5 5.6 20.5 7 '
    'L20.5 14 C20.5 15.4 19.4 16.5 18 16.5 '
    'L6 16.5 C4.6 16.5 3.5 15.4 3.5 14 '
    'L3.5 7 C3.5 5.6 4.6 4.5 6 4.5 Z '
    'M12 16.5 L12 19.6 M8.4 20.8 L15.6 20.8',
    name: 'themeSystemGarden',
  );

  static const favoriteOutlined = GardenIconData(
    'M12 20.3 C6.5 16.8 3.5 13.4 3.5 9.6 C3.5 6.7 5.7 4.5 8.4 4.5 '
    'C10 4.5 11.3 5.3 12 6.5 C12.7 5.3 14 4.5 15.6 4.5 '
    'C18.3 4.5 20.5 6.7 20.5 9.6 C20.5 13.4 17.5 16.8 12 20.3 Z',
    name: 'heart',
  );
  static const favorite = GardenIconData(
    '',
    fill:
        'M12 20.3 C6.5 16.8 3.5 13.4 3.5 9.6 C3.5 6.7 5.7 4.5 8.4 4.5 '
        'C10 4.5 11.3 5.3 12 6.5 C12.7 5.3 14 4.5 15.6 4.5 '
        'C18.3 4.5 20.5 6.7 20.5 9.6 C20.5 13.4 17.5 16.8 12 20.3 Z',
    name: 'heartFilled',
  );

  static const wavesOutlined = GardenIconData(
    'M3 8 C5.5 5.8 8 5.8 10.5 8 C13 10.2 15.5 10.2 18 8 '
    'C19.2 6.9 20.2 6.4 21 6.6 '
    'M3 12.8 C5.5 10.6 8 10.6 10.5 12.8 C13 15 15.5 15 18 12.8 '
    'C19.2 11.7 20.2 11.2 21 11.4 '
    'M3 17.6 C5.5 15.4 8 15.4 10.5 17.6 C13 19.8 15.5 19.8 18 17.6 '
    'C19.2 16.5 20.2 16 21 16.2',
    name: 'waves',
  );

  static const spaOutlined = GardenIconData(
    'M12 5 C14 8 14 11.5 12 14 C10 11.5 10 8 12 5 Z '
    'M5 9.5 C8 9.8 10.3 11.8 11 14.5 C8 14.8 5.7 13 5 9.5 Z '
    'M19 9.5 C16 9.8 13.7 11.8 13 14.5 C16 14.8 18.3 13 19 9.5 Z '
    'M4 17.5 C6.5 19.8 17.5 19.8 20 17.5',
    name: 'lotus',
  );

  static const parkOutlined = GardenIconData(
    'M12 3.5 C14.5 3.5 16.5 5.3 16.8 7.8 C18.6 8.4 19.8 10 19.8 12 '
    'C19.8 14.8 17.5 17 14.8 17 L9.2 17 C6.5 17 4.2 14.8 4.2 12 '
    'C4.2 10 5.4 8.4 7.2 7.8 C7.5 5.3 9.5 3.5 12 3.5 Z '
    'M12 17 L12 21 M9.5 21 L14.5 21',
    name: 'tree',
  );

  static const terrainOutlined = GardenIconData(
    'M3.5 19.5 L9.5 8.5 L13 14 L15.5 10.5 L20.5 19.5 Z '
    'M8.2 11 L9.5 12.3 L10.8 11',
    name: 'mountain',
  );
  static const terrain = GardenIconData(
    '',
    fill: 'M3.5 19.5 L9.5 8.5 L13 14 L15.5 10.5 L20.5 19.5 Z',
    clear: 'M8.2 11 L9.5 12.3 L10.8 11',
    name: 'mountainFilled',
  );

  static const airOutlined = GardenIconData(
    'M3.5 8.5 L14 8.5 C16.5 8.5 17.5 6.8 16.8 5.2 '
    'C16.2 3.9 14.5 3.8 13.6 5 '
    'M3.5 12.5 L18 12.5 C20.5 12.5 21.3 10.6 20.4 9.2 '
    'M3.5 16.5 L11 16.5 C13.2 16.5 14 18.2 13.2 19.5 '
    'C12.6 20.6 11 20.6 10.3 19.6',
    name: 'wind',
  );

  // ---- Common controls ----

  static const add = GardenIconData('M12 5 L12 19 M5 12 L19 12', name: 'add');
  static const addRounded = add;
  static const addOutlined = add;
  static const remove = GardenIconData('M5 12 L19 12', name: 'remove');
  static const removeOutlined = remove;
  static const close = GardenIconData('M6 6 L18 18 M18 6 L6 18', name: 'close');
  static const closeRounded = close;
  static const clear = close;
  static const check = GardenIconData(
    'M4.5 12.8 L9.5 17.8 L19.5 6.8',
    name: 'check',
  );
  static const checkRounded = check;
  static const search = GardenIconData(
    'O11 11 6.5 M16 16 L20.5 20.5',
    name: 'search',
  );
  static const searchOutlined = search;
  static const editOutlined = GardenIconData(
    'M16.8 4.2 C17.8 3.2 19.4 3.2 20.4 4.2 C21.4 5.2 21.4 6.8 20.4 7.8 '
    'L9.5 18.7 L4 20.5 L5.8 15 Z M14.5 6.5 L17.5 9.5',
    name: 'edit',
  );
  static const deleteOutlined = GardenIconData(
    'M4.5 6.5 L19.5 6.5 '
    'M9.5 6.5 L9.5 4.8 C9.5 4 10.1 3.5 10.9 3.5 L13.1 3.5 '
    'C13.9 3.5 14.5 4 14.5 4.8 L14.5 6.5 '
    'M6.5 6.5 L7.3 19 C7.4 20 8.2 20.8 9.2 20.8 L14.8 20.8 '
    'C15.8 20.8 16.6 20 16.7 19 L17.5 6.5 '
    'M10 10.5 L10.3 17 M14 10.5 L13.7 17',
    name: 'delete',
  );
  static const deleteOutline = deleteOutlined;

  /// برنامه‌ریزی با صدا — microphone: rounded capsule in a
  /// cradle arc on a stem. Outline/filled pair for the animated
  /// morph (idle outline, listening filled).
  static const micOutlined = GardenIconData(
    'R9 3 6 11 3 '
    'M5.5 10.8 C5.5 14.8 8.2 17.4 12 17.4 '
    'C15.8 17.4 18.5 14.8 18.5 10.8 '
    'M12 17.4 L12 20.4 M8.6 20.4 L15.4 20.4',
    name: 'mic',
  );
  static const micFilled = GardenIconData(
    'M5.5 10.8 C5.5 14.8 8.2 17.4 12 17.4 '
    'C15.8 17.4 18.5 14.8 18.5 10.8 '
    'M12 17.4 L12 20.4 M8.6 20.4 L15.4 20.4',
    fill: 'R9 3 6 11 3',
    name: 'micFilled',
  );
  static const shareOutlined = GardenIconData(
    'O6 12 2.6 O17.5 5.5 2.6 O17.5 18.5 2.6 '
    'M8.3 10.8 L15.2 6.8 M8.3 13.2 L15.2 17.2',
    name: 'share',
  );
  static const downloadOutlined = GardenIconData(
    'M12 4 L12 15.5 M7.5 11 L12 15.8 L16.5 11 '
    'M4.5 16.5 L4.5 19 C4.5 20 5.3 20.8 6.3 20.8 L17.7 20.8 '
    'C18.7 20.8 19.5 20 19.5 19 L19.5 16.5',
    name: 'download',
  );
  static const saveOutlined = GardenIconData(
    'M5.5 4 L16.5 4 L19.5 7 L19.5 19 C19.5 19.8 18.8 20.5 18 20.5 '
    'L6 20.5 C5.2 20.5 4.5 19.8 4.5 19 L4.5 5.5 '
    'C4.5 4.7 5 4 5.5 4 Z R8 4 8 6 1 R8 13.5 8 7 1',
    name: 'save',
  );
  static const backupOutlined = GardenIconData(
    'M7 18.5 C4.8 18.5 3.2 16.9 3.2 14.9 C3.2 13.1 4.5 11.6 6.3 11.3 '
    'C6.9 8.2 9.5 6 12.7 6 C16 6 18.6 8.4 19 11.6 '
    'C20.3 12.1 21.2 13.4 21.2 14.9 C21.2 16.9 19.6 18.5 17.4 18.5 Z '
    'M12 15.8 L12 11 M9.6 13.3 L12 10.8 L14.4 13.3',
    name: 'backup',
  );
  static const refresh = GardenIconData(
    'M20 12 C20 16.4 16.4 20 12 20 C7.6 20 4 16.4 4 12 '
    'C4 7.6 7.6 4 12 4 C14.6 4 16.9 5.2 18.4 7.2 '
    'M18.8 3.8 L18.6 7.6 L14.8 7.4',
    name: 'refresh',
  );
  static const refreshRounded = refresh;
  static const replayOutlined = GardenIconData(
    'M4 12 C4 16.4 7.6 20 12 20 C16.4 20 20 16.4 20 12 '
    'C20 7.6 16.4 4 12 4 C9.4 4 7.1 5.2 5.6 7.2 '
    'M5.2 3.8 L5.4 7.6 L9.2 7.4',
    name: 'replay',
  );
  static const restartAltOutlined = replayOutlined;
  static const loop = GardenIconData(
    'M4 10 C4 7.8 5.8 6 8 6 L17 6 M14.5 3.5 L17.2 6 L14.5 8.5 '
    'M20 14 C20 16.2 18.2 18 16 18 L7 18 '
    'M9.5 15.5 L6.8 18 L9.5 20.5',
    name: 'repeat',
  );
  static const repeatOutlined = loop;
  static const swapHorizOutlined = GardenIconData(
    'M4 8.5 L16.5 8.5 M13.5 5.5 L16.8 8.5 L13.5 11.5 '
    'M20 15.5 L7.5 15.5 M10.5 12.5 L7.2 15.5 L10.5 18.5',
    name: 'swap',
  );
  static const tuneOutlined = GardenIconData(
    'M5 7.5 L13.2 7.5 M17.8 7.5 L19 7.5 O15.5 7.5 2.3 '
    'M5 12 L6.2 12 M10.8 12 L19 12 O8.5 12 2.3 '
    'M5 16.5 L10.7 16.5 M15.3 16.5 L19 16.5 O13 16.5 2.3',
    name: 'sliders',
  );
  static const widgetsOutlined = GardenIconData(
    'R4 4 7 7 2 R13 4 7 7 2 R4 13 7 7 2 R13 13 7 7 2',
    name: 'grid',
  );
  static const fullscreenOutlined = GardenIconData(
    'M9 4 L4.8 4 C4.4 4 4 4.4 4 4.8 L4 9 '
    'M15 4 L19.2 4 C19.6 4 20 4.4 20 4.8 L20 9 '
    'M20 15 L20 19.2 C20 19.6 19.6 20 19.2 20 L15 20 '
    'M9 20 L4.8 20 C4.4 20 4 19.6 4 19.2 L4 15',
    name: 'fullscreen',
  );
  static const visibilityOutlined = GardenIconData(
    'M2.8 12 C5.3 7.8 8.5 5.5 12 5.5 C15.5 5.5 18.7 7.8 21.2 12 '
    'C18.7 16.2 15.5 18.5 12 18.5 C8.5 18.5 5.3 16.2 2.8 12 Z '
    'O12 12 3.2',
    name: 'eye',
  );
  static const visibilityOffOutlined = GardenIconData(
    'M4 4 L20 20 '
    'M9.9 6.2 C10.6 5.7 11.3 5.5 12 5.5 C15.5 5.5 18.7 7.8 21.2 12 '
    'C19.9 14.2 18.3 15.9 16.5 17 '
    'M6.6 8.6 C5.1 9.7 3.8 10.8 2.8 12 '
    'C5.3 16.2 8.5 18.5 12 18.5 C13.1 18.5 14.1 18.3 15.1 17.9 '
    'M9.6 9.9 C9.9 9.3 10.4 9 11 8.9',
    name: 'eyeOff',
  );
  static const link = GardenIconData(
    'M10 14.5 C8.5 16 6 16 4.5 14.5 C3 13 3 10.5 4.5 9 L8 5.5 '
    'C9.5 4 12 4 13.5 5.5 '
    'M14 9.5 C15.5 8 18 8 19.5 9.5 C21 11 21 13.5 19.5 15 L16 18.5 '
    'C14.5 20 12 20 10.5 18.5 M8.5 15.5 L15.5 8.5',
    name: 'link',
  );
  static const linkOff = GardenIconData(
    'M9.5 15 C8.2 15.9 6.2 15.8 4.9 14.5 C3.4 13 3.4 10.5 4.9 9 L7.5 6.4 '
    'M14.5 9 C15.8 8.1 17.8 8.2 19.1 9.5 C20.6 11 20.6 13.5 19.1 15 '
    'L16.5 17.6 M4 4 L20 20',
    name: 'linkOff',
  );
  static const codeOutlined = GardenIconData(
    'M8.5 7 L4 12 L8.5 17 M15.5 7 L20 12 L15.5 17 '
    'M13.5 4.5 L10.5 19.5',
    name: 'code',
  );
  static const textFieldsOutlined = GardenIconData(
    'M5 6 L19 6 M12 6 L12 19 M9.5 19 L14.5 19',
    name: 'textFields',
  );
  static const backspaceOutlined = GardenIconData(
    'M9.5 5.5 L19.8 5.5 C20.7 5.5 21.5 6.3 21.5 7.2 L21.5 16.8 '
    'C21.5 17.7 20.7 18.5 19.8 18.5 L9.5 18.5 L3.5 12 Z '
    'M12 9.8 L16.5 14.3 M16.5 9.8 L12 14.3',
    mirror: true,
    name: 'backspace',
  );
  static const send = GardenIconData(
    'M21 3.5 L10.8 13.7 M21 3.5 L14.5 20.5 L10.8 13.7 L3.8 10.2 Z',
    mirror: true,
    name: 'send',
  );

  // ---- Directional ----

  static const chevronLeft = GardenIconData(
    'M14.5 5.5 L8 12 L14.5 18.5',
    mirror: true,
    name: 'chevronLeft',
  );
  static const chevronLeftOutlined = chevronLeft;
  static const chevronRight = GardenIconData(
    'M9.5 5.5 L16 12 L9.5 18.5',
    mirror: true,
    name: 'chevronRight',
  );
  static const chevronRightRounded = chevronRight;
  static const expandLess = GardenIconData(
    'M5.5 14.5 L12 8 L18.5 14.5',
    name: 'chevronUp',
  );
  static const expandMore = GardenIconData(
    'M5.5 9.5 L12 16 L18.5 9.5',
    name: 'chevronDown',
  );
  static const arrowBackRounded = GardenIconData(
    'M20 12 L5.2 12 M11 5.5 L4.8 12 L11 18.5',
    mirror: true,
    name: 'arrowBack',
  );
  static const arrowForwardOutlined = GardenIconData(
    'M4 12 L18.8 12 M13 5.5 L19.2 12 L13 18.5',
    mirror: true,
    name: 'arrowForward',
  );

  /// خروج از حساب — door bracket + arrow leaving (Iconly
  /// language: 24 grid, round caps; mirrors under RTL so the
  /// arrow always points out of the row).
  static const logoutOutlined = GardenIconData(
    'M14.5 4.5 L7 4.5 C5.6 4.5 4.5 5.6 4.5 7 L4.5 17 '
    'C4.5 18.4 5.6 19.5 7 19.5 L14.5 19.5 '
    'M10.5 12 L20 12 M16.5 8 L20.2 12 L16.5 16',
    mirror: true,
    name: 'logoutOutlined',
  );
  static const replyRounded = GardenIconData(
    'M9.5 7.5 L4.5 12 L9.5 16.5 '
    'M4.8 12 L14 12 C17.5 12 19.5 14.2 19.8 18.5',
    mirror: true,
    name: 'reply',
  );
  static const undoRounded = GardenIconData(
    'M8.5 6.5 L4.5 10.5 L8.5 14.5 '
    'M5 10.5 L14 10.5 C17.5 10.5 19.5 13 19.8 17.5',
    mirror: true,
    name: 'undo',
  );
  static const skipNextOutlined = GardenIconData(
    'M6.5 6 L15 12 L6.5 18 Z M17.5 5.5 L17.5 18.5',
    mirror: true,
    name: 'skipNext',
  );
  static const playArrowOutlined = GardenIconData(
    'M8 5.5 L18.5 12 L8 18.5 Z',
    mirror: true,
    name: 'play',
  );
  static const playArrowRounded = GardenIconData(
    'M8 5.5 L18.5 12 L8 18.5 Z',
    fill: 'M8 5.5 L18.5 12 L8 18.5 Z',
    mirror: true,
    name: 'playFilled',
  );
  static const pauseOutlined = GardenIconData(
    'R7 5 3.4 14 1.6 R13.6 5 3.4 14 1.6',
    name: 'pause',
  );
  static const pauseRounded = GardenIconData(
    '',
    fill: 'R7 5 3.4 14 1.6 R13.6 5 3.4 14 1.6',
    name: 'pauseFilled',
  );

  // ---- Status / feedback ----

  static const checkCircleOutlined = GardenIconData(
    'O12 12 8.5 M8.2 12.4 L10.8 15 L16 9.2',
    name: 'checkCircle',
  );
  static const checkCircleOutline = checkCircleOutlined;
  static const checkCircle = GardenIconData(
    '',
    fill: 'O12 12 8.8',
    clear: 'M8.2 12.4 L10.8 15 L16 9.2',
    name: 'checkCircleFilled',
  );
  static const checkCircleRounded = checkCircle;
  static const addCircleOutlined = GardenIconData(
    'O12 12 8.5 M12 8.5 L12 15.5 M8.5 12 L15.5 12',
    name: 'addCircle',
  );
  static const addCircleOutline = addCircleOutlined;
  static const addCircleOutlineRounded = addCircleOutlined;
  static const removeCircleOutlined = GardenIconData(
    'O12 12 8.5 M8.5 12 L15.5 12',
    name: 'removeCircle',
  );
  static const removeCircleOutline = removeCircleOutlined;
  static const removeCircleOutlineRounded = removeCircleOutlined;
  static const circle = GardenIconData('O12 12 8.5', name: 'circle');
  static const radioButtonUnchecked = circle;
  static const doNotDisturbOutlined = GardenIconData(
    'O12 12 8.5 M6 6 L18 18',
    name: 'doNotDisturb',
  );
  static const errorOutlined = GardenIconData(
    'O12 12 8.5 M12 8 L12 13.5 D12 16.8 1.05',
    name: 'error',
  );
  static const errorOutline = errorOutlined;
  static const errorOutlineRounded = errorOutlined;
  static const errorRounded = GardenIconData(
    '',
    fill: 'O12 12 8.8',
    clear: 'M12 8 L12 13.5 D12 16.8 1.05',
    name: 'errorFilled',
  );
  static const warningAmberOutlined = GardenIconData(
    'M12 4.5 L21 19.5 L3 19.5 Z M12 10 L12 14.8 D12 17.3 1.05',
    name: 'warning',
  );
  static const warningRounded = GardenIconData(
    '',
    fill: 'M12 4.5 L21 19.5 L3 19.5 Z',
    clear: 'M12 10 L12 14.8 D12 17.3 1.05',
    name: 'warningFilled',
  );
  static const infoOutlined = GardenIconData(
    'O12 12 8.5 D12 8 1.05 M12 11.5 L12 16.5',
    name: 'info',
  );
  static const infoOutline = infoOutlined;
  static const infoOutlineRounded = infoOutlined;
  static const infoRounded = GardenIconData(
    '',
    fill: 'O12 12 8.8',
    clear: 'D12 8 1.05 M12 11.5 L12 16.5',
    name: 'infoFilled',
  );
  static const helpOutlined = GardenIconData(
    'O12 12 8.5 '
    'M9.8 9.3 C9.9 7.8 11 7 12.2 7 C13.6 7 14.7 8 14.7 9.3 '
    'C14.7 11.2 12.3 11.6 12.3 13.8 D12.3 16.8 1.05',
    name: 'help',
  );
  static const helpOutline = helpOutlined;
  static const starOutlined = GardenIconData(
    'M12 3.8 L14.6 9.2 L20.5 10 L16.2 14.1 L17.3 20 L12 17.1 '
    'L6.7 20 L7.8 14.1 L3.5 10 L9.4 9.2 Z',
    name: 'star',
  );
  static const boltOutlined = GardenIconData(
    'M13 2.8 L5.5 13.5 L11 13.5 L9.8 21.2 L18.5 10.5 L13 10.5 Z',
    name: 'bolt',
  );
  static const autoAwesomeOutlined = GardenIconData(
    'M10.5 5.5 C11 9.2 12.3 10.8 17.5 12.5 '
    'C12.3 14.2 11 15.8 10.5 19.5 C10 15.8 8.7 14.2 3.5 12.5 '
    'C8.7 10.8 10 9.2 10.5 5.5 Z '
    'M18.2 3 C18.5 4.6 19.1 5.2 20.7 5.5 C19.1 5.8 18.5 6.4 18.2 8 '
    'C17.9 6.4 17.3 5.8 15.7 5.5 C17.3 5.2 17.9 4.6 18.2 3 Z '
    'D5.3 5 0.9',
    name: 'sparkles',
  );
  static const autoAwesome = autoAwesomeOutlined;

  // ---- Time / calendar ----

  static const scheduleOutlined = GardenIconData(
    'O12 12 8.5 M12 7.5 L12 12 L15.5 14',
    name: 'clock',
  );
  static const scheduleRounded = scheduleOutlined;
  static const accessTime = scheduleOutlined;
  static const historyOutlined = GardenIconData(
    'M4.5 12 C4.5 7.8 7.8 4.5 12 4.5 C16.2 4.5 19.5 7.8 19.5 12 '
    'C19.5 16.2 16.2 19.5 12 19.5 C9.6 19.5 7.4 18.5 6 16.8 '
    'M3.8 8.8 L4.5 12.5 L8 11.5 M12 8.5 L12 12.5 L15 14.3',
    name: 'history',
  );
  static const history = historyOutlined;
  static const restoreOutlined = historyOutlined;
  static const timerOutlined = GardenIconData(
    'O12 13.5 7.5 M12 10 L12 13.5 L15 15.5 '
    'M9.5 3.5 L14.5 3.5 M12 3.5 L12 6',
    name: 'stopwatch',
  );
  static const timer = GardenIconData(
    'M9.5 3.5 L14.5 3.5 M12 3.5 L12 6',
    fill: 'O12 13.5 7.8',
    clear: 'M12 10 L12 13.5 L15 15.5',
    name: 'stopwatchFilled',
  );
  static const alarmOutlined = GardenIconData(
    'O12 13.5 7 M12 10 L12 13.5 L14.8 15.3 '
    'M6.5 3.8 C5 5 4 6.2 3.6 7.6 M17.5 3.8 C19 5 20 6.2 20.4 7.6 '
    'M7 19.5 L5.8 21.2 M17 19.5 L18.2 21.2',
    name: 'alarm',
  );
  static const alarmOnOutlined = GardenIconData(
    'O12 13.5 7 M9 13.8 L11.2 16 L15.2 11.5 '
    'M6.5 3.8 C5 5 4 6.2 3.6 7.6 M17.5 3.8 C19 5 20 6.2 20.4 7.6 '
    'M7 19.5 L5.8 21.2 M17 19.5 L18.2 21.2',
    name: 'alarmOn',
  );

  /// Calendar (v6 direct model): fat rounded body, two hangers,
  /// six day dots; filled pair knocks the header and dots out.
  static const calendarMonthOutlined = GardenIconData(
    'R4 5 16 15.5 3.5 M4 10.2 L20 10.2 M8.2 3.2 L8.2 6.8 '
    'M15.8 3.2 L15.8 6.8 '
    'D8.6 13.9 0.95 D12 13.9 0.95 D15.4 13.9 0.95 '
    'D8.6 17.2 0.95 D12 17.2 0.95 D15.4 17.2 0.95',
    name: 'calendar',
  );
  static const calendarMonthRounded = calendarMonthOutlined;
  static const calendarMonth = GardenIconData(
    'M8.2 3.2 L8.2 6.8 M15.8 3.2 L15.8 6.8',
    fill: 'R4 5 16 15.5 3.5',
    clear:
        'M4 10.2 L20 10.2 D8.6 13.9 0.95 D12 13.9 0.95 '
        'D15.4 13.9 0.95 D8.6 17.2 0.95 D12 17.2 0.95 D15.4 17.2 0.95',
    name: 'calendarFilled',
  );
  static const calendarFilled = calendarMonth;
  static const calendarViewWeekOutlined = GardenIconData(
    'R4 5 16 15.5 3.5 M4 10.2 L20 10.2 M8.2 3.2 L8.2 6.8 '
    'M15.8 3.2 L15.8 6.8 M9.3 10.2 L9.3 20.5 M14.7 10.2 L14.7 20.5',
    name: 'calendarWeek',
  );
  static const eventOutlined = calendarMonthOutlined;
  static const todayOutlined = GardenIconData(
    'R4 5 16 15.5 3.5 M4 10.2 L20 10.2 M8.2 3.2 L8.2 6.8 '
    'M15.8 3.2 L15.8 6.8 D12 15.4 1.7',
    name: 'today',
  );
  static const eventNoteOutlined = GardenIconData(
    'R5.5 3.5 13 17 2 M9 8.5 L15 8.5 M9 12 L15 12 M9 15.5 L12.5 15.5',
    name: 'note',
  );
  static const eventNote = GardenIconData(
    '',
    fill: 'R5.5 3.5 13 17 2',
    clear: 'M9 8.5 L15 8.5 M9 12 L15 12 M9 15.5 L12.5 15.5',
    name: 'noteFilled',
  );
  static const noteAddOutlined = GardenIconData(
    'M6.5 3.8 L13.5 3.8 L18 8.3 L18 20.2 C18 20.7 17.6 21 17.2 21 '
    'L6.5 21 C6 21 5.7 20.7 5.7 20.2 L5.7 4.6 '
    'C5.7 4.1 6 3.8 6.5 3.8 Z M13.5 3.8 L13.5 8.3 L18 8.3 '
    'M11.8 12.5 L11.8 17.5 M9.3 15 L14.3 15',
    name: 'noteAdd',
  );
  static const editNoteOutlined = eventNoteOutlined;

  /// Bell (v6 direct model): one round dome, soft flare, clapper
  /// arc; filled pair keeps clapper + crown dot as stroke.
  static const notificationsOutlined = GardenIconData(
    'M5.8 16.8 L18.2 16.8 C17.2 15.2 16.7 13.6 16.7 11 '
    'C16.7 7.7 14.7 5.2 12 5.2 C9.3 5.2 7.3 7.7 7.3 11 '
    'C7.3 13.6 6.8 15.2 5.8 16.8 Z '
    'M9.8 19.6 C10.4 20.8 13.6 20.8 14.2 19.6 D12 3.8 1',
    name: 'bell',
  );
  static const notificationsFilled = GardenIconData(
    'M9.8 19.6 C10.4 20.8 13.6 20.8 14.2 19.6 D12 3.8 1',
    fill:
        'M5.8 16.8 L18.2 16.8 C17.2 15.2 16.7 13.6 16.7 11 '
        'C16.7 7.7 14.7 5.2 12 5.2 C9.3 5.2 7.3 7.7 7.3 11 '
        'C7.3 13.6 6.8 15.2 5.8 16.8 Z',
    name: 'bellFilled',
  );
  static const bellOutlined = notificationsOutlined;
  static const bellFilled = notificationsFilled;
  static const notificationsOffOutlined = GardenIconData(
    'M5.8 16.8 L18.2 16.8 C17.2 15.2 16.7 13.6 16.7 11 '
    'C16.7 7.7 14.7 5.2 12 5.2 C9.3 5.2 7.3 7.7 7.3 11 '
    'C7.3 13.6 6.8 15.2 5.8 16.8 Z '
    'M9.8 19.6 C10.4 20.8 13.6 20.8 14.2 19.6 M4.5 4.5 L19.5 19.5',
    name: 'bellOff',
  );

  // ---- Security / settings ----

  static const lockOutlined = GardenIconData(
    'R5.5 10.5 13 10 2.5 '
    'M8.5 10.5 L8.5 7.8 C8.5 5.4 10.1 3.8 12 3.8 '
    'C13.9 3.8 15.5 5.4 15.5 7.8 L15.5 10.5 '
    'D12 14.8 1.4 M12 15.8 L12 17.8',
    name: 'lock',
  );
  static const lockOutline = lockOutlined;
  static const lock = GardenIconData(
    'M8.5 10.5 L8.5 7.8 C8.5 5.4 10.1 3.8 12 3.8 '
    'C13.9 3.8 15.5 5.4 15.5 7.8 L15.5 10.5',
    fill: 'R5.5 10.5 13 10 2.5',
    clear: 'D12 14.8 1.4 M12 15.8 L12 17.8',
    name: 'lockFilled',
  );
  static const lockOpenOutlined = GardenIconData(
    'R5.5 10.5 13 10 2.5 '
    'M8.5 10.5 L8.5 7.8 C8.5 5.4 10.1 3.8 12 3.8 '
    'C13.9 3.8 15.5 5.4 15.5 7.8 '
    'D12 14.8 1.4 M12 15.8 L12 17.8',
    name: 'lockOpen',
  );
  static const lockClockOutlined = GardenIconData(
    'R5.5 10.5 13 10 2.5 '
    'M8.5 10.5 L8.5 7.8 C8.5 5.4 10.1 3.8 12 3.8 '
    'C13.9 3.8 15.5 5.4 15.5 7.8 L15.5 10.5 '
    'M12 13.3 L12 15.8 L14.2 17',
    name: 'lockClock',
  );
  static const shieldOutlined = GardenIconData(
    'M12 3.5 L19 6 L19 11.5 C19 16.2 16 19.5 12 20.8 '
    'C8 19.5 5 16.2 5 11.5 L5 6 Z',
    name: 'shield',
  );
  static const shield = GardenIconData(
    '',
    fill:
        'M12 3.5 L19 6 L19 11.5 C19 16.2 16 19.5 12 20.8 '
        'C8 19.5 5 16.2 5 11.5 L5 6 Z',
    name: 'shieldFilled',
  );
  static const healthAndSafetyOutlined = GardenIconData(
    'M12 3.5 L19 6 L19 11.5 C19 16.2 16 19.5 12 20.8 '
    'C8 19.5 5 16.2 5 11.5 L5 6 Z '
    'M12 8.8 L12 15.2 M8.8 12 L15.2 12',
    name: 'shieldCross',
  );
  static const privacyTipOutlined = GardenIconData(
    'M12 3.5 L19 6 L19 11.5 C19 16.2 16 19.5 12 20.8 '
    'C8 19.5 5 16.2 5 11.5 L5 6 Z '
    'M9 11.8 L11.2 14 L15.2 9.8',
    name: 'shieldCheck',
  );
  static const fingerprint = GardenIconData(
    'M6.5 10.5 C6.5 7 9 4.8 12 4.8 C15 4.8 17.5 7 17.5 10.5 '
    'L17.5 14 C17.5 16.5 17 18.8 16 20.5 '
    'M9 10.8 C9 9 10.3 7.6 12 7.6 C13.7 7.6 15 9 15 10.8 '
    'L15 14.5 C15 17 14.6 19 13.8 20.8 '
    'M12 10.8 L12 15 C12 17.2 11.7 19.2 11 20.8 '
    'M6.8 14.5 C6.9 16.8 7.3 18.8 8 20.3',
    name: 'fingerprint',
  );
  static const settingsOutlined = GardenIconData(
    'M21.15 10.19 L21.15 13.81 L18.84 14.83 L19.88 17.31 '
    'L17.31 19.88 L14.83 18.84 L13.81 21.15 L10.19 21.15 '
    'L9.17 18.84 L6.69 19.88 L4.12 17.31 L5.16 14.83 '
    'L2.85 13.81 L2.85 10.19 L5.16 9.17 L4.12 6.69 '
    'L6.69 4.12 L9.17 5.16 L10.19 2.85 L13.81 2.85 '
    'L14.83 5.16 L17.31 4.12 L19.88 6.69 L18.84 9.17 Z O12 12 3',
    name: 'gear',
  );
  static const settingsRounded = settingsOutlined;
  static const settings = GardenIconData(
    '',
    fill:
        'M21.15 10.19 L21.15 13.81 L18.84 14.83 L19.88 17.31 '
        'L17.31 19.88 L14.83 18.84 L13.81 21.15 L10.19 21.15 '
        'L9.17 18.84 L6.69 19.88 L4.12 17.31 L5.16 14.83 '
        'L2.85 13.81 L2.85 10.19 L5.16 9.17 L4.12 6.69 '
        'L6.69 4.12 L9.17 5.16 L10.19 2.85 L13.81 2.85 '
        'L14.83 5.16 L17.31 4.12 L19.88 6.69 L18.84 9.17 Z',
    clear: 'D12 12 3',
    name: 'gearFilled',
  );
  static const paletteOutlined = GardenIconData(
    'M12 3.8 C7.4 3.8 3.8 7.4 3.8 12 C3.8 16.6 7.4 20.2 12 20.2 '
    'C13.4 20.2 14.2 19.2 14 17.9 C13.8 16.8 14.6 15.8 15.8 15.8 '
    'L17.5 15.8 C19.4 15.8 20.8 14.3 20.8 12.4 '
    'C20.8 7.6 16.9 3.8 12 3.8 Z '
    'D7.8 9.5 1.2 D12 7.3 1.2 D16.2 9.5 1.2 D8.3 14 1.2',
    name: 'palette',
  );
  static const devicesOutlined = GardenIconData(
    'R3 5 13 10 2 M7 19.5 L12 19.5 M9.5 15 L9.5 19.5 '
    'R16.8 8.5 4.2 11.5 1.6',
    name: 'devices',
  );
  static const batterySaverOutlined = GardenIconData(
    'R3.5 8 15 8.5 2.5 M21.3 11 L21.3 13.5 '
    'M8 15.5 C8 12 10 10 14 9.8 C14 13.5 12 15.5 8.8 15.7',
    name: 'batterySaver',
  );
  static const bugReportOutlined = GardenIconData(
    'E12 13.5 4.5 5.5 M8.5 9 C8.5 6.5 15.5 6.5 15.5 9 '
    'M7.8 11 L4.5 9 M7.5 14.5 L4 14.5 M8 18 L5 20 '
    'M16.2 11 L19.5 9 M16.5 14.5 L20 14.5 M16 18 L19 20 '
    'M9.5 6.5 L7.5 4 M14.5 6.5 L16.5 4 M12 8.5 L12 19',
    name: 'bug',
  );
  static const motionPhotosOffOutlined = GardenIconData(
    'O12 12 8.5 D12 12 1.6 M5 5 L19 19',
    name: 'motionOff',
  );
  static const accessibilityNewOutlined = GardenIconData(
    'O12 5 2 M4.5 10 C8 11 16 11 19.5 10 '
    'M12 9.8 L12 14 M12 14 L9.5 20.5 M12 14 L14.5 20.5',
    name: 'accessibility',
  );

  // ---- Body / health / food ----

  static const fitnessCenterOutlined = GardenIconData(
    'R5.2 6 2.6 12 1.3 R16.2 6 2.6 12 1.3 '
    'R2.8 8.8 2.4 6.4 1.2 R18.8 8.8 2.4 6.4 1.2 M7.8 12 L16.2 12',
    name: 'dumbbell',
  );
  static const fitnessCenter = GardenIconData(
    'M7.8 12 L16.2 12',
    fill:
        'R5.2 6 2.6 12 1.3 R16.2 6 2.6 12 1.3 '
        'R2.8 8.8 2.4 6.4 1.2 R18.8 8.8 2.4 6.4 1.2',
    name: 'dumbbellFilled',
  );
  static const directionsWalkOutlined = GardenIconData(
    'O13.5 4.5 1.9 M12.5 8 L10.5 12.5 L13.5 15 L14.5 20.5 '
    'M10.5 12.5 L7 15.5 L6.5 20 M12.5 8.5 L15.5 11 L18 10.5 '
    'M12 9.5 L9 12',
    name: 'walk',
  );
  static const selfImprovementOutlined = GardenIconData(
    'O12 6 2.4 M12 10.5 L12 14 '
    'M6.5 12.5 C8.5 14 15.5 14 17.5 12.5 '
    'M4.5 19.5 C7 17 10 16.8 12 18.8 C14 16.8 17 17 19.5 19.5 '
    'M7 20.8 L17 20.8',
    name: 'meditate',
  );
  static const monitorWeightOutlined = GardenIconData(
    'R5 4 14 16.5 3 R9 7 6 3.4 1.2 D9 15 0.9 D15 15 0.9',
    name: 'scale',
  );
  static const restaurantOutlined = GardenIconData(
    'M7 3.5 L7 8.5 M10 3.5 L10 8.5 '
    'M7 8.5 C7 10 8 10.8 8.5 10.8 C9 10.8 10 10 10 8.5 '
    'M8.5 10.8 L8.5 20.5 '
    'M17 3.8 C15.2 6.5 14.8 10 15.8 12.8 L15.8 20.5',
    name: 'restaurant',
  );
  static const restaurant = GardenIconData(
    'M7 3.5 L7 8.5 M10 3.5 L10 8.5 '
    'M7 8.5 C7 10 8 10.8 8.5 10.8 C9 10.8 10 10 10 8.5',
    fill:
        'R7.6 10.5 1.9 10.2 0.95 '
        'M17 3.8 C15.2 6.5 14.8 10 15.8 12.8 L15.8 20.7 '
        'C15.8 21.2 17.6 21.2 17.6 20.7 L17.6 12.8 '
        'C18.6 10 18.4 6.2 17 3.8 Z',
    name: 'restaurantFilled',
  );
  static const coffeeOutlined = GardenIconData(
    'M5 9.5 L17 9.5 L16.2 18 C16.1 19.4 15 20.5 13.6 20.5 '
    'L8.4 20.5 C7 20.5 5.9 19.4 5.8 18 Z '
    'M17 11 C19.2 10.8 20.5 12 20.5 13.6 '
    'C20.5 15.2 19.2 16.4 16.9 16.2 '
    'M9 3.5 C8.2 5 9.8 6 9 7.5 M13 3.5 C12.2 5 13.8 6 13 7.5',
    name: 'coffee',
  );
  static const freeBreakfastOutlined = coffeeOutlined;
  static const localDrinkOutlined = GardenIconData(
    'M6 4.5 L18 4.5 L16.8 19 C16.7 20 15.9 20.7 14.9 20.7 '
    'L9.1 20.7 C8.1 20.7 7.3 20 7.2 19 Z '
    'M13.5 4.5 L15.5 2.8 M6.6 10 L17.4 10',
    name: 'drink',
  );
  static const showerOutlined = GardenIconData(
    'M6 3.8 L6 8 C6 10 7.5 11 9.5 11 L15 11 '
    'M12.5 11 L18.5 11 L20 14.5 L11 14.5 Z '
    'M12.5 17.5 L12.5 19.5 M15.5 17.5 L15.5 20 M18.5 17.5 L18.5 19.5',
    name: 'shower',
  );
  static const callOutlined = GardenIconData(
    'M6.8 3.5 C5.2 3.5 4 4.8 4.2 6.4 '
    'C5 13.5 10.5 19 17.6 19.8 C19.2 20 20.5 18.8 20.5 17.2 '
    'L20.5 15.2 C20.5 14.6 20.1 14.1 19.5 14 L15.8 13.3 '
    'C15.2 13.2 14.7 13.5 14.4 14 L13.6 15.2 '
    'C11.2 13.8 9.2 11.8 7.8 9.4 L9 8.6 '
    'C9.5 8.3 9.8 7.8 9.7 7.2 L9 3.5 Z',
    name: 'phone',
  );

  // ---- Learning / coach / goals ----

  static const schoolOutlined = GardenIconData(
    'M12 5 L21.5 9.5 L12 14 L2.5 9.5 Z '
    'M6.5 11.5 L6.5 16.5 C6.5 18.5 17.5 18.5 17.5 16.5 L17.5 11.5 '
    'M21.5 9.5 L21.5 15 D21.5 17 1.1',
    name: 'gradCap',
  );
  static const school = GardenIconData(
    'M6.5 11.5 L6.5 16.5 C6.5 18.5 17.5 18.5 17.5 16.5 L17.5 11.5 '
    'M21.5 9.5 L21.5 15 D21.5 17 1.1',
    fill: 'M12 5 L21.5 9.5 L12 14 L2.5 9.5 Z',
    name: 'gradCapFilled',
  );
  static const menuBookOutlined = GardenIconData(
    'M12 6.5 C10 5 7 4.5 4.5 5.2 L4.5 19 C7 18.3 10 18.8 12 20.2 '
    'C14 18.8 17 18.3 19.5 19 L19.5 5.2 '
    'C17 4.5 14 5 12 6.5 Z M12 6.5 L12 20.2',
    name: 'book',
  );
  static const accountTreeOutlined = GardenIconData(
    'O12 5 2.4 M12 7.4 L12 10.5 M5.5 10.5 L18.5 10.5 '
    'M5.5 10.5 L5.5 13 M18.5 10.5 L18.5 13 M12 10.5 L12 13 '
    'O5.5 15.5 2.4 O12 15.5 2.4 O18.5 15.5 2.4',
    name: 'treeNodes',
  );
  static const psychologyOutlined = GardenIconData(
    'M12 4.8 C10.6 3.9 8.8 4.3 7.8 5.8 C5.9 6.2 4.8 8 5.3 9.9 '
    'C3.9 11.2 3.8 13.4 5 14.9 C4.6 16.9 6 18.7 8 18.9 '
    'C8.7 20.4 10.6 21 12 20 '
    'M12 4.8 C13.4 3.9 15.2 4.3 16.2 5.8 C18.1 6.2 19.2 8 18.7 9.9 '
    'C20.1 11.2 20.2 13.4 19 14.9 C19.4 16.9 18 18.7 16 18.9 '
    'C15.3 20.4 13.4 21 12 20 M12 4.8 L12 20 '
    'M8.3 9.3 C9.3 9.3 10 10 10 11 M15.7 9.3 C14.7 9.3 14 10 14 11 '
    'M8.6 15.3 C9.5 15.3 10.2 14.7 10.2 13.8 '
    'M15.4 15.3 C14.5 15.3 13.8 14.7 13.8 13.8',
    name: 'brain',
  );
  static const psychology = GardenIconData(
    '',
    fill:
        'M12 4.8 C10.6 3.9 8.8 4.3 7.8 5.8 C5.9 6.2 4.8 8 5.3 9.9 '
        'C3.9 11.2 3.8 13.4 5 14.9 C4.6 16.9 6 18.7 8 18.9 '
        'C8.7 20.4 10.6 21 12 20 Z '
        'M12 4.8 C13.4 3.9 15.2 4.3 16.2 5.8 C18.1 6.2 19.2 8 18.7 9.9 '
        'C20.1 11.2 20.2 13.4 19 14.9 C19.4 16.9 18 18.7 16 18.9 '
        'C15.3 20.4 13.4 21 12 20 Z',
    clear:
        'M12 4.8 L12 20 '
        'M8.3 9.3 C9.3 9.3 10 10 10 11 M15.7 9.3 C14.7 9.3 14 10 14 11 '
        'M8.6 15.3 C9.5 15.3 10.2 14.7 10.2 13.8 '
        'M15.4 15.3 C14.5 15.3 13.8 14.7 13.8 13.8',
    name: 'brainFilled',
  );
  static const lightbulbOutlined = GardenIconData(
    'M12 3.5 C8.8 3.5 6.2 6.1 6.2 9.3 '
    'C6.2 11.2 7.1 12.7 8.5 13.8 C9.3 14.5 9.8 15.3 9.9 16.2 '
    'L14.1 16.2 C14.2 15.3 14.7 14.5 15.5 13.8 '
    'C16.9 12.7 17.8 11.2 17.8 9.3 C17.8 6.1 15.2 3.5 12 3.5 Z '
    'M9.5 18.8 L14.5 18.8 M10.5 21.2 L13.5 21.2',
    name: 'bulb',
  );
  static const tipsAndUpdatesOutlined = GardenIconData(
    'M12 6 C9.3 6 7.2 8.1 7.2 10.8 '
    'C7.2 12.4 7.9 13.7 9.1 14.6 C9.8 15.2 10.2 15.8 10.3 16.5 '
    'L13.7 16.5 C13.8 15.8 14.2 15.2 14.9 14.6 '
    'C16.1 13.7 16.8 12.4 16.8 10.8 C16.8 8.1 14.7 6 12 6 Z '
    'M10 18.8 L14 18.8 M12 2.8 L12 4.2 M4.8 5.3 L5.8 6.3 '
    'M19.2 5.3 L18.2 6.3',
    name: 'tips',
  );
  static const quizOutlined = GardenIconData(
    'R6 4.5 12 16 2 R9.5 3 5 3.4 1.2 '
    'M10 10.3 C10.1 9 11 8.3 12.1 8.3 C13.3 8.3 14.2 9.1 14.2 10.2 '
    'C14.2 11.8 12.2 12.2 12.2 14 D12.2 16.8 1',
    name: 'quiz',
  );
  static const factCheckOutlined = GardenIconData(
    'R6 4.5 12 16 2 R9.5 3 5 3.4 1.2 '
    'M9.3 13.8 L11.3 15.8 L15 11.8',
    name: 'factCheck',
  );
  static const taskAltOutlined = GardenIconData(
    'R5.5 4.5 13 16 2.5 M9 12.8 L11.2 15 L15.5 9.8',
    name: 'taskDone',
  );
  static const ruleOutlined = GardenIconData(
    'M4.5 7 L6 8.5 L9 5.5 M12.5 7 L20 7 '
    'M4.5 12.5 L6 14 L9 11 M12.5 12.5 L20 12.5 '
    'M4.5 18 L6 19.5 L9 16.5 M12.5 18 L20 18',
    name: 'listCheck',
  );
  static const formatListNumberedOutlined = GardenIconData(
    'D5.5 7 0.9 M9.5 7 L20 7 D5.5 12 0.9 M9.5 12 L20 12 '
    'D5.5 17 0.9 M9.5 17 L20 17',
    name: 'listNumbered',
  );
  static const formatQuoteRounded = GardenIconData(
    '',
    fill:
        'M10.8 6.5 C7.8 8 6 10.6 6 14.2 L6 16.5 '
        'C6 17.8 7 18.8 8.3 18.8 C9.6 18.8 10.6 17.8 10.6 16.5 '
        'C10.6 15.2 9.6 14.2 8.3 14.2 C8.5 11.8 9.8 9.8 12 8.6 Z '
        'M17.8 6.5 C14.8 8 13 10.6 13 14.2 L13 16.5 '
        'C13 17.8 14 18.8 15.3 18.8 C16.6 18.8 17.6 17.8 17.6 16.5 '
        'C17.6 15.2 16.6 14.2 15.3 14.2 C15.5 11.8 16.8 9.8 19 8.6 Z',
    name: 'quote',
  );
  static const scienceOutlined = GardenIconData(
    'M10 3.5 L14 3.5 M11 3.5 L11 9 L6.2 17.8 '
    'C5.7 19.2 6.7 20.5 8.2 20.5 L15.8 20.5 '
    'C17.3 20.5 18.3 19.2 17.8 17.8 L13 9 L13 3.5 '
    'M8.3 14.5 L15.7 14.5 D11 17.3 0.9 D13.8 18.3 0.7',
    name: 'flask',
  );

  /// Trophy (v6 direct model): round cup, ear handles, trapezoid
  /// foot; filled pair knocks a shine slash out of the cup.
  static const emojiEventsOutlined = GardenIconData(
    'M6.8 4.2 L17.2 4.2 L17.2 9.2 C17.2 12.8 15 15.2 12 15.2 '
    'C9 15.2 6.8 12.8 6.8 9.2 Z '
    'M6.8 5.6 L4.9 5.6 C4.4 8.8 5.7 11 8 11.8 '
    'M17.2 5.6 L19.1 5.6 C19.6 8.8 18.3 11 16 11.8 '
    'M12 15.2 L12 18.2 M9.4 18.2 L14.6 18.2 L15.6 20.6 L8.4 20.6 Z',
    name: 'trophy',
  );
  static const emojiEventsFilled = GardenIconData(
    'M6.8 5.6 L4.9 5.6 C4.4 8.8 5.7 11 8 11.8 '
    'M17.2 5.6 L19.1 5.6 C19.6 8.8 18.3 11 16 11.8 '
    'M12 15.2 L12 18.2',
    fill:
        'M6.8 4.2 L17.2 4.2 L17.2 9.2 C17.2 12.8 15 15.2 12 15.2 '
        'C9 15.2 6.8 12.8 6.8 9.2 Z '
        'M9.4 18.2 L14.6 18.2 L15.6 20.6 L8.4 20.6 Z',
    clear: 'M10.2 7.2 C10.2 9.2 10.8 10.8 12 11.8',
    name: 'trophyFilled',
  );
  static const trophyOutlined = emojiEventsOutlined;
  static const trophyFilled = emojiEventsFilled;
  static const flagOutlined = GardenIconData(
    'M6 21 L6 4 C9 2.8 12 5 15 5.2 C16.5 5.3 17.8 4.8 19 4 '
    'L19 12.5 C17.8 13.3 16.5 13.8 15 13.7 C12 13.5 9 11.3 6 12.5',
    name: 'flag',
  );
  static const flagRounded = GardenIconData(
    'M6 21 L6 4',
    fill:
        'M6 4 C9 2.8 12 5 15 5.2 C16.5 5.3 17.8 4.8 19 4 '
        'L19 12.5 C17.8 13.3 16.5 13.8 15 13.7 '
        'C12 13.5 9 11.3 6 12.5 Z',
    name: 'flagFilled',
  );
  static const routeOutlined = GardenIconData(
    'O6.2 18.8 2.4 M6.2 16.4 C6.2 11.5 17.8 13.5 17.8 8.6 '
    'O17.8 6 2.4',
    name: 'route',
  );
  static const pinOutlined = GardenIconData(
    'M12 21 C12 21 5.5 15.8 5.5 10.3 C5.5 6.8 8.4 4 12 4 '
    'C15.6 4 18.5 6.8 18.5 10.3 C18.5 15.8 12 21 12 21 Z O12 10.3 2.6',
    name: 'pin',
  );
  static const barChartOutlined = GardenIconData(
    'M4.5 4 L4.5 19.5 L20 19.5 '
    'R7.2 11 2.6 5.5 1.2 R11.2 7.5 2.6 9 1.2 R15.2 13 2.6 3.5 1.2',
    name: 'barChart',
  );
  static const pieChartOutline = GardenIconData(
    'M20.5 12.5 C20.5 17.2 16.7 21 12 21 C7.3 21 3.5 17.2 3.5 12.5 '
    'C3.5 7.8 7.3 4 12 4 L12 12.5 Z '
    'M15.5 3.8 C18.3 4.9 20.2 7.2 20.7 9.8 L15.5 9.8 Z',
    name: 'pieChart',
  );
  static const insightsOutlined = GardenIconData(
    'M4.5 16.5 L9 11.5 L12.5 14 L19 6.5 '
    'M15.5 6.3 L19.2 6.3 L19.2 10',
    name: 'trending',
  );
  static const trendingUpOutlined = insightsOutlined;
  static const speedOutlined = GardenIconData(
    'M4 17 C4 10.5 7.6 6 12 6 C16.4 6 20 10.5 20 17 '
    'M12 17 L16 10.5 D12 17 1.3 '
    'M6.5 13.5 L8 14.3 M12 8.8 L12 10.5 M17.5 13.5 L16 14.3 '
    'M4 20.3 L20 20.3',
    name: 'gauge',
  );
  static const languageOutlined = GardenIconData(
    'O12 12 8.5 E12 12 3.8 8.5 M3.8 9.5 L20.2 9.5 M3.8 14.5 L20.2 14.5',
    name: 'globe',
  );
  static const translateOutlined = languageOutlined;
  static const musicNoteOutlined = GardenIconData(
    'M9.5 18.5 L9.5 6 L19 4 L19 15.5 M9.5 9.5 L19 7.5',
    fill: 'E7 18.5 2.6 2 E16.5 15.5 2.6 2',
    name: 'music',
  );
  static const folderOutlined = GardenIconData(
    'M3.5 7 C3.5 5.9 4.4 5 5.5 5 L9.5 5 L11.5 7.5 L18.5 7.5 '
    'C19.6 7.5 20.5 8.4 20.5 9.5 L20.5 17.5 '
    'C20.5 18.6 19.6 19.5 18.5 19.5 L5.5 19.5 '
    'C4.4 19.5 3.5 18.6 3.5 17.5 Z',
    name: 'folder',
  );
  static const businessCenterOutlined = GardenIconData(
    'R3.5 8 17 12 2.5 '
    'M9 8 L9 6.2 C9 5 10 4.2 11.2 4.2 L12.8 4.2 '
    'C14 4.2 15 5 15 6.2 L15 8 M3.5 13 L20.5 13 R10.6 11.8 2.8 2.6 0.8',
    name: 'briefcase',
  );
  static const savingsOutlined = GardenIconData(
    'M5 13 C5 9.5 8.5 7 12.8 7 C16.5 7 19.5 9.3 19.8 12.5 '
    'M8.5 8 C7.8 6.5 8.2 5 9.5 4.2 C10.3 5.5 10.4 6.8 10 8 '
    'O18.8 13.5 1.9 M8.5 17.5 L8.5 20 M15.5 17.5 L15.5 20 '
    'M11 7.2 L14.5 7.2 D9.5 11.5 0.9 '
    'M5 12 C3.8 11.5 3.5 10 4.3 9',
    name: 'piggy',
  );
  static const localOfferOutlined = GardenIconData(
    'M12.8 3.8 L20.2 11.2 C20.7 11.7 20.7 12.5 20.2 13 '
    'L13 20.2 C12.5 20.7 11.7 20.7 11.2 20.2 L3.8 12.8 L3.8 3.8 Z '
    'D8 8 1.3',
    name: 'tag',
  );
  static const opacityOutlined = waterDropOutlined;

  // ---- Aliases (old Material variant names -> one drawing) ----

  static const personOutline = personOutlined;
  static const personOutlineRounded = personOutlined;
  static const personRounded = person;
  static const favoriteOutlineRounded = favoriteOutlined;
  static const favoriteRounded = favorite;
  static const waterDropRounded = waterDrop;
  static const wavesRounded = wavesOutlined;
  static const localFloristRounded = localFlorist;
  static const deleteOutlineRounded = deleteOutlined;
  static const wbSunnyRounded = wbSunny;
  static const favoriteOutline = favoriteOutlined;
  static const today = todayOutlined;
  static const playArrow = playArrowRounded;
  static const localFireDepartmentRounded = localFireDepartmentOutlined;

  /// Home (v6 direct model): one rounded blob roof, arched door
  /// notch — outline and filled share the exact silhouette, so
  /// the dock morph reads as the same house filling in.
  static const homeOutlined = GardenIconData(
    'M4.8 10.8 C4.8 9.6 5.4 8.6 6.4 7.9 L10.6 5.2 '
    'C11.4 4.7 12.6 4.7 13.4 5.2 L17.6 7.9 '
    'C18.6 8.6 19.2 9.6 19.2 10.8 L19.2 17.8 '
    'C19.2 19.2 18.2 20.2 16.9 20.2 L15.4 20.2 '
    'C14.4 20.2 13.8 19.6 13.8 18.7 L13.8 15.8 '
    'C13.8 14.5 10.2 14.5 10.2 15.8 L10.2 18.7 '
    'C10.2 19.6 9.6 20.2 8.6 20.2 L7.1 20.2 '
    'C5.8 20.2 4.8 19.2 4.8 17.8 Z',
    name: 'home',
  );
  static const homeFilled = GardenIconData(
    '',
    fill:
        'M4.8 10.8 C4.8 9.6 5.4 8.6 6.4 7.9 L10.6 5.2 '
        'C11.4 4.7 12.6 4.7 13.4 5.2 L17.6 7.9 '
        'C18.6 8.6 19.2 9.6 19.2 10.8 L19.2 17.8 '
        'C19.2 19.2 18.2 20.2 16.9 20.2 L13.8 20.2 L13.8 15.8 '
        'C13.8 14.5 10.2 14.5 10.2 15.8 L10.2 20.2 L7.1 20.2 '
        'C5.8 20.2 4.8 19.2 4.8 17.8 Z',
    name: 'homeFilled',
  );
  static const home = homeFilled;
  static const showChartRounded = insightsOutlined;

  // ---- v6 health / mood / chat family (direct models) ----

  /// Chat bubble: fat circle, small tail at the lower start.
  static const chatOutlined = GardenIconData(
    'M20 11.3 C20 15.4 16.4 18.4 12 18.4 '
    'C10.9 18.4 9.8 18.2 8.8 17.8 L5.2 19.6 '
    'C4.7 19.9 4.1 19.4 4.3 18.8 L5.1 15.8 '
    'C4.4 14.5 4 13 4 11.3 C4 7.2 7.6 4.2 12 4.2 '
    'C16.4 4.2 20 7.2 20 11.3 Z',
    name: 'chat',
  );
  static const chatFilled = GardenIconData(
    '',
    fill:
        'M20 11.3 C20 15.4 16.4 18.4 12 18.4 '
        'C10.9 18.4 9.8 18.2 8.8 17.8 L5.2 19.6 '
        'C4.7 19.9 4.1 19.4 4.3 18.8 L5.1 15.8 '
        'C4.4 14.5 4 13 4 11.3 C4 7.2 7.6 4.2 12 4.2 '
        'C16.4 4.2 20 7.2 20 11.3 Z',
    name: 'chatFilled',
  );

  /// Bed: rounded headboard, pillow bumps, mattress bar, stub
  /// legs. Filled pair knocks the pillow line out.
  static const bedOutlined = GardenIconData(
    'M3.8 17.8 L3.8 9.8 C3.8 8.7 4.6 7.9 5.7 7.9 L14.8 7.9 '
    'C15.9 7.9 16.7 8.7 16.7 9.8 L16.7 13.2 '
    'M3.8 13.2 L17.9 13.2 C19.2 13.2 20.2 14.2 20.2 15.5 '
    'C20.2 16.8 19.2 17.8 17.9 17.8 L3.8 17.8 '
    'M6.4 13.2 C6.4 11.7 9.6 11.7 9.6 13.2 '
    'M10.4 13.2 C10.4 11.7 13.6 11.7 13.6 13.2 '
    'M6 20.4 L6 17.8 M18 20.4 L18 17.8',
    name: 'bed',
  );
  static const bedFilled = GardenIconData(
    'M6 20.4 L6 17.8 M18 20.4 L18 17.8',
    fill:
        'M3.8 17.8 L3.8 9.8 C3.8 8.7 4.6 7.9 5.7 7.9 L14.8 7.9 '
        'C15.9 7.9 16.7 8.7 16.7 9.8 L16.7 13.2 L17.9 13.2 '
        'C19.2 13.2 20.2 14.2 20.2 15.5 '
        'C20.2 16.8 19.2 17.8 17.9 17.8 Z',
    clear:
        'M6.4 13.2 C6.4 11.7 9.6 11.7 9.6 13.2 '
        'M10.4 13.2 C10.4 11.7 13.6 11.7 13.6 13.2',
    name: 'bedFilled',
  );

  /// Mood face: plain round face, dot eyes, soft smile. Filled
  /// pair knocks eyes and smile out of the disc.
  static const faceOutlined = GardenIconData(
    'O12 12 8.2 D9.2 10.2 1.05 D14.8 10.2 1.05 '
    'M8.6 14.2 C9.8 15.8 14.2 15.8 15.4 14.2',
    name: 'face',
  );
  static const faceFilled = GardenIconData(
    '',
    fill: 'O12 12 8.2',
    clear:
        'D9.2 10.2 1.05 D14.8 10.2 1.05 '
        'M8.6 14.2 C9.8 15.8 14.2 15.8 15.4 14.2',
    name: 'faceFilled',
  );

  /// Every glyph in the set (tests paint each one; the gallery
  /// renders the contact sheet from this list).
  static const List<GardenIconData> all = [
    sunrise,
    sunriseFilled,
    plan,
    planFilled,
    sprout,
    sproutFilled,
    heartPulse,
    heartPulseFilled,
    personOutlined,
    person,
    ecoOutlined,
    eco,
    waterDropOutlined,
    waterDrop,
    localFireDepartmentOutlined,
    localFloristOutlined,
    localFlorist,
    wbSunnyOutlined,
    wbSunny,
    nightlightOutlined,
    darkModeOutlined,
    bedtimeOutlined,
    wbTwilightOutlined,
    wbTwilight,
    lightModeOutlined,
    themeLightGarden,
    themeDarkGarden,
    themeSystemGarden,
    favoriteOutlined,
    favorite,
    wavesOutlined,
    spaOutlined,
    parkOutlined,
    terrainOutlined,
    terrain,
    airOutlined,
    add,
    addRounded,
    addOutlined,
    remove,
    removeOutlined,
    close,
    closeRounded,
    clear,
    check,
    checkRounded,
    search,
    searchOutlined,
    editOutlined,
    deleteOutlined,
    deleteOutline,
    shareOutlined,
    downloadOutlined,
    saveOutlined,
    backupOutlined,
    refresh,
    refreshRounded,
    replayOutlined,
    restartAltOutlined,
    loop,
    repeatOutlined,
    swapHorizOutlined,
    tuneOutlined,
    widgetsOutlined,
    fullscreenOutlined,
    visibilityOutlined,
    visibilityOffOutlined,
    link,
    linkOff,
    codeOutlined,
    textFieldsOutlined,
    backspaceOutlined,
    send,
    chevronLeft,
    chevronLeftOutlined,
    chevronRight,
    chevronRightRounded,
    expandLess,
    expandMore,
    arrowBackRounded,
    arrowForwardOutlined,
    replyRounded,
    undoRounded,
    skipNextOutlined,
    playArrowOutlined,
    playArrowRounded,
    pauseOutlined,
    pauseRounded,
    checkCircleOutlined,
    checkCircleOutline,
    checkCircle,
    checkCircleRounded,
    addCircleOutlined,
    addCircleOutline,
    addCircleOutlineRounded,
    removeCircleOutlined,
    removeCircleOutline,
    removeCircleOutlineRounded,
    circle,
    radioButtonUnchecked,
    doNotDisturbOutlined,
    errorOutlined,
    errorOutline,
    errorOutlineRounded,
    errorRounded,
    warningAmberOutlined,
    warningRounded,
    infoOutlined,
    infoOutline,
    infoOutlineRounded,
    infoRounded,
    helpOutlined,
    helpOutline,
    starOutlined,
    boltOutlined,
    autoAwesomeOutlined,
    autoAwesome,
    scheduleOutlined,
    scheduleRounded,
    accessTime,
    historyOutlined,
    history,
    restoreOutlined,
    timerOutlined,
    timer,
    alarmOutlined,
    alarmOnOutlined,
    calendarMonthOutlined,
    calendarMonthRounded,
    calendarMonth,
    calendarViewWeekOutlined,
    eventOutlined,
    todayOutlined,
    eventNoteOutlined,
    eventNote,
    noteAddOutlined,
    editNoteOutlined,
    notificationsOutlined,
    notificationsOffOutlined,
    lockOutlined,
    lockOutline,
    lock,
    lockOpenOutlined,
    lockClockOutlined,
    shieldOutlined,
    shield,
    healthAndSafetyOutlined,
    privacyTipOutlined,
    fingerprint,
    settingsOutlined,
    settingsRounded,
    settings,
    paletteOutlined,
    devicesOutlined,
    batterySaverOutlined,
    bugReportOutlined,
    motionPhotosOffOutlined,
    accessibilityNewOutlined,
    fitnessCenterOutlined,
    fitnessCenter,
    directionsWalkOutlined,
    selfImprovementOutlined,
    monitorWeightOutlined,
    restaurantOutlined,
    restaurant,
    coffeeOutlined,
    freeBreakfastOutlined,
    localDrinkOutlined,
    showerOutlined,
    callOutlined,
    schoolOutlined,
    school,
    menuBookOutlined,
    accountTreeOutlined,
    psychologyOutlined,
    psychology,
    lightbulbOutlined,
    tipsAndUpdatesOutlined,
    quizOutlined,
    factCheckOutlined,
    taskAltOutlined,
    ruleOutlined,
    formatListNumberedOutlined,
    formatQuoteRounded,
    scienceOutlined,
    emojiEventsOutlined,
    flagOutlined,
    flagRounded,
    routeOutlined,
    pinOutlined,
    barChartOutlined,
    pieChartOutline,
    insightsOutlined,
    trendingUpOutlined,
    speedOutlined,
    languageOutlined,
    translateOutlined,
    musicNoteOutlined,
    folderOutlined,
    businessCenterOutlined,
    savingsOutlined,
    localOfferOutlined,
    opacityOutlined,
    personOutline,
    personOutlineRounded,
    personRounded,
    favoriteOutlineRounded,
    favoriteRounded,
    waterDropRounded,
    wavesRounded,
    localFloristRounded,
    deleteOutlineRounded,
    wbSunnyRounded,
    favoriteOutline,
    today,
    playArrow,
    localFireDepartmentRounded,
    homeOutlined,
    homeFilled,
    showChartRounded,
    moonFilled,
    notificationsFilled,
    emojiEventsFilled,
    chatOutlined,
    chatFilled,
    bedOutlined,
    bedFilled,
    faceOutlined,
    faceFilled,
  ];
}
