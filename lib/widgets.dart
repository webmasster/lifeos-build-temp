import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'art.dart';
import 'game_logic.dart';
import 'theme.dart';

/// Gold coin drawn with shapes (no asset).
class CoinIcon extends StatelessWidget {
  final double size;
  const CoinIcon({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const RadialGradient(
          center: Alignment(-0.35, -0.35),
          colors: [Color(0xFFFFD97A), SvColors.gold, SvColors.goldDark],
        ),
        border: Border.all(color: SvColors.goldDark, width: 1.6),
      ),
      child: Center(
        child: Text(
          'س',
          style: TextStyle(
            fontSize: size * 0.52,
            fontWeight: FontWeight.w900,
            color: const Color(0xFF8A5A00),
            height: 1,
          ),
        ),
      ),
    );
  }
}

class CoinPill extends StatelessWidget {
  final int coins;
  final VoidCallback? onTap;
  const CoinPill({super.key, required this.coins, this.onTap});

  @override
  Widget build(BuildContext context) {
    final pill = Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: SvColors.card,
        borderRadius: BorderRadius.circular(SvRadius.pill),
        border: Border.all(color: SvColors.line),
        boxShadow: SvShadow.soft,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CoinIcon(),
          const SizedBox(width: 8),
          Text(
            faNum(coins),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: SvColors.ink,
            ),
          ),
          if (onTap != null) ...[
            const SizedBox(width: 6),
            const Icon(Icons.add_circle, size: 20, color: SvColors.teal),
          ],
        ],
      ),
    );
    if (onTap == null) return pill;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(SvRadius.pill),
      child: pill,
    );
  }
}

class StarRow extends StatelessWidget {
  final int stars; // 0..3
  final double size;
  const StarRow({super.key, required this.stars, this.size = 20});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < 3; i++)
          Icon(
            i < stars ? Icons.star_rounded : Icons.star_outline_rounded,
            size: size,
            color: i < stars ? SvColors.goldDark : const Color(0xFFD8C9A8),
          ),
      ],
    );
  }
}

/// One-shot coin/star burst used on rewards and the win screen.
class Burst extends StatefulWidget {
  final int count;
  final double size;
  const Burst({super.key, this.count = 18, this.size = 220});

  @override
  State<Burst> createState() => _BurstState();
}

class _BurstState extends State<Burst> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return const SizedBox.shrink();
    }
    return IgnorePointer(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            painter: _BurstPainter(
              t: Curves.easeOutCubic.transform(_c.value),
              count: widget.count,
            ),
          ),
        ),
      ),
    );
  }
}

class _BurstPainter extends CustomPainter {
  final double t;
  final int count;
  _BurstPainter({required this.t, required this.count});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final p = Paint()..isAntiAlias = true;
    const colors = [
      SvColors.gold,
      SvColors.terra,
      SvColors.teal,
      Color(0xFFB8546E),
    ];
    for (var i = 0; i < count; i++) {
      final angle = (i / count) * 2 * math.pi + (i % 3) * 0.35;
      final dist = (size.width * 0.42) * t * (0.65 + (i % 5) * 0.1);
      final pos =
          center +
          Offset(math.cos(angle) * dist, math.sin(angle) * dist + t * t * 26);
      final r = (5.5 - t * 2.5).clamp(1.5, 6.0);
      p.color = colors[i % colors.length].withValues(
        alpha: (1 - t).clamp(0.0, 1.0),
      );
      if (i % 3 == 0) {
        _star(canvas, pos, r * 1.5, p);
      } else {
        canvas.drawCircle(pos, r, p);
      }
    }
  }

  void _star(Canvas canvas, Offset c, double r, Paint p) {
    final path = Path();
    for (var i = 0; i < 10; i++) {
      final rad = i.isEven ? r : r * 0.45;
      final a = -math.pi / 2 + i * math.pi / 5;
      final pt = c + Offset(math.cos(a) * rad, math.sin(a) * rad);
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}

/// Smooth fade+rise page transition used across the app.
Route<T> svRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 340),
    reverseTransitionDuration: const Duration(milliseconds: 260),
    pageBuilder: (context, animation, secondary) => page,
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.045),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}

