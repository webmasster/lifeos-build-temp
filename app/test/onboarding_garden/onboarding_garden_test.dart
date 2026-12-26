import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart'
    show BlackPillButton;
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/onboarding/onboarding_gate.dart';
import 'package:personal_life_os/features/onboarding/onboarding_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Living Garden onboarding (Step 4b + Track A2 personalization):
/// 6 BreakoutHero screens (garden, habits, focus, name/times,
/// modules, first seed), first-seed creation on the last screen,
/// honest skip, unchanged `onboarding_seen` gate semantics,
/// reduce-motion / 200% text. Personalization behaviour itself
/// is covered in test/personalization/.
Widget _harness(
  Widget child, {
  Brightness brightness = Brightness.light,
  double textScale = 1,
  bool reduceMotion = false,
  bool withDatabase = false,
}) {
  final tokens = brightness == Brightness.dark
      ? GardenTokens.dark()
      : GardenTokens.light();
  return ProviderScope(
    overrides: [
      // Entry flow watches the Google controller, which needs
      // the database provider main() normally overrides.
      if (withDatabase)
        appDatabaseProvider.overrideWithValue(
          AppDatabase.forTesting(NativeDatabase.memory()),
        ),
    ],
    child: MaterialApp(
      // Persian intent: pin fa so routes/sheets inherit RTL.
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        brightness: brightness,
        fontFamily: tokens.bodyFontFamily,
        extensions: [tokens],
      ),
      home: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
            disableAnimations: reduceMotion,
          ),
          child: Directionality(textDirection: TextDirection.rtl, child: child),
        ),
      ),
    ),
  );
}

