import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/focus/focus_logic.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_fitness_focus.dart';
import '../../core/l10n/strings_ux.dart';
import '../../core/theme/garden_tokens.dart';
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

class _FocusPageState extends ConsumerState<FocusPage>
    with WidgetsBindingObserver {
  AppStrings get str => ref.read(appStringsProvider);

  Timer? _ticker;
  bool _completing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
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
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      ref.read(focusControllerProvider.notifier).onAppBackgrounded();
    } else if (state == AppLifecycleState.resumed) {
      final focus = ref.read(focusControllerProvider);
      if (focus.leftAppDuringFocus && mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(str.ffPomoLeftApp)));
        ref.read(focusControllerProvider.notifier).acknowledgeLeftApp();
      }
    }
  }

  String _heroSubtitle(FocusTimerState state) {
    if (state.loading) return str.ffHubLoading;
    if (state.error != null) return str.ffLoadError;
    if (state.isRunning) {
      return state.taskTitle == null
          ? str.ffHeroRunningNoTask
          : str.ffHeroRunningTask(state.taskTitle!);
    }
    if (state.isPaused) {
      return str.ffHeroPaused;
    }
    if (state.pendingBreak) {
      return str.ffHeroBreakTurn;
    }
    if (state.todaySessions > 0 || state.todayMinutes > 0) {
      return str.ffHeroTodaySessions(str.ffInt(state.todaySessions));
    }
    return str.ffHeroTapToStart;
  }

  @override
  Widget build(BuildContext context) {
    final str = ref.watch(appStringsProvider);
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
              tag: str.ffNavPlan,
              title: str.ffPomodoroWord,
              subtitle: _heroSubtitle(state),
              // Giant number = today's real focus minutes.
              // Unit included: a lone giant «۰» reads as a dot.
              value: state.loading
                  ? '…'
                  : state.error != null
                  ? '—'
                  : str.ffMinutesValue(str.ffInt(state.todayMinutes)),
              segments: [
                str.ffFocusTimer,
                str.ffFocusStats,
                str.ffFocusHistory,
                str.ffFocusSettings,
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
class _TimerDisplay extends ConsumerStatefulWidget {
  const _TimerDisplay({required this.state});

  final FocusTimerState state;

  @override
  ConsumerState<_TimerDisplay> createState() => _TimerDisplayState();
}

class _TimerDisplayState extends ConsumerState<_TimerDisplay> {
  AppStrings get str => ref.read(appStringsProvider);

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
      FocusPhase.focus => str.ffFocusPhaseFocus,
      FocusPhase.shortBreak => str.ffFocusPhaseShortBreak,
      FocusPhase.longBreak => str.ffFocusPhaseLongBreak,
      FocusPhase.flowFocus => str.ffFocusPhaseFlow,
      FocusPhase.flowBreak => str.ffFocusPhaseShortBreak,
      FocusPhase.idle =>
        pendingLongBreak ? str.ffFocusPhaseLongBreak : str.ffFocusPhaseFocus,
    };
  }

  String _nextPhasePreview(AppStrings str, FocusTimerState state) {
    final settings = state.settings;
    final next = state.pendingBreak
        ? (state.pendingLongBreak
              ? FocusPhase.longBreak
              : FocusPhase.shortBreak)
        : nextPhaseInCycle(
            current: state.phase,
            completedFocusInCycle: settings.cycleCompleted,
            sessionsBeforeLong: settings.sessionsBeforeLong,
          );
    final minutes = switch (next) {
      FocusPhase.shortBreak => settings.shortBreakMinutes,
      FocusPhase.longBreak => settings.longBreakMinutes,
      _ => settings.focusMinutes,
    };
    return str.uxNextPhase(
      _phaseLabel(next, next == FocusPhase.longBreak),
      str.number(minutes),
    );
  }

  @override
  Widget build(BuildContext context) {
    final str = ref.watch(appStringsProvider);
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
      label: '$phaseLabel${str.ffListJoin}$timeText',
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
                      padding: const EdgeInsets.all(GardenSpace.s16),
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
                              state.pendingBreak) ...[
                            Text(
                              '${str.ffFocusCycleLabel} '
                              '${str.digits((settings.cycleCompleted + 1).toString())} '
                              '${str.ffFocusCycleOf} '
                              '${str.digits(settings.sessionsBeforeLong.toString())}',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: tokens.mutedText,
                                height: 1.6,
                              ),
                            ),
                            const SizedBox(height: GardenSpace.s4),
                            // Cycle dots 1–4: filled = completed
                            // focus sessions this cycle (law view).
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (
                                  var i = 0;
                                  i < settings.sessionsBeforeLong;
                                  i++
                                )
                                  Container(
                                    width: 8,
                                    height: 8,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: i < settings.cycleCompleted
                                          ? tokens.primary
                                          : tokens.outlineVariant,
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: GardenSpace.s4),
                            // Next-phase preview from the same law
                            // sequence the engine auto-runs.
                            Text(
                              _nextPhasePreview(str, state),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: tokens.mutedText,
                                height: 1.6,
                              ),
                            ),
                          ],
                          if (state.phase == FocusPhase.flowFocus)
                            Text(
                              '${str.ffFocusFlowBudgetLabel} '
                              '${str.digits(flowBreakBudgetMinutes(focusElapsedMinutes: state.elapsedSecondsAt(now) ~/ 60, focusMinutes: settings.focusMinutes, shortBreakMinutes: settings.shortBreakMinutes).toString())} '
                              '${str.ffFocusMinutesShort}',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: tokens.mutedText,
                                height: 1.6,
                              ),
                            ),
                          if (state.isPaused)
                            Text(
                              str.ffPausedShort,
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
    final str = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final theme = Theme.of(context);
    final settings = state.settings;
    final isFlow = settings.mode == FocusMode.flow;

    // 1.5.0 commercial order: purpose FIRST (Pomodoro is for any
    // purpose the user sets — study, work, exercise, reading…),
    // then the timer and its one primary action; mode, preset
    // and task link are secondary settings below.
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _PurposeSelector(state: state),
        const SizedBox(height: GardenSpace.cardGap),
        if (state.isIdle)
          // On a white card: bare on the program gradient the
          // track tone matched the ground and vanished (v8).
          BigCard(
            padding: const EdgeInsets.all(12),
            child: SegmentedPillToggle<FocusMode>(
              values: const [FocusMode.pomodoro, FocusMode.flow],
              labels: [str.ffFocusModePomodoro, str.ffFocusModeFlow],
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
                label: isFlow ? str.ffFocusModeFlow : str.ffFocusModePomodoro,
                icon: isFlow
                    ? GardenIcons.trendingUpOutlined
                    : GardenIcons.timerOutlined,
                color: tokens.riverText,
              ),
              const SizedBox(width: GardenSpace.s12),
              Expanded(
                child: Text(
                  str.ffModeLockedMidSession,
                  style: tokens.bodySmallStyle(color: tokens.mutedText),
                ),
              ),
            ],
          ),
        if (state.isIdle) ...[
          const SizedBox(height: GardenSpace.cardGap),
          _PresetRow(state: state),
        ],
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
        _TaskChip(state: state),
        if (state.phase == FocusPhase.shortBreak ||
            state.phase == FocusPhase.flowBreak ||
            state.phase == FocusPhase.longBreak ||
            state.pendingBreak) ...[
          const SizedBox(height: GardenSpace.cardGap),
          BigCard(
            padding: const EdgeInsets.all(GardenSpace.s16),
            child: Text(
              (state.phase == FocusPhase.longBreak || state.pendingLongBreak)
                  ? str.ffPomoBreakGuideLong
                  : str.ffPomoBreakGuideShort,
              style: tokens.bodyStyle(color: tokens.mutedText),
            ),
          ),
        ],
        const SizedBox(height: GardenSpace.cardGap),
        _TodayProgress(state: state),
        const SizedBox(height: GardenSpace.s12),
        Text(
          str.ffFocusHonestyNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: tokens.mutedText,
            height: 1.7,
          ),
          textAlign: TextAlign.center,
        ),
        if (kIsWeb) ...[
          SizedBox(height: tokens.spacingSm),
          Text(
            str.ffFocusWebAlarmNote,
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

/// What this Pomodoro is for. Idle: purpose chips (study, work,
/// exercise, reading, writing, language, music, meditation,
/// general focus, or a custom label typed by the user) — the
/// choice persists as the default for the next sessions.
/// Running/paused: the session's purpose stays visible; it
/// cannot change mid-session, exactly like the mode.
class _PurposeSelector extends ConsumerWidget {
  const _PurposeSelector({required this.state});

  final FocusTimerState state;

  Future<void> _customLabel(BuildContext context, WidgetRef ref) async {
    final str = ref.read(appStringsProvider);
    final controller = TextEditingController(text: state.purposeLabel ?? '');
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: GardenSpace.s20,
          right: GardenSpace.s20,
          top: GardenSpace.s20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + GardenSpace.s20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(str.ffPomoPurposeCustomTitle),
            const SizedBox(height: GardenSpace.s12),
            TextField(
              controller: controller,
              autofocus: true,
              maxLength: 60,
              decoration: InputDecoration(
                hintText: str.ffPomoPurposeCustomHint,
              ),
              onSubmitted: (_) => Navigator.of(context).pop(true),
            ),
            const SizedBox(height: GardenSpace.s16),
            GardenButton(
              label: str.ffSave,
              expand: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
    if (saved == true) {
      await ref
          .read(focusControllerProvider.notifier)
          .setPurpose(PomodoroPurpose.custom, label: controller.text);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
    final tokens = context.garden;
    if (!state.isIdle) {
      return Row(
        children: [
          GardenPillTag(
            label: str.ffPomoPurposeCurrent(
              str.ffPurposeLabel(state.purpose, state.purposeLabel),
            ),
            icon: GardenIcons.timerOutlined,
            color: tokens.riverText,
          ),
        ],
      );
    }
    return BigCard(
      padding: const EdgeInsets.all(GardenSpace.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            str.ffPomoPurposeTitle,
            style: tokens
                .subtitleStyle(color: context.gardenV6.onCard)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: GardenSpace.s4),
          Text(
            str.ffPomoPurposeSubtitle,
            style: tokens.bodySmallStyle(color: tokens.mutedText),
          ),
          const SizedBox(height: GardenSpace.s12),
          Wrap(
            spacing: GardenSpace.s8,
            runSpacing: GardenSpace.s8,
            children: [
              for (final purpose in PomodoroPurpose.values)
                ChoiceChip(
                  label: Text(
                    purpose == PomodoroPurpose.custom
                        ? str.ffPurposeLabel(purpose, state.purposeLabel)
                        : str.ffPurposeLabel(purpose),
                  ),
                  selected: state.purpose == purpose,
                  onSelected: (_) {
                    if (purpose == PomodoroPurpose.custom) {
                      _customLabel(context, ref);
                    } else {
                      ref
                          .read(focusControllerProvider.notifier)
                          .setPurpose(purpose);
                    }
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TaskChip extends ConsumerWidget {
  const _TaskChip({required this.state});

  final FocusTimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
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
                  state.taskTitle ?? str.ffFocusNoTask,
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
                  child: Text(str.ffFocusPickTask),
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
                '${str.ffFocusSessionsDone} '
                '${str.digits(doneSessions.toString())} '
                '${str.ffFocusSessionsUnit}',
                style: tokens
                    .bodySmallStyle(color: tokens.mutedText)
                    .copyWith(fontFeatures: GardenType.tabular),
              ),
            ),
          if (state.taskId != null && state.isIdle) ...[
            _EstimatedFinish(state: state),
            _EstimateVsActual(state: state),
          ],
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
    final str = ref.watch(appStringsProvider);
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
            child: Text(str.ffFocusTaskEstimateDone, style: style),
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
            '${str.ffFocusEstimatedFinish} '
            '${str.digits('$hh:$mm')}',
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
    final str = ref.read(appStringsProvider);
    // Chrome-glass dialog (materializes, spends the modal blur).
    final confirmed = await showGardenDialog<bool>(
      context,
      title: str.ffFocusFinishEarlyTitle,
      message: str.ffFocusFinishEarlyBody,
      actions: [
        GardenButton(
          label: str.ffCancel,
          kind: GardenButtonKind.secondary,
          height: GardenV6Tokens.ctaHeight,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        GardenButton(
          label: str.ffFocusFinishEarly,
          onPressed: () => Navigator.of(context).pop(true),
        ),
      ],
    );
    if (confirmed == true && context.mounted) {
      final note = await _reviewNote(context, ref);
      await ref
          .read(focusControllerProvider.notifier)
          .finishEarlyWithReview(note ?? '');
    }
  }

  Future<String?> _reviewNote(BuildContext context, WidgetRef ref) async {
    final str = ref.read(appStringsProvider);
    final controller = TextEditingController();
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          left: GardenSpace.s20,
          right: GardenSpace.s20,
          top: GardenSpace.s20,
          bottom: MediaQuery.viewInsetsOf(context).bottom + GardenSpace.s20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(str.ffPomoReviewTitle),
            const SizedBox(height: GardenSpace.s12),
            TextField(
              controller: controller,
              maxLines: 3,
              decoration: InputDecoration(hintText: str.ffPomoReviewHint),
            ),
            const SizedBox(height: GardenSpace.s16),
            GardenButton(
              label: str.ffPomoReviewSave,
              expand: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
    return saved == true ? controller.text : null;
  }

  Future<void> _logInterruption(BuildContext context, WidgetRef ref) async {
    final str = ref.read(appStringsProvider);
    final controller = TextEditingController();
    var kind = InterruptionKind.internal;
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheetState) => Padding(
          padding: EdgeInsets.only(
            left: GardenSpace.s20,
            right: GardenSpace.s20,
            top: GardenSpace.s20,
            bottom: MediaQuery.viewInsetsOf(context).bottom + GardenSpace.s20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(str.ffPomoInterruption),
              const SizedBox(height: GardenSpace.s12),
              SegmentedPillToggle<InterruptionKind>(
                values: const [
                  InterruptionKind.internal,
                  InterruptionKind.external,
                ],
                labels: [
                  str.ffPomoInterruptionInternal,
                  str.ffPomoInterruptionExternal,
                ],
                selected: kind,
                onChanged: (v) => setSheetState(() => kind = v),
              ),
              const SizedBox(height: GardenSpace.s12),
              TextField(
                controller: controller,
                decoration: InputDecoration(
                  hintText: str.ffPomoInterruptionHint,
                ),
              ),
              const SizedBox(height: GardenSpace.s16),
              GardenButton(
                label: str.ffPomoInterruption,
                expand: true,
                onPressed: () => Navigator.of(context).pop(true),
              ),
            ],
          ),
        ),
      ),
    );
    if (saved == true) {
      await ref
          .read(focusControllerProvider.notifier)
          .logInterruption(kind, note: controller.text);
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(str.ffPomoInterruptionSaved)));
      }
    }
  }

  Future<void> _voidSession(BuildContext context, WidgetRef ref) async {
    final str = ref.read(appStringsProvider);
    final reason = await showModalBottomSheet<VoidReason>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.all(GardenSpace.s20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(str.ffPomoVoidTitle),
                  const SizedBox(height: GardenSpace.s8),
                  Text(str.ffPomoVoidBody),
                ],
              ),
            ),
            for (final (value, label) in [
              (VoidReason.interruption, str.ffPomoVoidInterruption),
              (VoidReason.wrongTask, str.ffPomoVoidWrongTask),
              (VoidReason.tired, str.ffPomoVoidTired),
              (VoidReason.emergency, str.ffPomoVoidEmergency),
              (VoidReason.other, str.ffPomoVoidOther),
            ])
              ListTile(
                title: Text(label),
                onTap: () => Navigator.of(context).pop(value),
              ),
          ],
        ),
      ),
    );
    if (reason != null) {
      await ref.read(focusControllerProvider.notifier).voidSession(reason);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
    final controller = ref.read(focusControllerProvider.notifier);

    if (state.isIdle && state.pendingBreak) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          BlackPillButton(
            label: state.pendingLongBreak
                ? str.ffFocusStartLongBreak
                : str.ffFocusStartBreak,
            icon: GardenIcons.coffeeOutlined,
            onPressed: controller.startBreak,
          ),
          const SizedBox(height: GardenSpace.s12),
          GardenButton(
            label: str.ffFocusSkipBreak,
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
        label: isFlow ? str.ffFocusStartFlow : str.ffFocusStart,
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
                label: state.isRunning ? str.ffFocusPause : str.ffFocusResume,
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
                label: str.ffFocusSkipPhase,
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
                  label: str.ffFocusAddFiveMinutes,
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
                      label: str.ffFocusTakeBreak,
                      icon: GardenIcons.coffeeOutlined,
                      kind: GardenButtonKind.secondary,
                      expand: true,
                      onPressed: controller.takeFlowBreak,
                    )
                  : GardenButton(
                      label: str.ffFocusFinishEarly,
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
            label: str.ffFocusFinishEarly,
            kind: GardenButtonKind.secondary,
            expand: true,
            onPressed: () => _confirmFinishEarly(context, ref),
          ),
        ],
        if (state.phase == FocusPhase.focus || isFlowFocus) ...[
          const SizedBox(height: GardenSpace.s12),
          Row(
            children: [
              Expanded(
                child: GardenButton(
                  label: state.currentInterruptions.isEmpty
                      ? str.ffPomoInterruption
                      : '${str.ffPomoInterruption} '
                            '(${str.ffInt(state.currentInterruptions.length)})',
                  kind: GardenButtonKind.secondary,
                  expand: true,
                  onPressed: () => _logInterruption(context, ref),
                ),
              ),
              const SizedBox(width: GardenSpace.s16),
              Expanded(
                child: GardenButton(
                  label: str.ffPomoVoid,
                  kind: GardenButtonKind.ghost,
                  expand: true,
                  onPressed: () => _voidSession(context, ref),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _TodayProgress extends ConsumerWidget {
  const _TodayProgress({required this.state});

  final FocusTimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final goal = state.settings.dailyGoalSessions;
    final progress = goal <= 0
        ? 0.0
        : (state.todaySessions / goal).clamp(0.0, 1.0);
    final stats = <(String, String)>[
      (str.ffInt(state.todaySessions), str.ffFocusSessionsUnit),
      (str.ffInt(state.todayMinutes), str.ffFocusMinutesShort),
      (str.ffInt(state.streak), str.ffFocusStreakLabel),
    ];
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenSectionTitle(
            title: str.ffFocusToday,
            subtitle: goal <= 0
                ? null
                : '${str.ffFocusDailyGoal} ${str.ffInt(goal)} '
                      '${str.ffFocusSessionsUnit}',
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
          GradientProgressBar(value: progress, semanticLabel: str.ffFocusToday),
        ],
      ),
    );
  }
}

// ---------- Stats ----------

class _StatsSection extends ConsumerWidget {
  const _StatsSection({required this.state});

  final FocusTimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
    final maxMinutes = state.weekStats.isEmpty
        ? 0
        : state.weekStats.map((d) => d.minutes).reduce((a, b) => a > b ? a : b);
    final hasSessions =
        state.weekStats.isNotEmpty && state.weekStats.any((d) => d.minutes > 0);

    final weekTotal = StatFact(
      label: str.ffFocusWeekTotal,
      value: str.ffInt(state.weekTotalMinutes),
      caption: str.ffFocusMinutesShort,
      trailing: programClayImage('clock', size: 44),
    );
    final bestDay = StatFact(
      label: str.ffFocusBestDay,
      value: str.ffInt(state.bestDayMinutes),
      caption: str.ffFocusMinutesShort,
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
                title: str.ffFocusLast7Days,
                subtitle:
                    '${str.ffFocusStreakLabel}: '
                    '${str.ffInt(state.streak)} ${str.ffFocusDaysUnit}',
              ),
              const SizedBox(height: GardenSpace.sectionHeaderGap),
              if (!hasSessions)
                GardenEmptyState(
                  title: str.ffRiverCalmTitle,
                  message: str.ffFocusNoSessions,
                )
              else
                GardenCapsuleBarChart(
                  values: [
                    for (final day in state.weekStats)
                      maxMinutes <= 0 ? 0.0 : day.minutes / maxMinutes,
                  ],
                  labels: [
                    for (final day in state.weekStats)
                      str.ffDayLabel(
                        DateTime.fromMillisecondsSinceEpoch(
                          localDayWindowMs(day.dayEpoch).startMs,
                        ),
                      ),
                  ],
                  // weekStats is oldest-first; the last bar is today.
                  highlightedIndex: state.weekStats.length - 1,
                  semanticLabel: str.ffWeekTotalSemantic(
                    str.ffInt(state.weekTotalMinutes),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: GardenSpace.cardGap),
        _MonthStats(state: state),
        const SizedBox(height: GardenSpace.cardGap),
        _PurposeStats(state: state),
        const SizedBox(height: GardenSpace.cardGap),
        FocusGroveCard(state: state),
      ],
    );
  }
}

