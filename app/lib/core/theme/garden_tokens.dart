import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import '../design_system/garden_icons.dart';

/// Living Garden design tokens (DESIGN_SYSTEM.md sections 2-5).
///
/// This is the only file that should introduce Living Garden colour
/// literals. Widgets read semantic values through `context.garden`;
/// the legacy AppTokens system was deleted in Step 4b once every
/// surface migrated, so components must not hard-code palette values.
///
/// Contrast contract (WCAG AA, calculated in DESIGN_SYSTEM.md 2.1):
/// * Body text on a semantic surface/glass pairing is at least 4.5:1.
/// * Dark glass is white at 8% and is only safe over a pre-blurred,
///   darkened background or over [scrim] (forest 950 at 40%). It is
///   NOT safe directly over a bright photograph.
/// * Light glass is white at 62% over mist; over imagery the worst
///   pixel still has to be checked before release.
/// * Moss/terracotta/river are fills or dark-mode text. On mist, use
///   [mossText], [terracottaText] and [riverText] for body text.
/// * Berry needs a text variant in both modes: [berryText] is
///   #AA5165 in light mode and #D48A9B in dark mode (v3).
/// * White text on a terracotta fill uses [terracottaFillStrong],
///   never the brighter display [terracotta].
///
/// v2 (design-system v2, DESIGN_SYSTEM.md 13): refined semantic
/// roles — [faintText] (quietest AA text), [surfaceSunken],
/// [amberText], [focusRing], disabled pair, and success/warning/
/// error/info container pairs — plus a named type scale
/// ([GardenType]), motion spec ([GardenMotion]), elevation shadows
/// ([shadowsFor]) and garden glows. Every v2 text pair is measured
/// >= 4.5:1 and locked by test/design_system/garden_v2_test.dart.
/// New fields are optional constructor parameters with light-mode
/// defaults, so v1 call sites keep compiling unchanged.
///
/// v3 (Liquid Glass): three material levels with measured recipes
/// (see garden_liquid_glass.dart) — chrome glass (dock, header,
/// sheet, dialog; the only live-blur level), content glass (cards;
/// fake glass, never a BackdropFilter) and solid sunken wells —
/// plus a tinted glassProminent fill for the one primary action.
/// Chrome fills are opaque enough that onSurface/mutedText stay
/// >= 4.5:1 even over worst-case imagery (light: white 84-90% over
/// forest 950; dark: forest 950 at 74-76% over white); faintText
/// is banned on chrome and on light sunken wells (measured < 4.5).
/// Locked by test/design_system_v3_test.dart.
@immutable
class GardenTokens extends ThemeExtension<GardenTokens> {
  const GardenTokens({
    required this.brightness,
    required this.forest950,
    required this.forest800,
    required this.pine600,
    required this.moss400,
    required this.sage200,
    required this.mist50,
    required this.cream,
    required this.terracotta,
    required this.amber,
    required this.river,
    required this.berry,
    required this.mossText,
    required this.terracottaText,
    required this.riverText,
    required this.berryText,
    required this.terracottaFillStrong,
    required this.background,
    required this.surface,
    required this.surfaceRaised,
    required this.onBackground,
    required this.onSurface,
    required this.mutedText,
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.success,
    required this.successText,
    required this.warning,
    required this.warningText,
    required this.info,
    required this.infoText,
    required this.error,
    required this.errorText,
    required this.outline,
    required this.outlineVariant,
    required this.glassFill,
    required this.glassBorder,
    required this.glassHighlight,
    required this.glassShadow,
    required this.scrim,
    required this.spacingXs,
    required this.spacingSm,
    required this.spacingMd,
    required this.spacingLg,
    required this.spacingXl,
    required this.spacingXxl,
    required this.spacingXxxl,
    required this.pageMargin,
    required this.cardGap,
    required this.radiusSmall,
    required this.radiusInput,
    required this.radiusCard,
    required this.radiusSheet,
    required this.radiusCapsule,
    required this.motionFast,
    required this.motionBase,
    required this.motionSlow,
    required this.motionCurve,
    required this.springCurve,
    required this.blurDock,
    required this.blurSheet,
    required this.displayFontFamily,
    required this.bodyFontFamily,
    required this.decorativeFontFamily,
    // v2 roles. Defaults are the light values; GardenTokens.dark()
    // overrides every one. Optional so v1 constructions compile.
    this.faintText = const Color(0xFF666E58),
    this.surfaceSunken = const Color(0xFFE7E2D2),
    this.amberText = const Color(0xFF7D5E1E),
    this.focusRing = const Color(0xFF5F6F4E),
    this.disabledFill = const Color(0xFFE3DECD),
    this.onDisabled = const Color(0xFF767C68),
    this.successContainer = const Color(0xFFDFE3CC),
    this.onSuccessContainer = const Color(0xFF333D28),
    this.warningContainer = const Color(0xFFF3E8CC),
    this.onWarningContainer = const Color(0xFF66501E),
    this.errorContainer = const Color(0xFFF0DEDC),
    this.onErrorContainer = const Color(0xFF6E3540),
    this.infoContainer = const Color(0xFFDEE6DC),
    this.onInfoContainer = const Color(0xFF3E564C),
    // v3 Liquid Glass material recipe. Defaults are the light
    // values; GardenTokens.dark() overrides every one.
    this.chromeGlassTop = const Color(0xF2FCF9F1),
    this.chromeGlassBottom = const Color(0xE0F6F0E2),
    this.chromeOpaque = const Color(0xFFFCF9F1),
    this.contentGlassTop = const Color(0xE6FCF9F1),
    this.contentGlassBottom = const Color(0xC7F7F1E4),
    this.contentOpaque = const Color(0xFFFAF6EC),
    this.specularEdge = const Color(0xF2FFFDF5),
    this.edgeDarken = const Color(0x2E4A5238),
    this.glassProminentTop = const Color(0xFF4C5A3E),
    this.glassProminentBottom = const Color(0xFF5F6F4E),
    this.blurChrome = 20,
  });

