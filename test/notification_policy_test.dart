import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_components.dart';
import 'package:personal_life_os/core/notifications/alarm_sound.dart';
import 'package:personal_life_os/core/notifications/notification_policy.dart';
import 'package:personal_life_os/core/notifications/notification_priming.dart';
import 'package:personal_life_os/core/notifications/notification_scheduler.dart';
import 'package:personal_life_os/core/notifications/notification_service.dart';
import 'package:personal_life_os/core/personalization/personalization.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/habits/habit_repository.dart';
import 'package:personal_life_os/features/habits/habits_controller.dart';
import 'package:personal_life_os/features/tasks/task_models.dart';
import 'package:personal_life_os/features/today/habit_checkin_strip.dart';
import 'package:personal_life_os/features/today/living_header.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Workstream 5: notification cap/quiet-hours/priming/garden
/// voice, name-your-garden, one-tap check-in above the fold, and
/// press/success micro-interaction gating.

class _FakeService implements NotificationService {
  final scheduled = <String, DateTime>{};
  final titles = <String, String>{};

  @override
  Future<void> init() async {}
  @override
  bool get isAvailable => true;
  @override
  Future<bool> scheduleTaskReminder({
    required String taskId,
    required String title,
    required String body,
    required DateTime triggerAt,
  }) async {
    scheduled[taskId] = triggerAt;
    titles[taskId] = title;
    return true;
  }

  @override
  Future<void> cancelTaskReminder(String taskId) async =>
      scheduled.remove(taskId);
  @override
  Future<bool> scheduleFocusAlarm({
    required DateTime triggerAt,
    required String title,
    required String body,
    AlarmSound sound = AlarmSound.chime,
    String payload = 'focus_alarm:focus',
  }) async => true;
  @override
  Future<void> cancelFocusAlarm() async {}
  @override
  Future<void> cancelAll() async => scheduled.clear();
}

TaskItem _task(String id, DateTime due) => TaskItem(
  id: id,
  title: 'کار $id',
  dueAt: due,
  notifyMinutesBefore: 30,
  createdAt: DateTime(2026, 12, 13),
  updatedAt: DateTime(2026, 12, 13),
);

Widget _harness(
  Widget child, {
  List<Override> overrides = const [],
  PerformanceMode performanceMode = PerformanceMode.off,
  bool reduceMotion = false,
}) {
  final tokens = GardenTokens.light();
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: tokens.bodyFontFamily,
        extensions: [tokens],
      ),
      home: GardenEffectsScope(
        reduceMotion: reduceMotion,
        performanceMode: performanceMode,
        particlesEnabled: false,
        child: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(body: child),
        ),
      ),
    ),
  );
}

class _FakeHabits extends HabitsController {
  _FakeHabits(super.ref);

  static final _data = [
    HabitProgress(
      habit: HabitItem(
        id: 'h1',
        title: 'مطالعه',
        createdAt: DateTime(2026, 12, 1),
        updatedAt: DateTime(2026, 12, 1),
      ),
      checkedDays: const {},
      todayDone: false,
      streak: 0,
      weekDone: 0,
    ),
  ];

  @override
  Future<void> refresh() async => state = AsyncValue.data(_data);

  @override
  Future<void> toggleToday(HabitProgress progress) async {
    state = AsyncValue.data([
      HabitProgress(
        habit: progress.habit,
        checkedDays: progress.checkedDays,
        todayDone: !progress.todayDone,
        streak: progress.streak,
        weekDone: progress.weekDone,
      ),
    ]);
  }
}

