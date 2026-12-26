/// Monetization architecture: honest by design.
///
/// Until real ad-network and store accounts/keys exist, every service here
/// reports [MonetizationStatus.notConfigured] and the UI says so plainly.
/// Nothing in this file fakes an ad view, a purchase, or a coin grant.
///
/// Integration plan (see README checklist):
///  * Rewarded + interstitial ads: Tapsell / Adivery / Magnet SDK behind
///    [AdService]; grant rewards only from the network's verified callback.
///  * Bazaar flavor: Poolakey (Cafe Bazaar in-app billing) behind
///    [BillingService]; Myket flavor: Myket IAP. Verify receipts, consume
///    coin packs, keep remove-ads as a non-consumable.
///  * Store is chosen at build time: `--dart-define=STORE=bazaar|myket`
///    together with the matching Android product flavor.
library;

enum StoreFlavor { bazaar, myket, dev }

StoreFlavor get currentStore {
  const v = String.fromEnvironment('STORE', defaultValue: 'dev');
  return switch (v) {
    'bazaar' => StoreFlavor.bazaar,
    'myket' => StoreFlavor.myket,
    _ => StoreFlavor.dev,
  };
}

String get storeDisplayName => switch (currentStore) {
  StoreFlavor.bazaar => 'کافه‌بازار',
  StoreFlavor.myket => 'مایکت',
  StoreFlavor.dev => 'نسخهٔ آزمایشی',
};

enum MonetizationStatus { notConfigured, ready, unavailable }

class ShopProduct {
  final String sku;
  final String titleFa;
  final String subtitleFa;
  final int coins; // 0 for remove-ads
  final bool removeAds;
  const ShopProduct({
    required this.sku,
    required this.titleFa,
    required this.subtitleFa,
    this.coins = 0,
    this.removeAds = false,
  });
}

/// SKUs to create identically in the Bazaar and Myket developer panels.
/// Prices are set in the panels (must match across stores), never hard-coded
/// as a charge in the app.
const List<ShopProduct> kShopProducts = [
  ShopProduct(
    sku: 'coins_small',
    titleFa: 'بستهٔ سکهٔ کوچک',
    subtitleFa: '۵۰۰ سکه برای راهنما و ادامهٔ سفر',
    coins: 500,
  ),
  ShopProduct(
    sku: 'coins_medium',
    titleFa: 'بستهٔ سکهٔ متوسط',
    subtitleFa: '۱٬۵۰۰ سکه، انتخاب محبوب مسافرها',
    coins: 1500,
  ),
  ShopProduct(
    sku: 'coins_large',
    titleFa: 'بستهٔ سکهٔ بزرگ',
    subtitleFa: '۴٬۰۰۰ سکه برای سفر طولانی',
    coins: 4000,
  ),
  ShopProduct(
    sku: 'remove_ads',
    titleFa: 'حذف تبلیغات',
    subtitleFa: 'سفر بدون تبلیغ میان‌مرحله‌ای، برای همیشه',
    removeAds: true,
  ),
];

abstract interface class AdService {
  MonetizationStatus get status;

  /// Show a rewarded ad. Returns true only when the network confirms the
  /// reward was earned. Never grant coins on a false return.
  Future<bool> showRewarded();

  /// Maybe show an interstitial between levels. Implementations must cap
  /// frequency (see [InterstitialPolicy]) and never interrupt gameplay.
  Future<void> maybeShowInterstitial();
}

abstract interface class BillingService {
  MonetizationStatus get status;
  Future<List<ShopProduct>> products();

  /// Start a store purchase. Returns true only on verified payment.
  Future<bool> purchase(ShopProduct product);
  Future<void> restorePurchases();
}

/// Frequency policy for interstitials, shared by any real implementation:
/// at most one per [minLevelsBetween] completed levels and
/// [maxPerDay] per day, never in the first session levels.
class InterstitialPolicy {
  final int minLevelsBetween;
  final int maxPerDay;
  const InterstitialPolicy({this.minLevelsBetween = 3, this.maxPerDay = 6});

  bool shouldShow({
    required int levelsCompletedSinceLastAd,
    required int adsShownToday,
    required bool adsRemoved,
    required int totalLevelsCompleted,
  }) {
    if (adsRemoved) return false;
    if (totalLevelsCompleted < 3) return false;
    if (levelsCompletedSinceLastAd < minLevelsBetween) return false;
    if (adsShownToday >= maxPerDay) return false;
    return true;
  }
}

/// Pre-launch implementation: no ad network connected yet.
class NotConfiguredAdService implements AdService {
  const NotConfiguredAdService();
  @override
  MonetizationStatus get status => MonetizationStatus.notConfigured;
  @override
  Future<bool> showRewarded() async => false;
  @override
  Future<void> maybeShowInterstitial() async {}
}

/// Pre-launch implementation: no store billing connected yet.
class NotConfiguredBillingService implements BillingService {
  const NotConfiguredBillingService();
  @override
  MonetizationStatus get status => MonetizationStatus.notConfigured;
  @override
  Future<List<ShopProduct>> products() async => kShopProducts;
  @override
  Future<bool> purchase(ShopProduct product) async => false;
  @override
  Future<void> restorePurchases() async {}
}
