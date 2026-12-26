import 'package:flutter/material.dart';

import 'garden_tokens.dart';
import '../design_system/garden_icons.dart';

/// Light + dark Living Garden themes (DESIGN_SYSTEM.md sections
/// 2-5), built entirely from [GardenTokens]. The tokens are also
/// installed as a [ThemeExtension], so components read semantic
/// values via `context.garden` instead of hard-coding colours.
///
/// Typography (owner-supplied fonts, 2026-12-12, see FONTS.md):
/// Pinar DS1 FD for body/UI, Leila for the display/headline voice,
/// Kaghaz Alef for decorative accents only, Vazirmatn kept as the
/// glyph fallback. Every style names its font family AND a bundled
/// Persian fallback: theme-level label styles without a family lose
/// their glyphs in the CanvasKit web build (the documented trap).
/// Line-height is at least 1.6 everywhere in the text theme, as
/// Persian script needs; the one exception is the navigation dock
/// label (10sp, height 1.2), which must stay on one line inside
/// the 64px capsule.
///
/// Shapes: cards radius 24, sheets/dialogs radius 28, buttons and
/// chips fully capsule, nested radii concentric
/// (GardenRadius.concentric). v3 Liquid Glass: chrome surfaces
/// (dock/sheet/dialog) are glass via components; the theme's
/// sheet/dialog colours are the opaque chrome equivalents so
/// plain Material sheets/dialogs match. Content cards stay fake
/// glass or opaque work surfaces — never live blur.
abstract final class AppTheme {
  static const String fontFamily = 'Pinar';
  static const String displayFontFamily = 'Leila';
  static const String decorativeFontFamily = 'Kaghaz';

  static ThemeData get light => _build(GardenTokens.light());

  static ThemeData get dark => _build(GardenTokens.dark());

  static ThemeData _build(GardenTokens garden) {
    final isDark = garden.isDark;
    final scheme = ColorScheme(
      brightness: garden.brightness,
      primary: garden.primary,
      onPrimary: garden.onPrimary,
      primaryContainer: garden.primaryContainer,
      onPrimaryContainer: garden.onPrimaryContainer,
      secondary: garden.secondary,
      onSecondary: garden.onSecondary,
      secondaryContainer: garden.secondaryContainer,
      onSecondaryContainer: garden.onSecondaryContainer,
      tertiary: garden.tertiary,
      onTertiary: garden.onTertiary,
      tertiaryContainer: garden.primaryContainer,
      onTertiaryContainer: garden.onPrimaryContainer,
      error: garden.errorText,
      onError: isDark ? garden.forest950 : garden.surfaceRaised,
      // v2 measured container pair (7.09:1 light, 8.51:1 dark).
      errorContainer: garden.errorContainer,
      onErrorContainer: garden.onErrorContainer,
      surface: garden.surface,
      onSurface: garden.onSurface,
      onSurfaceVariant: garden.mutedText,
      surfaceContainerLowest: isDark ? garden.forest950 : garden.surfaceRaised,
      surfaceContainerLow: isDark ? garden.forest950 : garden.mist50,
      surfaceContainer: garden.surface,
      surfaceContainerHigh: garden.surfaceRaised,
      surfaceContainerHighest: isDark ? garden.surfaceRaised : garden.cream,
      outline: garden.outline,
      outlineVariant: garden.outlineVariant,
      shadow: garden.glassShadow,
      scrim: garden.scrim,
      inverseSurface: isDark ? garden.cream : garden.forest800,
      onInverseSurface: isDark ? garden.forest950 : garden.cream,
      inversePrimary: isDark ? garden.pine600 : garden.moss400,
      surfaceTint: Colors.transparent,
    );

    TextStyle bodyStyle(
      double size, {
      FontWeight weight = FontWeight.w400,
      Color? color,
      double height = 1.8,
    }) {
      return TextStyle(
        fontFamily: garden.bodyFontFamily,
        fontFamilyFallback: garden.bodyFontFamilyFallback,
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: color ?? garden.onSurface,
      );
    }

    TextStyle displayStyle(
      double size, {
      FontWeight weight = FontWeight.w400,
      double height = 1.6,
    }) {
      return TextStyle(
        fontFamily: garden.displayFontFamily,
        fontFamilyFallback: garden.displayFontFamilyFallback,
        fontSize: size,
        fontWeight: weight,
        height: height,
        color: garden.onSurface,
      );
    }

    // v2 type scale (GardenType, DESIGN_SYSTEM.md 13.2):
    // Display 34 / Headline 26 (Leila) / Title 20 / Subtitle 17 /
    // Body 15 / BodySmall 13 / Caption 12 (Pinar). Every step is
    // distinct in size AND weight so hierarchy survives at a
    // glance; v1 had 20/20, 17/17 and 15/15 collisions.
    // Pinar ships real 400/500/600/700; Leila ships Light/Regular
    // only, so display styles stay at w400 (no synthetic bold).
    final textTheme = TextTheme(
      displayLarge: displayStyle(GardenType.display, height: 1.5),
      displayMedium: displayStyle(30, height: 1.5),
      displaySmall: displayStyle(GardenType.headline),
      headlineLarge: displayStyle(GardenType.headline),
      // Agency typography standard: body 16sp with line-height
      // 1.8 (Persian readability band 1.7–1.9), titles 1.4,
      // labels 1.4. Dock label stays 15sp via labelLarge.
      headlineMedium: bodyStyle(
        GardenType.title,
        weight: FontWeight.w600,
        height: 1.4,
      ),
      headlineSmall: bodyStyle(
        GardenType.subtitle,
        weight: FontWeight.w600,
        height: 1.4,
      ),
      titleLarge: bodyStyle(
        GardenType.subtitle,
        weight: FontWeight.w600,
        height: 1.4,
      ),
      titleMedium: bodyStyle(16, weight: FontWeight.w600, height: 1.4),
      titleSmall: bodyStyle(14, weight: FontWeight.w600, height: 1.4),
      bodyLarge: bodyStyle(16),
      bodyMedium: bodyStyle(16),
      bodySmall: bodyStyle(
        GardenType.bodySmall,
        color: garden.mutedText,
        height: 1.7,
      ),
      labelLarge: bodyStyle(
        15,
        weight: FontWeight.w600,
        height: 1.4,
      ),
      labelMedium: bodyStyle(
        GardenType.bodySmall,
        weight: FontWeight.w600,
        height: 1.4,
      ),
      labelSmall: bodyStyle(
        GardenType.caption,
        weight: FontWeight.w600,
        height: 1.4,
      ),
    );

    final buttonTextStyle = bodyStyle(16, weight: FontWeight.w600);
    const buttonPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 14);
    // v2: primary actions are 52dp tall — above the 48dp floor,
    // with room for 15sp at height 1.6 plus padding at 200% text.
    const buttonMinSize = Size(64, 52);

