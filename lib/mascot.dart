import 'package:flutter/material.dart';

import 'art.dart';
import 'rig.dart';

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

class Mascot extends StatelessWidget {
  final MascotMood mood;
  final double size;
  const Mascot({super.key, this.mood = MascotMood.idle, this.size = 150});

  @override
  Widget build(BuildContext context) {
    return RiggedCharacter(
      config: rigRahi,
      state: switch (mood) {
        MascotMood.idle => RigState.idle,
        MascotMood.wave => RigState.happy,
        MascotMood.thinking => RigState.thinking,
        MascotMood.happy => RigState.celebrate,
        MascotMood.encourage => RigState.happy,
      },
      height: size * 1.18,
    );
  }
}
