import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/focus/focus_controller.dart';
import '../design_system/garden_liquid_glass.dart';
import '../design_system/garden_pressable.dart';
import '../focus/focus_logic.dart';
import '../theme/garden_tokens.dart';
import 'nav_model.dart';
import '../design_system/garden_icons.dart';
import '../l10n/app_locale.dart';
import '../l10n/strings_shell_misc.dart';

/// Shell search + focus chrome (v3 Liquid Glass).
///
/// The five-tab dock capsule itself is `GardenFloatingDock`
/// (core/design_system/garden_dock.dart): floating chrome glass
/// with a morphing glassProminent active pill. This file owns the
/// two shell pieces that float with it:
///
/// * [NavSearchHit] / [NavSearchHitTile] — one real search hit
///   (tasks / habits / exercise bank), shared by the desktop
///   sidebar results and the mobile search sheet.
/// * [FocusMiniPlayer] — the running-focus timer capsule above
///   the dock while a session is live.
///
/// Blur budget (max two live BackdropFilters per screen, dock
/// included): at rest the dock owns the live layer and the app
/// bar is fake chrome + scroll-edge fade. While a focus session
/// is live the mini-player takes the live layer (chrome glass,
/// `tokens.blurDock`) and the shell drops the dock to fake glass
/// (`liveBlur: !focusLive` in app_shell.dart), so dock +
/// mini-player still cost one live blur and a sheet/dialog may
/// spend the second. Performance mode / reduce-transparency
/// renders both opaque with identical layout — that fallback is
/// inside [GardenLiquidSurface], not re-implemented here.

/// One hit from the real search (tasks / habits / exercise bank) —
/// the same search the desktop sidebar and the mobile sheet run.
class NavSearchHit {
  const NavSearchHit(this.label, this.kind, this.icon, this.page);

  final String label;
  final String kind;
  final GardenIconData icon;
  final NavPage page;
}

/// One search-hit row, shared by the desktop sidebar results and
/// the mobile search sheet.
///
/// Alignment: 40dp sunken icon disc (20dp glyph, optically
/// centred), 12dp gap, label on the same baseline grid as the
/// kind tag at the trailing edge; row padding 12/8 on the
/// GardenSpace grid, ink radius [GardenRadius.small] concentric
/// with the disc. The row is at least 56dp tall.
///
/// [onDark] pins the row to the dark-forest sidebar palette (cream
/// label, sage kind/icon) in BOTH themes — the sidebar ground is
/// always dark, so semantic light-mode colours would vanish on it.
/// The mobile sheet leaves it false and follows the active theme.
/// No faintText anywhere: the sheet is chrome glass, where faint
/// is under AA (v3 rule) — mutedText is the quietest allowed.
class NavSearchHitTile extends ConsumerWidget {
  const NavSearchHitTile({
    super.key,
    required this.hit,
    required this.onTap,
    this.onDark = false,
  });

