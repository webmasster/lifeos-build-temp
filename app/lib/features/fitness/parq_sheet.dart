import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_fitness_focus.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import 'fitness_controller.dart';

/// PAR-Q screening sheet (§0, mandatory before the first program):
/// 6 yes/no questions. The start button is enabled only when every
/// answer is "no", or when a "yes" answer is paired with a confirmed
/// doctor consultation. All-no stores consulted=true (see controller).
/// Living Garden presentation; logic unchanged.
class ParqSheet extends ConsumerStatefulWidget {
  const ParqSheet({super.key});

  @override
  ConsumerState<ParqSheet> createState() => _ParqSheetState();
}

class _ParqSheetState extends ConsumerState<ParqSheet> {
  AppStrings get str => ref.read(appStringsProvider);

  final List<bool> _answers = List<bool>.filled(6, false);
  bool _consulted = false;

  List<String> get _questions => [
    str.ffFitnessParqQ1,
    str.ffFitnessParqQ2,
    str.ffFitnessParqQ3,
    str.ffFitnessParqQ4,
    str.ffFitnessParqQ5,
    str.ffFitnessParqQ6,
  ];

  bool get _anyYes => _answers.any((answer) => answer);
  bool get _canStart => !_anyYes || _consulted;

  Future<void> _start() async {
    await ref
        .read(fitnessControllerProvider.notifier)
        .setParq(done: true, consulted: _anyYes ? _consulted : true);
    if (mounted) Navigator.of(context).pop();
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
              label: str.ffBeforeStart,
              icon: GardenIcons.healthAndSafetyOutlined,
            ),
            SizedBox(height: tokens.spacingSm),
            Text(str.ffFitnessParqTitle, style: tokens.titleStyle()),
            SizedBox(height: tokens.spacingSm),
            Text(
              str.ffFitnessParqSubtitle,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
            SizedBox(height: tokens.spacingLg),
            for (var i = 0; i < _questions.length; i++) ...[
              Text(
                '${str.ffNum(i + 1)}. ${_questions[i]}',
                style: theme.textTheme.bodyMedium?.copyWith(height: 1.8),
              ),
              SizedBox(height: tokens.spacingSm),
              SegmentedPillToggle<bool>(
                values: const [true, false],
                labels: [str.ffYes, str.ffNo],
                selected: _answers[i],
                onChanged: (value) {
                  setState(() => _answers[i] = value);
                },
              ),
              SizedBox(height: tokens.spacingLg),
            ],
            if (_anyYes) ...[
              GardenGlassSection(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GardenIcon(
                      GardenIcons.warningAmberOutlined,
                      color: tokens.warningText,
                    ),
                    SizedBox(width: tokens.spacingSm),
                    Expanded(
                      child: Text(
                        str.ffFitnessParqYesWarning,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          height: 1.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              CheckboxListTile(
                value: _consulted,
                title: Text(str.ffFitnessParqConsultedLabel),
                onChanged: (value) {
                  setState(() => _consulted = value ?? false);
                },
                controlAffinity: ListTileControlAffinity.leading,
                contentPadding: EdgeInsets.zero,
              ),
            ] else
              GardenGlassSection(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GardenIcon(
                      GardenIcons.checkCircleOutlined,
                      color: tokens.successText,
                    ),
                    SizedBox(width: tokens.spacingSm),
                    Expanded(
                      child: Text(
                        str.ffFitnessParqAllNo,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: tokens.successText,
                          height: 1.8,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            SizedBox(height: tokens.spacingLg),
            GardenPrimaryAction(
              label: str.ffFitnessParqStart,
              onPressed: _canStart ? _start : null,
            ),
            SizedBox(height: tokens.spacingLg),
          ],
        ),
      ),
    );
  }
}
