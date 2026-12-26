import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/fa_strings.dart';
import '../../core/theme/garden_tokens.dart';
import '../coach/garden_presentation.dart';
import 'learning_controller.dart';
import 'learning_repository.dart';
import 'path_editor_sheet.dart';
import 'quiz_page.dart';

/// Detail page for one learning path (Phase 4): steps with
/// completion checkboxes, user-written quiz questions, study logging
/// and the quiz itself. All data comes from the local database.
class PathDetailPage extends ConsumerStatefulWidget {
  const PathDetailPage({super.key, required this.pathId});

  final String pathId;

  @override
  ConsumerState<PathDetailPage> createState() => _PathDetailPageState();
}

class _PathDetailPageState extends ConsumerState<PathDetailPage> {
  int _refresh = 0;

  LearningRepository get _repo => ref.read(learningRepositoryProvider);

  void _reload() => setState(() => _refresh++);

  /// Immediate delete + SnackBar Undo for a step/question: the
  /// exact row comes back and the page re-reads the database.
  Future<void> _deleteWithUndo({
    required String message,
    required Future<void> Function() onDelete,
    required Future<void> Function() onUndo,
  }) async {
    await onDelete();
    _reload();
    if (!mounted) return;
    showGardenUndoSnackBar(
      context,
      message: message,
      onUndo: () async {
        await onUndo();
        _reload();
      },
    );
  }

  /// Deletes the whole path (steps/questions cascade) and leaves
  /// the page; Undo restores the path with its children.
  Future<void> _deletePath() async {
    final messenger = ScaffoldMessenger.of(context);
    final controller = ref.read(learningControllerProvider.notifier);
    await controller.deletePath(widget.pathId);
    if (!mounted) return;
    Navigator.of(context).pop();
    showGardenUndoSnackBarOnMessenger(
      messenger,
      message: Fa.pathDeletedMessage,
      onUndo: () => controller.restorePath(widget.pathId),
    );
  }

