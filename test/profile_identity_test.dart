import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/app_theme.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/data/database/backup_service.dart';
import 'package:personal_life_os/features/profile/avatar_crop_page.dart';
import 'package:personal_life_os/features/profile/profile_identity.dart';
import 'package:personal_life_os/features/profile/profile_page.dart';
import 'package:personal_life_os/features/profile/profile_repository.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:shared_preferences/shared_preferences.dart';

Uint8List _sampleJpeg({int width = 800, int height = 600}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(90, 140, 90));
  img.fillCircle(
    image,
    x: width ~/ 2,
    y: height ~/ 2,
    radius: height ~/ 4,
    color: img.ColorRgb8(240, 220, 180),
  );
  return img.encodeJpg(image, quality: 90);
}

Future<void> _loadFonts() async {
  for (final family in ['Pinar', 'Leila']) {
    final loader = FontLoader(family);
    var added = false;
    for (final path in [
      'assets/fonts/Pinar-Regular.ttf',
      'assets/fonts/Pinar-Medium.ttf',
      'assets/fonts/Pinar-SemiBold.ttf',
      'assets/fonts/Pinar-Bold.ttf',
      'assets/fonts/Leila-Light.ttf',
      'assets/fonts/Leila-Regular.ttf',
    ]) {
      if (!path.contains(family)) continue;
      final file = File(path);
      if (file.existsSync()) {
        loader.addFont(
          file.readAsBytes().then((bytes) => ByteData.sublistView(bytes)),
        );
        added = true;
      }
    }
    if (added) await loader.load();
  }
}

