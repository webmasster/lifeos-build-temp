import 'package:flutter/material.dart';

import 'toon.dart';

/// Duolingo-method rig for the painted cast (owner standard
/// 2026-12-26): characters are built from rigged parts — body layer,
/// expression head layer, mouth viseme layer — animated procedurally
/// with squash-and-stretch, blinks, eye darts (head gaze shifts),
/// expression states and personality acting, instead of sliding a
/// single flat sprite. Walk cycles remain frame animation
/// (WalkSprite in alive.dart).
///
/// Registration: the head-expression crop overlays the body's head at
/// a per-character scale with a feathered lower edge (ShaderMask), so
/// expression changes never pop the body and the head can tilt, bob
/// and dart independently — the cartoon "alive" read.
enum RigState { idle, happy, sad, surprised, celebrate, thinking, laughing }

class RigConfig {
  final String dir; // assets/characters/<dir>
  final Map<RigState, String> heads;
  final Map<RigState, String> bodies;
  final String? blinkHead;
  final double headWidth; // fraction of total height
  final double headTop; // fraction of total height
  final double bodyHeight; // fraction of total height
  const RigConfig({
    required this.dir,
    required this.heads,
    required this.bodies,
    this.blinkHead,
    this.headWidth = 0.42,
    this.headTop = 0.0,
    this.bodyHeight = 0.90,
  });

  String head(RigState s) =>
      'assets/characters/$dir/${heads[s] ?? heads[RigState.idle]}';
  String body(RigState s) =>
      'assets/characters/$dir/${bodies[s] ?? bodies[RigState.idle]}';
  String mouth(String v) => 'assets/characters/$dir/mouth_$v.webp';
}

const rigRahi = RigConfig(
  dir: 'rahi',
  headWidth: 0.42,
  heads: {
    RigState.idle: 'head_smile.webp',
    RigState.happy: 'head_happy.webp',
    RigState.sad: 'head_think.webp',
    RigState.surprised: 'head_surprised.webp',
    RigState.celebrate: 'head_joy.webp',
    RigState.thinking: 'head_think.webp',
    RigState.laughing: 'head_laugh.webp',
  },
  bodies: {
    RigState.idle: 'wave.webp',
    RigState.happy: 'wave.webp',
    RigState.sad: 'front.webp',
    RigState.surprised: 'front.webp',
    RigState.celebrate: 'jump.webp',
    RigState.thinking: 'three_quarter.webp',
    RigState.laughing: 'jump.webp',
  },
  blinkHead: 'head_laugh.webp',
);

const rigNaneh = RigConfig(
  dir: 'naneh',
  headWidth: 0.46,
  heads: {
    RigState.idle: 'head_smile.webp',
    RigState.happy: 'head_wink.webp',
    RigState.sad: 'head_scold.webp',
    RigState.surprised: 'head_surprised.webp',
    RigState.celebrate: 'head_laugh.webp',
    RigState.thinking: 'head_story.webp',
    RigState.laughing: 'head_laugh.webp',
  },
  bodies: {
    RigState.idle: 'wave.webp',
    RigState.happy: 'thumbs_up.webp',
    RigState.sad: 'front.webp',
    RigState.surprised: 'front.webp',
    RigState.celebrate: 'wave.webp',
    RigState.thinking: 'three_quarter.webp',
    RigState.laughing: 'wave.webp',
  },
  blinkHead: 'head_laugh.webp',
);

const rigOsta = RigConfig(
  dir: 'osta',
  headWidth: 0.44,
  heads: {
    RigState.idle: 'head_smile.webp',
    RigState.happy: 'head_joy.webp',
    RigState.sad: 'head_angry.webp',
    RigState.surprised: 'head_surprised.webp',
    RigState.celebrate: 'head_laugh.webp',
    RigState.thinking: 'head_think.webp',
    RigState.laughing: 'head_laugh.webp',
  },
  bodies: {
    RigState.idle: 'front.webp',
    RigState.happy: 'three_quarter.webp',
    RigState.sad: 'front.webp',
    RigState.surprised: 'front.webp',
    RigState.celebrate: 'three_quarter.webp',
    RigState.thinking: 'three_quarter.webp',
    RigState.laughing: 'three_quarter.webp',
  },
  blinkHead: 'head_laugh.webp',
);

const rigNarrator = RigConfig(
  dir: 'narrator',
  headWidth: 0.39,
  heads: {
    RigState.idle: 'head_gentle.webp',
    RigState.happy: 'head_smile.webp',
    RigState.sad: 'head_think.webp',
    RigState.surprised: 'head_surprised.webp',
    RigState.celebrate: 'head_laugh.webp',
    RigState.thinking: 'head_think.webp',
    RigState.laughing: 'head_laugh.webp',
  },
  bodies: {
    RigState.idle: 'front.webp',
    RigState.happy: 'front.webp',
    RigState.sad: 'front.webp',
    RigState.surprised: 'front.webp',
    RigState.celebrate: 'front.webp',
    RigState.thinking: 'front.webp',
    RigState.laughing: 'front.webp',
  },
  blinkHead: 'head_laugh.webp',
);

/// Generic host rig from a character directory (host_tehran, ...).
RigConfig rigHost(String dir) => RigConfig(
  dir: dir,
  headWidth: 0.43,
  heads: const {
    RigState.idle: 'head_smile.webp',
    RigState.happy: 'head_joy.webp',
    RigState.sad: 'head_smile.webp',
    RigState.surprised: 'head_surprised.webp',
    RigState.celebrate: 'head_laugh.webp',
    RigState.thinking: 'head_smile.webp',
    RigState.laughing: 'head_laugh.webp',
  },
  bodies: const {
    RigState.idle: 'front.webp',
    RigState.happy: 'three_quarter.webp',
    RigState.sad: 'front.webp',
    RigState.surprised: 'front.webp',
    RigState.celebrate: 'three_quarter.webp',
    RigState.thinking: 'three_quarter.webp',
    RigState.laughing: 'three_quarter.webp',
  },
  blinkHead: 'head_laugh.webp',
);


/// v7: renders the rig-native vector character for this config's
/// directory (toon.dart). Painted sheet crops are retired.
class RiggedCharacter extends StatelessWidget {
  final RigConfig config;
  final RigState state;
  final double height;
  final bool talking;
  final double phase;
  final bool walking;
  const RiggedCharacter({
    super.key,
    required this.config,
    this.state = RigState.idle,
    required this.height,
    this.talking = false,
    this.phase = 0,
    this.walking = false,
  });

  @override
  Widget build(BuildContext context) {
    return ToonCharacter(
      design: toonForDir(config.dir),
      state: switch (state) {
        RigState.idle => ToonState.idle,
        RigState.happy => ToonState.happy,
        RigState.sad => ToonState.sad,
        RigState.surprised => ToonState.surprised,
        RigState.celebrate => ToonState.celebrate,
        RigState.thinking => ToonState.thinking,
        RigState.laughing => ToonState.laughing,
      },
      height: height,
      talking: talking,
      walking: walking,
      phase: phase,
    );
  }
}