  Future<void> _addStepDialog() async {
    final titleController = TextEditingController();
    final notesController = TextEditingController();
    final saved = await showGardenChromeDialog<bool>(
      context,
      title: Fa.addStep,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: titleController,
            decoration: const InputDecoration(
              labelText: Fa.stepTitleLabel,
              hintText: Fa.stepTitleHint,
            ),
            autofocus: true,
          ),
          const SizedBox(height: GardenSpace.s12),
          TextField(
            controller: notesController,
            decoration: const InputDecoration(labelText: Fa.stepNotesLabel),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        GardenButton(
          label: Fa.cancel,
          kind: GardenButtonKind.ghost,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        Builder(
          builder: (dialogContext) => GardenButton(
            label: Fa.save,
            onPressed: () async {
              final error = validateStepTitle(titleController.text);
              if (error != null) {
                ScaffoldMessenger.of(
                  dialogContext,
                ).showSnackBar(SnackBar(content: Text(error)));
                return;
              }
              await _repo.addStep(
                pathId: widget.pathId,
                title: titleController.text,
                notes: notesController.text,
              );
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop(true);
              }
            },
          ),
        ),
      ],
    );
    if (saved == true) _reload();
  }

  Future<void> _addQuestionDialog() async {
    final questionController = TextEditingController();
    final answerController = TextEditingController();
    final saved = await showGardenChromeDialog<bool>(
      context,
      title: Fa.addQuestion,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TextField(
            controller: questionController,
            decoration: const InputDecoration(labelText: Fa.questionLabel),
            autofocus: true,
          ),
          const SizedBox(height: GardenSpace.s12),
          TextField(
            controller: answerController,
            decoration: const InputDecoration(labelText: Fa.answerLabel),
          ),
        ],
      ),
      actions: [
        GardenButton(
          label: Fa.cancel,
          kind: GardenButtonKind.ghost,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        Builder(
          builder: (dialogContext) => GardenButton(
            label: Fa.save,
            onPressed: () async {
              final error = validateQuizQuestion(
                questionController.text,
                answerController.text,
              );
              if (error != null) {
                ScaffoldMessenger.of(
                  dialogContext,
                ).showSnackBar(SnackBar(content: Text(error)));
                return;
              }
              await _repo.addQuestion(
                pathId: widget.pathId,
                question: questionController.text,
                answer: answerController.text,
              );
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop(true);
              }
            },
          ),
        ),
      ],
    );
    if (saved == true) _reload();
  }

  Future<void> _logStudyDialog() async {
    final minutesController = TextEditingController();
    final saved = await showGardenChromeDialog<bool>(
      context,
      title: Fa.logStudy,
      child: TextField(
        controller: minutesController,
        decoration: const InputDecoration(
          labelText: Fa.studyMinutesLabel,
          hintText: Fa.studyMinutesHint,
        ),
        keyboardType: TextInputType.number,
        autofocus: true,
      ),
      actions: [
        GardenButton(
          label: Fa.cancel,
          kind: GardenButtonKind.ghost,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        Builder(
          builder: (dialogContext) => GardenButton(
            label: Fa.save,
            onPressed: () async {
              final minutes = int.tryParse(minutesController.text.trim());
              if (minutes == null || minutes <= 0) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  const SnackBar(content: Text('دقیقه معتبر وارد کن.')),
                );
                return;
              }
              await _repo.logStudy(pathId: widget.pathId, minutes: minutes);
              if (dialogContext.mounted) {
                Navigator.of(dialogContext).pop(true);
              }
            },
          ),
        ),
      ],
    );
    if (saved == true) {
      _reload();
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text(Fa.studyLoggedMessage)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_PathData>(
      key: ValueKey(_refresh),
      future: _load(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final tokens = context.garden;
        return Scaffold(
          backgroundColor: Colors.transparent,
          appBar: AppBar(
            title: Text(data?.path.title ?? '...'),
            backgroundColor: Colors.transparent,
            elevation: 0,
            foregroundColor: tokens.onBackground,
            actions: [
              if (data != null)
                GardenIconButton(
                  icon: GardenIcons.editOutlined,
                  semanticLabel: Fa.editPath,
                  filled: true,
                  onPressed: () async {
                    await showGardenChromeSheet<void>(
                      context,
                      builder: (_) => PathEditorSheet(path: data.path),
                    );
                    _reload();
                  },
                ),
              if (data != null)
                GardenIconButton(
                  icon: GardenIcons.deleteOutlined,
                  semanticLabel: Fa.delete,
                  filled: true,
                  onPressed: _deletePath,
                ),
            ],
          ),
          body: GardenPageBackground(
            child: snapshot.connectionState == ConnectionState.waiting
                ? ListView(
                    padding: tokens.pagePadding,
                    children: const [GardenSkeleton(rows: 2)],
                  )
                : snapshot.hasError || data == null
                ? GardenEmptyState(
                    title: 'خواندن اطلاعات نشد',
                    message: Fa.loadError,
                    actionLabel: 'تلاش دوباره',
                    onAction: _reload,
                  )
                : _DetailBody(
                    data: data,
                    onToggleStep: (step, done) async {
                      await _repo.setStepCompleted(step.id, done);
                      _reload();
                    },
                    onDeleteStep: (step) => _deleteWithUndo(
                      message: Fa.stepDeletedMessage,
                      onDelete: () => _repo.deleteStep(step.id),
                      onUndo: () => _repo.restoreStep(step.id),
                    ),
                    onDeleteQuestion: (q) => _deleteWithUndo(
                      message: Fa.questionDeletedMessage,
                      onDelete: () => _repo.deleteQuestion(q.id),
                      onUndo: () => _repo.restoreQuestion(q.id),
                    ),
                    onAddStep: _addStepDialog,
                    onAddQuestion: _addQuestionDialog,
                    onLogStudy: _logStudyDialog,
                    onStartQuiz: () async {
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => QuizPage(
                            pathId: widget.pathId,
                            pathTitle: data.path.title,
                          ),
                        ),
                      );
                      _reload();
                    },
                  ),
          ),
        );
      },
    );
  }

  Future<_PathData> _load() async {
    final path = await _repo.getPath(widget.pathId);
    if (path == null) throw StateError('مسیر پیدا نشد.');
    final steps = await _repo.listSteps(widget.pathId);
    final questions = await _repo.listQuestions(widget.pathId);
    final card = await _repo.reportCard(widget.pathId);
    return (path: path, steps: steps, questions: questions, card: card);
  }
}

typedef _PathData = ({
  LearningPath path,
  List<PathStep> steps,
  List<QuizQuestionItem> questions,
  PathReportCard card,
});

class _DetailBody extends StatelessWidget {
  const _DetailBody({
    required this.data,
    required this.onToggleStep,
    required this.onDeleteStep,
    required this.onDeleteQuestion,
    required this.onAddStep,
    required this.onAddQuestion,
    required this.onLogStudy,
    required this.onStartQuiz,
  });

