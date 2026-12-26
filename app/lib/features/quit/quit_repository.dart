import 'package:drift/drift.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/coach/coach_models.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_remnants.dart';
import '../../core/logic/dates.dart';
import '../../core/quit/quit_logic.dart';
import '../../data/database/app_database.dart';
import '../tasks/task_repository.dart' show newLocalId;

/// One quit habit (a bad habit being quit). The streak grows while
/// the user does NOT do the thing; a slip resets the current streak
/// only — history, lessons and the personal best are kept.
class QuitHabit {
  const QuitHabit({
    required this.id,
    required this.title,
    required this.displayName,
    required this.type,
    required this.iconKey,
    required this.startAt,
    required this.costPerDay,
    required this.minutesPerDay,
    required this.dailyCapMinutes,
    required this.reasons,
    this.replacementHabitId,
    this.replacementPathId,
    required this.isTemplate,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;

  /// Real name (e.g. «پورن») — shown only when discreet mode is off
  /// and the module is unlocked.
  final String title;

  /// Neutral name for discreet mode (e.g. «عادت ۱»).
  final String displayName;
  final QuitType type;
  final String iconKey;
  final DateTime startAt;

  /// Daily cost in Toman (0 = the money section stays hidden).
  final double costPerDay;

  /// Minutes spent per day before quitting (0 = hidden).
  final int minutesPerDay;

  /// Daily screen cap in minutes (screen type only; 0 = no cap).
  final int dailyCapMinutes;

  /// Why the user is quitting (free text, editable).
  final String reasons;
  final String? replacementHabitId;
  final String? replacementPathId;

  /// True when this row came from the seeded starter templates.
  final bool isTemplate;
  final DateTime createdAt;
  final DateTime updatedAt;

  String shownName(bool discreet) => discreet ? displayName : title;

  QuitHabit copyWith({
    String? title,
    String? displayName,
    QuitType? type,
    String? iconKey,
    DateTime? startAt,
    double? costPerDay,
    int? minutesPerDay,
    int? dailyCapMinutes,
    String? reasons,
    String? replacementHabitId,
    String? replacementPathId,
    bool? clearReplacementHabit,
    bool? clearReplacementPath,
  }) {
    return QuitHabit(
      id: id,
      title: title ?? this.title,
      displayName: displayName ?? this.displayName,
      type: type ?? this.type,
      iconKey: iconKey ?? this.iconKey,
      startAt: startAt ?? this.startAt,
      costPerDay: costPerDay ?? this.costPerDay,
      minutesPerDay: minutesPerDay ?? this.minutesPerDay,
      dailyCapMinutes: dailyCapMinutes ?? this.dailyCapMinutes,
      reasons: reasons ?? this.reasons,
      replacementHabitId: clearReplacementHabit == true
          ? null
          : (replacementHabitId ?? this.replacementHabitId),
      replacementPathId: clearReplacementPath == true
          ? null
          : (replacementPathId ?? this.replacementPathId),
      isTemplate: isTemplate,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}

/// One quit event: a slip, a resisted urge (a win), or a journal note.
class QuitEvent {
  const QuitEvent({
    required this.id,
    required this.quitId,
    required this.kind,
    required this.happenedAt,
    this.trigger,
    this.triggerNote,
    this.moodBefore,
    this.lesson,
    this.moneySpent,
    this.minutesSpent,
    required this.createdAt,
  });

  final String id;
  final String quitId;

  /// 'slip' | 'urge' | 'note'.
  final String kind;
  final DateTime happenedAt;
  final String? trigger;
  final String? triggerNote;
  final int? moodBefore;
  final String? lesson;
  final double? moneySpent;
  final int? minutesSpent;
  final DateTime createdAt;

  bool get isSlip => kind == 'slip';
  bool get isUrge => kind == 'urge';
}

/// One savings goal funded by money saved.
class QuitReward {
  const QuitReward({
    required this.id,
    required this.quitId,
    required this.title,
    required this.cost,
    this.purchasedAt,
    required this.createdAt,
  });

  final String id;
  final String quitId;
  final String title;

  /// Cost in Toman.
  final double cost;
  final DateTime? purchasedAt;
  final DateTime createdAt;

  bool get purchased => purchasedAt != null;

  /// Progress from money actually saved (0.0–1.0+).
  double progress(double moneySavedNow) {
    if (cost <= 0) return 0.0;
    return moneySavedNow / cost;
  }
}

/// One manual screen-time log day.
class ScreenLog {
  const ScreenLog({
    required this.id,
    required this.quitId,
    required this.dayEpochValue,
    required this.phoneMinutes,
    required this.socialMinutes,
    required this.opens,
    required this.createdAt,
  });

  final String id;
  final String quitId;
  final int dayEpochValue;
  final int phoneMinutes;
  final int socialMinutes;
  final int opens;
  final DateTime createdAt;

  ScreenLogInput toInput() => ScreenLogInput(
    dayEpochValue: dayEpochValue,
    phoneMinutes: phoneMinutes,
    socialMinutes: socialMinutes,
    opens: opens,
  );
}

/// All computed numbers for one quit habit at [now] — from real
/// data only, never stored.
class QuitStats {
  const QuitStats({
    required this.quit,
    required this.current,
    required this.best,
    required this.moneySavedNow,
    required this.timeSavedMinutesNow,
    required this.reached,
    required this.next,
    required this.slipCount,
    required this.urgeCount,
  });

  final QuitHabit quit;
  final Duration current;
  final Duration best;
  final double moneySavedNow;
  final double timeSavedMinutesNow;
  final List<ReachedMilestone> reached;
  final QuitMilestone? next;
  final int slipCount;
  final int urgeCount;

  double get milestoneFraction => milestoneProgress(current);
  ReachedMilestone? get lastReached => reached.isEmpty ? null : reached.last;
}

/// Strings in the user's chosen language, for names generated
/// and stored at creation time (discreet name, starter
/// templates). Existing stored names never change.
Future<AppStrings> _quitStrings() async {
  try {
    final prefs = await SharedPreferences.getInstance();
    return AppStrings(
      AppLanguage.byCode(prefs.getString(appLanguagePrefsKey)),
    );
  } catch (_) {
    // No binding / prefs unavailable (plain unit tests, background
    // contexts): fall back to the app default language instead of
    // failing quit creation over a generated display name.
    return const AppStrings(AppLanguage.fa);
  }
}

/// Validators return a stable `rm…` message key (resolve with
/// `strings.rmText(key)`), or null when valid.
String? validateQuitTitle(String title) {
  if (title.trim().isEmpty) return 'rmQuitTitleEmpty';
  return null;
}

String? validateQuitCost(String text) {
  final value = double.tryParse(text.trim().replaceAll('٬', ''));
  if (text.trim().isEmpty) return null;
  if (value == null || value < 0) {
    return 'rmQuitDailyCostPositive';
  }
  return null;
}

String? validateQuitMinutes(String text) {
  final value = int.tryParse(text.trim().replaceAll('٬', ''));
  if (text.trim().isEmpty) return null;
  if (value == null || value < 0 || value > 1440) {
    return 'rmQuitMinutesRange';
  }
  return null;
}

QuitHabit _quitFromRow(QueryRow row) {
  return QuitHabit(
    id: row.read<String>('id'),
    title: row.read<String>('title'),
    displayName: row.read<String>('display_name'),
    type: QuitTypeX.fromStorage(row.read<String>('type')),
    iconKey: row.read<String>('icon_key'),
    startAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('start_at')),
    costPerDay: row.read<double>('cost_per_day'),
    minutesPerDay: row.read<int>('minutes_per_day'),
    dailyCapMinutes: row.read<int>('daily_cap_minutes'),
    reasons: row.read<String>('reasons'),
    replacementHabitId: row.readNullable<String>('replacement_habit_id'),
    replacementPathId: row.readNullable<String>('replacement_path_id'),
    isTemplate: row.read<int>('is_template') == 1,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
    updatedAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('updated_at')),
  );
}

QuitEvent _eventFromRow(QueryRow row) {
  final money = row.readNullable<double>('money_spent');
  return QuitEvent(
    id: row.read<String>('id'),
    quitId: row.read<String>('quit_id'),
    kind: row.read<String>('kind'),
    happenedAt: DateTime.fromMillisecondsSinceEpoch(
      row.read<int>('happened_at'),
    ),
    trigger: row.readNullable<String>('trigger_name'),
    triggerNote: row.readNullable<String>('trigger_note'),
    moodBefore: row.readNullable<int>('mood_before'),
    lesson: row.readNullable<String>('lesson'),
    moneySpent: money,
    minutesSpent: row.readNullable<int>('minutes_spent'),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
  );
}

QuitReward _rewardFromRow(QueryRow row) {
  final purchasedMs = row.readNullable<int>('purchased_at');
  return QuitReward(
    id: row.read<String>('id'),
    quitId: row.read<String>('quit_id'),
    title: row.read<String>('title'),
    cost: row.read<double>('cost'),
    purchasedAt: purchasedMs == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(purchasedMs),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
  );
}

ScreenLog _screenLogFromRow(QueryRow row) {
  return ScreenLog(
    id: row.read<String>('id'),
    quitId: row.read<String>('quit_id'),
    dayEpochValue: row.read<int>('day_epoch'),
    phoneMinutes: row.read<int>('phone_minutes'),
    socialMinutes: row.read<int>('social_minutes'),
    opens: row.read<int>('opens'),
    createdAt: DateTime.fromMillisecondsSinceEpoch(row.read<int>('created_at')),
  );
}

/// Everything [QuitRepository.deleteQuit] removes besides the
/// quit row itself: its events and screen logs, which are
/// hard-deleted (those tables have no deleted_at column).
/// Rewards are soft-deleted with the cascade's shared stamp and
/// need no snapshot. Captured before the delete so Undo can
/// re-insert the exact rows — same ids and timestamps.
class QuitDeleteSnapshot {
  const QuitDeleteSnapshot({
    required this.quitId,
    required this.events,
    required this.screenLogs,
  });

  final String quitId;

  /// Raw quit_events rows.
  final List<Map<String, Object?>> events;

  /// Raw quit_screen_logs rows.
  final List<Map<String, Object?>> screenLogs;
}

/// Quit-tracker persistence on the Drift v5 tables. All queries
/// exclude soft-deleted rows. No habit name is ever logged.
class QuitRepository {
  QuitRepository(this._db);

  final AppDatabase _db;

  static const String keyTemplatesSeeded = 'quit_templates_seeded';
  static const String keyDiscreet = 'quit_discreet';
  static const String keyPinHash = 'quit_pin_hash';
  static const String keyPinSalt = 'quit_pin_salt';
  static const String keyPinFailures = 'quit_pin_failures';
  static const String keyPinLockUntil = 'quit_pin_lock_until';

  static const int maxPinFailures = 5;
  static const Duration pinLockDuration = Duration(minutes: 5);

  Future<String?> _setting(String key) async {
    final rows = await _db
        .customSelect(
          'SELECT value FROM settings WHERE key = ?',
          variables: [Variable.withString(key)],
        )
        .get();
    if (rows.isEmpty) return null;
    return rows.first.read<String>('value');
  }

  Future<void> _setSetting(String key, String value) async {
    await _db.customInsert(
      'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
      variables: [Variable.withString(key), Variable.withString(value)],
    );
  }

  Future<void> _deleteSetting(String key) async {
    await _db.customUpdate(
      'DELETE FROM settings WHERE key = ?',
      variables: [Variable.withString(key)],
    );
  }

  // ---------- Privacy settings ----------

  /// Discreet mode: ON by default (approved default). When on, the
  /// UI shows neutral display names and hides money/time in lists.
  Future<bool> isDiscreet() async {
    final value = await _setting(keyDiscreet);
    return value != '0';
  }

  Future<void> setDiscreet(bool discreet) async {
    await _setSetting(keyDiscreet, discreet ? '1' : '0');
  }

  /// True when a PIN is set for the module.
  Future<bool> hasPin() async {
    final hash = await _setting(keyPinHash);
    return hash != null && hash.isNotEmpty;
  }

  /// Sets a new 4-digit PIN. Stored as PBKDF2-HMAC-SHA256
  /// (v2 form, salt + iterations alongside the hash) — never
  /// plaintext, never the old FNV-1a form (B-06). This PIN is a
  /// local module lock, NOT encryption of the database.
  Future<void> setPin(String pin) async {
    if (!isValidPin(pin)) {
      throw ArgumentError('rmPinFourDigits');
    }
    final salt = generatePinSalt();
    await _setSetting(keyPinSalt, salt);
    await _setSetting(keyPinHash, hashPinStored(pin, salt));
    await _setSetting(keyPinFailures, '0');
    await _deleteSetting(keyPinLockUntil);
  }

  Future<void> clearPin() async {
    await _deleteSetting(keyPinHash);
    await _deleteSetting(keyPinSalt);
    await _setSetting(keyPinFailures, '0');
    await _deleteSetting(keyPinLockUntil);
  }

  /// Verifies a PIN. Wrong attempts count up; after [maxPinFailures]
  /// the module locks for [pinLockDuration]. Returns true on success.
  /// Verifies BOTH stored forms (B-06): a PIN stored with the old
  /// FNV-1a hash still unlocks once, and on that successful unlock
  /// it is silently re-hashed to PBKDF2 and stored in the v2 form.
  Future<bool> verifyPinAttempt(String pin) async {
    final lockedUntil = await _setting(keyPinLockUntil);
    if (lockedUntil != null) {
      final until = DateTime.fromMillisecondsSinceEpoch(int.parse(lockedUntil));
      if (DateTime.now().isBefore(until)) return false;
    }
    final salt = await _setting(keyPinSalt);
    final hash = await _setting(keyPinHash);
    if (salt == null || hash == null) return false;
    final ok = verifyPinStored(pin, salt, hash);
    if (ok) {
      await _setSetting(keyPinFailures, '0');
      await _deleteSetting(keyPinLockUntil);
      if (!isPbkdf2StoredHash(hash)) {
        await _setSetting(keyPinHash, hashPinStored(pin, salt));
      }
      return true;
    }
    final failures = int.tryParse(await _setting(keyPinFailures) ?? '0') ?? 0;
    final next = failures + 1;
    await _setSetting(keyPinFailures, next.toString());
    if (next >= maxPinFailures) {
      await _setSetting(
        keyPinLockUntil,
        DateTime.now().add(pinLockDuration).millisecondsSinceEpoch.toString(),
      );
      await _setSetting(keyPinFailures, '0');
    }
    return false;
  }

  /// Remaining lock time, or null when not locked.
  Future<Duration?> pinLockRemaining() async {
    final lockedUntil = await _setting(keyPinLockUntil);
    if (lockedUntil == null) return null;
    final until = DateTime.fromMillisecondsSinceEpoch(int.parse(lockedUntil));
    final remaining = until.difference(DateTime.now());
    return remaining.isNegative ? null : remaining;
  }

  // ---------- Quit habits ----------

  Future<List<QuitHabit>> listQuits() async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM quit_habits WHERE deleted_at IS NULL '
          'ORDER BY created_at ASC',
        )
        .get();
    return rows.map(_quitFromRow).toList();
  }