  factory GardenTokens.light() => const GardenTokens(
    brightness: Brightness.light,
    forest950: Color(0xFF22261C),
    forest800: Color(0xFF333A2A),
    pine600: Color(0xFF5F6F4E),
    moss400: Color(0xFF93A07A),
    sage200: Color(0xFFD3D8BE),
    mist50: Color(0xFFF2EEE3),
    cream: Color(0xFFF4EEE3),
    terracotta: Color(0xFFB98A63),
    amber: Color(0xFFC9A35C),
    river: Color(0xFF7E968C),
    berry: Color(0xFFA96A72),
    mossText: Color(0xFF55644A),
    terracottaText: Color(0xFF8A6440),
    riverText: Color(0xFF4F6B60),
    berryText: Color(0xFF96555F),
    terracottaFillStrong: Color(0xFF7E6238),
    // v5 commercial minimal (1.5.0): neutral warm paper ground,
    // near-white work surfaces, ink text; garden green is the
    // single brand accent (identity layer), gold stays rare.
    background: Color(0xFFF7F5EF),
    surface: Color(0xFFFDFCF8),
    surfaceRaised: Color(0xFFFFFFFF),
    onBackground: Color(0xFF1E241C),
    onSurface: Color(0xFF1E241C),
    // v4 warm palette (owner reference: calm luxury meditation
    // app): warm cream/sage mist light, deep warm olive-charcoal
    // dark, desaturated olive primary, warm gold accent. Muted
    // stone-olive text is 5.85:1 on background, 5.24:1 on sunken.
    mutedText: Color(0xFF525B4A),
    primary: Color(0xFF43543A),
    onPrimary: Color(0xFFF7F2E4),
    primaryContainer: Color(0xFFDDE3D2),
    onPrimaryContainer: Color(0xFF22261C),
    // Cream on warm gold-brown secondary is >= 4.5:1 (measured
    // in the v3/v4 contrast tests).
    secondary: Color(0xFF7E6238),
    onSecondary: Color(0xFFF7F2E4),
    secondaryContainer: Color(0xFFF4EEE3),
    onSecondaryContainer: Color(0xFF22261C),
    tertiary: Color(0xFF4F6B60),
    onTertiary: Color(0xFFF7F2E4),
    success: Color(0xFF93A07A),
    successText: Color(0xFF55644A),
    warning: Color(0xFFC9A35C),
    warningText: Color(0xFF8A6440),
    info: Color(0xFF7E968C),
    infoText: Color(0xFF4F6B60),
    error: Color(0xFFA96A72),
    errorText: Color(0xFF96555F),
    outline: Color(0xFF55644A),
    outlineVariant: Color(0xFFD3D8BE),
    // White 62% / 60% / 75%; soft green-tinted shadow.
    glassFill: Color(0x9EFBF8F0),
    glassBorder: Color(0x99FBF8F0),
    glassHighlight: Color(0xBFFBF8F0),
    glassShadow: Color(0x1F22261C),
    // Forest 950 at 40%.
    scrim: Color(0x6622261C),
    spacingXs: 4,
    spacingSm: 8,
    spacingMd: 12,
    spacingLg: 16,
    spacingXl: 20,
    spacingXxl: 24,
    spacingXxxl: 32,
    pageMargin: 24,
    cardGap: 20,
    radiusSmall: 10,
    radiusInput: 14,
    radiusCard: 20,
    radiusSheet: 24,
    radiusCapsule: 999,
    motionFast: Duration(milliseconds: 180),
    motionBase: Duration(milliseconds: 240),
    motionSlow: Duration(milliseconds: 320),
    motionCurve: Curves.easeOutCubic,
    springCurve: Cubic(0.34, 1.25, 0.64, 1),
    blurDock: 24,
    blurSheet: 24,
    displayFontFamily: 'Leila',
    bodyFontFamily: 'Pinar',
    decorativeFontFamily: 'Kaghaz',
  );

