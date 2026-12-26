import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' show Variable;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:shamsi_date/shamsi_date.dart';

import '../../core/design_system/garden_icons.dart';
import '../../core/google_account/google_account.dart';
import '../../core/theme/garden_tokens.dart';
import '../../core/time/jalali.dart';
import '../../data/database/app_database.dart';
import '../../core/l10n/app_locale.dart';
import '../../core/l10n/strings_shell_misc.dart';

/// Extended profile identity — the big-app edit-profile fields
/// (owner order 2026-12-15).
///
/// Pattern (sources read 2026-12-15): Instagram edit profile =
/// photo, name, bio (150 chars), gender + birthday kept
/// private (help.instagram.com); Spotify = display name +
/// photo in Edit Profile, gender/date of birth in account
/// settings (support.spotify.com, newsroom.spotify.com);
/// YouTube/Google = name, picture (upload → crop), birthday
/// and gender as private personal info, initials when no
/// photo (support.google.com/accounts, /youtube). Here the
/// same tasteful minimum, all optional except the name:
/// photo, name, bio, Jalali birthdate, gender.
///
/// Storage: the name stays in the `profiles` row (existing
/// [LocalProfile]); the extended fields live as `profile.*`
/// rows in the `settings` table. That table is already in
/// the encrypted backup + silent Drive sync
/// (backup_service.dart `backupTables`), so the whole
/// identity — avatar included — travels with the backup
/// with no schema migration and no backup-format change.
/// The avatar is stored as a 512×512 JPEG (base64), cropped
/// in-app; a typical photo lands at 30–80 KB.
enum ProfileGender {
  unspecified(''),
  female('female'),
  male('male'),
  preferNotToSay('prefer_not_to_say');

  const ProfileGender(this.storageValue);

  final String storageValue;

  String get label => labelFor(const AppStrings(AppLanguage.fa));

  String labelFor(AppStrings s) => switch (this) {
    ProfileGender.unspecified => s.notRecorded,
    ProfileGender.female => s.smFemale,
    ProfileGender.male => s.smMale,
    ProfileGender.preferNotToSay => s.smPreferNotToSay,
  };

  static ProfileGender fromStorage(String? value) => values.firstWhere(
    (g) => g.storageValue == value,
    orElse: () => ProfileGender.unspecified,
  );
}

/// A Jalali birthdate. Private personal info (never shown on
/// the profile header), exactly like Instagram/Google.
class JalaliBirthdate {
  const JalaliBirthdate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  static const int minYear = 1300;

  /// Days in [month] of [year] (Esfand 29/30 by leap year).
  static int daysInMonth(int year, int month) =>
      Jalali(year, month, 1).monthLength;

  bool get isValidDate =>
      month >= 1 && month <= 12 && day >= 1 && day <= daysInMonth(year, month);

  /// Valid as a birthdate: a real Jalali date, not in the
  /// future, within a sane human range.
  bool isValidBirthdate({Jalali? today}) {
    if (!isValidDate || year < minYear) return false;
    final now = today ?? Jalali.now();
    if (year != now.year) return year < now.year;
    if (month != now.month) return month < now.month;
    return day <= now.day;
  }

  /// Whole years old on [today] (Jalali reckoning).
  int ageOn({Jalali? today}) {
    final now = today ?? Jalali.now();
    var age = now.year - year;
    if (now.month < month || (now.month == month && now.day < day)) {
      age--;
    }
    return age;
  }

  /// «۱۲ مرداد ۱۳۷۰» — Persian digits, like everywhere else.
  String get label => formatJalali(Jalali(year, month, day).toDateTime());

  String labelFor(AppStrings s) =>
      s.smDate(Jalali(year, month, day).toDateTime());

  String get storageValue => '$year-$month-$day';