void main() {
  group('JalaliBirthdate', () {
    test('valid date, label and age', () {
      const birth = JalaliBirthdate(1370, 5, 12);
      expect(birth.isValidBirthdate(today: Jalali(1404, 9, 24)), isTrue);
      expect(birth.label, '۱۲ مرداد ۱۳۷۰');
      expect(birth.ageOn(today: Jalali(1404, 9, 24)), 34);
      expect(birth.ageOn(today: Jalali(1404, 5, 11)), 33);
      expect(birth.ageOn(today: Jalali(1404, 5, 12)), 34);
    });

    test('Esfand leap years and invalid days', () {
      // 1403 is a Jalali leap year (Esfand 30), 1404 is not.
      expect(JalaliBirthdate.daysInMonth(1403, 12), 30);
      expect(JalaliBirthdate.daysInMonth(1404, 12), 29);
      expect(const JalaliBirthdate(1403, 12, 30).isValidDate, isTrue);
      expect(const JalaliBirthdate(1404, 12, 30).isValidDate, isFalse);
      expect(const JalaliBirthdate(1370, 7, 31).isValidDate, isFalse);
    });

    test('future and out-of-range birthdates are rejected', () {
      final today = Jalali(1404, 9, 24);
      expect(
        const JalaliBirthdate(1404, 9, 25).isValidBirthdate(today: today),
        isFalse,
      );
      expect(
        const JalaliBirthdate(1404, 9, 24).isValidBirthdate(today: today),
        isTrue,
      );
      expect(
        const JalaliBirthdate(1299, 1, 1).isValidBirthdate(today: today),
        isFalse,
      );
    });

    test('storage round-trip, garbage rejected', () {
      const birth = JalaliBirthdate(1370, 5, 12);
      expect(JalaliBirthdate.fromStorage(birth.storageValue), birth);
      expect(JalaliBirthdate.fromStorage(null), isNull);
      expect(JalaliBirthdate.fromStorage(''), isNull);
      expect(JalaliBirthdate.fromStorage('1370-13-40'), isNull);
      expect(JalaliBirthdate.fromStorage('junk'), isNull);
    });
  });

  group('avatar crop math + encode', () {
    test('source rect follows pan and zoom', () {
      // 800×600 in a 300 viewport: cover scale 0.5, centred
      // offset (-50, 0) → source x=100, side=600.
      final rect = avatarCropSourceRect(
        imageSize: const Size(800, 600),
        viewportSide: 300,
        scale: 0.5,
        offset: const Offset(-50, 0),
      );
      expect(rect, const Rect.fromLTWH(100, 0, 600, 600));
      // Zoomed 2× (scale 1.0), panned to the right edge.
      final zoomed = avatarCropSourceRect(
        imageSize: const Size(800, 600),
        viewportSide: 300,
        scale: 1.0,
        offset: const Offset(-500, -300),
      );
      expect(zoomed, const Rect.fromLTWH(500, 300, 300, 300));
    });

    test('offset clamps so the circle is always covered', () {
      final clamped = clampAvatarCropOffset(
        imageSize: const Size(800, 600),
        viewportSide: 300,
        scale: 0.5,
        offset: const Offset(40, -999),
      );
      expect(clamped, const Offset(0, 0));
    });

    test('encodeAvatarJpeg squares, caps at 512, rejects junk', () {
      final jpeg = encodeAvatarJpeg(_sampleJpeg());
      expect(jpeg, isNotNull);
      final decoded = img.decodeJpg(jpeg!);
      expect(decoded!.width, 512);
      expect(decoded.height, 512);
      expect(encodeAvatarJpeg(Uint8List.fromList([1, 2, 3])), isNull);
    });
  });

  group('ProfileIdentityRepository', () {
    late AppDatabase db;
    late ProfileIdentityRepository repo;

    setUp(() async {
      db = AppDatabase.forTesting(NativeDatabase.memory());
      await db.ensureReady();
      repo = ProfileIdentityRepository(db);
    });
    tearDown(() => db.close());

    test('save/load round-trip and clear', () async {
      final avatar = encodeAvatarJpeg(_sampleJpeg(width: 200, height: 200));
      await repo.save(
        ProfileIdentity(
          bio: 'باغبانِ باغ خودم',
          birthdate: const JalaliBirthdate(1370, 5, 12),
          gender: ProfileGender.male,
          avatarJpegBytes: avatar,
        ),
      );
      final loaded = await repo.load();
      expect(loaded.bio, 'باغبانِ باغ خودم');
      expect(loaded.birthdate, const JalaliBirthdate(1370, 5, 12));
      expect(loaded.gender, ProfileGender.male);
      expect(loaded.avatarJpegBytes, avatar);

      await repo.save(const ProfileIdentity());
      final cleared = await repo.load();
      expect(cleared.bio, isEmpty);
      expect(cleared.birthdate, isNull);
      expect(cleared.gender, ProfileGender.unspecified);
      expect(cleared.hasCustomAvatar, isFalse);
    });

    test('identity rides the encrypted backup (settings table)', () async {
      await repo.save(
        const ProfileIdentity(
          bio: 'سلام',
          birthdate: JalaliBirthdate(1370, 5, 12),
        ),
      );
      final data = await BackupService(db).exportData();
      final settings = {
        for (final row in data['settings']!) row['key']: row['value'],
      };
      expect(settings[ProfileIdentityRepository.keyBio], 'سلام');
      expect(settings[ProfileIdentityRepository.keyBirthdate], '1370-5-12');
    });
  });

  group('edit profile page', () {
    setUpAll(_loadFonts);

    Future<AppDatabase> pumpEdit(
      WidgetTester tester, {
      required bool dark,
    }) async {
      SharedPreferences.setMockInitialValues({'onboarding_seen': true});
      final prefs = await SharedPreferences.getInstance();
      final db = AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(db.close);
      await db.ensureReady();
      await ProfileRepository(db).save(
        const LocalProfile(
          id: LocalProfile.localId,
          displayName: 'محمدرضا',
          wakeTime: TimeOfDay(hour: 7, minute: 0),
          sleepTime: TimeOfDay(hour: 23, minute: 0),
        ),
      );
      await ProfileIdentityRepository(db).save(
        ProfileIdentity(
          bio: 'باغبانِ باغ خودم؛ هر روز یه قدم کوچیک.',
          birthdate: const JalaliBirthdate(1370, 5, 12),
          gender: ProfileGender.male,
          avatarJpegBytes: encodeAvatarJpeg(
            _sampleJpeg(width: 256, height: 256),
          ),
        ),
      );
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            settingsRepositoryProvider.overrideWithValue(
              SettingsRepository(prefs),
            ),
            appDatabaseProvider.overrideWithValue(db),
          ],
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: const Locale('fa', 'IR'),
            theme: dark ? AppTheme.dark : AppTheme.light,
            home: const GardenEffectsScope(
              reduceMotion: true,
              performanceMode: PerformanceMode.on,
              particlesEnabled: false,
              child: Directionality(
                textDirection: TextDirection.rtl,
                child: ProfilePage(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      // Let the avatar JPEG actually decode for the golden.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 350)),
      );
      await tester.pump();
      return db;
    }

    for (final dark in [false, true]) {
      final mode = dark ? 'dark' : 'light';
      testWidgets('edit profile golden $mode', (tester) async {
        await pumpEdit(tester, dark: dark);
        expect(find.text('ویرایش پروفایل'), findsWidgets);
        expect(find.text('تغییر عکس پروفایل'), findsOneWidget);
        expect(find.text('۱۲ مرداد ۱۳۷۰'), findsOneWidget);
        expect(find.text('مرد'), findsOneWidget);
        await expectLater(
          find.byType(ProfilePage),
          matchesGoldenFile('goldens/edit_profile_$mode.png'),
        );
      });
    }

    testWidgets('photo sheet offers camera, gallery, remove', (tester) async {
      await pumpEdit(tester, dark: true);
      await tester.tap(find.text('تغییر عکس پروفایل'));
      await tester.pumpAndSettle();
      expect(find.text('عکس بگیر'), findsOneWidget);
      expect(find.text('از گالری انتخاب کن'), findsOneWidget);
      expect(find.text('حذف عکس فعلی'), findsOneWidget);
    });

    testWidgets('birthdate picker opens with Jalali wheels', (tester) async {
      await pumpEdit(tester, dark: true);
      await tester.tap(find.text('۱۲ مرداد ۱۳۷۰'));
      await tester.pumpAndSettle();
      expect(find.text('تاریخ تولدت'), findsOneWidget);
      expect(find.text('ثبت تاریخ تولد'), findsOneWidget);
      expect(find.textContaining('ساله'), findsOneWidget);
    });

    testWidgets('save persists name, bio, birthdate, gender', (tester) async {
      final db = await pumpEdit(tester, dark: false);
      await tester.enterText(
        find.widgetWithText(TextField, 'محمدرضا'),
        'محمدرضای باغبان',
      );
      await tester.scrollUntilVisible(
        find.text('ذخیره'),
        300,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('ذخیره').first);
      await tester.pumpAndSettle();
      final profile = await ProfileRepository(db).load();
      expect(profile.displayName, 'محمدرضای باغبان');
      final identity = await ProfileIdentityRepository(db).load();
      expect(identity.bio, 'باغبانِ باغ خودم؛ هر روز یه قدم کوچیک.');
      expect(identity.birthdate, const JalaliBirthdate(1370, 5, 12));
      expect(identity.gender, ProfileGender.male);
      expect(identity.hasCustomAvatar, isTrue);
    });
  });
}