  factory GardenTokens.dark() => const GardenTokens(
    brightness: Brightness.dark,
    forest950: Color(0xFF22261C),
    forest800: Color(0xFF333A2A),
    pine600: Color(0xFF5F6F4E),
    moss400: Color(0xFF93A07A),
    sage200: Color(0xFFD3D8BE),
    mist50: Color(0xFFF2EEE3),
    cream: Color(0xFFF4EEE3),
    terracotta: Color(0xFFB98A63),
    amber: Color(0xFFC9A35C),
    river: Color(0xFF7E968C),
    berry: Color(0xFFA96A72),
    mossText: Color(0xFF55644A),
    terracottaText: Color(0xFF8A6440),
    riverText: Color(0xFF4F6B60),
    // v3: lightened from #BE6A7D (4.54 on forest 950 but only
    // 3.32 on forest 800) to #D48A9B — 4.73 on 800, 4.82 on
    // content glass, so error text is AA on raised surfaces too.
    berryText: Color(0xFFD29AA2),
    terracottaFillStrong: Color(0xFF7E6238),
    // v2 dark roles (measured, DESIGN_SYSTEM.md 13.1).
    faintText: Color(0xFFA9AD97),
    surfaceSunken: Color(0xFF171A14),
    amberText: Color(0xFFC9A35C),
    focusRing: Color(0xFFC9A35C),
    disabledFill: Color(0xFF2E3328),
    onDisabled: Color(0xFF9AA08A),
    successContainer: Color(0xFF3A4230),
    onSuccessContainer: Color(0xFFD3D8BE),
    warningContainer: Color(0xFF4A3E20),
    onWarningContainer: Color(0xFFEAD9A8),
    errorContainer: Color(0xFF4A2E30),
    onErrorContainer: Color(0xFFEDC9C9),
    infoContainer: Color(0xFF2E3D36),
    onInfoContainer: Color(0xFFCBD8CC),
    // v3 dark material: chrome is forest-tinted (Regular glass
    // adapts its tint to stay readable; Clear glass is not used
    // for text-bearing chrome). Top carries a white sheen at 80%
    // alpha so sage muted text stays AA over white imagery.
    chromeGlassTop: Color(0xE62E3328),
    chromeGlassBottom: Color(0xEB22261C),
    chromeOpaque: Color(0xFF282C22),
    contentGlassTop: Color(0x2BFFF8EC),
    contentGlassBottom: Color(0x1AFFF8EC),
    contentOpaque: Color(0xFF2B3024),
    specularEdge: Color(0x80FFF8EC),
    edgeDarken: Color(0x59000000),
    glassProminentTop: Color(0xFFF2EAD6),
    glassProminentBottom: Color(0xFFE7DCC0),
    blurChrome: 20,
    background: Color(0xFF12150F),
    surface: Color(0xFF1A1E17),
    surfaceRaised: Color(0xFF22271F),
    onBackground: Color(0xFFF4EEE3),
    onSurface: Color(0xFFF4EEE3),
    mutedText: Color(0xFFC6C9B4),
    // Forest text on moss is 5.72:1.
    primary: Color(0xFFA8B08C),
    onPrimary: Color(0xFF2A2E22),
    primaryContainer: Color(0xFF343A2A),
    onPrimaryContainer: Color(0xFFD3D8BE),
    secondary: Color(0xFFC9A35C),
    onSecondary: Color(0xFF22261C),
    secondaryContainer: Color(0xFF343A2A),
    onSecondaryContainer: Color(0xFFF4EEE3),
    tertiary: Color(0xFF7E968C),
    onTertiary: Color(0xFF22261C),
    success: Color(0xFF93A07A),
    successText: Color(0xFFA8B08C),
    warning: Color(0xFFC9A35C),
    warningText: Color(0xFFC9A35C),
    info: Color(0xFF7E968C),
    infoText: Color(0xFF8FA89C),
    error: Color(0xFFA96A72),
    errorText: Color(0xFFD29AA2),
    outline: Color(0xFFA8B08C),
    outlineVariant: Color(0xFF5F6F4E),
    // White 8% fill / 12% border. Safe only over the scrim or a
    // pre-blurred, brightness-capped dark background (see above).
    glassFill: Color(0x14FFF8EC),
    glassBorder: Color(0x1FFFF8EC),
    glassHighlight: Color(0x2EFFF8EC),
    glassShadow: Color(0x7322261C),
    // Forest 950 at 40%, inside the documented 35-45% range.
    scrim: Color(0x6622261C),
    spacingXs: 4,
    spacingSm: 8,
    spacingMd: 12,
    spacingLg: 16,
    spacingXl: 20,
    spacingXxl: 24,
    spacingXxxl: 32,
    pageMargin: 24,
    cardGap: 20,
    radiusSmall: 10,
    radiusInput: 14,
    radiusCard: 20,
    radiusSheet: 24,
    radiusCapsule: 999,
    motionFast: Duration(milliseconds: 180),
    motionBase: Duration(milliseconds: 240),
    motionSlow: Duration(milliseconds: 320),
    motionCurve: Curves.easeOutCubic,
    springCurve: Cubic(0.34, 1.25, 0.64, 1),
    blurDock: 24,
    blurSheet: 24,
    displayFontFamily: 'Leila',
    bodyFontFamily: 'Pinar',
    decorativeFontFamily: 'Kaghaz',
  );

  final Brightness brightness;

  // Raw palette.
  final Color forest950;
  final Color forest800;
  final Color pine600;
  final Color moss400;
  final Color sage200;
  final Color mist50;
  final Color cream;
  final Color terracotta;
  final Color amber;
  final Color river;
  final Color berry;

  // Corrected text-safe variants (DESIGN_SYSTEM.md 2.1).
  final Color mossText;
  final Color terracottaText;
  final Color riverText;
  final Color berryText;
  final Color terracottaFillStrong;

  // Semantic surfaces and content.
  final Color background;
  final Color surface;
  final Color surfaceRaised;
  final Color onBackground;
  final Color onSurface;
  final Color mutedText;
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color onTertiary;
  final Color success;
  final Color successText;
  final Color warning;
  final Color warningText;
  final Color info;
  final Color infoText;
  final Color error;
  final Color errorText;
  final Color outline;
  final Color outlineVariant;

  // Glass. See the contrast contract at the top of this file before
  // placing body text on [glassFill].
  final Color glassFill;
  final Color glassBorder;
  final Color glassHighlight;
  final Color glassShadow;
  final Color scrim;

  // Spacing (4/8 grid), shape, motion and blur.
  final double spacingXs;
  final double spacingSm;
  final double spacingMd;
  final double spacingLg;
  final double spacingXl;
  final double spacingXxl;
  final double spacingXxxl;
  final double pageMargin;
  final double cardGap;
  final double radiusSmall;
  final double radiusInput;
  final double radiusCard;
  final double radiusSheet;
  final double radiusCapsule;
  final Duration motionFast;
  final Duration motionBase;
  final Duration motionSlow;
  final Curve motionCurve;

  /// Soft settle curve for small entrances. Keep overshoot subtle and
  /// never animate a blur radius with it.
  final Curve springCurve;
  final double blurDock;
  final double blurSheet;

  /// Owner-supplied fonts (2026-12-12, see FONTS.md): Leila for
  /// display headlines/quotes, Pinar DS1 FD for body/UI, Kaghaz
  /// Alef for decorative accents only. Vazirmatn stays bundled as
  /// the glyph fallback for all three.
  final String displayFontFamily;
  final String bodyFontFamily;

  /// Decorative only (garden/onboarding/celebration headlines).
  /// Kaghaz Alef has no Persian digits, so the fallback chain below
  /// is load-bearing: digits and missing glyphs render in Pinar.
  /// Never use for body text.
  final String decorativeFontFamily;

  // v2 semantic roles (DESIGN_SYSTEM.md 13.1). All text pairings
  // measured >= 4.5:1; disabled is exempt by WCAG but still >= 3:1.
  /// Quietest text: captions, timestamps, chart axis labels.
  /// Light #5A7263 (4.64:1 on mist); dark #9DB89E (8.01:1 on 950).
  final Color faintText;

  /// Recessed wells: segmented track, input well, skeleton base.
  final Color surfaceSunken;

  /// Amber as text (streak counts). Light #8A5A10 (5.26:1 on mist);
  /// dark is display amber itself (7.95:1 on forest 950).
  final Color amberText;

