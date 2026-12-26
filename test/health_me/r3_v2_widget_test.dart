import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/billing/entitlement_controller.dart';
import 'package:personal_life_os/core/billing/license_cache.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart'
    show BlackPillButton;
import 'package:personal_life_os/features/coach/garden_presentation.dart';
import 'package:personal_life_os/features/coach/v6_lane_widgets.dart'
    show V6QuietPillButton;
import 'package:personal_life_os/features/lock/pin_pad.dart';
import 'package:personal_life_os/features/onboarding/onboarding_page.dart';
import 'package:personal_life_os/features/premium/paywall_page.dart';
import 'package:personal_life_os/features/premium/premium_gate.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../billing/fake_billing_repository.dart';
import 'package:personal_life_os/core/design_system/garden_icons.dart';

/// R3 v2 surfaces (سلامت + من + onboarding + paywall + lock):
/// the shared presentation kit, equal-prominence actions, honest
/// onboarding progress, PIN pad semantics, and light/dark goldens
/// of the rebuilt kit + paywall + onboarding first screen.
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
  await loadFamily('Kaghaz', ['assets/fonts/Kaghaz-Bold.ttf']);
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

Widget _wrap(Widget child, {required ThemeData theme, double textScale = 1}) {
  return ProviderScope(
    overrides: [
      licenseStoreProvider.overrideWithValue(InMemoryLicenseStore()),
      billingRepositoryProvider.overrideWithValue(FakeBillingRepository()),
      initialLicenseRecordProvider.overrideWithValue(
        const LicenseRecord(epochChecked: true),
      ),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: const Locale('fa', 'IR'),
      theme: theme,
      home: GardenEffectsScope(
        reduceMotion: true,
        performanceMode: PerformanceMode.on,
        particlesEnabled: false,
        child: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(
              context,
            ).copyWith(textScaler: TextScaler.linear(textScale)),
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: child,
            ),
          ),
        ),
      ),
    ),
  );
}

Widget _kitShowcase() {
  return Scaffold(
    body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const GardenV2Header(
            eyebrow: 'سلامت، خاک و آب',
            eyebrowIcon: GardenIcons.wavesOutlined,
            title: 'بدنت، باغِ در حال رشد توئه',
            subtitle: 'هر جلسه یه آبیاریه؛ فقط امروز یه قدم کوچیک بردار.',
          ),
          SizedBox(height: 24),
          GardenSectionHeader(
            title: 'جلسه‌های این هفته',
            icon: GardenIcons.barChartOutlined,
            caption: 'بلندی هر میله نسبت به پرکارترین روز هفته‌ست.',
          ),
          SizedBox(height: 12),
          GardenProgressLine(fraction: 0.6, semanticLabel: 'پیشرفت هفته'),
          SizedBox(height: 24),
          GardenSkeleton(rows: 1),
          SizedBox(height: 24),
          GardenPrimaryAction(
            label: 'شروع جلسه',
            icon: GardenIcons.playArrow,
            onPressed: () {},
          ),
          const SizedBox(height: 12),
          GardenQuietAction(label: 'فعلاً نه', onPressed: () {}),
        ],
      ),
    ),
  );
}

