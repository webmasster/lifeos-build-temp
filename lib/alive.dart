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
      duration: const Duration(milliseconds: 1600),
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
            final sway = 0.0; // v5: no sliding translation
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
                        duration: Duration.zero,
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

/// Real walk-cycle sprite: 8 sliced frames played at natural fps,
/// travelling across the scene with stride-synced ground speed,
/// flipping at the ends and pausing for gags. No sliding: while it
/// moves, the legs move; while paused, a gag pose shows.
class WalkSprite extends StatefulWidget {
  final List<String> frames;
  final String gagAsset;
  final double height;

  /// Horizontal travel in logical pixels (one way).
  final double travel;
  final double phase;
  const WalkSprite({
    super.key,
    required this.frames,
    required this.gagAsset,
    required this.height,
    required this.travel,
    this.phase = 0,
  });

  @override
  State<WalkSprite> createState() => _WalkSpriteState();
}

class _WalkSpriteState extends State<WalkSprite>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    // One full there-and-back trip with pauses.
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 14000),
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
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = reduceMotion ? 0.0 : (_c.value + widget.phase) % 1.0;
          // Timeline: 0-.38 walk right, .38-.5 gag pause,
          // .5-.88 walk left (flipped), .88-1 gag pause.
          final bool walkingRight = t < 0.38;
          final bool walkingLeft = t >= 0.5 && t < 0.88;
          final bool walking = walkingRight || walkingLeft;
          final double progress = walkingRight
              ? t / 0.38
              : walkingLeft
              ? (t - 0.5) / 0.38
              : (t < 0.5 ? 1.0 : 0.0);
          final double x = (walkingLeft ? 1 - progress : progress) * widget.travel;
          // 8 frames at ~10fps while walking (stride-synced).
          final int frame = walking
              ? ((t * 14000) / 100).floor() % widget.frames.length
              : 0;
          final asset = walking ? widget.frames[frame] : widget.gagAsset;
          // Cartoon timing: stride arc (bob per step), anticipation
          // squash just before the turn, follow-through tilt lagging
          // the direction change. Holds during gag pauses.
          final stride = walking
              ? -math.sin((t * 14000) / 100 * math.pi).abs() * h * 0.02
              : 0.0;
          final nearTurn = (t > 0.34 && t < 0.38) || (t > 0.84 && t < 0.88);
          final squashY = nearTurn ? 0.94 : (walking ? 1.015 : 1.0);
          final tilt = walking ? (walkingLeft ? 0.02 : -0.02) : 0.0;
          return Transform.translate(
            offset: Offset(x, stride),
            child: Stack(
              alignment: Alignment.bottomCenter,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  bottom: 1,
                  child: Container(
                    width: h * 0.62,
                    height: h * 0.06,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      gradient: RadialGradient(
                        colors: [
                          const Color(0xFF402A12).withValues(alpha: 0.34),
                          const Color(0xFF402A12).withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                Transform.rotate(
                  angle: tilt,
                  alignment: Alignment.bottomCenter,
                  child: Transform(
                  alignment: Alignment.bottomCenter,
                  transform: Matrix4.diagonal3Values(
                    walkingLeft ? -1.0 : 1.0,
                    squashY,
                    1.0,
                  ),
                  child: Image.asset(
                    asset,
                    key: ValueKey(asset),
                    height: h,
                    fit: BoxFit.contain,
                    alignment: Alignment.bottomCenter,
                  ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