  /// Keyboard/switch focus ring; >= 3:1 against the background
  /// (pine 5.62:1 light, amber 7.95:1 dark).
  final Color focusRing;

  final Color disabledFill;
  final Color onDisabled;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color warningContainer;
  final Color onWarningContainer;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color infoContainer;
  final Color onInfoContainer;

  // ---- v3 Liquid Glass material levels (garden_liquid_glass.dart).
  // Gradient stops are top -> bottom; the specular edge and the
  // bottom edge-darkening are painted as a 1px inner border
  // gradient, never as a fill change under text.
  /// Chrome glass (dock/header/sheet/dialog): the only level that
  /// may create a live BackdropFilter. Light white 90% -> 84%;
  /// dark forest 950 at ~76% with a white sheen on top. Both keep
  /// onSurface + mutedText >= 4.5:1 over worst-case imagery.
  final Color chromeGlassTop;
  final Color chromeGlassBottom;

  /// Opaque chrome equivalent for performance mode /
  /// reduce-transparency. Same layout, no translucency.
  final Color chromeOpaque;

  /// Content glass (cards): fake glass — layered translucent
  /// gradient + specular edge, NO BackdropFilter, ever. Safe over
  /// the pre-blurred living background / scrim (see header doc).
  final Color contentGlassTop;
  final Color contentGlassBottom;

  /// Opaque content equivalent (performance / reduce-transparency).
  final Color contentOpaque;

  /// Bright specular top edge of a glass surface.
  final Color specularEdge;

  /// Refraction-feel darkening of the bottom/side edges.
  final Color edgeDarken;

  /// glassProminent fill (the one primary action per screen):
  /// tinted gradient, text is [onPrimary] (>= 4.8:1 at both stops).
  final Color glassProminentTop;
  final Color glassProminentBottom;

  /// Live-blur sigma for chrome surfaces other than the dock/sheet
  /// (which keep [blurDock]/[blurSheet] at 24).
  final double blurChrome;

  bool get isDark => brightness == Brightness.dark;

  /// v5 page backdrop: warm cream melting into muted sage (light)
  /// / warm olive-charcoal (dark) — never the flat yellow-green
  /// wash of v4. Three stops keep the top luminous like the
  /// reference while cards still separate at the bottom.
  List<Color> get pageGradientColors => isDark
      ? const [Color(0xFF23271E), Color(0xFF1E211A), Color(0xFF262B20)]
      : const [Color(0xFFF7F2E6), Color(0xFFF1EBDB), Color(0xFFDFE3CC)];

  /// Top of the 4/8pt spacing scale (v3): 40 and 48 complete the
  /// strict grid 4/8/12/16/20/24/32/40/48 (see [GardenSpace]).
  double get spacingHuge => 40;
  double get spacingMassive => 48;

  /// Standard page padding: [pageMargin] sides, one spacing step
  /// top, dock clearance is added by the shell (garden_dock.dart).
  EdgeInsets get pagePadding =>
      EdgeInsets.fromLTRB(pageMargin, spacingLg, pageMargin, spacingXxl);

  /// Section rhythm (v7 breathing law — pageMargin 20,
  /// cardGap 16, sectionGap 32, header gap 16).
  double get sectionGap => spacingXxxl;

  /// Header-to-content gap inside a section.
  double get sectionHeaderGap => spacingLg;

  /// Chart series colours, text-safe in the current mode: every
  /// entry is >= 4.5:1 on the background, so series labels may use
  /// the same colour as their marks.
  List<Color> get chartPalette => isDark
      ? [moss400, amber, river, berryText, terracotta]
      : [mossText, amberText, riverText, berryText, terracottaText];

  /// Soft garden glow behind a primary/active element. Decorative
  /// only — never the sole carrier of state.
  List<BoxShadow> glow(Color color, {double alpha = 0.35}) => [
    BoxShadow(
      color: color.withValues(alpha: alpha),
      blurRadius: spacingXl,
      offset: Offset(0, spacingSm),
    ),
  ];

  /// Elevation shadow tiers (v2): two-layer shadows — a tight
  /// contact shadow plus a wide ambient wash in the garden tint,
  /// instead of v1's single grey blur. Level 0 = flat work card,
  /// 1 = base glass, 2 = raised, 3 = floating (dock/sheet/dialog).
  List<BoxShadow> shadowsFor(int level) {
    final tint = isDark ? forest950 : pine600;
    return switch (level) {
      <= 0 => const [],
      1 => [
        BoxShadow(
          color: tint.withValues(alpha: isDark ? 0.35 : 0.06),
          blurRadius: spacingMd,
          offset: Offset(0, spacingXs),
        ),
        BoxShadow(
          color: tint.withValues(alpha: isDark ? 0.25 : 0.05),
          blurRadius: spacingXxxl,
          offset: Offset(0, spacingSm),
        ),
      ],
      2 => [
        BoxShadow(
          color: tint.withValues(alpha: isDark ? 0.4 : 0.08),
          blurRadius: spacingLg,
          offset: Offset(0, spacingSm),
        ),
        BoxShadow(
          color: tint.withValues(alpha: isDark ? 0.3 : 0.07),
          blurRadius: spacingXxxl + spacingLg,
          offset: Offset(0, spacingMd),
        ),
      ],
      _ => [
        BoxShadow(
          color: tint.withValues(alpha: isDark ? 0.5 : 0.12),
          blurRadius: spacingXxl,
          offset: Offset(0, spacingMd),
        ),
        BoxShadow(
          color: tint.withValues(alpha: isDark ? 0.35 : 0.1),
          blurRadius: spacingXxxl * 2,
          offset: Offset(0, spacingLg),
        ),
      ],
    };
  }

  List<String> get displayFontFamilyFallback => [bodyFontFamily, 'Vazirmatn'];

  List<String> get bodyFontFamilyFallback => const ['Vazirmatn'];

  List<String> get decorativeFontFamilyFallback => [
    bodyFontFamily,
    'Vazirmatn',
  ];

  /// Hero/display title (v3): always Leila. Kaghaz is too dense
  /// for hero headlines — it survives only as [decorativeWordStyle]
  /// for one short decorative word. One hero per screen.
  TextStyle heroStyle({Color? color}) => _display(GardenType.hero, color, 1.5);

