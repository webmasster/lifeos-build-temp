import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/garden_components.dart';
import '../../core/l10n/fa_strings.dart';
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
    final error = validatePathTitle(title);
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
            const GardenPillTag(
              label: 'شاخهٔ تازه',
              icon: GardenIcons.accountTreeOutlined,
            ),
            SizedBox(height: tokens.spacingSm),
            Text(isEdit ? Fa.editPath : Fa.addPath, style: tokens.titleStyle()),
            SizedBox(height: tokens.spacingLg),
            TextField(
              controller: _titleController,
              decoration: InputDecoration(
                labelText: Fa.pathTitleLabel,
                hintText: Fa.pathTitleHint,
                errorText: _error,
                prefixIcon: const GardenIcon(GardenIcons.ecoOutlined),
              ),
              textInputAction: TextInputAction.next,
            ),
            SizedBox(height: tokens.spacingLg),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: Fa.pathDescriptionLabel,
              ),
              maxLines: 3,
            ),
            const SizedBox(height: GardenSpace.s20),
            GardenButton(
              label: Fa.save,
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
