import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/garden_effects.dart';
import '../theme/garden_tokens.dart';
import 'garden_internal.dart';

/// Liquid Glass material system (design-system v3).
///
/// Two-layer law (Apple HIG, RESEARCH-LIQUID-GLASS.md): glass is
/// the FUNCTIONAL layer floating above content, never the content
/// itself. Three levels + one tinted variant:
///
/// * [GardenMaterialLevel.chrome] — dock, header, sheet, dialog,
///   snackbar. The ONLY level that may create a live
///   [BackdropFilter] (Regular glass: adaptive tint, readable on
///   any content; Clear glass is never used for text-bearing
///   chrome). Recipe: gradient fill (light white 90% -> 84%, dark
///   forest 950 ~76% with a white sheen), 1px specular top edge,
///   inner border gradient bright-top -> dark-bottom
///   (refraction-feel edge darkening), two-layer garden shadow.
/// * [GardenMaterialLevel.content] — cards. Fake glass: layered
///   translucent gradient + specular edge, NO BackdropFilter.
///   Safe over the pre-blurred living background / scrim.
/// * [GardenMaterialLevel.sunken] — solid recessed wells (inputs,
///   segmented track, skeleton): opaque, inverted edge (dark top
///   inner line, light bottom lip).
/// * [GardenMaterialLevel.prominent] — glassProminent: the ONE
///   tinted primary action per screen. Tint lives on the fill,
///   never on the glyph/text; every other control stays neutral.
///
/// Blur budget: at most TWO live BackdropFilters per screen,
/// dock included. At rest that is the dock alone (the header is
/// fake chrome + scroll-edge fade); opening a sheet or dialog
/// spends the second. Never stack two modal glass surfaces —
/// a dialog over a sheet must pass `liveBlur: false`.
///
/// Performance mode or reduce-transparency renders every level
/// opaque (chromeOpaque / contentOpaque / sunken) with identical
/// layout and no BackdropFilter.
enum GardenMaterialLevel { chrome, content, sunken, prominent }

/// A Liquid Glass surface. Visual only: callers own semantics,
/// taps and padding of interactive children (see GardenGlassCard,
/// GardenButton, GardenFloatingDock for composed controls).
class GardenLiquidSurface extends StatelessWidget {
  const GardenLiquidSurface({
    super.key,
    required this.child,
    this.level = GardenMaterialLevel.content,
    this.radius,
    this.padding,
    this.tint,
    this.liveBlur,
    this.blurSigma,
    this.shadowLevel,
    this.specular = true,
  });

  final Widget child;
  final GardenMaterialLevel level;

  /// Corner radius; defaults to the card radius. Pass
  /// [GardenRadius.capsule] for controls, or a concentric child
  /// radius ([GardenRadius.concentric]) when nested.
  final BorderRadius? radius;

  final EdgeInsetsGeometry? padding;

  /// Content-aware tint: blended into the fill at low alpha so
  /// the surface picks up a whisper of the content's colour.
  /// For [GardenMaterialLevel.prominent] the tint IS the fill
  /// (defaults to the primary gradient). Tint discipline: one
  /// tinted element per screen region, on the fill only.
  final Color? tint;

  /// Live backdrop blur. Null = automatic (chrome only). Still
  /// gated by `GardenEffects.liveBlurEnabled`; content, sunken
  /// and prominent NEVER blur, whatever this says.
  final bool? liveBlur;

  /// Blur sigma override (dock/sheet pass their 24 tokens).
  final double? blurSigma;

  /// Elevation shadow tier 0-3; defaults by level
  /// (chrome 3, content 1, sunken/prominent 0/2).
  final int? shadowLevel;

  /// Specular edge + edge darkening. Off only for tiny discs
  /// where the edge would read as noise.
  final bool specular;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final effects = GardenEffects.of(context);
    final borderRadius = radius ?? BorderRadius.circular(tokens.radiusCard);
    final opaque = effects.opaqueGlass;

