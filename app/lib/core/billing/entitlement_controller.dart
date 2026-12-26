import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/database/app_database.dart';
import '../lock/app_lock.dart';
import '../notifications/boot_reschedule.dart';
import 'billing_config.dart';
import 'billing_repository.dart';
import 'entitlement.dart';
import 'license_cache.dart';

/// Evidence that this install predates the monetization build,
/// gathered ONCE on the first launch of that build.
///
/// Mechanism (and its limits, honestly):
/// * The check runs in `main()` bootstrap, before the first frame
///   and before onboarding can complete. That timing is the whole
///   mechanism: on a fresh install of the monetization build,
///   SharedPreferences is still empty, onboarding is unseen and
///   the database holds no user rows; on an upgraded 1.0.0 install
///   at least one of those is already true.
/// * The decision is then persisted in the signed license record
///   (`epochChecked` + `grandfathered`) and never re-derived, so
///   later data creation/deletion cannot flip it. Settings
///   "reset" (SharedPreferences wipe) and delete-all-data do NOT
///   clear the license record: it holds no personal content, and
///   wiping it would revoke an earned permanent entitlement and
///   reset the one-time trial.
/// * Limits: uninstall/reinstall or clearing app storage loses
///   grandfathering (no account/server exists to restore it from
///   — documented for support in STORE-SETUP.md). A 1.0.0 install
///   that was never opened before upgrading leaves no evidence
///   and is treated as fresh; that user also never used the free
///   features being grandfathered. A rooted device can forge the
///   record; accepted, see license_cache.dart.
class PreMonetizationEvidence {
  const PreMonetizationEvidence({
    this.onboardingSeen = false,
    this.hasLegacyPrefs = false,
    this.hasUserData = false,
    this.hasAppLockRecord = false,
  });

  final bool onboardingSeen;
  final bool hasLegacyPrefs;
  final bool hasUserData;
  final bool hasAppLockRecord;

  bool get isPreMonetizationInstall =>
      onboardingSeen || hasLegacyPrefs || hasUserData || hasAppLockRecord;
}

/// Gathers [PreMonetizationEvidence] from the real stores. Must be
/// called before anything writes prefs for this build (in
/// particular before the boot-reschedule callback handle is
/// stored, which is excluded below anyway).
Future<PreMonetizationEvidence> gatherPreMonetizationEvidence({
  required SharedPreferences prefs,
  required AppDatabase database,
}) async {
  final legacyKeys = prefs
      .getKeys()
      .where((key) => key != bootRescheduleCallbackHandleKey)
      .toList();
  var hasUserData = false;
  try {
    final rows = await database
        .customSelect(
          'SELECT '
          '(SELECT COUNT(*) FROM habits WHERE deleted_at IS NULL) + '
          '(SELECT COUNT(*) FROM tasks WHERE deleted_at IS NULL) + '
          '(SELECT COUNT(*) FROM goals WHERE deleted_at IS NULL) '
          'AS user_rows',
        )
        .get();
    hasUserData = (rows.first.read<int>('user_rows')) > 0;
  } catch (_) {
    // A database that cannot be read yet must not crash bootstrap;
    // prefs evidence still decides. Failing closed here would
    // punish exactly the upgraders grandfathering protects, so
    // the prefs signals above remain authoritative on their own.
    hasUserData = false;
  }
  var hasAppLockRecord = false;
  try {
    const storage = FlutterSecureStorage(
      aOptions: AndroidOptions(resetOnError: false),
    );
    hasAppLockRecord =
        await storage.read(key: SecureAppLockStore.storageKey) != null;
  } catch (_) {
    hasAppLockRecord = false;
  }
  return PreMonetizationEvidence(
    onboardingSeen: prefs.getBool('onboarding_seen') == true,
    hasLegacyPrefs: legacyKeys.isNotEmpty,
    hasUserData: hasUserData,
    hasAppLockRecord: hasAppLockRecord,
  );
}

