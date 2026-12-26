import 'package:flutter/material.dart';

/// Design tokens for Safar Vazheha: one source for color/type/radius/shadow.
/// Warm paper, deep teal, terracotta: a travel-postcard palette, original art.
abstract final class SvColors {
  static const paper = Color(0xFFFFF7EA);
  static const paperDeep = Color(0xFFF7E8CF);
  static const ink = Color(0xFF21312E);
  static const inkSoft = Color(0xFF5A6B66);
  static const teal = Color(0xFF0E5E5A);
  static const tealDark = Color(0xFF0A4542);
  static const tealSoft = Color(0xFFDDEEE9);
  static const terra = Color(0xFFE07840);
  static const terraDark = Color(0xFFC25E2B);
  static const gold = Color(0xFFF2B33D);
  static const goldDark = Color(0xFFD18F1B);
  static const card = Color(0xFFFFFFFF);
  static const line = Color(0xFFE9DCC4);
  static const danger = Color(0xFFC0453A);
  static const success = Color(0xFF2E8B57);

  /// Chapter accent colors (Tehran..Yazd), same family, distinct hues.
  static const chapter = <Color>[
    Color(0xFF0E5E5A),
    Color(0xFF1D7A8C),
    Color(0xFFB8546E),
    Color(0xFF7A4E9E),
    Color(0xFF2E7D4F),
    Color(0xFFC97A2B),
  ];
}

abstract final class SvRadius {
  static const sm = 14.0;
  static const md = 20.0;
  static const lg = 28.0;
  static const pill = 999.0;
}

abstract final class SvShadow {
  static const card = [
    BoxShadow(color: Color(0x1A5C4322), blurRadius: 18, offset: Offset(0, 6)),
  ];
  static const soft = [
    BoxShadow(color: Color(0x145C4322), blurRadius: 10, offset: Offset(0, 3)),
  ];
}

/// Owner-supplied type system: Sheed for display/titles, Pinar FD for
/// UI/body (Farsi digits), Leila for story speech, Kaghaz for special
/// ribbons. Pinar is the fallback everywhere (Sheed lacks ZWNJ).
abstract final class SvFonts {
  static const display = 'Sheed';
  static const body = 'PinarFD';
  static const story = 'Leila';
  static const ribbon = 'Kaghaz';
  static const fallback = <String>['PinarFD'];
}

ThemeData svTheme({required bool largeFont}) {
  final scale = largeFont ? 1.18 : 1.0;
  TextStyle s(double size, FontWeight w, [Color c = SvColors.ink]) => TextStyle(
    fontFamily: SvFonts.body,
    fontFamilyFallback: SvFonts.fallback,
    fontSize: size * scale,
    fontWeight: w,
    color: c,
    height: 1.35,
  );
  TextStyle d(double size, [Color c = SvColors.ink]) => TextStyle(
    fontFamily: SvFonts.display,
    fontFamilyFallback: SvFonts.fallback,
    fontSize: size * scale,
    fontWeight: FontWeight.w900,
    color: c,
    height: 1.25,
  );
  return ThemeData(
    useMaterial3: true,
    fontFamily: SvFonts.body,
    fontFamilyFallback: SvFonts.fallback,
    scaffoldBackgroundColor: SvColors.paper,
    colorScheme: ColorScheme.fromSeed(
      seedColor: SvColors.teal,
      surface: SvColors.paper,
    ),
    textTheme: TextTheme(
      displaySmall: d(36),
      headlineMedium: d(28),
      headlineSmall: d(23),
      titleLarge: d(20),
      titleMedium: s(16.5, FontWeight.w700),
      bodyLarge: s(16.5, FontWeight.w500),
      bodyMedium: s(15, FontWeight.w500),
      bodySmall: s(13, FontWeight.w500, SvColors.inkSoft),
      labelLarge: s(15.5, FontWeight.w700),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: SvColors.teal,
        foregroundColor: Colors.white,
        elevation: 5,
        shadowColor: const Color(0x665C4322),
        minimumSize: const Size(0, 54),
        padding: const EdgeInsets.symmetric(horizontal: 26),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SvRadius.pill),
        ),
        textStyle: d(17, Colors.white),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: SvColors.tealDark,
        minimumSize: const Size(0, 54),
        side: const BorderSide(color: SvColors.line, width: 1.6),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SvRadius.pill),
        ),
        textStyle: s(15.5, FontWeight.w700),
      ),
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: SvColors.ink,
      contentTextStyle: s(14.5, FontWeight.w600, Colors.white),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SvRadius.md),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: SvColors.paper,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(SvRadius.lg),
      ),
    ),
  );
}
