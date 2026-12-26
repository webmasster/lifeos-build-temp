import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';

/// Golden tests for representative Living Garden components in
/// light/dark, RTL and 200% text (DESIGN_SYSTEM.md 7).
///
/// Fonts: the bundled Pinar/Leila/Kaghaz/Vazirmatn TTFs are loaded
/// explicitly so Persian text renders with real glyphs instead of the
/// test fallback boxes. If a font file is missing the loader skips it
/// and the golden falls back (regenerate with --update-goldens after
/// restoring the asset).
Future<void> _loadFonts() async {
  Future<void> loadFamily(String family, List<String> paths) async {
    final loader = FontLoader(family);
    var added = false;
    for (final path in paths) {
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

  await loadFamily('Pinar', [
    'assets/fonts/Pinar-Regular.ttf',
    'assets/fonts/Pinar-Medium.ttf',
    'assets/fonts/Pinar-SemiBold.ttf',
    'assets/fonts/Pinar-Bold.ttf',
  ]);
  await loadFamily('Leila', [
    'assets/fonts/Leila-Light.ttf',
    'assets/fonts/Leila-Regular.ttf',
  ]);
  await loadFamily('Kaghaz', ['assets/fonts/KaghazAlef-Bold.ttf']);
  await loadFamily('Vazirmatn', [
    'assets/fonts/Vazirmatn-Regular.ttf',
    'assets/fonts/Vazirmatn-Bold.ttf',
  ]);
  // Material icon glyphs, from the SDK cache. The test binary lives
  // somewhere under cache/, so walk up until artifacts/ is found.
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    final candidate =
        '${dir.path}/artifacts/material_fonts/MaterialIcons-Regular.otf';
    if (File(candidate).existsSync()) {
      await loadFamily('MaterialIcons', [candidate]);
      break;
    }
    dir = dir.parent;
  }
}

Widget _scene(GardenTokens tokens, {double textScale = 1}) {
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
      textTheme: TextTheme(
        headlineMedium: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          height: 1.5,
          color: tokens.onSurface,
        ),
        headlineSmall: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.6,
          color: tokens.onSurface,
        ),
        titleLarge: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          height: 1.6,
          color: tokens.onSurface,
        ),
        bodyLarge: TextStyle(
          fontSize: 15,
          height: 1.7,
          color: tokens.onSurface,
        ),
        bodyMedium: TextStyle(
          fontSize: 15,
          height: 1.7,
          color: tokens.onSurface,
        ),
        bodySmall: TextStyle(
          fontSize: 12,
          height: 1.6,
          color: tokens.onSurface,
        ),
        labelLarge: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          height: 1.5,
          color: tokens.onSurface,
        ),
        labelMedium: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w500,
          height: 1.5,
          color: tokens.onSurface,
        ),
      ),
    ),
    home: GardenEffectsScope(
      reduceMotion: false,
      performanceMode: PerformanceMode.off,
      particlesEnabled: false,
      child: Builder(
        builder: (context) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: tokens.background,
              bottomNavigationBar: GardenFloatingDock(
                items: const [
                  GardenFloatingDockItem(
                    icon: GardenIcons.wbSunnyOutlined,
                    selectedIcon: GardenIcons.wbSunnyRounded,
                    label: 'امروز',
                  ),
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
                ],
                selectedIndex: 0,
                onSelected: (_) {},
              ),
              body: SingleChildScrollView(
                padding: EdgeInsets.all(tokens.pageMargin),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    GardenGlassCard(
                      elevation: GardenGlassElevation.raised,
                      child: Text(
                        'صبح بخیر، باغبان',
                        style: TextStyle(
                          fontFamily: tokens.displayFontFamily,
                          fontFamilyFallback: tokens.displayFontFamilyFallback,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                          height: 1.6,
                          color: tokens.onSurface,
                        ),
                      ),
                    ),
                    SizedBox(height: tokens.cardGap),
                    GardenGlassCard(
                      child: GardenMoodCheckIn(
                        selected: GardenMood.leaf,
                        onSelected: (_) {},
                      ),
                    ),
                    SizedBox(height: tokens.cardGap),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: GardenBentoStat(
                            icon: GardenIcons.localFireDepartmentOutlined,
                            value: '۱۲',
                            label: 'روز پیوستگی',
                            status: 'ادامه بده',
                            color: tokens.terracottaText,
                          ),
                        ),
                        SizedBox(width: tokens.cardGap),
                        GardenGlassCard(
                          child: GardenProgressRing(
                            completed: 3,
                            total: 5,
                            label: 'کارهای امروز',
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: tokens.cardGap),
                    GardenSegmentedPills<String>(
                      values: const ['today', 'upcoming', 'done'],
                      labels: const ['امروز', 'پیش رو', 'انجام‌شده'],
                      selected: 'today',
                      onChanged: (_) {},
                    ),
                    SizedBox(height: tokens.cardGap),
                    GardenTaskTile(
                      title: 'آبیاری گیاهان باغ',
                      subtitle: 'ساعت ۸ صبح',
                      completed: true,
                      onToggle: () {},
                      onDefer: () {},
                      onDelete: () {},
                    ),
                    SizedBox(height: tokens.cardGap),
                    GardenTaskTile(
                      title: 'پیاده‌روی کنار رودخانه',
                      subtitle: '۳۰ دقیقه',
                      completed: false,
                      onToggle: () {},
                      onDefer: () {},
                      onDelete: () {},
                    ),
                    SizedBox(height: tokens.cardGap),
                    const GardenGlassCard(
                      child: GardenCapsuleBarChart(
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
                    SizedBox(height: tokens.cardGap),
                    const GardenQuoteCard(
                      quote:
                          'باغ با هر روزِ کوچکِ مراقبت، '
                          'یک برگ تازه باز می‌کند.',
                      attribution: 'یادداشت باغبان',
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  Future<void> pumpScene(
    WidgetTester tester,
    GardenTokens tokens, {
    double textScale = 1,
    Size size = const Size(420, 1100),
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_scene(tokens, textScale: textScale));
    // Let entrance animations (ring, bars) settle deterministically.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('golden: components light RTL', (tester) async {
    await pumpScene(tester, GardenTokens.light());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/garden_components_light_rtl.png'),
    );
  });

  testWidgets('golden: components dark RTL', (tester) async {
    await pumpScene(tester, GardenTokens.dark());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/garden_components_dark_rtl.png'),
    );
  });

  testWidgets('golden: components light RTL 200% text', (tester) async {
    await pumpScene(
      tester,
      GardenTokens.light(),
      textScale: 2,
      size: const Size(420, 1600),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/garden_components_light_rtl_large_text.png'),
    );
  });
}
