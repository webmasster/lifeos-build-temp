/// Phase 2 monetization configuration (MONETIZATION.md, owner
/// decisions 2026-12-12).
///
/// BLOCKED ON OWNER: the Bazaar/Myket developer accounts, the real
/// SKUs registered in each panel, and each store's RSA public key
/// do not exist yet. The SKU names below are the proposed,
/// to-be-registered identifiers and [rsaPublicKey] is an EMPTY
/// placeholder on purpose. While it is empty every purchase path
/// fails honestly with [BillingErrorKind.notConfigured] — the app
/// must never fake a successful purchase. See STORE-SETUP.md at
/// the repo root for the exact panel checklist and where the key
/// goes when the owner provides it.
///
/// The RSA *public* key is verification material, not a secret: it
/// ships inside the APK once provided. Private keys / panel
/// passwords must never be committed or pasted into chat/code.
library;

/// Which store this build targets. Selected by the Android product
/// flavor (`dev` / `bazaar` / `myket`) and mirrored to Dart with
/// `--dart-define=LIFEOS_STORE=<flavor>` so Dart copy (auto-renew
/// subscription vs periodic pass) always matches the native SDK
/// that is actually in the artifact. The native billing channel
/// also reports its flavor and refuses a mismatched request, so a
/// forgotten dart-define fails loudly instead of selling through
/// the wrong store. `play` is reserved for a later Google Play
/// flavor; it has no implementation yet.
enum StoreFlavor {
  dev,
  bazaar,
  myket,
  play;

  static StoreFlavor fromName(String? raw) {
    for (final value in values) {
      if (value.name == raw?.trim().toLowerCase()) return value;
    }
    return StoreFlavor.dev;
  }

  /// True when this build can talk to a real store at all.
  bool get isStoreBuild =>
      this == StoreFlavor.bazaar || this == StoreFlavor.myket;

  /// Bazaar sells real auto-renewing subscriptions. Myket has no
  /// subscription product (MONETIZATION.md 2.3), so the same plans
  /// are periodic passes there: paid once, active until the expiry
  /// stored on-device, never auto-charged.
  bool get supportsAutoRenew => this == StoreFlavor.bazaar;
}

/// The three premium plans. Prices are the owner-approved launch
/// prices in Toman. The price *displayed* in the paywall comes
/// from the store's SKU details whenever the store answers (Myket
/// rule: displayed price must equal paid price); these constants
/// are the fallback shown before/without a store answer, and the
/// paywall says the store shows the final price before payment.
enum PremiumPlan {
  monthly(
    sku: 'premium_monthly',
    priceToman: 149000,
    period: Duration(days: 30),
  ),
  yearly(
    sku: 'premium_yearly',
    priceToman: 990000,
    period: Duration(days: 365),
  ),
  lifetime(sku: 'premium_lifetime', priceToman: 2490000, period: null);

  const PremiumPlan({
    required this.sku,
    required this.priceToman,
    required this.period,
  });

  /// Proposed store product id (register exactly this in both
  /// panels — ids are immutable once created).
  final String sku;

  /// Owner-approved price in Toman (fallback display value).
  final int priceToman;

  /// Nominal period for a pass/subscription; null = lifetime.
  /// For a Bazaar subscription the store's own expiry wins; this
  /// is only used to compute a Myket pass expiry at purchase time
  /// and for honest paywall copy.
  final Duration? period;

  bool get isLifetime => period == null;

  static PremiumPlan? fromSku(String sku) {
    for (final plan in values) {
      if (plan.sku == sku) return plan;
    }
    return null;
  }
}

/// Compile-time billing configuration for this build.
abstract final class BillingConfig {
  /// Store flavor for this build, from
  /// `--dart-define=LIFEOS_STORE=bazaar|myket|dev`. Defaults to
  /// [StoreFlavor.dev], which has no store and says so honestly.
  static final StoreFlavor store = StoreFlavor.fromName(
    const String.fromEnvironment('LIFEOS_STORE', defaultValue: 'dev'),
  );

  /// Store RSA public key (Base64, as shown in the developer
  /// panel). EMPTY until the owner creates the store accounts —
  /// see STORE-SETUP.md. Injected at build time so the key never
  /// has to be edited into source by hand:
  /// `--dart-define=LIFEOS_BILLING_RSA_PUBLIC_KEY=<key>`.
  /// The same value must be passed to Gradle as
  /// `-PbillingRsaPublicKey=<key>` for the native verifier.
  static const String rsaPublicKey = String.fromEnvironment(
    'LIFEOS_BILLING_RSA_PUBLIC_KEY',
  );

  /// True only when a store flavor AND an RSA key are present.
  /// Without both, purchases cannot be verified and the UI must
  /// say so instead of pretending.
  static bool get purchasesConfigured =>
      store.isStoreBuild && rsaPublicKey.trim().isNotEmpty;

  /// All proposed SKUs, in paywall order (yearly is the hero but
  /// monthly/lifetime stay equally visible — no dark patterns).
  static const List<PremiumPlan> plans = [
    PremiumPlan.yearly,
    PremiumPlan.monthly,
    PremiumPlan.lifetime,
  ];

  /// Free-tier caps (owner decision). The cap blocks *creating*
  /// one more; existing over-cap data is never deleted, hidden or
  /// made unreadable (MONETIZATION.md section 1).
  static const int freeHabitCap = 5;
  static const int freeGoalCap = 1;

  /// Local trial length. No payment info, no auto-charge, once
  /// per install.
  static const Duration trialDuration = Duration(days: 7);

  /// How long a verified premium license keeps working offline
  /// after the last successful store verification (owner decision:
  /// 7 days; MONETIZATION.md proposed 14, the task decision wins).
  static const Duration offlineGrace = Duration(days: 7);
}
