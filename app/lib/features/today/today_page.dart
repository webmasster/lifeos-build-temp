import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/coach/coach_models.dart';
import '../../core/design_system/garden_components.dart';
import '../../core/focus/focus_logic.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/logic/dates.dart';
import '../../core/logic/task_logic.dart';
import '../../core/navigation/nav_model.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../coach/coach_controller.dart';
import '../focus/focus_controller.dart';
import '../garden_growth/garden_growth_widgets.dart';
import '../habits/habit_repository.dart';
import '../habits/habits_controller.dart';
import '../tasks/program_garden_widgets.dart'
    show
        GardenProgramBackground,
        V6TaskRow,
        deferTaskWithUndo,
        deleteTaskWithUndo,
        programClayImage;
import '../tasks/quick_add_bar.dart';
import '../tasks/task_editor_sheet.dart';
import '../tasks/task_models.dart';
import '../hubs/garden_v2_kit.dart';
import '../tasks/tasks_controller.dart';
import 'habit_checkin_strip.dart';
import 'living_header.dart';
import 'mood_store.dart';
import 'superapp_essentials.dart';

/// The Living Garden Today page, v6 «Iconly style»: mesh hero
/// with one giant real number (tasks or habits done/total,
/// switched by the frosted segmented pill), one-tap 3D-plant
/// watering above the fold, mood check-in, two honest stat cards
/// (best habit streak, day score) with gradient progress,
/// quick-add + today's tasks with animated check + swipe
/// defer/delete + Undo, one-tap focus (the screen's one black
/// pill primary), one rule-based coach suggestion, and the
/// subtle level strip. Every number comes from the existing
/// controllers — no mock data, no fake buttons; empty states say
/// so honestly. No new BackdropFilter on this page.
///
/// [now] is injectable for tests/screenshots (header phase and
/// greeting). Data still reads the real providers.
class TodayPage extends ConsumerStatefulWidget {
  const TodayPage({super.key, this.now});

  final DateTime? now;

  @override
  ConsumerState<TodayPage> createState() => _TodayPageState();
}

class _TodayPageState extends ConsumerState<TodayPage> {
  AppStrings get strings => ref.read(appStringsProvider);
  final _scrollController = ScrollController();
  final _parallax = ValueNotifier<double>(0);

