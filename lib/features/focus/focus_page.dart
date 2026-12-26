import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/focus/focus_logic.dart';
import '../../core/l10n/fa_strings.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../hubs/garden_v2_kit.dart';
import '../tasks/program_garden_widgets.dart';
import '../tasks/tasks_controller.dart';
import 'alarm_ringing_page.dart';
import 'focus_controller.dart';
import 'focus_growth.dart';
import 'focus_repository.dart';
import 'task_picker_sheet.dart';

/// Living Garden focus page, v6 «Iconly style»: mesh hero with
/// today's focus minutes as the giant number and the frosted
/// segmented pill (تایمر/آمار/تاریخچه/تنظیمات), Pomodoro/flow
/// timer + growth plant in a white radius-32 card, black pill
/// start/pause, honest today progress with gradient bar,
/// capsule week chart, real history and settings. All data
/// comes from [focusControllerProvider]; no mock data, no dead
/// controls, every timer/alarm/session state preserved.
///
/// The page itself does NOT rebuild every second (P0-7): its
/// 1-second [Timer] only watches for a countdown phase hitting zero
/// and calls [FocusController.completePhase] once — no setState, so
/// an idle page never rebuilds. The live countdown / count-up text
/// lives in [_TimerDisplay], which owns its own 1-second ticker and
/// rebuilds only the progress ring. The timer itself is wall-clock
/// based (start time + duration in the database); the tickers never
/// drive the logic.
class FocusPage extends ConsumerStatefulWidget {
  const FocusPage({super.key});

  @override
  ConsumerState<FocusPage> createState() => _FocusPageState();
}

