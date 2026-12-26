import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/billing/entitlement.dart';
import '../../core/billing/entitlement_controller.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart'
    show GardenGlassSection, GardenPrimaryAction;
import '../coach/v6_lane_widgets.dart' show ClayAssets, ClayImage;
import 'paywall_page.dart';
import '../../core/design_system/garden_icons.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Moment-of-value paywall triggers (MONETIZATION.md 3). The
/// paywall is shown ONLY from one of these moments or from the
/// settings entry — never on first run, never as an interruptive
/// popup. The trigger decides the headline so the user sees the
/// exact feature they just touched, not a generic sales list.
enum PaywallTrigger {
  habitCap,
  goalCap,
  weeklyReport,
  advancedCoach,
  autoBackup,
  extraThemes,
  homeWidget,
  appLock,
  challenges,
  settings,
  trialEnded;

  /// Warm, honest headline per trigger («تو» voice, no hype).
  String get headline => headlineFor(const AppStrings(AppLanguage.fa));

  String headlineFor(AppStrings s) => switch (this) {
    PaywallTrigger.habitCap => s.smYourPlanIsGettingMoreComplete,
    PaywallTrigger.goalCap => s.smWantAnotherPeak,
    PaywallTrigger.weeklyReport => s.smYourWeeklyLifeReport,
    PaywallTrigger.advancedCoach => s.smADeeperCoach,
    PaywallTrigger.autoBackup => s.smEncryptedAutoBackup,
    PaywallTrigger.extraThemes => s.smExtraThemes,
    PaywallTrigger.homeWidget => s.smHomeScreenWidget,
    PaywallTrigger.appLock => s.smFullAppLock,
    PaywallTrigger.challenges => s.smMorePaths,
    PaywallTrigger.settings => s.smLifeManagementPremium,
    PaywallTrigger.trialEnded => s.smTrialWeekEnded,
  };

  String get subheadline => subheadlineFor(const AppStrings(AppLanguage.fa));

  String subheadlineFor(AppStrings s) => switch (this) {
    PaywallTrigger.habitCap => s.smTheFreeVersionHasUpToActive,
    PaywallTrigger.goalCap => s.smTheFreeVersionHasOneActiveGoal,
    PaywallTrigger.weeklyReport => s.smTheWeekSTrendMoodAndA,
    PaywallTrigger.advancedCoach => s.smSeeTheCoachSpecialistsAndPatternsAcross,
    PaywallTrigger.autoBackup => s.smAnAutomaticEncryptedCopyEveryDayOn,
    PaywallTrigger.extraThemes => s.smExtraLooksForYourGardenTheMain,
    PaywallTrigger.homeWidget => s.smSeeTodaySTasksAndThirstyPlants,
    PaywallTrigger.appLock => s.smTheWholeGardenLocksWithPinAnd,
    PaywallTrigger.challenges => s.smYourFirstChallengeIsFreeAndIts,
    PaywallTrigger.settings => s.smMoreDepthAndEaseForYourGarden,
    PaywallTrigger.trialEnded => s.smYourDataIsIntactAndNothingWas,
  };
}

/// Opens the paywall for [trigger]. Respectful exit is built into
/// the page (clear close + «فعلاً نه» the same size as buy).
Future<void> showPaywall(BuildContext context, PaywallTrigger trigger) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => PaywallPage(trigger: trigger),
      fullscreenDialog: true,
    ),
  );
}

/// True when [feature] is unlocked right now.
bool hasPremiumFeature(WidgetRef ref, PremiumFeature feature) {
  final state = ref.read(entitlementControllerProvider);
  return state.entitlement.hasFeature(feature, now: DateTime.now());
}

