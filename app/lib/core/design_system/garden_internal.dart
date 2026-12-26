import 'package:flutter/material.dart';

import '../l10n/app_locale.dart';
import '../theme/garden_effects.dart';
import '../theme/garden_tokens.dart';
import '../time/jalali.dart';

/// Shared helpers for the Living Garden component library.
///
/// Not exported from `garden_components.dart`; components use these so
/// motion, digit and accessibility rules stay identical everywhere.

/// Minimum interactive target (WCAG 2.5.8 / Material guidance).
///
/// This is an accessibility floor, not a design token: every tappable
/// component guarantees at least this size in both axes.
const double kGardenMinTouchTarget = 48;

/// Intrinsic glyph box for custom-drawn icons (icon system v4,
/// v6 stroke: every glyph — garden_icons.dart, mood set, success
/// leaf — is 24x24 geometry with one uniform 2.1 stroke).
/// Geometry inside the painters is expressed in this coordinate
/// space and scaled.
const double kGardenIconBox = 24;
const double kGardenIconStroke = 2.1;

/// Whether decorative/entrance animation may run right now: the app
/// effects switch AND the platform reduce-motion setting must allow
/// it, and performance mode must not be in force (workstream 5:
/// press scales, success springs and particles all settle instantly
/// on weak devices instead of competing with scrolling).
bool gardenAnimationsOn(BuildContext context) {
  final effects = GardenEffects.of(context);
  return effects.animationsEnabled &&
      !effects.performanceModeActive &&
      !MediaQuery.disableAnimationsOf(context);
}

/// Animation duration that collapses to zero under reduce motion, so
/// animated widgets settle instantly instead of being removed.
Duration gardenMotion(BuildContext context, Duration token) {
  return gardenAnimationsOn(context) ? token : Duration.zero;
}

/// Persian-digit integer, e.g. 3 -> ۳.
String gardenFaInt(int value) => toPersianDigits(value.toString());

/// Persian-digit percentage for a 0..1 fraction, e.g. 0.6 -> ۶۰٪.
String gardenFaPercent(double fraction) {
  final percent = (fraction.clamp(0.0, 1.0) * 100).round();
  return '${toPersianDigits(percent.toString())}٪';
}

/// Strings for design-system widgets, which carry no Riverpod
/// scope: the app locale follows the chosen language (main.dart),
/// so resolving from [Localizations] is the same language the
/// feature pages read from `appStringsProvider`.
AppStrings gardenStringsOf(BuildContext context) => AppStrings(
  AppLanguage.byCode(Localizations.localeOf(context).languageCode),
);

/// Localized percentage for a 0..1 fraction (digits + percent
/// sign follow the language; Persian stays ۶۰٪).
String gardenPercent(AppStrings strings, double fraction) {
  final percent = (fraction.clamp(0.0, 1.0) * 100).round();
  return '${strings.number(percent)}${strings.percentUnit}';
}

/// Text style helpers pinned to the token font families so components
/// render in the bundled Persian faces even inside previews whose
/// [ThemeData] has not installed the garden text theme yet.
TextStyle gardenBodyStyle(BuildContext context, TextStyle? base) {
  final tokens = context.garden;
  return (base ?? const TextStyle()).copyWith(
    fontFamily: tokens.bodyFontFamily,
    fontFamilyFallback: tokens.bodyFontFamilyFallback,
  );
}

TextStyle gardenDisplayStyle(BuildContext context, TextStyle? base) {
  final tokens = context.garden;
  return (base ?? const TextStyle()).copyWith(
    fontFamily: tokens.displayFontFamily,
    fontFamilyFallback: tokens.displayFontFamilyFallback,
  );
}
