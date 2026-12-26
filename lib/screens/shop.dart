import 'package:flutter/material.dart';

import '../mascot.dart';
import '../services/monetization.dart';
import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

/// Shop UI wired to the monetization interfaces. Until store accounts and
/// billing keys are connected, every purchase/ad action explains that
/// plainly: no fake purchase, ad view, or coin grant.
class ShopScreen extends StatelessWidget {
  final GameState state;
  final AdService adService;
  final BillingService billingService;
  const ShopScreen({
    super.key,
    required this.state,
    this.adService = const NotConfiguredAdService(),
    this.billingService = const NotConfiguredBillingService(),
  });

  bool get _configured => billingService.status == MonetizationStatus.ready;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: SvColors.paper,
            elevation: 0,
            title: const Text('فروشگاه سفر'),
            actions: [
              Padding(
                padding: const EdgeInsets.only(left: 16),
                child: CoinPill(coins: state.coins),
              ),
            ],
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Row(
                  children: [
                    const Mascot(mood: MascotMood.encourage, size: 92),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'سکه برای راهنماست؛ بازی اصلی همیشه رایگان می‌ماند. '
                        'خرید فقط از پرداخت رسمی $storeDisplayName انجام می‌شود.',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                _rewardedCard(context),
                const SizedBox(height: 16),
                for (final product in kShopProducts) ...[
                  _productCard(context, product),
                  const SizedBox(height: 12),
                ],
                const SizedBox(height: 6),
                Text(
                  'قیمت هر بسته در پنل $storeDisplayName تعیین و پیش از خرید به شما نشان داده می‌شود. '
                  'اگر خریدی انجام شود و سکه نرسد، از بخش «بازیابی خرید» در نسخهٔ انتشار استفاده کنید.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _rewardedCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: [SvColors.terra, SvColors.terraDark],
        ),
        borderRadius: BorderRadius.circular(SvRadius.lg),
        boxShadow: SvShadow.card,
      ),
      child: Row(
        children: [
          const Icon(
            Icons.smart_display_rounded,
            color: Colors.white,
            size: 38,
          ),
          const SizedBox(width: 14),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'سکهٔ رایگان با تبلیغ',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'یک ویدیوی کوتاه ببین و سکه بگیر؛ فقط وقتی خودت بخواهی.',
                  style: TextStyle(
                    color: Color(0xFFFFE3D3),
                    fontSize: 13.5,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: () => _onRewarded(context),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: SvColors.terraDark,
              minimumSize: const Size(0, 46),
            ),
            child: const Text('تماشا'),
          ),
        ],
      ),
    );
  }

  Widget _productCard(BuildContext context, ShopProduct product) {
    final owned = product.removeAds && state.adsRemoved;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: SvColors.card,
        borderRadius: BorderRadius.circular(SvRadius.lg),
        border: Border.all(color: SvColors.line),
        boxShadow: SvShadow.soft,
      ),
      child: Row(
        children: [
          Container(
            width: 56,
            height: 56,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: product.removeAds
                  ? SvColors.tealSoft
                  : const Color(0xFFFFF0D6),
              borderRadius: BorderRadius.circular(17),
            ),
            child: product.removeAds
                ? const Icon(
                    Icons.block_rounded,
                    color: SvColors.teal,
                    size: 28,
                  )
                : const CoinIcon(size: 32),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.titleFa,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 3),
                Text(
                  product.subtitleFa,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          FilledButton(
            onPressed: owned ? null : () => _onPurchase(context, product),
            child: Text(owned ? 'فعال است' : 'خرید'),
          ),
        ],
      ),
    );
  }

  Future<void> _onRewarded(BuildContext context) async {
    if (adService.status != MonetizationStatus.ready) {
      await _notReadyDialog(
        context,
        title: 'تبلیغ هنوز فعال نیست',
        body:
            'شبکهٔ تبلیغاتی هنوز به بازی وصل نشده است؛ پس ویدیویی نشان داده نمی‌شود و سکه‌ای هم به‌صورت ساختگی داده نمی‌شود. '
            'با اتصال شبکهٔ تبلیغات در نسخهٔ انتشار، این دکمه فعال می‌شود.',
      );
      return;
    }
    final earned = await adService.showRewarded();
    if (earned) state.addCoins(50);
  }

  Future<void> _onPurchase(BuildContext context, ShopProduct product) async {
    if (!_configured) {
      await _notReadyDialog(
        context,
        title: 'خرید هنوز فعال نیست',
        body:
            'حساب توسعه‌دهنده و پرداخت درون‌برنامه‌ای $storeDisplayName هنوز راه‌اندازی نشده است؛ '
            'پس پولی گرفته نمی‌شود و خرید ساختگی هم انجام نمی‌شود. '
            'در نسخهٔ انتشار، «${product.titleFa}» با پرداخت رسمی همان مارکت فعال می‌شود.',
      );
      return;
    }
    final ok = await billingService.purchase(product);
    if (!ok || !context.mounted) return;
    if (product.coins > 0) state.addCoins(product.coins);
    // remove-ads entitlement is applied by the real billing implementation
    // after receipt verification (see README checklist).
  }

  Future<void> _notReadyDialog(
    BuildContext context, {
    required String title,
    required String body,
  }) {
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(body, style: const TextStyle(height: 1.6)),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('فهمیدم'),
          ),
        ],
      ),
    );
  }
}
