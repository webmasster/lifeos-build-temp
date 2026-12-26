import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/features/achievements/achievement_models.dart';
import 'package:personal_life_os/features/achievements/achievement_store.dart';
import 'package:personal_life_os/features/garden_growth/garden_xp.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Achievement tracks/stages/rewards/unlockables: pure rules
/// over real aggregates, never punitive, honest unlock state.
void main() {
  TrackProgress track(AchievementState state, String id) =>
      state.tracks.firstWhere((t) => t.track.id == id);

  group('track definitions', () {
    test('every track has ascending stages and positive rewards', () {
      expect(achievementTracks, hasLength(7));
      for (final track in achievementTracks) {
        var previous = 0;
        for (final stage in track.stages) {
          expect(stage.target, greaterThan(previous), reason: track.id);
          expect(stage.xpReward, greaterThan(0), reason: track.id);
          previous = stage.target;
        }
      }
    });

    test('stage unlock ids exist in the unlock catalog', () {
      for (final track in achievementTracks) {
        for (final stage in track.stages) {
          if (stage.unlockId != null) {
            expect(
              achievementUnlockById(stage.unlockId!),
              isNotNull,
              reason: '${track.id}:${stage.target}',
            );
          }
          if (stage.badgeId != null) {
            // Badge rewards reuse the existing garden badges.
            final badges = resolveGardenBadges(
              const GardenGrowthStats(
                habitCount: 1,
                wateringDays: 1000,
                focusSessions: 99,
                focusMinutes: 100000,
                longestLearningStreakDays: 99,
                bestQuitCleanDays: 99,
              ),
            );
            expect(
              badges.map((b) => b.id),
              contains(stage.badgeId),
              reason: '${track.id}:${stage.target}',
            );
          }
        }
      }
    });

    test('nothing complete with no real activity', () {
      final state = resolveAchievements(const GardenGrowthStats());
      expect(state.completedStageCount, 0);
      expect(state.bonusXp, 0);
      expect(state.pendingCelebrations, isEmpty);
      // Defaults are owned from day one; earned cosmetics locked.
      expect(
        state.progress.isUnlocked(AchievementUnlockId.themeGarden),
        isTrue,
      );
      expect(state.progress.isUnlocked(AchievementUnlockId.frameLeaf), isTrue);
      expect(
        state.progress.isUnlocked(AchievementUnlockId.themeSunrise),
        isFalse,
      );
      expect(state.progress.isUnlocked(AchievementUnlockId.frameGold), isFalse);
    });
  });

  group('completion from real data', () {
    test('tasks track stages, next stage and remaining', () {
      final state = resolveAchievements(
        const GardenGrowthStats(completedTasks: 12),
      );
      final tasks = track(state, 'tasks');
      expect(tasks.completedStages.map((s) => s.target), [1, 10]);
      expect(tasks.nextStage?.target, 30);
      expect(tasks.remainingForNext, 18);
      expect(tasks.nextFraction, closeTo(2 / 20, 0.001));
      expect(tasks.bonusXp, 20 + 50);
      // 10 tasks unlocks the sunrise celebration theme.
      expect(
        state.progress.isUnlocked(AchievementUnlockId.themeSunrise),
        isTrue,
      );
    });

    test('streak, focus, learning, challenges and garden days', () {
      final state = resolveAchievements(
        const GardenGrowthStats(
          bestHabitStreakDays: 7,
          focusMinutes: 300,
          learningReviews: 50,
          completedChallenges: 1,
          activeDays: 14,
          wateringDays: 30,
        ),
      );
      expect(track(state, 'streak').completedStages, hasLength(2));
      expect(track(state, 'focus').completedStages, hasLength(3));
      expect(track(state, 'learning').completedStages, hasLength(3));
      expect(track(state, 'challenges').completedStages, hasLength(1));
      expect(track(state, 'garden-days').completedStages, hasLength(2));
      expect(track(state, 'watering').completedStages, hasLength(2));
      expect(state.progress.isUnlocked(AchievementUnlockId.frameGold), isTrue);
      expect(state.progress.isUnlocked(AchievementUnlockId.themeNight), isTrue);
      expect(state.progress.isUnlocked(AchievementUnlockId.frameStar), isTrue);
      expect(state.progress.isUnlocked(AchievementUnlockId.themeBloom), isTrue);
      expect(state.bonusXp, greaterThan(0));
    });

    test('closest track is the nearest next stage', () {
      final state = resolveAchievements(
        const GardenGrowthStats(completedTasks: 29, wateringDays: 1),
      );
      expect(state.closestTrack?.track.id, 'tasks');
      expect(state.closestTrack?.remainingForNext, 1);
    });

    test('negative aggregates clamp to zero progress', () {
      final state = resolveAchievements(
        const GardenGrowthStats(completedTasks: -5, focusMinutes: -100),
      );
      expect(state.completedStageCount, 0);
      expect(track(state, 'tasks').current, 0);
    });
  });

  group('never punitive — high-water mark', () {
    test('unlocks and bonus XP survive a metric dip', () {
      final earned = resolveAchievements(
        const GardenGrowthStats(completedTasks: 10, bestHabitStreakDays: 7),
      );
      expect(earned.bonusXp, 20 + 50 + 30 + 70);
      // Records corrected/deleted later: metrics fall to zero,
      // but stages, unlocks and bonus XP stay.
      final dipped = resolveAchievements(
        const GardenGrowthStats(),
        saved: earned.progress,
      );
      expect(track(dipped, 'tasks').completedStages, hasLength(2));
      expect(track(dipped, 'streak').completedStages, hasLength(2));
      expect(dipped.bonusXp, earned.bonusXp);
      expect(
        dipped.progress.isUnlocked(AchievementUnlockId.themeSunrise),
        isTrue,
      );
      expect(dipped.progress.isUnlocked(AchievementUnlockId.frameGold), isTrue);
      // No re-celebration for stages already unlocked.
      expect(dipped.pendingCelebrations, isEmpty);
    });

    test('bonus XP feeds the garden level and never lowers it', () {
      const stats = GardenGrowthStats(completedTasks: 10);
      final bonus = achievementBonusXp(stats);
      final level = resolveGardenLevel(stats.totalXp + bonus);
      expect(bonus, 70);
      expect(level.totalXp, 100 + 70);
      expect(level.current.level, 2); // جوانه
    });
  });

  group('celebrations', () {
    test('first sync celebrates at most one, rewards still granted', () {
      final state = resolveAchievements(
        const GardenGrowthStats(
          completedTasks: 30,
          wateringDays: 30,
          focusMinutes: 300,
        ),
      );
      expect(state.completedStageCount, greaterThan(3));
      expect(state.pendingCelebrations, hasLength(1));
      expect(state.bonusXp, greaterThan(0));
      // The others are marked seen, not queued for later dialogs.
      final again = resolveAchievements(
        const GardenGrowthStats(
          completedTasks: 30,
          wateringDays: 30,
          focusMinutes: 300,
        ),
        saved: state.progress,
      );
      expect(again.pendingCelebrations, isEmpty);
    });

    test('a newly crossed stage after init celebrates once', () {
      final first = resolveAchievements(
        const GardenGrowthStats(completedTasks: 1),
      );
      expect(first.pendingCelebrations, hasLength(1));
      final seen = first.progress.copyWith(
        seenCelebrationIds: {
          ...first.progress.seenCelebrationIds,
          first.pendingCelebrations.single.stageId,
        },
      );
      final next = resolveAchievements(
        const GardenGrowthStats(completedTasks: 10),
        saved: seen,
      );
      expect(next.pendingCelebrations, hasLength(1));
      expect(next.pendingCelebrations.single.stage.target, 10);
      expect(
        next.pendingCelebrations.single.dialogueFa,
        contains('ده کار تمیز'),
      );
      expect(next.pendingCelebrations.single.dialogueFa, contains('تو'));
    });
  });

  group('honest unlock selection', () {
    test('locked selection in saved prefs falls back to default', () {
      const saved = AchievementProgress(
        initialized: true,
        selectedThemeId: AchievementUnlockId.themeNight,
        selectedFrameId: 'no_such_frame',
      );
      final state = resolveAchievements(
        const GardenGrowthStats(),
        saved: saved,
      );
      expect(state.progress.selectedThemeId, AchievementUnlockId.themeGarden);
      expect(state.progress.selectedFrameId, AchievementUnlockId.frameLeaf);
    });

    test('controller refuses to equip a locked cosmetic', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = AchievementController(
        initial: const AchievementProgress(initialized: true),
      );
      expect(
        await controller.selectTheme(AchievementUnlockId.themeNight),
        isFalse,
      );
      expect(controller.state.selectedThemeId, AchievementUnlockId.themeGarden);
      expect(
        await controller.selectFrame(AchievementUnlockId.frameGold),
        isFalse,
      );
      // Default cosmetics are selectable.
      expect(
        await controller.selectTheme(AchievementUnlockId.themeGarden),
        isTrue,
      );
    });

    test('controller sync persists and reloads the high-water mark', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = AchievementController();
      await controller.ready;
      final resolved = await controller.syncWith(
        const GardenGrowthStats(completedTasks: 10),
      );
      expect(resolved.bonusXp, 70);
      final reloaded = await loadAchievementProgress();
      expect(reloaded.unlockedStageIds, contains('tasks:10'));
      expect(reloaded.bonusXpHighWater, 70);
      expect(reloaded.isUnlocked(AchievementUnlockId.themeSunrise), isTrue);
      // Now unlocked, the theme can be equipped and persists.
      expect(
        await controller.selectTheme(AchievementUnlockId.themeSunrise),
        isTrue,
      );
      expect(
        (await loadAchievementProgress()).selectedThemeId,
        AchievementUnlockId.themeSunrise,
      );
    });

    test('corrupt prefs derive from real records, never throw', () async {
      SharedPreferences.setMockInitialValues({
        achievementsPrefsKey: 'not json {',
      });
      final loaded = await loadAchievementProgress();
      expect(loaded.initialized, isFalse);
      expect(loaded.bonusXpHighWater, 0);
    });

    test('progress JSON round-trips', () {
      const progress = AchievementProgress(
        initialized: true,
        unlockedStageIds: {'tasks:1', 'tasks:10'},
        unlockedRewardIds: {AchievementUnlockId.themeSunrise},
        seenCelebrationIds: {'tasks:1'},
        bonusXpHighWater: 70,
        selectedThemeId: AchievementUnlockId.themeSunrise,
      );
      final back = AchievementProgress.fromJson(progress.toJson());
      expect(back.unlockedStageIds, progress.unlockedStageIds);
      expect(back.bonusXpHighWater, 70);
      expect(back.selectedThemeId, AchievementUnlockId.themeSunrise);
      expect(AchievementProgress.fromJson('junk').initialized, isFalse);
      expect(
        AchievementProgress.fromJson({'bonusXpHighWater': -9}).bonusXpHighWater,
        0,
      );
    });
  });
}
