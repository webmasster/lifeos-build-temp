import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/billing/billing_config.dart';
import 'package:personal_life_os/core/billing/entitlement.dart';

void main() {
  final now = DateTime(2026, 12, 12, 12);

  VerifiedPurchase purchase({
    PurchaseKind kind = PurchaseKind.subscription,
    DateTime? expiresAt,
    DateTime? verifiedAt,
  }) {
    return VerifiedPurchase(
      sku: PremiumPlan.yearly.sku,
      kind: kind,
      verifiedAt: verifiedAt ?? now,
      expiresAt: expiresAt,
    );
  }

  group('owner-approved config', () {
    test('prices, caps, trial and grace match the decisions', () {
      expect(PremiumPlan.monthly.priceToman, 149000);
      expect(PremiumPlan.sixMonths.priceToman, 590000);
      expect(PremiumPlan.sixMonths.sku, 'premium_six_months');
      expect(PremiumPlan.sixMonths.period, const Duration(days: 182));
      expect(PremiumPlan.yearly.priceToman, 990000);
      // Owner order 2026-12-26: exactly three subscription plans,
      // no lifetime.
      expect(PremiumPlan.values, hasLength(3));
      expect(BillingConfig.plans, hasLength(3));
      expect(BillingConfig.freeHabitCap, 5);
      expect(BillingConfig.freeGoalCap, 1);
      expect(BillingConfig.trialDuration, const Duration(days: 7));
      expect(BillingConfig.offlineGrace, const Duration(days: 7));
      expect(BillingConfig.plans.first, PremiumPlan.yearly);
    });

    test('purchases are not configured without a store + RSA key', () {
      // Default test build: dev flavor, empty RSA placeholder.
      expect(BillingConfig.store, StoreFlavor.dev);
      expect(BillingConfig.rsaPublicKey, isEmpty);
      expect(BillingConfig.purchasesConfigured, isFalse);
    });
  });

  group('resolveEntitlement', () {
    test('free by default', () {
      final e = resolveEntitlement(now: now, grandfathered: false);
      expect(e.isPremiumAt(now), isFalse);
      expect(e.source, EntitlementSource.free);
    });

    test('grandfathered is permanent premium and beats everything', () {
      final e = resolveEntitlement(
        now: now,
        grandfathered: true,
        purchase: purchase(expiresAt: now.subtract(const Duration(days: 1))),
      );
      expect(e.isPremiumAt(now), isTrue);
      expect(e.source, EntitlementSource.grandfathered);
      expect(e.expiresAt, isNull);
      expect(e.isPremiumAt(now.add(const Duration(days: 3650))), isTrue);
    });

    test('legacy lifetime cache entry never grants premium', () {
      // The lifetime plan was removed (2026-12-26) and never sold;
      // a cached entry naming it must degrade to inactive.
      final legacy = VerifiedPurchase.fromJson({
        'sku': 'premium_lifetime',
        'kind': 'lifetime',
        'verifiedAt': now.millisecondsSinceEpoch,
        'expiresAt': null,
        'orderId': null,
      });
      expect(legacy, isNotNull);
      expect(legacy!.isActiveAt(now), isFalse);
      final e = resolveEntitlement(
        now: now,
        grandfathered: false,
        purchase: legacy,
      );
      expect(e.isPremiumAt(now), isFalse);
    });

    test('active subscription and periodic pass are premium', () {
      final sub = resolveEntitlement(
        now: now,
        grandfathered: false,
        purchase: purchase(expiresAt: now.add(const Duration(days: 10))),
      );
      expect(sub.source, EntitlementSource.subscription);
      expect(sub.isPremiumAt(now), isTrue);
      expect(sub.daysRemainingAt(now), 10);

      final pass = resolveEntitlement(
        now: now,
        grandfathered: false,
        purchase: purchase(
          kind: PurchaseKind.periodicPass,
          expiresAt: now.add(const Duration(days: 10)),
        ),
      );
      expect(pass.source, EntitlementSource.periodicPass);
      expect(pass.isPremiumAt(now), isTrue);
    });

    test('expired purchase returns to free when store is reachable', () {
      final e = resolveEntitlement(
        now: now,
        grandfathered: false,
        purchase: purchase(
          expiresAt: now.subtract(const Duration(days: 1)),
          verifiedAt: now.subtract(const Duration(days: 30)),
        ),
        storeReachable: true,
      );
      expect(e.isPremiumAt(now), isFalse);
      expect(e.source, EntitlementSource.free);
    });

    test('trial is premium until its end, then free', () {
      final ends = now.add(const Duration(days: 3));
      final active = resolveEntitlement(
        now: now,
        grandfathered: false,
        trialEndsAt: ends,
      );
      expect(active.source, EntitlementSource.trial);
      expect(active.isPremiumAt(now), isTrue);
      expect(active.isPremiumAt(ends.add(const Duration(seconds: 1))), isFalse);
    });

    test('offline grace keeps premium 7 days past last verification', () {
      final verifiedAt = now.subtract(const Duration(days: 6));
      final e = resolveEntitlement(
        now: now,
        grandfathered: false,
        purchase: purchase(
          expiresAt: now.subtract(const Duration(days: 1)),
          verifiedAt: verifiedAt,
        ),
        storeReachable: false,
      );
      // Grace base is the later of paid expiry / verification:
      // expiry (now-1d) + 7d = now+6d.
      expect(e.source, EntitlementSource.cachedGrace);
      expect(e.isPremiumAt(now), isTrue);
      expect(e.expiresAt, now.add(const Duration(days: 6)));
    });

    test('offline grace ends after 7 days', () {
      final e = resolveEntitlement(
        now: now,
        grandfathered: false,
        purchase: purchase(
          expiresAt: now.subtract(const Duration(days: 8)),
          verifiedAt: now.subtract(const Duration(days: 40)),
        ),
        storeReachable: false,
      );
      expect(e.isPremiumAt(now), isFalse);
    });

    test('grace does not resurrect a store-confirmed lapse', () {
      final e = resolveEntitlement(
        now: now,
        grandfathered: false,
        purchase: purchase(
          expiresAt: now.subtract(const Duration(days: 1)),
          verifiedAt: now.subtract(const Duration(days: 2)),
        ),
        storeReachable: true,
      );
      expect(e.isPremiumAt(now), isFalse);
    });

    test('every feature flag follows premium', () {
      final premium = resolveEntitlement(now: now, grandfathered: true);
      final free = resolveEntitlement(now: now, grandfathered: false);
      for (final feature in PremiumFeature.values) {
        expect(
          premium.hasFeature(feature, now: now),
          isTrue,
          reason: '$feature',
        );
        expect(free.hasFeature(feature, now: now), isFalse, reason: '$feature');
      }
    });
  });

  group('free caps', () {
    test('5th habit allowed, 6th blocked for free', () {
      expect(canCreateHabit(activeHabitCount: 4, isPremium: false), isTrue);
      expect(canCreateHabit(activeHabitCount: 5, isPremium: false), isFalse);
      expect(canCreateHabit(activeHabitCount: 9, isPremium: false), isFalse);
    });

    test('1st goal allowed, 2nd blocked for free', () {
      expect(canCreateGoal(activeGoalCount: 0, isPremium: false), isTrue);
      expect(canCreateGoal(activeGoalCount: 1, isPremium: false), isFalse);
    });

    test('premium is uncapped; over-cap data is never the cap\'s business', () {
      expect(canCreateHabit(activeHabitCount: 50, isPremium: true), isTrue);
      expect(canCreateGoal(activeGoalCount: 50, isPremium: true), isTrue);
    });
  });

  group('trial state', () {
    test('available -> active -> expired at exactly 7 days', () {
      expect(computeTrialState(now: now), TrialState.available);
      final start = now;
      expect(
        computeTrialState(trialStartedAt: start, now: now),
        TrialState.active,
      );
      expect(
        computeTrialState(
          trialStartedAt: start,
          now: start.add(const Duration(days: 6, hours: 23)),
        ),
        TrialState.active,
      );
      expect(
        computeTrialState(
          trialStartedAt: start,
          now: start.add(const Duration(days: 7)),
        ),
        TrialState.expired,
      );
    });
  });
}
