import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_life_os/core/google_account/google_account.dart';
import 'package:personal_life_os/core/settings/app_settings.dart';
import 'package:personal_life_os/core/theme/garden_effects.dart';
import 'package:personal_life_os/core/theme/garden_tokens.dart';
import 'package:personal_life_os/data/database/app_database.dart';
import 'package:personal_life_os/data/database/backup_service.dart';
import 'package:personal_life_os/features/character/assistant_avatar.dart';
import 'package:personal_life_os/features/character/character_anchors.dart';
import 'package:personal_life_os/features/character/character_builder_page.dart';
import 'package:personal_life_os/features/character/character_model.dart';
import 'package:personal_life_os/features/character/character_stage.dart';
import 'package:personal_life_os/features/character/character_tts.dart';
import 'package:personal_life_os/features/character/entry_flow.dart';
import 'package:personal_life_os/features/character/tutorial_page.dart';
import 'package:personal_life_os/features/voice_plan/voice_plan_page.dart';
import 'package:shared_preferences/shared_preferences.dart';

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

Widget _harness(
  Widget child, {
  bool dark = false,
  bool reduceMotion = true,
  List<Override> overrides = const [],
}) {
  final tokens = dark ? GardenTokens.dark() : GardenTokens.light();
  return ProviderScope(
    overrides: [
      characterTtsProvider.overrideWithValue(
        const NoopCharacterTts(available: true),
      ),
      _googleOverride(succeed: true),
      ...overrides,
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: tokens.brightness,
        fontFamily: tokens.bodyFontFamily,
        extensions: [tokens],
      ),
      home: GardenEffectsScope(
        reduceMotion: reduceMotion,
        performanceMode: PerformanceMode.on,
        particlesEnabled: false,
        child: Directionality(textDirection: TextDirection.rtl, child: child),
      ),
    ),
  );
}

/// Let real asset decoding finish before a golden capture
/// (fake-async pumps alone can capture an undecoded render).
Future<void> _settleImages(WidgetTester tester) async {
  await tester.runAsync(
    () => Future<void>.delayed(const Duration(milliseconds: 450)),
  );
  await tester.pump(const Duration(milliseconds: 100));
}

void _phone(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(390, 844);
  addTearDown(tester.view.reset);
}

// --- Fakes for Google sign-in -------------------------------------------

class _FakeAuth implements GoogleAuthService {
  _FakeAuth({required this.succeed});

  final bool succeed;

  @override
  bool get configured => true;
  @override
  Future<GoogleAccountInfo?> restoreSession() async => null;
  @override
  Future<GoogleAccountInfo> signIn() async {
    if (!succeed) {
      throw const GoogleAccountException(
        GoogleAccountErrorKind.cancelled,
        'ورود با گوگل لغو شد.',
      );
    }
    return const GoogleAccountInfo(id: '1', email: 'a@b.c');
  }

  @override
  Future<String> driveAccessToken({required bool interactive}) async =>
      throw const GoogleAccountException(
        GoogleAccountErrorKind.unavailable,
        'offline',
      );
  @override
  Future<void> signOut() async {}
}

class _FakeDrive implements DriveBackupStore {
  @override
  Future<List<DriveBackupFile>> list(String t) async => const [];
  @override
  Future<List<DriveBackupFile>> listByName(String t, String n) async =>
      const [];
  @override
  Future<DriveBackupFile> upload(
    String t, {
    required String name,
    required Uint8List bytes,
  }) => throw UnimplementedError();
  @override
  Future<Uint8List> download(String t, String id) => throw UnimplementedError();
  @override
  Future<void> delete(String t, String id) async {}
}

class _FakeData implements GoogleBackupDataSource {
  @override
  Future<int> localItemCount() async => 0;
  @override
  Future<Uint8List> createEncryptedBackup(String p) =>
      throw UnimplementedError();
  @override
  Future<PreparedRestore> prepareRestore(Uint8List b, String p) =>
      throw UnimplementedError();
  @override
  Future<void> restore(PreparedRestore prepared) async {}
}

class _FakeKeys implements GoogleSyncKeyStore {
  @override
  Future<String?> read() async => null;
  @override
  Future<void> write(String key) async {}
  @override
  Future<void> delete() async {}
}

