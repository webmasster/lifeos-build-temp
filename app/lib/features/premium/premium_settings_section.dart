import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/billing/billing_config.dart';
import '../../core/billing/entitlement.dart';
import '../../core/billing/entitlement_controller.dart';
import '../../core/design_system/garden_components.dart'
    show GardenDirectionalIcon;
import '../coach/garden_presentation.dart';
import '../coach/v6_lane_widgets.dart' show ClayAssets, ClayImage;
import 'premium_gate.dart';
import '../../core/design_system/garden_icons.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Settings entry for premium (MONETIZATION.md 3): the permanent,
/// respectful home of subscription status. Shows the real state —
/// free / trial with Jalali end date / subscription / pass /
/// grandfathered — plus trial start, restore and the
/// paywall. Never a popup, never a nag.
class PremiumSettingsSection extends ConsumerWidget {
  const PremiumSettingsSection({super.key});

  String _statusTitle(AppStrings s, EntitlementState state, DateTime now) {
    if (state.record.grandfathered) return s.smLifetimePremiumAGiftFromTheApp;
    return switch (state.entitlement.source) {
      EntitlementSource.free => s.smFreeVersion,
      EntitlementSource.trial => s.smPremiumTrialWeek,
      EntitlementSource.subscription => s.smPremiumSubscriptionActive,
      EntitlementSource.periodicPass => s.smPremiumPassActive,
      EntitlementSource.grandfathered => s.smLifetimePremiumAGiftFromTheApp,
      EntitlementSource.cachedGrace => s.smPremiumActive,
    };
  }

  String _statusSubtitle(AppStrings s, EntitlementState state, DateTime now) {
    if (state.record.grandfathered) {
      return s.smAllOfPremiumIsFreeForever;
    }
    final entitlement = state.entitlement;
    final until = entitlement.expiresAt == null
        ? ''
        : s.smUntil.smArgs([s.smDate(entitlement.expiresAt!)]);
    return switch (entitlement.source) {
      EntitlementSource.free =>
        state.trialStateAt(now) == TrialState.available
            ? s.smTheDailyCoreIsFree
            : s.smTheDailyCoreIsFreeYourData,
      EntitlementSource.trial => () {
        final days = entitlement.daysRemainingAt(now);
        final left = days == null
            ? ''
            : s.smLeft.smArgs([
                days == 1 ? s.smOneDay : s.smDaysCount.smArgs([s.number(days)]),
              ]);
        return s.smAllOfPremiumIsOpen.smArgs([until, left]);
      }(),
      EntitlementSource.subscription =>
        s.smRenewalAndCancellationHappenInTheStore.smArgs([until]),
      EntitlementSource.periodicPass =>
        s.smNoAutoRenewalBuyAgainWheneverYou.smArgs([until]),
      EntitlementSource.grandfathered => s.smAllOfPremiumIsFreeForever,
      EntitlementSource.cachedGrace => s.smConnectToTheInternetOnceToVerify,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final state = ref.watch(entitlementControllerProvider);
    final now = DateTime.now();
    final isPremium = state.isPremiumAt(now);
    final trialAvailable =
        !isPremium && state.trialStateAt(now) == TrialState.available;

    return GardenGlassSection(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          ListTile(
            minTileHeight: 64,
            leading: ClayImage(
              ClayAssets.flower,
              size: 48,
              semanticLabel: s.smPremiumStatus,
            ),
            title: Text(s.smLifeManagementPremium),
            subtitle: Text(
              '${_statusTitle(s, state, now)} — '
              '${_statusSubtitle(s, state, now)}',
            ),
            trailing: const GardenDirectionalIcon(
              icon: GardenIcons.chevronRight,
            ),
            onTap: () => showPaywall(context, PaywallTrigger.settings),
          ),
          if (trialAvailable)
            ListTile(
              minTileHeight: 56,
              leading: const GardenIcon(GardenIcons.spaOutlined),
              title: Text(s.smStartTheFreeTrialWeek),
              subtitle: Text(
                s.smDaysNoPaymentUntil.smArgs([
                  s.smDate(now.add(BillingConfig.trialDuration)),
                ]),
              ),
              onTap: () async {
                final started = await ref
                    .read(entitlementControllerProvider.notifier)
                    .startTrial();
                if (started && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(s.smYourTrialWeekHasStartedTheWhole),
                    ),
                  );
                }
              },
            ),
          if (!isPremium)
            ListTile(
              minTileHeight: 56,
              leading: const GardenIcon(GardenIcons.restoreOutlined),
              title: Text(s.smRestorePurchase),
              subtitle: Text(s.smBoughtBeforeActivateItWithoutPayingAgain),
              onTap: () async {
                final found = await ref
                    .read(entitlementControllerProvider.notifier)
                    .restore();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      found
                          ? s.smYourPurchaseWasFoundAndPremiumIs
                          : s.smNoActivePurchaseFoundIfYouJust,
                    ),
                  ),
                );
              },
            ),
          // v10 declutter: no per-feature upsell rows here —
          // gated features offer the paywall at their own
          // moment of value; settings keeps one quiet status
          // row, one tap to the plans.
        ],
      ),
    );
  }
}