void main() {
  group('quiet hours (pure)', () {
    test('fallback 23:00–07:00 wraps midnight', () {
      const quiet = QuietHours.fallback;
      expect(quiet.contains(DateTime(2026, 12, 13, 23, 30)), isTrue);
      expect(quiet.contains(DateTime(2026, 12, 13, 3, 0)), isTrue);
      expect(quiet.contains(DateTime(2026, 12, 13, 7, 0)), isFalse);
      expect(quiet.contains(DateTime(2026, 12, 13, 12, 0)), isFalse);
      expect(quiet.labelFa, '۲۳:۰۰ تا ۰۷:۰۰');
    });

    test('deferral lands on the wake edge', () {
      const quiet = QuietHours.fallback;
      expect(
        quiet.nextAllowed(DateTime(2026, 12, 13, 23, 30)),
        DateTime(2026, 12, 14, 7, 0),
      );
      expect(
        quiet.nextAllowed(DateTime(2026, 12, 13, 2, 0)),
        DateTime(2026, 12, 13, 7, 0),
      );
      final noon = DateTime(2026, 12, 13, 12, 0);
      expect(quiet.nextAllowed(noon), noon);
    });

    test('wake/sleep personalization wins; junk falls back', () {
      final quiet = QuietHours.fromWakeSleep(
        wakeTime: '05:30',
        sleepTime: '22:30',
      );
      expect(quiet.contains(DateTime(2026, 12, 13, 23, 0)), isTrue);
      expect(quiet.contains(DateTime(2026, 12, 13, 6, 0)), isFalse);
      expect(
        QuietHours.fromWakeSleep(wakeTime: null, sleepTime: null),
        QuietHours.fallback,
      );
      expect(
        QuietHours.fromWakeSleep(wakeTime: '07:00', sleepTime: '07:00'),
        QuietHours.fallback,
      );
    });
  });

  group('daily cap (pure)', () {
    const policy = NotificationPolicy();
    final day = DateTime(2026, 12, 13, 10, 0);

    test('third same-day reminder is capped', () {
      final decision = decideNotification(
        trigger: day,
        existingTriggers: [
          DateTime(2026, 12, 13, 8, 0),
          DateTime(2026, 12, 13, 9, 0),
        ],
        policy: policy,
      );
      expect(decision.kind, NotificationDecisionKind.capped);
      expect(decision.allowed, isFalse);
    });

    test('other days do not count; quiet defers then caps by new day', () {
      final ok = decideNotification(
        trigger: day,
        existingTriggers: [DateTime(2026, 12, 12, 8, 0)],
        policy: policy,
      );
      expect(ok.kind, NotificationDecisionKind.scheduled);

      final deferred = decideNotification(
        trigger: DateTime(2026, 12, 13, 23, 30),
        existingTriggers: [
          DateTime(2026, 12, 14, 8, 0),
          DateTime(2026, 12, 14, 9, 0),
        ],
        policy: policy,
      );
      expect(deferred.kind, NotificationDecisionKind.capped);
      expect(deferred.effectiveTrigger, DateTime(2026, 12, 14, 7, 0));
    });

    test('user-started alarms are exempt from cap and quiet', () {
      final decision = decideNotification(
        trigger: DateTime(2026, 12, 13, 3, 0),
        existingTriggers: [day, day],
        policy: policy,
        exempt: true,
      );
      expect(decision.kind, NotificationDecisionKind.exempt);
      expect(decision.effectiveTrigger, DateTime(2026, 12, 13, 3, 0));
    });
  });

  group('garden voice + priming rule', () {
    test('copy is warm تو, named garden titles the notification', () {
      final named = GardenNotificationCopy.taskReminder(
        taskTitle: 'تماس',
        gardenName: 'باغ مهتاب',
      );
      expect(named.title, 'باغ مهتاب');
      expect(named.body, contains('منتظرته'));
      final watering = GardenNotificationCopy.watering(habitTitle: 'مطالعه');
      expect(watering.body, contains('تشنه'));
      for (final text in [named.body, watering.body, watering.title]) {
        expect(text, isNot(contains('در خطر')));
        expect(text, isNot(contains('شکست')));
      }
    });

    test('priming offered once, never after decline or grant', () {
      expect(
        shouldOfferPriming(primingSeen: false, permissionGranted: false),
        isTrue,
      );
      expect(
        shouldOfferPriming(primingSeen: true, permissionGranted: false),
        isFalse,
      );
      expect(
        shouldOfferPriming(primingSeen: false, permissionGranted: true),
        isFalse,
      );
    });
  });

  group('scheduler enforcement', () {
    late AppDatabase db;
    late _FakeService fake;

    setUp(() async {
      SharedPreferences.setMockInitialValues({
        PersonalizationKeys.gardenName: 'باغ مهتاب',
      });
      db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      fake = _FakeService();
      for (final id in ['a', 'b', 'c']) {
        await db.customInsert(
          'INSERT INTO tasks (id, title, created_at, updated_at) '
          'VALUES (?, ?, 0, 0)',
          variables: [Variable.withString(id), Variable.withString(id)],
        );
      }
    });

    test('cap 2/day: third recorded capped, not scheduled', () async {
      final scheduler = NotificationScheduler(
        fake,
        NotificationStore(db),
        policy: const NotificationPolicy(),
      );
      final now = DateTime(2026, 12, 13, 8, 0);
      expect(
        await scheduler.syncTaskReminder(
          _task('a', DateTime(2026, 12, 13, 10, 0)),
          notificationsEnabled: true,
          now: now,
        ),
        isTrue,
      );
      expect(
        await scheduler.syncTaskReminder(
          _task('b', DateTime(2026, 12, 13, 12, 0)),
          notificationsEnabled: true,
          now: now,
        ),
        isTrue,
      );
      expect(
        await scheduler.syncTaskReminder(
          _task('c', DateTime(2026, 12, 13, 14, 0)),
          notificationsEnabled: true,
          now: now,
        ),
        isFalse,
      );
      expect(fake.scheduled.keys, containsAll(['a', 'b']));
      expect(fake.scheduled.containsKey('c'), isFalse);
      expect(fake.titles['a'], 'باغ مهتاب');
      final rows = await NotificationStore(db).listAll();
      final capped = rows.firstWhere((r) => r.read<String?>('task_id') == 'c');
      expect(capped.read<String>('status'), 'capped');
    });

    test('quiet trigger defers to profile wake time', () async {
      await db.customInsert(
        'INSERT INTO profiles (id, display_name, wake_time, sleep_time, '
        'created_at, updated_at) VALUES (?, ?, ?, ?, 0, 0)',
        variables: [
          Variable.withString('local-profile'),
          Variable.withString('سارا'),
          Variable.withString('05:30'),
          Variable.withString('22:30'),
        ],
      );
      // No injected policy: quiet hours derive from the profile.
      final scheduler = NotificationScheduler(fake, NotificationStore(db));
      final accepted = await scheduler.syncTaskReminder(
        _task('a', DateTime(2026, 12, 13, 23, 30)),
        notificationsEnabled: true,
        now: DateTime(2026, 12, 13, 20, 0),
      );
      expect(accepted, isTrue);
      expect(fake.scheduled['a'], DateTime(2026, 12, 14, 5, 30));
    });
  });

  test('garden name persists in personalization storage', () async {
    SharedPreferences.setMockInitialValues({});
    final controller = PersonalizationController();
    await controller.ensureLoaded();
    await controller.setGardenName('  باغ مهتاب  ');
    expect(controller.state.gardenName, 'باغ مهتاب');
    final reloaded = PersonalizationController();
    await reloaded.ensureLoaded();
    expect(reloaded.state.gardenName, 'باغ مهتاب');
    expect(gardenNameSuggestions, isNotEmpty);
  });

  testWidgets('priming shows exact preview copy, cap and quiet hours', (
    tester,
  ) async {
    var enabled = 0;
    var declined = 0;
    await tester.pumpWidget(
      _harness(
        SingleChildScrollView(
          child: NotificationPrimingCard(
            gardenName: 'باغ مهتاب',
            onEnable: () => enabled++,
            onDecline: () => declined++,
          ),
        ),
      ),
    );
    await tester.pump();
    // Preview == real builders, byte for byte.
    expect(
      find.text(
        GardenNotificationCopy.watering(
          habitTitle: 'مطالعه',
          gardenName: 'باغ مهتاب',
        ).body,
      ),
      findsOneWidget,
    );
    expect(find.textContaining('روزی حداکثر ۲'), findsOneWidget);
    expect(find.textContaining('۲۳:۰۰ تا ۰۷:۰۰'), findsOneWidget);
    await tester.ensureVisible(find.text('فعلاً نه'));
    await tester.tap(find.text('فعلاً نه'));
    expect(declined, 1);
    await tester.ensureVisible(find.text('فعال کن'));
    await tester.tap(find.text('فعال کن'));
    expect(enabled, 1);
  });

  testWidgets('press scale 98%, off in performance mode', (tester) async {
    Future<double> pressedScale(PerformanceMode mode) async {
      await tester.pumpWidget(
        _harness(
          const Center(
            child: GardenPressable(
              child: SizedBox(width: 100, height: 56, child: Text('چیپ')),
            ),
          ),
          performanceMode: mode,
        ),
      );
      await tester.pump();
      final gesture = await tester.startGesture(
        tester.getCenter(find.text('چیپ')),
      );
      await tester.pump(const Duration(milliseconds: 250));
      final scale = tester
          .widget<AnimatedScale>(find.byType(AnimatedScale))
          .scale;
      await gesture.up();
      await tester.pump();
      return scale;
    }

    expect(await pressedScale(PerformanceMode.off), 0.98);
    expect(await pressedScale(PerformanceMode.on), 1);
  });

  testWidgets('habit check-in above the fold at 390x844, one tap waters', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      _harness(
        ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            LivingHeader(now: DateTime(2026, 12, 13, 9, 0)),
            const SizedBox(height: 16),
            const HabitCheckInStrip(),
          ],
        ),
        overrides: [
          habitsControllerProvider.overrideWith(_FakeHabits.new),
          personalizationProvider.overrideWith(
            (ref) => PersonalizationController(
              initial: const PersonalizationState(
                loaded: true,
                gardenName: 'باغ مهتاب',
              ),
            ),
          ),
        ],
      ),
    );
    await tester.pump();
    // Greeting carries the garden name.
    expect(find.textContaining('باغبانِ باغ مهتاب'), findsOneWidget);
    final stripBottom = tester.getBottomLeft(find.byType(HabitCheckInStrip)).dy;
    expect(stripBottom, lessThan(844));
    expect(find.text('مطالعه'), findsOneWidget);
    // Not watered yet; one tap waters it. v8 shortened the strip
    // copy: the tile status flips to «آبیاری شد» and the header
    // count reaches the full total.
    expect(find.text('آبیاری شد'), findsNothing);
    await tester.tap(find.text('مطالعه'));
    await tester.pump();
    expect(find.text('۱ از ۱'), findsOneWidget);
    // Let the ~900ms celebration pill (also «آبیاری شد») finish so
    // the remaining match is the tile's own status line.
    await tester.pump(const Duration(milliseconds: 950));
    expect(find.text('آبیاری شد'), findsOneWidget);
  });
}
