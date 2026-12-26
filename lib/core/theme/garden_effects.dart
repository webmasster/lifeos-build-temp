import 'package:flutter/material.dart';

/// User-facing performance preference for decorative effects.
///
/// * [auto]: let [GardenEffectsScope] apply its conservative display
///   heuristic (documented on [GardenEffects.autoPerformanceSuggested]).
/// * [on]: always disable live blur and particles.
/// * [off]: always allow live blur and particles (subject to the
///   separate particles and reduce-motion preferences).
enum PerformanceMode { auto, on, off }

extension PerformanceModeX on PerformanceMode {
  String get storageValue => name;

  static PerformanceMode fromStorage(String? value) {
    return PerformanceMode.values.firstWhere(
      (mode) => mode.name == value,
      orElse: () => PerformanceMode.auto,
    );
  }
}

/// Resolved, presentation-only effect switches for Living Garden.
///
/// Read with [GardenEffects.of]. The values already combine the
/// user's settings with the platform accessibility flags, so widgets
/// should branch on [animationsEnabled], [liveBlurEnabled] and
/// [particlesEnabled] instead of re-deriving the policy.
@immutable
class GardenEffects {
  const GardenEffects({
    required this.reduceMotion,
    required this.systemReduceMotion,
    required this.performanceMode,
    required this.performanceModeActive,
    required this.particlesEnabled,
    required this.animationsEnabled,
    required this.liveBlurEnabled,
    this.reduceTransparency = false,
  });

  /// Effective reduce-motion: the app setting OR a platform flag
  /// (`disableAnimations` / `accessibleNavigation`).
  final bool reduceMotion;

  /// Whether a platform accessibility flag requested reduced motion,
  /// regardless of the in-app setting.
  final bool systemReduceMotion;

  /// The user's stored preference, before auto resolution.
  final PerformanceMode performanceMode;

  /// Whether performance mode is actually in force right now.
  final bool performanceModeActive;

  /// Effective particles switch: user preference, suppressed by
  /// reduce-motion and by active performance mode.
  final bool particlesEnabled;

  /// False when motion should be removed or replaced with an
  /// instant/cross-fade transition.
  final bool animationsEnabled;

  /// False when components must use fake glass (a translucent fill
  /// over a pre-blurred background) instead of a live
  /// `BackdropFilter`.
  final bool liveBlurEnabled;

  /// v3: user/platform asked for less translucency. Glass surfaces
  /// render their opaque equivalents (same layout, no see-through)
  /// and live blur is off. Flutter exposes no direct
  /// reduce-transparency flag, so the scope maps the platform
  /// high-contrast setting onto this, and settings may force it.
  final bool reduceTransparency;

  /// True when glass must render opaque: performance mode or
  /// reduce-transparency. Components branch on this, not on the
  /// individual switches.
  bool get opaqueGlass => performanceModeActive || reduceTransparency;

  /// Conservative auto heuristic. This is deliberately NOT claimed
  /// to detect weak hardware: Flutter exposes no reliable GPU/CPU
  /// capability signal here. It only reacts to display facts that
  /// make full-screen blur unusually expensive or already capped:
  ///
  /// * a refresh rate below 50 Hz (for example a battery-saver cap), or
  /// * a 60 Hz-or-slower display driving more than about 3.5
  ///   megapixels, where two live blur layers are costly per frame.
  ///
  /// A normal 60 Hz 1080p phone (about 2.3 megapixels) is therefore
  /// left alone, and the user can always force the mode on or off.
  static bool autoPerformanceSuggested({
    required double refreshRate,
    required Size physicalSize,
  }) {
    if (refreshRate > 0 && refreshRate < 50) return true;
    final megapixels = physicalSize.width * physicalSize.height / 1000000;
    return refreshRate > 0 && refreshRate <= 60 && megapixels > 3.5;
  }

