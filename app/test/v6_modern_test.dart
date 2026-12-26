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
        find.text('امروز کاری نداری؛ روزت خلوته.'),
        300,
        scrollable: todayScrollable,
      );
      await tester.pump();
      expect(find.text('امروز کاری نداری؛ روزت خلوته.'), findsOneWidget);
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
      // Agency hierarchy: focus (one-tap) sits above mood/stats.
      await tester.scrollUntilVisible(
        find.text(Fa.todayFocusTitle),
        300,
        scrollable: todayScrollable,
      );
      await tester.pump();
      expect(find.text(Fa.todayFocusTitle), findsWidgets);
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
        find.text(Fa.todayDayScore),
        300,
        scrollable: todayScrollable,
      );
      await tester.pump();
      expect(find.byType(StatFact), findsAtLeastNWidgets(2));
      expect(find.text(Fa.todayBestHabitStreak), findsOneWidget);
      expect(find.text(Fa.todayDayScore), findsOneWidget);
    });

    testWidgets('focus is one-tap discoverable from Today '
        '(navigation condition)', (tester) async {
      await pumpApp(tester);
      final todayScrollable = find
          .descendant(
            of: find.byKey(const ValueKey('today-list')),
            matching: find.byType(Scrollable),
          )
          .first;
      // The focus card and its start action are reachable by
      // scrolling Today — no tab hunt, no hidden entry.
      await tester.scrollUntilVisible(
        find.text(Fa.todayFocusStart),
        300,
        scrollable: todayScrollable,
      );
      await tester.pump();
      expect(find.text(Fa.todayFocusTitle), findsWidgets);
      expect(find.text(Fa.todayFocusStart), findsOneWidget);
      // One tap starts a real session; the card flips to its
      // running state with the open-focus action.
      await tester.tap(find.text(Fa.todayFocusStart));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text(Fa.todayFocusOpen), findsOneWidget);
    });

    testWidgets('global quick capture opens in one tap from the dock '
        '(agency standard, at most two taps)', (tester) async {
      await pumpApp(tester);
      await tester.tap(find.bySemanticsLabel('افزودن سریع'));
      await tester.pumpAndSettle();
      expect(find.text('ثبت سریع'), findsOneWidget);
      expect(find.textContaining('مثل حرف زدن بنویس'), findsOneWidget);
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
      // «من» has no inner tabs: مربی opens from its profile row,
      // below the fold now that the switcher toolbar sits above
      // the content — scroll it in before tapping.
      await tester.ensureVisible(find.text('مربی').first);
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
