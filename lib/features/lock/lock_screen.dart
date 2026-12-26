import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart'
    show
        AnimatedGardenIcon,
        BigCard,
        BlackPillButton,
        GardenIconMoment,
        GardenParticles,
        GardenV6Context;
import '../../core/lock/app_lock.dart';
import '../../core/lock/biometric_auth.dart';
import '../../core/theme/garden_effects.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart' show toPersianDigits;
import '../coach/v6_lane_widgets.dart';
import '../today/living_header.dart'
    show gardenPhaseForHour, GardenDayPhaseData;
import 'pin_pad.dart';
import '../../core/design_system/garden_icons.dart';

/// Garden lock screen, v6 «Iconly style».
///
/// Forced dark palette in both brightness modes: a lock screen
/// must stay legible at a glance, outdoors, half asleep. The
/// living background asset for the current day phase sits under
/// a strong scrim; the hero is a painted mesh panel with the 3D
/// plant and clay shield, PIN keys are borderless v6 discs and
/// the recovery note a radius-32 BigCard. There is no live blur
/// on this screen at all — every surface is painted. Particles
/// follow the effects scope (off in reduce-motion/performance).
class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key, this.now});

  /// Injectable clock for tests/screenshots.
  final DateTime? now;

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  final _padKey = GlobalKey<PinPadState>();
  String? _message;
  bool _busy = false;
  bool _biometricAvailable = false;
  bool _autoPrompted = false;
  Timer? _delayTimer;
  Duration _delayRemaining = Duration.zero;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepare());
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

  Future<void> _prepare() async {
    final controller = ref.read(appLockControllerProvider.notifier);
    _syncDelay(controller);
    final record = ref.read(appLockControllerProvider).record;
    if (record == null || !record.biometricEnabled) return;
    final availability = await controller.biometricAvailability();
    if (!mounted) return;
    setState(
      () =>
          _biometricAvailable = availability == BiometricAvailability.available,
    );
    // One gentle auto-prompt per lock episode; cancelling it
    // simply leaves the PIN pad, it never re-prompts in a loop.
    if (_biometricAvailable && !_autoPrompted) {
      _autoPrompted = true;
      await _tryBiometric();
    }
  }

  void _syncDelay(AppLockController controller) {
    _delayTimer?.cancel();
    final remaining = controller.delayRemaining;
    if (mounted) setState(() => _delayRemaining = remaining);
    if (remaining <= Duration.zero) return;
    _delayTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final next = controller.delayRemaining;
      setState(() => _delayRemaining = next);
      if (next <= Duration.zero) {
        _delayTimer?.cancel();
        setState(() => _message = null);
      }
    });
  }

  Future<void> _onPinChanged(String digits) async {
    final record = ref.read(appLockControllerProvider).record;
    if (record == null || digits.length != record.pinLength || _busy) {
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    final controller = ref.read(appLockControllerProvider.notifier);
    final result = await controller.unlockWithPin(digits);
    if (!mounted) return;
    setState(() => _busy = false);
    switch (result) {
      case PinUnlockResult.success:
      case PinUnlockResult.notLocked:
        break; // Gate removes the overlay.
      case PinUnlockResult.wrongPin:
        _padKey.currentState?.clear();
        setState(() => _message = 'این رمز درست نبود. آروم، دوباره تلاش کن.');
        _syncDelay(controller);
      case PinUnlockResult.delayed:
        _padKey.currentState?.clear();
        _syncDelay(controller);
      case PinUnlockResult.error:
        _padKey.currentState?.clear();
        setState(
          () => _message =
              'بررسی رمز نشد. یه بار دیگه تلاش کن؛ داده‌هات سر جاشه.',
        );
    }
  }

  Future<void> _tryBiometric() async {
    if (_busy) return;
    setState(() => _busy = true);
    final ok = await ref
        .read(appLockControllerProvider.notifier)
        .unlockWithBiometric();
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      setState(() => _message = 'تأیید زیستی انجام نشد؛ با رمزت بازش کن.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appLockControllerProvider);
    // Forced dark tokens for the whole subtree (see file doc).
    final tokens = GardenTokens.dark();
    final theme = Theme.of(context).copyWith(extensions: [tokens]);
    final effects = GardenEffects.of(context);
    final now = widget.now ?? DateTime.now();
    final phase = gardenPhaseForHour(now.hour);

    // Own ScaffoldMessenger: app snackbars must not duplicate
    // onto the lock screen's Scaffold (and vice versa).
    return ScaffoldMessenger(
      child: Theme(
        data: theme,
        child: Scaffold(
          backgroundColor: tokens.forest950,
          body: Stack(
            fit: StackFit.expand,
            children: [
              // Living background, pre-blurred asset; gradient
              // fallback if the asset ever fails to decode.
              ExcludeSemantics(
                child: Image.asset(
                  phase.assetPath,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) => DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [tokens.forest800, tokens.forest950],
                      ),
                    ),
                  ),
                ),
              ),
              // Contrast scrim: cream on the scrimmed image stays
              // AA even over the brightest sky pixel.
              ExcludeSemantics(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        tokens.forest950.withValues(alpha: 0.45),
                        tokens.forest950.withValues(alpha: 0.88),
                      ],
                    ),
                  ),
                ),
              ),
              // No particles while checking: that backdrop is
              // transient (and unreachable in production wiring).
              if (effects.particlesEnabled &&
                  state.phase != AppLockPhase.checking)
                Positioned.fill(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: GardenParticles(count: 8, color: tokens.amber),
                    ),
                  ),
                ),
              SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    GardenSpace.page,
                    GardenSpace.s24,
                    GardenSpace.page,
                    GardenSpace.s24,
                  ),
                  child: Column(
                    children: [
                      // v6 hero: painted mesh panel (zero live
                      // blur) with the 3D plant, clay shield and
                      // a morphing lock glyph.
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Semantics(
                          image: true,
                          label: 'گیاه سه‌بعدی باغت در گلدان سفالی، منتظر تو',
                          child: ExcludeSemantics(
                            child: Builder(
                              builder: (context) => V6MeshPanel(
                                height: 168,
                                padding: const EdgeInsets.all(16),
                                child: Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    Image.asset(
                                      'assets/images/garden/plant_stage_4.webp',
                                      width: 132,
                                      height: 132,
                                      fit: BoxFit.contain,
                                      errorBuilder: (context, error, stack) =>
                                          GardenIcon(
                                            GardenIcons.ecoOutlined,
                                            size: 80,
                                            color: tokens.moss400,
                                          ),
                                    ),
                                    // No corner shield clay: lock
                                    // glyph + recovery card already
                                    // carry it (v8).
                                    PositionedDirectional(
                                      top: 0,
                                      start: 0,
                                      child: AnimatedGardenIcon(
                                        icon: GardenIcons.lockOutline,
                                        filledIcon: GardenIcons.lock,
                                        active: true,
                                        moment: GardenIconMoment.morph,
                                        size: 30,
                                        color: context.gardenV6.onMesh,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: GardenSpace.s16),
                      Semantics(
                        header: true,
                        child: Text(
                          'باغت قفله',
                          textAlign: TextAlign.center,
                          style: tokens
                              .titleStyle(color: tokens.cream)
                              .copyWith(
                                fontSize: 26,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      const SizedBox(height: GardenSpace.s8),
                      Text(
                        switch (state.phase) {
                          AppLockPhase.checking =>
                            'یه لحظه صبر کن، داریم در باغ رو آماده می‌کنیم…',
                          AppLockPhase.error =>
                            'خواندن قفل باغ نشد. داده‌هات سر جاشه و '
                                'رمزگذاری‌شده‌ست؛ دوباره تلاش کن.',
                          _ => 'رمزت رو بزن تا وارد باغت بشی.',
                        },
                        textAlign: TextAlign.center,
                        style: tokens
                            .bodyStyle(color: tokens.sage200)
                            .copyWith(height: 1.85),
                      ),
                      const SizedBox(height: GardenSpace.s24),
                      if (state.phase == AppLockPhase.checking)
                        // Static sprout, no spinner: this state is
                        // a brief backdrop, not a loading screen.
                        GardenIcon(
                          GardenIcons.ecoOutlined,
                          size: 40,
                          color: tokens.moss400,
                          semanticLabel: 'در حال آماده‌کردن باغ',
                        )
                      else if (state.phase == AppLockPhase.error)
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 420),
                          child: Builder(
                            builder: (context) => BlackPillButton(
                              label: 'دوباره تلاش کن',
                              icon: GardenIcons.refresh,
                              onPressed: () => ref
                                  .read(appLockControllerProvider.notifier)
                                  .retryInit(),
                            ),
                          ),
                        )
                      else ...[
                        // Reserved message slot: wrong-PIN and
                        // delay copy appear here without pushing
                        // the pad down (alignment stability), and
                        // announce as a live region.
                        ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 56),
                          child: Center(
                            child: Semantics(
                              liveRegion: true,
                              child: Text(
                                _delayRemaining > Duration.zero
                                    ? 'چند بار رمز اشتباه زده شد. '
                                          '${toPersianDigits(_delayRemaining.inSeconds.toString())} '
                                          'ثانیه صبر کن و بعد دوباره تلاش کن؛ '
                                          'هیچی پاک نمی‌شه.'
                                    : (_message ?? ''),
                                textAlign: TextAlign.center,
                                style: tokens
                                    .bodySmallStyle(
                                      color: _delayRemaining > Duration.zero
                                          ? tokens.amber
                                          // Dark berryText on
                                          // forest950 = 4.54:1.
                                          : tokens.berryText,
                                    )
                                    .copyWith(height: 1.85),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: GardenSpace.s12),
                        PinPad(
                          key: _padKey,
                          onDark: true,
                          autofocus: true,
                          expectedLength: state.record?.pinLength,
                          enabled: !_busy && _delayRemaining <= Duration.zero,
                          onChanged: _onPinChanged,
                          onBiometric:
                              _biometricAvailable &&
                                  (state.record?.biometricEnabled ?? false)
                              ? _tryBiometric
                              : null,
                        ),
                        // Explicit biometric affordance beside the
                        // pad key: same action, words included, so
                        // nobody has to guess what the glyph means.
                        if (_biometricAvailable &&
                            (state.record?.biometricEnabled ?? false)) ...[
                          const SizedBox(height: GardenSpace.s12),
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 420),
                            child: Builder(
                              builder: (context) => V6QuietPillButton(
                                label: 'با اثر انگشت یا چهره باز کن',
                                onPressed: _busy ? null : _tryBiometric,
                              ),
                            ),
                          ),
                        ],
                        if (_busy) ...[
                          const SizedBox(height: GardenSpace.s12),
                          SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: tokens.moss400,
                              semanticsLabel: 'در حال بررسی رمز',
                            ),
                          ),
                        ],
                      ],
                      const SizedBox(height: GardenSpace.sectionGap),
                      // Honest recovery copy, also in settings:
                      // no backdoor exists, by design. In a quiet
                      // fake-glass card so it reads as care, not
                      // fine print.
                      ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Builder(
                          builder: (context) => BigCard(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const ClayImage(
                                  ClayAssets.quitShield,
                                  size: 48,
                                ),
                                const SizedBox(width: GardenSpace.s12),
                                Expanded(
                                  child: Text(
                                    'رمزت رو فراموش کردی؟ بازیابی‌ای نیست؛ '
                                    'فقط پشتیبان رمزدار خودت برش می‌گردونه.',
                                    style: tokens
                                        .bodySmallStyle(
                                          color: context.gardenV6.quietText,
                                        )
                                        .copyWith(height: 1.85),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