class _FocusPageState extends ConsumerState<FocusPage> {
  Timer? _ticker;
  bool _completing = false;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      // P0-7: NO setState here — this ticker only watches for a
      // phase ending. The countdown display rebuilds itself inside
      // [_TimerDisplay]; rebuilding the whole page (timer, stats,
      // history) every second was the lag.
      final state = ref.read(focusControllerProvider);
      if (state.isRunning &&
          state.isCountdown &&
          state.remainingSecondsAt(DateTime.now()) == 0 &&
          !_completing) {
        _completing = true;
        // Phase 2 (F-00): the phase just ended — complete it, then
        // ring. completePhase may auto-start the next phase; the
        // ring is for the phase that ended either way. The page
        // starts the native ringing sound (ALARM stream) in
        // initState; the notification path opens the same page.
        final endedPhase = state.phase;
        ref.read(focusControllerProvider.notifier).completePhase().whenComplete(
          () {
            _completing = false;
            if (!mounted || AlarmRingingPage.isOpen) return;
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AlarmRingingPage(
                  phaseKey: endedPhase == FocusPhase.focus ? 'focus' : 'break',
                ),
              ),
            );
          },
        );
      }
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _heroSubtitle(FocusTimerState state) {
    if (state.loading) return Fa.hubLoading;
    if (state.error != null) return Fa.loadError;
    if (state.isRunning) {
      return state.taskTitle == null
          ? 'رودت در جریانه؛ فقط همین یک کار.'
          : 'رودت در جریانه؛ «${state.taskTitle}» رو تا ته برو.';
    }
    if (state.isPaused) {
      return 'مکث کرده؛ هر وقت آماده بودی ادامه بده.';
    }
    if (state.pendingBreak) {
      return 'حالا نوبت استراحته.';
    }
    if (state.todaySessions > 0 || state.todayMinutes > 0) {
      return 'امروز ${programFaInt(state.todaySessions)} جلسه داشتی.';
    }
    return 'با یک لمس شروع کن.';
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final section = ref.watch(selectedFocusSectionProvider);
    final state = ref.watch(focusControllerProvider);

    return GardenProgramBackground(
      child: ListView(
        padding: programPagePadding(context),
        children: [
          GardenV2Entrance(
            index: 0,
            child: GardenHeroHeader(
              assetPath: 'assets/images/garden/hero_focus.webp',
              art: ProgramHeroArt.river,
              tag: Fa.navPlan,
              title: Fa.navFocus,
              subtitle: _heroSubtitle(state),
              // Giant number = today's real focus minutes.
              // Unit included: a lone giant «۰» reads as a dot.
              value: state.loading
                  ? '…'
                  : state.error != null
                  ? '—'
                  : '${programFaInt(state.todayMinutes)} دقیقه',
              trailing: programClayImage('lotus', size: 56),
              segments: const [
                Fa.focusTimer,
                Fa.focusStats,
                Fa.focusHistory,
                Fa.focusSettings,
              ],
              selectedSegment: section,
              onSegmentChanged: (value) =>
                  ref.read(selectedFocusSectionProvider.notifier).state = value,
            ),
          ),
          const SizedBox(height: GardenSpace.cardGap),
          if (state.loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: GardenSpace.s16),
              child: GardenV2Skeleton(rows: 4),
            )
          else ...[
            if (state.error != null) ...[
              GardenProgramError(
                onRetry: () =>
                    ref.read(focusControllerProvider.notifier).refresh(),
              ),
              const SizedBox(height: GardenSpace.cardGap),
            ],
            // Sections live in the hero's frosted segmented pill.
            // Section change cross-fades/rises gently; instant
            // under reduce-motion/performance mode.
            AnimatedSwitcher(
              duration: gardenV2AnimationsOn(context)
                  ? tokens.motionBase
                  : Duration.zero,
              switchInCurve: tokens.motionCurve,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0, 0.02),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey(section),
                child: switch (section) {
                  0 => _TimerSection(state: state),
                  1 => _StatsSection(state: state),
                  2 => _HistorySection(state: state),
                  _ => _SettingsSection(state: state),
                },
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ---------- Timer ----------

/// The live countdown / count-up ring (P0-7): the ONLY widget on the
/// focus page that rebuilds every second. It owns a 1-second ticker
/// that runs only while a session is running
/// ([FocusTimerState.isRunning]); idle and paused displays are static
/// — paused times are frozen in the state (see
/// [FocusTimerState.remainingSecondsAt]) — so the ticker is cancelled
/// then. Everything else on the page rebuilds only on real state
/// changes from [focusControllerProvider].
class _TimerDisplay extends StatefulWidget {
  const _TimerDisplay({required this.state});

  final FocusTimerState state;

  @override
  State<_TimerDisplay> createState() => _TimerDisplayState();
}

class _TimerDisplayState extends State<_TimerDisplay> {
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _syncTicker();
  }

  @override
  void didUpdateWidget(covariant _TimerDisplay oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncTicker();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  void _syncTicker() {
    if (widget.state.isRunning && _ticker == null) {
      _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
        if (mounted) setState(() {});
      });
    } else if (!widget.state.isRunning && _ticker != null) {
      _ticker?.cancel();
      _ticker = null;
    }
  }

  Color _phaseColor(BuildContext context, FocusPhase phase) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    return switch (phase) {
      FocusPhase.focus => v6.progressEnd,
      FocusPhase.shortBreak ||
      FocusPhase.longBreak ||
      FocusPhase.flowBreak => tokens.terracotta,
      FocusPhase.flowFocus => v6.progressStart,
      FocusPhase.idle => v6.faintText,
    };
  }

  String _phaseLabel(FocusPhase phase, bool pendingLongBreak) {
    return switch (phase) {
      FocusPhase.focus => Fa.focusPhaseFocus,
      FocusPhase.shortBreak => Fa.focusPhaseShortBreak,
      FocusPhase.longBreak => Fa.focusPhaseLongBreak,
      FocusPhase.flowFocus => Fa.focusPhaseFlow,
      FocusPhase.flowBreak => Fa.focusPhaseShortBreak,
      FocusPhase.idle =>
        pendingLongBreak ? Fa.focusPhaseLongBreak : Fa.focusPhaseFocus,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final theme = Theme.of(context);
    final state = widget.state;
    final now = DateTime.now();
    final settings = state.settings;
    final running = state.isRunning || state.isPaused;

    // Display time: countdown remaining, or Flow count-up elapsed.
    final int displaySeconds;
    final double progress;
    if (state.phase == FocusPhase.flowFocus) {
      final elapsed = state.elapsedSecondsAt(now);
      displaySeconds = elapsed;
      final blockSeconds = settings.focusMinutes * 60;
      progress = blockSeconds <= 0
          ? 0
          : (elapsed % blockSeconds) / blockSeconds;
    } else if (running) {
      displaySeconds = state.remainingSecondsAt(now);
      final total = state.plannedMinutes * 60;
      progress = total <= 0 ? 0 : (1 - displaySeconds / total).clamp(0.0, 1.0);
    } else {
      displaySeconds = settings.focusMinutes * 60;
      progress = 0;
    }

    final phaseLabel = _phaseLabel(state.phase, state.pendingLongBreak);
    final timeText = formatTimerSeconds(displaySeconds);

    return Semantics(
      container: true,
      label: '$phaseLabel، $timeText',
      child: ExcludeSemantics(
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Ring grows with the card but never past a calm size;
            // at 200% text the time scales down inside it instead
            // of overflowing.
            final diameter = constraints.maxWidth.clamp(208.0, 256.0);
            return Center(
              child: SizedBox(
                width: diameter,
                height: diameter,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: diameter,
                      height: diameter,
                      child: CircularProgressIndicator(
                        value: running ? progress : 0,
                        strokeWidth: GardenSpace.s12,
                        strokeCap: StrokeCap.round,
                        backgroundColor: context.gardenV6.progressTrack,
                        color: _phaseColor(context, state.phase),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(GardenSpace.s20),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Focus moment: one breathing pulse on
                          // every start/pause flip.
                          AnimatedGardenIcon(
                            icon: GardenIcons.wavesOutlined,
                            active: state.isRunning,
                            moment: GardenIconMoment.focus,
                            trigger: state.isRunning,
                            size: GardenIcon.large,
                            color: context.gardenV6.quietText,
                            activeColor: context.gardenV6.progressEnd,
                          ),
                          const SizedBox(height: GardenSpace.s8),
                          FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              timeText,
                              maxLines: 1,
                              // Tabular timer role: equal-width
                              // digits, never jittering per second.
                              style: tokens.timerStyle(),
                            ),
                          ),
                          const SizedBox(height: GardenSpace.s4),
                          Text(
                            phaseLabel,
                            textAlign: TextAlign.center,
                            style: tokens.subtitleStyle(),
                          ),
                          if (state.phase == FocusPhase.focus ||
                              state.pendingBreak)
                            Text(
                              '${Fa.focusCycleLabel} '
                              '${toPersianDigits((settings.cycleCompleted + 1).toString())} '
                              '${Fa.focusCycleOf} '
                              '${toPersianDigits(settings.sessionsBeforeLong.toString())}',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: tokens.mutedText,
                                height: 1.6,
                              ),
                            ),
                          if (state.phase == FocusPhase.flowFocus)
                            Text(
                              '${Fa.focusFlowBudgetLabel} '
                              '${toPersianDigits(flowBreakBudgetMinutes(focusElapsedMinutes: state.elapsedSecondsAt(now) ~/ 60, focusMinutes: settings.focusMinutes, shortBreakMinutes: settings.shortBreakMinutes).toString())} '
                              '${Fa.focusMinutesShort}',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: tokens.mutedText,
                                height: 1.6,
                              ),
                            ),
                          if (state.isPaused)
                            Text(
                              'مکث کرده',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: tokens.terracottaText,
                                fontWeight: FontWeight.w700,
                                height: 1.6,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _TimerSection extends ConsumerWidget {
  const _TimerSection({required this.state});

  final FocusTimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final theme = Theme.of(context);
    final settings = state.settings;
    final isFlow = settings.mode == FocusMode.flow;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.isIdle)
          // On a white card: bare on the program gradient the
          // track tone matched the ground and vanished (v8).
          BigCard(
            padding: const EdgeInsets.all(12),
            child: SegmentedPillToggle<FocusMode>(
              values: const [FocusMode.pomodoro, FocusMode.flow],
              labels: const [Fa.focusModePomodoro, Fa.focusModeFlow],
              selected: settings.mode,
              onChanged: (mode) =>
                  ref.read(focusControllerProvider.notifier).setMode(mode),
            ),
          )
        else
          // Mode cannot change mid-session; say so honestly instead
          // of showing a disabled-looking dead control.
          Row(
            children: [
              GardenPillTag(
                label: isFlow ? Fa.focusModeFlow : Fa.focusModePomodoro,
                icon: isFlow
                    ? GardenIcons.trendingUpOutlined
                    : GardenIcons.timerOutlined,
                color: tokens.riverText,
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Text(
                  'وسط جلسه نمی‌شه حالت رو عوض کرد.',
                  style: tokens.bodySmallStyle(color: tokens.mutedText),
                ),
              ),
            ],
          ),
        const SizedBox(height: GardenSpace.cardGap),
        _TaskChip(state: state),
        const SizedBox(height: GardenSpace.cardGap),
        BigCard(
          padding: const EdgeInsets.all(GardenSpace.s20),
          child: Column(
            children: [
              RepaintBoundary(child: _TimerDisplay(state: state)),
              const SizedBox(height: GardenSpace.s16),
              // Forest pattern, wither-free: the plant grows with
              // elapsed/planned time and only pauses when the
              // session pauses (see focus_growth.dart).
              RepaintBoundary(child: FocusGrowthView(state: state)),
              const SizedBox(height: GardenSpace.s20),
              _Controls(state: state, isFlow: isFlow),
            ],
          ),
        ),
        const SizedBox(height: GardenSpace.cardGap),
        _TodayProgress(state: state),
        const SizedBox(height: GardenSpace.s12),
        Text(
          Fa.focusHonestyNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: tokens.mutedText,
            height: 1.7,
          ),
          textAlign: TextAlign.center,
        ),
        if (kIsWeb) ...[
          SizedBox(height: tokens.spacingSm),
          Text(
            Fa.focusWebAlarmNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: tokens.mutedText,
              height: 1.7,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

class _TaskChip extends ConsumerWidget {
  const _TaskChip({required this.state});

  final FocusTimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final doneSessions = state.taskId == null
        ? 0
        : ref.watch(completedFocusForTaskProvider(state.taskId!)).valueOrNull ??
              0;
    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              programClayImage('clock', size: 52),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Text(
                  state.taskTitle ?? Fa.focusNoTask,
                  style: tokens
                      .subtitleStyle(color: context.gardenV6.onCard)
                      .copyWith(fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (state.isIdle)
                TextButton(
                  onPressed: () {
                    showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      backgroundColor: Colors.transparent,
                      showDragHandle: false,
                      builder: (context) => const TaskPickerSheet(),
                    );
                  },
                  style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                  child: const Text(Fa.focusPickTask),
                ),
            ],
          ),
          if (state.taskId != null)
            Padding(
              // Indented to the title's start edge (48 disc + 12).
              padding: const EdgeInsetsDirectional.only(
                start: 60,
                top: GardenSpace.s8,
              ),
              child: Text(
                '${Fa.focusSessionsDone} '
                '${toPersianDigits(doneSessions.toString())} '
                '${Fa.focusSessionsUnit}',
                style: tokens
                    .bodySmallStyle(color: tokens.mutedText)
                    .copyWith(fontFeatures: GardenType.tabular),
              ),
            ),
          if (state.taskId != null && state.isIdle)
            _EstimatedFinish(state: state),
        ],
      ),
    );
  }
}

/// "If you start now, you finish around HH:MM" (Pomofocus idea).
/// Uses the task's own estimated minutes when available.
class _EstimatedFinish extends ConsumerWidget {
  const _EstimatedFinish({required this.state});

  final FocusTimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    final tasksAsync = ref.watch(tasksControllerProvider);
    return tasksAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, __) => const SizedBox.shrink(),
      data: (data) {
        final task = data.tasks.where((t) => t.id == state.taskId).firstOrNull;
        if (task == null) return const SizedBox.shrink();
        final estimate = estimatedPomodoros(
          estimatedMinutes: task.estimatedMinutes,
          focusMinutes: state.settings.focusMinutes,
        );
        final done =
            ref.watch(completedFocusForTaskProvider(task.id)).valueOrNull ?? 0;
        final remaining = estimate - done;
        final style = tokens
            .bodySmallStyle(color: tokens.mutedText)
            .copyWith(fontFeatures: GardenType.tabular);
        if (remaining <= 0) {
          return Padding(
            padding: const EdgeInsetsDirectional.only(
              start: 60,
              top: GardenSpace.s4,
            ),
            child: Text(Fa.focusTaskEstimateDone, style: style),
          );
        }
        final finish = estimatedFinishTime(
          now: DateTime.now(),
          remainingSessions: remaining,
          focusMinutes: state.settings.focusMinutes,
          shortBreakMinutes: state.settings.shortBreakMinutes,
        );
        final hh = finish.hour.toString().padLeft(2, '0');
        final mm = finish.minute.toString().padLeft(2, '0');
        return Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 60,
            top: GardenSpace.s4,
          ),
          child: Text(
            '${Fa.focusEstimatedFinish} '
            '${toPersianDigits('$hh:$mm')}',
            style: style,
          ),
        );
      },
    );
  }
}

