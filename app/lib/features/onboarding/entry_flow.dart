import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart'
    show BlackPillButton, GardenV6Context;
import '../../core/google_account/google_account.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/v6_lane_widgets.dart'
    show ClayAssets, ClayImage, V6QuietPillButton;
import 'onboarding_page.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// First-launch entry decision (pure, unit-tested):
/// * onboarding already seen (existing user) → straight to app,
///   never forced into onboarding again;
/// * signed-in Google session cached (returning user, even on
///   a fresh install) → straight to app, silent sync restores;
/// * otherwise → the entry screen.
enum EntryDecision { app, entry }

EntryDecision resolveEntry({
  required bool onboardingSeen,
  required bool hasCachedGoogleSession,
}) {
  if (onboardingSeen || hasCachedGoogleSession) return EntryDecision.app;
  return EntryDecision.entry;
}

enum _EntryPhase { choose, onboarding }

/// Entry screen + new-user flow (Phase 2: the character
/// builder and character tutorial were removed with the
/// 3D/visual character layer):
/// «حساب دارم» → Google sign-in (account picker) → app.
/// «کاربر جدید هستم» → garden onboarding → app.
class EntryFlow extends ConsumerStatefulWidget {
  const EntryFlow({super.key, required this.onEnteredApp});

  /// Called once the user is in (signed in, or onboarding
  /// done/skipped). The gate marks onboarding seen and shows
  /// the app.
  final VoidCallback onEnteredApp;

  @override
  ConsumerState<EntryFlow> createState() => _EntryFlowState();
}

class _EntryFlowState extends ConsumerState<EntryFlow> {
  AppStrings get s => ref.read(appStringsProvider);

  _EntryPhase _phase = _EntryPhase.choose;
  bool _signingIn = false;

  Future<void> _signIn() async {
    setState(() => _signingIn = true);
    await ref.read(googleAccountControllerProvider.notifier).signIn();
    if (!mounted) return;
    setState(() => _signingIn = false);
    if (ref.read(googleAccountControllerProvider).signedIn) {
      widget.onEnteredApp();
    }
    // Failure/cancel: the controller's honest Persian message
    // shows below; the user can retry or go new-user instead.
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    switch (_phase) {
      case _EntryPhase.onboarding:
        return OnboardingPage(onFinished: widget.onEnteredApp);
      case _EntryPhase.choose:
        return _choose(context);
    }
  }

  Widget _choose(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final google = ref.watch(googleAccountControllerProvider);
    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s24,
            GardenSpace.page,
            GardenSpace.s24,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const ClayImage(ClayAssets.sproutPot, size: 160),
                    const SizedBox(height: GardenSpace.s24),
                    Text(
                      s.smWelcomeToManagingYourDay,
                      textAlign: TextAlign.center,
                      style: tokens
                          .titleStyle(color: v6.onCard)
                          .copyWith(fontSize: 30, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: GardenSpace.s12),
                    Text(
                      s.smHaveYouBeenHereBeforeOrAre,
                      textAlign: TextAlign.center,
                      style: tokens
                          .bodyStyle(color: v6.quietText)
                          .copyWith(fontSize: 16, height: 1.9),
                    ),
                  ],
                ),
              ),
              if (google.message != null && !_signingIn) ...[
                Container(
                  padding: const EdgeInsets.all(GardenSpace.s16),
                  decoration: BoxDecoration(
                    color: v6.tileGround,
                    borderRadius: BorderRadius.circular(GardenRadius.card),
                  ),
                  child: Text(
                    google.message!,
                    style: tokens
                        .bodyStyle(color: v6.onCard)
                        .copyWith(height: 1.8),
                  ),
                ),
                const SizedBox(height: GardenSpace.s16),
              ],
              BlackPillButton(
                label: s.smIHaveAnAccount,
                loading: _signingIn || google.busy,
                onPressed: _signingIn ? null : _signIn,
              ),
              const SizedBox(height: GardenSpace.s8),
              Text(
                s.smYouSignInWithYourGoogleAccount,
                textAlign: TextAlign.center,
                style: tokens
                    .bodyStyle(color: v6.faintText)
                    .copyWith(fontSize: 12.5),
              ),
              const SizedBox(height: GardenSpace.s16),
              V6QuietPillButton(
                label: s.smIAmANewUser,
                onPressed: _signingIn
                    ? null
                    : () => setState(() => _phase = _EntryPhase.onboarding),
              ),
              const SizedBox(height: GardenSpace.s8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const ClayImage(ClayAssets.sproutPot, size: 22),
                  const SizedBox(width: GardenSpace.s8),
                  Flexible(
                    child: Text(
                      s.smYourTasksHabitsAndGoalsTogetherOn,
                      style: tokens
                          .bodyStyle(color: v6.faintText)
                          .copyWith(fontSize: 12.5),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
