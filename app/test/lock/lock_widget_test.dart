import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/billing/entitlement_controller.dart';
import 'package:personal_life_os/core/billing/license_cache.dart';
import 'package:personal_life_os/core/lock/app_lock.dart';
import 'package:personal_life_os/core/lock/biometric_auth.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/features/lock/lock_gate.dart';
import 'package:personal_life_os/features/lock/lock_settings_section.dart';

import 'app_lock_test.dart' show FakeBiometric;
import 'package:personal_life_os/core/design_system/garden_icons.dart';

/// Lock screen + gate + settings section widgets (Track A2).
/// Cheap KDF params via a directly-constructed controller.
Widget _harness({
  required AppLockController controller,
  required Widget child,
  Brightness brightness = Brightness.light,
}) {
  final tokens = brightness == Brightness.dark
      ? GardenTokens.dark()
      : GardenTokens.light();
  return ProviderScope(
    overrides: [
      appLockControllerProvider.overrideWith((ref) => controller),
      // Phase 2: enabling the lock is premium; these widget tests
      // exercise the lock flow itself, so seed a grandfathered
      // (lifetime premium) license record.
      licenseStoreProvider.overrideWithValue(InMemoryLicenseStore()),
      initialLicenseRecordProvider.overrideWithValue(
        const LicenseRecord(epochChecked: true, grandfathered: true),
      ),
    ],
    child: MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        brightness: brightness,
        fontFamily: tokens.bodyFontFamily,
        extensions: [tokens],
      ),
      // Reduce-motion + performance mode: no particles, so
      // pumpAndSettle can settle (and the a11y path is covered).
      home: GardenEffectsScope(
        reduceMotion: true,
        performanceMode: PerformanceMode.on,
        particlesEnabled: false,
        child: Directionality(textDirection: TextDirection.rtl, child: child),
      ),
    ),
  );
}

Future<AppLockController> _lockedController(
  WidgetTester tester, {
  FakeBiometric? biometric,
  bool biometricEnabled = false,
}) async {
  final store = InMemoryAppLockStore();
  final setup = AppLockController(
    store: store,
    biometric: biometric ?? FakeBiometric(),
    params: PinKdfParams.test,
  );
  await setup.init();
  await setup.enable(
    pin: '1234',
    timeout: AppLockTimeout.oneMinute,
    biometricEnabled: biometricEnabled,
  );
  setup.dispose();
  // Cold start: a fresh controller over the same store is locked.
  final controller = AppLockController(
    store: store,
    biometric: biometric ?? FakeBiometric(),
    params: PinKdfParams.test,
  );
  await controller.init();
  return controller;
}

