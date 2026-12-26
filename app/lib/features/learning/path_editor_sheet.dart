import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_learning_coach.dart';
import '../../core/theme/garden_tokens.dart';
import 'learning_controller.dart';
import 'learning_repository.dart';

/// Bottom sheet for creating or editing a learning path — a new
/// branch on the tree. Content is written by the user — no AI
/// generation here. Living Garden presentation; logic unchanged.
class PathEditorSheet extends ConsumerStatefulWidget {
  const PathEditorSheet({super.key, this.path});

  /// Null = create a new path.
  final LearningPath? path;

  @override
  ConsumerState<PathEditorSheet> createState() => _PathEditorSheetState();
}

class _PathEditorSheetState extends ConsumerState<PathEditorSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;
  String? _error;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.path?.title ?? '');
    _descriptionController = TextEditingController(
      text: widget.path?.description ?? '',
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleController.text.trim();
    final error = validatePathTitle(title, ref.read(appStringsProvider));
    if (error != null) {
      setState(() => _error = error);
      return;
    }
    final controller = ref.read(learningControllerProvider.notifier);
    if (widget.path == null) {
      await controller.createPath(title, _descriptionController.text);
    } else {
      await controller.updatePath(
        widget.path!.copyWith(
          title: title,
          description: _descriptionController.text,
        ),
      );
    }
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final isEdit = widget.path != null;
    final tokens = context.garden;
    return Padding(
      padding: EdgeInsets.only(
        left: tokens.pageMargin,
        right: tokens.pageMargin,
        top: tokens.spacingLg,
        bottom: MediaQuery.of(context).viewInsets.bottom + tokens.spacingLg,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GardenPillTag(
              label: s.lcNewBranch,
              icon: GardenIcons.accountTreeOutlined,
            ),
            SizedBox(height: tokens.spacingSm),
            Text(
              isEdit ? s.lcEditPath : s.lcAddPath,
              style: tokens.titleStyle(),
            ),
            SizedBox(height: tokens.spacingLg),
            VoiceOrTypeField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: s.lcPathTitle,
                hintText: s.lcPathTitleHint,
                errorText: _error,
                prefixIcon: const GardenIcon(GardenIcons.ecoOutlined),
              ),
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: tokens.spacingLg),
            VoiceOrTypeField(
              controller: _descriptionController,
              decoration: InputDecoration(labelText: s.lcPathDescription),
              maxLines: 3,
            ),
            const SizedBox(height: GardenSpace.s20),
            GardenButton(
              label: s.lcSave,
              icon: GardenIcons.checkRounded,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}