  /// Hero segment: 0 = کارها, 1 = عادت‌ها. Switches the giant
  /// number between two real done/total facts.
  int _heroSegment = 0;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(() {
      final offset = _scrollController.offset;
      // Only the header rebuilds on scroll (ValueListenableBuilder
      // below); the rest of the page never repaints for parallax.
      if ((offset - _parallax.value).abs() > 2) {
        _parallax.value = offset;
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _parallax.dispose();
    super.dispose();
  }

  Future<void> _refreshAll() async {
    await Future.wait([
      ref.read(tasksControllerProvider.notifier).refresh(),
      ref.read(habitsControllerProvider.notifier).refresh(),
      ref.read(coachControllerProvider.notifier).refresh(),
      ref.read(focusControllerProvider.notifier).refresh(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksControllerProvider);
    final habitsAsync = ref.watch(habitsControllerProvider);

    return GardenProgramBackground(
      child: RefreshIndicator(
        onRefresh: _refreshAll,
        child: ListView(
          key: const ValueKey('today-list'),
          controller: _scrollController,
          physics: const AlwaysScrollableScrollPhysics(),
          padding: EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s16,
            GardenSpace.page,
            // + floating-dock clearance (shell republishes it as
            // MediaQuery padding.bottom) so the last card can
            // rest above the capsule while content still scrolls
            // underneath the chrome glass.
            GardenSpace.s24 + MediaQuery.paddingOf(context).bottom,
          ),
          // Hierarchy (agency audit P0): the first screen answers
          // «الان چه؟ بعدی چه؟ ظرفیت امروز چقدر؟» — hero with the
          // next task → quick-add + today's tasks with the
          // capacity line → one-tap focus. Habit watering, mood,
          // stats, coach and level are feedback layers BELOW the
          // day plan, never above it.
          children: [
            GardenV2Entrance(
              index: 0,
              child: ValueListenableBuilder<double>(
                valueListenable: _parallax,
                builder: (context, offset, _) => _hero(
                  context,
                  tasksAsync,
                  habitsAsync,
                  parallaxOffset: offset,
                ),
              ),
            ),
            const SizedBox(height: GardenSpace.s16),
            GardenV2Entrance(index: 1, child: _tasksCard(context, tasksAsync)),
            const SizedBox(height: GardenSpace.sectionGap),
            GardenV2Entrance(index: 2, child: _focusCard(context)),
            const SizedBox(height: GardenSpace.sectionGap),
            // Superapp home: one real signal from the money and
            // notes internal apps, below the day plan and focus.
            const GardenV2Entrance(
              index: 3,
              child: SuperAppEssentials(),
            ),
            const SizedBox(height: GardenSpace.sectionGap),
            // Growth feedback layer: habit watering lives below
            // the plan it rewards, not above it.
            const GardenV2Entrance(index: 4, child: HabitCheckInStrip()),
            const SizedBox(height: GardenSpace.sectionGap),
            GardenV2Entrance(index: 5, child: _moodCard(context)),
            const SizedBox(height: GardenSpace.sectionGap),
            GardenV2Entrance(
              index: 6,
              child: _bentoRow(context, tasksAsync, habitsAsync),
            ),
            const SizedBox(height: GardenSpace.sectionGap),
            GardenV2Entrance(index: 7, child: _coachCard(context)),
            const SizedBox(height: GardenSpace.sectionGap),
            // Subtle garden-level progress last (free; full level
            // card and badges live in «من»).
            const GardenV2Entrance(index: 8, child: GardenLevelTodayStrip()),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------- hero

  /// Mesh hero: giant done/total for the selected segment, the
  /// greeting + one honest fact as quiet label, gradient progress
  /// for the same real fraction. Loading/error/empty say so —
  /// never a fake ۰ از ۰.
  Widget _hero(
    BuildContext context,
    AsyncValue<({List<TaskItem> tasks, List<ProjectItem> projects})> tasksAsync,
    AsyncValue<List<HabitProgress>> habitsAsync, {
    required double parallaxOffset,
  }) {
    final showTasks = _heroSegment == 0;
    String value;
    String fact;
    double? progress;
    if (showTasks) {
      final tasks = tasksAsync.valueOrNull?.tasks;
      if (tasksAsync.isLoading && tasks == null) {
        value = '…';
        fact = strings.hubLoading;
      } else if (tasksAsync.hasError || tasks == null) {
        value = '—';
        fact = strings.loadError;
      } else {
        final today = _todayTasks(tasks);
        final done = today.where((t) => t.completed).length;
        if (today.isEmpty) {
          value = '—';
          fact = strings.todayTasksEmpty;
        } else {
          value =
              '${strings.number(done)} ${strings.ofLabel} '
              '${strings.number(today.length)}';
          progress = done / today.length;
          final next = today.where((t) => !t.completed).firstOrNull;
          fact = next == null
              ? strings.allTodayTasksDone
              : '${strings.nextTaskPrefix}: ${next.title}';
        }
      }
    } else {
      final habits = habitsAsync.valueOrNull;
      if (habitsAsync.isLoading && habits == null) {
        value = '…';
        fact = strings.hubLoading;
      } else if (habitsAsync.hasError || habits == null) {
        value = '—';
        fact = strings.loadError;
      } else if (habits.isEmpty) {
        value = '—';
        fact = strings.todayNoHabitStreak;
      } else {
        final done = habits.where((h) => h.todayDone).length;
        value =
            '${strings.number(done)} ${strings.ofLabel} '
            '${strings.number(habits.length)}';
        progress = done / habits.length;
        final thirsty = habits.length - done;
        fact = thirsty == 0
            ? strings.allPlantsWatered
            : '${strings.number(thirsty)} ${strings.plantsWaitingWater}';
      }
    }
    return LivingHeader(
      now: widget.now,
      parallaxOffset: parallaxOffset,
      value: value,
      label: fact,
      segments: [strings.tasksSegment, strings.habitsSegment],
      selectedSegment: _heroSegment,
      onSegmentChanged: (index) => setState(() => _heroSegment = index),
      child: progress == null
          ? null
          : GradientProgressBar(
              value: progress,
              semanticLabel: showTasks
                  ? strings.todayTasksProgress
                  : strings.todayWateringProgress,
            ),
    );
  }

  // ---------------------------------------------------------------- mood

  Widget _moodCard(BuildContext context) {
    final mood = ref.watch(moodStoreProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenV2SectionHeader(compact: true, title: strings.todayMoodTitle),
          const SizedBox(height: GardenSpace.sectionHeaderGap),
          _MoodRow(
            selected: mood,
            onSelected: (selected) =>
                ref.read(moodStoreProvider.notifier).setMood(selected),
          ),
          const SizedBox(height: GardenSpace.s8),
          AnimatedSwitcher(
            duration: gardenV2AnimationsOn(context)
                ? GardenIconMotion.mood
                : Duration.zero,
            child: Text(
              mood == null ? strings.todayMoodHint : strings.todayMoodSaved,
              key: ValueKey(mood == null),
              style: v6.quietLabelStyle(tokens),
            ),
          ),
        ],
      ),
    );
  }

  // --------------------------------------------------------------- bento

  /// Tasks counted for today: due today, plus open overdue ones
  /// (they are still today's work). Completed overdue tasks are
  /// not double-counted into a later day.
  List<TaskItem> _todayTasks(List<TaskItem> tasks) {
    final today =
        tasks
            .where(
              (task) =>
                  isDueToday(task.dueAt) ||
                  (!task.completed &&
                      task.dueAt != null &&
                      isBeforeToday(task.dueAt!)),
            )
            .toList()
          ..sort(
            (a, b) => compareTasks(
              dueA: a.dueAt,
              completedA: a.completed,
              priorityA: a.priority,
              dueB: b.dueAt,
              completedB: b.completed,
              priorityB: b.priority,
            ),
          );
    return today;
  }

  Widget _bentoRow(
    BuildContext context,
    AsyncValue<({List<TaskItem> tasks, List<ProjectItem> projects})> tasksAsync,
    AsyncValue<List<HabitProgress>> habitsAsync,
  ) {
    final habits = habitsAsync.valueOrNull;
    final tasks = tasksAsync.valueOrNull?.tasks;
    final loading = habitsAsync.isLoading || tasksAsync.isLoading;
    final failed = habitsAsync.hasError || tasksAsync.hasError;

    // Streak: the longest current habit streak, labelled as
    // exactly that (never a blended/invented number).
    HabitProgress? best;
    if (habits != null) {
      for (final progress in habits) {
        if (best == null || progress.streak > best.streak) {
          best = progress;
        }
      }
    }
    final streakValue = loading
        ? '…'
        : failed || best == null
        ? '—'
        : '${strings.number(best.streak)} ${strings.daysUnit}';
    final streakCaption = loading
        ? strings.hubLoading
        : failed
        ? strings.loadError
        : best == null
        ? strings.todayNoHabitStreak
        : best.habit.title;

    // Day score: transparent completion of today's tasks (incl.
    // open overdue) + today's habits. No planned items → an
    // honest «—», never a fake ۰٪.
    String scoreValue;
    String scoreCaption;
    if (loading) {
      scoreValue = '…';
      scoreCaption = strings.hubLoading;
    } else if (failed || tasks == null || habits == null) {
      scoreValue = '—';
      scoreCaption = strings.loadError;
    } else {
      final todayTasks = _todayTasks(tasks);
      final doneTasks = todayTasks.where((t) => t.completed).length;
      final doneHabits = habits.where((h) => h.todayDone).length;
      final total = todayTasks.length + habits.length;
      final done = doneTasks + doneHabits;
      if (total == 0) {
        scoreValue = '—';
        scoreCaption = strings.todayDayScoreEmpty;
      } else {
        final percent = (done * 100 / total).round();
        scoreValue = '${strings.number(percent)}${strings.percentUnit}';
        scoreCaption =
            '${strings.number(done)} '
            '${strings.ofLabel} ${strings.number(total)} '
            '${strings.todayScoreCaptionSuffix}';
      }
    }

    // Declutter (v8, owner shot): the two facts share ONE slim
    // card — no clay objects, no second progress bar (the hero
    // already carries the fraction). Each half still taps to
    // its page; semantics announce each fact once.
    Widget fact({
      required String label,
      required String value,
      required String caption,
      required VoidCallback onTap,
    }) {
      return Expanded(
        child: Semantics(
          container: true,
          button: true,
          label: '$label: $value, $caption',
          onTap: onTap,
          child: ExcludeSemantics(
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(GardenV6Tokens.radiusButton),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: StatFact(
                  inCard: false,
                  label: label,
                  value: value,
                  caption: caption,
                ),
              ),
            ),
          ),
        ),
      );
    }

    final textScale = MediaQuery.textScalerOf(context).scale(1);
    return BigCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: textScale > 1.6
          ? Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                fact(
                  label: strings.todayBestHabitStreak,
                  value: streakValue,
                  caption: streakCaption,
                  onTap: () => goToPage(ref, NavPage.habits),
                ),
                const SizedBox(height: GardenSpace.s16),
                fact(
                  label: strings.todayDayScore,
                  value: scoreValue,
                  caption: scoreCaption,
                  onTap: () => goToPage(ref, NavPage.tasks),
                ),
              ],
            )
          : IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  fact(
                    label: strings.todayBestHabitStreak,
                    value: streakValue,
                    caption: streakCaption,
                    onTap: () => goToPage(ref, NavPage.habits),
                  ),
                  const SizedBox(width: GardenSpace.s20),
                  fact(
                    label: strings.todayDayScore,
                    value: scoreValue,
                    caption: scoreCaption,
                    onTap: () => goToPage(ref, NavPage.tasks),
                  ),
                ],
              ),
            ),
    );
  }

  // --------------------------------------------------------------- focus

  Widget _focusCard(BuildContext context) {
    final tokens = context.garden;
    final state = ref.watch(focusControllerProvider);
    final controller = ref.read(focusControllerProvider.notifier);

    // One black pill primary on the whole screen: the focus
    // start/resume/break action. Everything else on امروز is
    // secondary or ghost (v6 scarcity of black).
    final String statusLine;
    final Widget action;
    if (state.loading) {
      statusLine = strings.hubLoading;
      action = const GardenV2Skeleton(rows: 1);
    } else if (state.error != null) {
      statusLine = strings.loadError;
      action = GardenButton(
        label: strings.todayRetry,
        kind: GardenButtonKind.secondary,
        icon: GardenIcons.refreshRounded,
        onPressed: controller.refresh,
      );
    } else if (state.isRunning || state.isPaused) {
      statusLine = state.isPaused ? strings.todayFocusPaused : strings.todayFocusRunning;
      action = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.isPaused) ...[
            BlackPillButton(
              label: strings.todayFocusResume,
              icon: GardenIcons.playArrowRounded,
              onPressed: () async {
                await controller.resume();
              },
            ),
            const SizedBox(height: GardenSpace.s8),
          ],
          GardenButton(
            label: strings.todayFocusOpen,
            kind: GardenButtonKind.secondary,
            expand: true,
            onPressed: () => goToPage(ref, NavPage.focus),
          ),
        ],
      );
    } else if (state.pendingBreak) {
      statusLine = strings.todayFocusBreakReady;
      action = BlackPillButton(
        label: strings.focusStartBreak,
        icon: GardenIcons.coffeeOutlined,
        onPressed: () async {
          await controller.startBreak();
        },
      );
    } else {
      final hasHistory = state.todaySessions > 0 || state.todayMinutes > 0;
      statusLine = hasHistory
          ? '${strings.number(state.todaySessions)} '
                '${strings.focusSessionsUnit} • '
                '${strings.number(state.todayMinutes)} '
                '${strings.focusMinutesShort}'
          : strings.todayFocusIdleCaption;
      action = BlackPillButton(
        // One tap starts the real session in the user's chosen
        // mode (Pomodoro countdown or Flow count-up), exactly as
        // the focus page's start button does.
        label: strings.todayFocusStart,
        icon: GardenIcons.playArrowRounded,
        onPressed: () async {
          if (state.settings.mode == FocusMode.flow) {
            await controller.startFlowFocus();
          } else {
            await controller.startFocus();
          }
        },
      );
    }

    final v6 = context.gardenV6;
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenV2SectionHeader(
            compact: true,
            title: strings.todayFocusTitle,
            trailing: (state.isRunning || state.isPaused)
                ? Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Focus moment: breathing pulse on every
                      // start/pause flip of the real session.
                      AnimatedGardenIcon(
                        icon: GardenIcons.wavesOutlined,
                        active: state.isRunning,
                        moment: GardenIconMoment.focus,
                        trigger: state.isRunning,
                        size: GardenIcon.medium,
                        color: v6.quietText,
                        activeColor: v6.progressEnd,
                      ),
                      const SizedBox(width: GardenSpace.s8),
                      _FocusClock(state: state),
                    ],
                  )
                : null,
          ),
          // Idle with no history says nothing extra: title +
          // start button is the whole card (v8 declutter).
          if (statusLine != strings.todayFocusIdleCaption) ...[
            const SizedBox(height: GardenSpace.sectionHeaderGap),
            Text(
              state.taskTitle == null
                  ? statusLine
                  : '$statusLine • ${state.taskTitle}',
              style: v6.quietLabelStyle(tokens),
            ),
          ],
          const SizedBox(height: GardenSpace.s16),
          action,
        ],
      ),
    );
  }

  // --------------------------------------------------------------- tasks

  /// Realistic-day line (Sunsama lesson): the remaining
  /// estimated load of today, stated plainly, with an overload
  /// nudge past a normal working day. Silent when no task
  /// carries an estimate — never an invented number.
  Widget _capacityLine(
    BuildContext context,
    AsyncValue<({List<TaskItem> tasks, List<ProjectItem> projects})>
    tasksAsync,
  ) {
    final tasks = tasksAsync.valueOrNull?.tasks;
    if (tasks == null) return const SizedBox.shrink();
    final remaining = _todayTasks(tasks)
        .where((task) => !task.completed)
        .fold<int>(0, (sum, task) => sum + (task.estimatedMinutes ?? 0));
    if (remaining <= 0) return const SizedBox.shrink();
    final hours = remaining ~/ 60;
    final minutes = remaining % 60;
    final load = hours == 0
        ? '${strings.number(minutes)} ${strings.minutesUnit}'
        : minutes == 0
        ? '${strings.number(hours)} ${strings.hoursUnit}'
        : '${strings.number(hours)} ${strings.hoursUnit} ${strings.andWord} '
              '${strings.number(minutes)} ${strings.minutesUnit}';
    final overloaded = remaining > 8 * 60;
    final tokens = context.garden;
    return Padding(
      padding: const EdgeInsets.only(top: GardenSpace.s12),
      child: Text(
        overloaded
            ? '${strings.remainingEstimatePrefix}: $load — '
                  '${strings.remainingOverloadedSuffix}'
            : '${strings.remainingEstimatePrefix}: $load',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: overloaded ? tokens.warningText : tokens.mutedText,
          height: 1.8,
          fontWeight: overloaded ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
    );
  }

  Widget _tasksCard(
    BuildContext context,
    AsyncValue<({List<TaskItem> tasks, List<ProjectItem> projects})> tasksAsync,
  ) {
    // Header + quick-add live in one BigCard; the task rows are
    // BigCards of their own on the ground below (no card-in-card).
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BigCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GardenV2SectionHeader(
                compact: true,
                title: strings.todayTasksTitle,
                trailing: GardenButton(
                  label: strings.viewAll,
                  kind: GardenButtonKind.ghost,
                  onPressed: () => goToPage(ref, NavPage.tasks),
                ),
              ),
              const SizedBox(height: GardenSpace.sectionHeaderGap),
              // Persian natural-language quick-add, right where
              // today's tasks are; the editor sheet stays for
              // full detail.
              const QuickAddBar(),
              _capacityLine(context, tasksAsync),
            ],
          ),
        ),
        const SizedBox(height: GardenSpace.cardGap),
        tasksAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.symmetric(vertical: GardenSpace.s8),
            child: GardenV2Skeleton(rows: 3),
          ),
          error: (_, __) => _errorRow(
            context,
            onRetry: () => ref.read(tasksControllerProvider.notifier).refresh(),
          ),
          data: (value) {
            final today = _todayTasks(value.tasks);
            if (today.isEmpty) {
              return _tasksEmptyState(context);
            }
            const visibleCount = 5;
            final visible = today.take(visibleCount).toList();
            final hidden = today.length - visible.length;
            return Column(
              children: [
                for (var i = 0; i < visible.length; i++) ...[
                  if (i > 0) const SizedBox(height: GardenSpace.cardGap),
                  V6TaskRow(
                    title: visible[i].title,
                    subtitle: _taskSubtitle(visible[i]),
                    completed: visible[i].completed,
                    dismissibleKey: ValueKey(visible[i].id),
                    onToggle: () => ref
                        .read(tasksControllerProvider.notifier)
                        .toggleComplete(visible[i]),
                    onDefer: () => deferTaskWithUndo(context, ref, visible[i]),
                    onDelete: () =>
                        deleteTaskWithUndo(context, ref, visible[i]),
                  ),
                ],
                if (hidden > 0) ...[
                  const SizedBox(height: GardenSpace.s4),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: GardenButton(
                      label:
                          '${strings.number(hidden)} '
                          '${strings.todayMoreTasks}',
                      kind: GardenButtonKind.ghost,
                      onPressed: () => goToPage(ref, NavPage.tasks),
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  /// Honest empty state: one clay sprout, one warm line, and a
  /// secondary action — the screen's one black pill primary
  /// stays with focus.
  Widget _tasksEmptyState(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    // Slim empty state (v8): quick-add sits directly above, so
    // no second «وظیفه جدید» button and no giant plant card —
    // one small sprout, one line. The full editor stays
    // reachable from وظایف and the dock «+».
    return BigCard(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      onTap: () => _openTaskEditor(context),
      semanticLabel: strings.noTaskTodayTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          programClayImage('sprout_pot', size: 44),
          const SizedBox(width: GardenSpace.s12),
          Flexible(
            child: Text(
              strings.noTaskTodayQuiet,
              style: v6.quietLabelStyle(tokens),
            ),
          ),
        ],
      ),
    );
  }

  String _taskSubtitle(TaskItem task) {
    final due = task.dueAt;
    final parts = <String>[];
    if (due != null) {
      if (!task.completed && isBeforeToday(due)) {
        parts.add(strings.overdueLabel);
      } else {
        parts.add(formatTimeOfDay(due.hour, due.minute));
      }
    }
    if (task.priority == 2) parts.add(strings.priorityHigh);
    return parts.join(' • ');
  }

  Future<void> _openTaskEditor(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      // The editor is chrome glass itself (GardenProgramSheet).
      backgroundColor: Colors.transparent,
      showDragHandle: false,
      builder: (context) => const TaskEditorSheet(),
    );
    await ref.read(tasksControllerProvider.notifier).refresh();
  }

  // Swipe defer/delete use the shared deleteTaskWithUndo /
  // deferTaskWithUndo helpers (exact-row Undo).

  // --------------------------------------------------------------- coach

  Widget _coachCard(BuildContext context) {
    final coachAsync = ref.watch(coachControllerProvider);
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenV2SectionHeader(compact: true, title: strings.todayCoachTitle),
          const SizedBox(height: GardenSpace.sectionHeaderGap),
          coachAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.symmetric(vertical: GardenSpace.s8),
              child: GardenV2Skeleton(rows: 2),
            ),
            error: (_, __) => _errorRow(
              context,
              onRetry: () =>
                  ref.read(coachControllerProvider.notifier).refresh(),
            ),
            data: (state) {
              if (state.suggestions.isEmpty) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.todayCoachEmpty,
                      style: tokens
                          .bodyStyle(color: v6.onCard)
                          .copyWith(height: 1.7),
                    ),
                    const SizedBox(height: GardenSpace.s8),
                    GardenButton(
                      label: strings.todayCoachOpen,
                      kind: GardenButtonKind.ghost,
                      onPressed: () => goToPage(ref, NavPage.coach),
                    ),
                  ],
                );
              }
              final suggestion = state.suggestions.first;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    suggestion.title,
                    style: tokens
                        .titleStyle(color: v6.onCard)
                        .copyWith(height: 1.6),
                  ),
                  const SizedBox(height: GardenSpace.s8),
                  Text(
                    suggestion.body,
                    style: tokens
                        .bodyStyle(color: v6.onCard)
                        .copyWith(height: 1.8),
                  ),
                  const SizedBox(height: GardenSpace.s12),
                  GardenPillTag(
                    label: '${strings.coachEvidenceLabel}${suggestion.evidence}',
                    icon: GardenIcons.insightsOutlined,
                    color: v6.quietText,
                  ),
                  const SizedBox(height: GardenSpace.s16),
                  // Secondary + ghost: the screen's one black
                  // pill primary is focus start.
                  Wrap(
                    spacing: GardenSpace.s8,
                    runSpacing: GardenSpace.s8,
                    children: [
                      GardenButton(
                        label: strings.coachAccept,
                        kind: GardenButtonKind.secondary,
                        onPressed: () => _acceptSuggestion(context, suggestion),
                      ),
                      GardenButton(
                        label: strings.coachDismiss,
                        kind: GardenButtonKind.ghost,
                        onPressed: () => ref
                            .read(coachControllerProvider.notifier)
                            .dismissSuggestion(suggestion),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  /// Same accept behaviour as the coach page: record the answer,
  /// then open the relevant screen (accepting never moves or
  /// deletes anything by itself). Goals now has its own page.
  Future<void> _acceptSuggestion(
    BuildContext context,
    CoachSuggestion suggestion,
  ) async {
    await ref
        .read(coachControllerProvider.notifier)
        .acceptSuggestion(suggestion);
    if (!context.mounted) return;
    switch (suggestion.action) {
      case CoachAction.openOverdueTasks:
        ref.read(taskFilterProvider.notifier).state = TaskFilter.overdue;
        goToPage(ref, NavPage.tasks);
      case CoachAction.openTasks:
        goToPage(ref, NavPage.tasks);
      case CoachAction.openHabits:
        goToPage(ref, NavPage.habits);
      case CoachAction.openGoals:
        goToPage(ref, NavPage.goals);
      case CoachAction.openLearning:
        goToPage(ref, NavPage.learning);
      case CoachAction.openQuit:
        goToPage(ref, NavPage.quit);
      case CoachAction.none:
        break;
    }
  }

  Widget _errorRow(BuildContext context, {required VoidCallback onRetry}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: GardenSpace.s8),
      child: GardenV2Error(onRetry: onRetry),
    );
  }
}