  final _PathData data;
  final void Function(PathStep, bool) onToggleStep;
  final void Function(PathStep) onDeleteStep;
  final void Function(QuizQuestionItem) onDeleteQuestion;
  final VoidCallback onAddStep;
  final VoidCallback onAddQuestion;
  final VoidCallback onLogStudy;
  final VoidCallback onStartQuiz;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final tokens = context.garden;
    final card = data.card;
    return ListView(
      padding: tokens.pagePadding,
      children: [
        GardenGlassSection(
          elevation: GardenGlassElevation.raised,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (card.totalSteps > 0)
                GardenProgressRing(
                  completed: card.completedSteps,
                  total: card.totalSteps,
                  size: GardenSpace.s40 * 2,
                )
              else
                GardenIconDisc(
                  icon: GardenIcons.ecoOutlined,
                  color: tokens.successText,
                  size: GardenSpace.s40 * 2,
                ),
              SizedBox(width: tokens.spacingMd),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const GardenPillTag(
                      label: 'شاخهٔ یادگیری',
                      icon: GardenIcons.accountTreeOutlined,
                    ),
                    SizedBox(height: tokens.spacingSm),
                    Text(data.path.title, style: tokens.titleStyle()),
                    if (data.path.description.isNotEmpty) ...[
                      SizedBox(height: tokens.spacingXs),
                      Text(
                        data.path.description,
                        style: textTheme.bodyMedium?.copyWith(
                          color: tokens.mutedText,
                          height: 1.8,
                        ),
                      ),
                    ],
                    SizedBox(height: tokens.spacingSm),
                    Text(
                      '${gardenFaNum(card.completedSteps)} از '
                      '${gardenFaNum(card.totalSteps)} مرحله',
                      style: textTheme.bodySmall?.copyWith(
                        color: tokens.mutedText,
                        height: 1.7,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: tokens.cardGap),
        Row(
          children: [
            Expanded(
              child: GardenButton(
                label: Fa.startQuiz,
                icon: GardenIcons.quizOutlined,
                expand: true,
                onPressed: data.questions.length >= 2 ? onStartQuiz : null,
              ),
            ),
            const SizedBox(width: GardenSpace.s12),
            Expanded(
              child: GardenButton(
                label: Fa.logStudy,
                icon: GardenIcons.timerOutlined,
                kind: GardenButtonKind.secondary,
                expand: true,
                onPressed: onLogStudy,
              ),
            ),
          ],
        ),
        if (data.questions.length < 2)
          Padding(
            padding: EdgeInsets.only(top: tokens.spacingSm),
            child: Text(
              Fa.quizNeedsQuestions,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
          ),
        SizedBox(height: tokens.sectionGap),
        const GardenSectionHeader(
          title: 'مراحل',
          icon: GardenIcons.ecoOutlined,
        ),
        SizedBox(height: tokens.sectionHeaderGap),
        if (data.steps.isEmpty)
          GardenEmptyState(
            title: 'هنوز برگی روی این شاخه نیست',
            message: Fa.noSteps,
            actionLabel: Fa.addStep,
            onAction: onAddStep,
          )
        else
          for (final step in data.steps)
            Padding(
              padding: EdgeInsets.only(bottom: tokens.cardGap),
              child: GardenGlassSection(
                padding: EdgeInsets.zero,
                child: CheckboxListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: GardenSpace.s16,
                    vertical: GardenSpace.s4,
                  ),
                  value: step.completed,
                  onChanged: (v) => onToggleStep(step, v ?? false),
                  title: Text(
                    step.title,
                    style: step.completed
                        ? const TextStyle(
                            decoration: TextDecoration.lineThrough,
                          )
                        : null,
                  ),
                  subtitle: step.notes.isEmpty ? null : Text(step.notes),
                  secondary: IconButton(
                    onPressed: () => onDeleteStep(step),
                    icon: const GardenIcon(GardenIcons.deleteOutlined),
                    tooltip: Fa.delete,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                  ),
                ),
              ),
            ),
        if (data.steps.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GardenButton(
              label: Fa.addStep,
              icon: GardenIcons.addRounded,
              kind: GardenButtonKind.ghost,
              onPressed: onAddStep,
            ),
          ),
        SizedBox(height: tokens.sectionGap),
        const GardenSectionHeader(
          title: 'پرسش‌های آزمون',
          icon: GardenIcons.quizOutlined,
        ),
        SizedBox(height: tokens.sectionHeaderGap),
        if (data.questions.isEmpty)
          GardenEmptyState(
            title: 'هنوز پرسشی نداری',
            message: Fa.noQuestions,
            actionLabel: Fa.addQuestion,
            onAction: onAddQuestion,
          )
        else
          for (final q in data.questions)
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
                  title: Text(q.question),
                  subtitle: Text(q.answer),
                  trailing: IconButton(
                    onPressed: () => onDeleteQuestion(q),
                    icon: const GardenIcon(GardenIcons.deleteOutlined),
                    tooltip: Fa.delete,
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                  ),
                ),
              ),
            ),
        if (data.questions.isNotEmpty)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: GardenButton(
              label: Fa.addQuestion,
              icon: GardenIcons.addRounded,
              kind: GardenButtonKind.ghost,
              onPressed: onAddQuestion,
            ),
          ),
      ],
    );
  }
}