/// Per-purpose breakdown (last 30 days): sessions, real minutes
/// and completion rate for each purpose the user actually ran —
/// study vs work vs exercise vs their own custom labels. Real
/// rows only; empty until the first finished session.
class _PurposeStats extends ConsumerWidget {
  const _PurposeStats({required this.state});

  final FocusTimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
    final tokens = context.garden;
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenSectionTitle(title: str.ffPomoPurposeStats),
          const SizedBox(height: GardenSpace.sectionHeaderGap),
          if (state.perPurposeStats.isEmpty)
            Text(
              str.ffPomoPurposeNoSessions,
              style: tokens.bodyStyle(color: tokens.mutedText),
            )
          else
            for (final stat in state.perPurposeStats)
              Padding(
                padding: const EdgeInsets.only(bottom: GardenSpace.s8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        str.ffPurposeLabel(stat.purpose, stat.purposeLabel),
                        overflow: TextOverflow.ellipsis,
                        style: tokens.bodyStyle(color: tokens.mutedText),
                      ),
                    ),
                    Text(
                      '${str.ffInt(stat.sessions)} '
                      '${str.ffFocusSessionsUnit} • '
                      '${str.ffInt(stat.minutes)} '
                      '${str.ffFocusMinutesShort} • '
                      '${str.ffInt((stat.rate * 100).round())}٪',
                      style: tokens
                          .bodyStyle(color: context.gardenV6.onCard)
                          .copyWith(
                            fontWeight: FontWeight.w700,
                            fontFeatures: GardenType.tabular,
                          ),
                    ),
                  ],
                ),
              ),
        ],
      ),
    );
  }
}

