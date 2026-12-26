import 'billing_config.dart';

/// Central entitlement model (MONETIZATION.md 4.2): ONE source of
/// truth every gated widget reads. No page talks to a billing SDK
/// directly; pages read `entitlementControllerProvider` and ask
/// [Entitlement.hasFeature] / the free-cap helpers below.
///
/// This file is pure Dart (no Flutter, no I/O) so the whole
/// resolution logic is unit-testable with a fake clock.

/// Named premium feature flags. Adding/removing a flag here is the
/// only place the free/premium split changes; gated widgets name
/// the flag they need instead of checking `isPremium` ad hoc, so a
/// future split change (or per-feature grandfathering) needs no
/// page surgery.
enum PremiumFeature {
  /// More than [BillingConfig.freeHabitCap] active habits.
  unlimitedHabits('premium.habits.unlimited'),

  /// More than [BillingConfig.freeGoalCap] active goals.
  unlimitedGoals('premium.goals.unlimited'),

  /// Full weekly report card (trend, mood, insight, image export).
  /// The daily rule-based coach suggestion stays free.
  weeklyReport('premium.report.weekly'),

  /// Advanced coach: specialists / cross-module patterns.
  advancedCoach('premium.coach.advanced'),

  /// Daily automatic encrypted backup. Manual encrypted backup and
  /// restoring ANY existing backup (incl. old auto-backups) are
  /// always free — data safety is never held hostage.
  autoBackup('premium.backup.auto'),

  /// Extra garden themes beyond the full light/dark base theme.
  extraThemes('premium.themes.extra'),

  /// Home-screen widget with live garden counts.
  homeWidget('premium.widget.home'),

  /// Whole-app lock (PIN + biometric). Enabling it is premium;
  /// an already-enabled lock is never switched off by an expiry —
  /// the user can always unlock and disable it for free.
  appLock('premium.lock.app'),

  /// Depth of every module (advanced recurrence, custom focus
  /// durations/sounds, full spaced repetition, trend reports…).
  /// Reserved flag for module-depth gates as they land; nothing
  /// that is free today moves behind it for existing users.
  allModulesDepth('premium.modules.depth');

  const PremiumFeature(this.flagName);

  /// Stable flag identifier, e.g. for support/debugging copy.
  final String flagName;
}

/// Where the current premium access comes from.
enum EntitlementSource {
  free,
  trial,
  subscription,
  periodicPass,
  lifetime,
  grandfathered,
  cachedGrace,
}

/// How a purchase renews. Bazaar subscriptions auto-renew until
/// cancelled in Bazaar; Myket periodic passes never auto-charge —
/// the user buys the next pass when they want it.
enum PurchaseKind { subscription, periodicPass, lifetime }

/// A store-verified purchase, as reported by the store SDK and
/// cached (signed) on-device.
class VerifiedPurchase {
  const VerifiedPurchase({
    required this.sku,
    required this.kind,
    required this.verifiedAt,
    this.expiresAt,
    this.orderId,
  });

  final String sku;
  final PurchaseKind kind;

  /// When the store last confirmed this purchase.
  final DateTime verifiedAt;

  /// End of the paid period; null for lifetime.
  final DateTime? expiresAt;

  /// Store order id, when the SDK provides one. Never sent
  /// anywhere by this app; kept only for support/restore display.
  final String? orderId;

  PremiumPlan? get plan => PremiumPlan.fromSku(sku);
  bool get isLifetime => kind == PurchaseKind.lifetime;

  bool isActiveAt(DateTime now) =>
      isLifetime || (expiresAt != null && now.isBefore(expiresAt!));

  Map<String, Object?> toJson() => {
    'sku': sku,
    'kind': kind.name,
    'verifiedAt': verifiedAt.millisecondsSinceEpoch,
    'expiresAt': expiresAt?.millisecondsSinceEpoch,
    'orderId': orderId,
  };

  static VerifiedPurchase? fromJson(Map<String, Object?> json) {
    final sku = json['sku'];
    final verifiedAt = json['verifiedAt'];
    if (sku is! String || verifiedAt is! int) return null;
    final expiresAt = json['expiresAt'];
    final orderId = json['orderId'];
    final kind = PurchaseKind.values.firstWhere(
      (k) => k.name == json['kind'],
      orElse: () =>
          expiresAt is int ? PurchaseKind.periodicPass : PurchaseKind.lifetime,
    );
    return VerifiedPurchase(
      sku: sku,
      kind: kind,
      verifiedAt: DateTime.fromMillisecondsSinceEpoch(verifiedAt),
      expiresAt: expiresAt is int
          ? DateTime.fromMillisecondsSinceEpoch(expiresAt)
          : null,
      orderId: orderId is String ? orderId : null,
    );
  }
}

/// The resolved entitlement at a moment in time.
class Entitlement {
  const Entitlement({
    required this.source,
    this.expiresAt,
    this.grandfathered = false,
  });

  const Entitlement.free()
    : source = EntitlementSource.free,
      expiresAt = null,
      grandfathered = false;

  final EntitlementSource source;

