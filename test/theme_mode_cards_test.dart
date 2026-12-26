import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_icons.dart';
import 'package:personal_life_os/core/l10n/fa_strings.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/features/settings/theme_mode_cards.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// v9: theme selector = three preview cards (Apple/GitHub
/// Appearance pattern). Selection persists through the same
/// settings controller as before; only the control changed.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    for (final (family, paths) in [
      (
        'Pinar',
        [
          'assets/fonts/Pinar-Regular.ttf',
          'assets/fonts/Pinar-Medium.ttf',
          'assets/fonts/Pinar-SemiBold.ttf',
          'assets/fonts/Pinar-Bold.ttf',
        ],
      ),
      ('Vazirmatn', ['assets/fonts/Vazirmatn-Regular.ttf']),
    ]) {
      final loader = FontLoader(family);
      var added = false;
      for (final path in paths) {
        final file = File(path);
        if (file.existsSync()) {
          loader.addFont(
            file.readAsBytes().then((b) => ByteData.sublistView(b)),
          );
          added = true;
        }
      }
      if (added) await loader.load();
    }
  });

  Widget app({
    required SettingsRepository repo,
    Brightness brightness = Brightness.light,
    double textScale = 1,
  }) {
    return ProviderScope(
      overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: brightness == Brightness.dark
            ? ThemeMode.dark
            : ThemeMode.light,
        locale: const Locale('fa'),
        supportedLocales: const [Locale('fa'), Locale('en')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(20),
            child: Consumer(
              builder: (context, ref, _) {
                final settings = ref.watch(settingsControllerProvider);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      Fa.themeModeChoose,
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ThemeModeCards(
                      selected: settings.themeMode,
                      onChanged: ref
                          .read(settingsControllerProvider.notifier)
                          .setThemeMode,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Future<SettingsRepository> makeRepo() async {
    SharedPreferences.setMockInitialValues({});
    return SettingsRepository(await SharedPreferences.getInstance());
  }

  void size390(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 420);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  testWidgets('three cards, tap switches + persists', (tester) async {
    size390(tester);
    final repo = await makeRepo();
    await tester.pumpWidget(app(repo: repo));
    await tester.pumpAndSettle();

    for (final label in [Fa.themeLight, Fa.themeDark, Fa.themeSystem]) {
      expect(find.text(label), findsOneWidget);
    }
    // Professional glyphs: sun / crescent / monitor.
    for (final icon in [
      GardenIcons.themeLightGarden,
      GardenIcons.themeDarkGarden,
      GardenIcons.themeSystemGarden,
    ]) {
      expect(
        find.byWidgetPredicate((w) => w is GardenIcon && w.icon == icon),
        findsOneWidget,
      );
    }

    await tester.tap(find.text(Fa.themeDark));
    await tester.pumpAndSettle();
    expect(repo.load().themeMode, AppThemeMode.dark);

    await tester.tap(find.text(Fa.themeLight));
    await tester.pumpAndSettle();
    expect(repo.load().themeMode, AppThemeMode.light);

    await tester.tap(find.text(Fa.themeSystem));
    await tester.pumpAndSettle();
    expect(repo.load().themeMode, AppThemeMode.system);
  });

  testWidgets('selected card is announced selected, targets >= 48', (
    tester,
  ) async {
    size390(tester);
    final repo = await makeRepo();
    await repo.save(const AppSettings(themeMode: AppThemeMode.dark));
    await tester.pumpWidget(app(repo: repo));
    await tester.pumpAndSettle();

    final semantics = tester.getSemantics(find.text(Fa.themeDark));
    expect(semantics.flagsCollection.isSelected, isTrue);
    for (final label in [Fa.themeLight, Fa.themeDark, Fa.themeSystem]) {
      final size = tester.getSize(
        find.ancestor(of: find.text(label), matching: find.byType(InkWell)),
      );
      expect(size.height, greaterThanOrEqualTo(48));
      expect(size.width, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('200% text does not overflow', (tester) async {
    size390(tester);
    final repo = await makeRepo();
    await tester.pumpWidget(app(repo: repo, textScale: 2));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  // Screenshots (skipped in suite; regenerate with
  // --update-goldens --run-skipped).
  for (final (name, brightness, mode) in [
    ('light', Brightness.light, AppThemeMode.light),
    ('dark', Brightness.dark, AppThemeMode.dark),
    ('system', Brightness.light, AppThemeMode.system),
  ]) {
    testWidgets('v9 shot: theme cards $name', (tester) async {
      size390(tester);
      final repo = await makeRepo();
      await repo.save(AppSettings(themeMode: mode));
      await tester.pumpWidget(app(repo: repo, brightness: brightness));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(Scaffold).first,
        matchesGoldenFile('../../redesign-screenshots/v9-theme-$name.png'),
      );
    }, skip: true);
  }
}