// ---------- History ----------

class _HistorySection extends ConsumerStatefulWidget {
  const _HistorySection({required this.state});

  final FocusTimerState state;

  @override
  ConsumerState<_HistorySection> createState() => _HistorySectionState();
}

class _HistorySectionState extends ConsumerState<_HistorySection> {
  /// Null = all purposes.
  PomodoroPurpose? _filter;

  FocusTimerState get state => widget.state;

  Future<void> _deleteSession(
    BuildContext context,
    WidgetRef ref,
    FocusSession session,
  ) async {
    final str = ref.read(appStringsProvider);
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(focusControllerProvider.notifier);
    await controller.deleteSession(session.id);
    showGardenUndoSnackBarOnMessenger(
      messenger,
      message: str.ffFocusSessionDeletedMessage,
      onUndo: () => controller.restoreSession(session.id),
    );
  }

  String _typeLabel(AppStrings str, String type) {
    return switch (type) {
      'break' => str.ffFocusTypeBreak,
      'flow' => str.ffFocusTypeFlow,
      _ => str.ffFocusTypeFocus,
    };
  }

  String _statusLabel(AppStrings str, String status) {
    return switch (status) {
      'complete' => str.ffFocusStatusComplete,
      'partial' => str.ffFocusStatusPartial,
      'skipped' => str.ffFocusStatusSkipped,
      'voided' => str.ffPomoStatusVoided,
      'running' => str.ffFocusStatusRunning,
      'paused' => str.ffFocusStatusPaused,
      _ => status,
    };
  }

