import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/fitness/fitness_logic.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_fitness_focus.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import 'fitness_controller.dart';
import 'fitness_repository.dart';
import 'session_summary_sheet.dart';

/// One exercise inside the running session: the exercise plus its
/// set/rep/rest plan for this session.
typedef _PlanItem = ({
  Exercise exercise,
  int sets,
  int minReps,
  int maxReps,
  int restSeconds,
});

/// One set logged in this session, as shown in the exercise block.
typedef _LoggedSet = ({
  double weightKg,
  int reps,
  int? rpe,
  bool isWarmup,
  bool isPr,
});

/// Runs one workout session. The session is ALREADY started — the
/// caller did `startSession` and passes the [sessionId] in.
///
/// Layout: stop rules (always visible) → warm-up block with a 5:00
/// countdown (dismissible, never blocks the exercises below) →
/// exercise blocks. After each logged working set a rest countdown
/// banner appears at the bottom with a skip button. «پایان تمرین»
/// opens the summary sheet; confirming finishes the session and
/// pops back.
///
/// When [routine] is null (quick start) the user picks exercises
/// from a list instead; each picked exercise runs 3×8–12.
class SessionRunnerPage extends ConsumerStatefulWidget {
  const SessionRunnerPage({
    super.key,
    this.routine,
    required this.sessionTitle,
    required this.sessionId,
    required this.routineName,
  });

  final Routine? routine;
  final String sessionTitle;
  final String sessionId;
  final String routineName;

  @override
  ConsumerState<SessionRunnerPage> createState() => _SessionRunnerPageState();
}

class _SessionRunnerPageState extends ConsumerState<SessionRunnerPage> {
  AppStrings get str => ref.read(appStringsProvider);

  static const _warmupSeconds = 300;

  final DateTime _startedAt = DateTime.now();

  bool _warmupVisible = true;
  int _warmupRemaining = _warmupSeconds;
  Timer? _warmupTimer;

  int? _restRemaining;
  Timer? _restTimer;

  /// Sets logged in this session (all exercises), for the summary
  /// sheet snapshot. Built locally; the database rows are written
  /// by the exercise blocks through the controller.
  final List<SessionSet> _loggedSets = [];
  int _prCount = 0;

  // Quick start (no routine): the exercise picker state.
  List<Exercise>? _allExercises;
  final List<Exercise> _picked = [];