    return ThemeData(
      useMaterial3: true,
      fontFamily: garden.bodyFontFamily,
      fontFamilyFallback: garden.bodyFontFamilyFallback,
      colorScheme: scheme,
      textTheme: textTheme,
      extensions: [garden],
      scaffoldBackgroundColor: garden.background,
      // v2 page transitions on every platform: fade-through with a
      // short RTL-aware shared-axis drift (GardenPageTransitions).
      // Wiring it here means every MaterialPageRoute in the app —
      // including feature code this workstream does not own —
      // inherits the garden transition with no call-site change.
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: GardenPageTransitionsBuilder(),
          TargetPlatform.iOS: GardenPageTransitionsBuilder(),
          TargetPlatform.linux: GardenPageTransitionsBuilder(),
          TargetPlatform.macOS: GardenPageTransitionsBuilder(),
          TargetPlatform.windows: GardenPageTransitionsBuilder(),
          TargetPlatform.fuchsia: GardenPageTransitionsBuilder(),
        },
      ),
      // Glass app bars are built by the chrome widgets (transparent
      // + backdrop blur); the theme keeps a plain AppBar transparent
      // so it never paints a solid slab over the living background.
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: garden.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: bodyStyle(18, weight: FontWeight.w600),
      ),
      // Content cards are opaque work surfaces (radius 24, hairline
      // border, no shadow): dense lists, forms and long-form text
      // stay legible over imagery. Glass is hero + chrome only.
      cardTheme: CardThemeData(
        color: garden.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        shadowColor: garden.glassShadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(garden.radiusCard),
          // No hairline border (owner hard rule).
        ),
        margin: EdgeInsets.symmetric(vertical: garden.cardGap / 2),
      ),
      // No navigationBarTheme/navigationRailTheme: the app has
      // no NavigationBar/NavigationRail widgets — the floating
      // dock and the desktop sidebar paint themselves (the old
      // dead 10sp dock-label theme was removed in the Track B
      // sweep; dock labels are labelLarge 15sp now).
      listTileTheme: ListTileThemeData(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(garden.radiusInput),
        ),
        iconColor: garden.mutedText,
        textColor: garden.onSurface,
        titleTextStyle: bodyStyle(16),
        subtitleTextStyle: bodyStyle(12, color: garden.mutedText),
      ),
      // Segmented controls are capsule. NOTE (QA 2026-11-14): a
      // theme-level `textStyle` here made every SegmentedButton
      // label VANISH in the CanvasKit web build while widget tests
      // still found the text. Do NOT add textStyle to this theme;
      // the label inherits labelLarge from the text theme.
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(StadiumBorder()),
          // 15sp label at height 1.6 (24px) + 24px padding = 48px
          // touch target.
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 8, vertical: 12),
          ),
          iconSize: const WidgetStatePropertyAll(16),
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? garden.primary
                : garden.surfaceSunken,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? garden.onPrimary
                : garden.mutedText,
          ),
          side: const WidgetStatePropertyAll(
            BorderSide(color: Colors.transparent),
          ),
        ),
      ),
      // Filter chips: selected = primary fill + onPrimary label;
      // unselected = glass + onSurface label. Capsule everywhere.
      // Label styles MUST name the fontFamily (CanvasKit trap).
      chipTheme: ChipThemeData(
        shape: const StadiumBorder(),
        backgroundColor: garden.contentGlassBottom,
        selectedColor: garden.primary,
        checkmarkColor: garden.onPrimary,
        labelStyle: TextStyle(
          fontFamily: garden.bodyFontFamily,
          fontFamilyFallback: garden.bodyFontFamilyFallback,
          color: garden.onSurface,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          height: 1.6,
        ),
        secondaryLabelStyle: TextStyle(
          fontFamily: garden.bodyFontFamily,
          fontFamilyFallback: garden.bodyFontFamilyFallback,
          color: garden.onPrimary,
          fontSize: 13,
          fontWeight: FontWeight.w500,
          height: 1.6,
        ),
        side: const BorderSide(color: Colors.transparent),
        // 13sp label at height 1.6 (~21px) + 24px padding clears
        // the 44px touch-target minimum.
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: garden.primary,
          foregroundColor: garden.onPrimary,
          disabledBackgroundColor: garden.disabledFill,
          disabledForegroundColor: garden.onDisabled,
          textStyle: buttonTextStyle,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: buttonPadding,
          minimumSize: buttonMinSize,
          elevation: 0,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: garden.primary,
          foregroundColor: garden.onPrimary,
          disabledBackgroundColor: garden.disabledFill,
          disabledForegroundColor: garden.onDisabled,
          textStyle: buttonTextStyle,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: buttonPadding,
          minimumSize: buttonMinSize,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: garden.primary,
          disabledForegroundColor: garden.onDisabled,
          textStyle: buttonTextStyle,
          // Borderless soft fill instead of an outline hairline.
          backgroundColor: garden.surfaceSunken,
          side: const BorderSide(color: Colors.transparent),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: buttonPadding,
          minimumSize: buttonMinSize,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: garden.primary,
          disabledForegroundColor: garden.onDisabled,
          textStyle: buttonTextStyle,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          padding: buttonPadding,
          minimumSize: const Size(48, 48),
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: garden.onSurface,
          disabledForegroundColor: garden.onDisabled,
          minimumSize: const Size(48, 48),
          iconSize: GardenIcon.medium,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        // v2: sunken well fill — the field reads as a recess in
        // the card, focus ring carries the active state.
        fillColor: garden.surfaceSunken,
        // v3 contrast fix: faintText on the light sunken well is
        // 4.27:1 (under AA); hint uses mutedText (5.50:1).
        hintStyle: bodyStyle(15, color: garden.mutedText),
        labelStyle: bodyStyle(15, color: garden.mutedText),
        helperStyle: bodyStyle(12, color: garden.faintText),
        errorStyle: bodyStyle(12, color: garden.errorText),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(garden.radiusInput),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(garden.radiusInput),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(garden.radiusInput),
          borderSide: BorderSide(color: garden.focusRing, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(garden.radiusInput),
          borderSide: BorderSide(color: garden.errorText),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(garden.radiusInput),
          borderSide: BorderSide(color: garden.errorText, width: 2),
        ),
        disabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(garden.radiusInput),
          borderSide: BorderSide.none,
        ),
      ),
      // v3: garden sheets are chrome glass via showGardenSheet;
      // the theme colour is the opaque chrome equivalent so plain
      // Material sheets match (and performance mode agrees).
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: garden.chromeOpaque,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(garden.radiusSheet),
          ),
        ),
        dragHandleColor: garden.faintText,
        dragHandleSize: const Size(40, 4),
        showDragHandle: true,
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: garden.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(garden.radiusInput),
        ),
        textStyle: bodyStyle(15),
      ),
      tooltipTheme: TooltipThemeData(
        decoration: BoxDecoration(
          color: isDark ? garden.cream : garden.forest800,
          borderRadius: BorderRadius.circular(garden.radiusSmall),
        ),
        textStyle: bodyStyle(
          12,
          color: isDark ? garden.forest950 : garden.cream,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: garden.secondary,
        textColor: garden.onSecondary,
        textStyle: bodyStyle(12, weight: FontWeight.w700, height: 1.3),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: garden.chromeOpaque,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(garden.radiusSheet),
        ),
        titleTextStyle: bodyStyle(20, weight: FontWeight.w600),
        contentTextStyle: bodyStyle(15),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: garden.secondary,
        foregroundColor: garden.onSecondary,
        // Squircle concentric with the sheet radius family.
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(garden.radiusInput),
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? garden.onPrimary
              : garden.mutedText,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? garden.primary
              : garden.outlineVariant,
        ),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? garden.primary
              : Colors.transparent,
        ),
        checkColor: WidgetStatePropertyAll(garden.onPrimary),
        side: BorderSide(color: garden.outline),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(garden.radiusSmall / 2),
        ),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? garden.primary
              : garden.mutedText,
        ),
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: garden.primary,
        inactiveTrackColor: garden.outlineVariant,
        thumbColor: garden.primary,
        overlayColor: garden.primary.withValues(alpha: 0.12),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: garden.primary,
        linearTrackColor: garden.outlineVariant,
        circularTrackColor: garden.outlineVariant,
      ),
      // Owner hard rule: no divider hairlines anywhere.
      dividerTheme: const DividerThemeData(
        color: Colors.transparent,
        thickness: 0,
        space: 0,
      ),
      iconTheme: IconThemeData(color: garden.onSurface),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark ? garden.cream : garden.forest800,
        contentTextStyle: bodyStyle(
          15,
          color: isDark ? garden.forest950 : garden.cream,
        ),
        actionTextColor: isDark ? garden.pine600 : garden.sage200,
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(garden.radiusCard),
        ),
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: garden.primary,
        selectionColor: garden.primary.withValues(alpha: 0.25),
        selectionHandleColor: garden.primary,
      ),
    );
  }
}