  Future<QuitHabit?> getQuit(String id) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM quit_habits WHERE id = ? AND deleted_at IS NULL',
          variables: [Variable.withString(id)],
        )
        .get();
    if (rows.isEmpty) return null;
    return _quitFromRow(rows.first);
  }

  Future<String> _nextDisplayName() async {
    final row = await _db
        .customSelect(
          'SELECT COUNT(*) AS c FROM quit_habits WHERE deleted_at IS NULL',
        )
        .getSingle();
    final n = row.read<int>('c') + 1;
    final strings = await _quitStrings();
    return strings.rmDiscreetHabitName.replaceAll('{n}', strings.number(n));
  }

  Future<QuitHabit> createQuit({
    required String title,
    required QuitType type,
    DateTime? startAt,
    double costPerDay = 0,
    int minutesPerDay = 0,
    int dailyCapMinutes = 0,
    String reasons = '',
    String? replacementHabitId,
    String? replacementPathId,
    bool isTemplate = false,
  }) async {
    final error = validateQuitTitle(title);
    if (error != null) throw ArgumentError(error);
    final now = DateTime.now();
    final quit = QuitHabit(
      id: newLocalId(),
      title: title.trim(),
      displayName: await _nextDisplayName(),
      type: type,
      iconKey: type == QuitType.screen ? 'smartphone' : 'shield',
      startAt: startAt ?? now,
      costPerDay: costPerDay < 0 ? 0 : costPerDay,
      minutesPerDay: minutesPerDay < 0 ? 0 : minutesPerDay,
      dailyCapMinutes: dailyCapMinutes < 0 ? 0 : dailyCapMinutes,
      reasons: reasons.trim(),
      replacementHabitId: replacementHabitId,
      replacementPathId: replacementPathId,
      isTemplate: isTemplate,
      createdAt: now,
      updatedAt: now,
    );
    await _db.customInsert(
      'INSERT INTO quit_habits (id, title, display_name, type, '
      'icon_key, start_at, cost_per_day, minutes_per_day, '
      'daily_cap_minutes, reasons, replacement_habit_id, '
      'replacement_path_id, is_template, created_at, updated_at, '
      'deleted_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, '
      '?, ?, NULL)',
      variables: [
        Variable.withString(quit.id),
        Variable.withString(quit.title),
        Variable.withString(quit.displayName),
        Variable.withString(quit.type.storageValue),
        Variable.withString(quit.iconKey),
        Variable.withInt(quit.startAt.millisecondsSinceEpoch),
        Variable.withReal(quit.costPerDay),
        Variable.withInt(quit.minutesPerDay),
        Variable.withInt(quit.dailyCapMinutes),
        Variable.withString(quit.reasons),
        Variable<String>(quit.replacementHabitId),
        Variable<String>(quit.replacementPathId),
        Variable.withInt(quit.isTemplate ? 1 : 0),
        Variable.withInt(now.millisecondsSinceEpoch),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
    return quit;
  }

  Future<void> updateQuit(QuitHabit quit) async {
    final error = validateQuitTitle(quit.title);
    if (error != null) throw ArgumentError(error);
    await _db.customUpdate(
      'UPDATE quit_habits SET title = ?, display_name = ?, type = ?, '
      'icon_key = ?, start_at = ?, cost_per_day = ?, '
      'minutes_per_day = ?, daily_cap_minutes = ?, reasons = ?, '
      'replacement_habit_id = ?, replacement_path_id = ?, '
      'updated_at = ? WHERE id = ? AND deleted_at IS NULL',
      variables: [
        Variable.withString(quit.title.trim()),
        Variable.withString(quit.displayName.trim()),
        Variable.withString(quit.type.storageValue),
        Variable.withString(quit.iconKey),
        Variable.withInt(quit.startAt.millisecondsSinceEpoch),
        Variable.withReal(quit.costPerDay < 0 ? 0 : quit.costPerDay),
        Variable.withInt(quit.minutesPerDay < 0 ? 0 : quit.minutesPerDay),
        Variable.withInt(quit.dailyCapMinutes < 0 ? 0 : quit.dailyCapMinutes),
        Variable.withString(quit.reasons.trim()),
        Variable<String>(quit.replacementHabitId),
        Variable<String>(quit.replacementPathId),
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(quit.id),
      ],
    );
  }

  /// Captures the events and screen logs [deleteQuit] is about
  /// to hard-delete, for Undo. Call before deleting.
  Future<QuitDeleteSnapshot> snapshotQuitDelete(String id) async {
    final events = await _db
        .customSelect(
          'SELECT * FROM quit_events WHERE quit_id = ?',
          variables: [Variable.withString(id)],
        )
        .get();
    final screenLogs = await _db
        .customSelect(
          'SELECT * FROM quit_screen_logs WHERE quit_id = ?',
          variables: [Variable.withString(id)],
        )
        .get();
    return QuitDeleteSnapshot(
      quitId: id,
      events: events.map((r) => Map<String, Object?>.from(r.data)).toList(),
      screenLogs: screenLogs
          .map((r) => Map<String, Object?>.from(r.data))
          .toList(),
    );
  }

  Future<void> deleteQuit(String id) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    // One transaction (B-04): the soft-delete and the cascade to
    // the quit's own rows succeed or fail together.
    await _db.transaction(() async {
      await _db.customUpdate(
        'UPDATE quit_habits SET deleted_at = ? WHERE id = ?',
        variables: [Variable.withInt(now), Variable.withString(id)],
      );
      // Cascade the soft-delete to the quit's own rows, so a deleted
      // quit leaves no orphaned events, rewards or screen logs.
      await _db.customUpdate(
        'UPDATE quit_rewards SET deleted_at = ? WHERE quit_id = ? '
        'AND deleted_at IS NULL',
        variables: [Variable.withInt(now), Variable.withString(id)],
      );
      await _db.customUpdate(
        'DELETE FROM quit_events WHERE quit_id = ?',
        variables: [Variable.withString(id)],
      );
      await _db.customUpdate(
        'DELETE FROM quit_screen_logs WHERE quit_id = ?',
        variables: [Variable.withString(id)],
      );
    });
  }

  /// Undo for [deleteQuit]: un-soft-deletes the quit and exactly
  /// the rewards its cascade took (shared deleted_at stamp;
  /// rewards deleted individually earlier stay deleted), and
  /// re-inserts the snapshotted events/screen logs exactly as
  /// they were — all in one transaction.
  Future<void> restoreQuit(QuitDeleteSnapshot snapshot) async {
    final rows = await _db
        .customSelect(
          'SELECT deleted_at FROM quit_habits WHERE id = ?',
          variables: [Variable.withString(snapshot.quitId)],
        )
        .get();
    if (rows.isEmpty) return;
    final deletedAt = rows.first.readNullable<int>('deleted_at');
    await _db.transaction(() async {
      await _db.customUpdate(
        'UPDATE quit_habits SET deleted_at = NULL WHERE id = ?',
        variables: [Variable.withString(snapshot.quitId)],
      );
      if (deletedAt != null) {
        await _db.customUpdate(
          'UPDATE quit_rewards SET deleted_at = NULL WHERE quit_id = ? '
          'AND deleted_at = ?',
          variables: [
            Variable.withString(snapshot.quitId),
            Variable.withInt(deletedAt),
          ],
        );
      }
      for (final e in snapshot.events) {
        await _db.customInsert(
          'INSERT OR IGNORE INTO quit_events (id, quit_id, kind, '
          'happened_at, trigger_name, trigger_note, mood_before, '
          'lesson, money_spent, minutes_spent, created_at) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
          variables: [
            Variable.withString(e['id']! as String),
            Variable.withString(e['quit_id']! as String),
            Variable.withString(e['kind']! as String),
            Variable.withInt(e['happened_at']! as int),
            Variable<String>(e['trigger_name'] as String?),
            Variable<String>(e['trigger_note'] as String?),
            Variable<int>(e['mood_before'] as int?),
            Variable<String>(e['lesson'] as String?),
            Variable<double>((e['money_spent'] as num?)?.toDouble()),
            Variable<int>(e['minutes_spent'] as int?),
            Variable.withInt(e['created_at']! as int),
          ],
        );
      }
      for (final log in snapshot.screenLogs) {
        await _db.customInsert(
          'INSERT OR IGNORE INTO quit_screen_logs (id, quit_id, '
          'day_epoch, phone_minutes, social_minutes, opens, '
          'created_at) VALUES (?, ?, ?, ?, ?, ?, ?)',
          variables: [
            Variable.withString(log['id']! as String),
            Variable.withString(log['quit_id']! as String),
            Variable.withInt(log['day_epoch']! as int),
            Variable.withInt(log['phone_minutes']! as int),
            Variable.withInt(log['social_minutes']! as int),
            Variable.withInt(log['opens']! as int),
            Variable.withInt(log['created_at']! as int),
          ],
        );
      }
    });
  }

  /// Hard-deletes ALL quit data (module wipe, two-step confirmed in
  /// the UI). Also clears the PIN and the template-seed flag, so a
  /// fresh start is truly fresh. Other modules are untouched.
  Future<void> deleteAllQuitData() async {
    await _db.transaction(() async {
      await _db.customUpdate('DELETE FROM quit_screen_logs');
      await _db.customUpdate('DELETE FROM quit_events');
      await _db.customUpdate('DELETE FROM quit_rewards');
      await _db.customUpdate('DELETE FROM quit_habits');
      for (final key in [
        keyPinHash,
        keyPinSalt,
        keyPinFailures,
        keyPinLockUntil,
        keyTemplatesSeeded,
      ]) {
        await _deleteSetting(key);
      }
    });
  }

  // ---------- Events (slips, urges, notes) ----------

  Future<QuitEvent> recordEvent({
    required String quitId,
    required String kind,
    DateTime? happenedAt,
    String? trigger,
    String? triggerNote,
    int? moodBefore,
    String? lesson,
    double? moneySpent,
    int? minutesSpent,
  }) async {
    if (kind != 'slip' && kind != 'urge' && kind != 'note') {
      throw ArgumentError('rmQuitEventKindInvalid');
    }
    if (trigger != null &&
        trigger.isNotEmpty &&
        !quitTriggers.contains(trigger)) {
      throw ArgumentError('rmQuitTriggerInvalid');
    }
    if (moodBefore != null && (moodBefore < 1 || moodBefore > 5)) {
      throw ArgumentError('rmMoodRange');
    }
    final now = DateTime.now();
    final event = QuitEvent(
      id: newLocalId(),
      quitId: quitId,
      kind: kind,
      happenedAt: happenedAt ?? now,
      trigger: trigger,
      triggerNote: triggerNote?.trim(),
      moodBefore: moodBefore,
      lesson: lesson?.trim(),
      moneySpent: moneySpent,
      minutesSpent: minutesSpent,
      createdAt: now,
    );
    await _db.customInsert(
      'INSERT INTO quit_events (id, quit_id, kind, happened_at, '
      'trigger_name, trigger_note, mood_before, lesson, money_spent, '
      'minutes_spent, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, '
      '?, ?, ?)',
      variables: [
        Variable.withString(event.id),
        Variable.withString(event.quitId),
        Variable.withString(event.kind),
        Variable.withInt(event.happenedAt.millisecondsSinceEpoch),
        Variable<String>(event.trigger),
        Variable<String>(event.triggerNote),
        Variable<int>(event.moodBefore),
        Variable<String>(event.lesson),
        Variable<double>(event.moneySpent),
        Variable<int>(event.minutesSpent),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
    return event;
  }

  Future<List<QuitEvent>> listEvents(String quitId) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM quit_events WHERE quit_id = ? '
          'ORDER BY happened_at DESC',
          variables: [Variable.withString(quitId)],
        )
        .get();
    return rows.map(_eventFromRow).toList();
  }

  Future<List<DateTime>> slipTimes(String quitId) async {
    final rows = await _db
        .customSelect(
          "SELECT happened_at FROM quit_events WHERE quit_id = ? "
          "AND kind = 'slip' ORDER BY happened_at ASC",
          variables: [Variable.withString(quitId)],
        )
        .get();
    return rows
        .map(
          (r) =>
              DateTime.fromMillisecondsSinceEpoch(r.read<int>('happened_at')),
        )
        .toList();
  }

  Future<List<QuitEvent>> listSlips(String quitId) async {
    // SQL-side filter (P2): was listEvents() + an in-memory .where.
    final rows = await _db
        .customSelect(
          "SELECT * FROM quit_events WHERE quit_id = ? "
          "AND kind = 'slip' ORDER BY happened_at DESC",
          variables: [Variable.withString(quitId)],
        )
        .get();
    return rows.map(_eventFromRow).toList();
  }

  // ---------- Stats & analysis ----------

  Future<QuitStats> statsFor(QuitHabit quit, DateTime now) async {
    final slips = await slipTimes(quit.id);
    final events = await listEvents(quit.id);
    final current = currentStreak(quit.startAt, slips, now);
    final start = streakStart(quit.startAt, slips);
    final reached = reachedMilestones(current, start, now);
    return QuitStats(
      quit: quit,
      current: current,
      best: bestStreak(quit.startAt, slips, now),
      moneySavedNow: moneySaved(current, quit.costPerDay),
      timeSavedMinutesNow: timeSavedMinutes(current, quit.minutesPerDay),
      reached: reached,
      next: nextMilestone(current),
      slipCount: slips.length,
      urgeCount: events.where((e) => e.isUrge).length,
    );
  }

  Future<List<QuitStats>> allStats(DateTime now) async {
    // Independent per-quit stats run together (P2 N+1: was one
    // sequential slipTimes + listEvents pair per quit).
    final quits = await listQuits();
    return Future.wait(quits.map((q) => statsFor(q, now)));
  }

  /// Trigger-pattern summary for one quit, or null when fewer than
  /// 3 slips exist (honest «not enough data»).
  Future<TriggerSummary?> triggerSummary(String quitId) async {
    final slips = await listSlips(quitId);
    return analyzeTriggers(
      slips
          .map(
            (s) => SlipInput(
              happenedAt: s.happenedAt,
              trigger: s.trigger,
              moodBefore: s.moodBefore,
            ),
          )
          .toList(),
    );
  }

  // ---------- Rewards ----------

  Future<List<QuitReward>> listRewards(String quitId) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM quit_rewards WHERE quit_id = ? '
          'AND deleted_at IS NULL ORDER BY created_at ASC',
          variables: [Variable.withString(quitId)],
        )
        .get();
    return rows.map(_rewardFromRow).toList();
  }

  Future<QuitReward> addReward({
    required String quitId,
    required String title,
    required double cost,
  }) async {
    if (title.trim().isEmpty) {
      throw ArgumentError('rmRewardTitleEmpty');
    }
    if (cost <= 0) throw ArgumentError('rmRewardCostPositive');
    final now = DateTime.now();
    final reward = QuitReward(
      id: newLocalId(),
      quitId: quitId,
      title: title.trim(),
      cost: cost,
      createdAt: now,
    );
    await _db.customInsert(
      'INSERT INTO quit_rewards (id, quit_id, title, cost, '
      'purchased_at, created_at, deleted_at) '
      'VALUES (?, ?, ?, ?, NULL, ?, NULL)',
      variables: [
        Variable.withString(reward.id),
        Variable.withString(reward.quitId),
        Variable.withString(reward.title),
        Variable.withReal(reward.cost),
        Variable.withInt(now.millisecondsSinceEpoch),
      ],
    );
    return reward;
  }

  Future<void> purchaseReward(String rewardId) async {
    await _db.customUpdate(
      'UPDATE quit_rewards SET purchased_at = ? WHERE id = ? '
      'AND deleted_at IS NULL',
      variables: [
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(rewardId),
      ],
    );
  }

  Future<void> deleteReward(String rewardId) async {
    await _db.customUpdate(
      'UPDATE quit_rewards SET deleted_at = ? WHERE id = ?',
      variables: [
        Variable.withInt(DateTime.now().millisecondsSinceEpoch),
        Variable.withString(rewardId),
      ],
    );
  }

  /// Undo for [deleteReward]: the exact same reward row comes
  /// back, purchased state included.
  Future<void> restoreReward(String rewardId) async {
    await _db.customUpdate(
      'UPDATE quit_rewards SET deleted_at = NULL WHERE id = ?',
      variables: [Variable.withString(rewardId)],
    );
  }

  // ---------- Screen-time logs (manual) ----------

  /// Logs one day of manual screen time for a screen-type quit.
  /// Re-logging the same day replaces the values (the user corrects
  /// their own estimate, they do not stack). One atomic upsert on
  /// the UNIQUE(quit_id, day_epoch) key (B-04): the old
  /// read-then-insert-or-update could race two writers into a
  /// duplicate row.
  Future<void> logScreen({
    required String quitId,
    required DateTime day,
    required int phoneMinutes,
    required int socialMinutes,
    required int opens,
  }) async {
    if (phoneMinutes < 0 || socialMinutes < 0 || opens < 0) {
      throw ArgumentError('rmUsageNegative');
    }
    final epoch = dayEpoch(day);
    final now = DateTime.now().millisecondsSinceEpoch;
    await _db.customInsert(
      'INSERT INTO quit_screen_logs (id, quit_id, day_epoch, '
      'phone_minutes, social_minutes, opens, created_at) '
      'VALUES (?, ?, ?, ?, ?, ?, ?) ON CONFLICT(quit_id, day_epoch) '
      'DO UPDATE SET phone_minutes = excluded.phone_minutes, '
      'social_minutes = excluded.social_minutes, '
      'opens = excluded.opens',
      variables: [
        Variable.withString(newLocalId()),
        Variable.withString(quitId),
        Variable.withInt(epoch),
        Variable.withInt(phoneMinutes),
        Variable.withInt(socialMinutes),
        Variable.withInt(opens),
        Variable.withInt(now),
      ],
    );
  }

  Future<List<ScreenLog>> listScreenLogs(
    String quitId, {
    int? sinceDayEpoch,
  }) async {
    final rows = await _db
        .customSelect(
          'SELECT * FROM quit_screen_logs WHERE quit_id = ? '
          '${sinceDayEpoch == null ? '' : 'AND day_epoch >= ? '}'
          'ORDER BY day_epoch DESC',
          variables: [
            Variable.withString(quitId),
            if (sinceDayEpoch != null) Variable.withInt(sinceDayEpoch),
          ],
        )
        .get();
    return rows.map(_screenLogFromRow).toList();
  }

  /// Screen totals for the last 7 days (today included).
  Future<({int phoneMinutes, int socialMinutes, int opens, int days})>
  screenTotalsLast7(String quitId, DateTime now) async {
    final logs = await listScreenLogs(quitId, sinceDayEpoch: dayEpoch(now) - 6);
    return screenTotals(logs.map((l) => l.toInput()).toList());
  }

  /// Weekly quit counts for the coach report: slips, resisted
  /// urges and milestones reached in the last 7 days (today
  /// included). All from real events. Per-quit work runs together
  /// (P2), and each quit's events are read once — the old code read
  /// them twice (listEvents + statsFor's own slipTimes/listEvents).
  Future<({int slips, int urges, int milestones})> weeklyQuitCounts(
    DateTime now,
  ) async {
    final weekStart = dayEpoch(now) - 6;
    final perQuit = await Future.wait(
      (await listQuits()).map((q) async {
        final events = await listEvents(q.id);
        var slips = 0;
        var urges = 0;
        // All slips drive the streak (a pre-week slip still resets
        // it); only this week's slips/urges are counted.
        final slipTimesList = <DateTime>[];
        for (final e in events) {
          if (e.isSlip) slipTimesList.add(e.happenedAt);
          if (dayEpoch(e.happenedAt) < weekStart) continue;
          if (e.isSlip) slips++;
          if (e.isUrge) urges++;
        }
        final current = currentStreak(q.startAt, slipTimesList, now);
        final start = streakStart(q.startAt, slipTimesList);
        final milestones = reachedMilestones(
          current,
          start,
          now,
        ).where((r) => dayEpoch(r.reachedAt) >= weekStart).length;
        return (slips: slips, urges: urges, milestones: milestones);
      }),
    );
    var slips = 0;
    var urges = 0;
    var milestones = 0;
    for (final c in perQuit) {
      slips += c.slips;
      urges += c.urges;
      milestones += c.milestones;
    }
    return (slips: slips, urges: urges, milestones: milestones);
  }

  // ---------- Coach inputs ----------

  /// Everything the coach rules need, built from real data.
  /// Per-quit inputs are independent, so they build together
  /// (P2: was sequential slipTimes + listEvents + screen-log
  /// reads per quit).
  Future<List<CoachQuitInput>> quitCoachInputs(DateTime now) async {
    final quits = await listQuits();
    final today = dayEpoch(now);
    return Future.wait(quits.map((q) => _coachInputFor(q, now, today)));
  }

  Future<CoachQuitInput> _coachInputFor(
    QuitHabit q,
    DateTime now,
    int today,
  ) async {
    final slips = await slipTimes(q.id);
    final events = await listEvents(q.id);
    final current = currentStreak(q.startAt, slips, now);
    final start = streakStart(q.startAt, slips);
    final reached = reachedMilestones(current, start, now);
    final urgesToday = events.where(
      (e) => e.isUrge && dayEpoch(e.happenedAt) == today,
    );
    final urgeDays = <int>{};
    for (final e in events) {
      if (e.isUrge) urgeDays.add(dayEpoch(e.happenedAt));
    }
    final lastSlip = slips.isEmpty ? null : slips.last;
    final logs = await listScreenLogs(q.id, sinceDayEpoch: today);
    String? habitTitle;
    if (q.replacementHabitId != null) {
      final rows = await _db
          .customSelect(
            'SELECT title FROM habits WHERE id = ? AND deleted_at IS NULL',
            variables: [Variable.withString(q.replacementHabitId!)],
          )
          .get();
      if (rows.isNotEmpty) habitTitle = rows.first.read<String>('title');
    }
    String? pathTitle;
    if (q.replacementPathId != null) {
      final rows = await _db
          .customSelect(
            'SELECT title FROM learning_paths WHERE id = ? '
            'AND deleted_at IS NULL',
            variables: [Variable.withString(q.replacementPathId!)],
          )
          .get();
      if (rows.isNotEmpty) pathTitle = rows.first.read<String>('title');
    }
    return CoachQuitInput(
      id: q.id,
      title: q.title,
      displayName: q.displayName,
      type: q.type,
      startAt: q.startAt,
      lastSlipAt: lastSlip,
      currentStreak: current,
      bestStreak: bestStreak(q.startAt, slips, now),
      lastReachedMilestone: reached.isEmpty ? null : reached.last,
      urgesToday: urgesToday.length,
      urgeDaysLast3: urgeDays.where((d) => d >= today - 2).toSet(),
      screenMinutesToday: logs.isEmpty ? 0 : logs.first.socialMinutes,
      screenCapMinutes: q.dailyCapMinutes,
      replacementHabitTitle: habitTitle,
      replacementPathTitle: pathTitle,
    );
  }

  // ---------- Starter templates ----------

  /// Seeds the three editable starter templates once (approved
  /// defaults): porn, masturbation, phone+social. Fresh start dates
  /// (now — the user edits them), zero cost/time until the user
  /// enters real numbers. Returns the created quits, or empty when
  /// already seeded.
  Future<List<QuitHabit>> ensureQuitTemplates() async {
    final seeded = await _setting(keyTemplatesSeeded);
    if (seeded != null) return const [];
    final strings = await _quitStrings();
    // One transaction (B-04): three template inserts + the flag
    // succeed or fail together — a half-seeded module must never
    // be marked as seeded.
    return _db.transaction(() async {
      final created = <QuitHabit>[];
      created.add(
        await createQuit(
          title: strings.rmQuitTemplatePorn,
          type: QuitType.behavioral,
          isTemplate: true,
        ),
      );
      created.add(
        await createQuit(
          title: strings.rmQuitTemplateMasturbation,
          type: QuitType.behavioral,
          isTemplate: true,
        ),
      );
      created.add(
        await createQuit(
          title: strings.rmQuitTemplatePhoneSocial,
          type: QuitType.screen,
          dailyCapMinutes: 60,
          isTemplate: true,
        ),
      );
      await _setSetting(keyTemplatesSeeded, '1');
      return created;
    });
  }
}