    final (top, bottom) = switch (level) {
      GardenMaterialLevel.chrome =>
        opaque
            ? (tokens.chromeOpaque, tokens.chromeOpaque)
            : (tokens.chromeGlassTop, tokens.chromeGlassBottom),
      GardenMaterialLevel.content =>
        opaque
            ? (tokens.contentOpaque, tokens.contentOpaque)
            : (tokens.contentGlassTop, tokens.contentGlassBottom),
      GardenMaterialLevel.sunken => (
        tokens.surfaceSunken,
        tokens.surfaceSunken,
      ),
      GardenMaterialLevel.prominent =>
        tint == null
            ? (tokens.glassProminentTop, tokens.glassProminentBottom)
            : (
                Color.lerp(tint, Colors.white, tokens.isDark ? 0.12 : 0.12)!,
                tint!,
              ),
    };

    // Content-aware tint wash (not for prominent/sunken, whose
    // fills are already the statement).
    Color wash(Color base) {
      if (tint == null ||
          level == GardenMaterialLevel.prominent ||
          level == GardenMaterialLevel.sunken ||
          opaque) {
        return base;
      }
      return Color.alphaBlend(tint!.withValues(alpha: 0.10), base);
    }

    final shadows = tokens.shadowsFor(
      shadowLevel ??
          switch (level) {
            GardenMaterialLevel.chrome => 3,
            GardenMaterialLevel.content => 1,
            GardenMaterialLevel.sunken => 0,
            GardenMaterialLevel.prominent => 2,
          },
    );

    Widget surface = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: shadows,
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [wash(top), wash(bottom)],
          stops: const [0, 0.55],
        ),
      ),
      // Owner hard rule (v6 phone fix): NO hairline / specular
      // top-edge above any button, card, chip, field or element,
      // either theme. The former specular painter is gone; the
      // [specular] flag is kept only for call-site compatibility
      // and intentionally draws nothing.
      child: padding != null ? Padding(padding: padding!, child: child) : child,
    );

    final blur =
        level == GardenMaterialLevel.chrome &&
        (liveBlur ?? true) &&
        effects.liveBlurEnabled;
    if (blur) {
      final sigma = blurSigma ?? tokens.blurChrome;
      surface = ClipRRect(
        borderRadius: borderRadius,
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
          child: surface,
        ),
      );
    }

    return RepaintBoundary(child: surface);
  }
}

/// Soft scroll-edge effect: content dissolves under chrome
/// instead of ending at a hard line. Place directly under the
/// header (fade down) or above the dock (fade up). No blur —
/// this is what lets the header stay fake chrome within the
/// two-BackdropFilter budget.
class GardenScrollEdgeFade extends StatelessWidget {
  const GardenScrollEdgeFade({
    super.key,
    this.height = 24,
    this.fromTop = true,
    this.color,
  });

  final double height;

  /// True: fades downward from the header. False: fades upward
  /// into the dock.
  final bool fromTop;

  /// Fade colour; defaults to the page background token.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final base = color ?? tokens.background;
    return IgnorePointer(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: fromTop ? Alignment.topCenter : Alignment.bottomCenter,
              end: fromTop ? Alignment.bottomCenter : Alignment.topCenter,
              colors: [base.withValues(alpha: 0.85), base.withValues(alpha: 0)],
            ),
          ),
        ),
      ),
    );
  }
}

/// Materialize transition for glass chrome (v3): the surface
/// condenses — scale 0.96 -> 1, fade, and a short blur-feel —
/// instead of plain-fading, mirroring how Liquid Glass appears.
/// Reduce-motion / performance mode: instant, fully opaque.
/// The blur is an [ImageFiltered] on the small chrome element
/// only and never animates a BackdropFilter radius.
class GardenMaterialize extends StatelessWidget {
  const GardenMaterialize({
    super.key,
    required this.child,
    this.visible = true,
  });

  final Widget child;
  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!gardenAnimationsOn(context)) {
      return visible ? child : const SizedBox.shrink();
    }
    return TweenAnimationBuilder<double>(
      tween: Tween(end: visible ? 1 : 0),
      duration: GardenMotion.materialize,
      curve: GardenMotion.enter,
      builder: (context, t, child) {
        if (t <= 0) return const SizedBox.shrink();
        final sigma = (1 - t) * 6;
        Widget result = Opacity(
          opacity: t.clamp(0, 1),
          child: Transform.scale(scale: 0.96 + 0.04 * t, child: child),
        );
        if (sigma > 0.1) {
          result = ImageFiltered(
            imageFilter: ui.ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
            child: result,
          );
        }
        return result;
      },
      child: child,
    );
  }
}
