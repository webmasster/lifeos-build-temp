import 'dart:math' as math;
import 'services/audio.dart';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'game_logic.dart';

/// Owner item-sheet art (assets/items), cropped with clean alpha.
abstract final class SvItems {
  static const chest = 'assets/items/chest.webp';
  static const key = 'assets/items/key.webp';
  static const postcard = 'assets/items/postcard.webp';
  static const lantern = 'assets/items/lantern.webp';
  static const scroll = 'assets/items/scroll.webp';
  static const stars = 'assets/items/stars.webp';
  static const medalBronze = 'assets/items/medal_bronze.webp';
  static const medalSilver = 'assets/items/medal_silver.webp';
  static const medalGold = 'assets/items/medal_gold.webp';
  static const coinPouch = 'assets/items/coin_pouch.webp';
  static const tile = 'assets/items/tile.webp';
}

bool _reduceMotion(BuildContext context) =>
    MediaQuery.maybeDisableAnimationsOf(context) ?? false;

/// Chapter-end treasure chest: anticipation shake, pop with overshoot,
/// light burst, coin fountain, then a gentle idle glow pulse.
/// Tap skips straight to the settled state; never blocks progress.
class RewardChest extends StatefulWidget {
  final double size;
  const RewardChest({super.key, this.size = 190});

  @override
  State<RewardChest> createState() => _RewardChestState();
}

class _RewardChestState extends State<RewardChest>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (_reduceMotion(context)) {
        _c.value = 1;
      } else {
        _c.forward();
        HapticFeedback.mediumImpact();
        SvAudio.instance.sfx('chest');
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _c.value = 1,
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size * 1.5,
          height: widget.size * 1.25,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) {
              final t = _c.value;
              // Anticipation shake (0–0.22), pop (0.22–0.5), settle.
              final shake = t < 0.22
                  ? math.sin(t / 0.22 * math.pi * 6) * 0.035 * (t / 0.22)
                  : 0.0;
              final pop = Curves.easeOutBack.transform(
                ((t - 0.18) / 0.34).clamp(0.0, 1.0),
              );
              final scale = 0.72 + 0.28 * pop;
              final burst = ((t - 0.30) / 0.45).clamp(0.0, 1.0);
              return Stack(
                alignment: Alignment.center,
                children: [
                  if (burst > 0 && burst < 1)
                    CustomPaint(
                      size: Size(widget.size * 1.5, widget.size * 1.25),
                      painter: _LightBurstPainter(t: burst),
                    ),
                  Transform.rotate(
                    angle: shake,
                    child: Transform.scale(
                      scale: scale,
                      child: Image.asset(SvItems.chest, width: widget.size),
                    ),
                  ),
                  if (t > 0.34 && t < 0.98)
                    CustomPaint(
                      size: Size(widget.size * 1.5, widget.size * 1.25),
                      painter: _CoinFountainPainter(
                        t: ((t - 0.34) / 0.6).clamp(0.0, 1.0),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _LightBurstPainter extends CustomPainter {
  final double t;
  const _LightBurstPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height * 0.52);
    final p = Paint()..isAntiAlias = true;
    // Rotating soft rays.
    for (var i = 0; i < 12; i++) {
      final a = i * math.pi / 6 + t * 0.5;
      final len = size.width * 0.46 * Curves.easeOut.transform(t);
      p.color = const Color(0xFFFFD98A).withValues(alpha: 0.20 * (1 - t));
      canvas.drawLine(
        center,
        center + Offset(math.cos(a) * len, math.sin(a) * len),
        p..strokeWidth = 7,
      );
    }
    // Expanding glow ring.
    p
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = const Color(0xFFFFC24D).withValues(alpha: 0.55 * (1 - t));
    canvas.drawCircle(center, size.width * 0.42 * t, p);
  }

  @override
  bool shouldRepaint(_LightBurstPainter old) => old.t != t;
}

class _CoinFountainPainter extends CustomPainter {
  final double t;
  const _CoinFountainPainter({required this.t});

  @override
  void paint(Canvas canvas, Size size) {
    final origin = Offset(size.width / 2, size.height * 0.42);
    final p = Paint()..isAntiAlias = true;
    for (var i = 0; i < 22; i++) {
      final seed = i * 0.6180339887;
      final delay = (seed % 0.35);
      final lt = ((t - delay) / (1 - delay)).clamp(0.0, 1.0);
      if (lt <= 0) continue;
      final angle = -math.pi / 2 + (seed * 7 % 1 - 0.5) * 1.5;
      final speed = size.width * (0.24 + (seed * 13 % 1) * 0.22);
      final x = origin.dx + math.cos(angle) * speed * lt;
      final y =
          origin.dy +
          math.sin(angle) * speed * lt +
          size.height * 0.55 * lt * lt;
      final r = 4.5 + (i % 3) * 1.6;
      final squish = 0.35 + 0.65 * (0.5 + 0.5 * math.sin(lt * 18 + i));
      p.color = const Color(
        0xFFF6B73C,
      ).withValues(alpha: (1 - lt * lt).clamp(0.0, 1.0));
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x, y),
          width: r * 2 * squish,
          height: r * 2,
        ),
        p,
      );
      p.color = const Color(
        0xFFFFE3A3,
      ).withValues(alpha: 0.8 * (1 - lt).clamp(0.0, 1.0));
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(x - r * 0.3, y - r * 0.3),
          width: r * squish,
          height: r,
        ),
        p,
      );
    }
  }

  @override
  bool shouldRepaint(_CoinFountainPainter old) => old.t != t;
}