Future<void> _tapPin(WidgetTester tester, String digitsFa) async {
  for (final digit in digitsFa.split('')) {
    await tester.tap(find.text(digit).last);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('gate covers child, wrong PIN explains, right PIN opens', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = await _lockedController(tester);

    await tester.pumpWidget(
      _harness(
        controller: controller,
        child: const AppLockGate(child: Text('خانهٔ باغ')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('باغت قفله'), findsOneWidget);
    expect(find.textContaining('بازیابی‌ای نیست'), findsOneWidget);
    // Persian numerals on the pad.
    expect(find.text('۱'), findsOneWidget);
    expect(find.text('۹'), findsOneWidget);

    await _tapPin(tester, '۹۹۹۹');
    expect(find.textContaining('درست نبود'), findsOneWidget);
    expect(controller.state.phase, AppLockPhase.locked);

    await _tapPin(tester, '۱۲۳۴');
    expect(find.text('باغت قفله'), findsNothing);
    expect(find.text('خانهٔ باغ'), findsOneWidget);
    expect(controller.state.phase, AppLockPhase.unlocked);
  });

  testWidgets('alarm exemption hides the overlay, dismiss restores it', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final controller = await _lockedController(tester);
    await tester.pumpWidget(
      _harness(
        controller: controller,
        child: const AppLockGate(child: Text('صفحهٔ آلارم')),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('باغت قفله'), findsOneWidget);

    controller.setAlarmOpen(true);
    await tester.pumpAndSettle();
    expect(find.text('باغت قفله'), findsNothing);
    expect(controller.state.phase, AppLockPhase.locked);

    controller.setAlarmOpen(false);
    await tester.pumpAndSettle();
    expect(find.text('باغت قفله'), findsOneWidget);
  });

  testWidgets('biometric button shows only when enrolled and opted in', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final biometric = FakeBiometric(authenticateResult: false);
    final controller = await _lockedController(
      tester,
      biometric: biometric,
      biometricEnabled: true,
    );
    await tester.pumpWidget(
      _harness(
        controller: controller,
        child: const AppLockGate(child: Text('خانه')),
      ),
    );
    await tester.pumpAndSettle();
    // Auto-prompt ran once and failed gently; pad stays.
    expect(biometric.authenticateCalls, 1);
    expect(
      find.byWidgetPredicate(
        (w) => w is GardenIcon && w.icon == GardenIcons.fingerprint,
      ),
      findsOneWidget,
    );
    expect(controller.state.phase, AppLockPhase.locked);
  });

  testWidgets('settings: enable flow, then disable requires the PIN', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = InMemoryAppLockStore();
    final controller = AppLockController(
      store: store,
      biometric: FakeBiometric(
        availabilityResult: BiometricAvailability.noHardware,
      ),
      params: PinKdfParams.test,
    );
    await controller.init();
    expect(controller.state.phase, AppLockPhase.disabled);

    await tester.pumpWidget(
      _harness(
        controller: controller,
        child: const Scaffold(
          body: SingleChildScrollView(child: LockSettingsSection()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('قفل برنامه'), findsOneWidget);
    expect(find.textContaining('راه بازیابی'), findsOneWidget);

    await tester.tap(find.text('فعال‌کردن قفل برنامه'));
    await tester.pumpAndSettle();
    await _tapPin(tester, '۱۲۳۴');
    await tester.tap(find.text('ادامه'));
    await tester.pumpAndSettle();
    expect(find.text('همون رمز رو دوباره بزن'), findsOneWidget);
    await _tapPin(tester, '۱۲۳۴');
    expect(find.text('قفل چطور کار کنه؟'), findsOneWidget);
    await tester.tap(find.text('فعال‌کردن قفل'));
    await tester.pumpAndSettle();
    expect(controller.state.phase, AppLockPhase.unlocked);
    expect(store.record, isNotNull);
    expect(find.text('قفل برنامه روشنه'), findsOneWidget);
    // Let the "enabled" snackbar leave so the next one shows.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    // No biometric hardware: no switch is offered.
    expect(find.text('بازکردن با اثر انگشت یا چهره'), findsNothing);

    // Disable with the wrong PIN: stays on.
    await tester.ensureVisible(find.text('خاموش‌کردن قفل برنامه'));
    await tester.tap(find.text('خاموش‌کردن قفل برنامه'));
    await tester.pumpAndSettle();
    await _tapPin(tester, '۹۹۹۹');
    expect(store.record, isNotNull);
    expect(find.textContaining('قفل روشن موند'), findsOneWidget);

    // Disable with the right PIN: off, record gone.
    await tester.ensureVisible(find.text('خاموش‌کردن قفل برنامه'));
    await tester.tap(find.text('خاموش‌کردن قفل برنامه'));
    await tester.pumpAndSettle();
    await _tapPin(tester, '۱۲۳۴');
    expect(store.record, isNull);
    expect(controller.state.phase, AppLockPhase.disabled);
  });

  testWidgets('settings: timeout change asks for the PIN first', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final store = InMemoryAppLockStore();
    final controller = AppLockController(
      store: store,
      biometric: FakeBiometric(
        availabilityResult: BiometricAvailability.noHardware,
      ),
      params: PinKdfParams.test,
    );
    await controller.init();
    await controller.enable(
      pin: '1234',
      timeout: AppLockTimeout.oneMinute,
      biometricEnabled: false,
    );

    await tester.pumpWidget(
      _harness(
        controller: controller,
        child: const Scaffold(
          body: SingleChildScrollView(child: LockSettingsSection()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('۱۵ دقیقه'));
    await tester.pumpAndSettle();
    expect(find.textContaining('برای تغییر زمان قفل'), findsOneWidget);
    expect(store.record!.timeout, AppLockTimeout.oneMinute);
    await _tapPin(tester, '۱۲۳۴');
    expect(store.record!.timeout, AppLockTimeout.fifteenMinutes);
  });
}