class _Controls extends ConsumerWidget {
  const _Controls({required this.state, required this.isFlow});

  final FocusTimerState state;
  final bool isFlow;

  Future<void> _confirmFinishEarly(BuildContext context, WidgetRef ref) async {
    // Chrome-glass dialog (materializes, spends the modal blur).
    final confirmed = await showGardenDialog<bool>(
      context,
      title: Fa.focusFinishEarlyTitle,
      message: Fa.focusFinishEarlyBody,
      actions: [
        GardenButton(
          label: Fa.cancel,
          kind: GardenButtonKind.secondary,
          height: GardenV6Tokens.ctaHeight,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        GardenButton(
          label: Fa.focusFinishEarly,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    if (confirmed == true) {
      await ref.read(focusControllerProvider.notifier).finishEarly();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(focusControllerProvider.notifier);

    if (state.isIdle && state.pendingBreak) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BlackPillButton(
            label: state.pendingLongBreak
                ? Fa.focusStartLongBreak
                : Fa.focusStartBreak,
            icon: GardenIcons.coffeeOutlined,
            onPressed: controller.startBreak,
          ),
          const SizedBox(height: GardenSpace.s12),
          GardenButton(
            label: Fa.focusSkipBreak,
            kind: GardenButtonKind.ghost,
            expand: true,
            onPressed: controller.skipPendingBreak,
          ),
        ],
      );
    }

    if (state.isIdle) {
      // One tap starts the real session in the chosen mode; this
      // is the screen's one black pill primary.
      return BlackPillButton(
        label: isFlow ? Fa.focusStartFlow : Fa.focusStart,
        icon: GardenIcons.playArrowOutlined,
        onPressed: isFlow ? controller.startFlowFocus : controller.startFocus,
      );
    }

    final isFlowFocus = state.phase == FocusPhase.flowFocus;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: BlackPillButton(
                label: state.isRunning ? Fa.focusPause : Fa.focusResume,
                icon: state.isRunning
                    ? GardenIcons.pauseOutlined
                    : GardenIcons.playArrowOutlined,
                onPressed: state.isRunning
                    ? controller.pause
                    : controller.resume,
              ),
            ),
            const SizedBox(width: GardenSpace.s16),
            Expanded(
              child: GardenButton(
                label: Fa.focusSkipPhase,
                icon: GardenIcons.skipNextOutlined,
                kind: GardenButtonKind.secondary,
                expand: true,
                // Same-row law: match the 56dp pause/resume CTA.
                height: GardenV6Tokens.ctaHeight,
                onPressed: controller.skipPhase,
              ),
            ),
          ],
        ),
        const SizedBox(height: GardenSpace.s16),
        Row(
          children: [
            if (!isFlowFocus) ...[
              Expanded(
                child: GardenButton(
                  label: Fa.focusAddFiveMinutes,
                  kind: GardenButtonKind.secondary,
                  expand: true,
                  onPressed: controller.addFiveMinutes,
                ),
              ),
              const SizedBox(width: GardenSpace.s16),
            ],
            Expanded(
              child: isFlowFocus
                  ? GardenButton(
                      label: Fa.focusTakeBreak,
                      icon: GardenIcons.coffeeOutlined,
                      kind: GardenButtonKind.secondary,
                      expand: true,
                      onPressed: controller.takeFlowBreak,
                    )
                  : GardenButton(
                      label: Fa.focusFinishEarly,
                      kind: GardenButtonKind.secondary,
                      expand: true,
                      onPressed: () => _confirmFinishEarly(context, ref),
                    ),
            ),
          ],
        ),
        if (isFlowFocus) ...[
          const SizedBox(height: GardenSpace.s12),
          GardenButton(
            label: Fa.focusFinishEarly,
            kind: GardenButtonKind.secondary,
            expand: true,
            onPressed: () => _confirmFinishEarly(context, ref),
          ),
        ],
      ],
    );
  }
}

