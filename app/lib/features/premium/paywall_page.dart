import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/billing/billing_config.dart';
import '../../core/billing/billing_repository.dart';
import '../../core/billing/entitlement.dart';
import '../../core/billing/entitlement_controller.dart';
import '../../core/design_system/garden_components.dart'
    show
        BlackPillButton,
        GardenLiquidSurface,
        GardenMaterialLevel,
        GardenPressable,
        GardenV6Context,
        GardenV6Tokens,
        MeshHero;
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart'
    show GardenEntrance, GardenGlassSection, GardenSectionHeader;
import '../coach/v6_lane_widgets.dart';
import 'premium_gate.dart';
import '../../core/design_system/garden_icons.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Garden paywall v3 Liquid Glass (MONETIZATION.md 3):
/// transparent price / period / cancellation on the page itself,
/// yearly as the hero card with six-month and monthly equally
/// visible (the only three plans — owner order 2026-12-26),
/// a clear close and
/// a sticky «فعلاً نه» exit the same
/// height as its pair, no countdowns, no pre-ticked anything,
/// no shaming copy. Shown only at moments of value (see
/// [PaywallTrigger]) or from settings — never on first run.
///
/// Materials: fake content glass cards, sunken timeline, chrome
/// sticky bar with live blur OFF (the body never scrolls under
/// it, so the blur budget stays untouched), and exactly one
/// glassProminent — the buy action. Prices come from billing
/// config/state untouched (۱۴۹٬۰۰۰ / ۵۹۰٬۰۰۰ / ۹۹۰٬۰۰۰ تومان).
///
/// When purchases are not configured (no store accounts/RSA yet —
/// STORE-SETUP.md), the page says so honestly and the buy button
/// is disabled; the free trial still works because it is local.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, required this.trigger});

  final PaywallTrigger trigger;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  AppStrings get s => ref.read(appStringsProvider);

  PremiumPlan _selected = PremiumPlan.yearly;

  @override
  void initState() {
    super.initState();
    // Store prices + silent re-verification, best-effort. Failure
    // keeps config prices and the honest final-price note.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(entitlementControllerProvider.notifier).refreshFromStore();
    });
  }

  String get _storeName => switch (BillingConfig.store) {
    StoreFlavor.bazaar => s.smCafeBazaar,
    StoreFlavor.myket => s.smMyket,
    StoreFlavor.play => s.smGooglePlay,
    _ => s.smTheStore,
  };

  String _planTitle(PremiumPlan plan) => switch (plan) {
    PremiumPlan.monthly => s.smMonthly,
    PremiumPlan.sixMonths => s.smSixMonths,
    PremiumPlan.yearly => s.smYearly,
  };

  String _planPeriodCopy(PremiumPlan plan, int priceToman) {
    // Price already sits big on the card; copy carries only the
    // period + renewal terms (v8, no repeated price).
    return switch (plan) {
      PremiumPlan.monthly =>
        BillingConfig.store.supportsAutoRenew
            ? s.smEveryMonthAutoRenewsOnCancelAnytime.smArgs([_storeName])
            : s.smDaysNoAutoRenewal,
      PremiumPlan.sixMonths =>
        BillingConfig.store.supportsAutoRenew
            ? s.smEverySixMonthsAutoRenewsOnCancelAnytime.smArgs([_storeName])
            : s.smSixMonthsNoAutoRenewal,
      PremiumPlan.yearly =>
        BillingConfig.store.supportsAutoRenew
            ? s.smEveryYearTomanMonthAutoRenewsOn.smArgs([
                s.number((priceToman / 12).round()),
                _storeName,
              ])
            : s.smMonthsTomanMonthNoAutoRenewal.smArgs([
                s.number((priceToman / 12).round()),
              ]),
    };
  }

  String _errorCopy(BillingErrorKind kind) => switch (kind) {
    BillingErrorKind.notConfigured => s.smPurchasesAreNotActiveInThisVersion,
    BillingErrorKind.storeUnavailable =>
      s.smIsNotAvailableRightNowCheckYour.smArgs([_storeName]),
    BillingErrorKind.userCancelled => s.smYouClosedThePurchaseNoProblemYour,
    BillingErrorKind.verificationFailed =>
      s.smThePurchaseReceiptCouldNotBeVerified.smArgs([_storeName]),
    BillingErrorKind.unknown => s.smThePurchaseDidNotCompleteTryOnce,
  };

  Future<void> _buy() async {
    final ok = await ref
        .read(entitlementControllerProvider.notifier)
        .purchase(_selected);
    if (!mounted) return;
    if (ok) {
      _showMessage(s.smYourPremiumIsActiveWelcomeToThe);
      Navigator.of(context).pop();
    }
  }

  Future<void> _restore() async {
    final found = await ref
        .read(entitlementControllerProvider.notifier)
        .restore();
    if (!mounted) return;
    if (found) {
      _showMessage(s.smYourPurchaseWasFoundAndPremiumIs);
      Navigator.of(context).pop();
    } else if (ref.read(entitlementControllerProvider).lastError == null) {
      _showMessage(s.smNoActivePurchaseWasFoundForThis.smArgs([_storeName]));
    }
  }

  Future<void> _startTrial() async {
    final started = await ref
        .read(entitlementControllerProvider.notifier)
        .startTrial();
    if (!mounted) return;
    if (started) {
      final endsAt = DateTime.now().add(BillingConfig.trialDuration);
      _showMessage(s.smYourTrialWeekHasStartedAllOf.smArgs([s.smDate(endsAt)]));
      Navigator.of(context).pop();
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    final state = ref.watch(entitlementControllerProvider);
    final now = DateTime.now();
    final isPremium = state.isPremiumAt(now);
    final trialState = state.trialStateAt(now);
    final configured = BillingConfig.purchasesConfigured;

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.background,
        foregroundColor: tokens.onBackground,
        elevation: 0,
        leading: IconButton(
          icon: const GardenIcon(GardenIcons.closeRounded),
          tooltip: s.closeWord,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          s.smLifeManagementPremium,
          style: tokens
              .titleStyle(color: tokens.onBackground)
              .copyWith(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      // The buy pill and the respectful exit stay in reach at
      // every scroll position — the black buy action is visible
      // in the first viewport, never buried below the hero and
      // plan cards. «فعلاً نه» is exactly as tall as buy (56);
      // restore is the secondary text action under the pair.
      // Live blur is off: the body does not scroll under this bar.
      bottomNavigationBar: GardenLiquidSurface(
        level: GardenMaterialLevel.chrome,
        liveBlur: false,
        radius: const BorderRadius.vertical(
          top: Radius.circular(GardenRadius.sheet),
        ),
        shadowLevel: 3,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              GardenSpace.page,
              GardenSpace.s12,
              GardenSpace.page,
              GardenSpace.s12,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (!isPremium) ...[
                        Expanded(
                          flex: 2,
                          child: _GlassPrimaryAction(
                            label: state.busy
                                ? s.smConnectingTo.smArgs([_storeName])
                                : s.smBuyWith.smArgs([
                                    _planTitle(_selected),
                                    _storeName,
                                  ]),
                            onPressed: configured && !state.busy ? _buy : null,
                          ),
                        ),
                        const SizedBox(width: GardenSpace.cardGap),
                      ],
                      Expanded(
                        child: _GlassQuietAction(
                          label: s.smNotNow,
                          // Narrow slot: radius 20, never an oval.
                          radius: GardenV6Tokens.radiusButton,
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: GardenSpace.s4),
                TextButton(
                  onPressed: state.busy ? null : _restore,
                  style: TextButton.styleFrom(
                    foregroundColor: tokens.mutedText,
                    minimumSize: const Size(48, 48),
                    textStyle: tokens
                        .bodySmallStyle(color: tokens.mutedText)
                        .copyWith(fontWeight: FontWeight.w600),
                  ),
                  child: Text(s.smRestorePurchase),
                ),
              ],
            ),
          ),
        ),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s16,
            GardenSpace.page,
            GardenSpace.s24,
          ),
          children: [
            // v6 showcase hero: mesh gradient, the yearly price
            // as the giant number (the boldest element on the
            // page), clay trophy at the corner and the 3D plant
            // under it. Headline stays below on the card ground;
            // no live blur anywhere on this page.
            GardenEntrance(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  MeshHero(
                    eyebrow: s.smYearlyPlanSpecialOffer,
                    trailing: ClayImage(
                      ClayAssets.trophy,
                      size: 56,
                      semanticLabel: s.smDPremiumTrophy,
                    ),
                    value: s.smToman.smArgs([
                      s.number(state.displayPriceToman(PremiumPlan.yearly)),
                    ]),
                    label: s.smPerYearTomanMonth.smArgs([
                      s.number(
                        (state.displayPriceToman(PremiumPlan.yearly) / 12)
                            .round(),
                      ),
                    ]),
                    child: Semantics(
                      image: true,
                      label: s.smDBloomingPlantInAClayPot,
                      child: ExcludeSemantics(
                        child: Image.asset(
                          'assets/images/garden/plant_stage_5.webp',
                          width: 96,
                          height: 96,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stack) => GardenIcon(
                            GardenIcons.ecoOutlined,
                            size: 72,
                            color: tokens.cream,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: GardenSpace.s20),
                  Semantics(
                    header: true,
                    child: Text(
                      widget.trigger.headline,
                      // Leila hero, one per screen. Leila ships
                      // Light/Regular only: w400 (no synthetic
                      // bold) with a tall line box, or its
                      // ascenders clip.
                      style: tokens
                          .titleStyle(color: tokens.onSurface)
                          .copyWith(
                            fontSize: 26,
                            fontWeight: FontWeight.w600,
                            height: 1.5,
                          ),
                    ),
                  ),
                  const SizedBox(height: GardenSpace.s8),
                  Text(
                    widget.trigger.subheadline,
                    style: tokens
                        .bodySmallStyle(color: tokens.mutedText)
                        .copyWith(height: 1.8),
                  ),
                ],
              ),
            ),
            const SizedBox(height: GardenSpace.sectionGap),
            GardenSectionHeader(
              title: s.smChooseYourPlan,
              icon: GardenIcons.spaOutlined,
            ),
            const SizedBox(height: GardenSpace.sectionHeaderGap),
            if (state.record.grandfathered)
              _InfoCard(
                icon: GardenIcons.ecoOutlined,
                text: s.smYouAreAnEarlyUserLifetimePremium,
              )
            else if (isPremium)
              _InfoCard(
                icon: GardenIcons.ecoOutlined,
                text: _activePremiumCopy(state, now),
              ),
            if (!isPremium) ...[
              for (final plan in BillingConfig.plans) ...[
                _PlanCard(
                  title: _planTitle(plan),
                  copy: _planPeriodCopy(plan, state.displayPriceToman(plan)),
                  priceLabel: s.smToman.smArgs([
                    s.number(state.displayPriceToman(plan)),
                  ]),
                  hero: plan == PremiumPlan.yearly,
                  selected: _selected == plan,
                  onTap: () => setState(() => _selected = plan),
                ),
                const SizedBox(height: GardenSpace.cardGap),
              ],
              if (!configured)
                _InfoCard(
                  icon: GardenIcons.infoOutline,
                  text: s.smPurchasesAreNotActiveInThisVersion2.smArgs([
                    _storeName,
                  ]),
                ),
              // The page's ONE black pill lives in the sticky
              // bottom bar (visible in the first viewport);
              // when purchases are not configured it stays
              // honestly disabled there — never a fake button.
              if (trialState == TrialState.available) ...[
                const SizedBox(height: GardenSpace.sectionGap),
                GardenSectionHeader(
                  title: s.smHowDoesTheTrialWeekGo,
                  icon: GardenIcons.calendarMonthOutlined,
                  caption: s.smNoCardNoPaymentNoAutoRenewal,
                ),
                const SizedBox(height: GardenSpace.sectionHeaderGap),
                // Trial CTA first, Jalali timeline as the
                // reassurance right under it — the free path is
                // never buried below its own explanation.
                _GlassQuietAction(
                  icon: GardenIcons.ecoOutlined,
                  label: s.smStartTheFreeTrialWeekNoPayment,
                  onPressed: state.busy ? null : _startTrial,
                ),
                const SizedBox(height: GardenSpace.cardGap),
                _TrialTimeline(now: now),
              ] else if (trialState == TrialState.expired) ...[
                const SizedBox(height: GardenSpace.s12),
                Text(
                  s.smYourTrialWeekWasAlreadyUsedYour,
                  style: textTheme.bodySmall?.copyWith(
                    color: tokens.mutedText,
                    height: 1.8,
                  ),
                ),
              ],
            ],
            if (state.lastError != null) ...[
              const SizedBox(height: GardenSpace.s12),
              Semantics(
                liveRegion: true,
                child: Text(
                  _errorCopy(state.lastError!),
                  style: textTheme.bodyMedium?.copyWith(
                    color: tokens.errorText,
                    height: 1.8,
                  ),
                ),
              ),
            ],
            if (!isPremium) ...[
              const SizedBox(height: GardenSpace.sectionGap),
              GardenSectionHeader(
                title: s.smWhatDoesPremiumUnlock,
                icon: GardenIcons.spaOutlined,
              ),
              const SizedBox(height: GardenSpace.sectionHeaderGap),
              const _Benefits(),
            ],
            const SizedBox(height: GardenSpace.sectionGap),
            _TrustCopy(storeName: _storeName),
          ],
        ),
      ),
    );
  }

  String _activePremiumCopy(EntitlementState state, DateTime now) {
    final entitlement = state.entitlement;
    final days = entitlement.daysRemainingAt(now);
    final until = entitlement.expiresAt == null
        ? ''
        : s.smUntil.smArgs([s.smDate(entitlement.expiresAt!)]);
    return switch (entitlement.source) {
      EntitlementSource.trial => s.smYourTrialWeekIsActiveNoPayment.smArgs([
        until,
        days == null ? '' : s.smDaysLeftParen.smArgs([s.number(days)]),
      ]),
      EntitlementSource.subscription =>
        s.smYourSubscriptionIsActiveCancelOrRenew.smArgs([until, _storeName]),
      EntitlementSource.periodicPass =>
        s.smYourPremiumPassIsActiveItDoes.smArgs([until]),
      EntitlementSource.cachedGrace => s.smYourPremiumIsActiveConnectToThe,
      _ => s.smYourPremiumIsActive,
    };
  }
}

