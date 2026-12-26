import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/coach/capacity.dart';
import 'package:personal_life_os/core/coach/coach_thresholds.dart';
import 'package:personal_life_os/core/personalization/personalization.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/hubs/garden_hubs.dart';
import 'package:personal_life_os/features/onboarding/onboarding_page.dart';
import 'package:personal_life_os/features/onboarding/personalization_page.dart';
import 'package:personal_life_os/features/onboarding/personalization_prompt.dart';
import 'package:personal_life_os/features/profile/profile_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Onboarding personalization (Track A2): module parse/order,
/// persistence, coach-capacity wiring through the profile row,
/// onboarding steps, one-time prompt, hub visibility.
Widget _harness(Widget child, {List<Override> overrides = const []}) {
  final tokens = GardenTokens.light();
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: tokens.bodyFontFamily,
        extensions: [tokens],
      ),
      home: Directionality(textDirection: TextDirection.rtl, child: child),
    ),
  );
}

void main() {
  group('module parse and hub order (pure)', () {
    test('absent storage means every module, default order', () {
      expect(parseEnabledModules(null), GardenModule.defaultOrder);
    });

    test('unknown ids dropped, duplicates removed, order kept', () {
      expect(parseEnabledModules(['learning', 'bogus', 'tasks', 'learning']), [
        GardenModule.learning,
        GardenModule.tasks,
      ]);
      expect(parseEnabledModules([]), isEmpty);
    });

    test('orderHubCards: pick order wins, always-cards keep slot', () {
      final items = <({GardenModule? module, String card})>[
        (module: GardenModule.tasks, card: 'tasks'),
        (module: null, card: 'calendar'),
        (module: GardenModule.goals, card: 'goals'),
        (module: GardenModule.focus, card: 'focus'),
      ];
      expect(
        orderHubCards(items, [
          GardenModule.focus,
          GardenModule.goals,
          GardenModule.tasks,
        ]),
        ['focus', 'calendar', 'goals', 'tasks'],
      );
      expect(orderHubCards(items, GardenModule.defaultOrder), [
        'tasks',
        'calendar',
        'goals',
        'focus',
      ]);
    });
  });

  group('persistence and coach capacity', () {
    TestWidgetsFlutterBinding.ensureInitialized();

    test('controller persists modules, done and prompt flags', () async {
      SharedPreferences.setMockInitialValues({});
      final controller = PersonalizationController();
      await controller.ensureLoaded();
      expect(controller.state.enabledModules, GardenModule.defaultOrder);
      expect(controller.state.done, isFalse);

      await controller.setEnabledModules([
        GardenModule.learning,
        GardenModule.fitness,
      ]);
      await controller.markDone();

      final reloaded = PersonalizationController();
      await reloaded.ensureLoaded();
      expect(reloaded.state.enabledModules, [
        GardenModule.learning,
        GardenModule.fitness,
      ]);
      expect(reloaded.state.done, isTrue);
      expect(reloaded.state.promptSeen, isTrue);
    });

    test('apply writes profile; coach capacity uses the new times', () async {
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      final controller = PersonalizationController();
      await controller.ensureLoaded();

      final error = await applyPersonalization(
        db: db,
        controller: controller,
        name: 'سارا',
        wake: const TimeOfDay(hour: 5, minute: 30),
        sleep: const TimeOfDay(hour: 23, minute: 30),
        modules: const [GardenModule.learning],
      );
      expect(error, isNull);

      final profile = await ProfileRepository(db).load();
      expect(profile.displayName, 'سارا');
      expect(profile.wakeTime, const TimeOfDay(hour: 5, minute: 30));
      expect(profile.sleepTime, const TimeOfDay(hour: 23, minute: 30));

      // The exact call the coach controllers make, now fed by the
      // personalised profile instead of the 07:00/23:00 defaults:
      // 18h waking vs 16h, so capacity grows.
      const thresholds = CoachThresholds();
      final personalised = dailyCapacityMinutes(
        wakeTime: formatHHmm(profile.wakeTime),
        sleepTime: formatHHmm(profile.sleepTime),
        thresholds: thresholds,
      );
      final defaults = dailyCapacityMinutes(
        wakeTime: '07:00',
        sleepTime: '23:00',
        thresholds: thresholds,
      );
      expect(personalised, greaterThan(defaults));
      expect(controller.state.done, isTrue);
    });

    test('empty name keeps existing; equal times are rejected', () async {
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      final controller = PersonalizationController();
      await controller.ensureLoaded();

      await applyPersonalization(
        db: db,
        controller: controller,
        name: 'سارا',
        wake: const TimeOfDay(hour: 6, minute: 0),
        sleep: const TimeOfDay(hour: 22, minute: 0),
        modules: GardenModule.defaultOrder,
      );
      final error = await applyPersonalization(
        db: db,
        controller: controller,
        name: '',
        wake: const TimeOfDay(hour: 7, minute: 0),
        sleep: const TimeOfDay(hour: 7, minute: 0),
        modules: GardenModule.defaultOrder,
      );
      expect(error, isNotNull);
      final profile = await ProfileRepository(db).load();
      expect(profile.displayName, 'سارا');
      expect(profile.wakeTime, const TimeOfDay(hour: 6, minute: 0));
    });
  });

  group('onboarding personalization steps', () {
    Future<void> pumpOnboarding(
      WidgetTester tester, {
      required Future<void> Function({
        required String name,
        required TimeOfDay wake,
        required TimeOfDay sleep,
        required List<GardenModule> modules,
      })
      onSave,
    }) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _harness(
          OnboardingPage(
            onFinished: () {},
            onPlantSeed: ({required title, required isHabit}) async {},
            onSavePersonalization: onSave,
          ),
        ),
      );
      await tester.pumpAndSettle();
    }

    Future<void> next(WidgetTester tester) async {
      await tester.tap(find.text('بعدی'));
      await tester.pumpAndSettle();
    }

    testWidgets('name + module picks are saved before the seed step', (
      tester,
    ) async {
      String? savedName;
      List<GardenModule>? savedModules;
      await pumpOnboarding(
        tester,
        onSave:
            ({
              required name,
              required wake,
              required sleep,
              required modules,
            }) async {
              savedName = name;
              savedModules = modules;
            },
      );
      await next(tester);
      await next(tester);
      await next(tester);
      expect(find.text('فضای رشد رو به اسم خودت کن'), findsOneWidget);
      await tester.ensureVisible(find.byType(TextField).first);
      await tester.enterText(find.byType(TextField).first, 'سارا');
      await next(tester);
      expect(find.text('کدوم بخش‌ها برات مهم‌ترن؟'), findsOneWidget);
      await tester.ensureVisible(find.text('ترک عادت'));
      await tester.tap(find.text('ترک عادت'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('یادگیری'));
      await tester.tap(find.text('یادگیری'));
      await tester.pumpAndSettle();
      await next(tester);
      expect(find.text('اولین دانه‌ت رو بکار'), findsOneWidget);
      expect(savedName, 'سارا');
      expect(savedModules, isNot(contains(GardenModule.quit)));
      expect(savedModules, isNot(contains(GardenModule.learning)));
      expect(savedModules, contains(GardenModule.fitness));
    });

    testWidgets('skipping a step resets it to defaults', (tester) async {
      String? savedName;
      List<GardenModule>? savedModules;
      await pumpOnboarding(
        tester,
        onSave:
            ({
              required name,
              required wake,
              required sleep,
              required modules,
            }) async {
              savedName = name;
              savedModules = modules;
            },
      );
      await next(tester);
      await next(tester);
      await next(tester);
      await tester.ensureVisible(find.byType(TextField).first);
      await tester.enterText(find.byType(TextField).first, 'سارا');
      await tester.tap(find.text('رد کردن این مرحله'));
      await tester.pumpAndSettle();
      expect(find.text('کدوم بخش‌ها برات مهم‌ترن؟'), findsOneWidget);
      await tester.tap(find.text('رد کردن این مرحله'));
      await tester.pumpAndSettle();
      expect(find.text('اولین دانه‌ت رو بکار'), findsOneWidget);
      expect(savedName, '');
      expect(savedModules, GardenModule.defaultOrder);
    });
  });

  group('existing-user prompt and settings entry', () {
    testWidgets('prompt shows once for existing users, dismissible', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      final controller = PersonalizationController(
        initial: const PersonalizationState(loaded: true),
      );
      await tester.pumpWidget(
        _harness(
          const Scaffold(body: PersonalizationPrompt()),
          overrides: [
            personalizationProvider.overrideWith((ref) => controller),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('باغت رو شخصی‌سازی کن'), findsOneWidget);
      expect(controller.state.promptSeen, isTrue);

      await tester.tap(find.text('بعداً'));
      await tester.pumpAndSettle();
      expect(find.text('باغت رو شخصی‌سازی کن'), findsNothing);

      // Next settings visit: never again.
      await tester.pumpWidget(
        _harness(
          const Scaffold(body: PersonalizationPrompt()),
          overrides: [
            personalizationProvider.overrideWith((ref) => controller),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('باغت رو شخصی‌سازی کن'), findsNothing);
    });

    testWidgets('no prompt after personalization is done', (tester) async {
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      final controller = PersonalizationController(
        initial: const PersonalizationState(
          loaded: true,
          done: true,
          promptSeen: true,
        ),
      );
      await tester.pumpWidget(
        _harness(
          const Scaffold(body: PersonalizationPrompt()),
          overrides: [
            personalizationProvider.overrideWith((ref) => controller),
          ],
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('باغت رو شخصی‌سازی کن'), findsNothing);
    });
  });

  group('hub visibility', () {
    Future<void> pumpHealth(
      WidgetTester tester,
      List<GardenModule> enabled,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        _harness(
          const Scaffold(body: HealthHubPage()),
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            personalizationProvider.overrideWith(
              (ref) => PersonalizationController(
                initial: PersonalizationState(
                  enabledModules: enabled,
                  loaded: true,
                  done: true,
                  promptSeen: true,
                ),
              ),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();
    }

    testWidgets('deselected fitness hides, nutrition stays', (tester) async {
      await pumpHealth(tester, const [GardenModule.nutrition]);
      // Clay tile + destination card both carry the label (v6).
      expect(find.text('تغذیه'), findsWidgets);
      expect(find.text('ورزش'), findsNothing);
    });

    testWidgets('both deselected: honest empty state with way back', (
      tester,
    ) async {
      await pumpHealth(tester, const []);
      expect(find.text('بخش‌های سلامت پنهانن'), findsOneWidget);
      expect(find.text('ورزش'), findsNothing);
      expect(find.text('تغذیه'), findsNothing);
    });
  });
}
