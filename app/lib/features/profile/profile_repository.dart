import 'package:drift/drift.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database/app_database.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// The single local profile. Stored only in the on-device SQLite database;
/// nothing is ever sent to a server (Phase 1 is local-only).
class LocalProfile {
  const LocalProfile({
    required this.id,
    required this.displayName,
    required this.wakeTime,
    required this.sleepTime,
  });

  final String id;
  final String displayName;
  final TimeOfDay wakeTime;
  final TimeOfDay sleepTime;

  static const String localId = 'local-profile';

  factory LocalProfile.fromRow(Profile row) {
    return LocalProfile(
      id: row.id,
      displayName: row.displayName,
      wakeTime: parseHHmm(row.wakeTime),
      sleepTime: parseHHmm(row.sleepTime),
    );
  }

  factory LocalProfile.empty() => const LocalProfile(
    id: localId,
    displayName: '',
    wakeTime: TimeOfDay(hour: 7, minute: 0),
    sleepTime: TimeOfDay(hour: 23, minute: 0),
  );

  ProfilesCompanion toCompanion({required int createdAt}) {
    final now = DateTime.now().millisecondsSinceEpoch;
    return ProfilesCompanion(
      id: Value(id),
      displayName: Value(displayName),
      wakeTime: Value(formatHHmm(wakeTime)),
      sleepTime: Value(formatHHmm(sleepTime)),
      createdAt: Value(createdAt),
      updatedAt: Value(now),
    );
  }
}

String formatHHmm(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:'
    '${t.minute.toString().padLeft(2, '0')}';

TimeOfDay parseHHmm(String value) {
  final parts = value.split(':');
  if (parts.length != 2) return const TimeOfDay(hour: 7, minute: 0);
  final h = int.tryParse(parts[0]) ?? 7;
  final m = int.tryParse(parts[1]) ?? 0;
  return TimeOfDay(hour: h.clamp(0, 23), minute: m.clamp(0, 59));
}

/// Returns a Persian error message, or null when the profile is valid.
String? validateProfile(
  String displayName,
  TimeOfDay wake,
  TimeOfDay sleep, [
  AppStrings s = const AppStrings(AppLanguage.fa),
]) {
  if (displayName.trim().isEmpty) return s.smNameCannotBeEmpty;
  if (wake.hour == sleep.hour && wake.minute == sleep.minute) {
    return s.smWakeAndSleepTimesCannotBeThe;
  }
  return null;
}

class ProfileRepository {
  ProfileRepository(this._db);

  final AppDatabase _db;

  Future<LocalProfile> load() async {
    final row = await _db.getLocalProfile();
    return row == null ? LocalProfile.empty() : LocalProfile.fromRow(row);
  }

  Future<void> save(LocalProfile profile) async {
    final existing = await _db.getLocalProfile();
    final createdAt =
        existing?.createdAt ?? DateTime.now().millisecondsSinceEpoch;
    await _db.upsertProfile(profile.toCompanion(createdAt: createdAt));
  }
}

/// The local profile row for display surfaces (profile
/// header, shell sidebar). Invalidate after an edit-profile
/// save or a silent restore.
final localProfileProvider = FutureProvider<LocalProfile>(
  (ref) => ProfileRepository(ref.watch(appDatabaseProvider)).load(),
);