class _TodayProgress extends StatelessWidget {
  const _TodayProgress({required this.state});

  final FocusTimerState state;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final goal = state.settings.dailyGoalSessions;
    final progress = goal <= 0
        ? 0.0
        : (state.todaySessions / goal).clamp(0.0, 1.0);
    final stats = <(String, String)>[
      (programFaInt(state.todaySessions), Fa.focusSessionsUnit),
      (programFaInt(state.todayMinutes), Fa.focusMinutesShort),
      (programFaInt(state.streak), Fa.focusStreakLabel),
    ];
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenSectionTitle(
            title: Fa.focusToday,
            subtitle: goal <= 0
                ? null
                : '${Fa.focusDailyGoal} ${programFaInt(goal)} '
                      '${Fa.focusSessionsUnit}',
          ),
          const SizedBox(height: GardenSpace.sectionHeaderGap),
          // Three equal columns: values and labels share baselines
          // at any text scale (a Wrap ragged-wraps instead).
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < stats.length; i++) ...[
                if (i > 0) const SizedBox(width: GardenSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        stats[i].$1,
                        style: context.gardenV6
                            .bigValueStyle(tokens)
                            .copyWith(fontSize: 26),
                      ),
                      const SizedBox(height: GardenSpace.s4),
                      Text(
                        stats[i].$2,
                        style: context.gardenV6.quietLabelStyle(tokens),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: GardenSpace.s16),
          GradientProgressBar(value: progress, semanticLabel: Fa.focusToday),
        ],
      ),
    );
  }
}