Future<void> _pumpPage(
  WidgetTester tester, {
  required VoidCallback onFinished,
  Future<void> Function({required String title, required bool isHabit})?
  onPlantSeed,
  double textScale = 1,
  bool reduceMotion = false,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    _harness(
      OnboardingPage(onFinished: onFinished, onPlantSeed: onPlantSeed),
      textScale: textScale,
      reduceMotion: reduceMotion,
      brightness: brightness,
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _toLastPage(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.tap(find.text('بعدی'));
    await tester.pumpAndSettle();
  }
}

void main() {
  group('garden onboarding flow', () {
    testWidgets('six screens, indicator semantics, next/back are real', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await _pumpPage(tester, onFinished: () {});

      expect(find.text('روزت از همین‌جا مرتب می‌شه'), findsOneWidget);
      expect(find.bySemanticsLabel('صفحهٔ ۱ از ۶'), findsOneWidget);
      expect(find.text('قبلی'), findsNothing);

      await tester.tap(find.text('بعدی'));
      await tester.pumpAndSettle();
      expect(find.text('هر عادت، یک گیاه'), findsOneWidget);
      expect(find.bySemanticsLabel('صفحهٔ ۲ از ۶'), findsOneWidget);

      await tester.tap(find.text('قبلی'));
      await tester.pumpAndSettle();
      expect(find.text('روزت از همین‌جا مرتب می‌شه'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('skip finishes immediately and plants nothing', (tester) async {
      var finished = 0;
      var planted = 0;
      await _pumpPage(
        tester,
        onFinished: () => finished++,
        onPlantSeed: ({required title, required isHabit}) async => planted++,
      );
      await tester.tap(find.text('رد کردن'));
      await tester.pumpAndSettle();
      expect(finished, 1);
      expect(planted, 0);
    });

    testWidgets('last screen plants a real habit seed, then enters garden', (
      tester,
    ) async {
      var finished = 0;
      String? seedTitle;
      bool? seedIsHabit;
      await _pumpPage(
        tester,
        onFinished: () => finished++,
        onPlantSeed: ({required title, required isHabit}) async {
          seedTitle = title;
          seedIsHabit = isHabit;
        },
      );
      await _toLastPage(tester);
      expect(find.text('اولین دانه‌ت رو بکار'), findsOneWidget);

      // Empty seed: honest validation, no finish, no creation.
      await tester.tap(find.text('کاشتن دانه'));
      await tester.pumpAndSettle();
      expect(find.textContaining('اسم عادتت را بنویس'), findsOneWidget);
      expect(seedTitle, isNull);
      expect(finished, 0);

      await tester.ensureVisible(find.byType(TextField));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'پیاده‌روی صبحگاهی');
      await tester.tap(find.text('کاشتن دانه'));
      await tester.pumpAndSettle();
      expect(seedTitle, 'پیاده‌روی صبحگاهی');
      expect(seedIsHabit, isTrue);
      expect(find.text('دانه‌ات کاشته شد'), findsOneWidget);
      expect(finished, 0);

      await tester.tap(find.text('شروع کنم'));
      await tester.pumpAndSettle();
      expect(finished, 1);
    });

    testWidgets('task seed via kind switch + suggestion chip', (tester) async {
      String? seedTitle;
      bool? seedIsHabit;
      await _pumpPage(
        tester,
        onFinished: () {},
        onPlantSeed: ({required title, required isHabit}) async {
          seedTitle = title;
          seedIsHabit = isHabit;
        },
      );
      await _toLastPage(tester);
      await tester.ensureVisible(find.text('یک کار'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('یک کار'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('مرتب‌کردن میز کار'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('مرتب‌کردن میز کار'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('کاشتن دانه'));
      await tester.pumpAndSettle();
      expect(seedTitle, 'مرتب‌کردن میز کار');
      expect(seedIsHabit, isFalse);
    });

    testWidgets('plant failure stays, explains, skip-without-seed works', (
      tester,
    ) async {
      var finished = 0;
      await _pumpPage(
        tester,
        onFinished: () => finished++,
        onPlantSeed: ({required title, required isHabit}) async =>
            throw StateError('db unavailable'),
      );
      await _toLastPage(tester);
      await tester.ensureVisible(find.byType(TextField));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'دویدن');
      await tester.tap(find.text('کاشتن دانه'));
      await tester.pumpAndSettle();
      expect(find.textContaining('کاشتن دانه نشد'), findsOneWidget);
      expect(finished, 0);

      await tester.tap(find.text('فعلاً بدون دانه شروع می‌کنم'));
      await tester.pumpAndSettle();
      expect(finished, 1);
    });

    testWidgets('200% text + reduce motion: no overflow, targets >= 48dp', (
      tester,
    ) async {
      await _pumpPage(
        tester,
        onFinished: () {},
        textScale: 2,
        reduceMotion: true,
        brightness: Brightness.dark,
      );
      expect(tester.takeException(), isNull);
      final nextSize = tester.getSize(
        find.ancestor(
          of: find.text('بعدی'),
          matching: find.byType(BlackPillButton),
        ),
      );
      expect(nextSize.height, greaterThanOrEqualTo(48));
      final skipSize = tester.getSize(
        find.ancestor(
          of: find.text('رد کردن'),
          matching: find.byType(TextButton),
        ),
      );
      expect(skipSize.height, greaterThanOrEqualTo(48));

      // Reduce-motion navigation jumps instantly to the seed form.
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.text('بعدی'));
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(find.text('کاشتن دانه'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('onboarding_seen gate semantics (entry flow)', () {
    testWidgets('first run shows entry; new user skip sets the flag', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _harness(
          const OnboardingGate(child: Text('خانهٔ باغ')),
          withDatabase: true,
        ),
      );
      await tester.pump(const Duration(milliseconds: 2600));
      expect(find.text('حساب دارم'), findsOneWidget);
      expect(find.text('کاربر جدید هستم'), findsOneWidget);
      expect(find.text('خانهٔ باغ'), findsNothing);

      await tester.tap(find.text('کاربر جدید هستم'));
      await tester.pump(const Duration(milliseconds: 400));
      // Phase 2: new users go to garden onboarding directly —
      // no character builder or character tutorial any more.
      expect(find.text('روزت از همین‌جا مرتب می‌شه'), findsOneWidget);
      await tester.tap(find.text('رد کردن'));
      await tester.pump(const Duration(milliseconds: 1200));
      expect(find.text('خانهٔ باغ'), findsOneWidget);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getBool(onboardingSeenKey), isTrue);
      expect(onboardingSeenKey, 'onboarding_seen');
    });

    testWidgets('returning user goes straight to the app', (tester) async {
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      await tester.pumpWidget(
        _harness(
          const OnboardingGate(child: Text('خانهٔ باغ')),
          withDatabase: true,
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('خانهٔ باغ'), findsOneWidget);
      expect(find.text('رد کردن'), findsNothing);
    });
  });
}
