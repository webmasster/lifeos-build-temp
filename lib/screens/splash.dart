import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme.dart';
import '../toon.dart';
import '../widgets.dart';

/// Animated splash: owner splash art with slow zoom, golden sparkles
/// and abstract light trails (inspired by the glow version, never
/// letter-like), title letters revealing on golden tiles in the sky,
/// cast fading in. Tap skips; auto-advances; reduce-motion static.
class SplashScreen extends StatefulWidget {
  final VoidCallback onDone;
  const SplashScreen({super.key, required this.onDone});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  Timer? _timer;
  bool _finished = false;

  static const _title = ['س', 'ف', 'ر', ' ', 'و', 'ا', 'ژ', 'ه', '‌', 'ه', 'ا'];

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 4200),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
      if (reduce) {
        _c.value = 1;
        _timer = Timer(const Duration(milliseconds: 900), _finish);
      } else {
        _c.forward();
        _timer = Timer(const Duration(milliseconds: 4600), _finish);
      }
    });
  }

  void _finish() {
    if (_finished || !mounted) return;
    _finished = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: _finish,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = _c.value;
            return Stack(
              fit: StackFit.expand,
              children: [
                // Slow parallax zoom on the clean splash art.
                Transform.scale(
                  scale: 1.0 + t * 0.07,
                  child: Image.asset(
                    'assets/backgrounds/splash.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment(0, -0.1 + t * 0.08),
                  ),
                ),
                // Golden sparkles + abstract light trails.
                CustomPaint(painter: _SplashLightPainter(t: t)),
                const SparkleField(count: 22),
                // Title letters on golden tiles in the sky.
                Positioned(
                  top: MediaQuery.of(context).size.height * 0.13,
                  left: 0,
                  right: 0,
                  child: Column(
                    children: [
                      Directionality(
                        textDirection: TextDirection.rtl,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            for (var i = 0; i < _title.length; i++)
                              _titleTile(i, t),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      Opacity(
                        opacity: ((t - 0.55) / 0.25).clamp(0.0, 1.0),
                        child: const Text(
                          'با واژه‌ها ایران را بگرد',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                            color: SvColors.tealDark,
                            shadows: [
                              Shadow(color: Colors.white, blurRadius: 10),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Cast silhouettes fading in along the bridge.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: MediaQuery.of(context).size.height * 0.235,
                  child: Opacity(
                    opacity: ((t - 0.62) / 0.3).clamp(0.0, 1.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        const ToonCharacter(
                          design: toonNarrator,
                          state: ToonState.happy,
                          height: 80,
                        ),
                        const ToonCharacter(
                          design: toonNaneh,
                          state: ToonState.laughing,
                          height: 74,
                          phase: 0.3,
                        ),
                        const ToonCharacter(
                          design: toonRahi,
                          state: ToonState.celebrate,
                          height: 84,
                          phase: 0.55,
                        ),
                        const ToonCharacter(
                          design: toonOsta,
                          state: ToonState.happy,
                          height: 74,
                          phase: 0.8,
                        ),
                        const ToonAnimalWidget(
                          animal: ToonAnimal.camel,
                          height: 56,
                          walking: true,
                        ),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 34,
                  child: Opacity(
                    opacity: ((t - 0.8) / 0.2).clamp(0.0, 1.0),
                    child: const Text(
                      'برای ادامه بزن',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 8)],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _titleTile(int i, double t) {
    final letter = _title[i];
    if (letter.trim().isEmpty) return const SizedBox(width: 14);
    final local = ((t - 0.12 - i * 0.045) / 0.16).clamp(0.0, 1.0);
    final pop = Curves.easeOutBack.transform(local);
    return Transform.translate(
      offset: Offset(0, (1 - pop) * -34),
      child: Opacity(
        opacity: local,
        child: Transform.scale(
          scale: pop.clamp(0.0, 1.12),
          child: Container(
            width: 34,
            height: 34,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage('assets/tiles/tile_gold.webp'),
                fit: BoxFit.contain,
              ),
            ),
            child: Text(
              letter,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w900,
                color: Color(0xFFFFF3D6),
                shadows: [Shadow(color: Color(0x99000000), blurRadius: 3)],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashLightPainter extends CustomPainter {
  final double t;
  const _SplashLightPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = true;
    // Elegant abstract light trails sweeping across the sky.
    for (var i = 0; i < 5; i++) {
      final phase = (t * 1.2 + i * 0.18) % 1.0;
      final yBase = size.height * (0.10 + i * 0.07);
      final path = Path();
      for (var s = 0; s <= 40; s++) {
        final x = size.width * s / 40;
        final y = yBase + math.sin(s / 40 * math.pi * 2 + i * 1.7 + t * 4) * 16;
        if (s == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      p
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..color = const Color(
          0xFFFFD98A,
        ).withValues(alpha: 0.35 * math.sin(phase * math.pi));
      canvas.drawPath(path, p);
    }
    // Lantern glows pulsing near the bridge.
    for (var i = 0; i < 6; i++) {
      final cx = size.width * (0.14 + i * 0.15);
      final cy = size.height * (0.60 + (i % 2) * 0.015);
      final pulse = 0.5 + 0.5 * math.sin(t * math.pi * 6 + i * 1.3);
      final r = 20 + pulse * 14;
      final glow = Paint()
        ..shader = RadialGradient(
          colors: [
            const Color(0xFFFFB85C).withValues(alpha: 0.22 + pulse * 0.16),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: r));
      canvas.drawCircle(Offset(cx, cy), r, glow);
    }
    // Water shimmer.
    for (var i = 0; i < 26; i++) {
      final seedX = ((i * 137) % 100) / 100;
      final seedY = 0.66 + ((i * 89) % 30) / 100;
      final twinkle =
          0.3 + 0.7 * (0.5 + 0.5 * math.sin(t * math.pi * 8 + i * 2.3));
      p
        ..style = PaintingStyle.fill
        ..color = const Color(0xFFFFE3A3).withValues(alpha: 0.5 * twinkle);
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(seedX * size.width, seedY * size.height),
          width: 14,
          height: 2.6,
        ),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_SplashLightPainter old) => old.t != t;
}
