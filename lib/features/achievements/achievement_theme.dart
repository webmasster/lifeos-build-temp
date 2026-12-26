import 'package:flutter/material.dart';

import 'achievement_models.dart';

/// Colours for the unlockable celebration themes and badge
/// frames. Kept apart from the pure models so the rules stay
/// unit-testable without Flutter, and apart from the page so
/// the profile badge celebration can wear the same theme.
class CelebrationThemeColors {
  const CelebrationThemeColors({required this.gradient, required this.accent});

  /// Backdrop gradient behind the celebrating character.
  final List<Color> gradient;

  /// Reward chips / ring accent on that backdrop.
  final Color accent;
}

CelebrationThemeColors celebrationThemeColors(String themeId) =>
    switch (themeId) {
      AchievementUnlockId.themeSunrise => const CelebrationThemeColors(
        gradient: [Color(0xFFFFE3C2), Color(0xFFFFC4A3), Color(0xFFF7E8C9)],
        accent: Color(0xFFB45A1B),
      ),
      AchievementUnlockId.themeNight => const CelebrationThemeColors(
        gradient: [Color(0xFF232946), Color(0xFF3B4371), Color(0xFF6B7BA8)],
        accent: Color(0xFFF4D58D),
      ),
      AchievementUnlockId.themeBloom => const CelebrationThemeColors(
        gradient: [Color(0xFFFFE0EC), Color(0xFFF9C6D8), Color(0xFFE6F2DF)],
        accent: Color(0xFFA63D63),
      ),
      _ => const CelebrationThemeColors(
        gradient: [Color(0xFFE6F2DF), Color(0xFFCDE7C5), Color(0xFFF4EEE3)],
        accent: Color(0xFF3E6B34),
      ),
    };

/// Ring colour for an earned badge/track tile under [frameId].
/// Frames are a thick soft ring (never a hairline — breathing
/// law), drawn only around earned tiles.
Color badgeFrameColor(String frameId) => switch (frameId) {
  AchievementUnlockId.frameGold => const Color(0xFFD9A441),
  AchievementUnlockId.frameStar => const Color(0xFF7E6BC4),
  _ => const Color(0xFF7FA36B),
};
