import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The user's own assistant character («شخصیت من»).
///
/// Research basis (2026-12-15): Snapchat/Bitmoji builder walks
/// category by category with the preview updating live on the
/// character itself, and the finished avatar then lives
/// everywhere in the product (Snap Inc. newsroom, "Introducing
/// Bitmoji Deluxe"; Snapchat Help, "How do I create and edit
/// my Bitmoji avatar?"). We follow that interaction pattern
/// with entirely our own art. No Snapchat/Bitmoji asset, name
/// or geometry is reused.
///
/// Quality bar (owner, 2026-12-15): the character the user
/// builds must be very, very high quality — Pixar-level. So
/// EVERY look is a real 3D clay render: six characters (one
/// per hair style, each with its own outfit), twelve poses
/// each, plus per-pose grayscale shading layers for skin,
/// hair/scarf and outfit that the stage colourises with
/// BlendMode.modulate. Any skin/hair/outfit colour therefore
/// keeps the render's own light and shadow; accessories are
/// isolated 3D pieces composited at the head anchor of each
/// pose. There is no flat vector fallback anywhere.

enum HairStyle { wavy, curly, long, bun, spiky, scarf }

enum FaceStyle { happy, calm, playful, gentle }

enum OutfitStyle { overalls, hoodie, jacket, dress, tee }

enum CharacterAccessory { sprout, flower, none, star }

extension HairStyleFa on HairStyle {
  String get labelFa => switch (this) {
    HairStyle.wavy => 'موج‌دار',
    HairStyle.curly => 'فرفری',
    HairStyle.long => 'بلند',
    HairStyle.bun => 'گوجه‌ای',
    HairStyle.spiky => 'سیخ‌سیخی',
    HairStyle.scarf => 'روسری',
  };
}

extension FaceStyleFa on FaceStyle {
  String get labelFa => switch (this) {
    FaceStyle.happy => 'خندون',
    FaceStyle.calm => 'آروم',
    FaceStyle.playful => 'شیطون',
    FaceStyle.gentle => 'مهربون',
  };
}

extension OutfitStyleFa on OutfitStyle {
  String get labelFa => switch (this) {
    OutfitStyle.overalls => 'سرهمی باغبونی',
    OutfitStyle.hoodie => 'هودی',
    OutfitStyle.jacket => 'کت',
    OutfitStyle.dress => 'پیراهن',
    OutfitStyle.tee => 'تی‌شرت',
  };
}

extension CharacterAccessoryFa on CharacterAccessory {
  String get labelFa => switch (this) {
    CharacterAccessory.sprout => 'جوانه',
    CharacterAccessory.flower => 'گل',
    CharacterAccessory.none => 'هیچی',
    CharacterAccessory.star => 'ستاره',
  };

  /// Isolated 3D accessory piece (null for none).
  String? get asset => switch (this) {
    CharacterAccessory.none => null,
    _ => 'assets/images/character/accessory_$name.webp',
  };
}

/// Option palettes. Index-based in storage so adding a colour
/// later never breaks a saved character.
abstract final class CharacterPalettes {
  static const skinTones = <Color>[
    Color(0xFFFFDFC4),
    Color(0xFFF1C27D),
    Color(0xFFE0AC69),
    Color(0xFFC68642),
    Color(0xFF8D5524),
    Color(0xFF5C3A21),
  ];
  static const hairColors = <Color>[
    Color(0xFF3B2416),
    Color(0xFF14100D),
    Color(0xFF7A4A21),
    Color(0xFFC98B4B),
    Color(0xFFE8D8A8),
    Color(0xFF9E9E9E),
    Color(0xFFB84A39),
    Color(0xFF4A6FA5),
  ];
  static const outfitColors = <Color>[
    Color(0xFF8FA98F), // sage — the default render's overalls
    Color(0xFF5F6F4E),
    Color(0xFFB98A63),
    Color(0xFF7E968C),
    Color(0xFFA96A72),
    Color(0xFFC9A35C),
    Color(0xFF4A6FA5),
    Color(0xFF333A2A),
    Color(0xFF2E7D74), // teal — bun character's jacket
    Color(0xFFD9A441), // mustard — spiky character's tee
  ];
  static const scarfColors = <Color>[
    Color(0xFFA96A72),
    Color(0xFF5F6F4E),
    Color(0xFFC9A35C),
    Color(0xFF4A6FA5),
    Color(0xFFF4EEE3),
  ];
}

const characterNameSuggestions = <String>[
  'جوانه',
  'سبزه',
  'باغبون',
  'رفیق',
  'نور',
];

