import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('app boots and shows the Persian home shell', (tester) async {
    // Returning user: skip the first-run onboarding gate (P0-5).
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

    // Superapp navigation: the 800×600 viewport is the desktop
    // layout, so the sidebar mirrors the five tabs and carries
    // every destination (overview first, hubs + children +
    // goals + money/notes inner apps); the switcher toolbar
    // sits above the content with overview as its first chip.
    expect(find.text('نمای کلی'), findsWidgets);
    expect(find.text('پول'), findsWidgets);
    expect(find.text('امروز'), findsWidgets);
    expect(find.text('برنامه'), findsWidgets);
    expect(find.text('رشد'), findsWidgets);
    expect(find.text('سلامت'), findsWidgets);
    expect(find.text('من'), findsWidgets);
    expect(find.text('وظایف'), findsOneWidget);
    expect(find.text('تقویم'), findsOneWidget);
    expect(find.text('اهداف'), findsOneWidget);
    // v6 Today hero carries a کارها/عادت‌ها segment, so the label
    // appears twice at desktop width: sidebar destination + hero
    // segment. Pin both, not just existence.
    expect(find.text('عادت‌ها'), findsNWidgets(2));
    expect(find.text('پومودورو'), findsWidgets);
    expect(find.text('مربی'), findsOneWidget);
    // Sidebar destination + switcher chip for the learning app.
    expect(find.text('یادگیری'), findsNWidgets(2));
    expect(find.text('ترک عادت'), findsOneWidget);
    expect(find.text('تغذیه'), findsOneWidget);
    expect(find.text('ورزش'), findsOneWidget);
    expect(find.text('تنظیمات'), findsOneWidget);
    // Hero carries the empty-day fact; the slim empty state under
    // the task section has its own line (v8 declutter).
    expect(
      find.textContaining('برای امروز کاری نیست؛ روزت خلوت است.'),
      findsOneWidget,
    );
    // Empty Today page: scroll the compact task section into view.
    // The vertical list specifically — horizontal strips inside it
    // are Scrollables too, so a bare descendant finder is ambiguous.
    await tester.scrollUntilVisible(
      find.text('امروز کاری نداری؛ روزت خلوته.'),
      300,
      // .first is the list's own Scrollable (ancestors precede
      // descendants in tree order); inner vertical lists and
      // horizontal strips match the predicate too / sit inside it.
      scrollable: find
          .descendant(
            of: find.byKey(const ValueKey('today-list')),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is Scrollable &&
                  widget.axisDirection == AxisDirection.down,
            ),
          )
          .first,
    );
    await tester.pumpAndSettle();
    expect(find.text('امروز کاری نداری؛ روزت خلوته.'), findsOneWidget);
  });

  testWidgets('mobile shell shows five groups + subgroup bar', (tester) async {
    // Returning user: skip the first-run onboarding gate (P0-5).
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.ensureReady();

    // Logical viewport 390x844 at DPR 3.0: physicalSize is in physical
    // pixels, so it must be logical * DPR (390x3, 844x3). Setting
    // physicalSize to 390x844 at DPR 3.0 would shrink the logical
    // viewport to 130x281 and overflow every ListTile trailing widget.
    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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

    // Bottom dock: exactly five Living Garden tabs, icon-only
    // (v5); all tabs are semantic buttons.
    final dock = find.byType(GardenFloatingDock);
    expect(dock, findsOneWidget);
    expect(
      find.descendant(of: dock, matching: find.text('امروز')),
      findsNothing,
    );
    for (final label in ['امروز', 'برنامه', 'رشد', 'سلامت', 'من']) {
      expect(
        find.descendant(of: dock, matching: find.bySemanticsLabel(label)),
        findsOneWidget,
      );
    }
    // Today has no subgroup bar; other groups stay hidden.
    expect(find.text('وظایف'), findsNothing);
    expect(find.text('تغذیه'), findsNothing);
  });

  testWidgets('mobile health tab shows hub + fitness + nutrition', (
    tester,
  ) async {
    // Returning user: skip the first-run onboarding gate (P0-5).
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.ensureReady();

    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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

    // Tap the سلامت tab: hub landing + subgroup pills for
    // ورزش and تغذیه (ترک عادت lives under باغ).
    await tester.tap(
      find.descendant(
        of: find.byType(GardenFloatingDock),
        matching: find.bySemanticsLabel('سلامت'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('سلامت'), findsWidgets);
    expect(find.text('تغذیه'), findsWidgets);
    expect(find.text('ورزش'), findsWidgets);
  });

  testWidgets('mobile plan tab shows tasks calendar goals focus', (
    tester,
  ) async {
    // Returning user: skip the first-run onboarding gate (P0-5).
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.ensureReady();

    tester.view.physicalSize = const Size(1170, 2532);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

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

    // Tap the برنامه tab: subgroup pills offer وظایف، تقویم،
    // اهداف and تمرکز.
    await tester.tap(
      find.descendant(
        of: find.byType(GardenFloatingDock),
        matching: find.bySemanticsLabel('برنامه'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('وظایف'), findsWidgets);
    expect(find.text('تقویم'), findsWidgets);
    expect(find.text('اهداف'), findsWidgets);
    expect(find.text('پومودورو'), findsWidgets);
  });
}