/// Habit-cap guard for creation points. Returns true when the
/// user may plant another habit; when the free cap is hit it
/// opens the paywall (moment of value) and returns false. After
/// the paywall closes with premium/trial active, the caller may
/// retry — this helper re-reads entitlement on every call.
Future<bool> guardHabitCreation(
  BuildContext context,
  WidgetRef ref, {
  required int activeHabitCount,
}) async {
  final premium = ref
      .read(entitlementControllerProvider)
      .isPremiumAt(DateTime.now());
  if (canCreateHabit(activeHabitCount: activeHabitCount, isPremium: premium)) {
    return true;
  }
  await showPaywall(context, PaywallTrigger.habitCap);
  if (!context.mounted) return false;
  final nowPremium = ref
      .read(entitlementControllerProvider)
      .isPremiumAt(DateTime.now());
  return canCreateHabit(
    activeHabitCount: activeHabitCount,
    isPremium: nowPremium,
  );
}

/// Goal-cap guard, same contract as [guardHabitCreation].
/// [activeGoalCount] counts incomplete goals only — a completed
/// summit never blocks planting the next one.
Future<bool> guardGoalCreation(
  BuildContext context,
  WidgetRef ref, {
  required int activeGoalCount,
}) async {
  final premium = ref
      .read(entitlementControllerProvider)
      .isPremiumAt(DateTime.now());
  if (canCreateGoal(activeGoalCount: activeGoalCount, isPremium: premium)) {
    return true;
  }
  await showPaywall(context, PaywallTrigger.goalCap);
  if (!context.mounted) return false;
  final nowPremium = ref
      .read(entitlementControllerProvider)
      .isPremiumAt(DateTime.now());
  return canCreateGoal(activeGoalCount: activeGoalCount, isPremium: nowPremium);
}

/// Respectful locked state for a premium feature: explains what
/// the feature is, keeps the free alternative visible in copy,
/// and offers the paywall plus trial. Never a fake/blurred copy
/// of the user's own data.
class PremiumLockedCard extends ConsumerWidget {
  const PremiumLockedCard({
    super.key,
    required this.trigger,
    required this.icon,
  });

  final PaywallTrigger trigger;
  final GardenIconData icon;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final textTheme = Theme.of(context).textTheme;
    return Semantics(
      container: true,
      label: s.smThisSectionIsPremium.smArgs([trigger.headlineFor(s)]),
      child: GardenGlassSection(
        padding: EdgeInsets.all(tokens.spacingXl),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClayImage(
                  ClayAssets.trophy,
                  size: 56,
                  semanticLabel: s.smPremiumSection,
                ),
                SizedBox(width: tokens.spacingMd),
                Expanded(
                  child: Text(
                    trigger.headline,
                    style: textTheme.titleMedium?.copyWith(
                      color: tokens.onSurface,
                      fontWeight: FontWeight.w700,
                      height: 1.6,
                    ),
                  ),
                ),
                GardenIcon(
                  GardenIcons.lockOutline,
                  color: tokens.mutedText,
                  size: 20,
                  semanticLabel: s.smPremiumLock,
                ),
              ],
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              trigger.subheadline,
              style: textTheme.bodyMedium?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
            SizedBox(height: tokens.spacingLg),
            GardenPrimaryAction(
              icon: GardenIcons.ecoOutlined,
              label: s.smSeePremiumAndTheTrialWeek,
              onPressed: () => showPaywall(context, trigger),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gate widget: renders [child] when [feature] is unlocked,
/// otherwise the respectful locked card. Every gated surface goes
/// through the central entitlement flags — no page checks a
/// billing SDK itself.
class PremiumGate extends ConsumerWidget {
  const PremiumGate({
    super.key,
    required this.feature,
    required this.trigger,
    required this.icon,
    required this.child,
  });

  final PremiumFeature feature;
  final PaywallTrigger trigger;
  final GardenIconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(entitlementControllerProvider);
    if (state.entitlement.hasFeature(feature, now: DateTime.now())) {
      return child;
    }
    return PremiumLockedCard(trigger: trigger, icon: icon);
  }
}