/// Mood select row, v6: five nature glyphs on quiet ground
/// discs; the picked mood lifts with the soft spring of
/// [GardenIconMoment.mood] (360ms, instant under reduce-motion)
/// and its disc fills. Same labels/semantics as the design
/// system's check-in row — rebuilt here because
/// [AnimatedGardenIcon] cannot take the mood glyph painter.
class _MoodRow extends ConsumerWidget {
  const _MoodRow({required this.selected, required this.onSelected});

  final GardenMood? selected;
  final ValueChanged<GardenMood> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(appStringsProvider);
    String moodLabel(GardenMood mood) => switch (mood) {
          GardenMood.sun => strings.moodSun,
          GardenMood.leaf => strings.moodLeaf,
          GardenMood.cloud => strings.moodCloud,
          GardenMood.rain => strings.moodRain,
          GardenMood.storm => strings.moodStorm,
        };
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final animate = gardenV2AnimationsOn(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (final mood in GardenMood.values)
          Expanded(
            child: Semantics(
              container: true,
              button: true,
              selected: mood == selected,
              label: '${strings.moodSemanticsPrefix} ${moodLabel(mood)}',
              onTap: () => onSelected(mood),
              child: ExcludeSemantics(
                child: Material(
                  type: MaterialType.transparency,
                  child: InkWell(
                    onTap: () => onSelected(mood),
                    borderRadius: BorderRadius.circular(
                      GardenV6Tokens.radiusTile,
                    ),
                    splashColor: v6.onCard.withValues(alpha: 0.05),
                    highlightColor: Colors.transparent,
                    child: Padding(
                      // Breathing law: real separation between
                      // adjacent tappables (8dp between tiles).
                      padding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 4,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedScale(
                            scale: mood == selected ? 1.12 : 1,
                            duration: animate
                                ? GardenIconMotion.mood
                                : Duration.zero,
                            curve: GardenIconMotion.spring,
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                color: mood == selected
                                    ? mood.discColor(tokens)
                                    : v6.tileGround,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: GardenMoodIcon(
                                  mood: mood,
                                  color: mood == selected
                                      ? tokens.forest950
                                      : v6.quietText,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: GardenSpace.s8),
                          Text(
                            moodLabel(mood),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: v6
                                .quietLabelStyle(
                                  tokens,
                                  color: mood == selected ? v6.onCard : null,
                                )
                                .copyWith(
                                  fontWeight: mood == selected
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// Live mm:ss for the running/paused session. Ticks at 1 Hz only
/// while a session is active (same discipline as the dock
/// mini-player); Persian tabular digits.
class _FocusClock extends ConsumerStatefulWidget {
  const _FocusClock({required this.state});

  final FocusTimerState state;

  @override
  ConsumerState<_FocusClock> createState() => _FocusClockState();
}

class _FocusClockState extends ConsumerState<_FocusClock> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(_FocusClock oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTimer();
  }

  void _syncTimer() {
    final active = widget.state.isRunning;
    if (active && _timer == null) {
      _timer = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!active && _timer != null) {
      _timer?.cancel();
      _timer = null;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final now = DateTime.now();
    final countdown = state.isCountdown;
    final seconds = countdown
        ? state.remainingSecondsAt(now)
        : state.elapsedSecondsAt(now);
    final mm = (seconds ~/ 60).toString().padLeft(2, '0');
    final ss = (seconds % 60).toString().padLeft(2, '0');
    final strings = ref.watch(appStringsProvider);
    final label = countdown ? strings.todayFocusRemaining : strings.todayFocusElapsed;
    final tokens = context.garden;
    return Semantics(
      label: '$label ${strings.digits('$mm:$ss')}',
      child: ExcludeSemantics(
        child: Text(
          strings.digits('$mm:$ss'),
          style: tokens.titleStyle().copyWith(
            height: 1.5,
            fontFeatures: GardenType.tabular,
          ),
        ),
      ),
    );
  }
}
