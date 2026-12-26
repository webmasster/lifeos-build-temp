import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';

/// Design-system v6 «Iconly style»: measured contrast locks,
/// component behaviour, animated-icon moments, dock quick-add /
/// avatar / badge, and light+dark goldens for components, dock
/// and icon outline/filled states.

double _contrast(Color fg, Color bg) {
  double lum(Color c) {
    double f(double v) => v <= 0.03928
        ? v / 12.92
        : math.pow((v + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * f(c.r) + 0.7152 * f(c.g) + 0.0722 * f(c.b);
  }

  final a = lum(fg);
  final b = lum(bg);
  return (math.max(a, b) + 0.05) / (math.min(a, b) + 0.05);
}

void _expectAa(String name, Color fg, Color bg) {
  expect(
    _contrast(fg, bg),
    greaterThanOrEqualTo(4.5),
    reason: '$name must be >= 4.5:1, was ${_contrast(fg, bg)}',
  );
}

Widget _app(GardenTokens tokens, Widget child, {bool reduceMotion = false}) {
  return MaterialApp(
    locale: const Locale('fa', 'IR'),
    supportedLocales: const [Locale('fa', 'IR')],
    localizationsDelegates: const [
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      useMaterial3: true,
      brightness: tokens.brightness,
      fontFamily: tokens.bodyFontFamily,
      extensions: [tokens],
    ),
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reduceMotion),
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(backgroundColor: tokens.background, body: child),
        ),
      ),
    ),
  );
}

Future<void> _loadFonts() async {
  final loader = FontLoader('Pinar');
  var added = false;
  for (final path in [
    'assets/fonts/Pinar-Regular.ttf',
    'assets/fonts/Pinar-Medium.ttf',
    'assets/fonts/Pinar-SemiBold.ttf',
    'assets/fonts/Pinar-Bold.ttf',
  ]) {
    final file = File(path);
    if (file.existsSync()) {
      loader.addFont(
        file.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
      );
      added = true;
    }
  }
  if (added) await loader.load();
}

