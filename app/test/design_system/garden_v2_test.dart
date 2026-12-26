import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/design_system/garden_controls.dart'
    show GardenSectionHeader;
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';

double _luminance(Color color) {
  double channel(double v) =>
      v <= 0.03928 ? v / 12.92 : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
  return 0.2126 * channel(color.r) +
      0.7152 * channel(color.g) +
      0.0722 * channel(color.b);
}

double contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

void expectAa(Color fg, Color bg, String name) {
  expect(
    contrast(fg, bg),
    greaterThanOrEqualTo(4.5),
    reason: '$name must be >= 4.5:1, was ${contrast(fg, bg)}',
  );
}

Widget _app(GardenTokens tokens, Widget child, {bool reduceMotion = false}) {
  // ProviderScope: GardenV2Showcase reads appStringsProvider.
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: tokens.isDark ? AppTheme.dark : AppTheme.light,
      home: GardenEffectsScope(
        reduceMotion: reduceMotion,
        performanceMode: PerformanceMode.off,
        particlesEnabled: false,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: SingleChildScrollView(child: child)),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(() {
    // AppLanguageController loads the saved language from prefs;
    // empty mock = Persian default, no MissingPluginException.
    SharedPreferences.setMockInitialValues({});
  });

  group('v2 contrast (measured, >= 4.5:1 text pairs)', () {
    for (final tokens in [GardenTokens.light(), GardenTokens.dark()]) {
      final mode = tokens.isDark ? 'dark' : 'light';
      test('$mode semantic text pairs', () {
        expectAa(tokens.onBackground, tokens.background, '$mode onBackground');
        expectAa(tokens.onSurface, tokens.surface, '$mode onSurface');
        expectAa(tokens.onSurface, tokens.surfaceRaised, '$mode raised');
        expectAa(tokens.onSurface, tokens.surfaceSunken, '$mode sunken');
        expectAa(tokens.mutedText, tokens.background, '$mode muted/bg');
        expectAa(tokens.mutedText, tokens.surface, '$mode muted/surface');
        expectAa(tokens.faintText, tokens.background, '$mode faint/bg');
        expectAa(tokens.faintText, tokens.surface, '$mode faint/surface');
        expectAa(tokens.onPrimary, tokens.primary, '$mode onPrimary');
        expectAa(tokens.onSecondary, tokens.secondary, '$mode onSecondary');
        expectAa(tokens.onTertiary, tokens.tertiary, '$mode onTertiary');
        expectAa(
          tokens.onPrimaryContainer,
          tokens.primaryContainer,
          '$mode primaryContainer',
        );
        expectAa(tokens.successText, tokens.background, '$mode successText');
        expectAa(tokens.warningText, tokens.background, '$mode warningText');
        expectAa(tokens.infoText, tokens.background, '$mode infoText');
        expectAa(tokens.errorText, tokens.background, '$mode errorText');
        expectAa(tokens.amberText, tokens.background, '$mode amberText');
        expectAa(
          tokens.onSuccessContainer,
          tokens.successContainer,
          '$mode successContainer',
        );
        expectAa(
          tokens.onWarningContainer,
          tokens.warningContainer,
          '$mode warningContainer',
        );
        expectAa(
          tokens.onErrorContainer,
          tokens.errorContainer,
          '$mode errorContainer',
        );
        expectAa(
          tokens.onInfoContainer,
          tokens.infoContainer,
          '$mode infoContainer',
        );
        // Fake glass composited over the shell ground.
        final glass = Color.alphaBlend(tokens.glassFill, tokens.background);
        expectAa(tokens.onSurface, glass, '$mode onSurface/glass');
        expectAa(tokens.mutedText, glass, '$mode muted/glass');
        expectAa(tokens.faintText, glass, '$mode faint/glass');
        // Chart palette doubles as label colour.
        for (final color in tokens.chartPalette) {
          expectAa(color, tokens.background, '$mode chartPalette');
        }
        // Focus ring is a UI element: >= 3:1.
        expect(
          contrast(tokens.focusRing, tokens.background),
          greaterThanOrEqualTo(3),
        );
        // Disabled is WCAG-exempt but kept >= 3:1.
        expect(
          contrast(tokens.onDisabled, tokens.disabledFill),
          greaterThanOrEqualTo(3),
        );
      });
    }
  });

  group('v2 tokens', () {
    test('type scale hierarchy is distinct', () {
      expect(GardenType.display, greaterThan(GardenType.headline));
      expect(GardenType.headline, greaterThan(GardenType.title));
      expect(GardenType.title, greaterThan(GardenType.body));
      // Subtitle (15.5, semibold) sits just under body (16) in the
      // current scale — distinct, not a strict title>subtitle>body
      // ladder.
      expect(GardenType.body, greaterThan(GardenType.subtitle));
      expect(GardenType.subtitle, greaterThan(GardenType.bodySmall));
      expect(GardenType.bodySmall, greaterThan(GardenType.caption));
      final tokens = GardenTokens.light();
      expect(tokens.displayStyle().fontFamily, 'Leila');
      expect(tokens.bodyStyle().fontFamily, 'Pinar');
      expect(tokens.statStyle().fontFeatures, GardenType.tabular);
      expect(tokens.timerStyle().fontFeatures, GardenType.tabular);
    });

    test('motion spec + stagger cap', () {
      expect(GardenMotion.press, const Duration(milliseconds: 120));
      expect(GardenMotion.page, const Duration(milliseconds: 320));
      expect(GardenMotion.staggerDelay(0), Duration.zero);
      expect(
        GardenMotion.staggerDelay(99),
        GardenMotion.staggerStep * GardenMotion.staggerCap,
      );
    });

    test('elevation shadows grow by tier, flat is empty', () {
      final tokens = GardenTokens.light();
      expect(tokens.shadowsFor(0), isEmpty);
      expect(tokens.shadowsFor(1).length, 2);
      expect(
        tokens.shadowsFor(3).last.blurRadius,
        greaterThan(tokens.shadowsFor(1).last.blurRadius),
      );
    });

    test('theme wires garden page transitions + v2 type', () {
      for (final theme in [AppTheme.light, AppTheme.dark]) {
        expect(
          theme.pageTransitionsTheme.builders[TargetPlatform.android],
          isA<GardenPageTransitionsBuilder>(),
        );
        expect(theme.textTheme.displayLarge!.fontSize, GardenType.display);
        expect(theme.textTheme.bodyMedium!.fontSize, GardenType.body);
        expect(theme.textTheme.bodySmall!.fontSize, GardenType.bodySmall);
      }
    });
  });

  group('v2 controls', () {
    testWidgets('button kinds, loading and disabled', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          Column(
            children: [
              GardenButton(label: 'آبیاری', onPressed: () => taps++),
              GardenButton(
                label: 'ذخیره',
                loading: true,
                onPressed: () => taps++,
              ),
              const GardenButton(label: 'غیرفعال', onPressed: null),
            ],
          ),
        ),
      );
      await tester.tap(find.text('آبیاری'));
      expect(taps, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      final size = tester.getSize(find.byType(GardenButton).first);
      expect(size.height, greaterThanOrEqualTo(48));
    });

    testWidgets('chip toggles with 48dp target', (tester) async {
      bool? value;
      await tester.pumpWidget(
        _app(
          GardenTokens.dark(),
          GardenChip(
            label: 'تمرکز',
            selected: false,
            onSelected: (v) => value = v,
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(GardenChip)).height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.text('تمرکز'));
      expect(value, isTrue);
    });

    testWidgets('section header action', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          GardenSectionHeader(
            title: 'اقدام‌های امروز',
            subtitle: 'سه قدم کوچک',
            actionLabel: 'مشاهده همه',
            onAction: () => taps++,
          ),
        ),
      );
      await tester.tap(find.text('مشاهده همه'));
      expect(taps, 1);
    });

    testWidgets('sheet, dialog and snackbar open', (tester) async {
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          Builder(
            builder: (context) => Column(
              children: [
                GardenButton(
                  label: 'شیت',
                  onPressed: () => showGardenSheet<void>(
                    context,
                    title: 'یادآوری',
                    child: const Text('متن شیت'),
                  ),
                ),
                GardenButton(
                  label: 'دیالوگ',
                  onPressed: () => showGardenDialog<void>(
                    context,
                    title: 'عنوان',
                    message: 'پیام',
                    actions: [
                      GardenButton(
                        label: 'باشه',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                GardenButton(
                  label: 'اسنک',
                  onPressed: () =>
                      showGardenSnackBar(context, message: 'ثبت شد'),
                ),
              ],
            ),
          ),
        ),
      );
      await tester.tap(find.text('شیت'));
      await tester.pumpAndSettle();
      expect(find.text('متن شیت'), findsOneWidget);
      await tester.tap(find.byTooltip('بستن'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('دیالوگ'));
      await tester.pumpAndSettle();
      expect(find.text('پیام'), findsOneWidget);
      await tester.tap(find.text('باشه'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('اسنک'));
      await tester.pump();
      expect(find.text('ثبت شد'), findsOneWidget);
    });
  });

  group('v2 motion + skeleton', () {
    testWidgets('stagger renders instantly under reduce motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          const GardenStagger(children: [Text('یک'), Text('دو'), Text('سه')]),
          reduceMotion: true,
        ),
      );
      // No pump of animation time: everything already visible.
      expect(find.text('سه'), findsOneWidget);
      final opacity = tester.widgetList<FadeTransition>(
        find.descendant(
          of: find.byType(GardenStagger),
          matching: find.byType(FadeTransition),
        ),
      );
      expect(opacity, isEmpty);
    });

    testWidgets('celebration + animated number announce final value', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          GardenTokens.dark(),
          const Column(
            children: [
              GardenCelebration(active: true, semanticLabel: 'آفرین!'),
              GardenAnimatedNumber(value: 12, suffix: 'روز'),
            ],
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('۱۲ روز'), findsOneWidget);
    });

    testWidgets('skeleton page announces loading once', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _app(GardenTokens.light(), const GardenSkeletonPage()),
      );
      expect(find.bySemanticsLabel('در حال بارگذاری…'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('showcase builds light and dark without overflow', (
      tester,
    ) async {
      for (final tokens in [GardenTokens.light(), GardenTokens.dark()]) {
        await tester.pumpWidget(_app(tokens, const GardenV2Showcase()));
        await tester.pump(const Duration(seconds: 1));
        expect(tester.takeException(), isNull);
      }
    });
  });
}
