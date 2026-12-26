import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'art.dart';

/// «رهی»: the original travel-guide mascot of Safar Vazheha.
/// Illustrated pose sprites (original art) brought to life with transform
/// animation: breathing bob, squash-and-stretch, tilt, celebration jump.
enum MascotMood { idle, wave, thinking, happy, encourage }

extension MascotMoodArt on MascotMood {
  String get asset => switch (this) {
    MascotMood.idle => SvArt.rahiWave,
    MascotMood.wave => SvArt.rahiWave,
    MascotMood.thinking => SvArt.rahiThink,
    MascotMood.happy => SvArt.rahiCelebrate,
    MascotMood.encourage => SvArt.rahiEncourage,
  };
}

class Mascot extends StatefulWidget {
  final MascotMood mood;
  final double size;
  const Mascot({super.key, this.mood = MascotMood.idle, this.size = 150});

  @override
  State<Mascot> createState() => _MascotState();
}

class _MascotState extends State<Mascot> with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2600),
    )..repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  String _poseAt(double t) {
    final poses = switch (widget.mood) {
      MascotMood.happy => [SvArt.rahiCelebrate, SvArt.rahiWave],
      MascotMood.thinking => [SvArt.rahiThink, SvArt.rahiFront],
      MascotMood.encourage => [SvArt.rahiEncourage, SvArt.rahiWave],
      MascotMood.idle ||
      MascotMood.wave => [SvArt.rahiWave, SvArt.rahiEncourage, SvArt.rahiWave],
    };
    return poses[(t * poses.length).floor() % poses.length];
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size * 1.18,
        child: AnimatedBuilder(
          animation: _c,
          builder: (context, _) {
            final t = reduceMotion ? 0.25 : _c.value;
            final phase = t * math.pi * 2;
            final happy = widget.mood == MascotMood.happy;
            final thinking = widget.mood == MascotMood.thinking;
            // Genuinely alive: hop, side sway, tilt, squash — never a
            // barely-there idle sway. Celebration jumps higher/faster.
            final bob = happy
                ? -math.sin(phase * 2).abs() * widget.size * 0.085
                : -math.sin(phase).abs() * widget.size * 0.04;
            final sway = math.sin(phase + 0.4) * widget.size * 0.03;
            // Squash-and-stretch anchored at the feet (≤4%).
            final squash = happy
                ? 1 + math.sin(phase * 2 + 0.6) * 0.04
                : 1 + math.sin(phase * 2 + 0.8) * 0.032;
            final tilt = thinking
                ? math.sin(phase * 0.5) * 0.05
                : math.sin(phase + 1.1) * 0.042;
            return Stack(
              alignment: Alignment.bottomCenter,
              children: [
                // Ground shadow that reacts to the bob.
                Positioned(
                  bottom: 2,
                  child: Container(
                    width: widget.size * (0.62 - bob / widget.size * 0.8),
                    height: widget.size * 0.07,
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
                  offset: Offset(sway, bob),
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
                                begin: 0.82,
                                end: 1.0,
                              ).animate(animation),
                              alignment: Alignment.bottomCenter,
                              child: FadeTransition(
                                opacity: animation,
                                child: child,
                              ),
                            ),
                        child: Image.asset(
                          // Pose cycling: wave ↔ walk ↔ celebrate so
                          // Rahi gestures instead of standing still.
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
