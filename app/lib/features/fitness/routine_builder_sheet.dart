import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/fitness/fitness_logic.dart';
import '../../core/fitness/seed_exercises.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_exercises_a.dart';
import '../../core/l10n/strings_fitness_focus.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import 'fitness_controller.dart';
import 'fitness_repository.dart';

/// One exercise picked in the builder, with its set/rep/rest plan.
class _PickedItem {
  _PickedItem({required this.exercise, required this.restSeconds});

  final Exercise exercise;
  int sets = 3;
  int minReps = 8;
  int maxReps = 12;
  int restSeconds;

  SeedRoutineItem toSeedItem() =>
      SeedRoutineItem(exercise.id, sets, minReps, maxReps, restSeconds);
}

/// Bottom sheet for building a new user routine: name, level,
/// days/week, session A/B, exercise picker, per-item set/rep/rest.
class RoutineBuilderSheet extends ConsumerStatefulWidget {
  const RoutineBuilderSheet({super.key});

  @override
  ConsumerState<RoutineBuilderSheet> createState() =>
      _RoutineBuilderSheetState();
}

class _RoutineBuilderSheetState extends ConsumerState<RoutineBuilderSheet> {
  AppStrings get str => ref.read(appStringsProvider);

  final _nameController = TextEditingController();
  final _searchController = TextEditingController();
  String _level = fitnessLevels.first;
  int _daysPerWeek = 3;
  String _session = FfStored.sessionA;
  String _query = '';
  final Map<String, List<_PickedItem>> _picked = {
    FfStored.sessionA: [],
    FfStored.sessionB: [],
  };
  bool _saving = false;
  String? _nameError;