/// Cinematic transition: camera push-in + fade, used story→gameplay
/// and chapter→map so scenes feel like one animated film.
Route<T> svCinematicRoute<T>(Widget page) {
  return PageRouteBuilder<T>(
    transitionDuration: const Duration(milliseconds: 620),
    reverseTransitionDuration: const Duration(milliseconds: 420),
    pageBuilder: (context, animation, secondary) => page,
    transitionsBuilder: (context, animation, secondary, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(begin: 1.12, end: 1).animate(curved),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.06),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        ),
      );
    },
  );
}

/// Decorative dotted travel path between map nodes.
class DottedPath extends StatelessWidget {
  final double height;
  final Color color;
  const DottedPath({super.key, this.height = 34, this.color = SvColors.teal});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: 24,
      child: CustomPaint(painter: _DottedPainter(color)),
    );
  }
}

class _DottedPainter extends CustomPainter {
  final Color color;
  _DottedPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color.withValues(alpha: 0.55)
      ..isAntiAlias = true;
    const step = 11.0;
    for (var y = 4.0; y < size.height; y += step) {
      canvas.drawCircle(Offset(size.width / 2, y), 2.6, p);
    }
  }

  @override
  bool shouldRepaint(_DottedPainter old) => old.color != color;
}

/// Code-drawn medallion badge (original art): tier-colored disc, inner
/// ring, ribbon tails and the achievement icon. Locked = soft paper disc.
class AchievementBadge extends StatelessWidget {
  final IconData icon;
  final Color color;
  final bool unlocked;
  final double size;
  const AchievementBadge({
    super.key,
    required this.icon,
    required this.color,
    required this.unlocked,
    this.size = 58,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size * 1.18,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          CustomPaint(
            size: Size(size, size * 1.18),
            painter: _BadgePainter(color: color, unlocked: unlocked),
          ),
          Positioned(
            top: size * 0.22,
            child: Icon(
              unlocked ? icon : Icons.lock_rounded,
              size: size * 0.42,
              color: unlocked ? Colors.white : const Color(0xFFB9A888),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgePainter extends CustomPainter {
  final Color color;
  final bool unlocked;
  const _BadgePainter({required this.color, required this.unlocked});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final center = Offset(w / 2, w / 2);
    final ribbon = Paint()
      ..color = unlocked
          ? color.withValues(alpha: 0.75)
          : const Color(0xFFE3D5B8);
    final left = Path()
      ..moveTo(w * 0.30, w * 0.72)
      ..lineTo(w * 0.16, size.height)
      ..lineTo(w * 0.36, size.height * 0.92)
      ..lineTo(w * 0.46, size.height)
      ..lineTo(w * 0.50, w * 0.78)
      ..close();
    final right = Path()
      ..moveTo(w * 0.70, w * 0.72)
      ..lineTo(w * 0.84, size.height)
      ..lineTo(w * 0.64, size.height * 0.92)
      ..lineTo(w * 0.54, size.height)
      ..lineTo(w * 0.50, w * 0.78)
      ..close();
    canvas.drawPath(left, ribbon);
    canvas.drawPath(right, ribbon);
    canvas.drawCircle(
      center,
      w * 0.48,
      Paint()..color = unlocked ? color : const Color(0xFFF1E7D2),
    );
    canvas.drawCircle(
      center,
      w * 0.48,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = unlocked
            ? Colors.white.withValues(alpha: 0.65)
            : const Color(0xFFD8C9A8),
    );
    canvas.drawCircle(
      center,
      w * 0.37,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = unlocked
            ? Colors.white.withValues(alpha: 0.8)
            : const Color(0xFFE0D2B2),
    );
    // Small star studs around the rim.
    final stud = Paint()
      ..color = unlocked
          ? Colors.white.withValues(alpha: 0.9)
          : const Color(0xFFD8C9A8);
    for (var i = 0; i < 8; i++) {
      final a = i * 3.14159265 / 4;
      canvas.drawCircle(
        center + Offset(w * 0.425 * math.cos(a), w * 0.425 * math.sin(a)),
        w * 0.028,
        stud,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BadgePainter old) =>
      old.color != color || old.unlocked != unlocked;
}

/// Ambient floating golden sparkles + tiny letter tiles drifting upward.
/// Used on home hero and win screen; calm, never cluttered.
class SparkleField extends StatefulWidget {
  final int count;
  final Color color;
  const SparkleField({
    super.key,
    this.count = 18,
    this.color = const Color(0xFFFFD98A),
  });

  @override
  State<SparkleField> createState() => _SparkleFieldState();
}

class _SparkleFieldState extends State<SparkleField>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 9))
      ..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return const SizedBox.expand();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            painter: _SparkleFieldPainter(
              t: _c.value,
              count: widget.count,
              color: widget.color,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _SparkleFieldPainter extends CustomPainter {
  final double t;
  final int count;
  final Color color;
  const _SparkleFieldPainter({
    required this.t,
    required this.count,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = true;
    for (var i = 0; i < count; i++) {
      final seedX = ((i * 149) % 100) / 100;
      final seedY = ((i * 83) % 100) / 100;
      final rise = (seedY + t * (0.25 + (i % 4) * 0.09)) % 1.0;
      final x = seedX * size.width + math.sin(t * math.pi * 4 + i * 1.3) * 9;
      final y = (1 - rise) * size.height;
      final twinkle =
          0.3 + 0.7 * (0.5 + 0.5 * math.sin(t * math.pi * 8 + i * 2.1));
      p.color = color.withValues(alpha: 0.55 * twinkle);
      if (i % 5 == 0) {
        // Tiny floating letter tile.
        canvas.save();
        canvas.translate(x, y);
        canvas.rotate(math.sin(t * math.pi * 2 + i) * 0.35);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-7, -7, 14, 14),
            const Radius.circular(4),
          ),
          Paint()
            ..color = const Color(0xFFFFF3D6).withValues(alpha: 0.5 * twinkle),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-7, -7, 14, 14),
            const Radius.circular(4),
          ),
          Paint()
            ..style = PaintingStyle.stroke
            ..strokeWidth = 1.4
            ..color = color.withValues(alpha: 0.8 * twinkle),
        );
        canvas.restore();
      } else {
        final r = 1.6 + (i % 3);
        final path = Path()
          ..moveTo(x, y - r * 2.4)
          ..quadraticBezierTo(x, y, x + r * 2.4, y)
          ..quadraticBezierTo(x, y, x, y + r * 2.4)
          ..quadraticBezierTo(x, y, x - r * 2.4, y)
          ..quadraticBezierTo(x, y, x, y - r * 2.4)
          ..close();
        canvas.drawPath(path, p);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _SparkleFieldPainter old) => old.t != t;
}

/// Falling confetti ribbons for the win celebration.
class ConfettiFall extends StatefulWidget {
  final int count;
  const ConfettiFall({super.key, this.count = 42});

  @override
  State<ConfettiFall> createState() => _ConfettiFallState();
}

class _ConfettiFallState extends State<ConfettiFall>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..forward();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.of(context).disableAnimations) {
      return const SizedBox.expand();
    }
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) => CustomPaint(
            painter: _ConfettiPainter(t: _c.value, count: widget.count),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  final double t;
  final int count;
  const _ConfettiPainter({required this.t, required this.count});

  static const _colors = [
    SvColors.gold,
    SvColors.terra,
    SvColors.teal,
    Color(0xFFB8546E),
    Color(0xFF7A4E9E),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = true;
    for (var i = 0; i < count; i++) {
      final seedX = ((i * 131) % 100) / 100;
      final speed = 0.75 + (i % 5) * 0.16;
      final fall = (t * speed + (i % 7) * 0.06).clamp(0.0, 1.15);
      final x = seedX * size.width + math.sin(t * math.pi * 5 + i * 1.9) * 16;
      final y = -20 + fall * (size.height + 40);
      final alpha = (1.1 - fall).clamp(0.0, 1.0);
      p.color = _colors[i % _colors.length].withValues(alpha: alpha);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(t * math.pi * (2 + (i % 3)) + i);
      final w = 6.0 + (i % 3) * 2.5;
      final h = w * (0.45 + 0.55 * (0.5 + 0.5 * math.sin(t * 14 + i)));
      if (i % 4 == 0) {
        canvas.drawCircle(Offset.zero, w * 0.42, p);
      } else {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: Offset.zero, width: w, height: h),
            const Radius.circular(2),
          ),
          p,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _ConfettiPainter old) => old.t != t;
}

/// Persian geometric pattern backdrop at low opacity over warm paper.
class PatternBackdrop extends StatelessWidget {
  final double opacity;
  const PatternBackdrop({super.key, this.opacity = 0.16});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: Image.asset(
          SvArt.pattern,
          fit: BoxFit.cover,
          width: double.infinity,
          height: double.infinity,
          alignment: Alignment.topCenter,
        ),
      ),
    );
  }
}