Widget _componentsScene(GardenTokens tokens) {
  return _app(
    tokens,
    SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MeshHero(
            eyebrow: 'مجموع امروز',
            segments: const ['خواب', 'فعالیت'],
            selectedSegment: 0,
            onSegmentChanged: (_) {},
            value: '۷ ساعت ۴۳',
            label: 'میانگین ۷ روز گذشته',
            semanticLabel: 'خواب امروز ۷ ساعت و ۴۳ دقیقه',
          ),
          const SizedBox(height: 16),
          BigCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const StatFact(
                  label: 'هدف خواب',
                  value: '۸ ساعت',
                  inCard: false,
                ),
                const SizedBox(height: 16),
                Text(
                  'کیفیت خواب',
                  style:
                      (tokens.isDark
                              ? GardenV6Tokens.dark()
                              : GardenV6Tokens.light())
                          .quietLabelStyle(tokens),
                ),
                const SizedBox(height: 8),
                const GradientProgressBar(value: 0.53),
                const SizedBox(height: 20),
                BlackPillButton(label: 'مشاهده گزارش خواب', onPressed: () {}),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              CategoryClayTile(
                label: 'سبزیجات',
                icon: GardenIcons.ecoOutlined,
                onTap: () {},
              ),
              CategoryClayTile(
                label: 'خواب',
                icon: GardenIcons.bedOutlined,
                badgeLabel: 'زیاد',
                selected: true,
                onTap: () {},
              ),
              CategoryClayTile(
                label: 'حال‌وهوا',
                icon: GardenIcons.faceOutlined,
                onTap: () {},
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget _dockScene(GardenTokens tokens) {
  return _app(
    tokens,
    Align(
      alignment: Alignment.bottomCenter,
      child: GardenFloatingDock(
        items: const [
          GardenFloatingDockItem(
            icon: GardenIcons.homeOutlined,
            selectedIcon: GardenIcons.homeFilled,
            label: 'امروز',
          ),
          GardenFloatingDockItem(
            icon: GardenIcons.calendarMonthOutlined,
            selectedIcon: GardenIcons.calendarFilled,
            label: 'برنامه',
            badgeCount: 22,
            badgeLabel: '۲۲ کار باز',
          ),
          GardenFloatingDockItem(
            icon: GardenIcons.emojiEventsOutlined,
            selectedIcon: GardenIcons.trophyFilled,
            label: 'دستاوردها',
          ),
          GardenFloatingDockItem(
            icon: GardenIcons.chatOutlined,
            selectedIcon: GardenIcons.chatFilled,
            label: 'گفتگو',
            badgeCount: 3,
            badgeLabel: '۳ پیام',
          ),
        ],
        selectedIndex: 0,
        onSelected: (_) {},
        onQuickAdd: () {},
        avatar: const ColoredBox(color: Color(0xFFB4703F)),
        onAvatarTap: () {},
      ),
    ),
  );
}

Widget _iconStatesScene(GardenTokens tokens) {
  const pairs = [
    (GardenIcons.homeOutlined, GardenIcons.homeFilled),
    (GardenIcons.calendarMonthOutlined, GardenIcons.calendarFilled),
    (GardenIcons.emojiEventsOutlined, GardenIcons.trophyFilled),
    (GardenIcons.chatOutlined, GardenIcons.chatFilled),
    (GardenIcons.moonOutlined, GardenIcons.moonFilled),
    (GardenIcons.bellOutlined, GardenIcons.bellFilled),
    (GardenIcons.bedOutlined, GardenIcons.bedFilled),
    (GardenIcons.faceOutlined, GardenIcons.faceFilled),
    (GardenIcons.sunrise, GardenIcons.sunriseFilled),
    (GardenIcons.sprout, GardenIcons.sproutFilled),
    (GardenIcons.heartPulse, GardenIcons.heartPulseFilled),
    (GardenIcons.personOutlined, GardenIcons.person),
  ];
  final v6 = tokens.isDark ? GardenV6Tokens.dark() : GardenV6Tokens.light();
  return _app(
    tokens,
    Container(
      color: v6.card,
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          for (final (outline, filled) in pairs)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                GardenIcon(outline, size: 36, color: v6.dockInactive),
                GardenIcon(filled, size: 36, color: v6.dockActive),
                AnimatedGardenIcon(
                  icon: outline,
                  filledIcon: filled,
                  active: true,
                  moment: GardenIconMoment.dock,
                  size: 36,
                  color: v6.dockInactive,
                  activeColor: v6.dockActive,
                ),
              ],
            ),
        ],
      ),
    ),
  );
}

