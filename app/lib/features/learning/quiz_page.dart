import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/learning/quiz_logic.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_learning_coach.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import 'learning_controller.dart';

/// Multiple-choice quiz for one learning path.
/// Choices are built from the user's own questions; the score is
/// computed from real answers and stored as an attempt.
/// Living Garden presentation; logic unchanged.
class QuizPage extends ConsumerStatefulWidget {
  const QuizPage({super.key, required this.pathId, required this.pathTitle});

  final String pathId;
  final String pathTitle;

  @override
  ConsumerState<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends ConsumerState<QuizPage> {
  List<BuiltQuizItem>? _items;
  int _index = 0;
  final List<int?> _selected = [];
  bool _finished = false;
  int _score = 0;
  int _total = 0;
  bool _saved = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final repo = ref.read(learningRepositoryProvider);
    final questions = await repo.listQuestions(widget.pathId);
    final built = buildQuiz(
      questions
          .map((q) => QuizQuestionInput(question: q.question, answer: q.answer))
          .toList(),
    );
    if (!mounted) return;
    setState(() {
      _items = built;
      _selected.addAll(List<int?>.filled(built?.length ?? 0, null));
      if (built == null) {
        _error = ref.read(appStringsProvider).lcQuizNeedsQuestions;
      }
    });
  }

  Future<void> _finish() async {
    final items = _items;
    if (items == null || _saved) return;
    final (score, total) = scoreQuiz(items, _selected);
    await ref
        .read(learningRepositoryProvider)
        .recordAttempt(pathId: widget.pathId, score: score, total: total);
    await ref.read(learningControllerProvider.notifier).refresh();
    if (!mounted) return;
    setState(() {
      _finished = true;
      _score = score;
      _total = total;
      _saved = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    final items = _items;
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(widget.pathTitle),
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: tokens.onBackground,
      ),
      body: GardenPageBackground(
        child: _error != null
            ? GardenEmptyState(
                title: s.lcQuizNotReady,
                message: _error!,
                actionLabel: s.lcBack,
                onAction: () => Navigator.of(context).pop(),
              )
            : items == null
            ? ListView(
                padding: tokens.pagePadding,
                children: const [GardenSkeleton(rows: 3)],
              )
            : _finished
            ? _ResultView(
                score: _score,
                total: _total,
                onBack: () => Navigator.of(context).pop(),
              )
            : ListView(
                padding: tokens.pagePadding,
                children: [
                  GardenGlassSection(
                    elevation: GardenGlassElevation.raised,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GardenPillTag(
                          label: s.lcBranchQuiz,
                          icon: GardenIcons.quizOutlined,
                        ),
                        SizedBox(height: tokens.spacingMd),
                        Text(
                          s.lcQuestionOf(
                            gardenFaNum(_index + 1, s),
                            gardenFaNum(items.length, s),
                          ),
                          style: textTheme.titleMedium?.copyWith(
                            color: tokens.mutedText,
                            height: 1.6,
                          ),
                        ),
                        SizedBox(height: tokens.spacingSm),
                        GardenProgressLine(
                          fraction: (_index + 1) / items.length,
                          semanticLabel: s.lcQuestionOf(
                            gardenFaNum(_index + 1, s),
                            gardenFaNum(items.length, s),
                          ),
                        ),
                        SizedBox(height: tokens.spacingLg),
                        Text(
                          items[_index].question,
                          style: tokens.titleStyle().copyWith(height: 1.7),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: tokens.cardGap),
                  for (var i = 0; i < items[_index].choices.length; i++) ...[
                    _ChoiceCard(
                      label: items[_index].choices[i],
                      selected: _selected[_index] == i,
                      onTap: () => setState(() => _selected[_index] = i),
                    ),
                    SizedBox(height: tokens.cardGap),
                  ],
                  GardenPrimaryAction(
                    icon: GardenIcons.arrowBackRounded,
                    label: _index < items.length - 1
                        ? s.lcQuizNext
                        : s.lcQuizFinish,
                    onPressed: _selected[_index] == null
                        ? null
                        : () {
                            if (_index < items.length - 1) {
                              setState(() => _index++);
                            } else {
                              _finish();
                            }
                          },
                  ),
                ],
              ),
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.garden;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GardenGlassSection(
        onTap: onTap,
        padding: const EdgeInsets.symmetric(
          horizontal: GardenSpace.s16,
          vertical: GardenSpace.s12,
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Row(
            children: [
              GardenRowLeading(
                icon: selected
                    ? GardenIcons.checkCircleRounded
                    : GardenIcons.radioButtonUnchecked,
                color: selected ? tokens.successText : tokens.mutedText,
              ),
              const SizedBox(width: GardenSpace.s16),
              Expanded(
                child: Text(
                  label,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w400,
                    height: 1.7,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ResultView extends ConsumerWidget {
  const _ResultView({
    required this.score,
    required this.total,
    required this.onBack,
  });

  final int score;
  final int total;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    return ListView(
      padding: tokens.pagePadding,
      children: [
        GardenGlassSection(
          elevation: GardenGlassElevation.raised,
          child: Column(
            children: [
              Text(
                s.lcQuizResult,
                style: tokens.titleStyle(),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: tokens.spacingLg),
              if (total > 0)
                GardenProgressRing(
                  completed: score,
                  total: total,
                  label: s.lcQuizScore,
                  size: GardenSpace.s40 * 3,
                ),
              SizedBox(height: tokens.spacingLg),
              Text(
                s.lcScoreOf(
                  s.lcQuizScore,
                  gardenFaNum(score, s),
                  gardenFaNum(total, s),
                ),
                style: tokens.statStyle().copyWith(
                  fontSize: GardenType.title,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: tokens.spacingSm),
              Text(
                score == total && total > 0
                    ? s.lcAllLeavesGreen
                    : s.lcQuizWatering,
                style: textTheme.bodyMedium?.copyWith(
                  color: tokens.mutedText,
                  height: 1.8,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.cardGap),
        GardenPrimaryAction(label: s.lcBackToBranch, onPressed: onBack),
      ],
    );
  }
}