@immutable
class CharacterConfig {
  const CharacterConfig({
    this.name = 'جوانه',
    this.skinTone = 2,
    this.face = FaceStyle.happy,
    this.hairStyle = HairStyle.wavy,
    this.hairColor = 0,
    this.outfit = OutfitStyle.overalls,
    this.outfitColor = 0,
    this.accessory = CharacterAccessory.sprout,
    this.built = false,
  });

  final String name;
  final int skinTone;
  final FaceStyle face;
  final HairStyle hairStyle;
  final int hairColor;
  final OutfitStyle outfit;
  final int outfitColor;
  final CharacterAccessory accessory;

  /// True once the user finished the builder (or explicitly
  /// kept the default). Existing users who never built one get
  /// the default character as assistant, never a forced flow.
  final bool built;

  /// Effective palette indices. The stored index can point
  /// past the end of the palette that applies to this kind —
  /// hair and scarf share one stored index but their palettes
  /// differ in length (8 vs 5), so picking hair colour 6 and
  /// then switching to the scarf character used to wrap
  /// modulo into an unrelated scarf colour. Clamping (never
  /// modulo) keeps the shown swatch, the tint and the
  /// canonical check in agreement, and switching back to a
  /// hair kind restores the original pick.
  int get skinToneIndex =>
      skinTone.clamp(0, CharacterPalettes.skinTones.length - 1);
  int get hairColorIndex => hairColor.clamp(
    0,
    (kind == HairStyle.scarf
            ? CharacterPalettes.scarfColors.length
            : CharacterPalettes.hairColors.length) -
        1,
  );
  int get outfitColorIndex =>
      outfitColor.clamp(0, CharacterPalettes.outfitColors.length - 1);

  Color get skin => CharacterPalettes.skinTones[skinToneIndex];
  Color get hair =>
      CharacterPalettes.hairColors[hairColor.clamp(
        0,
        CharacterPalettes.hairColors.length - 1,
      )];
  Color get outfitFill => CharacterPalettes.outfitColors[outfitColorIndex];

  String get displayName => name.trim().isEmpty ? 'جوانه' : name.trim();

  /// The character kind: hair style selects one of the six
  /// fully rendered 3D characters (each with its own outfit).
  HairStyle get kind => hairStyle;

  /// Canonical (as-rendered) palette indices for this kind.
  /// A region only needs its tint layer when the user picked
  /// a different colour than the render's own.
  ({int skin, int hair, int outfit}) get canonical => switch (kind) {
    HairStyle.wavy => (skin: 2, hair: 0, outfit: 0),
    HairStyle.curly => (skin: 4, hair: 1, outfit: 4),
    HairStyle.long => (skin: 1, hair: 2, outfit: 4),
    HairStyle.bun => (skin: 3, hair: 1, outfit: 8),
    HairStyle.spiky => (skin: 2, hair: 0, outfit: 9),
    HairStyle.scarf => (skin: 2, hair: 0, outfit: 0),
  };

  /// Outfit style baked into this kind's renders.
  OutfitStyle get canonicalOutfit => switch (kind) {
    HairStyle.wavy => OutfitStyle.overalls,
    HairStyle.curly => OutfitStyle.hoodie,
    HairStyle.long => OutfitStyle.dress,
    HairStyle.bun => OutfitStyle.jacket,
    HairStyle.spiky => OutfitStyle.tee,
    HairStyle.scarf => OutfitStyle.dress,
  };

  bool get isCanonicalLook =>
      skinToneIndex == canonical.skin &&
      hairColorIndex == canonical.hair &&
      outfitColorIndex == canonical.outfit;

  /// Back-compat name: the untouched default character.
  bool get isDefaultLook => kind == HairStyle.wavy && isCanonicalLook;

  /// Colour the hair/scarf tint layer is modulated with.
  Color get hairTint => kind == HairStyle.scarf
      ? CharacterPalettes.scarfColors[hairColorIndex]
      : hair;

  String poseAsset(String pose) =>
      'assets/images/character/${kind.name}/pose_$pose.webp';

  String tintAsset(String pose, String region) =>
      'assets/images/character/${kind.name}/tint_${pose}_$region.webp';

  CharacterConfig copyWith({
    String? name,
    int? skinTone,
    FaceStyle? face,
    HairStyle? hairStyle,
    int? hairColor,
    OutfitStyle? outfit,
    int? outfitColor,
    CharacterAccessory? accessory,
    bool? built,
  }) => CharacterConfig(
    name: name ?? this.name,
    skinTone: skinTone ?? this.skinTone,
    face: face ?? this.face,
    hairStyle: hairStyle ?? this.hairStyle,
    hairColor: hairColor ?? this.hairColor,
    outfit: outfit ?? this.outfit,
    outfitColor: outfitColor ?? this.outfitColor,
    accessory: accessory ?? this.accessory,
    built: built ?? this.built,
  );