  @override
  void initState() {
    super.initState();
    _warmupTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_warmupRemaining > 0) _warmupRemaining--;
        if (_warmupRemaining <= 0) _warmupTimer?.cancel();
      });
    });
    if (widget.routine == null) _loadExercises();
  }

  @override
  void dispose() {
    _warmupTimer?.cancel();
    _restTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadExercises() async {
    final exercises = await ref
        .read(fitnessControllerProvider.notifier)
        .listExercises();
    if (mounted) setState(() => _allExercises = exercises);
  }

  List<_PlanItem> get _planItems {
    final routine = widget.routine;
    if (routine != null) {
      return routine
          .itemsForSession(widget.sessionTitle)
          .where((item) => item.exercise != null)
          .map<_PlanItem>(
            (item) => (
              exercise: item.exercise!,
              sets: item.sets,
              minReps: item.minReps,
              maxReps: item.maxReps,
              restSeconds: item.restSeconds,
            ),
          )
          .toList();
    }
    return _picked
        .map<_PlanItem>(
          (exercise) => (
            exercise: exercise,
            sets: 3,
            minReps: 8,
            maxReps: 12,
            restSeconds: exercise.defaultRest,
          ),
        )
        .toList();
  }

  void _startRest(int seconds) {
    _restTimer?.cancel();
    setState(() => _restRemaining = seconds);
    _restTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        _restRemaining = (_restRemaining ?? 0) - 1;
        if ((_restRemaining ?? 0) <= 0) {
          _restRemaining = null;
          _restTimer?.cancel();
        }
      });
    });
  }

  void _onSetLogged(
    SessionSet set, {
    required bool isPr,
    required bool isWorkingSet,
    required int restSeconds,
  }) {
    setState(() {
      _loggedSets.add(set);
      if (isPr) _prCount++;
    });
    if (isWorkingSet) _startRest(restSeconds);
  }

  void _addPicked(Exercise exercise) {
    if (_picked.any((e) => e.id == exercise.id)) return;
    setState(() => _picked.add(exercise));
  }

  WorkoutSession _snapshot() {
    return WorkoutSession(
      id: widget.sessionId,
      routineId: widget.routine?.id,
      routineNameSnapshot: widget.routineName,
      startedAt: _startedAt,
      durationSeconds: DateTime.now().difference(_startedAt).inSeconds,
      sets: List.of(_loggedSets),
      createdAt: _startedAt,
    );
  }

  Future<void> _openSummary() async {
    final finished = await showGardenChromeSheet<bool>(
      context,
      builder: (_) => SessionSummarySheet(
        session: _snapshot(),
        newPrCount: _prCount,
        onFinish: ({feedback, note}) => ref
            .read(fitnessControllerProvider.notifier)
            .finishSession(widget.sessionId, feedback: feedback, note: note),
      ),
    );
    if (finished == true && mounted) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(content: Text(str.ffFitnessSessionFinished)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final str = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    final items = _planItems;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: tokens.onBackground,
        title: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              str.ffStoredLabel(widget.routineName),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              str.ffStoredLabel(widget.sessionTitle),
              style: textTheme.bodySmall?.copyWith(color: tokens.mutedText),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
      body: GardenPageBackground(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(
                  tokens.pageMargin,
                  tokens.spacingLg,
                  tokens.pageMargin,
                  tokens.spacingXxl,
                ),
                children: [
                  _stopRulesCard(context),
                  SizedBox(height: tokens.cardGap),
                  if (_warmupVisible) ...[
                    _warmupCard(context),
                    SizedBox(height: tokens.cardGap),
                  ],
                  if (widget.routine == null) ...[
                    _pickerCard(context),
                    SizedBox(height: tokens.cardGap),
                  ],
                  if (items.isEmpty)
                    GardenEmptyState(
                      title: str.ffNoExercisePickedYet,
                      message: str.ffFitnessNoRoutineItems,
                    )
                  else
                    for (final item in items) ...[
                      _ExerciseBlock(
                        key: ValueKey(item.exercise.id),
                        sessionId: widget.sessionId,
                        plan: item,
                        onSetLogged: _onSetLogged,
                      ),
                      SizedBox(height: tokens.cardGap),
                    ],
                ],
              ),
            ),
            if (_restRemaining != null) _restBanner(context),
            Padding(
              padding: EdgeInsets.fromLTRB(
                tokens.pageMargin,
                GardenSpace.s12,
                tokens.pageMargin,
                GardenSpace.s16,
              ),
              child: GardenPrimaryAction(
                label: str.ffFitnessFinishSession,
                icon: GardenIcons.flagOutlined,
                onPressed: _openSummary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stopRulesCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    return GardenGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenSectionHeader(
            title: str.ffFitnessStopRulesTitle,
            icon: GardenIcons.warningAmberOutlined,
            iconColor: tokens.errorText,
          ),
          SizedBox(height: tokens.sectionHeaderGap),
          Text(
            str.ffFitnessStopRulesBody,
            style: textTheme.bodyMedium?.copyWith(
              color: tokens.errorText,
              height: 1.8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _warmupCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    return GardenGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenSectionHeader(
            title: str.ffFitnessWarmupTitle,
            icon: GardenIcons.wbSunnyOutlined,
            iconColor: tokens.warningText,
          ),
          SizedBox(height: tokens.sectionHeaderGap),
          Text(
            str.ffFitnessWarmupBody,
            style: textTheme.bodyMedium?.copyWith(
              color: tokens.mutedText,
              height: 1.8,
            ),
          ),
          SizedBox(height: tokens.spacingSm),
          Row(
            children: [
              Semantics(
                label: str.ffWarmupRemaining(
                  str.digits(formatRestSeconds(_warmupRemaining)),
                ),
                child: Text(
                  str.digits(formatRestSeconds(_warmupRemaining)),
                  style: tokens.statStyle().copyWith(
                    fontSize: GardenType.title,
                    height: 1.4,
                  ),
                ),
              ),
              const Spacer(),
              GardenButton(
                label: str.ffFitnessRestSkip,
                kind: GardenButtonKind.ghost,
                onPressed: () {
                  _warmupTimer?.cancel();
                  setState(() => _warmupVisible = false);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _pickerCard(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    final exercises = _allExercises;
    return GardenGlassSection(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GardenSectionHeader(
            title: str.ffFitnessAddExercise,
            icon: GardenIcons.fitnessCenterOutlined,
          ),
          SizedBox(height: tokens.sectionHeaderGap),
          if (exercises == null)
            const GardenSkeleton(rows: 2, hero: false)
          else
            SizedBox(
              height: GardenSpace.s40 * 8,
              child: ListView.builder(
                itemCount: exercises.length,
                itemBuilder: (context, index) {
                  final exercise = exercises[index];
                  final picked = _picked.any((e) => e.id == exercise.id);
                  return ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            exercise.nameFa,
                            style: textTheme.bodyLarge,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        GardenButton(
                          label: picked
                              ? str.ffAdded
                              : str.ffFitnessAddExercise,
                          kind: GardenButtonKind.ghost,
                          onPressed: picked ? null : () => _addPicked(exercise),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _restBanner(BuildContext context) {
    final tokens = context.garden;
    return Container(
      width: double.infinity,
      margin: EdgeInsets.fromLTRB(
        tokens.pageMargin,
        0,
        tokens.pageMargin,
        tokens.spacingSm,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: tokens.spacingLg,
        vertical: tokens.spacingSm,
      ),
      decoration: BoxDecoration(
        color: tokens.forest800,
        borderRadius: BorderRadius.circular(tokens.radiusCard),
      ),
      child: Row(
        children: [
          GardenIcon(GardenIcons.timerOutlined, color: tokens.cream),
          SizedBox(width: tokens.spacingSm),
          Expanded(
            child: Semantics(
              liveRegion: true,
              label:
                  '${str.ffFitnessRestTitle}: '
                  '${str.digits(formatRestSeconds(_restRemaining ?? 0))}',
              child: Text(
                '${str.ffFitnessRestTitle}: '
                '${str.digits(formatRestSeconds(_restRemaining ?? 0))}',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: tokens.cream,
                  fontWeight: FontWeight.w700,
                  height: 1.6,
                ),
              ),
            ),
          ),
          TextButton(
            onPressed: () {
              _restTimer?.cancel();
              setState(() => _restRemaining = null);
            },
            style: TextButton.styleFrom(
              minimumSize: const Size(48, 48),
              foregroundColor: tokens.cream,
            ),
            child: Text(str.ffFitnessRestSkip),
          ),
        ],
      ),
    );
  }
}

/// One exercise block: last-time line, target line, logged sets and
/// the log row (weight + reps + warm-up + RPE + «ثبت ست»).
///
/// Weight/reps prefill from the last set of the most recent
/// finished session containing this exercise; the first time, reps
/// prefill with the plan's minimum and weight stays empty. Tapping
/// «ثبت ست» with the prefilled values logs immediately (2-tap).
class _ExerciseBlock extends ConsumerStatefulWidget {
  const _ExerciseBlock({
    super.key,
    required this.sessionId,
    required this.plan,
    required this.onSetLogged,
  });

  final String sessionId;
  final _PlanItem plan;
  final void Function(
    SessionSet set, {
    required bool isPr,
    required bool isWorkingSet,
    required int restSeconds,
  })
  onSetLogged;

  @override
  ConsumerState<_ExerciseBlock> createState() => _ExerciseBlockState();
}

class _ExerciseBlockState extends ConsumerState<_ExerciseBlock> {
  AppStrings get str => ref.read(appStringsProvider);

  final _weightController = TextEditingController();
  final _repsController = TextEditingController();
  bool _isWarmup = false;
  int? _rpe;
  bool _logging = false;

  List<SessionSet>? _lastSets;
  final List<_LoggedSet> _logged = [];

  @override
  void initState() {
    super.initState();
    _loadLastSets();
  }

  @override
  void dispose() {
    _weightController.dispose();
    _repsController.dispose();
    super.dispose();
  }

  Future<void> _loadLastSets() async {
    final sets = await ref
        .read(fitnessControllerProvider.notifier)
        .lastSetsForExercise(widget.plan.exercise.id);
    if (!mounted) return;
    setState(() {
      _lastSets = sets;
      final working = sets.where((s) => !s.isWarmup).toList();
      final base = working.isNotEmpty
          ? working.last
          : (sets.isNotEmpty ? sets.last : null);
      if (base != null) {
        _weightController.text = _plainNumber(base.weightKg);
        _repsController.text = base.reps.toString();
      } else {
        _repsController.text = widget.plan.minReps.toString();
      }
    });
  }

  /// '60' for 60.0, '62.5' for 62.5 — for prefilling the field.
  String _plainNumber(double value) {
    return value == value.truncateToDouble()
        ? value.toInt().toString()
        : value.toString();
  }

  String _formatKg(double value) => str.digits(_plainNumber(value));

  /// Persian/Arabic digits and separators → Latin, for parsing
  /// user input typed with a Persian keyboard.
  String _toLatinDigits(String input) {
    const persian = '۰۱۲۳۴۵۶۷۸۹';
    const arabic = '٠١٢٣٤٥٦٧٨٩';
    final buffer = StringBuffer();
    for (final rune in input.runes) {
      final c = String.fromCharCode(rune);
      final p = persian.indexOf(c);
      if (p >= 0) {
        buffer.write(p);
        continue;
      }
      final a = arabic.indexOf(c);
      if (a >= 0) {
        buffer.write(a);
        continue;
      }
      if (c == '٫') {
        buffer.write('.');
        continue;
      }
      if (c == '٬') continue;
      buffer.write(c);
    }
    return buffer.toString();
  }

  double? _parseWeight(String text) =>
      double.tryParse(_toLatinDigits(text.trim()));

  int? _parseReps(String text) => int.tryParse(_toLatinDigits(text.trim()));

  bool get _canLog {
    final weight = _parseWeight(_weightController.text);
    final reps = _parseReps(_repsController.text);
    return weight != null && weight > 0 && reps != null && reps > 0;
  }

  Future<void> _logSet() async {
    if (_logging || !_canLog) return;
    final weight = _parseWeight(_weightController.text)!;
    final reps = _parseReps(_repsController.text)!;
    final wasWarmup = _isWarmup;
    final rpe = _rpe;
    setState(() => _logging = true);
    try {
      final setNumber = _logged.length + 1;
      final isPr = await ref
          .read(fitnessControllerProvider.notifier)
          .logSet(
            sessionId: widget.sessionId,
            exerciseId: widget.plan.exercise.id,
            exerciseName: widget.plan.exercise.nameFa,
            setNumber: setNumber,
            weightKg: weight,
            reps: reps,
            rpe: rpe,
            isWarmup: wasWarmup,
          );
      if (!mounted) return;
      final set = SessionSet(
        id: 'local:${DateTime.now().microsecondsSinceEpoch}:$setNumber',
        sessionId: widget.sessionId,
        exerciseId: widget.plan.exercise.id,
        exerciseNameSnapshot: widget.plan.exercise.nameFa,
        setNumber: setNumber,
        weightKg: weight,
        reps: reps,
        rpe: rpe,
        isWarmup: wasWarmup,
        createdAt: DateTime.now(),
      );
      setState(() {
        _logged.add((
          weightKg: weight,
          reps: reps,
          rpe: rpe,
          isWarmup: wasWarmup,
          isPr: isPr,
        ));
        // A warm-up set is a one-off; the next set defaults to
        // working. Weight/reps stay prefilled for the 2-tap flow.
        _isWarmup = false;
      });
      widget.onSetLogged(
        set,
        isPr: isPr,
        isWorkingSet: !wasWarmup,
        restSeconds: widget.plan.restSeconds,
      );
    } finally {
      if (mounted) setState(() => _logging = false);
    }
  }

  String _lastTimeLine() {
    final last = _lastSets;
    if (last == null) return str.ffFitnessLastTime;
    if (last.isEmpty) return str.ffFitnessNoLastTime;
    final working = last.where((s) => !s.isWarmup).toList();
    final shown = working.isEmpty ? last : working;
    final firstWeight = shown.first.weightKg;
    final sameWeight = shown.every((s) => s.weightKg == firstWeight);
    final repsPart = shown
        .map((s) => str.digits(s.reps.toString()))
        .join(str.ffListJoin);
    if (sameWeight) {
      return '${str.ffFitnessLastTime}: '
          '${_formatKg(firstWeight)} ${str.ffFitnessKg} × $repsPart';
    }
    final parts = shown
        .map((s) => '${_formatKg(s.weightKg)}×${str.digits(s.reps.toString())}')
        .join(str.ffListJoin);
    return '${str.ffFitnessLastTime}: $parts';
  }

  String _targetLine() {
    final plan = widget.plan;
    return '${str.digits(plan.sets.toString())} '
        '${str.ffFitnessSetsLabel} × '
        '${str.digits(repRangeLabel(plan.minReps, plan.maxReps))}${str.ffListJoin}'
        '${str.ffFitnessRestShort} '
        '${str.digits(plan.restSeconds.toString())} '
        '${str.ffFitnessSecondsShort}';
  }

  @override
  Widget build(BuildContext context) {
    final str = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    final plan = widget.plan;
    final exercise = plan.exercise;
    return GardenGlassSection(
      elevation: GardenGlassElevation.raised,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(exercise.nameFa, style: tokens.subtitleStyle()),
          const SizedBox(height: GardenSpace.s4),
          Text(
            _lastTimeLine(),
            style: textTheme.bodySmall?.copyWith(
              color: tokens.mutedText,
              height: 1.7,
            ),
          ),
          const SizedBox(height: GardenSpace.s4),
          Text(
            _targetLine(),
            style: textTheme.bodyMedium?.copyWith(height: 1.8),
          ),
          for (final entry in _logged.asMap().entries) ...[
            const SizedBox(height: GardenSpace.s4),
            _loggedRow(context, entry.key + 1, entry.value),
          ],
          SizedBox(height: tokens.spacingSm),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _weightController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: str.ffFitnessWeightLabel,
                  ),
                ),
              ),
              SizedBox(width: tokens.spacingSm),
              Expanded(
                child: TextField(
                  controller: _repsController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: str.ffFitnessRepsLabel,
                  ),
                ),
              ),
            ],
          ),
          Semantics(
            label: str.ffFitnessWarmupSet,
            checked: _isWarmup,
            child: InkWell(
              onTap: () => setState(() => _isWarmup = !_isWarmup),
              borderRadius: BorderRadius.circular(GardenRadius.small),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    ExcludeSemantics(
                      child: Checkbox(
                        value: _isWarmup,
                        onChanged: (value) =>
                            setState(() => _isWarmup = value ?? false),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        str.ffFitnessWarmupSet,
                        style: textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: GardenSpace.s8),
          DropdownButtonFormField<int?>(
            initialValue: _rpe,
            isExpanded: true,
            decoration: InputDecoration(labelText: str.ffFitnessRpeLabel),
            items: [
              const DropdownMenuItem<int?>(value: null, child: Text('—')),
              for (var i = 1; i <= 10; i++)
                DropdownMenuItem<int?>(
                  value: i,
                  child: Text(str.digits(i.toString())),
                ),
            ],
            onChanged: (value) => setState(() => _rpe = value),
          ),
          SizedBox(height: tokens.spacingSm),
          ListenableBuilder(
            listenable: Listenable.merge([_weightController, _repsController]),
            builder: (context, _) => GardenButton(
              label: str.ffFitnessLogSet,
              icon: GardenIcons.check,
              kind: GardenButtonKind.secondary,
              loading: _logging,
              expand: true,
              onPressed: _canLog && !_logging ? _logSet : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _loggedRow(BuildContext context, int number, _LoggedSet set) {
    final textTheme = Theme.of(context).textTheme;
    final valueText =
        '${_formatKg(set.weightKg)} × ${str.digits(set.reps.toString())}';
    final label = set.isWarmup
        ? '${str.ffFitnessWarmupSet}: $valueText'
        : '${str.ffFitnessSetsLabel} ${str.digits(number.toString())}: '
              '$valueText'
              '${set.rpe != null ? ' — RPE ${str.digits(set.rpe.toString())}' : ''}';
    return Row(
      children: [
        Expanded(child: Text(label, style: textTheme.bodyMedium)),
        if (set.isPr) GardenPillTag(label: str.ffFitnessNewPr),
      ],
    );
  }
}
