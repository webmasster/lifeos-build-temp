import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/lock/app_lock.dart';
import 'lock_screen.dart';

/// Whole-app lock gate (Track A2), wired in `MaterialApp.builder`
/// around the Navigator so the overlay covers every pushed route
/// too (profile, settings, goal detail…) — a gate around only the
/// home shell would leave pushed pages readable after a
/// timeout-lock.
///
/// Interaction contract:
/// * Alarm first: while the focus-alarm ringing page is open the
///   overlay hides ([AppLockState.alarmOpen], set by the ringing
///   page itself), so a ringing alarm is never blocked by the
///   lock; dismissing it reveals the lock again, never unlocks.
/// * Widget/notification taps land on the lock: routing happens
///   underneath (home-widget target page, shell state) and is
///   revealed after unlocking. Non-alarm notification taps just
///   open the app, i.e. onto this overlay.
/// * The child stays mounted while locked (shell/focus state is
///   preserved) but is pointer- and semantics-excluded, so
///   nothing behind the gate can be tapped or read aloud.
/// * Android back while locked may pop routes underneath; it can
///   never bypass the overlay, and leaving the app simply means
///   the next cold start is locked again.
class AppLockGate extends ConsumerStatefulWidget {
  const AppLockGate({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<AppLockGate> createState() => _AppLockGateState();
}

class _AppLockGateState extends ConsumerState<AppLockGate>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final controller = ref.read(appLockControllerProvider.notifier);
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        controller.onBackgrounded();
      case AppLifecycleState.resumed:
        controller.onResumed();
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        // Inactive fires for the notification shade, system
        // dialogs and the biometric prompt — not a backgrounding.
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final lock = ref.watch(appLockControllerProvider);
    final overlay = lock.overlayVisible;
    // Checking paints the garden backdrop but does not block:
    // production pre-reads the record in bootstrap, so checking
    // is unreachable on a real cold start (see AppLockState).
    final blocking = lock.blockingOverlay;
    return Stack(
      fit: StackFit.expand,
      children: [
        ExcludeSemantics(
          excluding: blocking,
          child: IgnorePointer(ignoring: blocking, child: widget.child),
        ),
        if (overlay)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: !blocking,
              child: const LockScreen(),
            ),
          ),
      ],
    );
  }
}