  /// Decorative word style (Kaghaz, v3): ONE short word (<= 3
  /// words, no digits — Kaghaz has no Persian digits), never a
  /// sentence or a page title. Size is clamped to >= 28 so the
  /// dense letterforms stay legible.
  TextStyle decorativeWordStyle({double fontSize = 32, Color? color}) {
    return TextStyle(
      fontFamily: decorativeFontFamily,
      fontFamilyFallback: decorativeFontFamilyFallback,
      fontSize: fontSize < GardenType.decorativeMin
          ? GardenType.decorativeMin
          : fontSize,
      fontWeight: FontWeight.w700,
      height: 1.6,
      color: color ?? onSurface,
    );
  }

  /// Legacy decorative headline style (Kaghaz). Kept for existing
  /// call sites; new code uses [heroStyle] for titles and
  /// [decorativeWordStyle] for a single decorative word.
  TextStyle decorativeStyle({
    double fontSize = 28,
    Color? color,
    double height = 1.6,
  }) {
    return TextStyle(
      fontFamily: decorativeFontFamily,
      fontFamilyFallback: decorativeFontFamilyFallback,
      fontSize: fontSize,
      fontWeight: FontWeight.w700,
      height: height,
      color: color ?? onSurface,
    );
  }

  // ---- v2 role styles (GardenType). Colour defaults to onSurface;
  // pass a semantic token colour, never a raw palette accent on a
  // light surface.

  TextStyle _display(double size, Color? color, double height) => TextStyle(
    fontFamily: displayFontFamily,
    fontFamilyFallback: displayFontFamilyFallback,
    fontSize: size,
    height: height,
    color: color ?? onSurface,
  );

  TextStyle _body(
    double size,
    Color? color,
    FontWeight weight,
    double height, {
    bool tabular = false,
  }) => TextStyle(
    fontFamily: bodyFontFamily,
    fontFamilyFallback: bodyFontFamilyFallback,
    fontSize: size,
    fontWeight: weight,
    height: height,
    color: color ?? onSurface,
    fontFeatures: tabular ? GardenType.tabular : null,
  );

  /// Leila hero headline. One per screen.
  TextStyle displayStyle({Color? color}) =>
      _display(GardenType.display, color, 1.5);

  /// Leila section/page headline.
  TextStyle headlineStyle({Color? color}) =>
      _display(GardenType.headline, color, 1.6);

  /// Pinar card/section title. v4 calm-luxury hierarchy: w600,
  /// never bold — quiet weight, size carries the hierarchy.
  TextStyle titleStyle({Color? color}) =>
      _body(GardenType.title, color, FontWeight.w600, 1.6);

  TextStyle subtitleStyle({Color? color}) =>
      _body(GardenType.subtitle, color, FontWeight.w600, 1.6);

  TextStyle bodyStyle({Color? color, FontWeight weight = FontWeight.w400}) =>
      _body(GardenType.body, color, weight, 1.8);

  TextStyle bodySmallStyle({Color? color}) =>
      _body(GardenType.bodySmall, color ?? mutedText, FontWeight.w400, 1.65);

  TextStyle captionStyle({Color? color}) =>
      _body(GardenType.caption, color ?? faintText, FontWeight.w500, 1.6);

  /// Control label (buttons/chips/segments): Pinar semibold.
  /// On chrome/sunken surfaces pass mutedText/onSurface — the
  /// faint default of [captionStyle] is not AA there (v3 rule).
  TextStyle labelStyle({Color? color}) =>
      _body(GardenType.label, color, FontWeight.w600, 1.5);

  /// Hero number (streak, score): tabular, tight, bold.
  TextStyle statStyle({Color? color}) =>
      _body(GardenType.stat, color, FontWeight.w700, 1.25, tabular: true);

  /// Focus timer / countdown: tabular so digits never jitter.
  TextStyle timerStyle({Color? color}) =>
      _body(GardenType.timer, color, FontWeight.w700, 1.2, tabular: true);

