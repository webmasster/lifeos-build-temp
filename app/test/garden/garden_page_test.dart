import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/l10n/fa_strings.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/habits/garden_page.dart';
import 'package:personal_life_os/features/habits/habit_repository.dart';
import 'package:personal_life_os/features/habits/habits_controller.dart';

/// In-memory habit repository: real HabitProgress computation in
/// the controller, no database rows. Records writes so the test
/// can prove tap = today's check-in and Undo removes it.
class _FakeHabitRepository extends HabitRepository {
  _FakeHabitRepository(super.db, this.habits, this.daysByHabit);

  final List<HabitItem> habits;
  final Map<String, Set<int>> daysByHabit;
  final List<String> writes = [];

  @override
  Future<List<HabitItem>> listHabits() async => habits;

  @override
  Future<Set<int>> checkedDays(String habitId) async => {
    ...?daysByHabit[habitId],
  };

  @override
  Future<void> checkIn(String habitId, {DateTime? day}) async {
    writes.add('checkIn:$habitId');
    daysByHabit
        .putIfAbsent(habitId, () => {})
        .add(dayEpoch(day ?? DateTime.now()));
  }

  @override
  Future<void> uncheck(String habitId, {DateTime? day}) async {
    writes.add('uncheck:$habitId');
    daysByHabit[habitId]?.remove(dayEpoch(day ?? DateTime.now()));
  }
}

HabitItem _habit(String id, String title, {int targetPerWeek = 7}) {
  final created = DateTime.now().subtract(const Duration(days: 60));
  return HabitItem(
    id: id,
    title: title,
    targetPerWeek: targetPerWeek,
    createdAt: created,
    updatedAt: created,
  );
}

