import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/design_system/garden_plant.dart';
import 'package:personal_life_os/core/focus/focus_logic.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/features/focus/focus_controller.dart';
import 'package:personal_life_os/features/focus/focus_growth.dart';
import 'package:personal_life_os/features/focus/focus_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

FocusSession _session({
  required String type,
  required String status,
  int? realMinutes,
}) {
  final now = DateTime(2026, 12, 12, 10);
  return FocusSession(
    id: '$type-$status-$realMinutes',
    type: type,
    phase: 'focus',
    startedAt: now,
    plannedMinutes: 25,
    realMinutes: realMinutes,
    status: status,
    distractions: 0,
    createdAt: now,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('stage mapping by progress fraction', () {
    test('thresholds: seed -> sprout -> sapling -> growing -> bloom', () {
      expect(focusStageForFraction(0), PlantStage.seed);
      expect(focusStageForFraction(0.09), PlantStage.seed);
      expect(focusStageForFraction(0.10), PlantStage.sprout);
      expect(focusStageForFraction(0.34), PlantStage.sprout);
      expect(focusStageForFraction(0.35), PlantStage.sapling);
      expect(focusStageForFraction(0.64), PlantStage.sapling);
      expect(focusStageForFraction(0.65), PlantStage.growing);
      expect(focusStageForFraction(0.89), PlantStage.growing);
      expect(focusStageForFraction(0.90), PlantStage.blooming);
      expect(focusStageForFraction(1), PlantStage.blooming);
    });

    test('fraction clamps and never regresses', () {
      expect(focusStageForFraction(-1), PlantStage.seed);
      expect(focusStageForFraction(2), PlantStage.blooming);
      var previous = -1;
      for (var i = 0; i <= 100; i++) {
        final stage = focusStageForFraction(i / 100).index;
        expect(stage, greaterThanOrEqualTo(previous));
        previous = stage;
      }
    });

    test('fraction from elapsed/planned, overtime capped', () {
      expect(focusGrowthFraction(elapsedSeconds: 0, plannedMinutes: 25), 0);
      expect(focusGrowthFraction(elapsedSeconds: 750, plannedMinutes: 25), 0.5);
      expect(focusGrowthFraction(elapsedSeconds: 99999, plannedMinutes: 25), 1);
      expect(focusGrowthFraction(elapsedSeconds: 60, plannedMinutes: 0), 0);
    });
  });

  group('pause behavior (wither-free)', () {
    final started = DateTime(2026, 12, 12, 10);

    FocusTimerState state({
      required FocusTimerStatus status,
      int? pausedRemainingSeconds,
      FocusPhase phase = FocusPhase.focus,
    }) {
      return FocusTimerState(
        settings: FocusSettings.defaults(),
        phase: phase,
        status: status,
        startedAt: started,
        endsAt: started.add(const Duration(minutes: 25)),
        pausedRemainingSeconds: pausedRemainingSeconds,
        plannedMinutes: 25,
      );
    }

    test('paused growth is frozen however much wall time passes', () {
      // Paused with 15 minutes remaining of 25 -> 40% grown.
      final paused = state(
        status: FocusTimerStatus.paused,
        pausedRemainingSeconds: 15 * 60,
      );
      final atPause = focusGrowthFractionForState(
        paused,
        started.add(const Duration(minutes: 10)),
      );
      final muchLater = focusGrowthFractionForState(
        paused,
        started.add(const Duration(days: 3)),
      );
      expect(atPause, closeTo(0.4, 0.001));
      expect(muchLater, atPause);
      expect(focusStageForFraction(muchLater), PlantStage.sapling);
    });

    test('paused flow growth is frozen at the elapsed seconds', () {
      final pausedFlow = state(
        status: FocusTimerStatus.paused,
        pausedRemainingSeconds: 20 * 60,
        phase: FocusPhase.flowFocus,
      );
      final fraction = focusGrowthFractionForState(
        pausedFlow,
        started.add(const Duration(days: 1)),
      );
      expect(fraction, closeTo(0.8, 0.001));
    });

    test('idle is a seed, pending break is a planted bloom', () {
      final idle = FocusTimerState(settings: FocusSettings.defaults());
      expect(focusGrowthFractionForState(idle, started), 0);
      final pending = idle.copyWith(pendingBreak: true);
      expect(focusGrowthFractionForState(pending, started), 1);
    });

    test('long flow caps at bloom, never resets', () {
      final flow = state(
        status: FocusTimerStatus.running,
        phase: FocusPhase.flowFocus,
      );
      final fraction = focusGrowthFractionForState(
        flow,
        started.add(const Duration(hours: 3)),
      );
      expect(fraction, 1);
    });
  });

  group('grove aggregation', () {
    test('pure aggregation: complete plants, partial minutes count', () {
      final grove = aggregateFocusGrove([
        _session(type: 'focus', status: 'complete', realMinutes: 25),
        _session(type: 'flow', status: 'complete', realMinutes: 40),
        _session(type: 'focus', status: 'partial', realMinutes: 10),
        _session(type: 'focus', status: 'skipped', realMinutes: 5),
        _session(type: 'break', status: 'complete', realMinutes: 5),
        _session(type: 'focus', status: 'running', realMinutes: null),
      ]);
      expect(grove.plantedTrees, 2);
      expect(grove.totalMinutes, 75);
    });

    test('repository SQL aggregate matches over real rows', () async {
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      final repo = FocusRepository(db);

      Future<void> addSession(
        String type,
        FocusPhase phase,
        String status,
        int realMinutes,
      ) async {
        final id = await repo.startSession(
          type: type,
          phase: phase,
          plannedMinutes: 25,
        );
        await repo.finishSession(id, status: status, realMinutes: realMinutes);
      }

      await addSession('focus', FocusPhase.focus, 'complete', 25);
      await addSession('flow', FocusPhase.flowFocus, 'complete', 40);
      await addSession('focus', FocusPhase.focus, 'partial', 10);
      await addSession('break', FocusPhase.shortBreak, 'complete', 5);
      final deleted = await repo.startSession(
        type: 'focus',
        phase: FocusPhase.focus,
        plannedMinutes: 25,
      );
      await repo.finishSession(deleted, status: 'complete', realMinutes: 25);
      await repo.deleteSession(deleted);

      final grove = await repo.groveStats();
      expect(grove.plantedTrees, 2);
      expect(grove.totalMinutes, 75);
    });
  });
}