  Map<String, Object?> toJson() => {
    'name': name,
    'skinTone': skinTone,
    'face': face.name,
    'hairStyle': hairStyle.name,
    'hairColor': hairColor,
    'outfit': outfit.name,
    'outfitColor': outfitColor,
    'accessory': accessory.name,
    'built': built,
  };

  static CharacterConfig fromJson(Object? json) {
    if (json is! Map) return const CharacterConfig();
    T pick<T extends Enum>(List<T> values, Object? name, T fallback) =>
        values.firstWhere((v) => v.name == name, orElse: () => fallback);
    int intOf(Object? v, int fallback) => v is int ? v : fallback;
    return CharacterConfig(
      name: '${json['name'] ?? 'جوانه'}',
      skinTone: intOf(json['skinTone'], 2),
      face: pick(FaceStyle.values, json['face'], FaceStyle.happy),
      hairStyle: pick(HairStyle.values, json['hairStyle'], HairStyle.wavy),
      hairColor: intOf(json['hairColor'], 0),
      outfit: pick(OutfitStyle.values, json['outfit'], OutfitStyle.overalls),
      outfitColor: intOf(json['outfitColor'], 0),
      // Headphones, the cap and glasses were removed by
      // owner order; a character saved with any of them
      // falls back cleanly to no accessory instead of
      // sprouting a replacement.
      accessory:
          json['accessory'] == 'headphones' ||
              json['accessory'] == 'cap' ||
              json['accessory'] == 'glasses'
          ? CharacterAccessory.none
          : pick(
              CharacterAccessory.values,
              json['accessory'],
              CharacterAccessory.sprout,
            ),
      built: json['built'] == true,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CharacterConfig &&
      other.name == name &&
      other.skinTone == skinTone &&
      other.face == face &&
      other.hairStyle == hairStyle &&
      other.hairColor == hairColor &&
      other.outfit == outfit &&
      other.outfitColor == outfitColor &&
      other.accessory == accessory &&
      other.built == built;

  @override
  int get hashCode => Object.hash(
    name,
    skinTone,
    face,
    hairStyle,
    hairColor,
    outfit,
    outfitColor,
    accessory,
    built,
  );
}

const String characterConfigKey = 'character_config_v1';
const String tutorialDoneKey = 'character_tutorial_done_v1';

class CharacterController extends StateNotifier<CharacterConfig> {
  CharacterController({CharacterConfig? initial})
    : super(initial ?? const CharacterConfig()) {
    if (initial == null) _load();
  }

  Future<void> _load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(characterConfigKey);
      if (raw != null && mounted) {
        state = CharacterConfig.fromJson(jsonDecode(raw));
      }
    } catch (_) {
      // Unreadable prefs: the default character stands in.
    }
  }

  Future<void> save(CharacterConfig config) async {
    state = config;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(characterConfigKey, jsonEncode(config.toJson()));
    } catch (_) {
      // In-memory character still applies for this session.
    }
  }
}

final characterProvider =
    StateNotifierProvider<CharacterController, CharacterConfig>(
      (ref) => CharacterController(),
    );

/// Rendered 3D poses of the default (wavy) character;
/// [CharacterConfig.poseAsset] resolves any kind.
abstract final class CharacterPoses {
  /// Every rendered pose name, for precaching and audits.
  static const allNames = <String>[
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
    // True animation frames: 8 walk + 8 talk/teach.
    'walk_0', 'walk_1', 'walk_2', 'walk_3',
    'walk_4', 'walk_5', 'walk_6', 'walk_7',
    'talk_0', 'talk_1', 'talk_2', 'talk_3',
    'talk_4', 'talk_5', 'talk_6', 'talk_7',
  ];

  static const _base = 'assets/images/character/wavy';
  static const idle = '$_base/pose_idle.webp';
  static const wave = '$_base/pose_wave.webp';
  static const point = '$_base/pose_point.webp';
  static const waiting = '$_base/pose_waiting.webp';
  static const sigh = '$_base/pose_sigh.webp';
  static const celebrate = '$_base/pose_celebrate.webp';
  static const thinking = '$_base/pose_thinking.webp';
  static const pull = '$_base/pose_pull.webp';
  static const listening = '$_base/pose_listening.webp';
  static const hologram = '$_base/pose_hologram.webp';
  static const present = '$_base/pose_present.webp';
  static const thumbsUp = '$_base/pose_thumbs_up.webp';
}

/// What the character is doing right now. Every surface drives
/// the same state machine so the avatar always shows its
/// current activity, richer than a looping idle.
enum CharacterAnimState {
  entrance,
  idle,
  walk,
  talk,
  wave,
  point,
  waiting,
  celebrate,
  thumbsUp,
  thinking,
  listening,
  hologram,
  present,
  pull,
}

