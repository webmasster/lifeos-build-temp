import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/billing/entitlement_controller.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart'
    show BlackPillButton;
import 'package:personal_life_os/core/billing/license_cache.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/features/premium/paywall_page.dart';
import 'package:personal_life_os/features/premium/premium_gate.dart';

import 'fake_billing_repository.dart';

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
  await loadFamily('Leila', [
    'assets/fonts/Leila-Light.ttf',
    'assets/fonts/Leila-Regular.ttf',
  ]);
  await loadFamily('Vazirmatn', [
    'assets/fonts/Vazirmatn-Regular.ttf',
    'assets/fonts/Vazirmatn-Bold.ttf',
  ]);
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    final candidate =
        '${dir.path}/artifacts/material_fonts/MaterialIcons-Regular.otf';
    if (File(candidate).existsSync()) {
      await loadFamily('MaterialIcons', [candidate]);
      break;
    }
    dir = dir.parent;
  }
}

Widget _paywall({
  required ThemeData theme,
  LicenseRecord initial = const LicenseRecord(epochChecked: true),
  FakeBillingRepository? billing,
}) {
  return ProviderScope(
    overrides: [
      licenseStoreProvider.overrideWithValue(InMemoryLicenseStore()),
      billingRepositoryProvider.overrideWithValue(
        billing ?? FakeBillingRepository(),
      ),
      initialLicenseRecordProvider.overrideWithValue(initial),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: theme,
      home: const GardenEffectsScope(
        reduceMotion: true,
        performanceMode: PerformanceMode.on,
        particlesEnabled: false,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: PaywallPage(trigger: PaywallTrigger.habitCap),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  testWidgets('paywall shows all plans, prices and respectful exit', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_paywall(theme: AppTheme.light));
    await tester.pumpAndSettle();

    expect(find.text('برنامه‌ات داره کامل‌تر می‌شه'), findsOneWidget);
    expect(find.text('سالانه'), findsOneWidget);
    expect(find.text('شش‌ماهه'), findsOneWidget);
    expect(find.text('ماهانه'), findsOneWidget);
    // Exactly three plans (owner order 2026-12-26): no lifetime.
    expect(find.text('مادام‌العمر'), findsNothing);
    expect(find.textContaining('۹۹۰٬۰۰۰'), findsWidgets);
    expect(find.textContaining('۵۹۰٬۰۰۰'), findsWidgets);
    expect(find.textContaining('۱۴۹٬۰۰۰'), findsWidgets);
    expect(find.textContaining('۲٬۴۹۰٬۰۰۰'), findsNothing);
    expect(find.text('فعلاً نه'), findsOneWidget);
    expect(find.text('بازیابی خرید'), findsOneWidget);
    expect(find.text('شروع هفتهٔ آزمایشی رایگان، بدون پرداخت'), findsOneWidget);
    // Honest not-configured state in this build: buy disabled.
    final buy = tester.widget<BlackPillButton>(
      find.widgetWithText(BlackPillButton, 'خرید سالانه با فروشگاه'),
    );
    expect(buy.onPressed, isNull);
    expect(
      find.textContaining('خرید در این نسخه هنوز فعال نشده'),
      findsOneWidget,
    );
  });

  testWidgets('trial start from paywall grants premium locally', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_paywall(theme: AppTheme.light));
    await tester.pumpAndSettle();

    await tester.tap(find.text('شروع هفتهٔ آزمایشی رایگان، بدون پرداخت'));
    await tester.pumpAndSettle();
    // Paywall popped after starting the trial.
    expect(find.byType(PaywallPage), findsNothing);
  });

  testWidgets('grandfathered users see thanks, not a sales pitch', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _paywall(
        theme: AppTheme.dark,
        initial: const LicenseRecord(epochChecked: true, grandfathered: true),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('پریمیوم مادام‌العمر'), findsWidgets);
    expect(find.text('سالانه'), findsNothing);
  });

  testWidgets('paywall golden light', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_paywall(theme: AppTheme.light));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(PaywallPage),
      matchesGoldenFile('goldens/paywall_light_rtl.png'),
    );
  });

  testWidgets('paywall golden dark', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_paywall(theme: AppTheme.dark));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(PaywallPage),
      matchesGoldenFile('goldens/paywall_dark_rtl.png'),
    );
  });
}