  @override
  void dispose() {
    _nameController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  int get _totalPicked =>
      _picked.values.fold(0, (sum, list) => sum + list.length);

  Future<void> _save() async {
    final name = _nameController.text.trim();
    setState(() => _nameError = name.isEmpty ? str.ffNameEmptyError : null);
    if (name.isEmpty || _totalPicked == 0) return;
    final sessions = <String, List<SeedRoutineItem>>{};
    for (final entry in _picked.entries) {
      if (entry.value.isEmpty) continue;
      sessions[entry.key] = entry.value
          .map((item) => item.toSeedItem())
          .toList();
    }
    setState(() => _saving = true);
    try {
      await ref
          .read(fitnessControllerProvider.notifier)
          .createRoutine(
            name: name,
            level: _level,
            daysPerWeek: _daysPerWeek,
            sessions: sessions,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(str.ffFitnessRoutineSaved)));
      Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Widget _stepper({
    required String label,
    required int value,
    required int min,
    required int max,
    required void Function(int value) onChanged,
  }) {
    final tokens = context.garden;
    return Row(
      children: [
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodySmall),
        ),
        IconButton(
          icon: const GardenIcon(GardenIcons.removeCircleOutline),
          tooltip: str.ffLess,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: value > min
              ? () => setState(() => onChanged(value - 1))
              : null,
        ),
        SizedBox(
          width: GardenSpace.s48,
          child: Semantics(
            label: '$label: ${str.ffNum(value)}',
            child: ExcludeSemantics(
              child: Text(
                str.ffNum(value),
                textAlign: TextAlign.center,
                style: tokens.subtitleStyle(),
              ),
            ),
          ),
        ),
        IconButton(
          icon: const GardenIcon(GardenIcons.addCircleOutline),
          tooltip: str.ffMore,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          onPressed: value < max
              ? () => setState(() => onChanged(value + 1))
              : null,
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final str = ref.watch(appStringsProvider);
    final theme = Theme.of(context);
    final tokens = context.garden;
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (context, scrollController) => Padding(
        padding: EdgeInsets.only(
          left: tokens.pageMargin,
          right: tokens.pageMargin,
          top: tokens.spacingLg,
          bottom: MediaQuery.of(context).viewInsets.bottom + tokens.spacingLg,
        ),
        child: ListView(
          controller: scrollController,
          children: [
            GardenPillTag(
              label: str.ffNewRoutineTag,
              icon: GardenIcons.calendarViewWeekOutlined,
            ),
            SizedBox(height: tokens.spacingSm),
            Text(str.ffFitnessNewRoutine, style: tokens.titleStyle()),
            SizedBox(height: tokens.spacingLg),
            VoiceOrTypeField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: str.ffFitnessRoutineNameLabel,
                hintText: str.ffFitnessRoutineNameHint,
                errorText: _nameError,
              ),
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            SizedBox(height: tokens.spacingLg),
            DropdownButtonFormField<String>(
              initialValue: _level,
              decoration: InputDecoration(labelText: str.ffFitnessLevelLabel),
              items: [
                for (final level in fitnessLevels)
                  DropdownMenuItem(
                    // Stored value stays canonical Persian; only
                    // the displayed label is localized.
                    value: level,
                    child: Text(localizedLevel(str.language, level)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _level = value);
              },
            ),
            SizedBox(height: tokens.spacingSm),
            _stepper(
              label: str.ffDaysPerWeekLabel,
              value: _daysPerWeek,
              min: 1,
              max: 7,
              onChanged: (value) => _daysPerWeek = value,
            ),
            SizedBox(height: tokens.spacingSm),
            SegmentedPillToggle<String>(
              values: const [FfStored.sessionA, FfStored.sessionB],
              labels: [str.ffFitnessSessionA, str.ffFitnessSessionB],
              selected: _session,
              onChanged: (value) {
                setState(() => _session = value);
              },
            ),
            SizedBox(height: tokens.spacingLg),
            Text(
              '${str.ffFitnessSessionA} / ${str.ffFitnessSessionB} — '
              '${str.ffSelectedExercises(str.ffNum(_totalPicked))}',
              style: theme.textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.7,
              ),
            ),
            SizedBox(height: tokens.spacingSm),
            for (final sessionTitle in [FfStored.sessionA, FfStored.sessionB])
              for (final item in _picked[sessionTitle]!)
                Padding(
                  padding: EdgeInsets.only(bottom: tokens.cardGap),
                  child: GardenGlassSection(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                '${str.ffStoredLabel(sessionTitle)} • ${item.exercise.nameFa}',
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            IconButton(
                              icon: const GardenIcon(
                                GardenIcons.deleteOutlined,
                              ),
                              tooltip: str.ffDelete,
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              onPressed: () {
                                // Draft-only removal (nothing saved
                                // yet): Undo puts the exact item,
                                // with its set/rep plan, back at
                                // the same position.
                                final list = _picked[sessionTitle]!;
                                final index = list.indexOf(item);
                                setState(() => list.remove(item));
                                showGardenUndoSnackBar(
                                  context,
                                  message: str.ffExerciseRemoved(
                                    item.exercise.nameFa,
                                  ),
                                  onUndo: () async {
                                    if (!mounted) return;
                                    setState(() {
                                      final at = index.clamp(0, list.length);
                                      list.insert(at, item);
                                    });
                                  },
                                );
                              },
                            ),
                          ],
                        ),
                        _stepper(
                          label: str.ffFitnessSetsLabel,
                          value: item.sets,
                          min: 1,
                          max: 6,
                          onChanged: (value) => item.sets = value,
                        ),
                        Row(
                          children: [
                            Expanded(
                              child: _stepper(
                                label: str.ffMinRepsLabel,
                                value: item.minReps,
                                min: 1,
                                max: 30,
                                onChanged: (value) {
                                  item.minReps = value;
                                  if (item.maxReps < value) {
                                    item.maxReps = value;
                                  }
                                },
                              ),
                            ),
                            Expanded(
                              child: _stepper(
                                label: str.ffMaxRepsLabel,
                                value: item.maxReps,
                                min: 1,
                                max: 30,
                                onChanged: (value) {
                                  item.maxReps = value;
                                  if (item.minReps > value) {
                                    item.minReps = value;
                                  }
                                },
                              ),
                            ),
                          ],
                        ),
                        _stepper(
                          label:
                              '${str.ffFitnessRestShort} (${str.ffFitnessSecondsShort})',
                          value: item.restSeconds,
                          min: 15,
                          max: 300,
                          onChanged: (value) => item.restSeconds = value,
                        ),
                      ],
                    ),
                  ),
                ),
            if (_totalPicked == 0)
              Padding(
                padding: EdgeInsets.symmetric(vertical: tokens.spacingLg),
                child: Text(
                  str.ffFitnessNoRoutineItems,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: tokens.mutedText,
                    height: 1.8,
                  ),
                ),
              ),
            SizedBox(height: tokens.sectionGap),
            GardenSectionHeader(
              title: str.ffFitnessAddExercise,
              icon: GardenIcons.fitnessCenterOutlined,
            ),
            SizedBox(height: tokens.sectionHeaderGap),
            VoiceOrTypeField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: str.ffFitnessSearchHint,
                prefixIcon: GardenIcon(GardenIcons.searchOutlined),
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
            SizedBox(height: tokens.spacingSm),
            FutureBuilder<List<Exercise>>(
              future: _query.trim().isEmpty
                  ? ref.read(fitnessControllerProvider.notifier).listExercises()
                  : ref
                        .read(fitnessControllerProvider.notifier)
                        .searchExercises(_query),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const GardenSkeleton(rows: 2, hero: false);
                }
                if (snapshot.hasError) {
                  return Text(str.ffLoadError);
                }
                final exercises = snapshot.data ?? const <Exercise>[];
                if (exercises.isEmpty) {
                  return Padding(
                    padding: EdgeInsets.symmetric(vertical: GardenSpace.s16),
                    child: Text(str.ffFitnessNoExercises),
                  );
                }
                return Column(
                  children: [
                    for (final exercise in exercises)
                      Padding(
                        padding: EdgeInsets.only(bottom: tokens.cardGap),
                        child: GardenGlassSection(
                          padding: EdgeInsets.zero,
                          child: ListTile(
                            minTileHeight: 56,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: GardenSpace.s16,
                              vertical: GardenSpace.s8,
                            ),
                            title: Text(exercise.nameFa),
                            subtitle: Text(
                              '${str.ffStoredLabel(exercise.muscle)} • '
                              '${str.ffStoredLabel(exercise.equipment)} • '
                              '${str.ffStoredLabel(exercise.level)}',
                            ),
                            trailing: IconButton(
                              icon: const GardenIcon(
                                GardenIcons.addCircleOutlined,
                              ),
                              tooltip: str.ffFitnessAddExercise,
                              constraints: const BoxConstraints(
                                minWidth: 48,
                                minHeight: 48,
                              ),
                              onPressed: () {
                                setState(() {
                                  _picked[_session]!.add(
                                    _PickedItem(
                                      exercise: exercise,
                                      restSeconds: exercise.defaultRest,
                                    ),
                                  );
                                });
                              },
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: GardenSpace.s24),
            GardenButton(
              label: _saving ? str.ffSaving : str.ffSave,
              icon: GardenIcons.checkRounded,
              loading: _saving,
              expand: true,
              onPressed: (_saving || _totalPicked == 0) ? null : _save,
            ),
            SizedBox(height: tokens.spacingLg),
          ],
        ),
      ),
    );
  }
}