extension CharacterAnimStatePose on CharacterAnimState {
  /// Pose render name for this state (kind resolved by config).
  String get poseName => switch (this) {
    CharacterAnimState.entrance => 'wave',
    CharacterAnimState.idle => 'idle',
    CharacterAnimState.walk => 'pull',
    CharacterAnimState.talk => 'present',
    CharacterAnimState.wave => 'wave',
    CharacterAnimState.point => 'point',
    CharacterAnimState.waiting => 'waiting',
    CharacterAnimState.celebrate => 'celebrate',
    CharacterAnimState.thumbsUp => 'thumbs_up',
    CharacterAnimState.thinking => 'thinking',
    CharacterAnimState.listening => 'listening',
    CharacterAnimState.hologram => 'hologram',
    CharacterAnimState.present => 'present',
    CharacterAnimState.pull => 'pull',
  };

  String get poseAsset => 'assets/images/character/wavy/pose_$poseName.webp';
}

/// Pure animation state machine (unit-tested): surfaces feed it
/// events, it decides the pose. Idle time escalates
/// idle → waiting (impatient) → sigh nudge; any interaction
/// resets the clock. One-shot states (wave/celebrate/present)
/// settle back to idle after their beat.
class CharacterStateMachine {
  CharacterStateMachine({this.idleNudgeAfter = const Duration(seconds: 12)});

  final Duration idleNudgeAfter;

  CharacterAnimState _state = CharacterAnimState.entrance;
  CharacterAnimState get state => _state;

  Duration _idleFor = Duration.zero;
  Duration get idleFor => _idleFor;

  /// True once the waiting nudge dialogue should show.
  bool get nudgeDue =>
      _state == CharacterAnimState.waiting && _idleFor >= idleNudgeAfter;

  int _tapCount = 0;

  void _go(CharacterAnimState next) {
    _state = next;
    _idleFor = Duration.zero;
  }

  /// Entrance finished → settle to idle.
  void entranceDone() {
    if (_state == CharacterAnimState.entrance) _go(CharacterAnimState.idle);
  }

  /// A tutorial step appeared: point at its button.
  void stepShown() => _go(CharacterAnimState.point);

  /// User tapped the character: wave, thumbs-up, then
  /// celebrate on repeated taps (playful escalation).
  void tapped() {
    _tapCount++;
    _go(switch (_tapCount % 3) {
      0 => CharacterAnimState.celebrate,
      2 => CharacterAnimState.thumbsUp,
      _ => CharacterAnimState.wave,
    });
  }

  void walking() => _go(CharacterAnimState.walk);
  void talking() => _go(CharacterAnimState.talk);
  void listeningStarted() => _go(CharacterAnimState.listening);
  void workingStarted() => _go(CharacterAnimState.hologram);
  void thinkingStarted() => _go(CharacterAnimState.thinking);
  void presenting() => _go(CharacterAnimState.present);
  void celebrating() => _go(CharacterAnimState.celebrate);
  void thumbsUp() => _go(CharacterAnimState.thumbsUp);
  void pulling() => _go(CharacterAnimState.pull);

  /// Any user interaction resets the idle clock; a waiting
  /// character perks back up to idle.
  void interacted() {
    _idleFor = Duration.zero;
    if (_state == CharacterAnimState.waiting) {
      _state = CharacterAnimState.idle;
    }
  }

  /// Advance time. One-shots settle to idle; idle escalates to
  /// waiting once [idleNudgeAfter] passes without interaction.
  /// Listening/hologram/thinking/point hold until their owner
  /// changes them (they mirror real work, never fake-finish).
  void tick(Duration elapsed) {
    switch (_state) {
      case CharacterAnimState.wave:
      case CharacterAnimState.celebrate:
      case CharacterAnimState.thumbsUp:
      case CharacterAnimState.present:
      case CharacterAnimState.pull:
        _idleFor += elapsed;
        if (_idleFor >= const Duration(milliseconds: 1600)) {
          _state = CharacterAnimState.idle;
          _idleFor = Duration.zero;
        }
      case CharacterAnimState.idle:
        _idleFor += elapsed;
        if (_idleFor >= idleNudgeAfter) {
          _state = CharacterAnimState.waiting;
        }
      case CharacterAnimState.waiting:
        _idleFor += elapsed;
      case CharacterAnimState.entrance:
      case CharacterAnimState.point:
        _idleFor += elapsed;
        if (_idleFor >= idleNudgeAfter && _state == CharacterAnimState.point) {
          _state = CharacterAnimState.waiting;
        }
      case CharacterAnimState.thinking:
      case CharacterAnimState.listening:
      case CharacterAnimState.hologram:
      case CharacterAnimState.walk:
      case CharacterAnimState.talk:
        break;
    }
  }
}