  @override
  Widget build(BuildContext context) {
    final str = ref.watch(appStringsProvider);
    final tokens = context.garden;
    if (state.sessions.isEmpty) {
      return BigCard(
        child: GardenEmptyState(
          illustration: programClayImage('lotus', size: 88),
          title: str.ffRiverCalmTitle,
          message: str.ffFocusNoSessions,
        ),
      );
    }
    final sessions = _filter == null
        ? state.sessions
        : state.sessions.where((s) => s.purpose == _filter).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Wrap(
          spacing: GardenSpace.s8,
          runSpacing: GardenSpace.s8,
          children: [
            ChoiceChip(
              label: Text(str.ffPomoPurposeAll),
              selected: _filter == null,
              onSelected: (_) => setState(() => _filter = null),
            ),
            for (final purpose in PomodoroPurpose.values)
              ChoiceChip(
                label: Text(str.ffPurposeLabel(purpose)),
                selected: _filter == purpose,
                onSelected: (_) => setState(() => _filter = purpose),
              ),
          ],
        ),
        const SizedBox(height: GardenSpace.cardGap),
        if (sessions.isEmpty)
          BigCard(
            child: GardenEmptyState(
              title: str.ffRiverCalmTitle,
              message: str.ffPomoPurposeNoSessions,
            ),
          ),
        for (final session in sessions) ...[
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
                        session.taskTitleSnapshot ?? str.ffFocusNoTask,
                        style: tokens
                            .subtitleStyle(color: context.gardenV6.onCard)
                            .copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: GardenSpace.s4),
                      Text(
                        '${str.ffDateLong(session.startedAt)} • '
                        '${str.ffPurposeLabel(session.purpose, session.purposeLabel)} • '
                        '${_typeLabel(str, session.type)} • '
                        '${str.ffFocusPlanned}: '
                        '${str.ffInt(session.plannedMinutes)} '
                        '${str.ffFocusMinutesShort} • '
                        '${str.ffFocusReal}: '
                        '${str.ffInt(session.realMinutes ?? 0)} '
                        '${str.ffFocusMinutesShort} • '
                        '${_statusLabel(str, session.status)}',
                        style: context.gardenV6.quietLabelStyle(tokens),
                      ),
                      if (session.note != null && session.note!.isNotEmpty) ...[
                        const SizedBox(height: GardenSpace.s4),
                        Text(
                          '${str.ffPomoNoteLabel}: ${session.note}',
                          style: context.gardenV6.quietLabelStyle(tokens),
                        ),
                      ],
                      if (session.distractions > 0) ...[
                        const SizedBox(height: GardenSpace.s4),
                        Text(
                          '${str.ffPomoInterruptionsThis}: '
                          '${str.ffInt(session.distractions)}',
                          style: context.gardenV6.quietLabelStyle(tokens),
                        ),
                      ],
                      if (session.note != null && session.note!.isNotEmpty) ...[
                        const SizedBox(height: GardenSpace.s4),
                        Text(
                          '${str.ffPomoNoteLabel}: ${session.note}',
                          style: context.gardenV6.quietLabelStyle(tokens),
                        ),
                      ],
                      if (session.distractions > 0) ...[
                        const SizedBox(height: GardenSpace.s4),
                        Text(
                          '${str.ffPomoInterruptionsThis}: '
                          '${str.ffInt(session.distractions)}',
                          style: context.gardenV6.quietLabelStyle(tokens),
                        ),
                      ],
                    ],
                  ),
                ),
                IconButton(
                  icon: const GardenIcon(
                    GardenIcons.deleteOutline,
                    size: GardenIcon.small,
                  ),
                  tooltip: str.ffDelete,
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
  AppStrings get str => ref.read(appStringsProvider);

  late int _focusMinutes;
  late int _shortBreakMinutes;
  late int _longBreakMinutes;
  late int _sessionsBeforeLong;
  late int _dailyGoalSessions;
  late bool _autoStartBreak;
  late bool _autoStartFocus;
  late bool _strictMode;
  late bool _vibrateOnEnd;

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
    _strictMode = s.strictMode;
    _vibrateOnEnd = s.vibrateOnEnd;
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
            tooltip: str.ffDecreaseLabel(label),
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
            label: '$label: ${str.ffInt(value)}',
            child: ExcludeSemantics(
              child: ConstrainedBox(
                // Fixed 48 slot: the value never shifts the
                // steppers as its digit count changes.
                constraints: const BoxConstraints(minWidth: 48),
                child: Text(
                  str.ffInt(value),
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
            tooltip: str.ffIncreaseLabel(label),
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
      strictMode: _strictMode,
      vibrateOnEnd: _vibrateOnEnd,
    );
    await ref.read(focusControllerProvider.notifier).saveSettings(settings);
    // Show «ذخیره شد.» only after an actual save completes, never
    // per keystroke (there is no text input here; every call is one
    // completed auto-save from a toggle flip or a stepper tap).
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(str.ffSavedMessage)));
  }

  @override
  Widget build(BuildContext context) {
    final str = ref.watch(appStringsProvider);
    final tokens = context.garden;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _stepper(
          label: str.ffFocusSettingFocusMinutes,
          value: _focusMinutes,
          min: minFocusMinutes,
          max: maxFocusMinutes,
          onChanged: (v) => _focusMinutes = v,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        _stepper(
          label: str.ffFocusSettingShortBreak,
          value: _shortBreakMinutes,
          min: minShortBreakMinutes,
          max: maxShortBreakMinutes,
          onChanged: (v) => _shortBreakMinutes = v,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        _stepper(
          label: str.ffFocusSettingLongBreak,
          value: _longBreakMinutes,
          min: minLongBreakMinutes,
          max: maxLongBreakMinutes,
          onChanged: (v) => _longBreakMinutes = v,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        _stepper(
          label: str.ffFocusSettingSessionsBeforeLong,
          value: _sessionsBeforeLong,
          min: minSessionsBeforeLong,
          max: maxSessionsBeforeLong,
          onChanged: (v) => _sessionsBeforeLong = v,
        ),
        const SizedBox(height: GardenSpace.cardGap),
        _stepper(
          label: str.ffFocusSettingDailyGoal,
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
              str.ffFocusSettingAutoStartBreak,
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
              str.ffFocusSettingAutoStartFocus,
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
        const SizedBox(height: GardenSpace.cardGap),
        BigCard(
          padding: const EdgeInsets.symmetric(
            horizontal: GardenSpace.s16,
            vertical: GardenSpace.s8,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  str.ffPomoStrict,
                  style: tokens.bodyStyle(color: context.gardenV6.onCard),
                ),
                value: _strictMode,
                activeThumbColor: context.gardenV6.onCta,
                activeTrackColor: context.gardenV6.cta,
                onChanged: (v) async {
                  setState(() => _strictMode = v);
                  await _saveCurrent();
                },
              ),
              Text(
                str.ffPomoStrictNote,
                style: tokens.bodySmallStyle(color: tokens.mutedText),
              ),
            ],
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
              str.ffPomoVibrate,
              style: tokens.bodyStyle(color: context.gardenV6.onCard),
            ),
            value: _vibrateOnEnd,
            activeThumbColor: context.gardenV6.onCta,
            activeTrackColor: context.gardenV6.cta,
            onChanged: (v) async {
              setState(() => _vibrateOnEnd = v);
              await _saveCurrent();
            },
          ),
        ),
        const SizedBox(height: GardenSpace.s16),
        Text(
          kIsWeb ? str.ffFocusSettingsNoteWeb : str.ffFocusSettingsNote,
          style: tokens.bodySmallStyle(color: tokens.mutedText),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

/// One-tap rhythms: classic 25/5, deep 50/10, gentle 15/3.
/// Custom intervals (settings steppers) show as «سفارشی»/Custom.
class _PresetRow extends ConsumerWidget {
  const _PresetRow({required this.state});

  final FocusTimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
    final settings = state.settings;
    final current = matchingPreset(
      focusMinutes: settings.focusMinutes,
      shortBreakMinutes: settings.shortBreakMinutes,
      longBreakMinutes: settings.longBreakMinutes,
      sessionsBeforeLong: settings.sessionsBeforeLong,
    );
    String label(FocusPreset preset) => switch (preset.id) {
      'deep' => str.ffPomoPresetDeep,
      'gentle' => str.ffPomoPresetGentle,
      _ => str.ffPomoPresetClassic,
    };
    return BigCard(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: GardenSpace.s8,
        runSpacing: GardenSpace.s8,
        children: [
          for (final preset in focusPresets)
            ChoiceChip(
              label: Text(label(preset)),
              selected: current?.id == preset.id,
              onSelected: (_) => ref
                  .read(focusControllerProvider.notifier)
                  .applyPreset(preset),
            ),
          if (current == null)
            ChoiceChip(
              label: Text(str.ffPomoPresetCustom),
              selected: true,
              onSelected: (_) {},
            ),
        ],
      ),
    );
  }
}

