import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/home_widget/home_widget_bridge.dart';
import 'package:personal_life_os/core/logic/dates.dart';
import 'package:personal_life_os/core/navigation/nav_model.dart';
import 'package:personal_life_os/features/habits/habit_repository.dart';
import 'package:personal_life_os/features/tasks/task_models.dart';

/// Track A3: home-screen widget summary computation,
/// serialization, publish gating, tap-target parsing and the
/// MethodChannel client. Native rendering / PendingIntents need
/// CI + a real launcher; everything testable in Dart is here.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final now = DateTime(2026, 12, 12, 14, 30);

  TaskItem task({required String id, DateTime? dueAt, bool completed = false}) {
    return TaskItem(
      id: id,
      title: id,
      dueAt: dueAt,
      completed: completed,
      createdAt: now,
      updatedAt: now,
    );
  }

  HabitProgress habit(String id, {required bool todayDone}) {
    return HabitProgress(
      habit: HabitItem(
        id: id,
        title: id,
        targetPerWeek: 7,
        createdAt: now,
        updatedAt: now,
      ),
      checkedDays: const {},
      todayDone: todayDone,
      streak: 0,
      weekDone: 0,
    );
  }

  group('computeHomeWidgetSummary', () {
    test('counts open tasks due today and overdue only', () {
      final summary = computeHomeWidgetSummary(
        tasks: [
          task(id: 'today-open', dueAt: DateTime(2026, 12, 12, 9)),
          task(id: 'today-late', dueAt: DateTime(2026, 12, 12, 23, 59)),
          task(id: 'overdue-open', dueAt: DateTime(2026, 12, 10, 9)),
          task(
            id: 'today-done',
            dueAt: DateTime(2026, 12, 12, 9),
            completed: true,
          ),
          task(
            id: 'overdue-done',
            dueAt: DateTime(2026, 12, 10, 9),
            completed: true,
          ),
          task(id: 'tomorrow', dueAt: DateTime(2026, 12, 13, 9)),
          task(id: 'undated'),
        ],
        habits: const [],
        now: now,
      );
      expect(summary.tasksRemaining, 3);
      expect(summary.dayEpochValue, dayEpoch(now));
      expect(summary.updatedAt, now);
    });

    test('counts habits not yet watered today, with total', () {
      final summary = computeHomeWidgetSummary(
        tasks: const [],
        habits: [
          habit('a', todayDone: true),
          habit('b', todayDone: false),
          habit('c', todayDone: false),
        ],
        now: now,
      );
      expect(summary.habitsRemaining, 2);
      expect(summary.habitsTotal, 3);
    });

    test('empty data is all zeros', () {
      final summary = computeHomeWidgetSummary(
        tasks: const [],
        habits: const [],
        now: now,
      );
      expect(summary.tasksRemaining, 0);
      expect(summary.habitsRemaining, 0);
      expect(summary.habitsTotal, 0);
    });
  });

  group('serialization', () {
    test('round-trips through the channel map', () {
      final original = HomeWidgetSummary(
        tasksRemaining: 3,
        habitsRemaining: 2,
        habitsTotal: 5,
        updatedAt: now,
        dayEpochValue: dayEpoch(now),
      );
      final restored = HomeWidgetSummary.fromMap(original.toChannelMap());
      expect(restored, original);
    });

    test('channel map uses the native contract keys', () {
      final map = HomeWidgetSummary(
        tasksRemaining: 1,
        habitsRemaining: 1,
        habitsTotal: 2,
        updatedAt: now,
        dayEpochValue: 42,
      ).toChannelMap();
      expect(map.keys.toSet(), {
        'tasksRemaining',
        'habitsRemaining',
        'habitsTotal',
        'updatedAtMillis',
        'dayEpoch',
      });
      expect(map['updatedAtMillis'], now.millisecondsSinceEpoch);
    });

    test('fromMap tolerates missing, mistyped and negative values', () {
      final summary = HomeWidgetSummary.fromMap({
        'tasksRemaining': -4,
        'habitsRemaining': 9,
        'habitsTotal': 3,
        'updatedAtMillis': 'not-a-number',
        // dayEpoch missing entirely
      });
      expect(summary.tasksRemaining, 0);
      // Remaining is clamped to the known total.
      expect(summary.habitsRemaining, 3);
      expect(summary.habitsTotal, 3);
      expect(summary.dayEpochValue, 0);
    });
  });

  group('HomeWidgetPublishGate', () {
    HomeWidgetSummary summary({
      int tasks = 1,
      int day = 100,
      required DateTime at,
    }) {
      return HomeWidgetSummary(
        tasksRemaining: tasks,
        habitsRemaining: 0,
        habitsTotal: 0,
        updatedAt: at,
        dayEpochValue: day,
      );
    }

    test('first publish always goes out; identical counts skip', () {
      final gate = HomeWidgetPublishGate();
      final first = summary(at: now);
      expect(gate.shouldPublish(first), isTrue);
      gate.markPublished(first);
      // Same counts, later timestamp: no broadcast churn.
      expect(
        gate.shouldPublish(summary(at: now.add(const Duration(hours: 1)))),
        isFalse,
      );
      // Forced (start/resume) refreshes the timestamp anyway.
      expect(
        gate.shouldPublish(
          summary(at: now.add(const Duration(hours: 1))),
          force: true,
        ),
        isTrue,
      );
    });

    test('count or day change republishes', () {
      final gate = HomeWidgetPublishGate();
      gate.markPublished(summary(at: now));
      expect(gate.shouldPublish(summary(tasks: 2, at: now)), isTrue);
      expect(gate.shouldPublish(summary(day: 101, at: now)), isTrue);
    });
  });

  group('HomeWidgetTarget.parse', () {
    test('parses the three widget targets to shell pages', () {
      expect(HomeWidgetTarget.parse('today'), HomeWidgetTarget.today);
      expect(HomeWidgetTarget.parse('garden'), HomeWidgetTarget.garden);
      expect(HomeWidgetTarget.parse('focus'), HomeWidgetTarget.focus);
      expect(HomeWidgetTarget.today.page, NavPage.home);
      expect(HomeWidgetTarget.garden.page, NavPage.gardenHub);
      expect(HomeWidgetTarget.focus.page, NavPage.focus);
      // Focus is a child of برنامه; garden hub is the باغ tab.
      expect(groupOfPage(HomeWidgetTarget.focus.page), MobileNavGroup.work);
      expect(groupOfPage(HomeWidgetTarget.garden.page), MobileNavGroup.growth);
    });

    test('tolerates case and whitespace, rejects junk', () {
      expect(HomeWidgetTarget.parse(' Garden '), HomeWidgetTarget.garden);
      expect(HomeWidgetTarget.parse(null), isNull);
      expect(HomeWidgetTarget.parse(''), isNull);
      expect(HomeWidgetTarget.parse('settings'), isNull);
      expect(HomeWidgetTarget.parse(42), isNull);
    });
  });

  group('HomeWidgetBridge channel client', () {
    const channel = MethodChannel('test/home_widget');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    tearDown(() {
      messenger.setMockMethodCallHandler(channel, null);
    });

    test('publish sends the summary map and returns native result', () async {
      MethodCall? seen;
      messenger.setMockMethodCallHandler(channel, (call) async {
        seen = call;
        return true;
      });
      final bridge = HomeWidgetBridge(channel: channel, isAndroid: true);
      final ok = await bridge.publish(
        HomeWidgetSummary(
          tasksRemaining: 3,
          habitsRemaining: 2,
          habitsTotal: 5,
          updatedAt: now,
          dayEpochValue: dayEpoch(now),
        ),
      );
      expect(ok, isTrue);
      expect(seen?.method, 'updateSummary');
      final args = seen?.arguments as Map<Object?, Object?>;
      expect(args['tasksRemaining'], 3);
      expect(args['habitsRemaining'], 2);
    });

    test('initialTarget parses the native reply', () async {
      messenger.setMockMethodCallHandler(channel, (call) async {
        expect(call.method, 'getInitialTarget');
        return 'focus';
      });
      final bridge = HomeWidgetBridge(channel: channel, isAndroid: true);
      expect(await bridge.initialTarget(), HomeWidgetTarget.focus);
    });

    test('non-Android and channel failures are silent no-ops', () async {
      final offBridge = HomeWidgetBridge(channel: channel, isAndroid: false);
      expect(
        await offBridge.publish(
          HomeWidgetSummary(
            tasksRemaining: 0,
            habitsRemaining: 0,
            habitsTotal: 0,
            updatedAt: now,
            dayEpochValue: 0,
          ),
        ),
        isFalse,
      );
      expect(await offBridge.initialTarget(), isNull);

      messenger.setMockMethodCallHandler(channel, (call) async {
        throw PlatformException(code: 'unavailable');
      });
      final bridge = HomeWidgetBridge(channel: channel, isAndroid: true);
      expect(await bridge.initialTarget(), isNull);
    });
  });
}