/// Garden page transition (v2, DESIGN_SYSTEM.md 13.3): fade-through
/// with a short shared-axis drift. The incoming page fades in while
/// rising 24dp-worth of travel from the inline-end side (RTL-aware:
/// in RTL it arrives from the left, mirroring reading direction);
/// the outgoing page fades and drifts a shorter distance the other
/// way. No scale on text, no blur animation.
///
/// Reduce-motion: when the platform asks to disable animations the
/// transition is a plain cross-fade at the same duration token —
/// navigation still reads, nothing travels. (The in-app
/// performance mode lives in GardenEffectsScope above the app
/// child; the route builder only sees platform flags, so feature
/// code must not add its own travelling page animations on top.)
class GardenPageTransitionsBuilder extends PageTransitionsBuilder {
  const GardenPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    // Inline-end direction: +x in LTR, -x in RTL.
    final sign = isRtl ? -1.0 : 1.0;

    final enter = CurvedAnimation(
      parent: animation,
      curve: GardenMotion.enter,
      reverseCurve: GardenMotion.exit,
    );
    final exit = CurvedAnimation(
      parent: secondaryAnimation,
      curve: GardenMotion.enter,
      reverseCurve: GardenMotion.exit,
    );

    if (reduceMotion) {
      return FadeTransition(opacity: enter, child: child);
    }

    return FadeTransition(
      opacity: enter,
      child: SlideTransition(
        // Incoming: from inline-end + slight rise, settling home.
        position: Tween<Offset>(
          begin: Offset(0.06 * sign, 0.015),
          end: Offset.zero,
        ).animate(enter),
        child: FadeTransition(
          // Outgoing page (covered by the next route) dims gently.
          opacity: Tween<double>(begin: 1, end: 0.85).animate(exit),
          child: SlideTransition(
            position: Tween<Offset>(
              begin: Offset.zero,
              end: Offset(-0.03 * sign, 0),
            ).animate(exit),
            child: child,
          ),
        ),
      ),
    );
  }
}