void main() {
  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await _loadFonts();
  });

  void viewport(WidgetTester tester, [Size size = const Size(390, 844)]) {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('kit: header, section, progress, skeleton, equal actions', (
    tester,
  ) async {
    viewport(tester);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_wrap(_kitShowcase(), theme: AppTheme.light));
    await tester.pumpAndSettle();

    expect(find.text('بدنت، باغِ در حال رشد توئه'), findsOneWidget);
    expect(find.bySemanticsLabel('پیشرفت هفته'), findsOneWidget);
    expect(find.bySemanticsLabel('در حال آماده‌کردن باغت…'), findsOneWidget);

    // Primary and quiet actions share one height (respectful exit).
    final primary = tester.getSize(find.byType(GardenPrimaryAction));
    final quiet = tester.getSize(find.byType(GardenQuietAction));
    expect(primary.height, quiet.height);
    expect(primary.height, greaterThanOrEqualTo(48));
    handle.dispose();
  });

  testWidgets('kit survives 200% text without overflow', (tester) async {
    viewport(tester);
    await tester.pumpWidget(
      _wrap(_kitShowcase(), theme: AppTheme.dark, textScale: 2),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('paywall: garden hero, benefits, equal exit', (tester) async {
    viewport(tester, const Size(390, 2800));
    await tester.pumpWidget(
      _wrap(
        const PaywallPage(trigger: PaywallTrigger.habitCap),
        theme: AppTheme.light,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('باغ بدون سقف'), findsOneWidget);
    expect(find.text('پلنت رو انتخاب کن'), findsOneWidget);
    expect(find.textContaining('۹۹۰٬۰۰۰'), findsWidgets);
    expect(find.textContaining('۱۴۹٬۰۰۰'), findsWidgets);
    expect(find.textContaining('۲٬۴۹۰٬۰۰۰'), findsWidgets);
    expect(find.text('فعلاً نه'), findsOneWidget);

    // Alignment law: buy is the black pill, «فعلاً نه» the
    // quiet pill; exit exactly as tall as buy (56dp).
    final buy = tester.getSize(
      find.widgetWithText(BlackPillButton, 'خرید سالانه با فروشگاه'),
    );
    final exit = tester.getSize(
      find.widgetWithText(V6QuietPillButton, 'فعلاً نه'),
    );
    expect(exit.height, buy.height);
    expect(buy.height, 56);
  });

  testWidgets('onboarding: honest step progress + skip stays', (tester) async {
    viewport(tester);
    var finished = false;
    await tester.pumpWidget(
      _wrap(
        OnboardingPage(onFinished: () => finished = true),
        theme: AppTheme.light,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('مرحلهٔ ۱ از ۶'), findsOneWidget);
    expect(find.text('رد کردن'), findsOneWidget);
    await tester.tap(find.text('بعدی'));
    await tester.pumpAndSettle();
    expect(find.text('مرحلهٔ ۲ از ۶'), findsOneWidget);
    expect(find.text('قبلی'), findsOneWidget);
    expect(finished, isFalse);
  });

  testWidgets('pin pad: Persian keys, dots announce, biometric key', (
    tester,
  ) async {
    viewport(tester);
    final handle = tester.ensureSemantics();
    var digits = '';
    var biometric = false;
    await tester.pumpWidget(
      _wrap(
        Scaffold(
          body: Center(
            child: PinPad(
              expectedLength: 4,
              onChanged: (value) => digits = value,
              onBiometric: () => biometric = true,
            ),
          ),
        ),
        theme: AppTheme.dark,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.bySemanticsLabel('رقم ۱'), findsOneWidget);
    expect(find.bySemanticsLabel('۰ رقم وارد شده از ۴'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('رقم ۱'));
    await tester.pumpAndSettle();
    expect(digits, '1');
    expect(find.bySemanticsLabel('۱ رقم وارد شده از ۴'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('بازکردن با اثر انگشت یا چهره'));
    await tester.pumpAndSettle();
    expect(biometric, isTrue);
    handle.dispose();
  });

  testWidgets('golden: r3 kit light RTL', (tester) async {
    viewport(tester);
    await tester.pumpWidget(_wrap(_kitShowcase(), theme: AppTheme.light));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/r3_kit_light_rtl.png'),
    );
  });

  testWidgets('golden: r3 kit dark RTL', (tester) async {
    viewport(tester);
    await tester.pumpWidget(_wrap(_kitShowcase(), theme: AppTheme.dark));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/r3_kit_dark_rtl.png'),
    );
  });

  testWidgets('golden: r3 paywall light RTL', (tester) async {
    viewport(tester);
    await tester.pumpWidget(
      _wrap(
        const PaywallPage(trigger: PaywallTrigger.habitCap),
        theme: AppTheme.light,
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(PaywallPage),
      matchesGoldenFile('goldens/r3_paywall_light_rtl.png'),
    );
  });

  testWidgets('golden: r3 paywall dark RTL', (tester) async {
    viewport(tester);
    await tester.pumpWidget(
      _wrap(
        const PaywallPage(trigger: PaywallTrigger.habitCap),
        theme: AppTheme.dark,
      ),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(PaywallPage),
      matchesGoldenFile('goldens/r3_paywall_dark_rtl.png'),
    );
  });

  testWidgets('golden: r3 onboarding first screen light RTL', (tester) async {
    viewport(tester);
    await tester.pumpWidget(
      _wrap(OnboardingPage(onFinished: () {}), theme: AppTheme.light),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(OnboardingPage),
      matchesGoldenFile('goldens/r3_onboarding_light_rtl.png'),
    );
  });

  testWidgets('golden: r3 onboarding first screen dark RTL', (tester) async {
    viewport(tester);
    await tester.pumpWidget(
      _wrap(OnboardingPage(onFinished: () {}), theme: AppTheme.dark),
    );
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(OnboardingPage),
      matchesGoldenFile('goldens/r3_onboarding_dark_rtl.png'),
    );
  });
}
