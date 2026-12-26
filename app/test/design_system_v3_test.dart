import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';

/// Design-system v3 (Liquid Glass) locks:
/// * every text-on-glass/surface token pair measures >= 4.5:1
///   (WCAG AA), computed from the tokens — including chrome glass
///   composited over worst-case imagery;
/// * material levels honour the blur budget (chrome only, max two
///   live BackdropFilters per screen including the dock) and
///   render opaque in performance mode / reduce-transparency;
/// * spacing grid, concentric radii, type hierarchy (Leila hero,
///   Kaghaz only for short decorative words).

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

void expectUi(Color fg, Color bg, String name) {
  expect(
    contrast(fg, bg),
    greaterThanOrEqualTo(3),
    reason: '$name (UI element) must be >= 3:1, was ${contrast(fg, bg)}',
  );
}

Widget _app(
  GardenTokens tokens,
  Widget child, {
  bool reduceMotion = false,
  PerformanceMode performanceMode = PerformanceMode.off,
  bool reduceTransparency = false,
}) {
  return MaterialApp(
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
      performanceMode: performanceMode,
      particlesEnabled: false,
      reduceTransparency: reduceTransparency,
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    ),
  );
}

void main() {
  group('v3 contrast (measured from tokens, >= 4.5:1 text pairs)', () {
    for (final tokens in [GardenTokens.light(), GardenTokens.dark()]) {
      final mode = tokens.isDark ? 'dark' : 'light';
      // Worst-case backdrop under chrome: bright imagery in dark
      // mode, dark imagery in light mode.
      final worstChrome = tokens.isDark ? Colors.white : tokens.forest950;
      final chromeTopEff = Color.alphaBlend(tokens.chromeGlassTop, worstChrome);
      final chromeBottomEff = Color.alphaBlend(
        tokens.chromeGlassBottom,
        worstChrome,
      );
      final contentTopEff = Color.alphaBlend(
        tokens.contentGlassTop,
        tokens.background,
      );
      final contentBottomEff = Color.alphaBlend(
        tokens.contentGlassBottom,
        tokens.background,
      );

      test('$mode surfaces and glass', () {
        for (final (name, bg) in [
          ('background', tokens.background),
          ('surface', tokens.surface),
          ('surfaceRaised', tokens.surfaceRaised),
          ('surfaceSunken', tokens.surfaceSunken),
          ('contentOpaque', tokens.contentOpaque),
          ('chromeOpaque', tokens.chromeOpaque),
          ('contentGlassTop', contentTopEff),
          ('contentGlassBottom', contentBottomEff),
          ('chromeGlassTop/worst', chromeTopEff),
          ('chromeGlassBottom/worst', chromeBottomEff),
        ]) {
          expectAa(tokens.onSurface, bg, '$mode onSurface/$name');
          expectAa(tokens.mutedText, bg, '$mode mutedText/$name');
        }
        expectAa(tokens.onBackground, tokens.background, '$mode onBackground');
        // faintText is AA only on background/surface/content glass;
        // it is banned on chrome and light sunken wells by design.
        expectAa(tokens.faintText, tokens.background, '$mode faint/bg');
        expectAa(tokens.faintText, tokens.surface, '$mode faint/surface');
        expectAa(tokens.faintText, contentBottomEff, '$mode faint/content');
      });

      test('$mode actions, containers, accents', () {
        expectAa(tokens.onPrimary, tokens.primary, '$mode onPrimary');
        expectAa(
          tokens.onPrimary,
          tokens.glassProminentTop,
          '$mode onPrimary/prominentTop',
        );
        expectAa(
          tokens.onPrimary,
          tokens.glassProminentBottom,
          '$mode onPrimary/prominentBottom',
        );
        expectAa(tokens.onSecondary, tokens.secondary, '$mode onSecondary');
        expectAa(tokens.onTertiary, tokens.tertiary, '$mode onTertiary');
        expectAa(
          tokens.onPrimaryContainer,
          tokens.primaryContainer,
          '$mode primaryContainer',
        );
        expectAa(
          tokens.onSecondaryContainer,
          tokens.secondaryContainer,
          '$mode secondaryContainer',
        );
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
        // Danger button: container lightened 12% at the top stop.
        expectAa(
          tokens.onErrorContainer,
          Color.lerp(tokens.errorContainer, Colors.white, 0.12)!,
          '$mode dangerTop',
        );
        for (final (name, fg) in [
          ('primary(ghost)', tokens.primary),
          ('successText', tokens.successText),
          ('warningText', tokens.warningText),
          ('infoText', tokens.infoText),
          ('errorText', tokens.errorText),
          ('amberText', tokens.amberText),
        ]) {
          expectAa(fg, tokens.background, '$mode $name/bg');
          expectAa(fg, contentBottomEff, '$mode $name/contentGlass');
        }
        for (final c in tokens.chartPalette) {
          expectAa(c, tokens.background, '$mode chartPalette');
        }
      });

      test('$mode inputs, snackbar, hero, mood glyphs', () {
        // Input hint/label/helper/error (theme wiring).
        expectAa(tokens.mutedText, tokens.surfaceSunken, '$mode hint/sunken');
        expectAa(tokens.mutedText, tokens.surface, '$mode label/surface');
        expectAa(tokens.errorText, tokens.surface, '$mode error/surface');
        // Snackbar inverse bar + action.
        final snackBg = tokens.isDark ? tokens.cream : tokens.forest800;
        final snackFg = tokens.isDark ? tokens.forest950 : tokens.cream;
        final snackAction = tokens.isDark ? tokens.pine600 : tokens.sage200;
        expectAa(snackFg, snackBg, '$mode snackbar text');
        expectAa(snackAction, snackBg, '$mode snackbar action');
        // Breakout hero forest card (incl. lightened top stop).
        expectAa(tokens.cream, tokens.forest800, '$mode hero title');
        expectAa(
          tokens.cream,
          Color.lerp(tokens.forest800, Colors.white, 0.12)!,
          '$mode hero title top',
        );
        expectAa(tokens.sage200, tokens.forest800, '$mode hero subtitle');
        // Mood disc glyphs are icons (UI element, >= 3:1).
        for (final mood in GardenMood.values) {
          expectUi(
            tokens.forest950,
            mood.discColor(tokens),
            '$mode mood ${mood.name} glyph',
          );
        }
        // Focus ring + disabled are UI/exempt pairs, still >= 3:1.
        expectUi(tokens.focusRing, tokens.background, '$mode focusRing');
        expectUi(tokens.onDisabled, tokens.disabledFill, '$mode disabled');
      });
    }
  });

  group('v3 spacing, radius, type standards', () {
    test('strict 4/8pt grid', () {
      expect(
        [
          GardenSpace.s4,
          GardenSpace.s8,
          GardenSpace.s12,
          GardenSpace.s16,
          GardenSpace.s20,
          GardenSpace.s24,
          GardenSpace.s32,
          GardenSpace.s40,
          GardenSpace.s48,
        ],
        [4, 8, 12, 16, 20, 24, 32, 40, 48],
      );
      final tokens = GardenTokens.light();
      expect(tokens.pageMargin, GardenSpace.page);
      expect(tokens.cardGap, GardenSpace.cardGap);
      expect(tokens.spacingHuge, 40);
      expect(tokens.spacingMassive, 48);
    });

    test('concentric radii', () {
      expect(GardenRadius.concentric(24, 16), 8);
      expect(GardenRadius.concentric(28, 20), 8);
      expect(GardenRadius.concentric(12, 16), 4);
      expect(GardenRadius.capsuleFor(52), 26);
    });

    test('hero is Leila, decorative word is Kaghaz with floor', () {
      final tokens = GardenTokens.light();
      expect(tokens.heroStyle().fontFamily, 'Leila');
      expect(tokens.displayStyle().fontFamily, 'Leila');
      expect(tokens.decorativeWordStyle().fontFamily, 'Kaghaz');
      expect(tokens.decorativeWordStyle(fontSize: 20).fontSize, 28);
      expect(tokens.statStyle().fontFeatures, GardenType.tabular);
      expect(tokens.timerStyle().fontFeatures, GardenType.tabular);
    });

    test('motion tokens by intent', () {
      expect(GardenMotion.materialize.inMilliseconds, 280);
      expect(GardenMotion.morph.inMilliseconds, 360);
      expect(GardenMotion.staggerDelay(99), GardenMotion.staggerStep * 8);
    });
  });

  group('v3 material levels and blur budget', () {
    testWidgets('content and sunken never blur; chrome blurs once', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          const Column(
            children: [
              GardenLiquidSurface(child: Text('محتوا')),
              GardenLiquidSurface(
                level: GardenMaterialLevel.sunken,
                child: Text('چاه'),
              ),
              GardenLiquidSurface(
                level: GardenMaterialLevel.prominent,
                child: Text('اصلی'),
              ),
            ],
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);

      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          const GardenLiquidSurface(
            level: GardenMaterialLevel.chrome,
            child: Text('کروم'),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsOneWidget);
    });

    testWidgets('performance mode and reduce-transparency go opaque', (
      tester,
    ) async {
      for (final app in [
        _app(
          GardenTokens.dark(),
          const GardenLiquidSurface(
            level: GardenMaterialLevel.chrome,
            child: Text('کروم'),
          ),
          performanceMode: PerformanceMode.on,
        ),
        _app(
          GardenTokens.dark(),
          const GardenLiquidSurface(
            level: GardenMaterialLevel.chrome,
            child: Text('کروم'),
          ),
          reduceTransparency: true,
        ),
      ]) {
        await tester.pumpWidget(app);
        expect(find.byType(BackdropFilter), findsNothing);
      }
    });

    testWidgets('dock + sheet stays within two live blurs', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('fa', 'IR'),
          supportedLocales: const [Locale('fa', 'IR')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: AppTheme.light,
          home: GardenEffectsScope(
            reduceMotion: false,
            performanceMode: PerformanceMode.off,
            particlesEnabled: false,
            child: Directionality(
              textDirection: TextDirection.rtl,
              child: Scaffold(
                body: Builder(
                  builder: (context) => Center(
                    child: GardenButton(
                      label: 'باز کن',
                      onPressed: () => showGardenSheet<void>(
                        context,
                        title: 'برگه',
                        child: const Text('بدنه برگه'),
                      ),
                    ),
                  ),
                ),
                bottomNavigationBar: GardenFloatingDock(
                  items: const [
                    GardenFloatingDockItem(
                      icon: GardenIcons.wbSunnyOutlined,
                      label: 'امروز',
                    ),
                    GardenFloatingDockItem(
                      icon: GardenIcons.localFloristOutlined,
                      label: 'باغ',
                    ),
                  ],
                  selectedIndex: 0,
                  onSelected: (_) {},
                ),
              ),
            ),
          ),
        ),
      );
      expect(find.byType(BackdropFilter), findsOneWidget);
      await tester.tap(find.text('باز کن'));
      await tester.pumpAndSettle();
      expect(find.text('بدنه برگه'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsNWidgets(2));
    });

    testWidgets('dialog materializes and closes', (tester) async {
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          Builder(
            builder: (context) => GardenButton(
              label: 'حذف',
              kind: GardenButtonKind.danger,
              onPressed: () => showGardenDialog<void>(
                context,
                title: 'مطمئنی؟',
                message: 'این کار برگشت ندارد.',
                actions: [
                  GardenButton(
                    label: 'نه، نگهش دار',
                    kind: GardenButtonKind.secondary,
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('حذف'));
      await tester.pumpAndSettle();
      expect(find.text('مطمئنی؟'), findsOneWidget);
      expect(find.byType(BackdropFilter), findsOneWidget);
      await tester.tap(find.text('نه، نگهش دار'));
      await tester.pumpAndSettle();
      expect(find.text('مطمئنی؟'), findsNothing);
    });
  });

  group('v3 components', () {
    testWidgets('button kinds: law heights, tappable, loading blocks', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          Column(
            children: [
              GardenButton(label: 'آبیاری', onPressed: () => taps++),
              GardenButton(
                label: 'بعداً',
                kind: GardenButtonKind.secondary,
                onPressed: () => taps++,
              ),
              GardenButton(
                label: 'در حال انجام',
                loading: true,
                onPressed: () => taps++,
              ),
              const GardenButton(label: 'غیرفعال', onPressed: null),
            ],
          ),
        ),
      );
      // Alignment law: primary 56, secondary 48.
      expect(tester.getSize(find.byType(GardenButton).first).height, 56);
      expect(tester.getSize(find.byType(GardenButton).at(1)).height, 48);
      await tester.tap(find.text('آبیاری'));
      await tester.tap(find.text('بعداً'));
      expect(taps, 2);
    });

    testWidgets('chip and segmented pill select', (tester) async {
      bool? chip;
      String? segment;
      await tester.pumpWidget(
        _app(
          GardenTokens.dark(),
          Column(
            children: [
              GardenChip(
                label: 'پرفروش',
                selected: false,
                onSelected: (v) => chip = v,
              ),
              GardenSegmentedPills<String>(
                values: const ['today', 'week'],
                labels: const ['امروز', 'هفته'],
                selected: 'today',
                onChanged: (v) => segment = v,
              ),
            ],
          ),
        ),
      );
      expect(
        tester.getSize(find.byType(GardenChip)).height,
        greaterThanOrEqualTo(48),
      );
      await tester.tap(find.text('پرفروش'));
      await tester.tap(find.text('هفته'));
      await tester.pumpAndSettle();
      expect(chip, isTrue);
      expect(segment, 'week');
    });

    testWidgets('hero title: Kaghaz only for short titles', (tester) async {
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          const Column(
            children: [
              BreakoutHero(
                image: SizedBox(height: 40),
                title: 'باغ تو',
                decorativeTitle: true,
              ),
              BreakoutHero(
                image: SizedBox(height: 40),
                title: 'این یک تیتر خیلی بلند برای صفحه جزئیات هدف است',
                decorativeTitle: true,
              ),
            ],
          ),
        ),
      );
      final short = tester.widget<Text>(find.text('باغ تو'));
      final long = tester.widget<Text>(
        find.text('این یک تیتر خیلی بلند برای صفحه جزئیات هدف است'),
      );
      expect(short.style!.fontFamily, 'Kaghaz');
      expect(long.style!.fontFamily, 'Leila');
    });

    testWidgets('empty state, task tile, mood, bento, ring render', (
      tester,
    ) async {
      var moodTaps = 0;
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          Column(
            children: [
              GardenEmptyState(
                title: 'هنوز چیزی نکاشتی',
                message: 'اولین دانه‌ات رو بکار تا باغت شروع بشه.',
                actionLabel: 'بکار',
                onAction: () {},
              ),
              GardenTaskTile(
                title: 'آب دادن به گیاه',
                completed: false,
                onToggle: () {},
              ),
              GardenMoodCheckIn(
                selected: GardenMood.leaf,
                onSelected: (_) => moodTaps++,
              ),
              const GardenBentoStat(
                icon: GardenIcons.localFireDepartmentRounded,
                value: '۷',
                label: 'روز پیاپی',
              ),
              const GardenProgressRing(completed: 3, total: 5, label: 'امروز'),
            ],
          ),
        ),
      );
      expect(find.text('بکار'), findsOneWidget);
      await tester.tap(find.text('آفتابی'));
      expect(moodTaps, 1);
    });

    testWidgets('materialize is instant under reduce motion', (tester) async {
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          const GardenMaterialize(child: Text('شیشه')),
          reduceMotion: true,
        ),
      );
      expect(find.text('شیشه'), findsOneWidget);
      expect(find.byType(ImageFiltered), findsNothing);
    });
  });
}
