import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/habits/habit_repository.dart';
import '../../features/habits/habits_controller.dart';
import '../billing/entitlement.dart';
import '../billing/entitlement_controller.dart';
import '../../features/tasks/task_models.dart';
import '../../features/tasks/tasks_controller.dart';
import '../logic/dates.dart';
import '../navigation/nav_model.dart';

/// Android home-screen widget bridge (Track A3) — Dart half.
///
/// Native half: `HomeWidgetChannel.kt` (MethodChannel
/// `ir.misan.lifeos/home_widget`) + `GardenHomeWidgetProvider.kt`
/// (AppWidgetProvider / RemoteViews) under
/// `android/app/src/main/kotlin/ir/misan/lifeos/personal_life_os/`.
///
/// Data flow: Flutter computes a tiny [HomeWidgetSummary] (tasks
/// remaining today, habits not yet watered today, updated-at, day)
/// and sends it over the channel; native code stores it in a
/// dedicated SharedPreferences file (`lifeos_home_widget`) and
/// broadcasts an APPWIDGET_UPDATE so every placed widget re-reads
/// it. No new dependency: raw Kotlin + MethodChannel only.
///
/// Freshness model (honest): the widget shows the LAST-KNOWN counts
/// from the most recent publish — on app start, on resume, and
/// whenever the tasks/habits controllers change. There is no live
/// timer and no background Dart execution, so counts can be stale
/// while the app stays closed (e.g. a task completed elsewhere, or
/// midnight passing). Two guards keep that honest instead of
/// silently wrong:
///  * the widget renders «آخرین به‌روزرسانی» with the publish time;
///  * if the stored day is not today, the widget hides the counts
///    («—») and asks the user to open the app, rather than showing
///    yesterday's numbers as today's. The 30-minute system update
///    period re-renders it so the day rollover is picked up even
///    without opening the app.
///
/// Tap routing: each widget area launches MainActivity with a
/// target extra (`today` / `garden` / `focus`). Cold start: Dart
/// pulls it once via `getInitialTarget` (native consumes the extra
/// so it cannot re-route later). Warm start: MainActivity's
/// `onNewIntent` forwards it over the channel as `openTarget`.
/// Targets land on the existing 5-tab shell via [goToPage]:
/// امروز → [NavPage.home], باغ → [NavPage.gardenHub] (the garden /
/// watering page), تمرکز → [NavPage.focus] (child of برنامه).
/// The focus shortcut deliberately does NOT auto-start a session:
/// it opens the focus page ready to start, so a stray widget tap
/// can never silently begin (and later alarm) a session the user
/// did not confirm in-app.
///
/// Wiring: [HomeWidgetSync] wraps the shell in `main.dart` (one
/// line). It owns the lifecycle observer, the controller listeners
/// and the routing handler, so no feature page or shell code is
/// touched.

/// Where a widget tap should land.
enum HomeWidgetTarget {
  today('today', NavPage.home),
  garden('garden', NavPage.gardenHub),
  focus('focus', NavPage.focus);

  const HomeWidgetTarget(this.storageValue, this.page);

  /// Value written into the launch-intent extra by the widget.
  final String storageValue;

  /// Shell page this target opens.
  final NavPage page;

  /// Parses an intent-extra value. Unknown / null / blank values
  /// return null (the app then just opens wherever it was).
  static HomeWidgetTarget? parse(Object? raw) {
    if (raw is! String) return null;
    final value = raw.trim().toLowerCase();
    for (final target in values) {
      if (target.storageValue == value) return target;
    }
    return null;
  }
}

/// The small summary the widget renders. Counts are clamped to
/// >= 0 on construction from untrusted maps.
class HomeWidgetSummary {
  const HomeWidgetSummary({
    required this.tasksRemaining,
    required this.habitsRemaining,
    required this.habitsTotal,
    required this.updatedAt,
    required this.dayEpochValue,
  });

