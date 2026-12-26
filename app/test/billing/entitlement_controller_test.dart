import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/billing/billing_config.dart';
import 'package:personal_life_os/core/billing/billing_repository.dart';
import 'package:personal_life_os/core/billing/entitlement.dart';
import 'package:personal_life_os/core/billing/entitlement_controller.dart';
import 'package:personal_life_os/core/billing/license_cache.dart';

import 'fake_billing_repository.dart';

void main() {
  var now = DateTime(2026, 12, 12, 12);
  DateTime clock() => now;

  setUp(() => now = DateTime(2026, 12, 12, 12));

  EntitlementController controller({
    required LicenseStore store,
    required BillingRepository billing,
    LicenseRecord initial = const LicenseRecord(epochChecked: true),
  }) {
    return EntitlementController(
      store: store,
      billing: billing,
      initialRecord: initial,
      clock: clock,
    );
  }

  group('grandfathering epoch check', () {
    test('upgrader evidence grants permanent premium and sticks', () async {
      final store = InMemoryLicenseStore();
      final record = await runMonetizationEpochCheck(
        store: store,
        gatherEvidence: () async =>
            const PreMonetizationEvidence(onboardingSeen: true),
      );
      expect(record.epochChecked, isTrue);
      expect(record.grandfathered, isTrue);
      // Second run never re-derives, even with no evidence now.
      final again = await runMonetizationEpochCheck(
        store: store,
        gatherEvidence: () async => const PreMonetizationEvidence(),
      );
      expect(again.grandfathered, isTrue);
    });

    test('fresh install is not grandfathered', () async {
      final store = InMemoryLicenseStore();
      final record = await runMonetizationEpochCheck(
        store: store,
        gatherEvidence: () async => const PreMonetizationEvidence(),
      );
      expect(record.epochChecked, isTrue);
      expect(record.grandfathered, isFalse);
    });

    test('any single evidence signal is enough', () {
      expect(
        const PreMonetizationEvidence(
          hasUserData: true,
        ).isPreMonetizationInstall,
        isTrue,
      );
      expect(
        const PreMonetizationEvidence(
          hasLegacyPrefs: true,
        ).isPreMonetizationInstall,
        isTrue,
      );
      expect(
        const PreMonetizationEvidence(
          hasAppLockRecord: true,
        ).isPreMonetizationInstall,
        isTrue,
      );
      expect(const PreMonetizationEvidence().isPreMonetizationInstall, isFalse);
    });

    test('grandfathered controller state is premium forever', () {
      final c = controller(
        store: InMemoryLicenseStore(),
        billing: FakeBillingRepository(clock: clock),
        initial: const LicenseRecord(epochChecked: true, grandfathered: true),
      );
      expect(c.state.isPremiumAt(now), isTrue);
      expect(c.state.entitlement.source, EntitlementSource.grandfathered);
    });
  });

  group('trial', () {
    test('starts once, lasts 7 days, then free; cannot restart', () async {
      final store = InMemoryLicenseStore();
      final c = controller(
        store: store,
        billing: FakeBillingRepository(clock: clock),
      );
      expect(c.state.isPremiumAt(now), isFalse);
      expect(await c.startTrial(), isTrue);
      expect(c.state.isPremiumAt(now), isTrue);
      expect(c.state.entitlement.source, EntitlementSource.trial);
      expect(c.state.entitlement.expiresAt, now.add(const Duration(days: 7)));
      // Persisted.
      expect((await store.read())?.trialStartedAt, now);
      // No restart while active or after expiry.
      expect(await c.startTrial(), isFalse);
      now = now.add(const Duration(days: 8));
      expect(c.state.isPremiumAt(now), isFalse);
      expect(await c.startTrial(), isFalse);
    });

    test('trial does not start for already-premium users', () async {
      final c = controller(
        store: InMemoryLicenseStore(),
        billing: FakeBillingRepository(clock: clock),
        initial: const LicenseRecord(epochChecked: true, grandfathered: true),
      );
      expect(await c.startTrial(), isFalse);
      expect(c.state.record.trialStartedAt, isNull);
    });
  });

  group('purchase / restore with fake billing', () {
    test('verified purchase grants premium and persists', () async {
      final store = InMemoryLicenseStore();
      final fake = FakeBillingRepository(clock: clock);
      final c = controller(store: store, billing: fake);
      expect(await c.purchase(PremiumPlan.yearly), isTrue);
      expect(fake.purchaseCalls, 1);
      expect(c.state.isPremiumAt(now), isTrue);
      expect(c.state.entitlement.source, EntitlementSource.subscription);
      expect((await store.read())?.purchase?.sku, 'premium_yearly');
    });

    test('myket pass is a periodic pass, never auto-renew', () async {
      final c = controller(
        store: InMemoryLicenseStore(),
        billing: FakeBillingRepository(store: StoreFlavor.myket, clock: clock),
      );
      expect(await c.purchase(PremiumPlan.monthly), isTrue);
      expect(c.state.entitlement.source, EntitlementSource.periodicPass);
      expect(c.state.entitlement.expiresAt, now.add(const Duration(days: 30)));
    });

    test('failed purchase never grants premium', () async {
      final c = controller(
        store: InMemoryLicenseStore(),
        billing: FakeBillingRepository(
          clock: clock,
          error: const BillingException(BillingErrorKind.notConfigured),
        ),
      );
      expect(await c.purchase(PremiumPlan.yearly), isFalse);
      expect(c.state.isPremiumAt(now), isFalse);
      expect(c.state.lastError, BillingErrorKind.notConfigured);
      expect(c.state.record.purchase, isNull);
    });

    test('restore applies a store-confirmed purchase', () async {
      final restored = VerifiedPurchase(
        sku: PremiumPlan.yearly.sku,
        kind: PurchaseKind.subscription,
        verifiedAt: now,
        expiresAt: now.add(PremiumPlan.yearly.period),
      );
      final c = controller(
        store: InMemoryLicenseStore(),
        billing: FakeBillingRepository(clock: clock, restoreResult: restored),
      );
      expect(await c.restore(), isTrue);
      expect(c.state.entitlement.source, EntitlementSource.subscription);
    });

    test('restore never shortens an active cached pass', () async {
      // Myket timed pass: consumed at purchase, so restore can
      // only re-report an older unconsumed pass. The cached
      // yearly pass must survive a shorter restored monthly.
      final cached = VerifiedPurchase(
        sku: PremiumPlan.yearly.sku,
        kind: PurchaseKind.periodicPass,
        verifiedAt: now,
        expiresAt: now.add(PremiumPlan.yearly.period),
      );
      final shorter = VerifiedPurchase(
        sku: PremiumPlan.monthly.sku,
        kind: PurchaseKind.periodicPass,
        verifiedAt: now,
        expiresAt: now.add(PremiumPlan.monthly.period),
      );
      final c = controller(
        store: InMemoryLicenseStore(),
        billing: FakeBillingRepository(clock: clock, restoreResult: shorter),
        initial: LicenseRecord(epochChecked: true, purchase: cached),
      );
      expect(await c.restore(), isTrue);
      expect(c.state.record.purchase?.sku, PremiumPlan.yearly.sku);
      expect(
        c.state.entitlement.expiresAt,
        now.add(PremiumPlan.yearly.period),
      );
    });

    test('restore with nothing owned stays free, no error', () async {
      final c = controller(
        store: InMemoryLicenseStore(),
        billing: FakeBillingRepository(clock: clock),
      );
      expect(await c.restore(), isFalse);
      expect(c.state.isPremiumAt(now), isFalse);
      expect(c.state.lastError, isNull);
      expect(c.state.storeReachable, isTrue);
    });

    test('unavailable repository fails honestly', () async {
      final c = controller(
        store: InMemoryLicenseStore(),
        billing: const UnavailableBillingRepository(),
      );
      expect(await c.purchase(PremiumPlan.monthly), isFalse);
      expect(c.state.lastError, BillingErrorKind.notConfigured);
      expect(c.state.isPremiumAt(now), isFalse);
    });
  });

  group('offline grace through the controller', () {
    test('cached purchase survives unreachable store within grace', () {
      final initial = LicenseRecord(
        epochChecked: true,
        purchase: VerifiedPurchase(
          sku: PremiumPlan.yearly.sku,
          kind: PurchaseKind.subscription,
          verifiedAt: now.subtract(const Duration(days: 2)),
          expiresAt: now.subtract(const Duration(days: 1)),
        ),
      );
      final c = controller(
        store: InMemoryLicenseStore(),
        billing: FakeBillingRepository(clock: clock),
        initial: initial,
      );
      // Seeded with storeReachable=false: grace applies.
      expect(c.state.entitlement.source, EntitlementSource.cachedGrace);
      expect(c.state.isPremiumAt(now), isTrue);
    });
  });
}
