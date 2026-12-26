import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'billing_config.dart';
import 'entitlement.dart';

/// Billing abstraction (MONETIZATION.md 4.1). One contract, one
/// implementation per store flavor, selected at build time so no
/// other store's SDK ever ships inside an artifact (Myket rule:
/// payment only through its own channel).
///
/// Why an own platform channel instead of the pub.dev wrappers
/// (checked 2026-12-12): `flutter_poolakey` exists (2.2.0, last
/// published ~16 months earlier) and `myket_iap` exists (2.0.1),
/// but a pub dependency is compiled into EVERY flavor — Flutter
/// has no flavor-conditional pub dependencies — so depending on
/// both would bundle Poolakey inside the Myket APK and vice versa.
/// The native SDKs therefore belong in per-flavor Gradle
/// dependencies (`bazaarImplementation` / `myketImplementation`)
/// behind this channel. Until the owner provides store accounts,
/// SKUs and RSA keys (STORE-SETUP.md), the native handler answers
/// [BillingErrorKind.notConfigured] honestly and NO purchase can
/// succeed or be faked.

/// A store product with its store-reported price.
class BillingProduct {
  const BillingProduct({
    required this.plan,
    required this.priceToman,
    this.storeTitle,
  });

  final PremiumPlan plan;

  /// Price in Toman as reported by the store (displayed price must
  /// equal paid price). Falls back to [PremiumPlan.priceToman]
  /// only when the store did not answer.
  final int priceToman;

  final String? storeTitle;
}

enum BillingErrorKind {
  /// No store flavor / no RSA key / SDK not wired yet. The honest
  /// state of every build until STORE-SETUP.md is completed.
  notConfigured,

  /// Store app missing, outdated, or unreachable (offline).
  storeUnavailable,

  /// User closed the store payment sheet. Not an error to scold.
  userCancelled,

  /// Store answered but the receipt signature did not verify.
  verificationFailed,

  /// Anything else; [BillingException.message] carries detail for
  /// logs/support, never raw store internals for the user.
  unknown,
}

class BillingException implements Exception {
  const BillingException(this.kind, [this.message = '']);

  final BillingErrorKind kind;
  final String message;

  @override
  String toString() => 'BillingException($kind, $message)';
}

/// The one billing contract the app uses.
abstract interface class BillingRepository {
  StoreFlavor get store;

  /// Products with store prices. Throws [BillingException] when
  /// the store cannot answer; callers fall back to config prices
  /// for display and say the store shows the final price.
  Future<List<BillingProduct>> products();

  /// Starts the store payment flow for [plan] and returns the
  /// verified purchase. Verification (receipt signature against
  /// the RSA public key) happens in the native SDK layer before
  /// this returns; an unverifiable receipt throws
  /// [BillingErrorKind.verificationFailed], never a fake success.
  Future<VerifiedPurchase> purchase(PremiumPlan plan);

  /// Re-queries the store for owned purchases/subscriptions
  /// («بازیابی خرید»). Returns the strongest active purchase, or
  /// null when the store confirms none. Throws when unreachable,
  /// so callers can apply the offline grace instead of revoking.
  Future<VerifiedPurchase?> restore();
}

/// Dev/web builds: no store exists, and the app says so.
class UnavailableBillingRepository implements BillingRepository {
  const UnavailableBillingRepository([this.store = StoreFlavor.dev]);

  @override
  final StoreFlavor store;

  BillingException get _error => const BillingException(
    BillingErrorKind.notConfigured,
    'This build has no store billing configured.',
  );

  @override
  Future<List<BillingProduct>> products() async => throw _error;

  @override
  Future<VerifiedPurchase> purchase(PremiumPlan plan) async => throw _error;

  @override
  Future<VerifiedPurchase?> restore() async => throw _error;
}

/// Platform-channel implementation used by the bazaar/myket
/// flavors. Native half: `BillingChannel.kt`, which reads
/// `BuildConfig.FLAVOR`, refuses flavor mismatches, and — once the
/// owner completes STORE-SETUP.md — calls Poolakey (bazaar) or the
/// Myket IAB SDK (myket) from the matching flavor source set.
class PlatformChannelBillingRepository implements BillingRepository {
  PlatformChannelBillingRepository({
    StoreFlavor? store,
    MethodChannel? channel,
    DateTime Function()? clock,
  }) : store = store ?? BillingConfig.store,
       _channel = channel ?? const MethodChannel(channelName),
       _clock = clock ?? DateTime.now;

  static const String channelName = 'ir.misan.lifeos/billing';

  @override
  final StoreFlavor store;
  final MethodChannel _channel;
  final DateTime Function() _clock;