  /// Pure resolution step, exposed for tests and for [GardenEffectsScope].
  static GardenEffects resolve({
    required bool reduceMotion,
    required PerformanceMode performanceMode,
    required bool particlesEnabled,
    bool systemDisableAnimations = false,
    bool accessibleNavigation = false,
    bool autoPerformanceSuggested = false,
    bool reduceTransparency = false,
  }) {
    final systemReduceMotion = systemDisableAnimations || accessibleNavigation;
    final effectiveReduceMotion = reduceMotion || systemReduceMotion;
    final performanceActive = switch (performanceMode) {
      PerformanceMode.on => true,
      PerformanceMode.off => false,
      PerformanceMode.auto => autoPerformanceSuggested,
    };
    return GardenEffects(
      reduceMotion: effectiveReduceMotion,
      systemReduceMotion: systemReduceMotion,
      performanceMode: performanceMode,
      performanceModeActive: performanceActive,
      particlesEnabled:
          particlesEnabled && !effectiveReduceMotion && !performanceActive,
      animationsEnabled: !effectiveReduceMotion,
      liveBlurEnabled: !performanceActive && !reduceTransparency,
      reduceTransparency: reduceTransparency,
    );
  }

  /// The resolved effects for [context]. Without a
  /// [GardenEffectsScope] ancestor this returns the defaults
  /// (auto performance, particles on) still honouring the platform
  /// accessibility flags, so isolated previews and tests behave.
  static GardenEffects of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_GardenEffectsInherited>();
    if (scope != null) return scope.effects;
    final mediaQuery = MediaQuery.maybeOf(context);
    return resolve(
      reduceMotion: false,
      performanceMode: PerformanceMode.auto,
      particlesEnabled: true,
      systemDisableAnimations: mediaQuery?.disableAnimations ?? false,
      accessibleNavigation: mediaQuery?.accessibleNavigation ?? false,
      reduceTransparency: mediaQuery?.highContrast ?? false,
    );
  }

  /// Duration to actually animate with: zero when animations are
  /// disabled, otherwise [duration] unchanged.
  Duration duration(Duration duration) =>
      animationsEnabled ? duration : Duration.zero;

  @override
  bool operator ==(Object other) =>
      other is GardenEffects &&
      other.reduceMotion == reduceMotion &&
      other.systemReduceMotion == systemReduceMotion &&
      other.performanceMode == performanceMode &&
      other.performanceModeActive == performanceModeActive &&
      other.particlesEnabled == particlesEnabled &&
      other.animationsEnabled == animationsEnabled &&
      other.liveBlurEnabled == liveBlurEnabled &&
      other.reduceTransparency == reduceTransparency;

  @override
  int get hashCode => Object.hash(
    reduceMotion,
    systemReduceMotion,
    performanceMode,
    performanceModeActive,
    particlesEnabled,
    animationsEnabled,
    liveBlurEnabled,
    reduceTransparency,
  );
}

/// Provider-free scope that publishes [GardenEffects] to the subtree.
///
/// Wrap the app child once (see main.dart) with the persisted
/// settings; components read the resolved values via
/// [GardenEffects.of]. The scope also reads [MediaQuery] and the
/// display metrics, so platform flag or refresh-rate changes
/// re-resolve automatically.
class GardenEffectsScope extends StatelessWidget {
  const GardenEffectsScope({
    super.key,
    required this.reduceMotion,
    required this.performanceMode,
    required this.particlesEnabled,
    required this.child,
    this.reduceTransparency = false,
  });

  final bool reduceMotion;
  final PerformanceMode performanceMode;
  final bool particlesEnabled;
  final Widget child;

  /// Force opaque glass from settings; ORed with the platform
  /// high-contrast flag (see [GardenEffects.reduceTransparency]).
  final bool reduceTransparency;

  @override
  Widget build(BuildContext context) {
    final mediaQuery = MediaQuery.of(context);
    final view = View.of(context);
    final display = view.display;
    final effects = GardenEffects.resolve(
      reduceMotion: reduceMotion,
      performanceMode: performanceMode,
      particlesEnabled: particlesEnabled,
      systemDisableAnimations: mediaQuery.disableAnimations,
      accessibleNavigation: mediaQuery.accessibleNavigation,
      autoPerformanceSuggested: GardenEffects.autoPerformanceSuggested(
        refreshRate: display.refreshRate,
        physicalSize: display.size,
      ),
      reduceTransparency: reduceTransparency || mediaQuery.highContrast,
    );
    return _GardenEffectsInherited(effects: effects, child: child);
  }
}

class _GardenEffectsInherited extends InheritedWidget {
  const _GardenEffectsInherited({required this.effects, required super.child});

  final GardenEffects effects;

  @override
  bool updateShouldNotify(_GardenEffectsInherited oldWidget) =>
      effects != oldWidget.effects;
}