/// A fully customised character (non-canonical colours +
/// accessory) — goldens must show the true 3D render path.
Override _customCharacterOverride() => characterProvider.overrideWith(
  (ref) => CharacterController(
    initial: const CharacterConfig(
      name: 'سبزه',
      skinTone: 3,
      hairStyle: HairStyle.curly,
      hairColor: 6,
      outfit: OutfitStyle.hoodie,
      outfitColor: 5,
      accessory: CharacterAccessory.flower,
      built: true,
    ),
  ),
);

Override _googleOverride({required bool succeed}) =>
    googleAccountControllerProvider.overrideWith(
      (ref) => GoogleAccountController(
        auth: _FakeAuth(succeed: succeed),
        drive: _FakeDrive(),
        data: _FakeData(),
        keyStore: _FakeKeys(),
      ),
    );

void main() {
  _animatedCharacterTests();
  setUpAll(_loadFonts);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    NoopCharacterTts.spoken.clear();
  });

  group('character model', () {
    test('saved headphones accessory falls back to none', () {
      final config = CharacterConfig.fromJson({
        'name': 'رفیق',
        'accessory': 'headphones',
        'built': true,
      });
      expect(config.accessory, CharacterAccessory.none);
      expect(config.name, 'رفیق');
      expect(config.built, isTrue);
    });

    test('saved cap accessory falls back to none', () {
      final config = CharacterConfig.fromJson({
        'name': 'رفیق',
        'accessory': 'cap',
        'built': true,
      });
      expect(config.accessory, CharacterAccessory.none);
      expect(config.name, 'رفیق');
      expect(config.built, isTrue);
    });

    test('saved glasses accessory falls back to none', () {
      final config = CharacterConfig.fromJson({
        'name': 'رفیق',
        'accessory': 'glasses',
        'built': true,
      });
      expect(config.accessory, CharacterAccessory.none);
      expect(config.name, 'رفیق');
      expect(config.built, isTrue);
    });

    test('json roundtrip + default look detection', () {
      const config = CharacterConfig(
        name: 'سبزه',
        skinTone: 4,
        hairStyle: HairStyle.scarf,
        accessory: CharacterAccessory.star,
        built: true,
      );
      expect(CharacterConfig.fromJson(config.toJson()), config);
      expect(const CharacterConfig().isDefaultLook, isTrue);
      expect(config.isDefaultLook, isFalse);
    });

    test('every kind has 3D poses, tint layers, accessories', () {
      const poses = [
        'idle',
        'wave',
        'point',
        'waiting',
        'sigh',
        'celebrate',
        'thinking',
        'pull',
        'listening',
        'hologram',
        'present',
        'thumbs_up',
      ];
      for (final kind in HairStyle.values) {
        final config = CharacterConfig(hairStyle: kind);
        for (final pose in poses) {
          expect(
            File(config.poseAsset(pose)).existsSync(),
            isTrue,
            reason: config.poseAsset(pose),
          );
          for (final region in ['skin', 'hair', 'outfit']) {
            expect(
              File(config.tintAsset(pose, region)).existsSync(),
              isTrue,
              reason: config.tintAsset(pose, region),
            );
          }
        }
      }
      for (final accessory in CharacterAccessory.values) {
        if (accessory.asset != null) {
          expect(File(accessory.asset!).existsSync(), isTrue);
        }
      }
    });

    test('persists through SharedPreferences', () async {
      final controller = CharacterController(initial: const CharacterConfig());
      await controller.save(const CharacterConfig(name: 'رفیق', built: true));
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString(characterConfigKey), contains('رفیق'));
      final reloaded = CharacterController();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(reloaded.state.name, 'رفیق');
      expect(reloaded.state.built, isTrue);
    });
  });

  group('animation state machine', () {
    test('idle escalates to waiting + nudge, interaction resets', () {
      final m = CharacterStateMachine(
        idleNudgeAfter: const Duration(seconds: 5),
      );
      m.entranceDone();
      expect(m.state, CharacterAnimState.idle);
      m.tick(const Duration(seconds: 4));
      expect(m.state, CharacterAnimState.idle);
      expect(m.nudgeDue, isFalse);
      m.tick(const Duration(seconds: 2));
      expect(m.state, CharacterAnimState.waiting);
      expect(m.nudgeDue, isTrue);
      m.interacted();
      expect(m.state, CharacterAnimState.idle);
      expect(m.nudgeDue, isFalse);
    });

    test('point holds, then waits; taps escalate wave->celebrate', () {
      final m = CharacterStateMachine(
        idleNudgeAfter: const Duration(seconds: 3),
      );
      m.stepShown();
      expect(m.state, CharacterAnimState.point);
      m.tick(const Duration(seconds: 4));
      expect(m.state, CharacterAnimState.waiting);
      m.tapped();
      expect(m.state, CharacterAnimState.wave);
      m.tapped();
      m.tapped();
      expect(m.state, CharacterAnimState.celebrate);
      m.tick(const Duration(seconds: 2));
      expect(m.state, CharacterAnimState.idle);
    });

    test('listening/hologram hold until owner changes them', () {
      final m = CharacterStateMachine();
      m.listeningStarted();
      m.tick(const Duration(minutes: 1));
      expect(m.state, CharacterAnimState.listening);
      m.workingStarted();
      m.tick(const Duration(minutes: 1));
      expect(m.state, CharacterAnimState.hologram);
      m.presenting();
      expect(m.state, CharacterAnimState.present);
    });
  });

  group('entry decision', () {
    test('existing and signed-in users skip to app', () {
      expect(
        resolveEntry(onboardingSeen: true, hasCachedGoogleSession: false),
        EntryDecision.app,
      );
      expect(
        resolveEntry(onboardingSeen: false, hasCachedGoogleSession: true),
        EntryDecision.app,
      );
      expect(
        resolveEntry(onboardingSeen: false, hasCachedGoogleSession: false),
        EntryDecision.entry,
      );
    });
  });

  testWidgets('entry: new user goes to builder', (tester) async {
    _phone(tester);
    await tester.pumpWidget(_harness(EntryFlow(onEnteredApp: () {})));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('حساب دارم'), findsOneWidget);
    expect(find.text('کاربر جدید هستم'), findsOneWidget);
    await tester.tap(find.text('کاربر جدید هستم'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('شخصیتت رو بساز'), findsOneWidget);
  });

  testWidgets('entry: حساب دارم signs in with Google then enters', (
    tester,
  ) async {
    _phone(tester);
    var entered = false;
    await tester.pumpWidget(
      _harness(
        EntryFlow(onEnteredApp: () => entered = true),
        overrides: [_googleOverride(succeed: true)],
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('حساب دارم'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(entered, isTrue);
  });

  testWidgets('entry: cancelled Google sign-in stays, honest message', (
    tester,
  ) async {
    _phone(tester);
    var entered = false;
    await tester.pumpWidget(
      _harness(
        EntryFlow(onEnteredApp: () => entered = true),
        overrides: [_googleOverride(succeed: false)],
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('حساب دارم'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(entered, isFalse);
    expect(find.textContaining('لغو شد'), findsOneWidget);
    expect(find.text('کاربر جدید هستم'), findsOneWidget);
  });

  testWidgets('builder: categories, options, name, done', (tester) async {
    _phone(tester);
    CharacterConfig? done;
    await tester.pumpWidget(
      _harness(CharacterBuilderPage(onDone: (c) => done = c)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('پوست'), findsOneWidget);
    expect(find.text('شخصیت'), findsOneWidget);
    await tester.tap(find.text('فرفری'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('اسم'));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.enterText(find.byType(TextField), 'سبزه');
    await tester.pump();
    await tester.tap(find.text('همینه، بریم آموزش'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(done, isNotNull);
    expect(done!.hairStyle, HairStyle.curly);
    expect(done!.name, 'سبزه');
    expect(done!.built, isTrue);
  });

  test('tutorial idle lines: friendly, exact nudge, never scolding', () {
    expect(
      tutorialIdleLine(1, isLastStep: false),
      'من منتظرم، دکمه رو بزن بریم مرحله بعدی.',
    );
    for (final isLast in [false, true]) {
      for (var level = 1; level <= 3; level++) {
        final line = tutorialIdleLine(level, isLastStep: isLast);
        expect(line, contains('من منتظرم، دکمه رو بزن'));
        expect(line, isNot(contains('اوف')));
        expect(line, isNot(contains('چرا کلیک نکردی')));
      }
    }
    // Talk animation is paced to the spoken line.
    expect(tutorialSpeechDuration('سلام'), const Duration(milliseconds: 2600));
    expect(
      tutorialSpeechDuration('ا' * 100),
      const Duration(milliseconds: 6000),
    );
  });

  testWidgets('tutorial: steps, idle nudge, skip', (tester) async {
    _phone(tester);
    var finished = false;
    await tester.pumpWidget(
      _harness(
        TutorialPage(
          onFinished: () => finished = true,
          idleNudgeAfter: const Duration(milliseconds: 600),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('سلام! من'), findsWidgets);
    expect(NoopCharacterTts.spoken, isNotEmpty);
    // Idle: the nudge never talks over the lesson — it
    // fires after the dialogue, feature act and pointing
    // grace, spoken and shown.
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 500));
      if (find
          .textContaining('من منتظرم، دکمه رو بزن بریم مرحله بعدی')
          .evaluate()
          .isNotEmpty) {
        break;
      }
    }
    expect(
      find.textContaining('من منتظرم، دکمه رو بزن بریم مرحله بعدی'),
      findsOneWidget,
    );
    expect(
      NoopCharacterTts.spoken,
      contains('من منتظرم، دکمه رو بزن بریم مرحله بعدی.'),
    );
    // Next pulls the next step in.
    await tester.tap(find.text('بعدی'));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('برنامه‌ریزی با صدا'), findsOneWidget);
    // Skip anytime.
    await tester.tap(find.text('رد کردن'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(finished, isTrue);
  });

  testWidgets('tutorial: idle escalates 12s -> 60s -> 120s acts', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(
      _harness(
        TutorialPage(
          onFinished: () {},
          // Scaled-down thresholds, still ordered like the
          // real 12s / 60s / 120s escalation.
          idleNudgeAfter: const Duration(milliseconds: 600),
          impatientAfter: const Duration(seconds: 20),
          finalNudgeAfter: const Duration(seconds: 26),
        ),
      ),
    );
    Future<void> pumpUntil(String text) async {
      for (var i = 0; i < 80; i++) {
        await tester.pump(const Duration(milliseconds: 500));
        if (find.textContaining(text).evaluate().isNotEmpty) return;
      }
      fail('never showed: $text');
    }

    await pumpUntil('من منتظرم، دکمه رو بزن بریم مرحله بعدی.');
    await pumpUntil('حیفه آموزش نصفه بمونه');
    await pumpUntil('باغمون داره صدامون می‌کنه');
    // Every act was spoken, not just shown.
    expect(NoopCharacterTts.spoken.length, greaterThanOrEqualTo(4));
    expect(NoopCharacterTts.spoken.where((s) => s.contains('اوف')), isEmpty);
    await tester.tap(find.text('رد کردن'));
    await tester.pump(const Duration(milliseconds: 300));
  });

  testWidgets('tutorial: last step finish label', (tester) async {
    _phone(tester);
    var finished = false;
    await tester.pumpWidget(
      _harness(TutorialPage(onFinished: () => finished = true)),
    );
    await tester.pump(const Duration(milliseconds: 300));
    for (var i = 0; i < 11; i++) {
      await tester.tap(find.text('بعدی'));
      await tester.pump(const Duration(milliseconds: 600));
    }
    expect(find.text('بریم شروع کنیم'), findsOneWidget);
    // Let the final button finish being pulled up from
    // the bottom before tapping it.
    await tester.pump(const Duration(milliseconds: 900));
    await tester.tap(find.text('بریم شروع کنیم'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(finished, isTrue);
  });

  testWidgets('assistant avatar tap opens dialogue + quick actions', (
    tester,
  ) async {
    _phone(tester);
    await tester.pumpWidget(
      _harness(const Scaffold(body: Center(child: AssistantAvatarButton()))),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byType(AssistantAvatarButton));
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('برنامه‌ریزی با صدا'), findsOneWidget);
    expect(find.text('آموزش دوباره'), findsOneWidget);
    expect(find.text('شخصیتم رو عوض کن'), findsOneWidget);
  });

  testWidgets('voice: listening character, hologram on arrange', (
    tester,
  ) async {
    _phone(tester);
    final prefs = await SharedPreferences.getInstance();
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    await db.ensureReady();
    await tester.pumpWidget(
      _harness(
        const VoicePlanPage(
          seedTranscript: 'فردا ساعت هشت صبحانه می‌خورم ساعت نه جلسه دارم',
          seedPhase: VoicePlanSeedPhase.listening,
        ),
        overrides: [
          settingsRepositoryProvider.overrideWithValue(
            SettingsRepository(prefs),
          ),
          appDatabaseProvider.overrideWithValue(db),
        ],
      ),
    );
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('بررسی و چیدن'), findsOneWidget);
    await tester.tap(find.text('بررسی و چیدن'));
    await tester.pump(const Duration(milliseconds: 400));
    // Hologram working overlay with the character.
    expect(find.textContaining('داره برنامه‌ت رو می‌چینه'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2000));
    expect(find.textContaining('داره برنامه‌ت رو می‌چینه'), findsNothing);
    expect(find.textContaining('ثبت همه'), findsOneWidget);
  });

  group('accessory placement (adult anchor semantics)', () {
    // cx/cy = eye midpoint, sep = eye separation, tilt =
    // eye-line angle, top = hair top, w = skull width,
    // canvas fractions. Adult renders: skull ~0.13 of
    // canvas, eye line ~0.17, sep ~0.06.
    const anchors = <CharacterHeadAnchor>[
      // typical
      (cx: 0.50, cy: 0.17, top: 0.085, w: 0.13, sep: 0.058, tilt: 0),
      // smallest skull, head cocked
      (cx: 0.48, cy: 0.16, top: 0.07, w: 0.11, sep: 0.047, tilt: -0.14),
      // largest skull / talk frame, head cocked other way
      (cx: 0.52, cy: 0.20, top: 0.06, w: 0.16, sep: 0.078, tilt: 0.10),
      // bun: top far above skull
      (cx: 0.50, cy: 0.18, top: 0.03, w: 0.13, sep: 0.060, tilt: 0.02),
      // face shifted off canvas centre (talk_3-style)
      (cx: 0.433, cy: 0.183, top: 0.057, w: 0.139, sep: 0.075, tilt: -0.075),
    ];

    test('accessories keep aspect', () {
      for (final anchor in anchors) {
        for (final accessory in CharacterAccessory.values) {
          final size = characterAccessoryAssetSizes[accessory];
          if (size == null) continue;
          final rect = characterAccessoryRect(accessory, anchor);
          expect(
            rect.height / rect.width,
            closeTo(size.height / size.width, 0.001),
            reason: '$accessory at $anchor',
          );
        }
      }
    });

    test('sprout rooted in hair, leaves above the hairline', () {
      for (final a in anchors) {
        final r = characterAccessoryRect(CharacterAccessory.sprout, a);
        expect(r.center.dx, closeTo(a.cx, 0.001));
        expect(r.width, inInclusiveRange(0.50 * a.w, 0.60 * a.w));
        // Stem base inside the hair, below the hair top and
        // well above the eyes; most of the sprout visible
        // above the hairline.
        expect(r.bottom, greaterThan(a.top));
        expect(r.bottom, lessThan(a.cy - 0.20 * a.w));
        // Leaves clear of the forehead (bun `top` is the
        // bun itself, above the sprout, so compare to eyes).
        expect(r.top, lessThan(a.cy - 0.30 * a.w));
      }
    });

    test('every measured anchor is sane', () {
      // All 6 characters × 28 poses/frames, measured on
      // the placed renders (tool/measure_character_eyes.py).
      expect(characterHeadAnchors.length, 168);
      var offCentre = 0;
      for (final entry in characterHeadAnchors.entries) {
        final a = entry.value;
        expect(a.sep, inInclusiveRange(0.035, 0.095), reason: entry.key);
        expect(a.tilt.abs(), lessThanOrEqualTo(0.30), reason: entry.key);
        expect(a.cx, inInclusiveRange(0.38, 0.62), reason: entry.key);
        expect(a.cy, inInclusiveRange(0.09, 0.30), reason: entry.key);
        if ((a.cx - 0.5).abs() > 0.01) offCentre++;
      }
      // Regression lock: heads genuinely shift off canvas
      // centre between frames (talk_3, hologram, present,
      // waiting…). The old anchors forced cx = 0.5 for
      // every pose, which floated accessories off the head.
      expect(offCentre, greaterThan(10));
    });

    test('flower and star mirrored on the hair', () {
      for (final a in anchors) {
        final flower = characterAccessoryRect(CharacterAccessory.flower, a);
        final star = characterAccessoryRect(CharacterAccessory.star, a);
        expect(flower.width, closeTo(star.width, 0.0001));
        expect(flower.width, inInclusiveRange(0.47 * a.w, 0.57 * a.w));
        expect(flower.center.dy, closeTo(star.center.dy, 0.0001));
        expect(
          flower.center.dx - a.cx,
          closeTo(-(star.center.dx - a.cx), 0.001),
        );
        expect(flower.center.dy, lessThan(a.cy - 0.15 * a.w));
        expect(flower.center.dy, greaterThan(a.top - 0.1 * a.w));
        // Rooted in the hair, never hanging beside the head:
        // clip centre stays inside the hair silhouette.
        expect((flower.center.dx - a.cx).abs(), lessThanOrEqualTo(0.32 * a.w));
        expect((star.center.dx - a.cx).abs(), lessThanOrEqualTo(0.32 * a.w));
      }
    });

    test('skull-worn pieces follow three-quarter head turn', () {
      const a = (
        cx: 0.50,
        cy: 0.17,
        top: 0.085,
        w: 0.13,
        sep: 0.058,
        tilt: 0.0,
      );
      final idle = characterAccessoryRect(CharacterAccessory.sprout, a);
      final point = characterAccessoryRect(
        CharacterAccessory.sprout,
        a,
        pose: 'point',
      );
      final waiting = characterAccessoryRect(
        CharacterAccessory.sprout,
        a,
        pose: 'waiting',
      );
      expect(point.center.dx, lessThan(idle.center.dx));
      expect(waiting.center.dx, greaterThan(idle.center.dx));
    });
  });

  group('stage animation smoothness', () {
    test('spring starts from the current value, dips, overshoots', () {
      for (final from in [0.85, 1.0, 1.08]) {
        final sim = characterStateSpring(from, 0);
        // Continuity: no teleport to 0 (the old jerk).
        expect(sim.x(0), closeTo(from, 0.0001));
        expect(sim.dx(0), lessThan(0)); // anticipation dip
        var min = double.infinity;
        var max = double.negativeInfinity;
        for (var t = 0.0; t <= 1.5; t += 0.01) {
          min = min < sim.x(t) ? min : sim.x(t);
          max = max > sim.x(t) ? max : sim.x(t);
        }
        expect(min, lessThan(from - 0.03), reason: 'dip from $from');
        expect(max, greaterThan(1.01), reason: 'overshoot from $from');
        expect(sim.x(1.5), closeTo(1, 0.01));
      }
    });

    test('decode widths follow display size × DPR, capped', () {
      expect(characterPoseCacheWidth(44, 3), 160);
      expect(characterPoseCacheWidth(248, 3), 768);
      expect(characterPoseCacheWidth(400, 3), 768);
      expect(characterAccessoryCacheWidth(44, 2), 64);
      expect(characterAccessoryCacheWidth(248, 3), 512);
    });

    test(
      'precache plan: all 28 poses+frames, only needed tints, staggered',
      () {
        const canonical = CharacterConfig();
        final plan = characterPrecachePlan(
          config: canonical,
          currentPose: 'point',
          size: 220,
          devicePixelRatio: 2,
        );
        expect(plan.length, 28);
        expect(plan.first.first.asset, canonical.poseAsset('point'));
        final assets = [for (final batch in plan) ...batch.map((e) => e.asset)];
        for (final pose in CharacterPoses.allNames) {
          expect(assets, contains(canonical.poseAsset(pose)));
        }
        // Canonical look: no tint layer is ever decoded.
        expect(assets.where((a) => a.contains('tint_')), isEmpty);
        expect(assets, contains(CharacterAccessory.sprout.asset));

        const custom = CharacterConfig(skinTone: 4, outfitColor: 5);
        final customPlan = characterPrecachePlan(
          config: custom,
          currentPose: 'idle',
          size: 220,
          devicePixelRatio: 2,
        );
        final customAssets = [
          for (final batch in customPlan) ...batch.map((e) => e.asset),
        ];
        // Skin + outfit changed, hair canonical: exactly those
        // two tint regions, for every pose.
        expect(customAssets.where((a) => a.contains('_skin')).length, 28);
        expect(customAssets.where((a) => a.contains('_outfit')).length, 28);
        expect(customAssets.where((a) => a.contains('_hair')), isEmpty);
        // One batch per pose = staggered decode, current first.
        expect(customPlan.length, 28);
        expect(customPlan.first.first.asset, custom.poseAsset('idle'));
      },
    );

    testWidgets('colour/accessory change does not crossfade the pose', (
      tester,
    ) async {
      Widget stage(CharacterConfig config) => _harness(
        Scaffold(
          body: Center(
            child: CharacterStage(
              config: config,
              state: CharacterAnimState.idle,
              size: 200,
            ),
          ),
        ),
        reduceMotion: false,
      );
      int poseImages() => find
          .byWidgetPredicate(
            (w) =>
                w is Image &&
                w.image is ResizeImage &&
                (w.image as ResizeImage).imageProvider is AssetImage &&
                ((w.image as ResizeImage).imageProvider as AssetImage).assetName
                    .contains('pose_idle'),
          )
          .evaluate()
          .length;
      await tester.pumpWidget(stage(const CharacterConfig()));
      await tester.pump(const Duration(milliseconds: 600));
      expect(poseImages(), 1);
      // Colour pick: same pose stack updates in place.
      await tester.pumpWidget(stage(const CharacterConfig(outfitColor: 5)));
      await tester.pump(const Duration(milliseconds: 60));
      expect(poseImages(), 1);
      // Accessory pick: still no whole-character crossfade.
      await tester.pumpWidget(
        stage(
          const CharacterConfig(
            outfitColor: 5,
            accessory: CharacterAccessory.flower,
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 60));
      expect(poseImages(), 1);
      await tester.pump(const Duration(milliseconds: 600));
    });

    testWidgets('reduce-motion stops the loop ticker', (tester) async {
      await tester.pumpWidget(
        _harness(
          const Scaffold(
            body: Center(
              child: CharacterStage(
                config: CharacterConfig(),
                state: CharacterAnimState.idle,
                size: 200,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await _settleImages(tester);
      await tester.pump();
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('tutorial character is big at top of page', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(TutorialPage(onFinished: () {})));
      await tester.pump(const Duration(milliseconds: 400));
      final rect = tester.getRect(find.byType(CharacterStage));
      expect(rect.height, greaterThanOrEqualTo(280));
      expect(rect.top, lessThan(140));
      expect(rect.center.dy, lessThan(844 / 2));
    });

    testWidgets('tutorial stage is not remounted per step', (tester) async {
      _phone(tester);
      await tester.pumpWidget(_harness(TutorialPage(onFinished: () {})));
      await tester.pump(const Duration(milliseconds: 400));
      final before = tester.state(find.byType(CharacterStage));
      await tester.tap(find.text('بعدی'));
      await tester.pump(const Duration(milliseconds: 700));
      expect(find.text('برنامه‌ریزی با صدا'), findsOneWidget);
      expect(tester.state(find.byType(CharacterStage)), same(before));
    });
  });

  group('scarf tint + thumbs-up wiring', () {
    test('scarf hairColor clamps, never wraps modulo', () {
      const config = CharacterConfig(
        hairStyle: HairStyle.scarf,
        hairColor: 6, // picked as hair, past the 5-colour scarf palette
      );
      expect(config.hairColorIndex, CharacterPalettes.scarfColors.length - 1);
      expect(config.hairTint, CharacterPalettes.scarfColors.last);
      expect(config.hairTint, isNot(CharacterPalettes.scarfColors[6 % 5]));
      // Canonical comparison uses the effective index too.
      const canonicalScarf = CharacterConfig(hairStyle: HairStyle.scarf);
      expect(canonicalScarf.hairColorIndex, canonicalScarf.canonical.hair);
    });

    test('thumbs-up is a real state: tap cycle + settle', () {
      final m = CharacterStateMachine();
      m.tapped();
      expect(m.state, CharacterAnimState.wave);
      m.tapped();
      expect(m.state, CharacterAnimState.thumbsUp);
      expect(m.state.poseName, 'thumbs_up');
      m.tick(const Duration(seconds: 2));
      expect(m.state, CharacterAnimState.idle);
      m.thumbsUp();
      expect(m.state, CharacterAnimState.thumbsUp);
    });
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('golden entry $mode', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(EntryFlow(onEnteredApp: () {}), dark: dark),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await _settleImages(tester);
      await expectLater(
        find.byType(EntryFlow),
        matchesGoldenFile('goldens/character_entry_$mode.png'),
      );
    });
    testWidgets('golden builder $mode', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(
          CharacterBuilderPage(
            onDone: (_) {},
            initial: const CharacterConfig(
              skinTone: 3,
              hairStyle: HairStyle.curly,
              outfit: OutfitStyle.hoodie,
              outfitColor: 4,
              accessory: CharacterAccessory.flower,
            ),
          ),
          dark: dark,
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await _settleImages(tester);
      await expectLater(
        find.byType(CharacterBuilderPage),
        matchesGoldenFile('goldens/character_builder_$mode.png'),
      );
    });
    testWidgets('golden builder accessories $mode', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(
          Scaffold(
            body: GridView.count(
              crossAxisCount: 2,
              children: [
                for (final accessory in CharacterAccessory.values)
                  if (accessory != CharacterAccessory.none)
                    CharacterStage(
                      config: CharacterConfig(accessory: accessory),
                      state: CharacterAnimState.idle,
                      size: 170,
                      ambientCycles: 0,
                    ),
              ],
            ),
          ),
          dark: dark,
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await _settleImages(tester);
      await expectLater(
        find.byType(Scaffold),
        matchesGoldenFile('goldens/character_builder_accessories_$mode.png'),
      );
    });
    testWidgets('golden tutorial $mode', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(
          TutorialPage(onFinished: () {}),
          dark: dark,
          overrides: [_customCharacterOverride()],
        ),
      );
      // Let the walk-in finish and the typewriter complete
      // so the golden shows the full first dialogue.
      await tester.pump(const Duration(milliseconds: 2800));
      await _settleImages(tester);
      await expectLater(
        find.byType(TutorialPage),
        matchesGoldenFile('goldens/character_tutorial_$mode.png'),
      );
    });
    testWidgets('golden header avatar $mode', (tester) async {
      _phone(tester);
      await tester.pumpWidget(
        _harness(
          const Scaffold(body: Center(child: AssistantAvatarButton(size: 120))),
          dark: dark,
          overrides: [_customCharacterOverride()],
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      await _settleImages(tester);
      await expectLater(
        find.byType(AssistantAvatarButton),
        matchesGoldenFile('goldens/character_header_$mode.png'),
      );
    });
  }
}

void _animatedCharacterTests() {
  group('fully animated character', () {
    test('walk cycle alternates leg poses', () {
      final poses = {
        for (var i = 0; i < 20; i++)
          characterPoseAt(CharacterAnimState.walk, i / 20),
      };
      expect(
        poses,
        containsAll([
          'walk_0',
          'walk_1',
          'walk_2',
          'walk_3',
          'walk_4',
          'walk_5',
          'walk_6',
          'walk_7',
        ]),
      );
    });
    test('talk gestures cycle and visemes change', () {
      final poses = {
        for (var i = 0; i < 40; i++)
          characterPoseAt(CharacterAnimState.talk, i / 40),
      };
      expect(poses.length, greaterThanOrEqualTo(4));
      final visemes = {for (var i = 0; i < 40; i++) characterVisemeAt(i / 40)};
      expect(visemes.length, greaterThanOrEqualTo(5));
    });
    test('every state has a frame sequence', () {
      for (final s in CharacterAnimState.values) {
        expect(characterFrameSequence(s), isNotEmpty);
      }
    });
  });
}