/// Animated dotted caravan path: dots flow toward the next city and a
/// golden marker travels along it.
class AnimatedCaravanPath extends StatefulWidget {
  final double height;
  final Color color;
  final bool active;
  const AnimatedCaravanPath({
    super.key,
    this.height = 44,
    this.color = SvColors.teal,
    this.active = true,
  });

  @override
  State<AnimatedCaravanPath> createState() => _AnimatedCaravanPathState();
}

class _AnimatedCaravanPathState extends State<AnimatedCaravanPath>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return SizedBox(
      height: widget.height,
      width: 30,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) => CustomPaint(
          painter: _CaravanPathPainter(
            color: widget.color,
            active: widget.active,
            t: reduceMotion ? 0.4 : _c.value,
          ),
        ),
      ),
    );
  }
}

class _CaravanPathPainter extends CustomPainter {
  final Color color;
  final bool active;
  final double t;
  const _CaravanPathPainter({
    required this.color,
    required this.active,
    required this.t,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    const step = 13.0;
    for (var y = 5.0; y < size.height; y += step) {
      final wave = math.sin(y / size.height * math.pi * 2 - t * math.pi * 2);
      final r = active ? 2.6 + wave.abs() * 1.1 : 2.6;
      canvas.drawCircle(
        Offset(cx + wave * 3.5, y),
        r,
        Paint()
          ..color = color.withValues(alpha: active ? 0.75 : 0.4)
          ..isAntiAlias = true,
      );
    }
    if (active) {
      // Traveling golden caravan marker.
      final y = 6 + t * (size.height - 12);
      final x =
          cx + math.sin(y / size.height * math.pi * 2 - t * math.pi * 2) * 3.5;
      canvas.drawCircle(
        Offset(x, y),
        6.5,
        Paint()..color = SvColors.gold.withValues(alpha: 0.35),
      );
      canvas.drawCircle(Offset(x, y), 4, Paint()..color = SvColors.gold);
      canvas.drawCircle(
        Offset(x - 1.2, y - 1.2),
        1.4,
        Paint()..color = Colors.white,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _CaravanPathPainter old) =>
      old.t != t || old.color != color || old.active != active;
}

/// Environment art drop-in: shows the owner-generated background when
/// the file exists in assets/environments, otherwise the current
/// illustrated art. New backgrounds land with zero code changes.
class EnvImage extends StatelessWidget {
  final String envAsset;
  final String fallbackAsset;
  final BoxFit fit;
  final Alignment alignment;
  const EnvImage({
    super.key,
    required this.envAsset,
    required this.fallbackAsset,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      envAsset,
      fit: fit,
      alignment: alignment,
      errorBuilder: (context, error, stack) =>
          Image.asset(fallbackAsset, fit: fit, alignment: alignment),
    );
  }
}
