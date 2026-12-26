import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/billing/entitlement.dart';
import 'package:personal_life_os/core/billing/license_cache.dart';

void main() {
  group('signed license cache', () {
    test('round-trips grandfathering, trial and purchase', () async {
      final store = InMemoryLicenseStore();
      final record = LicenseRecord(
        epochChecked: true,
        grandfathered: true,
        trialStartedAt: DateTime(2026, 12, 1),
        purchase: VerifiedPurchase(
          sku: 'premium_yearly',
          kind: PurchaseKind.subscription,
          verifiedAt: DateTime(2026, 12, 10),
          expiresAt: DateTime(2027, 12, 10),
          orderId: 'order-1',
        ),
      );
      await store.write(record);
      final read = await store.read();
      expect(read, isNotNull);
      expect(read!.epochChecked, isTrue);
      expect(read.grandfathered, isTrue);
      expect(read.trialStartedAt, DateTime(2026, 12, 1));
      expect(read.purchase?.sku, 'premium_yearly');
      expect(read.purchase?.kind, PurchaseKind.subscription);
      expect(read.purchase?.expiresAt, DateTime(2027, 12, 10));
      expect(read.purchase?.orderId, 'order-1');
    });

    test('absent record reads as null', () async {
      expect(await InMemoryLicenseStore().read(), isNull);
    });

    test('tampered payload is ignored, never premium', () async {
      final store = InMemoryLicenseStore();
      await store.write(
        const LicenseRecord(epochChecked: true, grandfathered: true),
      );
      final raw = store.rawPayload!;
      // Flip a character in the payload half.
      final tampered = (raw[0] == 'A' ? 'B' : 'A') + raw.substring(1);
      store.rawPayload = tampered;
      expect(await store.read(), isNull);
    });

    test('garbage payload reads as null', () async {
      final store = InMemoryLicenseStore()..rawPayload = 'not-a-license';
      expect(await store.read(), isNull);
      store.rawPayload = '';
      expect(await store.read(), isNull);
    });
  });
}