/// Estimate (explicit pomodoros, else from estimated minutes)
/// versus actual completed pomodoros for the selected task,
/// with a stepper to set the explicit estimate.
class _EstimateVsActual extends ConsumerWidget {
  const _EstimateVsActual({required this.state});

  final FocusTimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final taskId = state.taskId!;
    final repo = ref.watch(focusRepositoryProvider);
    return FutureBuilder<int?>(
      future: repo.taskPomodoroEstimate(taskId),
      builder: (context, snapshot) {
        final tasks = ref.watch(tasksControllerProvider).valueOrNull?.tasks;
        final task = tasks?.where((t) => t.id == taskId).firstOrNull;
        final estimate =
            snapshot.data ??
            estimatedPomodoros(
              estimatedMinutes: task?.estimatedMinutes,
              focusMinutes: state.settings.focusMinutes,
            );
        final done =
            ref.watch(completedFocusForTaskProvider(taskId)).valueOrNull ?? 0;
        final verdict = estimateVerdict(
          estimatedPomodorosCount: estimate,
          actualPomodoros: done,
        );
        final style = tokens
            .bodySmallStyle(color: tokens.mutedText)
            .copyWith(fontFeatures: GardenType.tabular);
        return Padding(
          padding: const EdgeInsetsDirectional.only(
            start: 60,
            top: GardenSpace.s4,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      str.ffPomoEstimateVsActual(
                        str.ffInt(estimate),
                        str.ffInt(done),
                      ),
                      style: style,
                    ),
                  ),
                  IconButton(
                    icon: const GardenIcon(
                      GardenIcons.removeOutlined,
                      size: GardenIcon.small,
                    ),
                    tooltip: str.ffDecreaseLabel(str.ffPomoEstimateSet),
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: estimate > 1
                        ? () async {
                            await repo.setTaskPomodoroEstimate(
                              taskId,
                              estimate - 1,
                            );
                            ref.invalidate(completedFocusForTaskProvider);
                          }
                        : null,
                  ),
                  IconButton(
                    icon: const GardenIcon(
                      GardenIcons.addOutlined,
                      size: GardenIcon.small,
                    ),
                    tooltip: str.ffIncreaseLabel(str.ffPomoEstimateSet),
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    onPressed: () async {
                      await repo.setTaskPomodoroEstimate(taskId, estimate + 1);
                      ref.invalidate(completedFocusForTaskProvider);
                    },
                  ),
                ],
              ),
              if (verdict.shouldSplit)
                Text(
                  str.ffPomoShouldSplit,
                  style: style.copyWith(color: tokens.terracottaText),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// 30-day aggregates: minutes, completion rate, voided,
/// interruptions, best hour, per-task actuals, recent
/// interruption review list. All from real rows.
class _MonthStats extends ConsumerWidget {
  const _MonthStats({required this.state});

  final FocusTimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final str = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final month = state.monthStats;
    if (month == null) return const SizedBox.shrink();
    final percent = (month.rate * 100).round();
    final rows = <(String, String)>[
      (
        str.ffPomoStatsMonth,
        '${str.ffInt(month.minutes)} ${str.ffFocusMinutesShort}',
      ),
      (str.ffPomoCompletionRate, '${str.ffInt(percent)}٪'),
      (str.ffPomoVoidedCount, str.ffInt(month.voided)),
      (
        str.ffPomoInterruptionsTotal,
        '${str.ffInt(month.interruptions)} '
            '(${str.ffPomoInterruptionInternal}: '
            '${str.ffInt(month.internalInterruptions)} • '
            '${str.ffPomoInterruptionExternal}: '
            '${str.ffInt(month.externalInterruptions)})',
      ),
      if (month.bestHour >= 0)
        (
          str.ffPomoBestHour,
          str.digits('${month.bestHour.toString().padLeft(2, '0')}:00'),
        ),
    ];
    return BigCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenSectionTitle(title: str.ffPomoStatsMonth),
          const SizedBox(height: GardenSpace.sectionHeaderGap),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.only(bottom: GardenSpace.s8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: tokens.bodyStyle(color: tokens.mutedText),
                    ),
                  ),
                  Text(
                    value,
                    style: tokens
                        .bodyStyle(color: context.gardenV6.onCard)
                        .copyWith(
                          fontWeight: FontWeight.w700,
                          fontFeatures: GardenType.tabular,
                        ),
                  ),
                ],
              ),
            ),
          if (state.perTaskStats.isNotEmpty) ...[
            const SizedBox(height: GardenSpace.s8),
            Text(
              str.ffPomoPerTask,
              style: tokens
                  .subtitleStyle(color: context.gardenV6.onCard)
                  .copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: GardenSpace.s8),
            for (final task in state.perTaskStats)
              Padding(
                padding: const EdgeInsets.only(bottom: GardenSpace.s8),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        task.title.isEmpty ? str.ffFocusNoTask : task.title,
                        overflow: TextOverflow.ellipsis,
                        style: tokens.bodyStyle(color: tokens.mutedText),
                      ),
                    ),
                    Text(
                      '${str.ffInt(task.sessions)} '
                      '${str.ffFocusSessionsUnit} • '
                      '${str.ffInt(task.minutes)} '
                      '${str.ffFocusMinutesShort}',
                      style: tokens.bodyStyle(color: tokens.mutedText),
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: GardenSpace.s8),
          Text(
            str.ffPomoRecentInterruptions,
            style: tokens
                .subtitleStyle(color: context.gardenV6.onCard)
                .copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: GardenSpace.s8),
          if (state.recentInterruptions.isEmpty)
            Text(
              str.ffPomoNoInterruptions,
              style: tokens.bodyStyle(color: tokens.mutedText),
            )
          else
            for (final entry in state.recentInterruptions.take(10))
              Padding(
                padding: const EdgeInsets.only(bottom: GardenSpace.s8),
                child: Text(
                  '${entry.kind == InterruptionKind.external ? str.ffPomoInterruptionExternal : str.ffPomoInterruptionInternal}'
                  '${entry.note.isEmpty || entry.note == 'strict:leave' ? '' : ' • ${entry.note}'}'
                  ' • ${str.ffDateLong(entry.createdAt)}',
                  style: tokens.bodyStyle(color: tokens.mutedText),
                ),
              ),
        ],
      ),
    );
  }
}
