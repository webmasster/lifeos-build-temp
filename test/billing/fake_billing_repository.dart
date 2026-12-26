import 'package:personal_life_os/core/billing/billing_config.dart';
import 'package:personal_life_os/core/billing/billing_repository.dart';
import 'package:personal_life_os/core/billing/entitlement.dart';

/// Configurable fake for entitlement/paywall tests. Never grants
/// anything the test did not explicitly set up.
class FakeBillingRepository implements BillingRepository {
  FakeBillingRepository({
    this.store = StoreFlavor.bazaar,
    this.productsResult,
    this.purchaseResult,
    this.restoreResult,
    this.error,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  @override
  final StoreFlavor store;
  final List<BillingProduct>? productsResult;
  final VerifiedPurchase? purchaseResult;
  final VerifiedPurchase? restoreResult;
  final BillingException? error;
  final DateTime Function() _clock;

  int purchaseCalls = 0;
  int restoreCalls = 0;

  @override
  Future<List<BillingProduct>> products() async {
    if (error != null) throw error!;
    return productsResult ??
        [
          for (final plan in PremiumPlan.values)
            BillingProduct(plan: plan, priceToman: plan.priceToman),
        ];
  }

  @override
  Future<VerifiedPurchase> purchase(PremiumPlan plan) async {
    purchaseCalls++;
    if (error != null) throw error!;
    return purchaseResult ??
        VerifiedPurchase(
          sku: plan.sku,
          kind: plan.isLifetime
              ? PurchaseKind.lifetime
              : (store.supportsAutoRenew
                    ? PurchaseKind.subscription
                    : PurchaseKind.periodicPass),
          verifiedAt: _clock(),
          expiresAt: plan.period == null ? null : _clock().add(plan.period!),
          orderId: 'fake-order',
        );
  }

  @override
  Future<VerifiedPurchase?> restore() async {
    restoreCalls++;
    if (error != null) throw error!;
    return restoreResult;
  }
}
