import 'package:flutter/material.dart';

import '../theme/garden_tokens.dart';

/// Design-system v6 «Iconly style» tokens (owner references
/// 2026-12-13: mesh-gradient hero peach dawn -> teal, giant number,
/// white radius-32 borderless card, black pill CTA, teal->deep
/// gradient progress, filled-black / grey-outline dock icons with a
/// big black circular quick-add).
///
/// Garden adaptation, not a copy: the mesh runs warm peach dawn
/// through sage into deep teal (the garden at sunrise), dark mode
/// is deep warm charcoal with a muted mesh, and the black pill
/// inverts to cream in dark mode. No reference asset or geometry
/// is reused; every value below is ours.
///
/// Why this file exists: v6 is additive. The v5 [GardenTokens]
/// (lib/core/theme, outside this workstream's lane) keep serving
/// every existing page unchanged; page workers read v6 surfaces
/// through `context.gardenV6`. Coordinator: fold these roles into
/// [GardenTokens] when the theme lane opens, then delete this file.
///
/// Contrast (WCAG, measured, locked by
/// test/design_system/garden_v6_test.dart): every text pair below
/// is >= 4.5:1. Light: onMesh white on meshPeachDeep 5.36, on
/// meshClay 5.24, on meshSageDeep 6.21, on meshTeal 5.79;
/// onCard 17.43 on card;
/// quietText 5.49 on card; faintText 4.74 on card; onCta 18.44;
/// onBadge 5.67. Dark: onMesh cream 13.75 on meshBase; onCard
/// 13.75 on card; quietText 7.66 on card; onCta 15.97.
/// The mesh painter caps decorative blob alpha and lays a soft
/// centre scrim under the text zone so the painted worst pixel
/// stays near these stop values; do not raise blob alpha without
/// re-measuring.
@immutable
class GardenV6Tokens {
  const GardenV6Tokens._({
    required this.brightness,
    required this.meshBase,
    required this.meshPeachDeep,
    required this.meshClay,
    required this.meshSageDeep,
    required this.meshTeal,
    required this.meshGlowPeach,
    required this.meshGlowTeal,
    required this.onMesh,
    required this.onMeshQuiet,
    required this.card,
    required this.onCard,
    required this.quietText,
    required this.faintText,
    required this.cta,
    required this.onCta,
    required this.progressStart,
    required this.progressEnd,
    required this.progressTrack,
    required this.badge,
    required this.onBadge,
    required this.dock,
    required this.dockActive,
    required this.dockInactive,
    required this.segmentTrack,
    required this.segmentActive,
    required this.onSegmentActive,
    required this.tileGround,
  });

  factory GardenV6Tokens.light() => const GardenV6Tokens._(
    brightness: Brightness.light,
    // Mesh stops (all >= 5.3:1 under white text).
    meshBase: Color(0xFFB34A21),
    meshPeachDeep: Color(0xFFB34A21),
    meshClay: Color(0xFFA05A34),
    meshSageDeep: Color(0xFF2E6B5E),
    meshTeal: Color(0xFF14707A),
    // Decorative glows only — never a text background on their own.
    meshGlowPeach: Color(0xFFE08A5A),
    meshGlowTeal: Color(0xFF2A9D9B),
    onMesh: Color(0xFFFFFFFF),
    onMeshQuiet: Color(0xFFFFF3E4),
    card: Color(0xFFFFFFFF),
    onCard: Color(0xFF1A1A18),
    quietText: Color(0xFF6B6963),
    faintText: Color(0xFF76736A),
    cta: Color(0xFF141412),
    onCta: Color(0xFFFFFFFF),
    progressStart: Color(0xFF1B7F86),
    progressEnd: Color(0xFF0B4F4A),
    progressTrack: Color(0xFFE9E6DE),
    badge: Color(0xFFC22E20),
    onBadge: Color(0xFFFFFFFF),
    dock: Color(0xFFFFFFFF),
    dockActive: Color(0xFF141412),
    dockInactive: Color(0xFF76736A),
    // Darker than tileGround: the track sits on the page
    // background (F2EEE3) off-card, where F0EDE6 vanished and
    // the toggle read as one floating pill (v8 screenshot).
    segmentTrack: Color(0xFFE3DAC6),
    segmentActive: Color(0xFFFFFFFF),
    onSegmentActive: Color(0xFF1A1A18),
    tileGround: Color(0xFFF0EDE6),
  );

