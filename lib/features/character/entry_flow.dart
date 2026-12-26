import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart'
    show BlackPillButton, GardenV6Context;
import '../../core/google_account/google_account.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/v6_lane_widgets.dart'
    show ClayAssets, ClayImage, V6QuietPillButton;
import 'character_builder_page.dart';
import 'character_model.dart';
import 'character_stage.dart';
import 'tutorial_page.dart';

/// First-launch entry decision (pure, unit-tested):
/// * onboarding already seen (existing user) → straight to app,
///   never forced into builder/tutorial;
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

enum _EntryPhase { choose, builder, tutorial }

/// Entry screen + new-user flow:
/// «حساب دارم» → Google sign-in (account picker) → app.
/// «کاربر جدید هستم» → character builder → tutorial → app.
class EntryFlow extends ConsumerStatefulWidget {
  const EntryFlow({super.key, required this.onEnteredApp});

  /// Called once the user is in (signed in, or builder+tutorial
  /// done/skipped). The gate marks onboarding seen and shows
  /// the app.
  final VoidCallback onEnteredApp;

  @override
  ConsumerState<EntryFlow> createState() => _EntryFlowState();
}

class _EntryFlowState extends ConsumerState<EntryFlow> {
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
    switch (_phase) {
      case _EntryPhase.builder:
        return CharacterBuilderPage(
          onDone: (_) => setState(() => _phase = _EntryPhase.tutorial),
        );
      case _EntryPhase.tutorial:
        return TutorialPage(onFinished: widget.onEnteredApp);
      case _EntryPhase.choose:
        return _choose(context);
    }
  }

  Widget _choose(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final config = ref.watch(characterProvider);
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
                    CharacterStage(
                      config: config,
                      state: _signingIn
                          ? CharacterAnimState.thinking
                          : CharacterAnimState.wave,
                      size: 272,
                    ),
                    const SizedBox(height: GardenSpace.s24),
                    Text(
                      'به باغت خوش اومدی',
                      textAlign: TextAlign.center,
                      style: tokens
                          .titleStyle(color: v6.onCard)
                          .copyWith(fontSize: 30, fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: GardenSpace.s12),
                    Text(
                      'قبلاً اینجا بودی یا تازه داری شروع می‌کنی؟',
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
                label: 'حساب دارم',
                loading: _signingIn || google.busy,
                onPressed: _signingIn ? null : _signIn,
              ),
              const SizedBox(height: GardenSpace.s8),
              Text(
                'با حساب گوگل وارد می‌شی و اطلاعاتت خودکار برمی‌گرده.',
                textAlign: TextAlign.center,
                style: tokens
                    .bodyStyle(color: v6.faintText)
                    .copyWith(fontSize: 12.5),
              ),
              const SizedBox(height: GardenSpace.s16),
              V6QuietPillButton(
                label: 'کاربر جدید هستم',
                onPressed: _signingIn
                    ? null
                    : () => setState(() => _phase = _EntryPhase.builder),
              ),
              const SizedBox(height: GardenSpace.s8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const ClayImage(ClayAssets.sproutPot, size: 22),
                  const SizedBox(width: GardenSpace.s8),
                  Flexible(
                    child: Text(
                      'شخصیتت رو می‌سازی و با هم باغ رو می‌گردیم.',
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