void main() {
  group('v6 contrast (measured, >= 4.5:1 text pairs)', () {
    test('light', () {
      final v6 = GardenV6Tokens.light();
      _expectAa('onMesh/meshPeachDeep', v6.onMesh, v6.meshPeachDeep);
      _expectAa('onMesh/meshClay', v6.onMesh, v6.meshClay);
      _expectAa('onMesh/meshSageDeep', v6.onMesh, v6.meshSageDeep);
      _expectAa('onMesh/meshTeal', v6.onMesh, v6.meshTeal);
      _expectAa('onMeshQuiet/meshPeachDeep', v6.onMeshQuiet, v6.meshPeachDeep);
      _expectAa('onMeshQuiet/meshTeal', v6.onMeshQuiet, v6.meshTeal);
      _expectAa('onCard/card', v6.onCard, v6.card);
      _expectAa('quietText/card', v6.quietText, v6.card);
      _expectAa('faintText/card', v6.faintText, v6.card);
      _expectAa('onCta/cta', v6.onCta, v6.cta);
      _expectAa('onBadge/badge', v6.onBadge, v6.badge);
      _expectAa(
        'onSegmentActive/segmentActive',
        v6.onSegmentActive,
        v6.segmentActive,
      );
      _expectAa('onCard/segmentTrack', v6.onCard, v6.segmentTrack);
      _expectAa('dockActive/dock', v6.dockActive, v6.dock);
      _expectAa('dockInactive/dock', v6.dockInactive, v6.dock);
    });

    test('dark', () {
      final v6 = GardenV6Tokens.dark();
      _expectAa('onMesh/meshBase', v6.onMesh, v6.meshBase);
      _expectAa('onMeshQuiet/meshBase', v6.onMeshQuiet, v6.meshBase);
      _expectAa('onCard/card', v6.onCard, v6.card);
      _expectAa('quietText/card', v6.quietText, v6.card);
      _expectAa('faintText/card', v6.faintText, v6.card);
      _expectAa('onCta/cta (cream inversion)', v6.onCta, v6.cta);
      _expectAa('onBadge/badge', v6.onBadge, v6.badge);
      _expectAa(
        'onSegmentActive/segmentActive',
        v6.onSegmentActive,
        v6.segmentActive,
      );
      _expectAa('onCard/segmentTrack', v6.onCard, v6.segmentTrack);
      _expectAa('dockActive/dock', v6.dockActive, v6.dock);
      _expectAa('dockInactive/dock', v6.dockInactive, v6.dock);
    });

    test('shape law: card radius 32, dock/quick-add 64', () {
      expect(GardenV6Tokens.radiusCard, 32);
      expect(GardenV6Tokens.dockHeight, 64);
      expect(GardenV6Tokens.quickAddSize, 64);
      expect(GardenIcon.stroke, 2.1);
    });
  });

  group('v6 icon pairs (direct models)', () {
    test('outline/filled pairs exist and filled has a silhouette', () {
      const pairs = [
        (GardenIcons.homeOutlined, GardenIcons.homeFilled),
        (GardenIcons.calendarMonthOutlined, GardenIcons.calendarFilled),
        (GardenIcons.emojiEventsOutlined, GardenIcons.trophyFilled),
        (GardenIcons.chatOutlined, GardenIcons.chatFilled),
        (GardenIcons.moonOutlined, GardenIcons.moonFilled),
        (GardenIcons.bellOutlined, GardenIcons.bellFilled),
        (GardenIcons.bedOutlined, GardenIcons.bedFilled),
        (GardenIcons.faceOutlined, GardenIcons.faceFilled),
      ];
      for (final (outline, filled) in pairs) {
        expect(outline, isNot(same(filled)));
        expect(filled.fill, isNotNull, reason: filled.name);
        expect(GardenIcons.all, contains(filled), reason: filled.name);
      }
    });
  });

  group('v6 components', () {
    testWidgets('MeshHero segments + giant number semantics', (tester) async {
      var segment = 0;
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          MeshHero(
            eyebrow: 'مجموع امروز',
            segments: const ['خواب', 'فعالیت'],
            selectedSegment: segment,
            onSegmentChanged: (i) => segment = i,
            value: '۷ ساعت ۴۳',
            label: 'میانگین ۷ روز گذشته',
            semanticLabel: 'خواب امروز ۷ ساعت و ۴۳ دقیقه',
          ),
        ),
      );
      expect(find.text('۷ ساعت ۴۳'), findsOneWidget);
      expect(
        find.bySemanticsLabel('خواب امروز ۷ ساعت و ۴۳ دقیقه'),
        findsOneWidget,
      );
      await tester.tap(find.text('فعالیت'));
      expect(segment, 1);
    });

    testWidgets('BlackPillButton tap, loading, disabled', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          Column(
            children: [
              BlackPillButton(label: 'مشاهده گزارش', onPressed: () => taps++),
              const BlackPillButton(
                label: 'در حال بارگذاری',
                onPressed: null,
                loading: true,
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('مشاهده گزارش'));
      expect(taps, 1);
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(
        tester.getSize(find.byType(BlackPillButton).first).height,
        GardenV6Tokens.ctaHeight,
      );
    });

    testWidgets('GradientProgressBar announces Persian percent', (
      tester,
    ) async {
      await tester.pumpWidget(
        _app(GardenTokens.light(), const GradientProgressBar(value: 0.53)),
      );
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('پیشرفت ۵۳٪'), findsOneWidget);
    });

    testWidgets('SegmentedPillToggle on card switches', (tester) async {
      var selected = 'خواب';
      await tester.pumpWidget(
        _app(
          GardenTokens.dark(),
          StatefulBuilder(
            builder: (context, setState) => SegmentedPillToggle<String>(
              values: const ['خواب', 'فعالیت'],
              labels: const ['خواب', 'فعالیت'],
              selected: selected,
              onChanged: (v) => setState(() => selected = v),
            ),
          ),
        ),
      );
      await tester.tap(find.text('فعالیت'));
      await tester.pumpAndSettle();
      expect(selected, 'فعالیت');
    });

    testWidgets('CategoryClayTile + StatFact render and tap', (tester) async {
      var taps = 0;
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          Column(
            children: [
              CategoryClayTile(
                label: 'سبزیجات',
                icon: GardenIcons.ecoOutlined,
                badgeLabel: 'زیاد',
                onTap: () => taps++,
              ),
              const StatFact(
                label: 'هدف خواب',
                value: '۸ ساعت',
                caption: 'خواب عمیق ۱ ساعت و ۵۲ دقیقه',
              ),
            ],
          ),
        ),
      );
      await tester.tap(find.text('سبزیجات'));
      expect(taps, 1);
      expect(find.text('۸ ساعت'), findsOneWidget);
      expect(find.byType(BigCard), findsOneWidget);
    });
  });

  group('animated icons', () {
    testWidgets('active flip morphs and settles; trigger replays', (
      tester,
    ) async {
      Widget scene(bool active, Object trigger) => _app(
        GardenTokens.light(),
        AnimatedGardenIcon(
          icon: GardenIcons.homeOutlined,
          filledIcon: GardenIcons.homeFilled,
          active: active,
          moment: GardenIconMoment.dock,
          trigger: trigger,
          semanticLabel: 'خانه',
        ),
      );
      await tester.pumpWidget(scene(false, 0));
      await tester.pumpWidget(scene(true, 0));
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      await tester.pumpWidget(scene(true, 1));
      await tester.pump(const Duration(milliseconds: 120));
      await tester.pumpAndSettle();
      expect(find.bySemanticsLabel('خانه'), findsOneWidget);
    });

    testWidgets('check moment stroke-draws without error', (tester) async {
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          const AnimatedGardenIcon(
            icon: GardenIcons.check,
            active: false,
            moment: GardenIconMoment.check,
          ),
        ),
      );
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          const AnimatedGardenIcon(
            icon: GardenIcons.check,
            active: true,
            moment: GardenIconMoment.check,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
    });

    testWidgets('reduce-motion settles instantly', (tester) async {
      Widget scene(bool active) => _app(
        GardenTokens.light(),
        AnimatedGardenIcon(
          icon: GardenIcons.moonOutlined,
          filledIcon: GardenIcons.moonFilled,
          active: active,
          moment: GardenIconMoment.theme,
        ),
        reduceMotion: true,
      );
      await tester.pumpWidget(scene(false));
      await tester.pumpWidget(scene(true));
      // One frame after the flip the filled glyph is fully shown:
      // no crossfade is left running under reduce-motion.
      final opacities = tester
          .widgetList<Opacity>(
            find.descendant(
              of: find.byType(AnimatedGardenIcon),
              matching: find.byType(Opacity),
            ),
          )
          .map((o) => o.opacity)
          .toList();
      expect(opacities, contains(1.0));
      expect(opacities, contains(0.0));
    });

    testWidgets('badge pop on count change', (tester) async {
      Widget scene(int count) => _app(
        GardenTokens.light(),
        GardenBadgePop(count: count, child: Text('$count')),
      );
      await tester.pumpWidget(scene(2));
      await tester.pumpWidget(scene(3));
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
      await tester.pumpAndSettle();
      expect(find.text('3'), findsOneWidget);
    });

    test('moment durations stay in the 280-420ms law', () {
      for (final moment in GardenIconMoment.values) {
        final ms = GardenIconMotion.durationFor(moment).inMilliseconds;
        expect(ms, inInclusiveRange(280, 420), reason: '$moment');
      }
    });
  });

  group('v6 dock', () {
    testWidgets('quick-add, avatar, badge, icon-only tabs', (tester) async {
      var quickAdds = 0;
      var avatarTaps = 0;
      var selected = 0;
      await tester.pumpWidget(
        _app(
          GardenTokens.light(),
          Align(
            alignment: Alignment.bottomCenter,
            child: GardenFloatingDock(
              items: const [
                GardenFloatingDockItem(
                  icon: GardenIcons.homeOutlined,
                  selectedIcon: GardenIcons.homeFilled,
                  label: 'امروز',
                ),
                GardenFloatingDockItem(
                  icon: GardenIcons.chatOutlined,
                  selectedIcon: GardenIcons.chatFilled,
                  label: 'گفتگو',
                  badgeCount: 22,
                  badgeLabel: '۲۲ پیام خوانده‌نشده',
                ),
              ],
              selectedIndex: selected,
              onSelected: (i) => selected = i,
              onQuickAdd: () => quickAdds++,
              avatar: const ColoredBox(color: Color(0xFFB4703F)),
              onAvatarTap: () => avatarTaps++,
            ),
          ),
        ),
      );
      // Icon-only: tab labels are semantics, never visible text.
      expect(find.text('امروز'), findsNothing);
      expect(find.bySemanticsLabel('امروز'), findsOneWidget);
      expect(
        find.bySemanticsLabel('گفتگو، ۲۲ پیام خوانده‌نشده'),
        findsOneWidget,
      );
      expect(find.text('۹+'), findsOneWidget); // badge cap
      await tester.tap(find.bySemanticsLabel('افزودن سریع'));
      expect(quickAdds, 1);
      await tester.tap(find.bySemanticsLabel('حساب من'));
      expect(avatarTaps, 1);
      await tester.tap(find.bySemanticsLabel('گفتگو، ۲۲ پیام خوانده‌نشده'));
      expect(selected, 1);
      await tester.pumpAndSettle();
    });

    testWidgets('dock without quick-add/avatar keeps v5 shape', (tester) async {
      await tester.pumpWidget(
        _app(
          GardenTokens.dark(),
          GardenFloatingDock(
            items: const [
              GardenFloatingDockItem(
                icon: GardenIcons.sunrise,
                selectedIcon: GardenIcons.sunriseFilled,
                label: 'امروز',
              ),
              GardenFloatingDockItem(
                icon: GardenIcons.sprout,
                selectedIcon: GardenIcons.sproutFilled,
                label: 'باغ',
              ),
            ],
            selectedIndex: 0,
            onSelected: _noop,
          ),
        ),
      );
      expect(tester.takeException(), isNull);
    });
  });

  group('v6 goldens', () {
    setUpAll(_loadFonts);

    for (final (name, tokens) in [
      ('light', GardenTokens.light()),
      ('dark', GardenTokens.dark()),
    ]) {
      testWidgets('components $name', (tester) async {
        tester.view.physicalSize = const Size(780, 1688);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_componentsScene(tokens));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/garden_v6_components_$name.png'),
        );
      });

      testWidgets('dock $name', (tester) async {
        tester.view.physicalSize = const Size(780, 480);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_dockScene(tokens));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/garden_v6_dock_$name.png'),
        );
      });

      testWidgets('icon states $name', (tester) async {
        tester.view.physicalSize = const Size(780, 1400);
        tester.view.devicePixelRatio = 2;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(_iconStatesScene(tokens));
        await tester.pumpAndSettle();
        await expectLater(
          find.byType(MaterialApp),
          matchesGoldenFile('goldens/garden_v6_icon_states_$name.png'),
        );
      });
    }
  });
}

void _noop(int _) {}