  factory GardenV6Tokens.dark() => const GardenV6Tokens._(
    brightness: Brightness.dark,
    // Deep warm charcoal base; mesh stops are muted washes over it.
    meshBase: Color(0xFF24221E),
    meshPeachDeep: Color(0xFF8A4B2A),
    meshClay: Color(0xFF6E4530),
    meshSageDeep: Color(0xFF3E5C4B),
    meshTeal: Color(0xFF14565C),
    meshGlowPeach: Color(0xFFB4703F),
    meshGlowTeal: Color(0xFF2A7F86),
    onMesh: Color(0xFFF4EEE3),
    onMeshQuiet: Color(0xFFD8D2C2),
    card: Color(0xFF24221E),
    onCard: Color(0xFFF4EEE3),
    quietText: Color(0xFFB8B4A8),
    faintText: Color(0xFFA8A49A),
    // Cream inversion of the black pill.
    cta: Color(0xFFF4EEE3),
    onCta: Color(0xFF1A1A18),
    progressStart: Color(0xFF3FA8A0),
    progressEnd: Color(0xFF7FC4BC),
    progressTrack: Color(0xFF3A382F),
    badge: Color(0xFFC22E20),
    onBadge: Color(0xFFFFFFFF),
    dock: Color(0xFF24221E),
    dockActive: Color(0xFFF4EEE3),
    // Lifted from A8A49A: inactive glyphs must read clearly
    // against the charcoal capsule (well above 4.5:1).
    dockInactive: Color(0xFFCFC9BA),
    segmentTrack: Color(0xFF33302A),
    segmentActive: Color(0xFFF4EEE3),
    onSegmentActive: Color(0xFF1A1A18),
    tileGround: Color(0xFF33302A),
  );

  /// Resolves from the ambient v5 tokens so v6 surfaces always
  /// agree with the app theme (incl. the Settings theme control).
  factory GardenV6Tokens.of(BuildContext context) =>
      context.garden.isDark ? GardenV6Tokens.dark() : GardenV6Tokens.light();

  final Brightness brightness;
  bool get isDark => brightness == Brightness.dark;

  // Mesh hero.
  final Color meshBase;
  final Color meshPeachDeep;
  final Color meshClay;
  final Color meshSageDeep;
  final Color meshTeal;
  final Color meshGlowPeach;
  final Color meshGlowTeal;
  final Color onMesh;
  final Color onMeshQuiet;

  // Big card.
  final Color card;
  final Color onCard;
  final Color quietText;
  final Color faintText;

  // Black pill CTA (cream inversion in dark).
  final Color cta;
  final Color onCta;

  // Gradient progress (teal -> deep; brightens in dark).
  final Color progressStart;
  final Color progressEnd;
  final Color progressTrack;

  // Count badge.
  final Color badge;
  final Color onBadge;

  // Dock.
  final Color dock;
  final Color dockActive;
  final Color dockInactive;

  // Segmented pill on a card.
  final Color segmentTrack;
  final Color segmentActive;
  final Color onSegmentActive;

  // Soft ground disc under a clay category tile.
  final Color tileGround;

  // ---- Shape (v6: rounder than v5, borderless) ----
  static const double radiusCard = 32;
  static const double radiusTile = 28;
  static const double radiusHero = 36;
  static const double radiusCapsule = 999;
  static const double cardPadding = 24;
  static const double dockHeight = 64;
  static const double quickAddSize = 64;

  // ---- Alignment law (v7, owner: «اندازه همه دکمه‌ها و المان‌ها
  // هم از نظر سایز و هم از نظر جایگاه تراز و الاین باشه» +
  // breathing space: elements must never crowd; the eye must
  // separate every element at a glance) ----
  // One height per role, everywhere, no exceptions by page:
  /// Primary CTA (BlackPillButton, GardenButton primary).
  static const double ctaHeight = 56;

  /// Secondary / ghost / danger button, icon-button touch box,
  /// segmented segment, chip touch box.
  static const double secondaryHeight = 48;

  /// Chip visual height (touch box stays [secondaryHeight]).
  static const double chipHeight = 40;

  /// Icon-button visual disc (touch box stays 48).
  static const double iconButtonVisual = 40;

  /// Short buttons/fields/chips: radius 20 (card family), never
  /// a full stadium — an 88x56 stadium reads as a fat oval/egg
  /// (owner phone shot). Full pill is only for wide CTAs
  /// (width >= 3x height), the dock capsule and circles.
  static const double radiusButton = 20;

  /// Segmented control: 48 segment + 4 inset on ALL sides.
  static const double segmentHeight = 48;
  static const double segmentInset = 4;
  static const double radiusSegment = 24;
  static const double radiusSegmentTrack = 28;