  /// Open tasks due today or overdue (still today's work — the
  /// same definition the Today page uses).
  final int tasksRemaining;

  /// Habits not yet checked in today («تشنه»).
  final int habitsRemaining;

  /// Total habits, so the widget can tell "none exist" from
  /// "all watered".
  final int habitsTotal;

  /// When Flutter computed this summary (local time).
  final DateTime updatedAt;

  /// Local day the counts belong to ([dayEpoch] of [updatedAt]).
  /// The widget compares it with its own today to detect staleness
  /// across midnight.
  final int dayEpochValue;

  /// Channel / SharedPreferences keys. Mirrored in
  /// `HomeWidgetContract.kt` — keep both sides in sync.
  static const String keyTasksRemaining = 'tasksRemaining';
  static const String keyHabitsRemaining = 'habitsRemaining';
  static const String keyHabitsTotal = 'habitsTotal';
  static const String keyUpdatedAtMillis = 'updatedAtMillis';
  static const String keyDayEpoch = 'dayEpoch';

  Map<String, Object> toChannelMap() => <String, Object>{
    keyTasksRemaining: tasksRemaining,
    keyHabitsRemaining: habitsRemaining,
    keyHabitsTotal: habitsTotal,
    keyUpdatedAtMillis: updatedAt.millisecondsSinceEpoch,
    keyDayEpoch: dayEpochValue,
  };

  /// Tolerant inverse of [toChannelMap]: missing or mistyped
  /// fields fall back to 0 / epoch instead of throwing, negative
  /// counts clamp to 0, and habitsRemaining never exceeds
  /// habitsTotal when a total is known.
  factory HomeWidgetSummary.fromMap(Map<Object?, Object?> map) {
    int readInt(String key) {
      final value = map[key];
      if (value is int) return value;
      if (value is num) return value.toInt();
      return 0;
    }

    final total = readInt(keyHabitsTotal).clamp(0, 1 << 30);
    var remaining = readInt(keyHabitsRemaining).clamp(0, 1 << 30);
    if (total > 0 && remaining > total) remaining = total;
    return HomeWidgetSummary(
      tasksRemaining: readInt(keyTasksRemaining).clamp(0, 1 << 30),
      habitsRemaining: remaining,
      habitsTotal: total,
      updatedAt: DateTime.fromMillisecondsSinceEpoch(
        readInt(keyUpdatedAtMillis),
      ),
      dayEpochValue: readInt(keyDayEpoch),
    );
  }

  /// True when another summary carries the same counts for the
  /// same day (publish timestamp aside) — used to skip redundant
  /// widget broadcasts.
  bool sameCountsAs(HomeWidgetSummary other) =>
      tasksRemaining == other.tasksRemaining &&
      habitsRemaining == other.habitsRemaining &&
      habitsTotal == other.habitsTotal &&
      dayEpochValue == other.dayEpochValue;

  @override
  bool operator ==(Object other) =>
      other is HomeWidgetSummary &&
      sameCountsAs(other) &&
      updatedAt.millisecondsSinceEpoch ==
          other.updatedAt.millisecondsSinceEpoch;

  @override
  int get hashCode => Object.hash(
    tasksRemaining,
    habitsRemaining,
    habitsTotal,
    dayEpochValue,
    updatedAt.millisecondsSinceEpoch,
  );
}

/// Pure summary computation (unit-tested). [now] is injected so
/// tests can pin "today"; production passes `DateTime.now()`.
///
/// A task counts as remaining when it is open and due today or
/// earlier (overdue work is still today's work, mirroring
/// `TodayPage._todayTasks`). Completed, future-dated and undated
/// tasks do not count.
HomeWidgetSummary computeHomeWidgetSummary({
  required Iterable<TaskItem> tasks,
  required Iterable<HabitProgress> habits,
  required DateTime now,
}) {
  final today = dayEpoch(now);
  var tasksRemaining = 0;
  for (final task in tasks) {
    if (task.completed) continue;
    final dueAt = task.dueAt;
    if (dueAt == null) continue;
    if (dayEpoch(dueAt) <= today) tasksRemaining++;
  }
  var habitsTotal = 0;
  var habitsRemaining = 0;
  for (final habit in habits) {
    habitsTotal++;
    if (!habit.todayDone) habitsRemaining++;
  }
  return HomeWidgetSummary(
    tasksRemaining: tasksRemaining,
    habitsRemaining: habitsRemaining,
    habitsTotal: habitsTotal,
    updatedAt: now,
    dayEpochValue: today,
  );
}

