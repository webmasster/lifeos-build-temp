import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'art.dart';
import 'widgets.dart';

/// Original illustrated cast for «سفر واژه‌ها»: ننه‌قصه and اوستا pose
/// sprites with living transform animation (bob, tilt, talk bounce,
/// squash). رهی lives in mascot.dart; speaking portraits in
/// speaking_portrait.dart.
enum CastExpression { happy, surprised, thinking, laughing }

enum CastCharacter { naneQesse, osta }

extension CastCharacterFa on CastCharacter {
  String get name => switch (this) {
    CastCharacter.naneQesse => 'ننه‌قصه',
    CastCharacter.osta => 'اوستا',
  };
  String get catchphrase => switch (this) {
    CastCharacter.naneQesse => 'بچه‌جان، قصه خودش راه را بلد است!',
    CastCharacter.osta => 'کار نشد ندارد، فقط چکشش کم است!',
  };

  String assetFor(CastExpression expression) => switch (this) {
    CastCharacter.naneQesse => switch (expression) {
      CastExpression.laughing => SvArt.naneWalk,
      CastExpression.happy => SvArt.naneThumbsUp,
      CastExpression.surprised ||
      CastExpression.thinking => SvArt.naneSurprised,
    },
    CastCharacter.osta => switch (expression) {
      CastExpression.happy => SvArt.ostaHammer,
      CastExpression.laughing => SvArt.ostaLaugh,
      CastExpression.thinking || CastExpression.surprised => SvArt.ostaThink,
    },
  };
}

class CastMember extends StatefulWidget {
  final CastCharacter character;
  final CastExpression expression;
  final double size;
  final bool talking;
  const CastMember({
    super.key,
    required this.character,
    this.expression = CastExpression.happy,
    this.size = 120,
    this.talking = false,
  });

  @override
  State<CastMember> createState() => _CastMemberState();
}

