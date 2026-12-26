import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/billing/billing_config.dart';
import '../../core/billing/entitlement.dart';
import '../../core/billing/entitlement_controller.dart';
import '../../core/design_system/garden_components.dart'
    show GardenDirectionalIcon;
import '../../core/time/jalali.dart';
import '../coach/garden_presentation.dart';
import '../coach/v6_lane_widgets.dart' show ClayAssets, ClayImage;
import 'premium_gate.dart';
import '../../core/design_system/garden_icons.dart';

/// Settings entry for premium (MONETIZATION.md 3): the permanent,
/// respectful home of subscription status. Shows the real state —
/// free / trial with Jalali end date / subscription / pass /
/// lifetime / grandfathered — plus trial start, restore and the
/// paywall. Never a popup, never a nag.
class PremiumSettingsSection extends ConsumerWidget {
  const PremiumSettingsSection({super.key});

  String _statusTitle(EntitlementState state, DateTime now) {
    if (state.record.grandfathered) return 'پریمیوم مادام‌العمر، هدیهٔ باغ';
    return switch (state.entitlement.source) {
      EntitlementSource.free => 'نسخهٔ رایگان',
      EntitlementSource.trial => 'هفتهٔ آزمایشی پریمیوم',
      EntitlementSource.subscription => 'اشتراک پریمیوم فعاله',
      EntitlementSource.periodicPass => 'گذرنامهٔ پریمیوم فعاله',
      EntitlementSource.lifetime => 'پریمیوم مادام‌العمر',
      EntitlementSource.grandfathered => 'پریمیوم مادام‌العمر، هدیهٔ باغ',
      EntitlementSource.cachedGrace => 'پریمیوم فعاله',
    };
  }

  String _statusSubtitle(EntitlementState state, DateTime now) {
    if (state.record.grandfathered) {
      return 'همهٔ پریمیوم برای همیشه رایگانه.';
    }
    final entitlement = state.entitlement;
    final until = entitlement.expiresAt == null
        ? ''
        : ' تا ${formatJalali(entitlement.expiresAt!)}';
    return switch (entitlement.source) {
      EntitlementSource.free =>
        state.trialStateAt(now) == TrialState.available
            ? 'هستهٔ روزانه رایگانه.'
            : 'هستهٔ روزانه رایگانه؛ داده‌ت قفل نمی‌شه.',
      EntitlementSource.trial => () {
        final days = entitlement.daysRemainingAt(now);
        final left = days == null
            ? ''
            : '؛ ${days == 1 ? '۱ روز' : '${gardenFaNum(days)} روز'} مونده';
        return 'همهٔ پریمیوم بازه$until$left.';
      }(),
      EntitlementSource.subscription =>
        'تمدید و لغوش از فروشگاه انجام می‌شه$until.',
      EntitlementSource.periodicPass =>
        'تمدید خودکار نداره$until؛ هر وقت خواستی دوباره می‌خری.',
      EntitlementSource.lifetime => 'یک بار خریدی، برای همیشه مال توئه.',
      EntitlementSource.grandfathered => 'همهٔ پریمیوم برای همیشه رایگانه.',
      EntitlementSource.cachedGrace =>
        'برای تأیید اشتراک یه بار به اینترنت وصل شو تا '
            'وضعیتت تازه بشه؛ فعلاً همه‌چیز بازه.',
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
            leading: const ClayImage(
              ClayAssets.flower,
              size: 48,
              semanticLabel: 'وضعیت پریمیوم',
            ),
            title: const Text('باغ زنده پریمیوم'),
            subtitle: Text(
              '${_statusTitle(state, now)} — '
              '${_statusSubtitle(state, now)}',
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
              title: const Text('شروع هفتهٔ آزمایشی رایگان'),
              subtitle: Text(
                '۷ روز، بدون پرداخت؛ تا '
                '${formatJalali(now.add(BillingConfig.trialDuration))}.',
              ),
              onTap: () async {
                final started = await ref
                    .read(entitlementControllerProvider.notifier)
                    .startTrial();
                if (started && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('هفتهٔ آزمایشی‌ت شروع شد؛ همهٔ باغ بازه.'),
                    ),
                  );
                }
              },
            ),
          if (!isPremium)
            ListTile(
              minTileHeight: 56,
              leading: const GardenIcon(GardenIcons.restoreOutlined),
              title: const Text('بازیابی خرید'),
              subtitle: const Text('قبلاً خریدی؟ بدون پرداخت دوباره فعالش کن.'),
              onTap: () async {
                final found = await ref
                    .read(entitlementControllerProvider.notifier)
                    .restore();
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      found
                          ? 'خریدت پیدا و پریمیوم فعال شد.'
                          : 'خرید فعالی پیدا نشد. اگه تازه خریدی، '
                                'یه بار دیگه تلاش کن.',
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