/// Decides whether a summary is worth broadcasting to the widget.
/// Identical counts for the same day are skipped (controller
/// refreshes fire often; the widget must not churn), unless
/// [force] is set (app start / resume, where refreshing the
/// «آخرین به‌روزرسانی» timestamp is the point).
class HomeWidgetPublishGate {
  HomeWidgetSummary? _lastPublished;

  HomeWidgetSummary? get lastPublished => _lastPublished;

  bool shouldPublish(HomeWidgetSummary summary, {bool force = false}) {
    if (force) return true;
    final last = _lastPublished;
    if (last == null) return true;
    return !summary.sameCountsAs(last);
  }

  void markPublished(HomeWidgetSummary summary) {
    _lastPublished = summary;
  }
}

/// MethodChannel client. Every call is best-effort: on
/// non-Android platforms, or when the native side is absent
/// (web / Windows / headless engine), calls return false/null
/// instead of throwing — the widget is an enhancement, never a
/// startup dependency.
class HomeWidgetBridge {
  HomeWidgetBridge({
    MethodChannel channel = const MethodChannel(channelName),
    bool? isAndroid,
  }) : _channel = channel,
       _isAndroid =
           isAndroid ??
           (!kIsWeb && defaultTargetPlatform == TargetPlatform.android);

  static const String channelName = 'ir.misan.lifeos/home_widget';

  final MethodChannel _channel;
  final bool _isAndroid;

  /// Publishes [summary]: native stores it and broadcasts a
  /// widget update. Returns whether native accepted it.
  Future<bool> publish(HomeWidgetSummary summary) async {
    if (!_isAndroid) return false;
    try {
      return await _channel.invokeMethod<bool>(
            'updateSummary',
            summary.toChannelMap(),
          ) ??
          false;
    } catch (_) {
      return false;
    }
  }

  /// Cold-start tap target from the launch intent, consumed
  /// natively so it is delivered exactly once. Null when the app
  /// was opened normally.
  Future<HomeWidgetTarget?> initialTarget() async {
    if (!_isAndroid) return null;
    try {
      final raw = await _channel.invokeMethod<Object?>('getInitialTarget');
      return HomeWidgetTarget.parse(raw);
    } catch (_) {
      return null;
    }
  }

  /// Registers the warm-start tap handler (native `openTarget`
  /// calls from `onNewIntent`). Pass null to unregister.
  void setTargetHandler(void Function(HomeWidgetTarget target)? handler) {
    if (!_isAndroid) return;
    if (handler == null) {
      _channel.setMethodCallHandler(null);
      return;
    }
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openTarget') {
        final target = HomeWidgetTarget.parse(call.arguments);
        if (target != null) handler(target);
      }
      return null;
    });
  }
}

/// Invisible wrapper that keeps the home-screen widget in sync
/// and routes widget taps. Place it around the shell (see
/// `main.dart`); it renders [child] unchanged.
///
/// Publishes when: tasks/habits data first loads (app start),
/// either controller's data changes, and on resume (forced, so
/// the timestamp refreshes; if the day rolled over while the app
/// was backgrounded, controllers are refreshed first so habit
/// check-ins are recomputed for the new day).
class HomeWidgetSync extends ConsumerStatefulWidget {
  const HomeWidgetSync({super.key, required this.child, this.bridge});

  final Widget child;