class _CastMemberState extends State<CastMember>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  /// Pose cycling so the character gestures: base expression pose
  /// alternates with walk/laugh poses from the sheet.
  String _poseAt(double t) {
    final base = widget.character.assetFor(widget.expression);
    final alt = switch (widget.character) {
      CastCharacter.naneQesse => [SvArt.naneWalk, SvArt.naneLaugh],
      CastCharacter.osta => [SvArt.ostaLaugh, SvArt.ostaThink],
    };
    final poses = [base, alt[0], base, alt[1]];
    return poses[(t * poses.length).floor() % poses.length];
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final laughing = widget.expression == CastExpression.laughing;
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size * 1.25,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = reduceMotion ? 0.25 : _c.value;
            final phase = t * math.pi * 2;
            // Genuinely alive: hop + sway + tilt + squash, pose
            // cycling below. Talking adds a faster gesture bounce.
            final bob = laughing
                ? -math.sin(phase * 3).abs() * widget.size * 0.07
                : -math.sin(phase).abs() * widget.size * 0.038;
            final sway = math.sin(phase + 0.5) * widget.size * 0.028;
            final talkBounce = widget.talking && !reduceMotion
                ? -math.sin(phase * 5).abs() * widget.size * 0.03
                : 0.0;
            final tilt = math.sin(phase + 0.7) * (laughing ? 0.05 : 0.04);
            final squash = 1 + math.sin(phase * 2 + 0.8) * 0.032;
            return Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned(
                  bottom: 2,
                  child: Container(
                    width: widget.size * 0.6,
                    height: widget.size * 0.06,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF5C4322).withValues(alpha: 0.26),
                          const Color(0xFF5C4322).withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(sway, bob + talkBounce),
                  child: Transform.rotate(
                    angle: tilt,
                    alignment: Alignment.bottomCenter,
                    child: Transform.scale(
                      scaleX: 2 - squash,
                      scaleY: squash,
                      alignment: Alignment.bottomCenter,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 380),
                        switchInCurve: Curves.easeOutBack,
                        transitionBuilder: (child, animation) =>
                            ScaleTransition(
                              scale: Tween(
                                begin: 0.84,
                                end: 1.0,
                              ).animate(animation),
                              alignment: Alignment.bottomCenter,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                        child: Image.asset(
                          _poseAt(t),
                          key: ValueKey(_poseAt(t)),
                          fit: BoxFit.contain,
                          alignment: Alignment.bottomCenter,
                        ),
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
}

/// Illustrated city backdrop per chapter: painterly scene art with slow
/// Ken Burns drift, floating golden sparkles and a soft vignette.
/// [pan] (-1..1) shifts the camera between story panels.
class CityBackdrop extends StatefulWidget {
  final int chapterIndex;
  final double pan;
  const CityBackdrop({super.key, required this.chapterIndex, this.pan = 0});

  @override
  State<CityBackdrop> createState() => _CityBackdropState();
}

class _CityBackdropState extends State<CityBackdrop>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(seconds: 14))
      ..repeat(reverse: true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return ClipRect(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final drift = reduceMotion ? 0.5 : _c.value;
          final scale = 1.14 + drift * 0.07;
          final dx = (widget.pan * 0.045 + (drift - 0.5) * 0.03);
          return Stack(
            fit: StackFit.expand,
            children: [
              Transform.translate(
                offset: Offset(dx * MediaQuery.of(context).size.width, 0),
                child: Transform.scale(
                  scale: scale,
                  child: EnvImage(
                    envAsset: SvArt.envCity(widget.chapterIndex),
                    fallbackAsset: SvArt.city(widget.chapterIndex),
                  ),
                ),
              ),
              // Golden dust sparkles drifting over the scene.
              CustomPaint(
                painter: _SparklePainter(
                  t: reduceMotion ? 0.3 : drift,
                  mode: switch (widget.chapterIndex) {
                    2 => _AmbientMode.petals,
                    3 => _AmbientMode.lanternGlow,
                    _ => _AmbientMode.dust,
                  },
                ),
              ),
              // Vignette for cinematic depth.
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: RadialGradient(
                    center: Alignment(0, -0.15),
                    radius: 1.15,
                    colors: [Colors.transparent, Color(0x33000000)],
                    stops: [0.62, 1],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _SparklePainter extends CustomPainter {
  final double t;

  final _AmbientMode mode;
  const _SparklePainter({required this.t, this.mode = _AmbientMode.dust});

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..isAntiAlias = true;
    for (var i = 0; i < 26; i++) {
      final seedX = ((i * 137) % 100) / 100;
      final seedY = ((i * 89) % 100) / 100;
      final rise = (seedY + t * 0.12 * (0.5 + (i % 4) * 0.25)) % 1.0;
      final x = seedX * size.width + math.sin(t * math.pi * 2 + i) * 7;
      final y = (1 - rise) * size.height;
      final twinkle =
          0.35 + 0.65 * (0.5 + 0.5 * math.sin(t * math.pi * 6 + i * 1.7));
      if (mode == _AmbientMode.petals) {
        // Rose petal drifting down with a sway and slow spin.
        final fall = (seedY + t * 0.55 * (0.6 + (i % 3) * 0.3)) % 1.0;
        final px =
            seedX * size.width + math.sin(t * math.pi * 4 + i * 2.1) * 16;
        final py = fall * size.height;
        p.color = const Color(0xFFF2A7BB).withValues(alpha: 0.75 * twinkle);
        canvas.save();
        canvas.translate(px, py);
        canvas.rotate(t * math.pi * 2 + i * 1.3);
        canvas.drawOval(
          Rect.fromCenter(center: Offset.zero, width: 9, height: 5.5),
          p,
        );
        canvas.restore();
        continue;
      }
      if (mode == _AmbientMode.lanternGlow) {
        // Warm lantern glow + dust motes (Tabriz bazaar).
        final gx = seedX * size.width;
        final gy = seedY * size.height;
        final glowR = 26.0 + (i % 4) * 14;
        final glow = Paint()
          ..shader =
              RadialGradient(
                colors: [
                  const Color(0xFFFFB85C).withValues(alpha: 0.16 * twinkle),
                  Colors.transparent,
                ],
              ).createShader(
                Rect.fromCircle(center: Offset(gx, gy), radius: glowR),
              );
        canvas.drawCircle(Offset(gx, gy), glowR, glow);
        p.color = const Color(0xFFFFE3B0).withValues(alpha: 0.65 * twinkle);
        canvas.drawCircle(Offset(x, y), 1.6 + (i % 3) * 0.7, p);
        continue;
      }
      p.color = const Color(0xFFFFD98A).withValues(alpha: 0.5 * twinkle);
      final r = 1.4 + (i % 3) * 0.9;
      // Four-point sparkle.
      final path = Path()
        ..moveTo(x, y - r * 2.2)
        ..quadraticBezierTo(x, y, x + r * 2.2, y)
        ..quadraticBezierTo(x, y, x, y + r * 2.2)
        ..quadraticBezierTo(x, y, x - r * 2.2, y)
        ..quadraticBezierTo(x, y, x, y - r * 2.2)
        ..close();
      canvas.drawPath(path, p);
    }
  }

  @override
  bool shouldRepaint(covariant _SparklePainter old) =>
      old.t != t || old.mode != mode;
}

enum _AmbientMode { dust, petals, lanternGlow }
