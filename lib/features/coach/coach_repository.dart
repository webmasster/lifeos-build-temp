import 'package:drift/drift.dart';

import '../../core/logic/dates.dart';
import '../../data/database/app_database.dart';

/// Persistence for the coach (Phase 3): session history and
/// suggestion feedback. Both tables are created by the v3 schema.
class CoachRepository {
  CoachRepository(this._db);

  final AppDatabase _db;

  /// Records that a session of [type] was held today. Idempotent:
  /// one row per (type, day) — opening the same session twice in a
  /// day does not double-count it in the weekly report.
  Future<void> recordSession(String type, String summary) async {
    final today = dayEpoch(DateTime.now());
    await _db.customInsert(
      'INSERT OR IGNORE INTO coach_sessions '
      '(id, type, day_epoch, summary, created_at) VALUES (?, ?, ?, ?, ?)',
      variables: [
        Variable.withString('${type}_$today'),
        Variable.withString(type),
        Variable.withInt(today),
        Variable.withString(summary),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
      ],
    );
  }

  /// Sessions held in the last 7 days (today included), by type.
  Future<Map<String, int>> sessionsHeldLast7Days() async {
    final today = dayEpoch(DateTime.now());
    final rows = await _db
        .customSelect(
          'SELECT type, COUNT(*) AS c FROM coach_sessions '
          'WHERE day_epoch >= ? GROUP BY type',
          variables: [Variable.withInt(today - 6)],
        )
        .get();
    final result = <String, int>{};
    for (final row in rows) {
      result[row.read<String>('type')] = row.read<int>('c');
    }
    return result;
  }

  /// All session rows in the last 7 days (for the weekly report).
  Future<int> sessionCountLast7Days() async {
    final counts = await sessionsHeldLast7Days();
    return counts.values.fold<int>(0, (a, b) => a + b);
  }

  /// Records the user's answer to a suggestion. One row per
  /// (suggestion key, day): re-answering the same suggestion on the
  /// same day overwrites the previous answer.
  Future<void> recordFeedback(
    String suggestionKey, {
    required String action,
  }) async {
    final today = dayEpoch(DateTime.now());
    await _db.customInsert(
      'INSERT INTO suggestion_feedback '
      '(id, suggestion_key, day_epoch, action, created_at) '
      'VALUES (?, ?, ?, ?, ?) '
      'ON CONFLICT(suggestion_key, day_epoch) DO UPDATE SET '
      'action = excluded.action, '
      'created_at = excluded.created_at',
      variables: [
        Variable.withString('${suggestionKey}_$today'),
        Variable.withString(suggestionKey),
        Variable.withInt(today),
        Variable.withString(action),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
      ],
    );
  }

  /// Undo for a dismiss: removes today's answer row, or puts
  /// back the answer it overwrote ([previousAction], e.g. an
  /// earlier accept the same day).
  Future<void> restoreFeedbackToday(
    String suggestionKey, {
    required String? previousAction,
  }) async {
    final today = dayEpoch(DateTime.now());
    if (previousAction == null) {
      await _db.customUpdate(
        'DELETE FROM suggestion_feedback '
        'WHERE suggestion_key = ? AND day_epoch = ?',
        variables: [
          Variable.withString(suggestionKey),
          Variable.withInt(today),
        ],
      );
    } else {
      await recordFeedback(suggestionKey, action: previousAction);
    }
  }

  /// The user's answer to [suggestionKey] today, or null.
  Future<String?> feedbackForToday(String suggestionKey) async {
    final today = dayEpoch(DateTime.now());
    final rows = await _db
        .customSelect(
          'SELECT action FROM suggestion_feedback '
          'WHERE suggestion_key = ? AND day_epoch = ?',
          variables: [
            Variable.withString(suggestionKey),
            Variable.withInt(today),
          ],
        )
        .get();
    if (rows.isEmpty) return null;
    return rows.first.read<String>('action');
  }

  /// Accepted / dismissed counts in the last 7 days.
  Future<({int accepted, int dismissed})> feedbackCountsLast7Days() async {
    final today = dayEpoch(DateTime.now());
    final rows = await _db
        .customSelect(
          'SELECT action, COUNT(*) AS c FROM suggestion_feedback '
          'WHERE day_epoch >= ? GROUP BY action',
          variables: [Variable.withInt(today - 6)],
        )
        .get();
    var accepted = 0;
    var dismissed = 0;
    for (final row in rows) {
      if (row.read<String>('action') == 'accepted') {
        accepted = row.read<int>('c');
      } else if (row.read<String>('action') == 'dismissed') {
        dismissed = row.read<int>('c');
      }
    }
    return (accepted: accepted, dismissed: dismissed);
  }
}
