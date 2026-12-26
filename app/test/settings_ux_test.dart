import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/billing/entitlement_controller.dart';
import 'package:personal_life_os/core/billing/license_cache.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/features/premium/paywall_page.dart';
import 'package:personal_life_os/features/premium/premium_settings_section.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/premium/trial_reminder.dart';
import 'package:personal_life_os/features/profile/my_profile_page.dart';
import 'package:personal_life_os/features/settings/settings_page.dart';
import 'package:drift/native.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'billing/fake_billing_repository.dart';

Future<void> _loadFonts() async {
  for (final (family, paths) in [
    (
      'Pinar',
      [
        'assets/fonts/Pinar-Regular.ttf',
        'assets/fonts/Pinar-Medium.ttf',
        'assets/fonts/Pinar-SemiBold.ttf',
        'assets/fonts/Pinar-Bold.ttf',
      ],
    ),
    (
      'Vazirmatn',
      ['assets/fonts/Vazirmatn-Regular.ttf', 'assets/fonts/Vazirmatn-Bold.ttf'],
    ),
  ]) {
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
}

void main() {
  setUpAll(_loadFonts);
  group('trial reminder decision', () {
    final start = DateTime(2026, 12, 1, 9);
    TrialReminderKind? decide({
      required DateTime now,
      bool paid = false,
      bool seen = true,
      int? endingShown,
      int? expiredShown,
      DateTime? trialStart,
    }) => decideTrialReminder(
      trialStartedAt: trialStart ?? start,
      now: now,
      hasPaidAccess: paid,
      onboardingSeen: seen,
      endingSoonShownFor: endingShown,
      expiredShownFor: expiredShown,
    );

    test('silent while more than 2 days remain', () {
      expect(decide(now: start.add(const Duration(days: 4))), isNull);
    });

    test('ending-soon at exactly 2 days and at 1 day left', () {
      expect(
        decide(now: start.add(const Duration(days: 5))),
        TrialReminderKind.endingSoon,
      );
      expect(
        decide(now: start.add(const Duration(days: 6, hours: 12))),
        TrialReminderKind.endingSoon,
      );
    });

    test('once per threshold: shown marker silences repeats', () {
      final key = start.millisecondsSinceEpoch;
      expect(
        decide(now: start.add(const Duration(days: 6)), endingShown: key),
        isNull,
      );
      expect(
        decide(now: start.add(const Duration(days: 8)), expiredShown: key),
        isNull,
      );
    });

    test('expired once, fresh window only', () {
      expect(
        decide(now: start.add(const Duration(days: 7, hours: 1))),
        TrialReminderKind.expired,
      );
      expect(decide(now: start.add(const Duration(days: 30))), isNull);
    });

    test('never first run, never paid, never without trial', () {
      final soon = start.add(const Duration(days: 6));
      expect(decide(now: soon, seen: false), isNull);
      expect(decide(now: soon, paid: true), isNull);
      expect(
        decideTrialReminder(
          trialStartedAt: null,
          now: soon,
          hasPaidAccess: false,
          onboardingSeen: true,
        ),
        isNull,
      );
    });
  });

  Widget wrap(Widget child, {LicenseRecord? initial, ThemeData? theme}) {
    return ProviderScope(
      overrides: [
        licenseStoreProvider.overrideWithValue(InMemoryLicenseStore()),
        billingRepositoryProvider.overrideWithValue(FakeBillingRepository()),
        initialLicenseRecordProvider.overrideWithValue(
          initial ?? const LicenseRecord(epochChecked: true),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        locale: const Locale('fa', 'IR'),
        theme: theme ?? AppTheme.light,
        home: GardenEffectsScope(
          reduceMotion: true,
          performanceMode: PerformanceMode.on,
          particlesEnabled: false,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(body: child),
          ),
        ),
      ),
    );
  }

  testWidgets('settings premium row: one tap reaches the paywall', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(wrap(const PremiumSettingsSection()));
    await tester.pumpAndSettle();

    expect(find.text('پریمیوم مدیریت زندگی'), findsOneWidget);
    expect(find.textContaining('نسخهٔ رایگان'), findsOneWidget);
    // Decluttered: no per-feature upsell rows in settings.
    expect(find.text('تم‌های اضافه'), findsNothing);
    expect(find.text('ویجت روی صفحهٔ اصلی'), findsNothing);
    // Restore stays visible.
    expect(find.text('بازیابی خرید'), findsOneWidget);

    await tester.tap(find.text('پریمیوم مدیریت زندگی'));
    await tester.pumpAndSettle();
    expect(find.byType(PaywallPage), findsOneWidget);
    expect(find.textContaining('۹۹۰٬۰۰۰'), findsWidgets);
    expect(find.text('فعلاً نه'), findsOneWidget);
  });

  testWidgets('trial sheet: upgrade and equal dismiss', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    var upgraded = false;
    var dismissed = false;
    await tester.pumpWidget(
      wrap(
        TrialReminderSheet(
          kind: TrialReminderKind.endingSoon,
          daysLeft: 2,
          onUpgrade: () => upgraded = true,
          onDismiss: () => dismissed = true,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('داره تموم می‌شه'), findsOneWidget);
    expect(find.textContaining('۲ روز'), findsOneWidget);

    final upgrade = tester.getSize(find.text('ارتقا بده'));
    final dismiss = tester.getSize(find.text('فعلاً نه'));
    expect(upgrade.height, dismiss.height);

    await tester.tap(find.text('فعلاً نه'));
    expect(dismissed, isTrue);
    await tester.tap(find.text('ارتقا بده'));
    expect(upgraded, isTrue);
  });

  testWidgets('expired sheet keeps data-safety promise', (tester) async {
    await tester.pumpWidget(
      wrap(
        TrialReminderSheet(
          kind: TrialReminderKind.expired,
          daysLeft: null,
          onUpgrade: () {},
          onDismiss: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('چیزی قفل یا حذف نشده'), findsOneWidget);
  });

  for (final (name, theme) in [
    ('light', AppTheme.light),
    ('dark', AppTheme.dark),
  ]) {
    testWidgets('trial sheet + premium row golden $name', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        wrap(
          ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const PremiumSettingsSection(),
              const SizedBox(height: 24),
              TrialReminderSheet(
                kind: TrialReminderKind.endingSoon,
                daysLeft: 2,
                onUpgrade: () {},
                onDismiss: () {},
              ),
            ],
          ),
          theme: theme,
        ),
      );
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/settings_ux_$name.png'),
      );
    });

    testWidgets('settings page golden $name', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(
              SettingsRepository(prefs),
            ),
            appDatabaseProvider.overrideWithValue(db),
            licenseStoreProvider.overrideWithValue(InMemoryLicenseStore()),
            billingRepositoryProvider.overrideWithValue(
              FakeBillingRepository(),
            ),
            initialLicenseRecordProvider.overrideWithValue(
              const LicenseRecord(epochChecked: true),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('fa', 'IR'),
            theme: theme,
            home: const GardenEffectsScope(
              reduceMotion: true,
              performanceMode: PerformanceMode.on,
              particlesEnabled: false,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Scaffold(body: SettingsPage()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // IA (2026-12-15): account + subscription moved to
      // «پروفایل من», backup section removed — settings is
      // just settings, appearance first.
      expect(find.text('حساب و اشتراک'), findsNothing);
      expect(find.text('پریمیوم مدیریت زندگی'), findsNothing);
      expect(find.textContaining('پشتیبان'), findsNothing);
      expect(find.text('ظاهر'), findsOneWidget);
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/settings_page_$name.png'),
      );
    });

    testWidgets('my profile page golden $name', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(
              SettingsRepository(prefs),
            ),
            appDatabaseProvider.overrideWithValue(db),
            licenseStoreProvider.overrideWithValue(InMemoryLicenseStore()),
            billingRepositoryProvider.overrideWithValue(
              FakeBillingRepository(),
            ),
            initialLicenseRecordProvider.overrideWithValue(
              const LicenseRecord(epochChecked: true),
            ),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('fa', 'IR'),
            theme: theme,
            home: const GardenEffectsScope(
              reduceMotion: true,
              performanceMode: PerformanceMode.on,
              particlesEnabled: false,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Scaffold(body: MyProfilePage()),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // One page: identity header, destination rows,
      // subscription — no inner tabs, no backup UI.
      expect(find.text('پروفایل من'), findsOneWidget);
      expect(find.text('ورود با گوگل'), findsOneWidget);
      expect(find.text('یادگیری'), findsOneWidget);
      expect(find.text('مربی'), findsOneWidget);
      expect(find.text('تنظیمات'), findsOneWidget);
      expect(find.text('اشتراک'), findsOneWidget);
      expect(find.textContaining('پشتیبان'), findsNothing);
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/my_profile_page_$name.png'),
      );
    });
  }
}