class _PlanCard extends ConsumerWidget {
  const _PlanCard({
    required this.title,
    required this.copy,
    required this.priceLabel,
    required this.hero,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String copy;
  final String priceLabel;
  final bool hero;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final radius = BorderRadius.circular(32);
    // v6: yearly is the hero card — radius-32 borderless card,
    // deeper padding, black badge, and the price as the boldest
    // element on the card. Selected reads by the deeper tile
    // fill + filled check disc; state never relies on colour
    // alone, and there is no border hairline (owner rule).
    return Semantics(
      button: true,
      selected: selected,
      label: s.smPlan.smArgs([title, priceLabel, copy]),
      onTap: onTap,
      child: ExcludeSemantics(
        child: GardenPressable(
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: selected ? v6.tileGround : v6.card,
              borderRadius: radius,
              boxShadow: v6.softShadow,
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkWell(
                onTap: onTap,
                borderRadius: radius,
                child: Container(
                  constraints: BoxConstraints(minHeight: hero ? 96 : 80),
                  padding: EdgeInsets.symmetric(
                    horizontal: GardenSpace.s16,
                    vertical: hero ? GardenSpace.s20 : GardenSpace.s16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              // Radio affordance as fill, not an
                              // outline: selected = CTA disc +
                              // check, unselected = quiet tile disc.
                              color: selected
                                  ? v6.cta
                                  : v6.cta.withValues(
                                      alpha: v6.isDark ? 0.18 : 0.10,
                                    ),
                            ),
                            child: SizedBox(
                              width: 28,
                              height: 28,
                              child: selected
                                  ? GardenIcon(
                                      GardenIcons.checkRounded,
                                      size: 18,
                                      color: v6.onCta,
                                    )
                                  : const SizedBox.shrink(),
                            ),
                          ),
                          const SizedBox(width: GardenSpace.s12),
                          Expanded(
                            child: Wrap(
                              spacing: GardenSpace.s8,
                              runSpacing: GardenSpace.s4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  title,
                                  style: tokens
                                      .titleStyle(color: tokens.onSurface)
                                      .copyWith(
                                        fontSize: hero
                                            ? GardenType.title
                                            : GardenType.subtitle,
                                      ),
                                ),
                                if (hero)
                                  DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: v6.cta,
                                      borderRadius: BorderRadius.circular(
                                        GardenRadius.capsule,
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: GardenSpace.s12,
                                        vertical: GardenSpace.s4,
                                      ),
                                      child: Text(
                                        s.smSpecialOffer,
                                        style: tokens.labelStyle(
                                          color: v6.onCta,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          const SizedBox(width: GardenSpace.s12),
                          // Price in the title row, tabular, end
                          // aligned: all three prices share one
                          // edge, and the copy below keeps the
                          // full card width (never squeezed into
                          // a narrow column beside the price).
                          Flexible(
                            // One line, always: «تومان» must never
                            // wrap under the amount. The price
                            // scales down a touch on narrow cards
                            // instead of breaking.
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: AlignmentDirectional.centerEnd,
                              child: Text(
                                priceLabel,
                                textAlign: TextAlign.end,
                                maxLines: 1,
                                softWrap: false,
                                // v6: price is the boldest element
                                // on the card — big, heaviest weight.
                                style: v6
                                    .bigValueStyle(tokens, color: v6.onCard)
                                    .copyWith(fontSize: hero ? 30 : 26),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: GardenSpace.s8),
                      // Period/cancellation copy indented to the
                      // title column (28 + 12) so all three cards
                      // share one text edge.
                      Padding(
                        padding: const EdgeInsetsDirectional.only(start: 40),
                        child: Text(
                          copy,
                          style: tokens
                              .bodySmallStyle(color: tokens.mutedText)
                              .copyWith(height: 1.75),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Honest trial timeline in Jalali dates: start today, gentle
/// reminder on day 6, back to free on day 7 — no charge, ever.
class _TrialTimeline extends ConsumerWidget {
  const _TrialTimeline({required this.now});

  final DateTime now;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final reminder = now.add(const Duration(days: 6));
    final ends = now.add(BillingConfig.trialDuration);
    final rows = [
      (s.smToday.smArgs([s.smDate(now)]), s.smAllOfPremiumOpensNoCardAnd),
      (s.smDate(reminder), s.smYouWillSeeAGentleReminderIn),
      (s.smDate(ends), s.smTheTrialEndsAndYouReturnTo),
    ];
    return Semantics(
      container: true,
      label: s.smTrialWeekSchedule,
      child: GardenLiquidSurface(
        // Sunken well: the timeline is reference material, not
        // a card competing with the plans above it.
        level: GardenMaterialLevel.sunken,
        radius: BorderRadius.circular(GardenRadius.card),
        shadowLevel: 0,
        padding: const EdgeInsets.all(GardenSpace.s16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var i = 0; i < rows.length; i++)
              IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Timeline rail: 28dp disc + connector to the
                    // next Jalali milestone, one shared column.
                    Column(
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: i == 0
                                ? tokens.primary
                                : tokens.surfaceSunken,
                          ),
                          child: SizedBox(
                            width: 28,
                            height: 28,
                            child: GardenIcon(
                              i == 0
                                  ? GardenIcons.ecoOutlined
                                  : i == 1
                                  ? GardenIcons.notificationsOutlined
                                  : GardenIcons.freeBreakfastOutlined,
                              size: 16,
                              color: i == 0 ? tokens.onPrimary : tokens.primary,
                              semanticLabel: s.smStep.smArgs([
                                s.digits('${i + 1}'),
                              ]),
                            ),
                          ),
                        ),
                        if (i < rows.length - 1)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: tokens.primary.withValues(alpha: 0.35),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: GardenSpace.s12),
                    Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(
                          bottom: i < rows.length - 1 ? GardenSpace.s12 : 0,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rows[i].$1,
                              style: tokens
                                  .bodyStyle(color: tokens.onSurface)
                                  .copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              rows[i].$2,
                              style: tokens
                                  .bodySmallStyle(color: tokens.mutedText)
                                  .copyWith(height: 1.85),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.icon, required this.text});

  final GardenIconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Padding(
      padding: const EdgeInsets.only(bottom: GardenSpace.cardGap),
      child: GardenLiquidSurface(
        level: GardenMaterialLevel.content,
        radius: BorderRadius.circular(GardenRadius.card),
        tint: tokens.primary,
        shadowLevel: 1,
        padding: const EdgeInsets.all(GardenSpace.s16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: GardenSpace.s4),
              child: GardenIcon(
                icon,
                size: GardenIcon.medium,
                color: tokens.successText,
              ),
            ),
            const SizedBox(width: GardenSpace.s12),
            Expanded(
              child: Text(
                text,
                style: tokens
                    .bodyStyle(color: tokens.onSurface)
                    .copyWith(height: 1.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The trust sentences that must be on the paywall itself
/// (MONETIZATION.md 3): data stays on-device, the store handles
/// payment, expiry never deletes or locks data.
class _TrustCopy extends ConsumerWidget {
  const _TrustCopy({required this.storeName});

  final String storeName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final lines = [
      s.smYourDataStaysOnYourOwnPhone,
      s.smHandlesThePaymentTheAppNeverSees.smArgs([storeName]),
      s.smInternetIsOnlyNeededForPurchaseAnd,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines) ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: GardenSpace.s4),
                child: GardenIcon(
                  GardenIcons.checkCircleOutline,
                  size: GardenIcon.small,
                  color: tokens.successText,
                ),
              ),
              const SizedBox(width: GardenSpace.s8),
              Expanded(
                child: Text(
                  line,
                  style: tokens
                      .bodySmallStyle(color: tokens.mutedText)
                      .copyWith(height: 1.85),
                ),
              ),
            ],
          ),
          const SizedBox(height: GardenSpace.s8),
        ],
      ],
    );
  }
}

/// What premium actually adds — three honest rows mirroring
/// MONETIZATION.md 1 (no invented features, no fake social proof).
class _Benefits extends ConsumerWidget {
  const _Benefits();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final rows = <(String, String, String)>[
      (
        ClayAssets.tree,
        s.smNoLimits,
        s.smUnlimitedPlantsAndGoalsAllHealthLearning,
      ),
      (
        ClayAssets.chatBubble,
        s.smWeeklyReportAndAdvancedCoach,
        s.smDeeperTrendsAndInsightsFromYourOwn,
      ),
      (
        ClayAssets.quitShield,
        s.smEncryptedAutoBackupAndAppLock,
        s.smDailyEncryptedBackupHomeWidgetAndFull,
      ),
    ];
    return GardenGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClayImage(rows[i].$1, size: 52),
                const SizedBox(width: GardenSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        rows[i].$2,
                        style: tokens
                            .subtitleStyle(color: tokens.onSurface)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        rows[i].$3,
                        style: tokens
                            .bodySmallStyle(color: tokens.mutedText)
                            .copyWith(height: 1.85),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (i < rows.length - 1) ...[
              const SizedBox(height: GardenSpace.s12),
              // Spacing only — no divider hairline (owner rule).
              const SizedBox(height: GardenSpace.s12),
            ],
          ],
        ],
      ),
    );
  }
}

/// The paywall's one black pill action (56dp law). Disabled
/// (purchases not configured, or busy) keeps the same geometry
/// at reduced opacity — honest, never a fake enabled button.
class _GlassPrimaryAction extends StatelessWidget {
  const _GlassPrimaryAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return BlackPillButton(label: label, onPressed: onPressed);
  }
}

/// Neutral companion action: quiet pill, same 56dp height as
/// [_GlassPrimaryAction] so paired rows (sticky buy /
/// «فعلاً نه», trial start) align exactly and the exit is never
/// smaller than the buy action. Long labels wrap at 200% text.
class _GlassQuietAction extends StatelessWidget {
  const _GlassQuietAction({
    required this.label,
    required this.onPressed,
    this.icon,
    this.radius,
  });

  final String label;
  final VoidCallback? onPressed;
  final GardenIconData? icon;
  final double? radius;

  @override
  Widget build(BuildContext context) {
    return V6QuietPillButton(
      label: label,
      icon: icon,
      radius: radius,
      onPressed: onPressed,
    );
  }
}
