import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/design_system/garden_hero.dart';
import '../../core/design_system/garden_pressable.dart';
import '../../core/design_system/garden_skeleton.dart';
import '../../core/design_system/garden_undo_snackbar.dart';
import '../../core/design_system/voice_or_type_field.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_commercial.dart';
import '../../core/l10n/strings_ux.dart';
import 'notes_repository.dart';

/// Notes & journal page: write, keep, find your own words.
/// Calm and minimal; export carries a plaintext warning and is
/// never behind a paywall.
class NotesPage extends ConsumerStatefulWidget {
  const NotesPage({super.key});

  @override
  ConsumerState<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends ConsumerState<NotesPage> {
  final _controller = TextEditingController();
  final _tagsController = TextEditingController();
  final _folderController = TextEditingController();
  final _searchController = TextEditingController();
  final _composerFocus = FocusNode();
  String? _composerError;
  bool _journal = false;
  String _query = '';
  String? _folderFilter;

  @override
  void dispose() {
    _controller.dispose();
    _tagsController.dispose();
    _folderController.dispose();
    _searchController.dispose();
    _composerFocus.dispose();
    super.dispose();
  }

  Future<void> _add() async {
    if (_controller.text.trim().isEmpty) {
      // Inline validation instead of a silent no-op.
      setState(
        () => _composerError = ref.read(appStringsProvider).uxNoteRequired,
      );
      _composerFocus.requestFocus();
      return;
    }
    await ref
        .read(notesRepositoryProvider)
        .add(body: _controller.text, isJournal: _journal, folder: _folderController.text, tags: _tagsController.text);
    gardenSuccessHaptic();
    _controller.clear();
    if (mounted) setState(() => _composerError = null);
    ref.invalidate(lifeNotesProvider);
    // Keep-open capture for back-to-back entries.
    _composerFocus.requestFocus();
  }

  Future<void> _deleteWithUndo(LifeNote note) async {
    final strings = ref.read(appStringsProvider);
    await ref.read(notesRepositoryProvider).delete(note.id);
    ref.invalidate(lifeNotesProvider);
    if (!mounted) return;
    showGardenUndoSnackBar(
      context,
      message: strings.uxNoteDeleted,
      strings: strings,
      onUndo: () async {
        await ref.read(notesRepositoryProvider).restore(note);
        ref.invalidate(lifeNotesProvider);
      },
    );
  }

  Future<void> _export() async {
    final text = await ref.read(notesRepositoryProvider).exportText();
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(ref.read(appStringsProvider).notesCopied)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final notesAsync = ref.watch(lifeNotesProvider);
    final strings = ref.watch(appStringsProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.notesJournal),
        actions: [
          IconButton(
            tooltip: strings.textExport,
            onPressed: _export,
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Journal/note composer: type or dictate; the
                // transcript lands here editable and is saved
                // only by the explicit save button below.
                VoiceOrTypeField(
                  controller: _controller,
                  focusNode: _composerFocus,
                  minLines: 2,
                  maxLines: 5,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    labelText: strings.writeHint,
                    errorText: _composerError,
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (_) {
                    if (_composerError != null) {
                      setState(() => _composerError = null);
                    }
                  },
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    ChoiceChip(
                      label: Text(strings.note),
                      selected: !_journal,
                      onSelected: (_) => setState(() => _journal = false),
                    ),
                    const SizedBox(width: 8),
                    ChoiceChip(
                      label: Text(strings.todayJournal),
                      selected: _journal,
                      onSelected: (_) => setState(() => _journal = true),
                    ),
                    const Spacer(),
                    FilledButton(onPressed: _add, child: Text(strings.save)),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _folderController,
                        decoration: InputDecoration(
                          labelText: strings.cmFolder,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _tagsController,
                        decoration: InputDecoration(
                          labelText: strings.cmTags,
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    labelText: strings.cmSearchNotes,
                    prefixIcon: const Icon(Icons.search_rounded),
                    border: OutlineInputBorder(),
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              ],
            ),
          ),
          Expanded(
            child: notesAsync.when(
              loading: () => const SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(20, 8, 20, 32),
                child: GardenSkeletonPage(),
              ),
              error: (error, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(strings.notesLoadError),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => ref.invalidate(lifeNotesProvider),
                      child: Text(strings.retry),
                    ),
                  ],
                ),
              ),
              data: (allNotes) {
                final folders = <String>{
                  for (final n in allNotes)
                    if (n.folder.isNotEmpty) n.folder,
                }.toList()
                  ..sort();
                final q = _query.trim().toLowerCase();
                final notes = allNotes.where((n) {
                  if (_folderFilter != null && n.folder != _folderFilter) {
                    return false;
                  }
                  if (q.isEmpty) return true;
                  return n.title.toLowerCase().contains(q) ||
                      n.body.toLowerCase().contains(q) ||
                      n.tags.toLowerCase().contains(q) ||
                      n.folder.toLowerCase().contains(q);
                }).toList();
                return Column(
                  children: [
                    if (folders.isNotEmpty)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          children: [
                            ChoiceChip(
                              label: Text(strings.cmAllNotes),
                              selected: _folderFilter == null,
                              onSelected: (_) =>
                                  setState(() => _folderFilter = null),
                            ),
                            for (final folder in folders) ...[
                              const SizedBox(width: 8),
                              ChoiceChip(
                                label: Text(folder),
                                selected: _folderFilter == folder,
                                onSelected: (_) =>
                                    setState(() => _folderFilter = folder),
                              ),
                            ],
                          ],
                        ),
                      ),
                    Expanded(
                      child: notes.isEmpty
                  ? SingleChildScrollView(
                      child: GardenEmptyState(
                        title: strings.notesJournal,
                        message: strings.notesEmpty,
                        actionLabel: strings.uxWriteFirstNote,
                        onAction: () => _composerFocus.requestFocus(),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                      children: [
                        for (final note in notes)
                          Card(
                            child: ListTile(
                              minTileHeight: 56,
                              title: Text(note.title),
                              subtitle: Text(
                                '${note.isJournal ? strings.journal : strings.note}'
                                ' • ${strings.date(note.createdAt)}'
                                '${note.folder.isEmpty ? '' : ' • ${note.folder}'}'
                                '${note.tags.isEmpty ? '' : ' • ${note.tags}'}\n'
                                '${note.body}',
                              ),
                              isThreeLine: true,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  IconButton(
                                    tooltip: note.pinned
                                        ? strings.cmUnpin
                                        : strings.cmPin,
                                    icon: Icon(
                                      note.pinned
                                          ? Icons.push_pin_rounded
                                          : Icons.push_pin_outlined,
                                    ),
                                    constraints: const BoxConstraints(
                                      minWidth: 48,
                                      minHeight: 48,
                                    ),
                                    onPressed: () async {
                                      await ref
                                          .read(notesRepositoryProvider)
                                          .setPinned(note.id, !note.pinned);
                                      ref.invalidate(lifeNotesProvider);
                                    },
                                  ),
                                  IconButton(
                                tooltip: strings.deleteNote,
                                icon: const Icon(Icons.delete_outline_rounded),
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                onPressed: () => _deleteWithUndo(note),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