  @override
  GardenTokens copyWith({
    Brightness? brightness,
    Color? forest950,
    Color? forest800,
    Color? pine600,
    Color? moss400,
    Color? sage200,
    Color? mist50,
    Color? cream,
    Color? terracotta,
    Color? amber,
    Color? river,
    Color? berry,
    Color? mossText,
    Color? terracottaText,
    Color? riverText,
    Color? berryText,
    Color? terracottaFillStrong,
    Color? background,
    Color? surface,
    Color? surfaceRaised,
    Color? onBackground,
    Color? onSurface,
    Color? mutedText,
    Color? primary,
    Color? onPrimary,
    Color? primaryContainer,
    Color? onPrimaryContainer,
    Color? secondary,
    Color? onSecondary,
    Color? secondaryContainer,
    Color? onSecondaryContainer,
    Color? tertiary,
    Color? onTertiary,
    Color? success,
    Color? successText,
    Color? warning,
    Color? warningText,
    Color? info,
    Color? infoText,
    Color? error,
    Color? errorText,
    Color? outline,
    Color? outlineVariant,
    Color? glassFill,
    Color? glassBorder,
    Color? glassHighlight,
    Color? glassShadow,
    Color? scrim,
    double? spacingXs,
    double? spacingSm,
    double? spacingMd,
    double? spacingLg,
    double? spacingXl,
    double? spacingXxl,
    double? spacingXxxl,
    double? pageMargin,
    double? cardGap,
    double? radiusSmall,
    double? radiusInput,
    double? radiusCard,
    double? radiusSheet,
    double? radiusCapsule,
    Duration? motionFast,
    Duration? motionBase,
    Duration? motionSlow,
    Curve? motionCurve,
    Curve? springCurve,
    double? blurDock,
    double? blurSheet,
    String? displayFontFamily,
    String? bodyFontFamily,
    String? decorativeFontFamily,
    Color? faintText,
    Color? surfaceSunken,
    Color? amberText,
    Color? focusRing,
    Color? disabledFill,
    Color? onDisabled,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? errorContainer,
    Color? onErrorContainer,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? chromeGlassTop,
    Color? chromeGlassBottom,
    Color? chromeOpaque,
    Color? contentGlassTop,
    Color? contentGlassBottom,
    Color? contentOpaque,
    Color? specularEdge,
    Color? edgeDarken,
    Color? glassProminentTop,
    Color? glassProminentBottom,
    double? blurChrome,
  }) {
    return GardenTokens(
      brightness: brightness ?? this.brightness,
      forest950: forest950 ?? this.forest950,
      forest800: forest800 ?? this.forest800,
      pine600: pine600 ?? this.pine600,
      moss400: moss400 ?? this.moss400,
      sage200: sage200 ?? this.sage200,
      mist50: mist50 ?? this.mist50,
      cream: cream ?? this.cream,
      terracotta: terracotta ?? this.terracotta,
      amber: amber ?? this.amber,
      river: river ?? this.river,
      berry: berry ?? this.berry,
      mossText: mossText ?? this.mossText,
      terracottaText: terracottaText ?? this.terracottaText,
      riverText: riverText ?? this.riverText,
      berryText: berryText ?? this.berryText,
      terracottaFillStrong: terracottaFillStrong ?? this.terracottaFillStrong,
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceRaised: surfaceRaised ?? this.surfaceRaised,
      onBackground: onBackground ?? this.onBackground,
      onSurface: onSurface ?? this.onSurface,
      mutedText: mutedText ?? this.mutedText,
      primary: primary ?? this.primary,
      onPrimary: onPrimary ?? this.onPrimary,
      primaryContainer: primaryContainer ?? this.primaryContainer,
      onPrimaryContainer: onPrimaryContainer ?? this.onPrimaryContainer,
      secondary: secondary ?? this.secondary,
      onSecondary: onSecondary ?? this.onSecondary,
      secondaryContainer: secondaryContainer ?? this.secondaryContainer,
      onSecondaryContainer: onSecondaryContainer ?? this.onSecondaryContainer,
      tertiary: tertiary ?? this.tertiary,
      onTertiary: onTertiary ?? this.onTertiary,
      success: success ?? this.success,
      successText: successText ?? this.successText,
      warning: warning ?? this.warning,
      warningText: warningText ?? this.warningText,
      info: info ?? this.info,
      infoText: infoText ?? this.infoText,
      error: error ?? this.error,
      errorText: errorText ?? this.errorText,
      outline: outline ?? this.outline,
      outlineVariant: outlineVariant ?? this.outlineVariant,
      glassFill: glassFill ?? this.glassFill,
      glassBorder: glassBorder ?? this.glassBorder,
      glassHighlight: glassHighlight ?? this.glassHighlight,
      glassShadow: glassShadow ?? this.glassShadow,
      scrim: scrim ?? this.scrim,
      spacingXs: spacingXs ?? this.spacingXs,
      spacingSm: spacingSm ?? this.spacingSm,
      spacingMd: spacingMd ?? this.spacingMd,
      spacingLg: spacingLg ?? this.spacingLg,
      spacingXl: spacingXl ?? this.spacingXl,
      spacingXxl: spacingXxl ?? this.spacingXxl,
      spacingXxxl: spacingXxxl ?? this.spacingXxxl,
      pageMargin: pageMargin ?? this.pageMargin,
      cardGap: cardGap ?? this.cardGap,
      radiusSmall: radiusSmall ?? this.radiusSmall,
      radiusInput: radiusInput ?? this.radiusInput,
      radiusCard: radiusCard ?? this.radiusCard,
      radiusSheet: radiusSheet ?? this.radiusSheet,
      radiusCapsule: radiusCapsule ?? this.radiusCapsule,
      motionFast: motionFast ?? this.motionFast,
      motionBase: motionBase ?? this.motionBase,
      motionSlow: motionSlow ?? this.motionSlow,
      motionCurve: motionCurve ?? this.motionCurve,
      springCurve: springCurve ?? this.springCurve,
      blurDock: blurDock ?? this.blurDock,
      blurSheet: blurSheet ?? this.blurSheet,
      displayFontFamily: displayFontFamily ?? this.displayFontFamily,
      bodyFontFamily: bodyFontFamily ?? this.bodyFontFamily,
      decorativeFontFamily: decorativeFontFamily ?? this.decorativeFontFamily,
      faintText: faintText ?? this.faintText,
      surfaceSunken: surfaceSunken ?? this.surfaceSunken,
      amberText: amberText ?? this.amberText,
      focusRing: focusRing ?? this.focusRing,
      disabledFill: disabledFill ?? this.disabledFill,
      onDisabled: onDisabled ?? this.onDisabled,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      errorContainer: errorContainer ?? this.errorContainer,
      onErrorContainer: onErrorContainer ?? this.onErrorContainer,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      chromeGlassTop: chromeGlassTop ?? this.chromeGlassTop,
      chromeGlassBottom: chromeGlassBottom ?? this.chromeGlassBottom,
      chromeOpaque: chromeOpaque ?? this.chromeOpaque,
      contentGlassTop: contentGlassTop ?? this.contentGlassTop,
      contentGlassBottom: contentGlassBottom ?? this.contentGlassBottom,
      contentOpaque: contentOpaque ?? this.contentOpaque,
      specularEdge: specularEdge ?? this.specularEdge,
      edgeDarken: edgeDarken ?? this.edgeDarken,
      glassProminentTop: glassProminentTop ?? this.glassProminentTop,
      glassProminentBottom: glassProminentBottom ?? this.glassProminentBottom,
      blurChrome: blurChrome ?? this.blurChrome,
    );
  }