// ---------- Stats ----------

class _StatsSection extends StatelessWidget {
  const _StatsSection({required this.state});

  final FocusTimerState state;

  @override
  Widget build(BuildContext context) {
    final maxMinutes = state.weekStats.isEmpty
        ? 0
        : state.weekStats.map((d) => d.minutes).reduce((a, b) => a > b ? a : b);
    final hasSessions =
        state.weekStats.isNotEmpty && state.weekStats.any((d) => d.minutes > 0);

    final weekTotal = StatFact(
      label: Fa.focusWeekTotal,
      value: programFaInt(state.weekTotalMinutes),
      caption: Fa.focusMinutesShort,
      trailing: programClayImage('clock', size: 44),
    );
    final bestDay = StatFact(
      label: Fa.focusBestDay,
      value: programFaInt(state.bestDayMinutes),
      caption: Fa.focusMinutesShort,
      trailing: programClayImage('flame_streak', size: 44),
    );
    final textScale = MediaQuery.textScalerOf(context).scale(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (textScale > 1.6)
          Column(
            children: [
              weekTotal,
              const SizedBox(height: GardenSpace.cardGap),
              bestDay,
            ],
          )
        else
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: weekTotal),
                const SizedBox(width: GardenSpace.cardGap),
                Expanded(child: bestDay),
              ],
            ),
          ),
        const SizedBox(height: GardenSpace.cardGap),
        BigCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              GardenSectionTitle(
                title: Fa.focusLast7Days,
                subtitle:
                    '${Fa.focusStreakLabel}: '
                    '${programFaInt(state.streak)} ${Fa.focusDaysUnit}',
              ),
              const SizedBox(height: GardenSpace.sectionHeaderGap),
              if (!hasSessions)
                const GardenEmptyState(
                  title: 'رود هنوز آرومه',
                  message: Fa.focusNoSessions,
                )
              else
                GardenCapsuleBarChart(
                  values: [
                    for (final day in state.weekStats)
                      maxMinutes <= 0 ? 0.0 : day.minutes / maxMinutes,
                  ],
                  labels: [
                    for (final day in state.weekStats)
                      formatJalali(
                        DateTime.fromMillisecondsSinceEpoch(
                          localDayWindowMs(day.dayEpoch).startMs,
                        ),
                      ).split(' ').first,
                  ],
                  // weekStats is oldest-first; the last bar is today.
                  highlightedIndex: state.weekStats.length - 1,
                  semanticLabel:
                      '${Fa.focusLast7Days}، مجموع '
                      '${programFaInt(state.weekTotalMinutes)} '
                      '${Fa.focusMinutesShort}',
                ),
            ],
          ),
        ),
        const SizedBox(height: GardenSpace.cardGap),
        FocusGroveCard(state: state),
      ],
    );
  }
}

