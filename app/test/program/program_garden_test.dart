import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/l10n/fa_strings.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/time/jalali.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/calendar/calendar_page.dart';
import 'package:personal_life_os/features/focus/focus_page.dart';
import 'package:personal_life_os/features/goals/goal_repository.dart';
import 'package:personal_life_os/features/goals/goals_page.dart';
import 'package:personal_life_os/features/tasks/program_garden_widgets.dart';
import 'package:personal_life_os/features/tasks/task_repository.dart';
import 'package:personal_life_os/features/tasks/tasks_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:personal_life_os/core/design_system/garden_icons.dart';

/// Step 4b (برنامه) widget tests: real in-memory database, real
/// repositories, real controllers — only the presentation is new.
/// Covers segment filtering, toggle/edit, calendar day selection,
/// goals list → detail → milestone stepper, focus start/settings,
/// hero asset fallback, and dark + 200% text without overflow.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;
  late SettingsRepository settingsRepo;

  setUp(() async {
    SharedPreferences.setMockInitialValues({'onboarding_seen': true});
    final prefs = await SharedPreferences.getInstance();
    settingsRepo = SettingsRepository(prefs);
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await db.ensureReady();
  });

  tearDown(() async {
    await db.close();
  });

  Future<void> pumpPage(
    WidgetTester tester,
    Widget page, {
    bool dark = false,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settingsRepo),
          appDatabaseProvider.overrideWithValue(db),
        ],
        child: MaterialApp(
          // Persian intent: sheets/routes inherit fa/RTL.
          locale: const Locale('fa', 'IR'),
          supportedLocales: const [Locale('fa', 'IR')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: dark ? AppTheme.dark : AppTheme.light,
          home: Builder(
            builder: (context) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(textScaler: TextScaler.linear(textScale)),
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: Scaffold(body: page),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('tasks segments', () {
    testWidgets('امروز/پیش رو/انجام‌شده filter real tasks', (tester) async {
      final repo = TaskRepository(db);
      final now = DateTime.now();
      await repo.createTask(title: 'کار امروز', dueAt: now);
      await repo.createTask(
        title: 'کار عقب‌افتاده',
        dueAt: now.subtract(const Duration(days: 1)),
      );
      await repo.createTask(
        title: 'کار فردا',
        dueAt: now.add(const Duration(days: 1)),
      );
      await repo.createTask(title: 'کار بی‌تاریخ');
      final done = await repo.createTask(title: 'کار تمام‌شده', dueAt: now);
      await repo.toggleComplete(done);

      await pumpPage(tester, const TasksPage());

      // امروز: due today + open overdue (+ completed today).
      expect(find.text('کار امروز'), findsOneWidget);
      expect(find.text('کار عقب‌افتاده'), findsOneWidget);
      expect(find.text('کار فردا'), findsNothing);
      expect(find.text('کار بی‌تاریخ'), findsNothing);
      // Fake glass only: no live blur on the page.
      expect(find.byType(BackdropFilter), findsNothing);

      await tester.tap(find.text('پیش رو'));
      await tester.pumpAndSettle();
      expect(find.text('کار فردا'), findsOneWidget);
      expect(find.text('کار بی‌تاریخ'), findsOneWidget);
      expect(find.text('کار امروز'), findsNothing);
      expect(find.text('کار عقب‌افتاده'), findsNothing);

      await tester.tap(find.text('انجام‌شده'));
      await tester.pumpAndSettle();
      expect(find.text('کار تمام‌شده'), findsOneWidget);
      expect(find.text('کار فردا'), findsNothing);
    });

    testWidgets('tap toggles completion, edit button opens the sheet', (
      tester,
    ) async {
      final repo = TaskRepository(db);
      final task = await repo.createTask(
        title: 'خواندن کتاب',
        dueAt: DateTime.now(),
      );

      await pumpPage(tester, const TasksPage());
      await tester.tap(find.text('خواندن کتاب'));
      await tester.pumpAndSettle();
      final after = await repo.listTasks();
      expect(after.singleWhere((t) => t.id == task.id).completed, isTrue);

      await tester.tap(find.byWidgetPredicate((w) => w is GardenIcon && w.icon == GardenIcons.editOutlined));
      await tester.pumpAndSettle();
      // Localized title may carry a trailing space in the
      // string table; match the visible copy.
      expect(find.textContaining(Fa.editTask), findsOneWidget);
    });

    testWidgets('dark mode at 200% text does not overflow', (tester) async {
      final repo = TaskRepository(db);
      await repo.createTask(
        title: 'یک وظیفه با عنوان نسبتاً بلند برای امروز',
        dueAt: DateTime.now(),
      );
      await pumpPage(tester, const TasksPage(), dark: true, textScale: 2);
      expect(find.text('امروز'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });

  group('calendar', () {
    testWidgets('today tasks show, selecting another day empties', (
      tester,
    ) async {
      final repo = TaskRepository(db);
      await repo.createTask(title: 'قرار امروز', dueAt: DateTime.now());

      await pumpPage(tester, const CalendarPage());
      expect(find.text('قرار امروز'), findsOneWidget);
      expect(find.text(Fa.addTaskForDay), findsOneWidget);

      // Select a different Jalali day in the same month via its
      // semantic label («۱۲ آذر» style, optionally «، امروز»).
      final today = Jalali.fromDateTime(DateTime.now());
      final otherDay = today.day == 1 ? 2 : 1;
      const months = [
        'فروردین',
        'اردیبهشت',
        'خرداد',
        'تیر',
        'مرداد',
        'شهریور',
        'مهر',
        'آبان',
        'آذر',
        'دی',
        'بهمن',
        'اسفند',
      ];
      final label =
          '${toPersianDigits(otherDay.toString())} ${months[today.month - 1]}';
      await tester.tap(find.bySemanticsLabel(label));
      await tester.pumpAndSettle();
      expect(find.text('قرار امروز'), findsNothing);
      expect(find.text(Fa.noTasksForDay), findsOneWidget);
    });
  });

  group('goals', () {
    testWidgets('list opens detail, milestone stepper writes real value', (
      tester,
    ) async {
      final goals = GoalRepository(db);
      final tasks = TaskRepository(db);
      final goal = await goals.createGoal(title: 'یادگیری ژاپنی');
      await tasks.createTask(title: 'درس یک', goalId: goal.id);
      final milestone = await goals.addMilestone(
        goalId: goal.id,
        title: 'صد واژه',
        targetValue: 100,
      );

      await pumpPage(tester, const GoalsPage());
      expect(find.text('یادگیری ژاپنی'), findsOneWidget);

      await tester.tap(find.text('یادگیری ژاپنی'));
      await tester.pumpAndSettle();
      expect(find.text('صد واژه'), findsOneWidget);
      // Linked tasks sit below the milestones; scroll them into
      // the viewport before asserting (lazy list).
      await tester.scrollUntilVisible(
        find.text('درس یک'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('درس یک'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.byTooltip('یک واحد اضافه کن'),
        -300,
        scrollable: find.byType(Scrollable).first,
      );

      await tester.tap(find.byTooltip('یک واحد اضافه کن'));
      await tester.pumpAndSettle();
      final milestones = await goals.listMilestones(goal.id);
      expect(
        milestones.singleWhere((m) => m.id == milestone.id).currentValue,
        1,
      );
    });
  });

  group('focus', () {
    testWidgets('one-tap start runs a real session, settings reachable', (
      tester,
    ) async {
      await pumpPage(tester, const FocusPage());
      // Purpose selector sits above the timer card now; scroll
      // the start button into the viewport before tapping.
      await tester.ensureVisible(find.text(Fa.focusStart));
      await tester.pumpAndSettle();
      expect(find.text(Fa.focusStart), findsOneWidget);
      expect(find.text(Fa.focusModePomodoro), findsOneWidget);
      expect(find.text(Fa.focusModeFlow), findsOneWidget);

      // No pumpAndSettle while running: the timer display ticks
      // every second by design, so settle would never settle.
      await tester.tap(find.text(Fa.focusStart));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(Fa.focusPause), findsOneWidget);

      await tester.tap(find.text(Fa.focusPause));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(Fa.focusResume), findsOneWidget);

      await tester.ensureVisible(find.text(Fa.focusSettings));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Fa.focusSettings));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.ensureVisible(
        find.text(Fa.focusSettingAutoStartBreak),
      );
      await tester.pumpAndSettle();
      expect(find.text(Fa.focusSettingAutoStartBreak), findsOneWidget);
      expect(find.text(Fa.focusSettingAutoStartFocus), findsOneWidget);

      // Dispose the page so its 1-second ticker cannot outlive
      // the test.
      await tester.pumpWidget(const SizedBox.shrink());
    });
  });

  group('hero fallback', () {
    testWidgets('missing hero asset renders painted fallback, no error', (
      tester,
    ) async {
      await pumpPage(
        tester,
        const SingleChildScrollView(
          child: GardenHeroHeader(
            assetPath: 'assets/images/garden/hero_tasks.webp',
            art: ProgramHeroArt.stonePath,
            tag: 'برنامه',
            title: 'وظایف',
            subtitle: 'مسیر امروزت',
          ),
        ),
      );
      expect(find.text('وظایف'), findsOneWidget);
      expect(find.text('مسیر امروزت'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