  final NavSearchHit hit;
  final VoidCallback onTap;
  final bool onDark;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = onDark ? GardenTokens.dark() : context.garden;
    final labelColor = onDark ? tokens.cream : tokens.onSurface;
    final mutedColor = onDark ? tokens.sage200 : tokens.mutedText;
    return Semantics(
      container: true,
      button: true,
      label: s.smPairComma.smArgs([hit.label, hit.kind]),
      onTap: onTap,
      child: ExcludeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(GardenRadius.small),
            splashColor: tokens.primary.withValues(alpha: 0.12),
            highlightColor: Colors.transparent,
            focusColor: tokens.focusRing.withValues(alpha: 0.14),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 56),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: GardenSpace.s12,
                  vertical: GardenSpace.s8,
                ),
                child: Row(
                  children: [
                    GardenLiquidSurface(
                      level: GardenMaterialLevel.sunken,
                      radius: BorderRadius.circular(GardenRadius.capsule),
                      shadowLevel: 0,
                      child: SizedBox(
                        width: GardenSpace.s40,
                        height: GardenSpace.s40,
                        child: GardenIcon(
                          hit.icon,
                          size: GardenIcon.small,
                          color: mutedColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: GardenSpace.s12),
                    Expanded(
                      child: Text(
                        hit.label,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: tokens
                            .bodyStyle(
                              color: labelColor,
                              weight: FontWeight.w600,
                            )
                            .copyWith(height: 1.6),
                      ),
                    ),
                    const SizedBox(width: GardenSpace.s12),
                    Text(hit.kind, style: tokens.labelStyle(color: mutedColor)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A floating chrome-glass capsule showing the running/paused
/// focus timer above the bottom dock: timer disc + phase label +
/// Persian mm:ss + pause/resume. Tapping it opens the focus
/// page. Returns nothing when idle — the dock stands alone.
///
/// Material: [GardenLiquidSurface] chrome (specular edge,
/// edge-darkening, two-layer shadow) with live blur at
/// `tokens.blurDock`; while this is visible the shell drops the
/// dock to fake glass, so the screen still holds one live blur
/// at rest and a modal may spend the second. Opaque fallback in
/// performance / reduce-transparency mode is automatic and keeps
/// the identical layout. Entrance is the v3 materialize
/// (condense, never plain fade; instant under reduce-motion).
///
/// Alignment: 40dp sunken disc, 12dp gap, label+timer on one
/// baseline, 48dp pause target flush to the trailing edge with
/// 4dp capsule padding (concentric: capsule radius − 4). The
/// whole capsule is ≥56dp tall; the pause button keeps its own
/// semantics, the capsule announces label + time as one button.
///
/// [compact]: the narrow form — no bottom padding, no phase
/// label, timer only.
class FocusMiniPlayer extends ConsumerStatefulWidget {
  const FocusMiniPlayer({super.key, this.compact = false});

  final bool compact;

  @override
  ConsumerState<FocusMiniPlayer> createState() => _FocusMiniPlayerState();
}

class _FocusMiniPlayerState extends ConsumerState<FocusMiniPlayer> {
  AppStrings get s => ref.read(appStringsProvider);

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // The 1 Hz tick runs ONLY while a session is active (running
    // or paused). Starting it unconditionally would call setState
    // every second even with no session — the player is hidden
    // then, but the shell would still rebuild this widget 1x/s.
    _syncTimer(ref.read(focusControllerProvider));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Start the tick when a session starts, cancel it when the
  /// session ends. Called from initState and from the provider
  /// listener in build (a provider change does not go through
  /// didUpdateWidget).
  void _syncTimer(FocusTimerState state) {
    final active = state.isRunning || state.isPaused;
    if (active && _timer == null) {
      // 1 Hz tick is enough for a seconds display, and setState
      // here rebuilds only this widget, not the shell.
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!active && _timer != null) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.watch(appStringsProvider);
    final state = ref.watch(focusControllerProvider);
    ref.listen(focusControllerProvider, (_, next) => _syncTimer(next));
    if (!state.isRunning && !state.isPaused) {
      return const SizedBox.shrink();
    }
    final tokens = context.garden;
    final now = DateTime.now();
    final seconds = state.isCountdown
        ? state.remainingSecondsAt(now)
        : state.elapsedSecondsAt(now);
    final mm = (seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (seconds % 60).toString().padLeft(2, '0');
    final clock = s.digits('$mm:$ss');
    final label = state.isPaused
        ? s.smFocusPause
        : (state.phase == FocusPhase.shortBreak ||
              state.phase == FocusPhase.longBreak ||
              state.phase == FocusPhase.flowBreak)
        ? s.smFocusTakeBreak
        : s.focusWord;
    final radius = BorderRadius.circular(GardenRadius.capsule);

    final capsule = GardenLiquidSurface(
      level: GardenMaterialLevel.chrome,
      radius: radius,
      // The shell drops the dock to fake glass while a session
      // is live, so this is the screen's one resting live blur;
      // GardenLiquidSurface gates it on liveBlurEnabled and
      // renders opaque chrome in performance/reduce-transparency.
      liveBlur: true,
      blurSigma: tokens.blurDock,
      child: GardenPressable(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: () => goToPage(ref, NavPage.focus),
            borderRadius: radius,
            splashColor: tokens.primary.withValues(alpha: 0.08),
            highlightColor: Colors.transparent,
            focusColor: tokens.focusRing.withValues(alpha: 0.14),
            child: Padding(
              padding: EdgeInsetsDirectional.only(
                start: widget.compact ? GardenSpace.s12 : GardenSpace.s16,
                end: GardenSpace.s4,
                top: GardenSpace.s4,
                bottom: GardenSpace.s4,
              ),
              child: Row(
                children: [
                  GardenLiquidSurface(
                    level: GardenMaterialLevel.sunken,
                    radius: BorderRadius.circular(GardenRadius.capsule),
                    shadowLevel: 0,
                    child: SizedBox(
                      width: GardenSpace.s40,
                      height: GardenSpace.s40,
                      child: GardenIcon(
                        GardenIcons.timerOutlined,
                        size: GardenIcon.small,
                        color: tokens.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: GardenSpace.s12),
                  Expanded(
                    child: Semantics(
                      container: true,
                      button: true,
                      label: widget.compact
                          ? s.smPairComma.smArgs([label, clock])
                          : s.smTapToOpenFocus.smArgs([label, clock]),
                      onTap: () => goToPage(ref, NavPage.focus),
                      child: ExcludeSemantics(
                        child: Text(
                          widget.compact ? clock : '$label  $clock',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tokens
                              .subtitleStyle(color: tokens.onSurface)
                              .copyWith(
                                fontWeight: FontWeight.w700,
                                height: 1.5,
                                fontFeatures: GardenType.tabular,
                              ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: GardenSpace.s8),
                  IconButton(
                    icon: GardenIcon(
                      state.isPaused
                          ? GardenIcons.playArrowRounded
                          : GardenIcons.pauseRounded,
                      size: GardenIcon.medium,
                      color: tokens.onSurface,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    tooltip: state.isPaused ? s.smContinue : s.smFocusPause,
                    onPressed: () {
                      final notifier = ref.read(
                        focusControllerProvider.notifier,
                      );
                      if (state.isPaused) {
                        notifier.resume();
                      } else {
                        notifier.pause();
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );

    return Padding(
      padding: EdgeInsets.only(bottom: widget.compact ? 0 : GardenSpace.s8),
      child: GardenMaterialize(child: capsule),
    );
  }
}