// ---------- History ----------

class _HistorySection extends ConsumerWidget {
  const _HistorySection({required this.state});

  final FocusTimerState state;

  Future<void> _deleteSession(
    BuildContext context,
    WidgetRef ref,
    FocusSession session,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(focusControllerProvider.notifier);
    await controller.deleteSession(session.id);
    showGardenUndoSnackBarOnMessenger(
      messenger,
      message: Fa.focusSessionDeletedMessage,
      onUndo: () => controller.restoreSession(session.id),
    );
  }

  String _typeLabel(String type) {
    return switch (type) {
      'break' => Fa.focusTypeBreak,
      'flow' => Fa.focusTypeFlow,
      _ => Fa.focusTypeFocus,
    };
  }

  String _statusLabel(String status) {
    return switch (status) {
      'complete' => Fa.focusStatusComplete,
      'partial' => Fa.focusStatusPartial,
      'skipped' => Fa.focusStatusSkipped,
      'running' => Fa.focusStatusRunning,
      'paused' => Fa.focusStatusPaused,
      _ => status,
    };
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.garden;
    if (state.sessions.isEmpty) {
      return BigCard(
        child: GardenEmptyState(
          illustration: programClayImage('lotus', size: 88),
          title: 'رود هنوز آرومه',
          message: Fa.focusNoSessions,
        ),
      );
    }
    return Column(
      children: [
        for (final session in state.sessions) ...[
          BigCard(
            padding: const EdgeInsets.symmetric(
              horizontal: GardenSpace.s16,
              vertical: GardenSpace.s12,
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: context.gardenV6.tileGround,
                    shape: BoxShape.circle,
                  ),
                  child: GardenIcon(
                    session.type == 'break'
                        ? GardenIcons.coffeeOutlined
                        : GardenIcons.timerOutlined,
                    size: GardenIcon.small,
                    color: session.type == 'break'
                        ? tokens.terracottaText
                        : context.gardenV6.progressEnd,
                  ),
                ),
                const SizedBox(width: GardenSpace.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        session.taskTitleSnapshot ?? Fa.focusNoTask,
                        style: tokens
                            .subtitleStyle(color: context.gardenV6.onCard)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: GardenSpace.s4),
                      Text(
                        '${formatJalali(session.startedAt)} • '
                        '${_typeLabel(session.type)} • '
                        '${Fa.focusPlanned}: '
                        '${programFaInt(session.plannedMinutes)} '
                        '${Fa.focusMinutesShort} • '
                        '${Fa.focusReal}: '
                        '${programFaInt(session.realMinutes ?? 0)} '
                        '${Fa.focusMinutesShort} • '
                        '${_statusLabel(session.status)}',
                        style: context.gardenV6.quietLabelStyle(tokens),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const GardenIcon(
                    GardenIcons.deleteOutline,
                    size: GardenIcon.small,
                  ),
                  tooltip: Fa.delete,
                  constraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 48,
                  ),
                  onPressed: () => _deleteSession(context, ref, session),
                ),
              ],
            ),
          ),
          const SizedBox(height: GardenSpace.cardGap),
        ],
      ],
    );
  }
}