/// Runs the one-time epoch check and returns the license record
/// to seed the controller with. Called from `main()` bootstrap
/// before the first frame; safe to call again (a checked record
/// is returned unchanged).
Future<LicenseRecord> runMonetizationEpochCheck({
  required LicenseStore store,
  required Future<PreMonetizationEvidence> Function() gatherEvidence,
}) async {
  final existing = await store.read();
  if (existing != null && existing.epochChecked) return existing;
  final evidence = await gatherEvidence();
  final record = (existing ?? const LicenseRecord()).copyWith(
    epochChecked: true,
    grandfathered: evidence.isPreMonetizationInstall,
  );
  await store.write(record);
  return record;
}

/// Everything the UI needs about premium, in one state object.
class EntitlementState {
  const EntitlementState({
    required this.entitlement,
    required this.record,
    this.products,
    this.storeReachable = false,
    this.busy = false,
    this.lastError,
  });

  final Entitlement entitlement;
  final LicenseRecord record;

  /// Store-priced products once the store answered; null before.
  final List<BillingProduct>? products;

  /// Whether the last store query succeeded. False + a cached
  /// purchase is what activates the offline grace.
  final bool storeReachable;

  final bool busy;
  final BillingErrorKind? lastError;

  bool isPremiumAt(DateTime now) => entitlement.isPremiumAt(now);

  TrialState trialStateAt(DateTime now) =>
      computeTrialState(trialStartedAt: record.trialStartedAt, now: now);

  /// Price to display for [plan]: the store's price when known,
  /// otherwise the owner-approved config price.
  int displayPriceToman(PremiumPlan plan) {
    for (final product in products ?? const <BillingProduct>[]) {
      if (product.plan == plan) return product.priceToman;
    }
    return plan.priceToman;
  }

  EntitlementState copyWith({
    Entitlement? entitlement,
    LicenseRecord? record,
    List<BillingProduct>? products,
    bool? storeReachable,
    bool? busy,
    BillingErrorKind? lastError,
    bool clearError = false,
  }) {
    return EntitlementState(
      entitlement: entitlement ?? this.entitlement,
      record: record ?? this.record,
      products: products ?? this.products,
      storeReachable: storeReachable ?? this.storeReachable,
      busy: busy ?? this.busy,
      lastError: clearError ? null : (lastError ?? this.lastError),
    );
  }
}

final licenseStoreProvider = Provider<LicenseStore>(
  (ref) => SecureLicenseStore(),
);

final billingRepositoryProvider = Provider<BillingRepository>(
  (ref) => createBillingRepository(),
);

/// Seeded from `main()` with the epoch-checked record so the
/// first frame already knows grandfathering/trial state and no
/// gated surface flashes locked-then-unlocked (or vice versa).
final initialLicenseRecordProvider = Provider<LicenseRecord>(
  (ref) => const LicenseRecord(),
);

class EntitlementController extends StateNotifier<EntitlementState> {
  EntitlementController({
    required LicenseStore store,
    required BillingRepository billing,
    required LicenseRecord initialRecord,
    DateTime Function()? clock,
  }) : _store = store,
       _billing = billing,
       _clock = clock ?? DateTime.now,
       super(
         EntitlementState(
           record: initialRecord,
           entitlement: _resolve(
             initialRecord,
             clock?.call() ?? DateTime.now(),
             storeReachable: false,
           ),
         ),
       );

  final LicenseStore _store;
  final BillingRepository _billing;
  final DateTime Function() _clock;

  static Entitlement _resolve(
    LicenseRecord record,
    DateTime now, {
    required bool storeReachable,
  }) {
    return resolveEntitlement(
      now: now,
      grandfathered: record.grandfathered,
      purchase: record.purchase,
      trialEndsAt: trialEndsAt(record.trialStartedAt),
      storeReachable: storeReachable,
    );
  }

  void _publish(LicenseRecord record, {bool? storeReachable}) {
    final reachable = storeReachable ?? state.storeReachable;
    state = state.copyWith(
      record: record,
      storeReachable: reachable,
      entitlement: _resolve(record, _clock(), storeReachable: reachable),
    );
  }