/// Coin total that counts up with easeOut and a soft pulse at the end.
class CountUpCoins extends StatelessWidget {
  final int from;
  final int to;
  const CountUpCoins({super.key, required this.from, required this.to});

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion(context) || from == to) {
      return Text('${faNum(to)} سکه');
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: from.toDouble(), end: to.toDouble()),
      duration: const Duration(milliseconds: 1400),
      curve: Curves.easeOutCubic,
      builder: (context, value, _) => Text('${faNum(value.round())} سکه'),
    );
  }
}

/// Achievement medal: elastic scale-in, glow ring, gentle ribbon sway.
class MedalUnlock extends StatelessWidget {
  final String asset;
  final double size;
  const MedalUnlock({super.key, required this.asset, this.size = 92});

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion(context)) {
      return Image.asset(asset, height: size);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1100),
      curve: Curves.elasticOut,
      builder: (context, t, child) {
        final sway = math.sin(t * math.pi * 3) * 0.06 * (1 - t * 0.6);
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * 1.15,
              height: size * 1.15,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFFD98A).withValues(alpha: 0.45 * t),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Transform.rotate(
              angle: sway,
              alignment: Alignment.topCenter,
              child: Transform.scale(scale: t.clamp(0.0, 1.12), child: child),
            ),
          ],
        );
      },
      child: Image.asset(asset, height: size),
    );
  }
}

/// Secret-word postcard flip reveal (rotateY with perspective).
class PostcardReveal extends StatelessWidget {
  final double width;
  const PostcardReveal({super.key, this.width = 210});

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion(context)) {
      return Image.asset(SvItems.postcard, width: width);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutBack,
      builder: (context, t, child) {
        final angle = (1 - t) * math.pi * 0.92;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.0012)
            ..rotateY(angle),
          child: Transform.scale(scale: 0.8 + 0.2 * t, child: child),
        );
      },
      child: Image.asset(SvItems.postcard, width: width),
    );
  }
}

/// Golden key turning to unlock the hidden level.
class KeyUnlock extends StatelessWidget {
  final double size;
  const KeyUnlock({super.key, this.size = 84});

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion(context)) {
      return Image.asset(SvItems.key, height: size);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1200),
      curve: Curves.easeInOutBack,
      builder: (context, t, child) {
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: size * 1.3,
              height: size * 1.3,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFFFFD98A).withValues(alpha: 0.5 * t),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Transform.rotate(angle: -0.5 + t * 0.9, child: child),
          ],
        );
      },
      child: Image.asset(SvItems.key, height: size),
    );
  }
}

/// Coin pouch reward pop (daily / extra words).
class PouchReward extends StatelessWidget {
  final double size;
  const PouchReward({super.key, this.size = 84});

  @override
  Widget build(BuildContext context) {
    if (_reduceMotion(context)) {
      return Image.asset(SvItems.coinPouch, height: size);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutBack,
      builder: (context, t, child) => Transform.translate(
        offset: Offset(0, (1 - t) * -26),
        child: Transform.scale(scale: t.clamp(0.0, 1.1), child: child),
      ),
      child: Image.asset(SvItems.coinPouch, height: size),
    );
  }
}