  /// When premium ends; null for free / lifetime / grandfathered.
  final DateTime? expiresAt;

  /// True for pre-monetization (1.0.0) users: lifetime premium,
  /// free, forever. Never expires, never re-checked against a
  /// store.
  final bool grandfathered;

  bool isPremiumAt(DateTime now) {
    switch (source) {
      case EntitlementSource.free:
        return false;
      case EntitlementSource.lifetime:
      case EntitlementSource.grandfathered:
        return true;
      case EntitlementSource.trial:
      case EntitlementSource.subscription:
      case EntitlementSource.periodicPass:
      case EntitlementSource.cachedGrace:
        return expiresAt != null && now.isBefore(expiresAt!);
    }
  }

  /// Per-feature flag check. Today every flag follows premium;
  /// the indirection is the point (see [PremiumFeature]).
  bool hasFeature(PremiumFeature feature, {required DateTime now}) =>
      isPremiumAt(now);

  /// Whole days of premium left (ceil), or null when premium does
  /// not expire / is not active.
  int? daysRemainingAt(DateTime now) {
    if (!isPremiumAt(now) || expiresAt == null) return null;
    final remaining = expiresAt!.difference(now);
    return (remaining.inHours / 24).ceil().clamp(0, 1 << 30);
  }

  @override
  bool operator ==(Object other) =>
      other is Entitlement &&
      other.source == source &&
      other.expiresAt == expiresAt &&
      other.grandfathered == grandfathered;

  @override
  int get hashCode => Object.hash(source, expiresAt, grandfathered);
}

/// Resolves the effective entitlement from every local signal.
///
/// Precedence (strongest first): grandfathered lifetime > lifetime
/// purchase > active subscription/pass > active trial > offline
/// grace from the signed cache > free.
///
/// Offline grace: when the store could not be reached
/// ([storeReachable] false) and the last verified purchase was
/// premium, access continues until
/// `max(paidExpiry, lastVerifiedAt) + offlineGrace`. When the
/// store IS reachable and reports no active purchase, grace does
/// not apply — a confirmed expiry/lapse returns to free at the end
/// of the paid period, gracefully (data untouched).
Entitlement resolveEntitlement({
  required DateTime now,
  required bool grandfathered,
  VerifiedPurchase? purchase,
  DateTime? trialEndsAt,
  bool storeReachable = true,
  Duration offlineGrace = BillingConfig.offlineGrace,
}) {
  if (grandfathered) {
    return const Entitlement(
      source: EntitlementSource.grandfathered,
      grandfathered: true,
    );
  }
  if (purchase != null && purchase.isLifetime) {
    return Entitlement(
      source: EntitlementSource.lifetime,
      grandfathered: grandfathered,
    );
  }
  if (purchase != null && purchase.isActiveAt(now)) {
    return Entitlement(
      source: purchase.kind == PurchaseKind.subscription
          ? EntitlementSource.subscription
          : EntitlementSource.periodicPass,
      expiresAt: purchase.expiresAt,
    );
  }
  if (trialEndsAt != null && now.isBefore(trialEndsAt)) {
    return Entitlement(source: EntitlementSource.trial, expiresAt: trialEndsAt);
  }
  if (!storeReachable && purchase != null && !purchase.isLifetime) {
    final paidExpiry = purchase.expiresAt;
    final graceBase =
        paidExpiry != null && paidExpiry.isAfter(purchase.verifiedAt)
        ? paidExpiry
        : purchase.verifiedAt;
    final graceUntil = graceBase.add(offlineGrace);
    if (now.isBefore(graceUntil)) {
      return Entitlement(
        source: EntitlementSource.cachedGrace,
        expiresAt: graceUntil,
      );
    }
  }
  return Entitlement.free().copyWithGrandfathered(grandfathered);
}

extension on Entitlement {
  Entitlement copyWithGrandfathered(bool value) =>
      Entitlement(source: source, expiresAt: expiresAt, grandfathered: value);
}

/// Free-cap checks. The cap only blocks CREATION of one more item;
/// existing over-cap items (premium expiry, grandfathering edge,
/// restore) stay fully readable and checkable — see
/// MONETIZATION.md section 1. Callers show the paywall at the
/// moment of value when these return false.
bool canCreateHabit({required int activeHabitCount, required bool isPremium}) =>
    isPremium || activeHabitCount < BillingConfig.freeHabitCap;

bool canCreateGoal({required int activeGoalCount, required bool isPremium}) =>
    isPremium || activeGoalCount < BillingConfig.freeGoalCap;

/// Trial state derived from the persisted start time.
enum TrialState { available, active, expired }

TrialState computeTrialState({
  DateTime? trialStartedAt,
  required DateTime now,
}) {
  if (trialStartedAt == null) return TrialState.available;
  final endsAt = trialStartedAt.add(BillingConfig.trialDuration);
  return now.isBefore(endsAt) ? TrialState.active : TrialState.expired;
}

DateTime? trialEndsAt(DateTime? trialStartedAt) =>
    trialStartedAt?.add(BillingConfig.trialDuration);
