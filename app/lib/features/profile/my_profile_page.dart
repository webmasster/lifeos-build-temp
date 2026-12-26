import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/billing/entitlement.dart';
import '../../core/billing/entitlement_controller.dart';
import '../../core/design_system/garden_components.dart';
import '../../core/navigation/nav_model.dart';
import '../../core/personalization/personalization.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/coach_controller.dart';
import '../coach/garden_presentation.dart';
import '../coach/specialists_controller.dart';
import '../fitness/fitness_controller.dart';
import '../focus/focus_controller.dart';
import '../goals/goals_controller.dart';
import '../habits/habits_controller.dart';
import '../learning/learning_controller.dart';
import '../nutrition/nutrition_controller.dart';
import '../premium/premium_settings_section.dart';
import '../quit/quit_controller.dart';
import '../tasks/tasks_controller.dart';
import 'google_account_section.dart';
import 'profile_identity.dart';
import 'profile_page.dart';
import 'profile_repository.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// «پروفایل من» — the «من» tab landing (owner order
/// 2026-12-15: professional, like the big apps; no inner
/// من/یادگیری/مربی/تنظیمات tabs).
///
/// Pattern (sources read 2026-12-15): Spotify profile =
/// avatar + display name + plan, edit/settings actions at
/// the top, account rows below (newsroom.spotify.com,
/// support.spotify.com); profile-screen anatomy guides
/// (floow.design) agree for account-style profiles: identity
/// header first (avatar, name, email, plan), settings
/// shortcut beside the title, then quiet grouped rows —
/// destinations, subscription, sign-out last as a plain row.
/// Instagram/YouTube/Google follow the same shape.
///
/// Here: title + settings gear, identity header with plan
/// chip (Google account + sign-out inside
/// [GoogleAccountSection]), destination rows (ویرایش پروفایل،
/// یادگیری، مربی، تنظیمات) opening their own pages, then the
/// subscription section. Backup/sync is silent background
/// work — no backup UI anywhere on this page.
class MyProfilePage extends ConsumerWidget {
  const MyProfilePage({super.key});

  Future<void> _onRestored(WidgetRef ref) async {
    ref.invalidate(tasksControllerProvider);
    ref.invalidate(habitsControllerProvider);
    ref.invalidate(goalsControllerProvider);
    ref.invalidate(coachControllerProvider);
    ref.invalidate(specialistsControllerProvider);
    ref.invalidate(learningControllerProvider);
    ref.invalidate(quitControllerProvider);
    ref.invalidate(nutritionControllerProvider);
    ref.invalidate(fitnessControllerProvider);
    ref.invalidate(focusControllerProvider);
    ref.invalidate(profileIdentityProvider);
    ref.invalidate(localProfileProvider);
  }

  Widget _groupLabel(BuildContext context, String label) {
    final tokens = context.garden;
    return Padding(
      padding: EdgeInsets.only(
        top: tokens.sectionGap,
        bottom: tokens.sectionHeaderGap,
      ),
      child: Semantics(
        header: true,
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelLarge?.copyWith(
            color: tokens.mutedText,
            fontWeight: FontWeight.w700,
            height: 1.6,
          ),
        ),
      ),
    );
  }

  Widget _row(
    BuildContext context, {
    required GardenIconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final tokens = context.garden;
    return ListTile(
      minTileHeight: 56,
      contentPadding: EdgeInsets.symmetric(horizontal: tokens.spacingLg),
      leading: GardenRowLeading(icon: icon),
      title: Text(title),
      subtitle: Text(subtitle, maxLines: 1, overflow: TextOverflow.ellipsis),
      trailing: const GardenDirectionalIcon(icon: GardenIcons.chevronRight),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final entitlementState = ref.watch(entitlementControllerProvider);
    final planLabel = entitlementState.record.grandfathered
        ? s.smLifetimePremium
        : switch (entitlementState.entitlement.source) {
            EntitlementSource.trial => s.smTrialWeek,
            EntitlementSource.free => s.smFree,
            _ => s.premiumWord,
          };
    final personalization = ref.watch(personalizationProvider);
    final learningAsync = ref.watch(learningControllerProvider);
    final coachAsync = ref.watch(coachControllerProvider);

    String countLine<T>(
      AsyncValue<T> async,
      String Function(T value) describe,
    ) => async.when(
      loading: () => s.hubLoading,
      error: (_, __) => s.loadError,
      data: describe,
    );

    return GardenPageBackground(
      child: ListView(
        padding: EdgeInsets.fromLTRB(
          tokens.pageMargin,
          tokens.spacingLg,
          tokens.pageMargin,
          // + floating-dock clearance (see app_shell).
          tokens.spacingXxl + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          GardenEntrance(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    s.smMyProfile,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: tokens.titleStyle().copyWith(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      height: 1.5,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: s.settings,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  icon: const GardenIcon(GardenIcons.settingsOutlined),
                  onPressed: () => goToPage(ref, NavPage.settings),
                ),
              ],
            ),
          ),
          SizedBox(height: tokens.spacingMd),
          // Identity header, once: avatar + name + email +
          // bio + plan chip (or the one «ورود با گوگل»
          // button when signed out). Account management and
          // sign-out live in edit-profile — no duplicate
          // «حساب گوگل» row here (owner screenshot
          // 2026-12-15).
          ProfileIdentityHeader(
            onRestored: () => _onRestored(ref),
            planLabel: planLabel,
          ),
          _groupLabel(context, s.yourGardenPrefix),
          GardenGlassSection(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _row(
                  context,
                  icon: GardenIcons.personOutlined,
                  title: s.smEditProfile,
                  subtitle: s.smHubProfileSubtitle,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => const ProfilePage(),
                    ),
                  ),
                ),
                if (personalization.isEnabled(GardenModule.learning))
                  _row(
                    context,
                    icon: NavPage.learning.icon,
                    title: s.learningShort,
                    subtitle: countLine(learningAsync, (state) {
                      if (state.paths.isEmpty) return s.smHubNoDataYet;
                      return '${s.number(state.dueReviews.length)} '
                          '${s.smHubLearningDue}';
                    }),
                    onTap: () => goToPage(ref, NavPage.learning),
                  ),
                if (personalization.isEnabled(GardenModule.coach))
                  _row(
                    context,
                    icon: NavPage.coach.icon,
                    title: s.smCoach,
                    subtitle: countLine(coachAsync, (state) {
                      return '${s.number(state.suggestions.length)} '
                          '${s.smHubCoachSuggestions}';
                    }),
                    onTap: () => goToPage(ref, NavPage.coach),
                  ),
                _row(
                  context,
                  icon: NavPage.settings.icon,
                  title: s.settings,
                  subtitle: s.smHubSettingsSubtitle,
                  onTap: () => goToPage(ref, NavPage.settings),
                ),
              ],
            ),
          ),
          _groupLabel(context, s.smSubscription),
          const PremiumSettingsSection(),
        ],
      ),
    );
  }
}
