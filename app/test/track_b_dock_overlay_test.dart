import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/quit/quit_logic.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/quit/quit_detail_page.dart';
import 'package:personal_life_os/features/quit/quit_repository.dart';
import 'package:personal_life_os/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Track B (2026-12-12): the bottom navigation FLOATS OVER the
/// page. These tests pin the contract:
/// * no Scaffold.bottomNavigationBar strip is reserved;
/// * the scrollable body runs full-height underneath the dock;
/// * the last row can scroll clear of the capsule (clearance);
/// * FABs float above the capsule, not behind it;
/// * quit-detail care tiles use the responsive 2+1 grid on a
///   390dp phone instead of three squeezed columns;
/// * main pages survive 200% text without overflow exceptions.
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

void _mobileViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1170, 2532);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

/// Golden viewport matching the existing page goldens: 390x844
/// logical at DPR 1, so the PNGs are 390x844 like their siblings.
void _goldenViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

Future<AppDatabase> _pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({'onboarding_seen': true});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await db.ensureReady();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(
          SettingsRepository(prefs),
        ),
        appDatabaseProvider.overrideWithValue(db),
      ],
      child: const LifeOsApp(),
    ),
  );
  await tester.pumpAndSettle();
  return db;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(_loadFonts);

  testWidgets('dock floats over content: no reserved strip, body '
      'full-height underneath', (tester) async {
    _mobileViewport(tester);
    await _pumpApp(tester);

    // No bottomNavigationBar anywhere in the shell.
    final scaffolds = tester.widgetList<Scaffold>(find.byType(Scaffold));
    expect(
      scaffolds.every((s) => s.bottomNavigationBar == null),
      isTrue,
      reason: 'the dock must overlay the body, not reserve a strip',
    );

    final dock = find.byType(GardenFloatingDock);
    expect(dock, findsOneWidget);
    final dockRect = tester.getRect(dock);
    // Capsule hugs the bottom (its own margin + gesture inset).
    expect(dockRect.bottom, greaterThan(844 - 40));
    expect(dockRect.bottom, lessThanOrEqualTo(844));

    // The Today scrollable runs underneath the dock: its
    // viewport bottom is the screen bottom, well below the
    // dock's top edge — content scrolls under the capsule.
    final list = find.byKey(const ValueKey('today-list'));
    expect(list, findsOneWidget);
    final listRect = tester.getRect(list);
    expect(listRect.bottom, greaterThan(dockRect.top + 40));
    expect(listRect.bottom, closeTo(844, 1));
  });

  testWidgets('tasks page has no page FAB stacked over the dock +', (
    tester,
  ) async {
    _mobileViewport(tester);
    await _pumpApp(tester);

    // برنامه tab -> وظایف child page. Scope to the dock: the
    // superapp switcher chip carries the same label.
    await tester.tap(
      find.descendant(
        of: find.byType(GardenFloatingDock),
        matching: find.bySemanticsLabel('برنامه'),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('وظایف').first);
    await tester.pumpAndSettle();

    // v6 defect fix: the dock's big «+» already lands here, so
    // the page must not stack a second black «+» circle above
    // it. Adding stays reachable via the in-flow quick-add bar.
    expect(find.byTooltip('وظیفه جدید'), findsNothing);
    expect(find.bySemanticsLabel('افزودن سریع'), findsOneWidget);
    expect(find.byType(TextField), findsWidgets);
  });

  testWidgets('golden: content visible under the floating dock', (
    tester,
  ) async {
    _goldenViewport(tester);
    // Synthetic scene using the real dock + the shell's overlay
    // geometry: full-height gradient, cards scrolling under the
    // glass capsule, clearance padding at the end of the list.
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        locale: const Locale('fa', 'IR'),
        supportedLocales: const [Locale('fa', 'IR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: GardenEffectsScope(
          reduceMotion: true,
          performanceMode: PerformanceMode.off,
          particlesEnabled: false,
          child: Builder(
            builder: (context) {
              final tokens = context.garden;
              return Scaffold(
                body: Stack(
                  children: [
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [tokens.mist50, tokens.sage200],
                          ),
                        ),
                      ),
                    ),
                    ListView.builder(
                      padding: EdgeInsets.fromLTRB(
                        tokens.pageMargin,
                        tokens.spacingXl,
                        tokens.pageMargin,
                        tokens.spacingXl + gardenDockClearance(context),
                      ),
                      itemCount: 12,
                      itemBuilder: (context, i) => Padding(
                        padding: EdgeInsets.only(bottom: tokens.cardGap),
                        child: GardenGlassCard(
                          child: Row(
                            children: [
                              GardenIcon(
                                GardenIcons.ecoOutlined,
                                color: tokens.successText,
                              ),
                              SizedBox(width: tokens.spacingMd),
                              Text('کارت باغ شماره ${i + 1}'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: GardenFloatingDock(
                        items: const [
                          GardenFloatingDockItem(
                            icon: GardenIcons.sunrise,
                            selectedIcon: GardenIcons.sunriseFilled,
                            label: 'امروز',
                          ),
                          GardenFloatingDockItem(
                            icon: GardenIcons.plan,
                            selectedIcon: GardenIcons.planFilled,
                            label: 'برنامه',
                          ),
                          GardenFloatingDockItem(
                            icon: GardenIcons.sprout,
                            selectedIcon: GardenIcons.sproutFilled,
                            label: 'رشد',
                          ),
                          GardenFloatingDockItem(
                            icon: GardenIcons.heartPulse,
                            selectedIcon: GardenIcons.heartPulseFilled,
                            label: 'سلامت',
                          ),
                          GardenFloatingDockItem(
                            icon: GardenIcons.personOutlined,
                            selectedIcon: GardenIcons.person,
                            label: 'من',
                          ),
                        ],
                        selectedIndex: 0,
                        onSelected: (_) {},
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Scroll mid-list so a card sits underneath the capsule
    // (visible frosted through the glass and around its edges).
    final scrollable = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(ListView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    scrollable.position.jumpTo(110);
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        'design_system/goldens/garden_dock_overlay_light_rtl.png',
      ),
    );
  });

  testWidgets('quit detail care tiles: 2+1 grid on 390dp, golden', (
    tester,
  ) async {
    _goldenViewport(tester);
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.ensureReady();
    final repo = QuitRepository(db);
    await repo.setDiscreet(false);
    // Fixed clock: the live timer's seconds must not flake the golden.
    final fixedNow = DateTime(2026, 12, 12, 10);
    final quit = await repo.createQuit(
      title: 'سیگار',
      type: QuitType.substance,
      startAt: fixedNow.subtract(const Duration(days: 45)),
      costPerDay: 50000,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            SettingsRepository(prefs),
          ),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          locale: const Locale('fa', 'IR'),
          supportedLocales: const [Locale('fa', 'IR')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: GardenEffectsScope(
            reduceMotion: true,
            performanceMode: PerformanceMode.on,
            particlesEnabled: false,
            child: QuitDetailPage(quitId: quit.id, now: fixedNow),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    // Clay asset images decode on the real event loop; without a
    // runAsync window the hero shield/flame race the golden capture
    // (present in one run, absent in the next — 0.93% pixel flake).
    // Same window the page-golden harness uses.
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 800)),
    );
    await tester.pumpAndSettle();

    // v6: care tiles are StatFacts in BigCards (was GardenBentoStat).
    final tiles = find.byType(StatFact);
    expect(tiles, findsNWidgets(3));
    final first = tester.getRect(tiles.at(0));
    final second = tester.getRect(tiles.at(1));
    final third = tester.getRect(tiles.at(2));
    // 2+1: first two side by side, savings full-width below.
    expect(first.top, closeTo(second.top, 1));
    expect(third.top, greaterThan(first.bottom));
    expect(third.width, greaterThan(first.width * 1.5));
    // No tile is squeezed below a readable width.
    expect(first.width, greaterThan(140));

    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile(
        'design_system/goldens/garden_quit_detail_light_rtl.png',
      ),
    );
  });

  testWidgets('main tabs survive 200% text without overflow', (
    tester,
  ) async {
    _mobileViewport(tester);
    tester.platformDispatcher.textScaleFactorTestValue = 2.0;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _pumpApp(tester);

    for (final label in ['امروز', 'برنامه', 'رشد', 'سلامت', 'من']) {
      await tester.tap(
        find.descendant(
          of: find.byType(GardenFloatingDock),
          matching: find.bySemanticsLabel(label),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.takeException(),
        isNull,
        reason: 'tab $label overflowed at 200% text',
      );
    }
  });
}