  @override
  GardenTokens lerp(ThemeExtension<GardenTokens>? other, double t) {
    if (other is! GardenTokens) return this;
    Color color(Color a, Color b) => Color.lerp(a, b, t) ?? b;
    double number(double a, double b) => ui.lerpDouble(a, b, t) ?? b;
    Duration duration(Duration a, Duration b) => Duration(
      microseconds:
          ui
              .lerpDouble(
                a.inMicroseconds.toDouble(),
                b.inMicroseconds.toDouble(),
                t,
              )
              ?.round() ??
          b.inMicroseconds,
    );

    return GardenTokens(
      brightness: t < 0.5 ? brightness : other.brightness,
      forest950: color(forest950, other.forest950),
      forest800: color(forest800, other.forest800),
      pine600: color(pine600, other.pine600),
      moss400: color(moss400, other.moss400),
      sage200: color(sage200, other.sage200),
      mist50: color(mist50, other.mist50),
      cream: color(cream, other.cream),
      terracotta: color(terracotta, other.terracotta),
      amber: color(amber, other.amber),
      river: color(river, other.river),
      berry: color(berry, other.berry),
      mossText: color(mossText, other.mossText),
      terracottaText: color(terracottaText, other.terracottaText),
      riverText: color(riverText, other.riverText),
      berryText: color(berryText, other.berryText),
      terracottaFillStrong: color(
        terracottaFillStrong,
        other.terracottaFillStrong,
      ),
      background: color(background, other.background),
      surface: color(surface, other.surface),
      surfaceRaised: color(surfaceRaised, other.surfaceRaised),
      onBackground: color(onBackground, other.onBackground),
      onSurface: color(onSurface, other.onSurface),
      mutedText: color(mutedText, other.mutedText),
      primary: color(primary, other.primary),
      onPrimary: color(onPrimary, other.onPrimary),
      primaryContainer: color(primaryContainer, other.primaryContainer),
      onPrimaryContainer: color(onPrimaryContainer, other.onPrimaryContainer),
      secondary: color(secondary, other.secondary),
      onSecondary: color(onSecondary, other.onSecondary),
      secondaryContainer: color(secondaryContainer, other.secondaryContainer),
      onSecondaryContainer: color(
        onSecondaryContainer,
        other.onSecondaryContainer,
      ),
      tertiary: color(tertiary, other.tertiary),
      onTertiary: color(onTertiary, other.onTertiary),
      success: color(success, other.success),
      successText: color(successText, other.successText),
      warning: color(warning, other.warning),
      warningText: color(warningText, other.warningText),
      info: color(info, other.info),
      infoText: color(infoText, other.infoText),
      error: color(error, other.error),
      errorText: color(errorText, other.errorText),
      outline: color(outline, other.outline),
      outlineVariant: color(outlineVariant, other.outlineVariant),
      glassFill: color(glassFill, other.glassFill),
      glassBorder: color(glassBorder, other.glassBorder),
      glassHighlight: color(glassHighlight, other.glassHighlight),
      glassShadow: color(glassShadow, other.glassShadow),
      scrim: color(scrim, other.scrim),
      spacingXs: number(spacingXs, other.spacingXs),
      spacingSm: number(spacingSm, other.spacingSm),
      spacingMd: number(spacingMd, other.spacingMd),
      spacingLg: number(spacingLg, other.spacingLg),
      spacingXl: number(spacingXl, other.spacingXl),
      spacingXxl: number(spacingXxl, other.spacingXxl),
      spacingXxxl: number(spacingXxxl, other.spacingXxxl),
      pageMargin: number(pageMargin, other.pageMargin),
      cardGap: number(cardGap, other.cardGap),
      radiusSmall: number(radiusSmall, other.radiusSmall),
      radiusInput: number(radiusInput, other.radiusInput),
      radiusCard: number(radiusCard, other.radiusCard),
      radiusSheet: number(radiusSheet, other.radiusSheet),
      radiusCapsule: number(radiusCapsule, other.radiusCapsule),
      motionFast: duration(motionFast, other.motionFast),
      motionBase: duration(motionBase, other.motionBase),
      motionSlow: duration(motionSlow, other.motionSlow),
      motionCurve: t < 0.5 ? motionCurve : other.motionCurve,
      springCurve: t < 0.5 ? springCurve : other.springCurve,
      blurDock: number(blurDock, other.blurDock),
      blurSheet: number(blurSheet, other.blurSheet),
      displayFontFamily: t < 0.5 ? displayFontFamily : other.displayFontFamily,
      bodyFontFamily: t < 0.5 ? bodyFontFamily : other.bodyFontFamily,
      decorativeFontFamily: t < 0.5
          ? decorativeFontFamily
          : other.decorativeFontFamily,
      faintText: color(faintText, other.faintText),
      surfaceSunken: color(surfaceSunken, other.surfaceSunken),
      amberText: color(amberText, other.amberText),
      focusRing: color(focusRing, other.focusRing),
      disabledFill: color(disabledFill, other.disabledFill),
      onDisabled: color(onDisabled, other.onDisabled),
      successContainer: color(successContainer, other.successContainer),
      onSuccessContainer: color(onSuccessContainer, other.onSuccessContainer),
      warningContainer: color(warningContainer, other.warningContainer),
      onWarningContainer: color(onWarningContainer, other.onWarningContainer),
      errorContainer: color(errorContainer, other.errorContainer),
      onErrorContainer: color(onErrorContainer, other.onErrorContainer),
      infoContainer: color(infoContainer, other.infoContainer),
      onInfoContainer: color(onInfoContainer, other.onInfoContainer),
      chromeGlassTop: color(chromeGlassTop, other.chromeGlassTop),
      chromeGlassBottom: color(chromeGlassBottom, other.chromeGlassBottom),
      chromeOpaque: color(chromeOpaque, other.chromeOpaque),
      contentGlassTop: color(contentGlassTop, other.contentGlassTop),
      contentGlassBottom: color(contentGlassBottom, other.contentGlassBottom),
      contentOpaque: color(contentOpaque, other.contentOpaque),
      specularEdge: color(specularEdge, other.specularEdge),
      edgeDarken: color(edgeDarken, other.edgeDarken),
      glassProminentTop: color(glassProminentTop, other.glassProminentTop),
      glassProminentBottom: color(
        glassProminentBottom,
        other.glassProminentBottom,
      ),
      blurChrome: number(blurChrome, other.blurChrome),
    );
  }
}

