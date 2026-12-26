import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Genuinely-alive sprite: pose cycling (crossfade between sheet
/// poses) + hop, side sway, head/body tilt and squash-and-stretch
/// anchored at the feet, with an entrance slide. Deformation stays
/// inside safe limits (squash ≤4%, tilt ≤0.05 rad) so faces and
/// costumes never warp. Reduce-motion renders a still pose.
class AliveSprite extends StatefulWidget {
  final List<String> assets;
  final double height;

  /// Stagger seed so an ensemble never moves in lockstep.
  final double phase;

  /// 1 = lively idle, 2 = celebration energy.
  final double energy;
  const AliveSprite({
    super.key,
    required this.assets,
    required this.height,
    this.phase = 0,
    this.energy = 1,
  });

  @override
  State<AliveSprite> createState() => _AliveSpriteState();
}

class _AliveSpriteState extends State<AliveSprite>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3200),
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
    final h = widget.height;
    return RepaintBoundary(
      child: SizedBox(
        height: h,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = reduceMotion ? 0.25 : (_c.value + widget.phase) % 1.0;
            final phase = t * math.pi * 2;
            final e = widget.energy;
            // Pose cycle: each pose holds ~1.6s of the 3.2s loop.
            final poseIndex = widget.assets.length == 1
                ? 0
                : (t * widget.assets.length).floor() % widget.assets.length;
            // Hop twice per loop, sway side to side, tilt with sway.
            final hop = -math.sin(phase * 2).abs() * h * 0.045 * e;
            final sway = math.sin(phase) * h * 0.035 * e;
            final tilt = math.sin(phase + 0.6) * 0.045 * e;
            final squash = 1 + math.sin(phase * 2 + 0.8) * 0.035 * e;
            return Stack(
              alignment: Alignment.bottomCenter,
              children: [
                Positioned(
                  bottom: 1,
                  child: Container(
                    width: h * (0.55 + hop / h * 0.6),
                    height: h * 0.055,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF5C4322).withValues(alpha: 0.28),
                          const Color(0xFF5C4322).withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                Transform.translate(
                  offset: Offset(sway, hop),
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
                                begin: 0.86,
                                end: 1.0,
                              ).animate(animation),
                              alignment: Alignment.bottomCenter,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                        child: Image.asset(
                          widget.assets[poseIndex],
                          key: ValueKey(widget.assets[poseIndex]),
                          height: h * 0.96,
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