Widget _harness(_FakeHabitRepository repo, {Widget? footer}) {
  final tokens = GardenTokens.dark();
  return ProviderScope(
    overrides: [habitRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp(
      locale: const Locale('fa', 'IR'),
      supportedLocales: const [Locale('fa', 'IR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        fontFamily: tokens.bodyFontFamily,
        extensions: [tokens],
      ),
      home: GardenEffectsScope(
        reduceMotion: false,
        performanceMode: PerformanceMode.on,
        particlesEnabled: false,
        child: Scaffold(body: GardenPage(footer: footer)),
      ),
    ),
  );
}

void main() {
  late AppDatabase db;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    db = AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  void phoneSurface(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  testWidgets('tap a plant waters it (real check-in), snackbar Undo undoes it; '
      'thirsty plant is labelled gently; footer stays reachable', (
    tester,
  ) async {
    phoneSurface(tester);
    final today = dayEpoch(DateTime.now());
    final repo = _FakeHabitRepository(
      db,
      [_habit('h1', 'ورزش صبحگاهی'), _habit('h2', 'مطالعه')],
      {
        // 10 lifetime check-ins, last one yesterday: sapling,
        // not thirsty, not done today.
        'h1': {for (var i = 1; i <= 10; i++) today - i},
        // 5 check-ins, last one 5 days ago: sprout and thirsty.
        'h2': {for (var i = 5; i <= 9; i++) today - i},
      },
    );

    await tester.pumpWidget(_harness(repo, footer: const Text('کارت ترک')));
    await tester.pumpAndSettle();

    expect(find.text('ورزش صبحگاهی'), findsWidgets);
    // v6: stage lives in the card's one quiet line; mesh hero
    // carries the giant watered-today number, plant cards are
    // BigCards with a circular AnimatedGardenIcon watering action.
    expect(find.textContaining('نهال'), findsWidgets);
    expect(find.text('تشنه'), findsOneWidget);
    expect(find.byType(MeshHero), findsOneWidget);
    expect(find.text('۰ از ۲'), findsOneWidget);
    expect(find.byType(BigCard), findsWidgets);
    expect(find.byType(AnimatedGardenIcon), findsWidgets);
    expect(find.byType(GradientProgressBar), findsWidgets);
    await tester.scrollUntilVisible(find.text('کارت ترک'), 300);
    expect(find.text('کارت ترک'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 900));
    await tester.pumpAndSettle();
    // No live blur anywhere on the garden page.
    expect(find.byType(BackdropFilter), findsNothing);

    // Water the first plant (scroll it into view first: the
    // reserve-drop summary above the cards pushes them down).
    await tester.scrollUntilVisible(find.text('ورزش صبحگاهی').last, 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('ورزش صبحگاهی').last);
    await tester.pumpAndSettle();

    expect(repo.writes, ['checkIn:h1']);
    expect(repo.daysByHabit['h1'], contains(today));
    expect(find.textContaining('آبیاری شد'), findsWidgets);
    // textContaining: the localized label may carry a trailing
    // space; the visible word is what matters here.
    expect(find.textContaining(Fa.todayUndo), findsOneWidget);

    // Undo removes today's check-in again.
    await tester.tap(find.textContaining(Fa.todayUndo));
    await tester.pumpAndSettle();

    expect(repo.writes, ['checkIn:h1', 'uncheck:h1']);
    expect(repo.daysByHabit['h1'], isNot(contains(today)));
  });

  testWidgets('tapping an already-watered plant offers Undo instead '
      'of silently unchecking', (tester) async {
    phoneSurface(tester);
    final today = dayEpoch(DateTime.now());
    final repo = _FakeHabitRepository(
      db,
      [_habit('h1', 'مدیتیشن')],
      {
        'h1': {today, today - 1, today - 2},
      },
    );

    await tester.pumpWidget(_harness(repo));
    await tester.pumpAndSettle();
    expect(find.text('امروز آبیاری شد'), findsOneWidget);

    await tester.scrollUntilVisible(find.text('مدیتیشن').last, 200);
    await tester.pumpAndSettle();
    await tester.tap(find.text('مدیتیشن').last);
    await tester.pumpAndSettle();

    // No write happened; Undo is offered in the snackbar.
    expect(repo.writes, isEmpty);
    expect(find.textContaining(Fa.todayUndo), findsOneWidget);
  });

  testWidgets('empty garden shows the empty pot invitation and the '
      'create-habit flow opens', (tester) async {
    phoneSurface(tester);
    final repo = _FakeHabitRepository(db, const [], const {});

    await tester.pumpWidget(_harness(repo, footer: const Text('کارت ترک')));
    await tester.pumpAndSettle();

    expect(find.text('باغت منتظر اولین دانه‌ست'), findsOneWidget);
    expect(find.text('کاشتن اولین عادت'), findsOneWidget);
    // Quit footer is reachable even with an empty garden.
    await tester.scrollUntilVisible(find.text('کارت ترک'), 300);
    expect(find.text('کارت ترک'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 900));
    await tester.pumpAndSettle();

    await tester.tap(find.text('کاشتن اولین عادت'));
    await tester.pumpAndSettle();
    expect(find.textContaining(Fa.habitName), findsOneWidget);
  });

  testWidgets('garden renders at 200% text scale without overflow', (
    tester,
  ) async {
    phoneSurface(tester);
    final today = dayEpoch(DateTime.now());
    final repo = _FakeHabitRepository(
      db,
      [_habit('h1', 'ورزش صبحگاهی')],
      {
        'h1': {for (var i = 1; i <= 20; i++) today - i},
      },
    );
    final tokens = GardenTokens.dark();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [habitRepositoryProvider.overrideWithValue(repo)],
        child: MaterialApp(
          locale: const Locale('fa', 'IR'),
          supportedLocales: const [Locale('fa', 'IR')],
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            useMaterial3: true,
            brightness: Brightness.dark,
            fontFamily: tokens.bodyFontFamily,
            extensions: [tokens],
          ),
          home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: const GardenEffectsScope(
              reduceMotion: true,
              performanceMode: PerformanceMode.on,
              particlesEnabled: false,
              child: Scaffold(body: GardenPage()),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
