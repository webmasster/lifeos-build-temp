import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/features/achievements/achievement_models.dart';
import 'package:personal_life_os/features/achievements/achievement_store.dart';
import 'package:personal_life_os/features/achievements/achievements_page.dart';
import 'package:personal_life_os/features/character/character_model.dart';
import 'package:personal_life_os/features/character/character_tts.dart';
import 'package:personal_life_os/features/garden_growth/garden_growth_widgets.dart';
import 'package:personal_life_os/features/garden_growth/garden_xp.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Achievements page: real-data tracks, stage path, honest
/// locked unlockables, character celebration + spoken dialogue.
Future<void> _loadFonts() async {
  Future<void> loadFamily(String family, List<String> paths) async {
    final loader = FontLoader(family);
    var added = false;
    for (final path in paths) {
      final file = File(path);
      if (file.existsSync()) {
        loader.addFont(
          file.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
        );
        added = true;
      }
    }
    if (added) await loader.load();
  }

  await loadFamily('Pinar', [
    'assets/fonts/Pinar-Regular.ttf',
    'assets/fonts/Pinar-Medium.ttf',
    'assets/fonts/Pinar-SemiBold.ttf',
    'assets/fonts/Pinar-Bold.ttf',
  ]);
  await loadFamily('Vazirmatn', [
    'assets/fonts/Vazirmatn-Regular.ttf',
    'assets/fonts/Vazirmatn-Bold.ttf',
  ]);
}

const _stats = GardenGrowthStats(
  completedTasks: 12,
  habitCount: 2,
  wateringDays: 9,
  bestHabitStreakDays: 5,
  focusSessions: 4,
  focusMinutes: 130,
  learningReviews: 8,
  activeDays: 11,
  completedChallenges: 0,
);

GardenGrowthState _growth(AchievementProgress saved) {
  final resolved = resolveAchievements(_stats, saved: saved);
  return GardenGrowthState(
    stats: _stats,
    level: resolveGardenLevel(_stats.totalXp + resolved.bonusXp),
    badges: resolveGardenBadges(_stats),
    seenBadgeIds: const {},
    bonusXp: resolved.bonusXp,
    achievements: resolved,
  );
}

Widget _harness(AchievementProgress saved) {
  final tokens = GardenTokens.light();
  return ProviderScope(
    overrides: [
      gardenGrowthProvider.overrideWith((ref) async => _growth(saved)),
      achievementControllerProvider.overrideWith(
        (ref) => AchievementController(initial: saved),
      ),
      characterProvider.overrideWith(
        (ref) => CharacterController(initial: const CharacterConfig()),
      ),
      characterTtsProvider.overrideWithValue(
        const NoopCharacterTts(available: true),
      ),
    ],
    child: MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        fontFamily: tokens.bodyFontFamily,
        extensions: [tokens],
      ),
      // Scope above the Navigator so dialogs inherit reduce-motion
      // too (same placement as the real app shell).
      builder: (context, child) => GardenEffectsScope(
        reduceMotion: true,
        performanceMode: PerformanceMode.on,
        particlesEnabled: false,
        child: child!,
      ),
      home: const AchievementsPage(),
    ),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(_loadFonts);

  void phoneSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('page shows tracks, next step, badges and locked unlocks', (
    tester,
  ) async {
    phoneSurface(tester);
    SharedPreferences.setMockInitialValues({});
    // Initialized + everything seen: no celebration dialog here.
    final saved = resolveAchievements(_stats).progress.copyWith(
      seenCelebrationIds: resolveAchievements(_stats).progress.unlockedStageIds,
    );
    await tester.pumpWidget(_harness(saved));
    await tester.pumpAndSettle();

    expect(find.text('دستاوردهای باغ'), findsOneWidget);
    expect(find.text('قدم بعدی تو'), findsOneWidget);
    expect(find.text('مسیر کارها'), findsOneWidget);
    expect(find.text('مسیر آبیاری'), findsOneWidget);
    expect(find.textContaining('تا «ده کار تمیز»'), findsNothing);
    // 12 tasks: sunrise theme unlocked, night theme still locked.
    await tester.scrollUntilVisible(
      find.text('جشن شب باغ'),
      400,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    expect(find.text('جشن طلوع'), findsOneWidget);
    expect(find.text('جشن شب باغ'), findsOneWidget);
    expect(find.text('قفل'), findsWidgets);

    // Tapping a locked unlock explains honestly, equips nothing.
    await tester.tap(find.text('جشن شب باغ'));
    await tester.pumpAndSettle();
    expect(find.textContaining('هنوز قفله'), findsOneWidget);
  });

  testWidgets('new stage celebrates with character and spoken dialogue', (
    tester,
  ) async {
    phoneSurface(tester);
    SharedPreferences.setMockInitialValues({});
    NoopCharacterTts.spoken.clear();
    // Initialized with only the first task stage unlocked/seen;
    // current data crosses more stages -> celebration owed.
    const saved = AchievementProgress(
      initialized: true,
      unlockedStageIds: {'tasks:1'},
      seenCelebrationIds: {'tasks:1'},
      bonusXpHighWater: 20,
    );
    await tester.pumpWidget(_harness(saved));
    await tester.pumpAndSettle();

    expect(find.textContaining('تموم شد!'), findsOneWidget);
    expect(find.textContaining('آفرین به تو!'), findsOneWidget);
    expect(find.textContaining('امتیاز رشد'), findsWidgets);
    expect(NoopCharacterTts.spoken, isNotEmpty);
    expect(NoopCharacterTts.spoken.first, contains('آفرین به تو!'));

    // Several stages were crossed at once; each celebrates in
    // turn and is marked seen.
    for (var i = 0; i < 8 && find.text('عالیه').evaluate().isNotEmpty; i++) {
      await tester.tap(find.text('عالیه'));
      await tester.pumpAndSettle();
    }
    expect(find.text('عالیه'), findsNothing);
    expect(NoopCharacterTts.spoken.length, greaterThan(1));
  });

  testWidgets('achievements page golden (phone, light, RTL)', (tester) async {
    phoneSurface(tester);
    SharedPreferences.setMockInitialValues({});
    final saved = resolveAchievements(_stats).progress.copyWith(
      seenCelebrationIds: resolveAchievements(_stats).progress.unlockedStageIds,
    );
    await tester.pumpWidget(_harness(saved));
    await tester.pumpAndSettle();
    // Let clay image decodes land before capturing (fake-async
    // pumpAndSettle alone can snapshot half-decoded art).
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(AchievementsPage),
      matchesGoldenFile('goldens/achievements_page.png'),
    );
  });
}
