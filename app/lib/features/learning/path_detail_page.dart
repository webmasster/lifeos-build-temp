import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_learning_coach.dart';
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

  AppStrings get _strings => ref.read(appStringsProvider);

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
      message: _strings.lcPathDeleted,
      onUndo: () => controller.restorePath(widget.pathId),
    );
  }

  Future<void> _addStepDialog() async {
    final titleController = TextEditingController();
    final notesController = TextEditingController();
    final saved = await showGardenChromeDialog<bool>(
      context,
      strings: _strings,
      title: _strings.lcAddStep,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VoiceOrTypeField(
            controller: titleController,
            decoration: InputDecoration(
              labelText: _strings.lcStepTitle,
              hintText: _strings.lcStepTitleHint,
            ),
            autofocus: true,
          ),
          const SizedBox(height: GardenSpace.s12),
          VoiceOrTypeField(
            controller: notesController,
            decoration: InputDecoration(labelText: _strings.lcStepNotes),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        GardenButton(
          label: _strings.cancel,
          kind: GardenButtonKind.ghost,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        Builder(
          builder: (dialogContext) => GardenButton(
            label: _strings.lcSave,
            onPressed: () async {
              final error = validateStepTitle(titleController.text, _strings);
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
      strings: _strings,
      title: _strings.lcAddQuestion,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VoiceOrTypeField(
            controller: questionController,
            decoration: InputDecoration(labelText: _strings.lcQuestionLabel),
            autofocus: true,
          ),
          const SizedBox(height: GardenSpace.s12),
          VoiceOrTypeField(
            controller: answerController,
            decoration: InputDecoration(labelText: _strings.lcAnswerLabel),
          ),
        ],
      ),
      actions: [
        GardenButton(
          label: _strings.cancel,
          kind: GardenButtonKind.ghost,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        Builder(
          builder: (dialogContext) => GardenButton(
            label: _strings.lcSave,
            onPressed: () async {
              final error = validateQuizQuestion(
                questionController.text,
                answerController.text,
                _strings,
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
      strings: _strings,
      title: _strings.lcLogStudy,
      child: TextField(
        controller: minutesController,
        decoration: InputDecoration(
          labelText: _strings.lcStudyMinutes,
          hintText: _strings.lcStudyMinutesHint,
        ),
        keyboardType: TextInputType.number,
        autofocus: true,
      ),
      actions: [
        GardenButton(
          label: _strings.cancel,
          kind: GardenButtonKind.ghost,
          onPressed: () => Navigator.of(context).pop(false),
        ),
        Builder(
          builder: (dialogContext) => GardenButton(
            label: _strings.lcSave,
            onPressed: () async {
              final minutes = int.tryParse(minutesController.text.trim());
              if (minutes == null || minutes <= 0) {
                ScaffoldMessenger.of(dialogContext).showSnackBar(
                  SnackBar(content: Text(_strings.lcEnterValidMinutes)),
                );
                return;
              }
              await _repo.logStudy(
                pathId: widget.pathId,
                minutes: minutes,
                strings: _strings,
              );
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
        ).showSnackBar(SnackBar(content: Text(_strings.lcStudyLogged)));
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
                  semanticLabel: _strings.lcEditPath,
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
                  semanticLabel: _strings.delete,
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
                    title: _strings.lcLoadFailedTitle,
                    message: _strings.loadError,
                    actionLabel: _strings.lcRetry,
                    onAction: _reload,
                  )
                : _DetailBody(
                    data: data,
                    onToggleStep: (step, done) async {
                      await _repo.setStepCompleted(step.id, done);
                      _reload();
                    },
                    onDeleteStep: (step) => _deleteWithUndo(
                      message: _strings.lcStepDeleted,
                      onDelete: () => _repo.deleteStep(step.id),
                      onUndo: () => _repo.restoreStep(step.id),
                    ),
                    onDeleteQuestion: (q) => _deleteWithUndo(
                      message: _strings.lcQuestionDeleted,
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
    if (path == null) throw StateError(_strings.lcPathNotFound);
    final steps = await _repo.listSteps(widget.pathId);
    final questions = await _repo.listQuestions(widget.pathId);
    final card = await _repo.reportCard(widget.pathId, _strings);
    return (path: path, steps: steps, questions: questions, card: card);
  }
}

typedef _PathData = ({
  LearningPath path,
  List<PathStep> steps,
  List<QuizQuestionItem> questions,
  PathReportCard card,
});

class _DetailBody extends ConsumerWidget {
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
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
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
                    GardenPillTag(
                      label: s.lcLearningBranch,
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
                      s.lcStepsOf(
                        gardenFaNum(card.completedSteps, s),
                        gardenFaNum(card.totalSteps, s),
                      ),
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
                label: s.lcStartQuiz,
                icon: GardenIcons.quizOutlined,
                expand: true,
                onPressed: data.questions.length >= 2 ? onStartQuiz : null,
              ),
            ),
            const SizedBox(width: GardenSpace.s12),
            Expanded(
              child: GardenButton(
                label: s.lcLogStudy,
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
              s.lcQuizNeedsQuestions,
              style: textTheme.bodySmall?.copyWith(
                color: tokens.mutedText,
                height: 1.8,
              ),
            ),
          ),
        SizedBox(height: tokens.sectionGap),
        GardenSectionHeader(title: s.lcSteps, icon: GardenIcons.ecoOutlined),
        SizedBox(height: tokens.sectionHeaderGap),
        if (data.steps.isEmpty)
          GardenEmptyState(
            title: s.lcNoLeafYet,
            message: s.lcNoSteps,
            actionLabel: s.lcAddStep,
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
                    tooltip: s.delete,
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
              label: s.lcAddStep,
              icon: GardenIcons.addRounded,
              kind: GardenButtonKind.ghost,
              onPressed: onAddStep,
            ),
          ),
        SizedBox(height: tokens.sectionGap),
        GardenSectionHeader(
          title: s.lcQuizQuestions,
          icon: GardenIcons.quizOutlined,
        ),
        SizedBox(height: tokens.sectionHeaderGap),
        if (data.questions.isEmpty)
          GardenEmptyState(
            title: s.lcNoQuestionsYetTitle,
            message: s.lcNoQuestions,
            actionLabel: s.lcAddQuestion,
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
                    tooltip: s.delete,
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
              label: s.lcAddQuestion,
              icon: GardenIcons.addRounded,
              kind: GardenButtonKind.ghost,
              onPressed: onAddQuestion,
            ),
          ),
      ],
    );
  }
}
