import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/navigation/nav_model.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../garden_growth/clay_art.dart';
import '../garden_growth/garden_plant_art.dart';
import '../habits/habits_controller.dart';
import 'quit_controller.dart';
import 'quit_repository.dart';
import 'replacement_picker_sheet.dart';

/// Urge-surfing page, v6: mesh hero with the giant remaining
/// seconds, a 60-second breathing exercise (4s in, 4s hold, 4s
/// out — general, not medical) in a BigCard with clay lotus, a
/// "do this instead" button linked to the replacement habit or
/// learning path, and a BlackPill "the urge passed" win button.
class UrgePage extends ConsumerStatefulWidget {
  const UrgePage({required this.quit, super.key});

  final QuitHabit quit;

  @override
  ConsumerState<UrgePage> createState() => _UrgePageState();
}

class _UrgePageState extends ConsumerState<UrgePage> {
  AppStrings get strings => ref.read(appStringsProvider);
  static const int _totalSeconds = 60;
  static const int _phaseSeconds = 4;

  Timer? _timer;
  int _remaining = _totalSeconds;
  late QuitHabit _quit;

  @override
  void initState() {
    super.initState();
    _quit = widget.quit;
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      setState(() {
        if (_remaining > 0) _remaining--;
      });
      if (_remaining <= 0) _timer?.cancel();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String get _phase {
    final elapsed = _totalSeconds - _remaining;
    final inCycle = elapsed % (_phaseSeconds * 3);
    if (inCycle < _phaseSeconds) return strings.quitUrgeBreatheIn;
    if (inCycle < _phaseSeconds * 2) return strings.quitUrgeHold;
    return strings.quitUrgeBreatheOut;
  }

  Future<void> _recordWin() async {
    await ref
        .read(quitControllerProvider.notifier)
        .recordUrge(quitId: widget.quit.id);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings.quitUrgeRecorded)));
    Navigator.of(context).pop(true);
  }

  Future<void> _refreshQuit() async {
    final fresh = await ref
        .read(quitRepositoryProvider)
        .getQuit(widget.quit.id);
    if (fresh != null && mounted) setState(() => _quit = fresh);
  }

  void _openReplacement() {
    final quit = _quit;
    if (quit.replacementPathId != null) {
      Navigator.of(context).pop(false);
      goToPage(ref, NavPage.learning);
    } else if (quit.replacementHabitId != null) {
      Navigator.of(context).pop(false);
      goToPage(ref, NavPage.habits);
    }
  }

  Future<void> _doInstead(String habitId) async {
    await ref.read(quitControllerProvider.notifier).checkInReplacement(habitId);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings.quitReplacementCheckedIn)));
  }

  Future<void> _pickReplacement() async {
    final choice = await showReplacementPicker(
      context,
      currentHabitId: _quit.replacementHabitId,
    );
    if (choice == null || !mounted) return;
    await ref
        .read(quitControllerProvider.notifier)
        .setReplacement(quitId: _quit.id, choice: choice);
    await _refreshQuit();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(strings.quitReplacementLinked)));
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    final v6 = context.gardenV6;
    final quit = _quit;
    final hasPath = quit.replacementPathId != null;
    final linkedHabitId = quit.replacementHabitId;
    final done = _remaining <= 0;
    final habitsAsync = ref.watch(habitsControllerProvider);

    return Scaffold(
      backgroundColor: tokens.background,
      appBar: AppBar(
        backgroundColor: tokens.background,
        foregroundColor: v6.onCard,
        elevation: 0,
        title: Text(
          strings.quitUrgePageTitle,
          style: tokens
              .titleStyle(color: v6.onCard)
              .copyWith(fontWeight: FontWeight.w700, fontSize: 19),
        ),
      ),
      body: Directionality(
        textDirection: TextDirection.rtl,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            GardenSpace.page,
            GardenSpace.s16,
            GardenSpace.page,
            GardenSpace.s48,
          ),
          children: [
            MeshHero(
              eyebrow: done ? strings.sixtySecondsPassed : _phase,
              value: toPersianDigits(_remaining.toString()),
              label: strings.secondsLeftBreathe,
              semanticLabel:
                  '${done ? strings.sixtySecondsPassed : _phase}, '
                  '${strings.number(_remaining)} ${strings.secondsLeftSuffix}',
              child: Column(
                children: [
                  GradientProgressBar(
                    value: (_totalSeconds - _remaining) / _totalSeconds,
                    semanticLabel: strings.breathingExerciseProgress,
                  ),
                  const SizedBox(height: GardenSpace.s16),
                  const ClayArt(
                    asset: GardenClay.lotus,
                    fallbackIcon: GardenIcons.spaOutlined,
                    size: 64,
                  ),
                ],
              ),
            ),
            const SizedBox(height: GardenSpace.cardGap),
            BigCard(
              child: Column(
                children: [
                  const GardenPlantArt(stage: PlantStage.sapling, size: 132),
                  const SizedBox(height: GardenSpace.s12),
                  Text(
                    strings.quitUrgeBreathNote,
                    textAlign: TextAlign.center,
                    style: v6.quietLabelStyle(tokens),
                  ),
                ],
              ),
            ),
            const SizedBox(height: GardenSpace.sectionGap),
            if (hasPath)
              GardenButton(
                label: strings.quitUrgeDoInstead,
                icon: GardenIcons.swapHorizOutlined,
                kind: GardenButtonKind.secondary,
                expand: true,
                onPressed: _openReplacement,
              )
            else if (linkedHabitId != null)
              habitsAsync.when(
                loading: () => const SizedBox.shrink(),
                error: (_, __) => const SizedBox.shrink(),
                data: (habits) {
                  final found = habits
                      .where((p) => p.habit.id == linkedHabitId)
                      .toList();
                  if (found.isEmpty) {
                    return GardenButton(
                      label: strings.quitReplacementPick,
                      icon: GardenIcons.add,
                      kind: GardenButtonKind.secondary,
                      expand: true,
                      onPressed: _pickReplacement,
                    );
                  }
                  final progress = found.first;
                  return GardenButton(
                    label: progress.todayDone
                        ? strings.quitReplacementDoneToday
                        : '${strings.doInsteadPrefix} ${progress.habit.title} '
                          '${strings.doInsteadSuffix}',
                    icon: GardenIcons.swapHorizOutlined,
                    kind: GardenButtonKind.secondary,
                    expand: true,
                    onPressed: progress.todayDone
                        ? null
                        : () => _doInstead(progress.habit.id),
                  );
                },
              )
            else
              GardenButton(
                label: strings.quitReplacementPick,
                icon: GardenIcons.add,
                kind: GardenButtonKind.secondary,
                expand: true,
                onPressed: _pickReplacement,
              ),
            const SizedBox(height: GardenSpace.s8),
            BlackPillButton(
              label: strings.quitUrgePassed,
              icon: GardenIcons.checkCircleOutlined,
              onPressed: _recordWin,
            ),
            const SizedBox(height: GardenSpace.s8),
            GardenButton(
              label: strings.quitUrgeStillHere,
              kind: GardenButtonKind.ghost,
              expand: true,
              onPressed: () => Navigator.of(context).pop(false),
            ),
          ],
        ),
      ),
    );
  }
}
