import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/voice_plan/voice_plan_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Voice-planning goldens: listening + review, light + dark,
/// 390×844 (owner phone size). Seeded through the page's
/// debug-seed parameters — the same entry the kDebugMode web
/// demo uses; no fake data ships in the release path.
final _now = DateTime(2026, 12, 12, 10, 0);
// Owner-style dictation with fillers: the goldens must show
// rewritten titles («بیداری», «صبحانه», «جلسه با علی»,
// «باشگاه») with the small spoken original under each, all
// under one Jalali day header until دوشنبه is spoken.
const _seed =
    'فردا ساعت هشت می‌خوام صبح بیدار شم ساعت نه باید صبحانه بخورم '
    'ساعت ده جلسه دارم با علی دوشنبه باید برم باشگاه '
    'پس‌فردا مهمونی دارم';

Future<void> _loadFonts() async {
  for (final family in ['Pinar', 'Leila']) {
    final loader = FontLoader(family);
    var added = false;
    for (final path in [
      'assets/fonts/Pinar-Regular.ttf',
      'assets/fonts/Pinar-Medium.ttf',
      'assets/fonts/Pinar-SemiBold.ttf',
      'assets/fonts/Pinar-Bold.ttf',
      'assets/fonts/Leila-Light.ttf',
      'assets/fonts/Leila-Regular.ttf',
    ]) {
      if (!path.contains(family)) continue;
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
}

Future<void> _pumpSeeded(
  WidgetTester tester, {
  required bool dark,
  required VoicePlanSeedPhase phase,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await db.ensureReady();
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
  final tokens = dark ? GardenTokens.dark() : GardenTokens.light();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(prefs)),
        appDatabaseProvider.overrideWithValue(db),
      ],
      child: MaterialApp(
        locale: const Locale('fa', 'IR'),
        supportedLocales: const [Locale('fa', 'IR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: tokens.brightness,
          fontFamily: tokens.bodyFontFamily,
          extensions: [tokens],
          snackBarTheme: const SnackBarThemeData(
            behavior: SnackBarBehavior.floating,
          ),
        ),
        home: GardenEffectsScope(
          reduceMotion: true,
          performanceMode: PerformanceMode.on,
          particlesEnabled: false,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: VoicePlanPage(
              now: _now,
              seedTranscript: _seed,
              seedPhase: phase,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  // Phase 2: no character pose asset to precache; the
  // listening state is the mic orb + waveform only.
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 450)),
  );
  await tester.pump(const Duration(milliseconds: 450));
}

void main() {
  setUpAll(_loadFonts);

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('voice plan listening $mode golden', (tester) async {
      await _pumpSeeded(
        tester,
        dark: dark,
        phase: VoicePlanSeedPhase.listening,
      );
      await expectLater(
        find.byType(VoicePlanPage),
        matchesGoldenFile('goldens/voice_plan_listening_$mode.png'),
      );
    });
    testWidgets('voice plan review $mode golden', (tester) async {
      await _pumpSeeded(tester, dark: dark, phase: VoicePlanSeedPhase.review);
      await expectLater(
        find.byType(VoicePlanPage),
        matchesGoldenFile('goldens/voice_plan_review_$mode.png'),
      );
    });
  }
}
