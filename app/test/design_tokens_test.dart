import 'dart:math' as math;

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Living Garden design-token regression tests (Step 4b: migrated
/// from the deleted legacy AppTokens/glass surfaces). Asserts the
/// GardenTokens palette, the contrast-critical pairs of
/// DESIGN_SYSTEM.md 2.1, the owner font families (Pinar body,
/// Leila display, Kaghaz decorative, Vazirmatn fallback), opaque
/// work cards, touch targets, the reduceMotion setting and dock
/// labels at large text scale.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('GardenTokens palette', () {
    test('raw palette matches DESIGN_SYSTEM.md section 16 (v4)', () {
      // v4 calm-luxury warm muted palette (owner reference
      // 2026-12-13) supersedes the section 2 saturated greens.
      for (final tokens in [GardenTokens.light(), GardenTokens.dark()]) {
        expect(tokens.forest950, const Color(0xFF22261C));
        expect(tokens.forest800, const Color(0xFF333A2A));
        expect(tokens.pine600, const Color(0xFF5F6F4E));
        expect(tokens.moss400, const Color(0xFF93A07A));
        expect(tokens.sage200, const Color(0xFFD3D8BE));
        expect(tokens.mist50, const Color(0xFFF2EEE3));
        expect(tokens.cream, const Color(0xFFF4EEE3));
        expect(tokens.terracotta, const Color(0xFFB98A63));
        expect(tokens.amber, const Color(0xFFC9A35C));
        expect(tokens.river, const Color(0xFF7E968C));
        expect(tokens.berry, const Color(0xFFA96A72));
      }
    });

    test('semantic grounds: warm cream light, olive-charcoal dark', () {
      final light = GardenTokens.light();
      final dark = GardenTokens.dark();
      expect(light.background, const Color(0xFFF7F5EF));
      expect(light.onBackground, const Color(0xFF1E241C));
      // Dark ground is deep warm olive-charcoal, one step above
      // forest950; surface is the warm olive card tone.
      expect(dark.background, const Color(0xFF12150F));
      expect(dark.surface, const Color(0xFF1A1E17));
      expect(dark.onBackground, dark.cream);
      expect(dark.mutedText, const Color(0xFFC6C9B4));
      // Dark primary is the light sage (cream pill carries the
      // prominent action; see section 16).
      expect(dark.primary, const Color(0xFFA8B08C));
    });

    test('dark scheme primaryContainer uses the Garden token', () {
      expect(
        AppTheme.dark.colorScheme.primaryContainer,
        GardenTokens.dark().primaryContainer,
      );
    });
  });

  group('contrast-critical pairs (WCAG AA >= 4.5)', () {
    final light = GardenTokens.light();
    final dark = GardenTokens.dark();

    test('sidebar + dark text pairs', () {
      expectContrast(dark.cream, dark.forest950);
      expectContrast(dark.cream, dark.forest800);
      expectContrast(dark.sage200, dark.forest950);
      expectContrast(dark.sage200, dark.forest800);
      expectContrast(dark.moss400, dark.forest950);
      expectContrast(dark.forest950, dark.moss400);
      expectContrast(dark.onSurface, dark.surface);
      expectContrast(dark.mutedText, dark.background);
      expectContrast(dark.onPrimary, dark.primary);
      expectContrast(dark.berryText, dark.forest950);
    });

    test('light text pairs use the corrected variants on mist', () {
      expectContrast(light.forest950, light.mist50);
      expectContrast(light.pine600, light.mist50);
      expectContrast(light.mossText, light.mist50);
      expectContrast(light.terracottaText, light.mist50);
      expectContrast(light.riverText, light.mist50);
      expectContrast(light.berryText, light.mist50);
      expectContrast(light.onSurface, light.surface);
      expectContrast(light.mutedText, light.background);
      expectContrast(light.onPrimary, light.primary);
      expectContrast(Colors.white, light.terracottaFillStrong);
    });

    test('fake-glass fill composited over the shell ground', () {
      // Light: white 62% over mist; dark: white 8% over forest
      // 950 (DESIGN_SYSTEM.md 2.1 glass model). Body text on the
      // composite must stay AA — this is the app bar / dock /
      // mini-player pairing.
      expectContrast(
        light.onSurface,
        Color.alphaBlend(light.glassFill, light.background),
      );
      expectContrast(
        light.mutedText,
        Color.alphaBlend(light.glassFill, light.background),
      );
      expectContrast(
        dark.onSurface,
        Color.alphaBlend(dark.glassFill, dark.background),
      );
      expectContrast(
        dark.mutedText,
        Color.alphaBlend(dark.glassFill, dark.background),
      );
    });
  });

  group('font families (tokens only)', () {
    test('Pinar body, Leila display, Kaghaz decorative', () {
      for (final tokens in [GardenTokens.light(), GardenTokens.dark()]) {
        expect(tokens.bodyFontFamily, 'Pinar');
        expect(tokens.displayFontFamily, 'Leila');
        expect(tokens.decorativeFontFamily, 'Kaghaz');
        expect(tokens.bodyFontFamilyFallback, contains('Vazirmatn'));
        expect(tokens.displayFontFamilyFallback, contains('Vazirmatn'));
        expect(tokens.decorativeFontFamilyFallback, contains('Vazirmatn'));
      }
    });

    test('decorativeStyle is Kaghaz with Pinar/Vazirmatn fallback', () {
      final style = GardenTokens.dark().decorativeStyle();
      expect(style.fontFamily, 'Kaghaz');
      expect(style.fontFamilyFallback, ['Pinar', 'Vazirmatn']);
      expect(style.height, greaterThanOrEqualTo(1.6));
    });

    test('theme text styles name the token families', () {
      final textTheme = AppTheme.light.textTheme;
      expect(textTheme.bodyMedium!.fontFamily, 'Pinar');
      expect(textTheme.bodyMedium!.fontFamilyFallback, contains('Vazirmatn'));
      expect(textTheme.displayLarge!.fontFamily, 'Leila');
      expect(AppTheme.fontFamily, 'Pinar');
    });

    test('chip label style names Pinar (CanvasKit trap)', () {
      final chip = AppTheme.light.chipTheme.labelStyle;
      expect(chip!.fontFamily, 'Pinar');
      expect(chip.fontWeight, FontWeight.w500);
      // Track B: the dead navigationBarTheme (10sp dock labels,
      // no NavigationBar widget anywhere) was removed; the
      // floating dock labels itself from labelLarge (15sp).
      expect(AppTheme.light.navigationBarTheme.labelTextStyle, isNull);
      expect(AppTheme.light.textTheme.labelLarge!.fontFamily, 'Pinar');
      expect(AppTheme.light.textTheme.labelLarge!.fontSize, 15);
    });

    test('agency typography: body 16sp, Persian line-height band', () {
      final textTheme = AppTheme.light.textTheme;
      expect(textTheme.bodyMedium!.fontSize, 16);
      expect(textTheme.bodyLarge!.fontSize, 16);
      expect(textTheme.bodyMedium!.height, inInclusiveRange(1.7, 1.9));
      expect(textTheme.bodySmall!.height, inInclusiveRange(1.7, 1.9));
      expect(textTheme.titleLarge!.height, 1.4);
      expect(textTheme.titleMedium!.height, 1.4);
      // Component body token is unified with the theme body:
      // 16sp at 1.8 line-height everywhere body copy renders.
      expect(GardenType.body, 16);
      expect(GardenTokens.light().bodyStyle().fontSize, 16);
      expect(GardenTokens.light().bodyStyle().height, 1.8);
      expect(GardenTokens.dark().bodyStyle().fontSize, 16);
      expect(GardenTokens.dark().bodyStyle().height, 1.8);
    });
  });

  group('opaque work cards', () {
    test('light card is the solid surface, fully opaque', () {
      final color = AppTheme.light.cardTheme.color;
      expect(color, GardenTokens.light().surfaceRaised);
      expect(color!.a, 1.0);
    });

    test('dark card is the solid elevated surface, fully opaque', () {
      final color = AppTheme.dark.cardTheme.color;
      expect(color, GardenTokens.dark().surfaceRaised);
      expect(color!.a, 1.0);
    });

    test('card has no elevation shadow', () {
      expect(AppTheme.light.cardTheme.elevation, 0);
      expect(AppTheme.dark.cardTheme.elevation, 0);
    });
  });

  group('touch targets >= 44px', () {
    testWidgets('ChoiceChip under the theme is at least 44px tall', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: const Scaffold(
            body: Center(
              child: ChoiceChip(label: Text('تست'), selected: false),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byType(ChoiceChip));
      expect(size.height, greaterThanOrEqualTo(44));
    });

    testWidgets('SegmentedButton under the theme is at least 44px tall', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: Center(
              child: SegmentedButton<int>(
                segments: const [
                  ButtonSegment(value: 0, label: Text('الف')),
                  ButtonSegment(value: 1, label: Text('ب')),
                ],
                selected: const {0},
                onSelectionChanged: (_) {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final size = tester.getSize(find.byType(SegmentedButton<int>));
      expect(size.height, greaterThanOrEqualTo(44));
    });
  });

  group('reduceMotion setting', () {
    test('defaults to off', () {
      expect(const AppSettings().reduceMotion, isFalse);
    });

    test('persists and reloads', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = SettingsRepository(prefs);
      await repo.save(const AppSettings(reduceMotion: true));
      expect(SettingsRepository(prefs).load().reduceMotion, isTrue);
      await repo.save(const AppSettings(reduceMotion: false));
      expect(SettingsRepository(prefs).load().reduceMotion, isFalse);
    });
  });

  group('nav labels at large text scale', () {
    Future<void> pumpApp(WidgetTester tester) async {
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
    }

    testWidgets('2.0x text scale: icon-only dock, no overflow', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(() {
        tester.platformDispatcher.textScaleFactorTestValue = 1.0;
      });
      await pumpApp(tester);
      // v5 icon-only dock: no visible labels; every tab remains
      // announced by semantics. At 200% text no overflow.
      expect(tester.takeException(), isNull);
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
    });
  });
}

/// WCAG 2.x contrast ratio of [foreground] on [background]; both
/// colours must be opaque (composite translucent fills first).
double contrastRatio(Color foreground, Color background) {
  double luminance(Color color) {
    double channel(double value) => value <= 0.03928
        ? value / 12.92
        : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
    return 0.2126 * channel(color.r) +
        0.7152 * channel(color.g) +
        0.0722 * channel(color.b);
  }

  final a = luminance(foreground);
  final b = luminance(background);
  final lighter = math.max(a, b);
  final darker = math.min(a, b);
  return (lighter + 0.05) / (darker + 0.05);
}

void expectContrast(Color foreground, Color background) {
  expect(
    contrastRatio(foreground, background),
    greaterThanOrEqualTo(4.5),
    reason: '$foreground on $background must be WCAG AA for body text',
  );
}