/// v2 type scale (DESIGN_SYSTEM.md 13.2). One hierarchy, named by
/// role — feature code should ask for a role, not invent a size.
/// Leila carries display/headline (one per screen), Pinar carries
/// everything else; stats and timers use tabular figures so digits
/// never jitter while counting. Line-height >= 1.6 for Persian
/// running text; tight heights only on single-line numerals.
abstract final class GardenType {
  /// Hero title, Leila, one per screen (v3: never Kaghaz).
  static const double hero = 32;
  static const double display = 30;
  static const double headline = 22;
  static const double title = 17;
  static const double subtitle = 15.5;
  static const double body = 16;
  static const double bodySmall = 13;

  /// Control label (button/chip/segment), Pinar semibold.
  static const double label = 13;
  static const double caption = 12;

  /// Smallest text in the system (badges); never body copy.
  static const double micro = 11;
  static const double stat = 28;
  static const double timer = 44;

  /// Kaghaz floor: below 28 its dense forms stop reading.
  static const double decorativeMin = 28;

  /// Tabular figures for stats/timers/countdowns.
  static const List<FontFeature> tabular = [FontFeature.tabularFigures()];
}

/// v2 motion spec (DESIGN_SYSTEM.md 13.3). Durations/curves by
/// intent; every consumer must route through `gardenMotion()` /
/// `GardenEffects.duration()` so reduce-motion and performance
/// mode collapse them. Blur radius is never animated.
abstract final class GardenMotion {
  /// Press scale / ripple settle.
  static const Duration press = Duration(milliseconds: 120);

  /// Small state changes: chip select, icon swap, hover wash.
  static const Duration fast = Duration(milliseconds: 180);

  /// Component transitions: segmented pill, dock label, sheet.
  static const Duration base = Duration(milliseconds: 240);

  /// Page transition / hero entrance.
  static const Duration page = Duration(milliseconds: 320);

  /// Success celebration (leaf/petal burst). One-shot, never loops.
  static const Duration celebration = Duration(milliseconds: 640);

  /// Glass materialize/dematerialize (v3): scale + fade + blur-feel
  /// instead of a plain fade for chrome surfaces appearing.
  static const Duration materialize = Duration(milliseconds: 280);

  /// Morphing pill travel (dock active pill, segmented pill):
  /// long enough to read as liquid, short enough to stay snappy.
  static const Duration morph = Duration(milliseconds: 360);

  /// Per-item delay in a staggered entrance; cap the total with
  /// [staggerCap] so long lists never feel slow.
  static const Duration staggerStep = Duration(milliseconds: 40);
  static const int staggerCap = 8;

  /// Entrances: fast start, soft landing.
  static const Curve enter = Curves.easeOutCubic;

  /// Exits: gentle start, quick departure.
  static const Curve exit = Curves.easeInCubic;

  /// Emphasized shared-axis page movement.
  static const Curve emphasized = Cubic(0.2, 0, 0, 1);

  /// Playful settle for success marks and mood discs. Overshoot is
  /// small (1.25) and never applied to text or blur.
  static const Curve spring = Cubic(0.34, 1.25, 0.64, 1);

  /// Spring-like press feedback (v3): the surface compresses past
  /// its target and settles, like gel. Interruptible — reversing
  /// mid-press retargets from the current value (AnimatedScale).
  static const Curve springPress = Cubic(0.34, 1.4, 0.64, 1);

  /// Morphing pill travel curve: fast start, liquid settle.
  static const Curve morphCurve = Cubic(0.32, 0.72, 0, 1);

  /// Delay for item [index] in a staggered entrance.
  static Duration staggerDelay(int index) =>
      staggerStep * (index < staggerCap ? index : staggerCap);
}

/// v4 iconography: one custom vector set (garden_icons.dart) —
/// 24-unit grid, uniform 1.9 stroke, round caps/joins, designed
/// outline/filled pairs, directional glyphs mirror in RTL.
/// [GardenIcon] carries the same size/stroke constants; this
/// token copy exists for theme code that must not import the
/// design-system barrel.
abstract final class GardenIconSize {
  static const double tiny = 16;
  static const double small = 20;
  static const double medium = 24;
  static const double large = 28;

  /// Uniform stroke weight in the 24-unit grid.
  static const double stroke = 1.9;
}

/// Strict 4/8pt spacing grid (v3). Every margin, padding and gap
/// in feature code is one of these steps — no invented values.
/// Page rhythm: [page] sides, [cardGap] between cards,
/// [sectionGap] before a section header, [sectionHeaderGap]
/// under it.
abstract final class GardenSpace {
  static const double s4 = 4;
  static const double s8 = 8;
  static const double s12 = 12;
  static const double s16 = 16;
  static const double s20 = 20;
  static const double s24 = 24;
  static const double s32 = 32;
  static const double s40 = 40;
  static const double s48 = 48;

  /// Page side margin.
  static const double page = 24;

  /// Between sibling cards (v7 breathing law: cards never
  /// crowd; 16 minimum so each surface reads on its own).
  static const double cardGap = 20;

  /// Before a section header (v7: sections breathe at 32).
  static const double sectionGap = 32;

  /// Under a section header, before its content.
  static const double sectionHeaderGap = 16;

  /// Card inner padding.
  static const double cardPadding = 20;
}

/// Shape system (v3): capsule controls, concentric nesting.
/// A child inset by [padding] inside a rounded parent keeps the
/// parent's corner centre: childRadius = parentRadius - padding.
abstract final class GardenRadius {
  static const double small = 12;
  static const double input = 20;
  static const double card = 24;
  static const double sheet = 28;
  static const double capsule = 999;

  /// Concentric child radius, floored at 4 so deep nesting never
  /// goes square or negative.
  static double concentric(double parentRadius, double padding) {
    final child = parentRadius - padding;
    return child < 4 ? 4 : child;
  }

  /// Capsule radius for a control of [height] (radius = h / 2).
  static double capsuleFor(double height) => height / 2;
}

extension GardenTokensContext on BuildContext {
  /// The active Living Garden tokens. Falls back to the matching
  /// brightness when a test or isolated preview forgets to install
  /// the theme extension, so components never crash on a missing
  /// extension.
  GardenTokens get garden {
    final theme = Theme.of(this);
    return theme.extension<GardenTokens>() ??
        (theme.brightness == Brightness.dark
            ? GardenTokens.dark()
            : GardenTokens.light());
  }
}
