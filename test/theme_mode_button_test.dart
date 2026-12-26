import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/l10n/fa_strings.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// v5 (owner order): theme mode lives in Settings as an icon-led
/// segmented control with the new garden glyph family (sun / moon /
/// half-and-half over a leaf) — no chrome button anywhere. The
/// choice persists in `theme_mode` and applies immediately.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<SettingsRepository> makeRepo() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    return SettingsRepository(prefs);
  }

  Widget settingsApp(SettingsRepository repo) {
    return ProviderScope(
      overrides: [settingsRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp(
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              final settings = ref.watch(settingsControllerProvider);
              return GardenSegmentedPills<AppThemeMode>(
                values: const [
                  AppThemeMode.light,
                  AppThemeMode.dark,
                  AppThemeMode.system,
                ],
                labels: const [Fa.themeLight, Fa.themeDark, Fa.themeSystem],
                icons: const [
                  GardenIcons.themeLightGarden,
                  GardenIcons.themeDarkGarden,
                  GardenIcons.themeSystemGarden,
                ],
                selected: settings.themeMode,
                onChanged: ref
                    .read(settingsControllerProvider.notifier)
                    .setThemeMode,
              );
            },
          ),
        ),
      ),
    );
  }

  Finder glyph(GardenIconData icon) =>
      find.byWidgetPredicate((w) => w is GardenIcon && w.icon == icon);

  testWidgets('segmented control shows the new garden glyph family', (t) async {
    final repo = await makeRepo();
    await t.pumpWidget(settingsApp(repo));
    await t.pumpAndSettle();
    expect(glyph(GardenIcons.themeLightGarden), findsOneWidget);
    expect(glyph(GardenIcons.themeDarkGarden), findsOneWidget);
    expect(glyph(GardenIcons.themeSystemGarden), findsOneWidget);
    // The old chrome glyphs are gone from the theme control.
    expect(glyph(GardenIcons.devicesOutlined), findsNothing);
    expect(find.text(Fa.themeLight), findsOneWidget);
    expect(find.text(Fa.themeDark), findsOneWidget);
    expect(find.text(Fa.themeSystem), findsOneWidget);
  });

  testWidgets('each segment target is at least 48dp tall', (t) async {
    final repo = await makeRepo();
    await t.pumpWidget(settingsApp(repo));
    await t.pumpAndSettle();
    final size = t.getSize(find.byType(GardenSegmentedPills<AppThemeMode>));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('choosing dark persists theme_mode', (t) async {
    final repo = await makeRepo();
    await t.pumpWidget(settingsApp(repo));
    await t.pumpAndSettle();
    await t.tap(find.text(Fa.themeDark));
    await t.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SettingsRepository.keyThemeMode), 'dark');
  });

  testWidgets('choosing system persists theme_mode', (t) async {
    final repo = await makeRepo();
    await t.pumpWidget(settingsApp(repo));
    await t.pumpAndSettle();
    await t.tap(find.text(Fa.themeLight));
    await t.pumpAndSettle();
    await t.tap(find.text(Fa.themeSystem));
    await t.pumpAndSettle();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(SettingsRepository.keyThemeMode), 'system');
  });

  testWidgets('garden app bar is fake glass in both brightnesses', (t) async {
    for (final (theme, tokens) in [
      (AppTheme.light, GardenTokens.light()),
      (AppTheme.dark, GardenTokens.dark()),
    ]) {
      await t.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Scaffold(
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(kToolbarHeight),
              child: Builder(
                builder: (context) =>
                    gardenAppBar(context: context, title: const Text('test')),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      expect(find.byType(BackdropFilter), findsNothing);
      final surface = t.widget<GardenLiquidSurface>(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(GardenLiquidSurface),
        ),
      );
      expect(surface.level, GardenMaterialLevel.chrome);
      expect(surface.liveBlur, isFalse);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byType(GardenScrollEdgeFade),
        ),
        findsOneWidget,
      );
      final decorated = t.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byType(GardenLiquidSurface),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final decoration = decorated.decoration as BoxDecoration;
      expect(decoration.color, isNull);
      final gradient = decoration.gradient! as LinearGradient;
      expect(gradient.colors, [
        tokens.chromeGlassTop,
        tokens.chromeGlassBottom,
      ]);
    }
  });
}