  Map<String, Object?> get _baseArgs => {
    'store': store.name,
    'rsaPublicKey': BillingConfig.rsaPublicKey,
    'skus': [for (final plan in PremiumPlan.values) plan.sku],
  };

  Future<Object?> _invoke(String method, [Map<String, Object?>? extra]) async {
    if (!BillingConfig.purchasesConfigured) {
      throw const BillingException(
        BillingErrorKind.notConfigured,
        'Store RSA key is not configured in this build.',
      );
    }
    try {
      return await _channel.invokeMethod<Object?>(method, {
        ..._baseArgs,
        ...?extra,
      });
    } on PlatformException catch (e) {
      throw BillingException(_kindFromCode(e.code), e.message ?? '');
    } on MissingPluginException {
      throw const BillingException(
        BillingErrorKind.storeUnavailable,
        'Billing channel is not available on this platform.',
      );
    }
  }

  static BillingErrorKind _kindFromCode(String code) => switch (code) {
    'not_configured' => BillingErrorKind.notConfigured,
    'store_unavailable' => BillingErrorKind.storeUnavailable,
    'user_cancelled' => BillingErrorKind.userCancelled,
    'verification_failed' => BillingErrorKind.verificationFailed,
    _ => BillingErrorKind.unknown,
  };

  @override
  Future<List<BillingProduct>> products() async {
    final raw = await _invoke('queryProducts');
    if (raw is! List) {
      throw const BillingException(BillingErrorKind.unknown, 'Bad products');
    }
    final products = <BillingProduct>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final plan = PremiumPlan.fromSku('${entry['sku']}');
      if (plan == null) continue;
      final price = entry['priceToman'];
      products.add(
        BillingProduct(
          plan: plan,
          priceToman: price is num ? price.toInt() : plan.priceToman,
          storeTitle: entry['title'] is String
              ? entry['title'] as String
              : null,
        ),
      );
    }
    return products;
  }

  @override
  Future<VerifiedPurchase> purchase(PremiumPlan plan) async {
    final raw = await _invoke('purchase', {'sku': plan.sku});
    final purchase = _parsePurchase(raw);
    if (purchase == null) {
      throw const BillingException(
        BillingErrorKind.verificationFailed,
        'Store returned no verifiable purchase.',
      );
    }
    return purchase;
  }

  @override
  Future<VerifiedPurchase?> restore() async {
    final raw = await _invoke('restore');
    if (raw == null) return null;
    // A non-null but unparsable answer is a verification problem,
    // not "no purchase" — never silently revoke on garbage.
    final purchase = _parsePurchase(raw);
    if (purchase == null) {
      throw const BillingException(
        BillingErrorKind.verificationFailed,
        'Store returned an unparsable purchase.',
      );
    }
    return purchase;
  }

  /// Parses the native purchase map:
  /// `{sku, kind, expiresAtMillis?, orderId?}`. The native layer
  /// has already verified the receipt signature; Dart only checks
  /// the shape and stamps the verification time. For a Myket
  /// periodic pass without a store expiry, expiry is computed
  /// from the plan period starting now (documented in
  /// STORE-SETUP.md — the pass is consumed and re-bought, never
  /// auto-renewed).
  VerifiedPurchase? _parsePurchase(Object? raw) {
    if (raw is! Map) return null;
    final plan = PremiumPlan.fromSku('${raw['sku']}');
    if (plan == null) return null;
    final now = _clock();
    final kind = switch (raw['kind']) {
      'subscription' => PurchaseKind.subscription,
      'lifetime' => PurchaseKind.lifetime,
      _ => plan.isLifetime ? PurchaseKind.lifetime : PurchaseKind.periodicPass,
    };
    final expiresRaw = raw['expiresAtMillis'];
    DateTime? expiresAt = expiresRaw is num
        ? DateTime.fromMillisecondsSinceEpoch(expiresRaw.toInt())
        : null;
    if (kind != PurchaseKind.lifetime && expiresAt == null) {
      final period = plan.period;
      if (period == null) return null;
      expiresAt = now.add(period);
    }
    return VerifiedPurchase(
      sku: plan.sku,
      kind: kind,
      verifiedAt: now,
      expiresAt: kind == PurchaseKind.lifetime ? null : expiresAt,
      orderId: raw['orderId'] is String ? raw['orderId'] as String : null,
    );
  }
}

/// Picks the repository for this build. Web/dev get the honest
/// unavailable implementation; store flavors get the channel.
BillingRepository createBillingRepository() {
  if (kIsWeb || !BillingConfig.store.isStoreBuild) {
    return UnavailableBillingRepository(BillingConfig.store);
  }
  return PlatformChannelBillingRepository();
}
