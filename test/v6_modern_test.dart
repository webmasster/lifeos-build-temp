import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/l10n/fa_strings.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Living Garden live-surface tests. The old v6 pure-widget
/// group (ClayGlassIcon, GrainOverlay, LightWells,
/// ProgressiveBlurEdge, WorkCard) was removed in Step 4b with
/// the legacy glass/nature-motif surfaces it tested; the Today
/// and coach coverage below is live behaviour and stays.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Living Garden Today (empty database)', () {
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

    testWidgets('Today shows mood, two real Bento stats and empty tasks', (
      tester,
    ) async {
      await pumpApp(tester);
      // .first: the quick-add TextField inside the list brings its
      // own editable Scrollable; the page scrollable comes first.
      final todayScrollable = find
          .descendant(
            of: find.byKey(const ValueKey('today-list')),
            matching: find.byType(Scrollable),
          )
          .first;
      // v8 hierarchy: tasks first, then mood, focus, and the
      // slim two-fact stat card. Scroll in page order
      // (scrollUntilVisible only moves down).
      await tester.scrollUntilVisible(
        find.text('امروز کاری نداری؛ باغت آرومه.'),
        300,
        scrollable: todayScrollable,
      );
      await tester.pump();
      expect(find.text('امروز کاری نداری؛ باغت آرومه.'), findsOneWidget);
      // Slim empty state: small sprout, no duplicate add button
      // (quick-add sits directly above it).
      final pots = tester
          .widgetList<Image>(find.byType(Image))
          .where(
            (image) =>
                image.image is AssetImage &&
                (image.image as AssetImage).assetName ==
                    'assets/images/clay/clay_sprout_pot.webp' &&
                image.width == 44,
          )
          .toList();
      expect(pots, hasLength(1));
      expect(find.widgetWithText(GardenButton, Fa.addTask), findsNothing);
      await tester.scrollUntilVisible(
        find.text(Fa.todayMoodTitle),
        300,
        scrollable: todayScrollable,
      );
      await tester.pump();
      expect(find.text(Fa.todayMoodTitle), findsOneWidget);
      expect(find.byType(GardenMoodIcon), findsNWidgets(5));
      expect(find.text(Fa.todayMoodHint), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text(Fa.todayFocusTitle),
        300,
        scrollable: todayScrollable,
      );
      await tester.pump();
      expect(find.text(Fa.todayFocusTitle), findsWidgets);
      await tester.scrollUntilVisible(
        find.text(Fa.todayDayScore),
        300,
        scrollable: todayScrollable,
      );
      await tester.pump();
      expect(find.byType(StatFact), findsAtLeastNWidgets(2));
      expect(find.text(Fa.todayBestHabitStreak), findsOneWidget);
      expect(find.text(Fa.todayDayScore), findsOneWidget);
    });

    testWidgets('coach prompt bar shows its source and the unknown '
        'status row', (tester) async {
      await pumpApp(tester);
      // من tab → hub, then the مربی subgroup pill. The coach orb
      // breathes forever there — so NO pumpAndSettle after opening
      // it; pump explicitly instead.
      await tester.tap(
        find.descendant(
          of: find.byType(GardenFloatingDock),
          matching: find.bySemanticsLabel('من'),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('مربی').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      // The trust states: the source line is always visible.
      expect(find.text(Fa.coachStatusSource), findsOneWidget);

      // Unknown input → a persistent status row (not a snackbar).
      // The command bar sits inside the tall coach header, below
      // the fold at this viewport; scroll it in first. Scope to
      // the coach field by its hint — the shell search field is
      // also a TextField and comes first in the tree.
      final commandField = find.ancestor(
        of: find.text(Fa.coachCommandHint),
        matching: find.byType(TextField),
      );
      await tester.ensureVisible(commandField);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.enterText(commandField, 'xyz');
      // Submit via the keyboard send action (onSubmitted runs the
      // same command path as the send button; the button itself
      // sits under the shell's IndexedStack hit region here).
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(Fa.coachCommandUnknown), findsOneWidget);
      // Let the 600ms pose-reset timer fire before the test ends.
      await tester.pump(const Duration(milliseconds: 700));
    });
  });
}