  /// Quick-add submit: same 56 height as its field, radius 20.
  static const double quickAddSubmitWidth = 96;

  /// Radius for a button of [width]x[height]: pill only when
  /// wide enough to read as a pill, else the button radius.
  static double buttonRadius(double width, double height) =>
      width >= height * 3 ? radiusCapsule : radiusButton;

  // Breathing-space scale (4pt grid): related items 8-12,
  // groups 16-20, cards 16 apart, sections 32, header-to-content
  // 16. Adjacent tappables keep >= 8dp of real separation and
  // >= 48dp targets. Surfaces separate by soft fill contrast,
  // never hairlines (owner hard rule).
  static const double gapRelated = 8;
  static const double gapGroup = 16;
  static const double gapSection = 32;

  /// Borderless soft shadow for the white / charcoal card and the
  /// floating dock. One wide warm wash, no hard contact line —
  /// the reference cards float on light, they do not sit in a box.
  /// Dock capsule edge: invisible in light (white on stone
  /// separates by shadow), a clear cream hairline in dark so
  /// the charcoal pill reads against the charcoal page.
  // Owner hard rule: no hairline above/around the dock either.
  Color get dockBorder => Colors.transparent;

  /// Dock shadow: deeper and wider in dark, where the soft
  /// card shadow vanished into the background.
  List<BoxShadow> get dockShadow => isDark
      ? [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.65),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.45),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ]
      : softShadow;

  List<BoxShadow> get softShadow => [
    BoxShadow(
      color: const Color(0xFF1A1A18).withValues(alpha: isDark ? 0.40 : 0.06),
      blurRadius: 24,
      offset: const Offset(0, 8),
    ),
    BoxShadow(
      color: const Color(0xFF1A1A18).withValues(alpha: isDark ? 0.25 : 0.03),
      blurRadius: 6,
      offset: const Offset(0, 2),
    ),
  ];

  /// Base mesh gradient (peach dawn -> sage -> teal). The painter
  /// in garden_v6_components.dart adds the radial glows on top.
  LinearGradient get meshGradient => LinearGradient(
    begin: const Alignment(0.7, -1),
    end: const Alignment(-0.5, 1),
    colors: isDark
        ? [meshBase, meshBase, meshBase, meshBase]
        : [meshPeachDeep, meshClay, meshSageDeep, meshTeal],
    stops: const [0, 0.38, 0.7, 1],
  );

  LinearGradient get progressGradient =>
      LinearGradient(colors: [progressStart, progressEnd]);

  // ---- Type ----
  // Giant number: one per hero/card, tabular so it never jitters,
  // tight leading. Quiet label: small, medium weight, muted —
  // hierarchy by size and colour only, never letter-spacing
  // (connected Persian script).

  TextStyle giantNumberStyle(GardenTokens tokens, {Color? color}) => TextStyle(
    fontFamily: tokens.bodyFontFamily,
    fontFamilyFallback: tokens.bodyFontFamilyFallback,
    fontSize: 56,
    fontWeight: FontWeight.w700,
    height: 1.15,
    color: color ?? onMesh,
    fontFeatures: GardenType.tabular,
  );

  TextStyle bigValueStyle(GardenTokens tokens, {Color? color}) => TextStyle(
    fontFamily: tokens.bodyFontFamily,
    fontFamilyFallback: tokens.bodyFontFamilyFallback,
    fontSize: 32,
    fontWeight: FontWeight.w700,
    height: 1.25,
    color: color ?? onCard,
    fontFeatures: GardenType.tabular,
  );

  TextStyle quietLabelStyle(GardenTokens tokens, {Color? color}) => TextStyle(
    fontFamily: tokens.bodyFontFamily,
    fontFamilyFallback: tokens.bodyFontFamilyFallback,
    fontSize: 13.5,
    fontWeight: FontWeight.w500,
    height: 1.6,
    color: color ?? quietText,
  );

  /// Button label: tight leading + even distribution so the
  /// Persian glyphs sit optically centred in the pill (height
  /// 1.5 pushed the label visibly low — v6 phone shot).
  TextStyle ctaLabelStyle(GardenTokens tokens) => TextStyle(
    fontFamily: tokens.bodyFontFamily,
    fontFamilyFallback: tokens.bodyFontFamilyFallback,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 1.25,
    leadingDistribution: TextLeadingDistribution.even,
    color: onCta,
  );
}

extension GardenV6Context on BuildContext {
  /// v6 «Iconly style» tokens for the ambient theme.
  GardenV6Tokens get gardenV6 => GardenV6Tokens.of(this);
}
