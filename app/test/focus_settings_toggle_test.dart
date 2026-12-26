import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/l10n/fa_strings.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/focus/focus_repository.dart';
import 'package:personal_life_os/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  // Toggle law (2026-11-16): a toggle applies at once, with no Save
  // step. The two auto-start switches on the focus settings tab used
  // to only change local state until Save was pressed — a switch
  // pretending to apply at once. They now persist in onChanged.
  group('focus settings toggles apply at once', () {
    late AppDatabase db;
    late FocusRepository repo;

    Future<void> pumpApp(WidgetTester tester) async {
      // Returning user: skip the first-run onboarding gate (P0-5).
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      final prefs = await SharedPreferences.getInstance();
      db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      repo = FocusRepository(db);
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

    Future<void> openFocusSettings(WidgetTester tester) async {
      // Desktop layout (800x600): the Living Garden sidebar
      // carries every destination; تمرکز sits below the fold in
      // the برنامه section at this height, so scroll it in first.
      await tester.ensureVisible(find.text('پومودورو').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('پومودورو').last);
      await tester.pumpAndSettle();
      // v6: focus sections are the MeshHero SegmentedPillToggle;
      // tap the settings pill label directly. The sidebar also
      // carries a تنظیمات destination, so scope the finder to the
      // hero pills.
      await tester.tap(
        find.descendant(
          of: find.byType(SegmentedPillToggle<int>),
          matching: find.text(Fa.focusSettings),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text(Fa.focusSettingAutoStartBreak), findsOneWidget);
      expect(find.text(Fa.focusSettingAutoStartFocus), findsOneWidget);
    }

    SwitchListTile tileFor(WidgetTester tester, String title) {
      return tester.widget<SwitchListTile>(
        find.ancestor(
          of: find.text(title),
          matching: find.byType(SwitchListTile),
        ),
      );
    }

    testWidgets('flipping auto-start break persists without Save', (
      tester,
    ) async {
      await pumpApp(tester);
      expect((await repo.getSettings()).autoStartBreak, isTrue);

      await openFocusSettings(tester);
      // The settings section sits below the fold at 800x600:
      // scroll the tile into view before tapping it.
      await tester.ensureVisible(find.text(Fa.focusSettingAutoStartBreak));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Fa.focusSettingAutoStartBreak));
      await tester.pumpAndSettle();

      // Persisted at once — no Save tap anywhere in this test.
      expect((await repo.getSettings()).autoStartBreak, isFalse);
      expect(tileFor(tester, Fa.focusSettingAutoStartBreak).value, isFalse);
      expect(find.text(Fa.savedMessage), findsOneWidget);
    });

    testWidgets('flipping auto-start focus persists without Save', (
      tester,
    ) async {
      await pumpApp(tester);
      // Classic law default: auto-start focus is ON.
      expect((await repo.getSettings()).autoStartFocus, isTrue);

      await openFocusSettings(tester);
      await tester.ensureVisible(find.text(Fa.focusSettingAutoStartFocus));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Fa.focusSettingAutoStartFocus));
      await tester.pumpAndSettle();

      expect((await repo.getSettings()).autoStartFocus, isFalse);
      expect(tileFor(tester, Fa.focusSettingAutoStartFocus).value, isFalse);
      expect(find.text(Fa.savedMessage), findsOneWidget);
    });

    testWidgets('a flipped value survives leaving and returning', (
      tester,
    ) async {
      await pumpApp(tester);
      await openFocusSettings(tester);
      await tester.ensureVisible(find.text(Fa.focusSettingAutoStartBreak));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Fa.focusSettingAutoStartBreak));
      await tester.pumpAndSettle();
      expect((await repo.getSettings()).autoStartBreak, isFalse);

      // Leave the page and come back: the section provider keeps
      // the settings tab, and the sheet re-reads persisted state.
      await tester.ensureVisible(find.text('وظایف').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('وظایف').first);
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('پومودورو').first);
      await tester.pumpAndSettle();
      await tester.tap(find.text('پومودورو').first);
      await tester.pumpAndSettle();

      expect(tileFor(tester, Fa.focusSettingAutoStartBreak).value, isFalse);
      expect((await repo.getSettings()).autoStartBreak, isFalse);
    });
  });
}