  /// Injectable for tests; production uses the real channel.
  final HomeWidgetBridge? bridge;

  @override
  ConsumerState<HomeWidgetSync> createState() => _HomeWidgetSyncState();
}

class _HomeWidgetSyncState extends ConsumerState<HomeWidgetSync>
    with WidgetsBindingObserver {
  late final HomeWidgetBridge _bridge = widget.bridge ?? HomeWidgetBridge();
  final HomeWidgetPublishGate _gate = HomeWidgetPublishGate();
  bool _publishScheduled = false;
  bool _forceNextPublish = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _bridge.setTargetHandler(_routeTo);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_routeInitialTarget());
      _schedulePublish(force: true);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _bridge.setTargetHandler(null);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) return;
    final lastDay = _gate.lastPublished?.dayEpochValue;
    if (lastDay != null && lastDay != dayEpoch(DateTime.now())) {
      // Midnight passed while backgrounded: habit `todayDone`
      // flags are from yesterday. Refresh both controllers; the
      // listeners below publish once fresh data lands.
      unawaited(ref.read(tasksControllerProvider.notifier).refresh());
      unawaited(ref.read(habitsControllerProvider.notifier).refresh());
    }
    _schedulePublish(force: true);
  }

  void _routeTo(HomeWidgetTarget target) {
    if (!mounted) return;
    goToPage(ref, target.page);
  }

  Future<void> _routeInitialTarget() async {
    final target = await _bridge.initialTarget();
    if (target != null) _routeTo(target);
  }

  /// Coalesces bursts (tasks + habits changing in the same frame)
  /// into one publish on the next microtask.
  void _schedulePublish({bool force = false}) {
    if (force) _forceNextPublish = true;
    if (_publishScheduled) return;
    _publishScheduled = true;
    scheduleMicrotask(() {
      _publishScheduled = false;
      final forced = _forceNextPublish;
      _forceNextPublish = false;
      unawaited(_publishNow(force: forced));
    });
  }

  Future<void> _publishNow({required bool force}) async {
    if (!mounted) return;
    // Phase 2: live widget counts are premium
    // (PremiumFeature.homeWidget). Free builds publish nothing —
    // never fake zero counts — so a placed widget keeps its
    // last-known state, then its stale-day guard hides the counts
    // and asks the user to open the app. Grandfathered/trial/
    // premium users publish exactly as before.
    final entitlement = ref.read(entitlementControllerProvider).entitlement;
    if (!entitlement.hasFeature(
      PremiumFeature.homeWidget,
      now: DateTime.now(),
    )) {
      return;
    }
    final tasks = ref.read(tasksControllerProvider).valueOrNull?.tasks;
    final habits = ref.read(habitsControllerProvider).valueOrNull;
    // Wait until both have loaded at least once; publishing a
    // half-known summary would flash wrong counts on the widget.
    if (tasks == null || habits == null) return;
    final summary = computeHomeWidgetSummary(
      tasks: tasks,
      habits: habits,
      now: DateTime.now(),
    );
    if (!_gate.shouldPublish(summary, force: force)) return;
    if (await _bridge.publish(summary)) {
      _gate.markPublished(summary);
    }
  }

  @override
  Widget build(BuildContext context) {
    // Any data change in either controller republishes (the gate
    // drops no-op repeats). Loading/error transitions carry no
    // new counts, so only data states schedule a publish.
    ref.listen(tasksControllerProvider, (previous, next) {
      if (next.hasValue) _schedulePublish();
    });
    ref.listen(habitsControllerProvider, (previous, next) {
      if (next.hasValue) _schedulePublish();
    });
    // Trial/purchase/grandfathering changes republish immediately
    // so a newly-premium widget lights up without an app restart.
    ref.listen(entitlementControllerProvider, (previous, next) {
      if (previous?.entitlement != next.entitlement) {
        _schedulePublish(force: true);
      }
    });
    return widget.child;
  }
}
