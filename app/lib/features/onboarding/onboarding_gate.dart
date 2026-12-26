import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/google_account/google_account.dart';
import '../../core/theme/garden_tokens.dart';
import 'entry_flow.dart';

/// SharedPreferences flag: true once the user has entered the
/// app (signed in, or finished/skipped onboarding).
/// Absent = first run. Existing users have it set and are
/// never forced into the new entry flow.
const String onboardingSeenKey = 'onboarding_seen';

/// True on first run (flag unset), false afterwards.
Future<bool> shouldShowOnboarding() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getBool(onboardingSeenKey) != true;
}

/// Marks onboarding as seen so it never shows again on launch.
Future<void> markOnboardingSeen() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(onboardingSeenKey, true);
}

/// First-run gate: entry screen («حساب دارم» / «کاربر جدید
/// هستم») → Google sign-in, or garden onboarding → app.
/// (Phase 2: character builder/tutorial removed.) Returning signed-in users (cached Google
/// session) and existing users (flag set) skip straight to
/// [child]. The previous six-screen garden onboarding remains
/// in the codebase; personalisation stays reachable from
/// settings (one-time prompt + permanent entry).
class OnboardingGate extends ConsumerStatefulWidget {
  const OnboardingGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<OnboardingGate> createState() => _OnboardingGateState();
}

class _OnboardingGateState extends ConsumerState<OnboardingGate> {
  EntryDecision? _decision;

  @override
  void initState() {
    super.initState();
    _decide();
  }

  Future<void> _decide() async {
    var seen = false;
    var hasSession = false;
    try {
      final prefs = await SharedPreferences.getInstance();
      seen = prefs.getBool(onboardingSeenKey) == true;
    } catch (_) {
      // Unreadable prefs: treat as existing user rather than
      // trapping someone in first-run on a storage hiccup.
      seen = true;
    }
    if (!seen) {
      try {
        hasSession =
            await const SecureGoogleSessionStore().read().timeout(
              const Duration(seconds: 2),
            ) !=
            null;
      } catch (_) {
        hasSession = false;
      }
    }
    if (!mounted) return;
    final decision = resolveEntry(
      onboardingSeen: seen,
      hasCachedGoogleSession: hasSession,
    );
    setState(() => _decision = decision);
    if (decision == EntryDecision.app && !seen) {
      // Returning signed-in user: remember entry so later
      // launches skip the check, and let silent sync restore.
      await markOnboardingSeen();
      ref.read(googleAccountControllerProvider.notifier).refresh();
    }
  }

  Future<void> _enteredApp() async {
    await markOnboardingSeen();
    if (mounted) setState(() => _decision = EntryDecision.app);
  }

  @override
  Widget build(BuildContext context) {
    final decision = _decision;
    if (decision == null) {
      final tokens = context.garden;
      return Scaffold(
        backgroundColor: tokens.background,
        body: Center(child: CircularProgressIndicator(color: tokens.primary)),
      );
    }
    if (decision == EntryDecision.app) return widget.child;
    return EntryFlow(onEnteredApp: _enteredApp);
  }
}