// ---------- Settings ----------

class _SettingsSection extends ConsumerStatefulWidget {
  const _SettingsSection({required this.state});

  final FocusTimerState state;

  @override
  ConsumerState<_SettingsSection> createState() => _SettingsSectionState();
}

class _SettingsSectionState extends ConsumerState<_SettingsSection> {
  late int _focusMinutes;
  late int _shortBreakMinutes;
  late int _longBreakMinutes;
  late int _sessionsBeforeLong;
  late int _dailyGoalSessions;
  late bool _autoStartBreak;
  late bool _autoStartFocus;

  @override
  void initState() {
    super.initState();
    final s = widget.state.settings;
    _focusMinutes = s.focusMinutes;
    _shortBreakMinutes = s.shortBreakMinutes;
    _longBreakMinutes = s.longBreakMinutes;
    _sessionsBeforeLong = s.sessionsBeforeLong;
    _dailyGoalSessions = s.dailyGoalSessions;
    _autoStartBreak = s.autoStartBreak;
    _autoStartFocus = s.autoStartFocus;
  }

  Widget _stepper({
    required String label,
    required int value,
    required int min,
    required int max,
    required void Function(int) onChanged,
  }) {
    final tokens = context.garden;
    return BigCard(
      padding: const EdgeInsets.symmetric(
        horizontal: GardenSpace.s16,
        vertical: GardenSpace.s8,
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: tokens.bodyStyle(color: context.gardenV6.onCard),
            ),
          ),
          IconButton(
            icon: const GardenIcon(
              GardenIcons.removeOutlined,
              size: GardenIcon.small,
            ),
            tooltip: 'کم کردن $label',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            // Toggle law: a stepper tap saves IMMEDIATELY, like the
            // auto-start switches below. There is no Save button;
            // what is on screen is what is saved.
            onPressed: value > min
                ? () {
                    setState(() => onChanged(value - 1));
                    _saveCurrent();
                  }
                : null,
          ),
          Semantics(
            label: '$label: ${programFaInt(value)}',
            child: ExcludeSemantics(
              child: ConstrainedBox(
                // Fixed 48 slot: the value never shifts the
                // steppers as its digit count changes.
                constraints: const BoxConstraints(minWidth: 48),
                child: Text(
                  programFaInt(value),
                  textAlign: TextAlign.center,
                  style: tokens.subtitleStyle().copyWith(
                    fontFeatures: GardenType.tabular,
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const GardenIcon(
              GardenIcons.addOutlined,
              size: GardenIcon.small,
            ),
            tooltip: 'زیاد کردن $label',
            constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            onPressed: value < max
                ? () {
                    setState(() => onChanged(value + 1));
                    _saveCurrent();
                  }
                : null,
          ),
        ],
      ),
    );
  }

  /// Toggle law: the two auto-start switches apply at once — flipping
  /// one persists the whole sheet immediately, with no Save step.
  /// The steppers above do the same (each tap calls this). Saving
  /// the full local state (not just the changed field) keeps the
  /// controls consistent when several are changed in quick
  /// succession, and means what is on screen is what is saved.
  Future<void> _saveCurrent() async {
    final settings = widget.state.settings.copyWith(
      focusMinutes: _focusMinutes,
      shortBreakMinutes: _shortBreakMinutes,
      longBreakMinutes: _longBreakMinutes,
      sessionsBeforeLong: _sessionsBeforeLong,
      dailyGoalSessions: _dailyGoalSessions,
      autoStartBreak: _autoStartBreak,
      autoStartFocus: _autoStartFocus,
    );
    await ref.read(focusControllerProvider.notifier).saveSettings(settings);
    // Show «ذخیره شد.» only after an actual save completes, never
    // per keystroke (there is no text input here; every call is one
    // completed auto-save from a toggle flip or a stepper tap).
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text(Fa.savedMessage)));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _stepper(
          label: Fa.focusSettingFocusMinutes,
          value: _focusMinutes,
          min: minFocusMinutes,
          max: maxFocusMinutes,
          onChanged: (v) => _focusMinutes = v,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        _stepper(
          label: Fa.focusSettingShortBreak,
          value: _shortBreakMinutes,
          min: minShortBreakMinutes,
          max: maxShortBreakMinutes,
          onChanged: (v) => _shortBreakMinutes = v,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        _stepper(
          label: Fa.focusSettingLongBreak,
          value: _longBreakMinutes,
          min: minLongBreakMinutes,
          max: maxLongBreakMinutes,
          onChanged: (v) => _longBreakMinutes = v,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        _stepper(
          label: Fa.focusSettingSessionsBeforeLong,
          value: _sessionsBeforeLong,
          min: minSessionsBeforeLong,
          max: maxSessionsBeforeLong,
          onChanged: (v) => _sessionsBeforeLong = v,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        _stepper(
          label: Fa.focusSettingDailyGoal,
          value: _dailyGoalSessions,
          min: minDailyGoalSessions,
          max: maxDailyGoalSessions,
          onChanged: (v) => _dailyGoalSessions = v,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        BigCard(
          padding: const EdgeInsets.symmetric(
            horizontal: GardenSpace.s16,
            vertical: GardenSpace.s8,
          ),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              Fa.focusSettingAutoStartBreak,
              style: tokens.bodyStyle(color: context.gardenV6.onCard),
            ),
            value: _autoStartBreak,
            activeThumbColor: context.gardenV6.onCta,
            activeTrackColor: context.gardenV6.cta,
            onChanged: (v) async {
              setState(() => _autoStartBreak = v);
              await _saveCurrent();
            },
          ),
        ),
        const SizedBox(height: GardenSpace.cardGap),
        BigCard(
          padding: const EdgeInsets.symmetric(
            horizontal: GardenSpace.s16,
            vertical: GardenSpace.s8,
          ),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              Fa.focusSettingAutoStartFocus,
              style: tokens.bodyStyle(color: context.gardenV6.onCard),
            ),
            value: _autoStartFocus,
            activeThumbColor: context.gardenV6.onCta,
            activeTrackColor: context.gardenV6.cta,
            onChanged: (v) async {
              setState(() => _autoStartFocus = v);
              await _saveCurrent();
            },
          ),
        ),
        const SizedBox(height: GardenSpace.s16),
        Text(
          kIsWeb ? Fa.focusSettingsNoteWeb : Fa.focusSettingsNote,
          style: tokens.bodySmallStyle(color: tokens.mutedText),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