  static JalaliBirthdate? fromStorage(String? value) {
    if (value == null) return null;
    final parts = value.split('-');
    if (parts.length != 3) return null;
    final y = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    final d = int.tryParse(parts[2]);
    if (y == null || m == null || d == null) return null;
    final date = JalaliBirthdate(y, m, d);
    return date.isValidBirthdate() ? date : null;
  }

  @override
  bool operator ==(Object other) =>
      other is JalaliBirthdate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);
}

class ProfileIdentity {
  const ProfileIdentity({
    this.bio = '',
    this.birthdate,
    this.gender = ProfileGender.unspecified,
    this.avatarJpegBytes,
  });

  static const int maxBioLength = 150;
  static const int maxNameLength = 40;

  final String bio;
  final JalaliBirthdate? birthdate;
  final ProfileGender gender;

  /// The user's own cropped avatar photo (512×512 JPEG), or
  /// null to fall back to the Google photo / placeholder.
  final Uint8List? avatarJpegBytes;

  bool get hasCustomAvatar =>
      avatarJpegBytes != null && avatarJpegBytes!.isNotEmpty;

  ProfileIdentity copyWith({
    String? bio,
    JalaliBirthdate? birthdate,
    bool clearBirthdate = false,
    ProfileGender? gender,
    Uint8List? avatarJpegBytes,
    bool clearAvatar = false,
  }) => ProfileIdentity(
    bio: bio ?? this.bio,
    birthdate: clearBirthdate ? null : (birthdate ?? this.birthdate),
    gender: gender ?? this.gender,
    avatarJpegBytes: clearAvatar
        ? null
        : (avatarJpegBytes ?? this.avatarJpegBytes),
  );

  @override
  bool operator ==(Object other) =>
      other is ProfileIdentity &&
      other.bio == bio &&
      other.birthdate == birthdate &&
      other.gender == gender &&
      _bytesEqual(other.avatarJpegBytes, avatarJpegBytes);

  @override
  int get hashCode => Object.hash(
    bio,
    birthdate,
    gender,
    avatarJpegBytes == null ? null : Object.hashAll(avatarJpegBytes!),
  );

