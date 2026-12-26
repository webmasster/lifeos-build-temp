import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';

/// v2 goldens: the GardenV2Showcase (same widget the gallery
/// shows) in light/dark RTL and 200% text. Regenerate with
/// `flutter test --update-goldens test/design_system/
/// garden_v2_golden_test.dart` after intentional v2 changes.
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

Widget _scene(GardenTokens tokens, {double textScale = 1}) {
  // GardenV2Showcase is a Consumer widget (appStringsProvider).
  return ProviderScope(
    child: MaterialApp(
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
      theme: tokens.isDark ? AppTheme.dark : AppTheme.light,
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
                body: SingleChildScrollView(
                  padding: EdgeInsets.all(tokens.pageMargin),
                  child: const GardenV2Showcase(),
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
  setUpAll(() async {
    // AppLanguageController loads the saved language from prefs;
    // empty mock = Persian default, no MissingPluginException.
    SharedPreferences.setMockInitialValues({});
    await _loadFonts();
  });

  Future<void> pumpScene(
    WidgetTester tester,
    GardenTokens tokens, {
    double textScale = 1,
    Size size = const Size(420, 1500),
  }) async {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_scene(tokens, textScale: textScale));
    // Settle stagger entrances + count-up deterministically.
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('golden: v2 showcase light RTL', (tester) async {
    await pumpScene(tester, GardenTokens.light());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/garden_v2_light_rtl.png'),
    );
  });

  testWidgets('golden: v2 showcase dark RTL', (tester) async {
    await pumpScene(tester, GardenTokens.dark());
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/garden_v2_dark_rtl.png'),
    );
  });

  testWidgets('golden: v2 showcase light RTL 200% text', (tester) async {
    await pumpScene(
      tester,
      GardenTokens.light(),
      textScale: 2,
      size: const Size(420, 2400),
    );
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('goldens/garden_v2_light_rtl_large_text.png'),
    );
  });
}
