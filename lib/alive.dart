import 'package:flutter/material.dart';

import 'toon.dart';

/// v7: alive = rig-native toon characters (toon.dart). Asset lists
/// remain in the API for call-site compatibility; the character is
/// inferred from the path and rendered as a layered vector rig —
/// real leg/arm swing, blink, acting. No sliding, no sheet crops.
ToonAnimal? _animalOf(String path) => path.contains('/cat/')
    ? ToonAnimal.cat
    : path.contains('/camel/')
    ? ToonAnimal.camel
    : null;

class AliveSprite extends StatelessWidget {
  final List<String> assets;
  final double height;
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
  Widget build(BuildContext context) {
    final animal = assets.isEmpty ? null : _animalOf(assets.first);
    if (animal != null) {
      return ToonAnimalWidget(
        animal: animal,
        height: height,
        celebrate: energy >= 2,
        phase: phase,
      );
    }
    return ToonCharacter(
      design: toonRahi,
      state: energy >= 2 ? ToonState.celebrate : ToonState.happy,
      height: height,
      phase: phase,
    );
  }
}

/// Travelling walk: the toon character walks across the scene with
/// stride-synced leg/arm swing, flips at the ends and pauses to act
/// (wave / stretch / sit-still gag beat). While it moves, legs move.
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
    final animal = widget.frames.isEmpty
        ? null
        : _animalOf(widget.frames.first);
    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = reduceMotion ? 0.0 : (_c.value + widget.phase) % 1.0;
          // Timeline: 0-.38 walk right, .38-.5 gag pause,
          // .5-.88 walk left (flipped), .88-1 gag pause.
          final walkingRight = t < 0.38;
          final walkingLeft = t >= 0.5 && t < 0.88;
          final walking = (walkingRight || walkingLeft) && !reduceMotion;
          final progress = walkingRight
              ? t / 0.38
              : walkingLeft
              ? (t - 0.5) / 0.38
              : (t < 0.5 ? 1.0 : 0.0);
          // Ease at the ends so starts/stops have anticipation.
          final eased = Curves.easeInOut.transform(progress.clamp(0, 1));
          final x = (walkingLeft ? 1 - eased : eased) * widget.travel;
          final nearTurn = (t > 0.355 && t < 0.38) || (t > 0.855 && t < 0.88);
          final squashY = nearTurn ? 0.93 : 1.0;
          final child = animal != null
              ? ToonAnimalWidget(
                  animal: animal,
                  height: h,
                  walking: walking,
                  celebrate: !walking && !reduceMotion,
                  phase: widget.phase,
                )
              : ToonCharacter(
                  design: toonRahi,
                  state: walking ? ToonState.happy : ToonState.celebrate,
                  height: h,
                  walking: walking,
                  phase: widget.phase,
                );
          return Transform.translate(
            offset: Offset(x, 0),
            child: Transform(
              alignment: Alignment.bottomCenter,
              transform: Matrix4.diagonal3Values(
                walkingLeft ? -1.0 : 1.0,
                squashY,
                1.0,
              ),
              child: child,
            ),
          );
        },
      ),
    );
  }
}
