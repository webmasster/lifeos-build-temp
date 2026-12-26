import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/tasks/quick_add_bar.dart';
import 'package:personal_life_os/features/tasks/task_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Saturday 21 Azar 1405, 10:00 — same reference as the parser tests.
final _now = DateTime(2026, 12, 12, 10, 0);

Future<AppDatabase> _pumpBar(
  WidgetTester tester, {
  Brightness brightness = Brightness.light,
  double textScale = 1,
}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await db.ensureReady();
  final tokens = brightness == Brightness.dark
      ? GardenTokens.dark()
      : GardenTokens.light();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(SettingsRepository(prefs)),
        appDatabaseProvider.overrideWithValue(db),
      ],
      child: MaterialApp(
        theme: ThemeData(
          useMaterial3: true,
          fontFamily: tokens.bodyFontFamily,
          extensions: [tokens],
        ),
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(
            context,
          ).copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: GardenEffectsScope(
          reduceMotion: true,
          performanceMode: PerformanceMode.on,
          particlesEnabled: false,
          child: Directionality(
            textDirection: TextDirection.rtl,
            child: Scaffold(
              backgroundColor: tokens.background,
              body: Padding(
                padding: EdgeInsets.all(tokens.pageMargin),
                child: QuickAddBar(now: _now),
              ),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pump();
  return db;
}

void main() {
  testWidgets('typing shows date/time/priority chips and title preview', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await _pumpBar(tester);
    await tester.enterText(find.byType(TextField), 'فردا ساعت ۵ عصر جلسه مهم');
    await tester.pump();

    expect(find.text('فردا، ۲۲ آذر'), findsOneWidget);
    expect(find.text('ساعت ۱۷:۰۰'), findsOneWidget);
    expect(find.text('اولویت زیاد'), findsOneWidget);
    expect(find.text('کار: «جلسه»'), findsOneWidget);
    // Chips announce themselves as removable buttons.
    expect(find.bySemanticsLabel('حذف فردا، ۲۲ آذر'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('tapping the date chip returns فردا to the title', (
    tester,
  ) async {
    await _pumpBar(tester);
    await tester.enterText(find.byType(TextField), 'فردا ساعت ۵ جلسه');
    await tester.pump();
    expect(find.text('فردا، ۲۲ آذر'), findsOneWidget);

    await tester.tap(find.text('فردا، ۲۲ آذر'));
    await tester.pump();

    expect(find.text('فردا، ۲۲ آذر'), findsNothing);
    expect(find.text('کار: «فردا جلسه»'), findsOneWidget);
    // The time chip survives the correction.
    expect(find.text('ساعت ۱۷:۰۰'), findsOneWidget);
  });

  testWidgets('recurrence + tag show the honest storage note', (tester) async {
    await _pumpBar(tester);
    await tester.enterText(find.byType(TextField), 'هر روز مدیتیشن #سلامت');
    await tester.pump();

    expect(find.text('هر روز'), findsOneWidget);
    expect(find.text('#سلامت'), findsOneWidget);
    expect(find.textContaining('خودکار ذخیره نمی‌شه'), findsOneWidget);
  });

  testWidgets('submit creates the task with due, priority and notes', (
    tester,
  ) async {
    final db = await _pumpBar(tester);
    await tester.enterText(
      find.byType(TextField),
      'فردا ساعت ۵ عصر جلسه مهم #کار',
    );
    await tester.pump();
    await tester.tap(find.text('افزودن'));
    await tester.pumpAndSettle();

    final tasks = await TaskRepository(db).listTasks();
    expect(tasks, hasLength(1));
    expect(tasks.single.title, 'جلسه');
    expect(tasks.single.dueAt, DateTime(2026, 12, 13, 17, 0));
    expect(tasks.single.priority, 2);
    // No tag column in the model: preserved in notes, not dropped.
    expect(tasks.single.notes, contains('#کار'));
    // Field cleared for the next entry.
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      isEmpty,
    );
  });

  testWidgets('plain title with no tokens creates an undated task', (
    tester,
  ) async {
    final db = await _pumpBar(tester);
    await tester.enterText(find.byType(TextField), 'خرید ۲ کیلو سیب');
    await tester.pump();
    // No chips for a quantity — nothing was misparsed. (The hint
    // itself mentions ساعت, so check for a chip-shaped label.)
    expect(find.textContaining('ساعت ۰'), findsNothing);
    expect(find.textContaining('کار:'), findsNothing);
    await tester.tap(find.text('افزودن'));
    await tester.pumpAndSettle();

    final tasks = await TaskRepository(db).listTasks();
    expect(tasks.single.title, 'خرید ۲ کیلو سیب');
    expect(tasks.single.dueAt, isNull);
    expect(tasks.single.priority, 1);
  });

  // Alignment law (v7): field and submit are one matched pair
  // at 390dp — both 56dp tall, submit 96dp wide radius 20
  // (never the fat-oval stadium), same top/bottom edges,
  // label optically centred, hint fully shown.
  testWidgets('390dp row: field and submit both 56dp, hint visible', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpBar(tester);
    final field = tester.getSize(find.byType(TextField));
    expect(field.height, 56);
    final submit = find.ancestor(
      of: find.text('افزودن'),
      matching: find.byType(Container),
    );
    expect(tester.getSize(submit.first).height, 56);
    expect(tester.getSize(submit.first).width, 96);
    final fieldRect = tester.getRect(find.byType(TextField));
    final submitRect = tester.getRect(submit.first);
    expect(submitRect.top, fieldRect.top);
    expect(submitRect.bottom, fieldRect.bottom);
    // Label centre == button centre (optical centering lock).
    final labelRect = tester.getRect(find.text('افزودن'));
    expect(labelRect.center.dy, closeTo(submitRect.center.dy, 2));
    expect(labelRect.center.dx, closeTo(submitRect.center.dx, 2));
    expect(find.text('مثلاً: فردا ساعت ۵ جلسه'), findsOneWidget);
  });

  // Owner shot regression (polish v8): «افزودن» painted taller
  // than the input bar even though both widget boxes were
  // 56dp — InputDecorator painted its fill at intrinsic
  // height (~47dp) inside the SizedBox. Measure the PAINTED
  // decoration (InputDecorator), not the TextField box, and
  // require pixel-equal top/bottom/height in both themes at
  // textScale 1.0 and 1.3.
  for (final brightness in Brightness.values) {
    for (final scale in [1.0, 1.3]) {
      testWidgets(
        'painted field == submit exactly ($brightness, scale $scale)',
        (tester) async {
          tester.view.physicalSize = const Size(390, 844);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await _pumpBar(tester, brightness: brightness, textScale: scale);
          final painted = tester.getRect(find.byType(InputDecorator));
          final submit = tester.getRect(
            find
                .ancestor(
                  of: find.text('افزودن'),
                  matching: find.byType(Container),
                )
                .first,
          );
          expect(painted.height, 56);
          expect(submit.height, 56);
          expect(painted.top, submit.top);
          expect(painted.bottom, submit.bottom);
          // Hint optically centred in the painted bar.
          final hint = tester.getRect(find.text('مثلاً: فردا ساعت ۵ جلسه'));
          expect(hint.center.dy, closeTo(painted.center.dy, 2));
        },
      );
    }
  }

  // Keyboard regression: with a simulated keyboard inset the
  // focused field stays laid out and visible (no black void,
  // ensureVisible timer fires cleanly).
  testWidgets('keyboard inset: focused field stays visible', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    tester.view.viewInsets = const FakeViewPadding(bottom: 320);
    addTearDown(tester.view.reset);
    await _pumpBar(tester);
    await tester.tap(find.byType(TextField));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pumpAndSettle();
    final rect = tester.getRect(find.byType(TextField));
    expect(rect.height, 56);
    expect(rect.bottom, lessThanOrEqualTo(844 - 320 + 56));
    expect(tester.takeException(), isNull);
  });
}
