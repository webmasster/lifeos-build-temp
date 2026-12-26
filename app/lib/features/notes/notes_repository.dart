import 'package:drift/drift.dart' show Variable;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';

/// Notes & journal module (superapp P0): the user's own words,
/// in the same encrypted database, backup, export and deletion
/// flows as every other module. No AI claims — plain, private,
/// searchable notes with an optional daily journal entry.
class LifeNote {
  const LifeNote({
    required this.id,
    required this.title,
    required this.body,
    required this.isJournal,
    required this.createdAt,
    required this.updatedAt,
    this.folder = '',
    this.tags = '',
    this.pinned = false,
  });

  final int id;
  final String title;
  final String body;
  final bool isJournal;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// 1.5.0 commercial depth: folder name, comma-separated tags,
  /// pinned-to-top flag. Empty/false for pre-v15 rows.
  final String folder;
  final String tags;
  final bool pinned;

  List<String> get tagList => tags
      .split(',')
      .map((t) => t.trim())
      .where((t) => t.isNotEmpty)
      .toList();
}

class NotesRepository {
  NotesRepository(this._db);

  final AppDatabase _db;

  Future<List<LifeNote>> list({int limit = 300}) async {
    final rows = await _db
        .customSelect(
          'SELECT id, title, body, is_journal, created_at, '
          'updated_at, folder, tags, pinned FROM life_notes '
          'ORDER BY pinned DESC, updated_at DESC, id DESC LIMIT ?',
          variables: [Variable.withInt(limit)],
        )
        .get();
    return [
      for (final row in rows)
        LifeNote(
          id: row.read<int>('id'),
          title: row.read<String>('title'),
          body: row.read<String>('body'),
          isJournal: row.read<int>('is_journal') == 1,
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row.read<int>('created_at'),
          ),
          updatedAt: DateTime.fromMillisecondsSinceEpoch(
            row.read<int>('updated_at'),
          ),
          folder: row.read<String>('folder'),
          tags: row.read<String>('tags'),
          pinned: row.read<int>('pinned') == 1,
        ),
    ];
  }

  Future<int> add({
    required String body,
    String title = '',
    bool isJournal = false,
    String folder = '',
    String tags = '',
  }) async {
    final trimmed = body.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(body, 'body', 'must not be empty');
    }
    final now = DateTime.now().millisecondsSinceEpoch;
    final effectiveTitle = title.trim().isEmpty
        ? trimmed.split('\n').first
        : title.trim();
    await _db.customStatement(
      'INSERT INTO life_notes '
      '(title, body, is_journal, created_at, updated_at, folder, '
      'tags) VALUES (?, ?, ?, ?, ?, ?, ?)',
      [
        effectiveTitle,
        trimmed,
        isJournal ? 1 : 0,
        now,
        now,
        folder.trim(),
        tags.trim(),
      ],
    );
    final row = await _db
        .customSelect('SELECT last_insert_rowid() AS id')
        .getSingle();
    return row.read<int>('id');
  }

  Future<void> delete(int id) =>
      _db.customStatement('DELETE FROM life_notes WHERE id = ?', [id]);

  Future<void> setPinned(int id, bool pinned) => _db.customStatement(
    'UPDATE life_notes SET pinned = ? WHERE id = ?',
    [pinned ? 1 : 0, id],
  );

  /// Full-text search over title/body/tags/folder. Parameterized
  /// LIKE — the query can never become SQL.
  Future<List<LifeNote>> search(String query) async {
    final q = query.trim();
    if (q.isEmpty) return list();
    final like = '%$q%';
    final rows = await _db
        .customSelect(
          'SELECT id, title, body, is_journal, created_at, '
          'updated_at, folder, tags, pinned FROM life_notes '
          'WHERE title LIKE ? OR body LIKE ? OR tags LIKE ? '
          'OR folder LIKE ? '
          'ORDER BY pinned DESC, updated_at DESC, id DESC',
          variables: [
            Variable.withString(like),
            Variable.withString(like),
            Variable.withString(like),
            Variable.withString(like),
          ],
        )
        .get();
    return [
      for (final row in rows)
        LifeNote(
          id: row.read<int>('id'),
          title: row.read<String>('title'),
          body: row.read<String>('body'),
          isJournal: row.read<int>('is_journal') == 1,
          createdAt: DateTime.fromMillisecondsSinceEpoch(
            row.read<int>('created_at'),
          ),
          updatedAt: DateTime.fromMillisecondsSinceEpoch(
            row.read<int>('updated_at'),
          ),
          folder: row.read<String>('folder'),
          tags: row.read<String>('tags'),
          pinned: row.read<int>('pinned') == 1,
        ),
    ];
  }

  /// Undo of [delete]: re-inserts the exact row (same id, title,
  /// body, journal flag and timestamps), so a mistaken delete is
  /// fully reversible from the Undo SnackBar.
  Future<void> restore(LifeNote note) => _db.customStatement(
    'INSERT INTO life_notes '
    '(id, title, body, is_journal, created_at, updated_at, '
    'folder, tags, pinned) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)',
    [
      note.id,
      note.title,
      note.body,
      note.isJournal ? 1 : 0,
      note.createdAt.millisecondsSinceEpoch,
      note.updatedAt.millisecondsSinceEpoch,
      note.folder,
      note.tags,
      note.pinned ? 1 : 0,
    ],
  );

  /// Plain-text export of every note. The UI warns that the
  /// exported text is readable by whoever holds it.
  Future<String> exportText() async {
    final all = await list(limit: 100000);
    final buffer = StringBuffer();
    for (final note in all.reversed) {
      buffer
        ..writeln(note.title)
        ..writeln(note.createdAt.toIso8601String())
        ..writeln(note.body)
        ..writeln('---');
    }
    return buffer.toString();
  }
}

final notesRepositoryProvider = Provider<NotesRepository>(
  (ref) => NotesRepository(ref.watch(appDatabaseProvider)),
);

final lifeNotesProvider = FutureProvider<List<LifeNote>>(
  (ref) => ref.watch(notesRepositoryProvider).list(),
);
