import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';

/// Widget tests for the Living Garden component library: semantics,
/// taps, swipes, effect gating and large-text behaviour.
Widget _harness(
  Widget child, {
  Brightness brightness = Brightness.light,
  TextDirection direction = TextDirection.rtl,
  double textScale = 1,
  bool reduceMotion = false,
  PerformanceMode performanceMode = PerformanceMode.off,
  bool particlesEnabled = true,
}) {
  final tokens = brightness == Brightness.dark
      ? GardenTokens.dark()
      : GardenTokens.light();
  return MaterialApp(
    locale: const Locale('fa', 'IR'),
    supportedLocales: const [Locale('fa', 'IR')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    theme: ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamily: tokens.bodyFontFamily,
      extensions: [tokens],
    ),
    home: GardenEffectsScope(
      reduceMotion: reduceMotion,
      performanceMode: performanceMode,
      particlesEnabled: particlesEnabled,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(
            textDirection: direction,
            child: Scaffold(
              backgroundColor: tokens.background,
              body: SingleChildScrollView(
                padding: EdgeInsets.all(tokens.pageMargin),
                child: child,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  group('GardenGlassCard', () {
    testWidgets('tap fires and semantics announce a labelled button', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        _harness(
          GardenGlassCard(
            semanticLabel: 'کارت نمونه',
            onTap: () => taps++,
            child: const Text('محتوا'),
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('کارت نمونه')),
        matchesSemantics(
          label: 'کارت نمونه',
          isButton: true,
          hasTapAction: true,
        ),
      );
      await tester.tap(find.text('محتوا'));
      expect(taps, 1);
      handle.dispose();
    });

    testWidgets('fake glass by default: no BackdropFilter', (tester) async {
      await tester.pumpWidget(
        _harness(const GardenGlassCard(child: Text('شیشه'))),
      );
      expect(find.byType(BackdropFilter), findsNothing);
    });

    testWidgets('liveBlur honoured only when effects allow it', (tester) async {
      await tester.pumpWidget(
        _harness(const GardenGlassCard(liveBlur: true, child: Text('شیشه'))),
      );
      expect(find.byType(BackdropFilter), findsOneWidget);

      await tester.pumpWidget(
        _harness(
          const GardenGlassCard(liveBlur: true, child: Text('شیشه')),
          performanceMode: PerformanceMode.on,
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('GardenFloatingDock', () {
    const items = [
      GardenFloatingDockItem(icon: GardenIcons.wbSunnyOutlined, label: 'امروز'),
      GardenFloatingDockItem(
        icon: GardenIcons.calendarMonthOutlined,
        label: 'برنامه',
      ),
      GardenFloatingDockItem(
        icon: GardenIcons.localFloristOutlined,
        label: 'باغ',
      ),
      GardenFloatingDockItem(
        icon: GardenIcons.favoriteOutlineRounded,
        label: 'سلامت',
      ),
      GardenFloatingDockItem(
        icon: GardenIcons.personOutlineRounded,
        label: 'من',
      ),
    ];

    testWidgets('icon-only dock: selected semantics, no visible labels', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      int? selected;
      await tester.pumpWidget(
        _harness(
          GardenFloatingDock(
            items: items,
            selectedIndex: 2,
            onSelected: (index) => selected = index,
          ),
        ),
      );
      await tester.pumpAndSettle();
      // v5 APPBRAINY: icon-only dock; labels are semantics only.
      expect(find.text('باغ'), findsNothing);
      expect(find.text('امروز'), findsNothing);
      expect(
        tester.getSemantics(find.bySemanticsLabel('باغ')),
        matchesSemantics(
          label: 'باغ',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('امروز')),
        matchesSemantics(
          label: 'امروز',
          isButton: true,
          hasSelectedState: true,
          isSelected: false,
          hasTapAction: true,
        ),
      );

      await tester.tap(find.bySemanticsLabel('سلامت'));
      await tester.pumpAndSettle();
      expect(selected, 3);
      handle.dispose();
    });

    testWidgets('performance mode removes the live blur layer', (tester) async {
      await tester.pumpWidget(
        _harness(
          GardenFloatingDock(
            items: items,
            selectedIndex: 0,
            onSelected: (_) {},
          ),
          performanceMode: PerformanceMode.on,
        ),
      );
      expect(find.byType(BackdropFilter), findsNothing);
    });
  });

  group('GardenSegmentedPills', () {
    testWidgets('tap changes selection with selected semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      String? changed;
      await tester.pumpWidget(
        _harness(
          GardenSegmentedPills<String>(
            values: const ['today', 'upcoming', 'done'],
            labels: const ['امروز', 'پیش رو', 'انجام‌شده'],
            selected: 'today',
            onChanged: (value) => changed = value,
          ),
        ),
      );
      expect(
        tester.getSemantics(find.bySemanticsLabel('امروز')),
        matchesSemantics(
          label: 'امروز',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );
      // Segments are at least 48dp tall.
      expect(tester.getSize(find.text('امروز')).height, lessThanOrEqualTo(48));
      // v3: the pill slides under the labels; the segment target
      // is the InkWell (was an AnimatedContainer in v2).
      final segment = tester.getSize(
        find.ancestor(of: find.text('امروز'), matching: find.byType(InkWell)),
      );
      expect(segment.height, greaterThanOrEqualTo(48));

      await tester.tap(find.text('پیش رو'));
      await tester.pumpAndSettle();
      expect(changed, 'upcoming');
      handle.dispose();
    });
  });

  group('GardenMoodCheckIn', () {
    testWidgets('five Persian moods, tap selects, semantics selected', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      GardenMood? picked;
      await tester.pumpWidget(
        _harness(
          GardenMoodCheckIn(
            selected: GardenMood.leaf,
            onSelected: (mood) => picked = mood,
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final label in ['آفتابی', 'آرام', 'ابری', 'بارانی', 'طوفانی']) {
        expect(find.text(label), findsOneWidget);
      }
      expect(
        tester.getSemantics(find.bySemanticsLabel('حال آرام')),
        matchesSemantics(
          label: 'حال آرام',
          isButton: true,
          hasSelectedState: true,
          isSelected: true,
          hasTapAction: true,
        ),
      );

      await tester.tap(find.text('بارانی'));
      await tester.pumpAndSettle();
      expect(picked, GardenMood.rain);
      handle.dispose();
    });

    testWidgets('mood icon renders for every mood', (tester) async {
      await tester.pumpWidget(
        _harness(
          Row(
            children: [
              for (final mood in GardenMood.values)
                GardenMoodIcon(mood: mood, semanticLabel: mood.label),
            ],
          ),
        ),
      );
      expect(find.byType(GardenMoodIcon), findsNWidgets(5));
      expect(tester.takeException(), isNull);
    });
  });

  group('GardenTaskTile', () {
    testWidgets('tap toggles; checked semantics reflect completion', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      var toggles = 0;
      await tester.pumpWidget(
        _harness(
          GardenTaskTile(
            title: 'آبیاری گیاهان',
            subtitle: 'ساعت ۸ صبح',
            completed: true,
            onToggle: () => toggles++,
          ),
        ),
      );
      expect(
        tester.getSemantics(
          find.bySemanticsLabel('آبیاری گیاهان، ساعت ۸ صبح، انجام شده'),
        ),
        matchesSemantics(
          label: 'آبیاری گیاهان، ساعت ۸ صبح، انجام شده',
          isButton: true,
          hasCheckedState: true,
          isChecked: true,
          hasTapAction: true,
        ),
      );
      await tester.tap(find.text('آبیاری گیاهان'));
      expect(toggles, 1);
      handle.dispose();
    });

    testWidgets('swipe defers/deletes via callbacks and never self-removes', (
      tester,
    ) async {
      var deferred = 0;
      var deleted = 0;
      await tester.pumpWidget(
        _harness(
          GardenTaskTile(
            title: 'پیاده‌روی',
            completed: false,
            onToggle: () {},
            onDefer: () => deferred++,
            onDelete: () => deleted++,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // RTL: start-to-end is a right-to-left drag (defer).
      await tester.drag(find.byType(GardenTaskTile), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(deferred, 1);
      expect(find.text('پیاده‌روی'), findsOneWidget);

      // End-to-start drag deletes (intent only; caller owns Undo).
      await tester.drag(find.byType(GardenTaskTile), const Offset(500, 0));
      await tester.pumpAndSettle();
      expect(deleted, 1);
      expect(find.text('پیاده‌روی'), findsOneWidget);
    });

    testWidgets('null swipe callbacks disable swiping; item is kept', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(const GardenTaskTile(title: 'خواندن کتاب', completed: false)),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Dismissible), findsNothing);
      await tester.drag(find.byType(GardenTaskTile), const Offset(-500, 0));
      await tester.pumpAndSettle();
      expect(find.text('خواندن کتاب'), findsOneWidget);
    });
  });

  group('charts and ring', () {
    testWidgets('progress ring shows Persian fraction and semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _harness(
          const GardenProgressRing(completed: 3, total: 5, label: 'کارها'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('۳/۵'), findsOneWidget);
      expect(find.bySemanticsLabel('کارها، ۳ از ۵'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('capsule chart announces a Saturday-first summary', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _harness(
          const GardenCapsuleBarChart(
            values: [0.4, 0.65, 0.55, 0.8, 0.7, 0.95, 0.6],
            labels: [
              'شنبه',
              'یکشنبه',
              'دوشنبه',
              'سه‌شنبه',
              'چهارشنبه',
              'پنجشنبه',
              'جمعه',
            ],
            highlightedIndex: 5,
          ),
        ),
      );
      await tester.pumpAndSettle();
      final semantics = tester.getSemantics(find.byType(GardenCapsuleBarChart));
      expect(semantics.label, contains('شنبه ۴۰٪'));
      expect(semantics.label, contains('پنجشنبه ۹۵٪ (امروز)'));
      handle.dispose();
    });

    testWidgets(
      'chart accepts caller-ordered localized labels (rolling windows '
      'need not start Saturday) but rejects malformed data',
      (tester) async {
        // Localized labels are caller-supplied Saturday-first for a
        // calendar week, but rolling 7-day windows (focus/nutrition)
        // legitimately start on another weekday, so no single-language
        // first-label assert can exist (garden_charts _validateChart).
        await tester.pumpWidget(
          _harness(
            const GardenSoftAreaChart(
              values: [0.1, 0.2, 0.3, 0.4, 0.5, 0.6, 0.7],
              labels: [
                'دوشنبه',
                'سه‌شنبه',
                'چهارشنبه',
                'پنجشنبه',
                'جمعه',
                'شنبه',
                'یکشنبه',
              ],
            ),
          ),
        );
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(
          _harness(
            const GardenSoftAreaChart(
              values: [0.1, 1.2],
              labels: ['شنبه', 'یکشنبه'],
            ),
          ),
        );
        expect(tester.takeException(), isAssertionError);
      },
    );
  });

  group('hero, empty state, quote, bento, tag', () {
    testWidgets('breakout hero shows tag/title and taps', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _harness(
          BreakoutHero(
            image: const SizedBox.expand(),
            title: 'هدف: دویدن در جنگل',
            subtitle: 'مسیر سنگفرش',
            tag: 'هدف',
            onTap: () => taps++,
          ),
        ),
      );
      expect(find.text('هدف: دویدن در جنگل'), findsOneWidget);
      expect(find.text('هدف'), findsOneWidget);
      await tester.tap(find.byType(BreakoutHero));
      expect(taps, 1);
    });

    testWidgets('empty state CTA fires', (tester) async {
      var actions = 0;
      await tester.pumpWidget(
        _harness(
          GardenEmptyState(
            title: 'هنوز چیزی کاشته نشده',
            message: 'اولین بذر را بکار.',
            actionLabel: 'کاشتن',
            onAction: () => actions++,
          ),
        ),
      );
      await tester.tap(find.text('کاشتن'));
      expect(actions, 1);
    });

    testWidgets('quote, bento and pill tag render with semantics', (
      tester,
    ) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(
        _harness(
          const Column(
            children: [
              GardenQuoteCard(quote: 'باغ هر روز برگ تازه باز می‌کند.'),
              GardenBentoStat(
                icon: GardenIcons.localFireDepartmentOutlined,
                value: '۱۲',
                label: 'روز پیوستگی',
                status: 'ادامه بده',
              ),
              GardenPillTag(label: 'طبیعت'),
            ],
          ),
        ),
      );
      expect(find.text('باغ هر روز برگ تازه باز می‌کند.'), findsOneWidget);
      expect(
        find.bySemanticsLabel('روز پیوستگی، ۱۲، ادامه بده'),
        findsOneWidget,
      );
      expect(find.text('طبیعت'), findsOneWidget);
      handle.dispose();
    });

    testWidgets('onDark pill tag carries dark forest glass in light theme', (
      tester,
    ) async {
      // Regression: sage text on the light theme's near-white
      // content glass was white-on-light on dark scenes.
      final tokens = GardenTokens.light();
      await tester.pumpWidget(
        _harness(
          GardenPillTag(
            label: 'غروب',
            icon: GardenIcons.wbTwilight,
            color: tokens.sage200,
            onDark: true,
          ),
        ),
      );
      final box = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(GardenPillTag),
          matching: find.byType(DecoratedBox),
        ),
      );
      final decoration = box.decoration as BoxDecoration;
      final gradient = decoration.gradient! as LinearGradient;
      expect(gradient.colors.first, tokens.forest800.withValues(alpha: 0.88));
      expect(gradient.colors.last, tokens.forest950.withValues(alpha: 0.94));
      final text = tester.widget<Text>(find.text('غروب'));
      expect(text.style!.color, tokens.sage200);
    });
  });

  group('directional icon and particles', () {
    testWidgets('directional icon mirrors in RTL only when asked', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          const Column(
            children: [
              // No mirror flag on the glyph: the widget flips it
              // in RTL with a Transform.
              GardenDirectionalIcon(icon: GardenIcons.showChartRounded),
              GardenDirectionalIcon(
                icon: GardenIcons.checkRounded,
                mirror: false,
              ),
              // Mirror-flagged glyph: GardenIcon flips it in the
              // painter, the widget must not flip it a second time.
              GardenDirectionalIcon(icon: GardenIcons.arrowBackRounded),
            ],
          ),
        ),
      );
      final transforms = find.descendant(
        of: find.byType(GardenDirectionalIcon),
        matching: find.byType(Transform),
      );
      // One Transform from the widget (show_chart); arrow_back
      // mirrors inside the GardenIcon painter (no Transform) and
      // the checkmark is untouched.
      expect(transforms, findsOneWidget);
      expect(GardenIcons.arrowBackRounded.mirror, isTrue);

      await tester.pumpWidget(
        _harness(
          const GardenDirectionalIcon(icon: GardenIcons.arrowBackRounded),
          direction: TextDirection.ltr,
        ),
      );
      expect(
        find.descendant(
          of: find.byType(GardenDirectionalIcon),
          matching: find.byType(Transform),
        ),
        findsNothing,
      );
    });

    testWidgets('particles render only when effects allow them', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(const SizedBox(height: 200, child: GardenParticles())),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.descendant(
          of: find.byType(GardenParticles),
          matching: find.byType(CustomPaint),
        ),
        findsOneWidget,
      );

      await tester.pumpWidget(
        _harness(
          const SizedBox(height: 200, child: GardenParticles()),
          performanceMode: PerformanceMode.on,
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(
        find.descendant(
          of: find.byType(GardenParticles),
          matching: find.byType(CustomPaint),
        ),
        findsNothing,
      );
    });
  });

  group('large text and reduce motion', () {
    testWidgets('200% text: segmented + mood + dock do not overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _harness(
          Column(
            children: [
              GardenSegmentedPills<String>(
                values: const ['today', 'upcoming', 'done'],
                labels: const ['امروز', 'پیش رو', 'انجام‌شده'],
                selected: 'today',
                onChanged: (_) {},
              ),
              GardenMoodCheckIn(selected: GardenMood.sun, onSelected: (_) {}),
              GardenFloatingDock(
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
            ],
          ),
          textScale: 2,
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });

    testWidgets('reduce motion settles animations instantly', (tester) async {
      await tester.pumpWidget(
        _harness(
          const GardenProgressRing(completed: 4, total: 5, label: 'کارها'),
          reduceMotion: true,
        ),
      );
      // One frame is enough; nothing is left animating.
      await tester.pump();
      expect(find.text('۴/۵'), findsOneWidget);
      expect(tester.hasRunningAnimations, isFalse);
    });
  });
}