  /// Silent store re-verification on launch / paywall open.
  /// Failure is not an error state: the signed cache + offline
  /// grace decide, and [EntitlementState.storeReachable] records
  /// that the store could not confirm. A store-confirmed "no
  /// purchase" clears a lapsed cached purchase (end of paid
  /// period -> free, data untouched). Grandfathered access is
  /// never revoked by a store answer.
  Future<void> refreshFromStore() async {
    if (!BillingConfig.purchasesConfigured) {
      _publish(state.record, storeReachable: false);
      return;
    }
    try {
      final products = await _billing.products();
      final restored = await _billing.restore();
      var record = state.record;
      if (restored != null) {
        record = record.copyWith(
          purchase: _stronger(record.purchase, restored),
        );
      } else if (record.purchase != null &&
          !record.purchase!.isActiveAt(_clock())) {
        record = record.copyWith(clearPurchase: true);
      }
      await _store.write(record);
      state = state.copyWith(products: products, clearError: true);
      _publish(record, storeReachable: true);
    } on BillingException catch (e) {
      state = state.copyWith(lastError: e.kind);
      _publish(state.record, storeReachable: false);
    }
  }

  /// Starts the 7-day local trial. No payment info is asked, no
  /// store is contacted, nothing auto-charges at the end — access
  /// simply returns to free. Once per install: a second call
  /// after expiry is a no-op returning false.
  Future<bool> startTrial() async {
    if (state.record.trialStartedAt != null) return false;
    if (state.entitlement.isPremiumAt(_clock())) return false;
    final record = state.record.copyWith(trialStartedAt: _clock());
    await _store.write(record);
    _publish(record);
    return true;
  }

  /// Buys [plan] through the store. Returns true only on a
  /// store-verified purchase; every failure is recorded in
  /// [EntitlementState.lastError] for honest UI copy and returns
  /// false. Never grants premium locally on failure.
  Future<bool> purchase(PremiumPlan plan) async {
    if (state.busy) return false;
    state = state.copyWith(busy: true, clearError: true);
    try {
      final purchase = await _billing.purchase(plan);
      final record = state.record.copyWith(purchase: purchase);
      await _store.write(record);
      _publish(record, storeReachable: true);
      return true;
    } on BillingException catch (e) {
      state = state.copyWith(lastError: e.kind);
      return false;
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  /// «بازیابی خرید» — re-query the store and apply whatever it
  /// confirms. Returns true when an active purchase was found.
  Future<bool> restore() async {
    if (state.busy) return false;
    state = state.copyWith(busy: true, clearError: true);
    try {
      final restored = await _billing.restore();
      if (restored == null) {
        _publish(state.record, storeReachable: true);
        return false;
      }
      final record = state.record.copyWith(
        purchase: _stronger(state.record.purchase, restored),
      );
      await _store.write(record);
      _publish(record, storeReachable: true);
      return restored.isActiveAt(_clock());
    } on BillingException catch (e) {
      state = state.copyWith(lastError: e.kind);
      _publish(state.record, storeReachable: false);
      return false;
    } finally {
      state = state.copyWith(busy: false);
    }
  }

  /// The purchase with the later expiry wins. A Myket timed pass
  /// is consumed at purchase, so restore can only re-report an
  /// unconsumed (possibly older/shorter) pass; it must never
  /// shorten an active cached license. Same for a Bazaar restore
  /// racing a renewal.
  static VerifiedPurchase _stronger(
    VerifiedPurchase? cached,
    VerifiedPurchase restored,
  ) {
    final cachedExpiry = cached?.expiresAt;
    final restoredExpiry = restored.expiresAt;
    if (cached == null || cachedExpiry == null) return restored;
    if (restoredExpiry == null) return cached;
    return restoredExpiry.isAfter(cachedExpiry) ? restored : cached;
  }
}

final entitlementControllerProvider =
    StateNotifierProvider<EntitlementController, EntitlementState>((ref) {
      return EntitlementController(
        store: ref.watch(licenseStoreProvider),
        billing: ref.watch(billingRepositoryProvider),
        initialRecord: ref.watch(initialLicenseRecordProvider),
      );
    });