  static bool _bytesEqual(Uint8List? a, Uint8List? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null || a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

/// Encodes the crop result as the stored avatar: square,
/// at most 512×512, JPEG quality 85. Returns null when the
/// bytes are not a decodable image.
Uint8List? encodeAvatarJpeg(Uint8List sourceBytes) {
  final decoded = img.decodeImage(sourceBytes);
  if (decoded == null) return null;
  final baked = img.bakeOrientation(decoded);
  final side = baked.width < baked.height ? baked.width : baked.height;
  final square = img.copyCrop(
    baked,
    x: (baked.width - side) ~/ 2,
    y: (baked.height - side) ~/ 2,
    width: side,
    height: side,
  );
  final resized = side > 512
      ? img.copyResize(square, width: 512, height: 512)
      : square;
  return img.encodeJpg(resized, quality: 85);
}

class ProfileIdentityRepository {
  ProfileIdentityRepository(this._db);

  final AppDatabase _db;

  static const String keyBio = 'profile.bio';
  static const String keyBirthdate = 'profile.birthdate_jalali';
  static const String keyGender = 'profile.gender';
  static const String keyAvatar = 'profile.avatar_jpeg_b64';

  Future<String?> _get(String key) async {
    final rows = await _db
        .customSelect(
          'SELECT value FROM settings WHERE key = ?',
          variables: [Variable.withString(key)],
        )
        .get();
    return rows.isEmpty ? null : rows.first.read<String>('value');
  }

  Future<void> _set(String key, String? value) async {
    if (value == null || value.isEmpty) {
      await _db.customStatement('DELETE FROM settings WHERE key = ?', [key]);
      return;
    }
    await _db.customInsert(
      'INSERT OR REPLACE INTO settings (key, value) VALUES (?, ?)',
      variables: [Variable.withString(key), Variable.withString(value)],
    );
  }

  Future<ProfileIdentity> load() async {
    final bio = await _get(keyBio);
    final birthdate = await _get(keyBirthdate);
    final gender = await _get(keyGender);
    final avatar = await _get(keyAvatar);
    Uint8List? avatarBytes;
    if (avatar != null && avatar.isNotEmpty) {
      try {
        avatarBytes = base64Decode(avatar);
      } on FormatException {
        avatarBytes = null; // corrupt value: fall back, never crash
      }
    }
    return ProfileIdentity(
      bio: (bio ?? '').trim(),
      birthdate: JalaliBirthdate.fromStorage(birthdate),
      gender: ProfileGender.fromStorage(gender),
      avatarJpegBytes: avatarBytes,
    );
  }

  Future<void> save(ProfileIdentity identity) async {
    await _set(keyBio, identity.bio.trim());
    await _set(keyBirthdate, identity.birthdate?.storageValue);
    await _set(
      keyGender,
      identity.gender == ProfileGender.unspecified
          ? null
          : identity.gender.storageValue,
    );
    await _set(
      keyAvatar,
      identity.hasCustomAvatar ? base64Encode(identity.avatarJpegBytes!) : null,
    );
  }
}

/// Live identity for the profile header, edit page and the
/// shell sidebar. Loads once from the local database; a
/// silent restore invalidates it (see MyProfilePage).
class ProfileIdentityController extends StateNotifier<ProfileIdentity> {
  ProfileIdentityController(this._repo) : super(const ProfileIdentity()) {
    _load();
  }

  final ProfileIdentityRepository _repo;
  bool _disposed = false;

  Future<void> _load() async {
    try {
      final loaded = await _repo.load();
      if (!_disposed) state = loaded;
    } catch (_) {
      // Identity is decoration over local data; a failed read
      // keeps the honest empty identity, never blocks the page.
    }
  }

  Future<void> save(ProfileIdentity identity) async {
    await _repo.save(identity);
    if (!_disposed) state = identity;
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

final profileIdentityProvider =
    StateNotifierProvider<ProfileIdentityController, ProfileIdentity>(
      (ref) => ProfileIdentityController(
        ProfileIdentityRepository(ref.watch(appDatabaseProvider)),
      ),
    );

/// The one avatar used everywhere (profile header, edit
/// page, desktop sidebar): the user's own photo first, then
/// the Google account photo, then a plain person placeholder.
/// (Phase 2: the visual character fallback was removed; the
/// user's own profile photo is untouched.)
class ProfileAvatar extends ConsumerWidget {
  const ProfileAvatar({super.key, this.size = 64, this.semanticLabel});

  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(appStringsProvider);
    final tokens = context.garden;
    final identity = ref.watch(profileIdentityProvider);
    final account = ref.watch(
      googleAccountControllerProvider.select((s) => s.account),
    );

    Widget child;
    if (identity.hasCustomAvatar) {
      child = Image.memory(
        identity.avatarJpegBytes!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(tokens),
      );
    } else if (account?.photoUrl != null && account!.photoUrl!.isNotEmpty) {
      child = Image.network(
        account.photoUrl!,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _placeholder(tokens),
      );
    } else {
      child = _placeholder(tokens);
    }

    return Semantics(
      image: true,
      label: semanticLabel ?? s.smYourProfilePhoto,
      child: ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: tokens.surfaceSunken,
          ),
          clipBehavior: Clip.antiAlias,
          child: child,
        ),
      ),
    );
  }

  /// Plain placeholder when neither the user's own photo nor
  /// a Google photo exists.
  Widget _placeholder(GardenTokens tokens) {
    return Center(
      // Garden icon set, not Material: one icon language across
      // the app and no icon-font dependency for the placeholder
      // (the hollow-square golden was a missing MaterialIcons
      // font in the test, and this removes that class of bug).
      child: GardenIcon(
        GardenIcons.person,
        size: size * 0.55,
        color: tokens.mutedText,
      ),
    );
  }
}
