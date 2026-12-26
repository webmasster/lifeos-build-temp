import 'package:flutter/material.dart';

import 'lipsync.dart';

/// Registry of the game's original illustrated art (assets/art/*.webp,
/// built from assets/art-src sheets by tools/process_art.py).
abstract final class SvArt {
  static const hero = 'assets/art/hero.webp';
  static const pattern = 'assets/art/pattern.webp';

  static const cities = <String>[
    'assets/art/city_tehran.webp',
    'assets/art/city_isfahan.webp',
    'assets/art/city_shiraz.webp',
    'assets/art/city_tabriz.webp',
    'assets/art/city_mashhad.webp',
    'assets/art/city_yazd.webp',
  ];

  static String city(int chapterIndex) => cities[chapterIndex % cities.length];

  // Owner-generated environment art drop-ins (assets/backgrounds +
  // assets/environments/README.txt). EnvImage falls back to the
  // current illustrated art until each file lands.
  static const envHeroBg = 'assets/backgrounds/home-dawn.jpg';
  static const envMapBg = 'assets/backgrounds/journey-map.jpg';
  static const envCities = [
    'assets/backgrounds/city-tehran.jpg',
    'assets/backgrounds/city-isfahan.jpg',
    'assets/backgrounds/city-shiraz.jpg',
    'assets/backgrounds/city-tabriz.jpg',
    'assets/backgrounds/city-mashhad.jpg',
    'assets/backgrounds/city-yazd.jpg',
  ];
  static String envCity(int index) => envCities[index % envCities.length];

  // Villain (مسافر بی‌نام) and camel companion sprites.
  static const villainFront = 'assets/characters/villain/front.webp';
  static const villainMagic = 'assets/characters/villain/magic.webp';
  static const villainHourglass = 'assets/characters/villain/hourglass.webp';
  static const camelSit = 'assets/characters/camel/sit.webp';
  static const rahiWalkFrames = [
    'assets/characters/rahi/walk_0.webp','assets/characters/rahi/walk_1.webp',
    'assets/characters/rahi/walk_2.webp','assets/characters/rahi/walk_3.webp',
    'assets/characters/rahi/walk_4.webp','assets/characters/rahi/walk_5.webp',
    'assets/characters/rahi/walk_6.webp','assets/characters/rahi/walk_7.webp',
  ];
  static const catWalkFrames = [
    'assets/characters/cat/walk_0.webp','assets/characters/cat/walk_1.webp',
    'assets/characters/cat/walk_2.webp','assets/characters/cat/walk_3.webp',
    'assets/characters/cat/walk_4.webp','assets/characters/cat/walk_5.webp',
    'assets/characters/cat/walk_6.webp','assets/characters/cat/walk_7.webp',
  ];
  static const camelWalkFrames = [
    'assets/characters/camel/walk_0.webp','assets/characters/camel/walk_1.webp',
    'assets/characters/camel/walk_2.webp','assets/characters/camel/walk_3.webp',
    'assets/characters/camel/walk_4.webp','assets/characters/camel/walk_5.webp',
    'assets/characters/camel/walk_6.webp','assets/characters/camel/walk_7.webp',
  ];
  static const camelJump = 'assets/characters/camel/jump.webp';
  static const camelWalk = 'assets/characters/camel/walk.webp';

  // «پنجه‌طلا» the cat, comedy partner of the baby camel.
  static const catSit = 'assets/characters/cat/sit.webp';
  static const catWave = 'assets/characters/cat/wave.webp';
  static const catSleep = 'assets/characters/cat/sleep.webp';
  static const catStretch = 'assets/characters/cat/stretch.webp';
  static const catPortrait = 'assets/characters/cat/portrait.webp';
  static const catHeadLaugh = 'assets/characters/cat/head_laugh.webp';
  static const catHeadSmug = 'assets/characters/cat/head_smug.webp';

  static const cityBadges = [
    'assets/badges/tehran.webp',
    'assets/badges/isfahan.webp',
    'assets/badges/shiraz.webp',
    'assets/badges/tabriz.webp',
    'assets/badges/mashhad.webp',
    'assets/badges/yazd.webp',
  ];

  // Full-body pose sprites (transparent).
  static const rahiWave = 'assets/characters/rahi/wave.webp';
  static const rahiThink = 'assets/characters/rahi/three_quarter.webp';
  static const rahiCelebrate = 'assets/characters/rahi/jump.webp';
  static const rahiEncourage = 'assets/characters/rahi/walk.webp';
  static const rahiFront = 'assets/characters/rahi/front.webp';
  static const narratorReading = 'assets/characters/narrator/reading.webp';
  static const narratorFront = 'assets/characters/narrator/front.webp';
  static const narratorBeads = 'assets/characters/narrator/beads.webp';
  static const naneLaugh = 'assets/characters/naneh/wave.webp';
  static const naneSurprised = 'assets/characters/naneh/front.webp';
  static const naneWalk = 'assets/characters/naneh/walk.webp';
  static const naneThumbsUp = 'assets/characters/naneh/thumbs_up.webp';
  static const ostaLaugh = 'assets/characters/osta/arms_crossed.webp';
  static const ostaThink = 'assets/characters/osta/working.webp';
  static const ostaHammer = 'assets/characters/osta/hammer.webp';
}

/// A speaking character: bust portrait art plus the measured mouth anchor
/// (fraction of the square portrait) used by the animated mouth layer.
///
/// SWAPPABLE ART CONTRACT: character art is replaceable without code
/// changes. Drop new sheets in assets/art-src, re-run
/// tools/process_art.py (it slices poses/portraits to the fixed filenames
/// below and chroma-keys the magenta background), then re-measure only
/// [SpeakerArt.mouthAnchor] if the new portraits frame faces differently.
/// The viseme mouth layer, animation and lip-sync are art-independent.
enum Speaker {
  narrator,
  rahi,
  nane,
  osta,
  hostTehran,
  hostIsfahan,
  hostShiraz,
  hostTabriz,
  hostMashhad,
  hostYazd,
}

extension SpeakerArt on Speaker {
  String get name => switch (this) {
    Speaker.narrator => 'راوی',
    Speaker.rahi => 'رهی',
    Speaker.nane => 'ننه‌قصه',
    Speaker.osta => 'اوستا',
    Speaker.hostTehran => 'برزو',
    Speaker.hostIsfahan => 'کمال',
    Speaker.hostShiraz => 'گل‌محمد',
    Speaker.hostTabriz => 'رضا',
    Speaker.hostMashhad => 'مش‌حسن',
    Speaker.hostYazd => 'یزدان',
  };

  /// Full-body standing sprite for in-scene staging.
  String get bodyAsset => switch (this) {
    Speaker.narrator => SvArt.narratorReading,
    Speaker.rahi => SvArt.rahiWave,
    Speaker.nane => SvArt.naneThumbsUp,
    Speaker.osta => SvArt.ostaHammer,
    Speaker.hostTehran => 'assets/characters/host_tehran/tray.webp',
    Speaker.hostIsfahan => 'assets/characters/host_isfahan/tile.webp',
    Speaker.hostShiraz => 'assets/characters/host_shiraz/rose.webp',
    Speaker.hostTabriz => 'assets/characters/host_tabriz/carpet.webp',
    Speaker.hostMashhad => 'assets/characters/host_mashhad/herbs.webp',
    Speaker.hostYazd => 'assets/characters/host_yazd/pointing.webp',
  };

  /// Alpha bust crop (no medallion) for hero in-scene staging.
  String get bustAsset => switch (this) {
    Speaker.narrator => 'assets/characters/narrator/head_smile.webp',
    Speaker.rahi => 'assets/characters/rahi/head_happy.webp',
    Speaker.nane => 'assets/characters/naneh/head_smile.webp',
    Speaker.osta => 'assets/characters/osta/head_smile.webp',
    Speaker.hostTehran => 'assets/characters/host_tehran/head_smile.webp',
    Speaker.hostIsfahan => 'assets/characters/host_isfahan/head_smile.webp',
    Speaker.hostShiraz => 'assets/characters/host_shiraz/head_smile.webp',
    Speaker.hostTabriz => 'assets/characters/host_tabriz/head_smile.webp',
    Speaker.hostMashhad => 'assets/characters/host_mashhad/head_smile.webp',
    Speaker.hostYazd => 'assets/characters/host_yazd/head_smile.webp',
  };

  String get portrait => switch (this) {
    Speaker.narrator => 'assets/characters/narrator/portrait.webp',
    Speaker.rahi => 'assets/characters/rahi/portrait.webp',
    Speaker.nane => 'assets/characters/naneh/portrait.webp',
    Speaker.osta => 'assets/characters/osta/portrait.webp',
    Speaker.hostTehran => 'assets/characters/host_tehran/portrait.webp',
    Speaker.hostIsfahan => 'assets/characters/host_isfahan/portrait.webp',
    Speaker.hostShiraz => 'assets/characters/host_shiraz/portrait.webp',
    Speaker.hostTabriz => 'assets/characters/host_tabriz/portrait.webp',
    Speaker.hostMashhad => 'assets/characters/host_mashhad/portrait.webp',
    Speaker.hostYazd => 'assets/characters/host_yazd/portrait.webp',
  };

  /// Mouth center as a fraction of the square portrait image.
  Offset get mouthAnchor => switch (this) {
    Speaker.narrator => const Offset(0.500, 0.540),
    Speaker.rahi => const Offset(0.500, 0.575),
    Speaker.nane => const Offset(0.500, 0.545),
    Speaker.osta => const Offset(0.500, 0.545),
    Speaker.hostTehran => const Offset(0.500, 0.520),
    Speaker.hostIsfahan => const Offset(0.500, 0.530),
    Speaker.hostShiraz => const Offset(0.440, 0.520),
    Speaker.hostTabriz => const Offset(0.500, 0.520),
    Speaker.hostMashhad => const Offset(0.500, 0.530),
    Speaker.hostYazd => const Offset(0.500, 0.520),
  };

  /// Mouth width as a fraction of portrait width.
  double get mouthWidth => switch (this) {
    Speaker.narrator => 0.085,
    Speaker.rahi => 0.16,
    Speaker.nane => 0.15,
    Speaker.osta => 0.115,
    Speaker.hostTehran => 0.13,
    Speaker.hostIsfahan => 0.09,
    Speaker.hostShiraz => 0.10,
    Speaker.hostTabriz => 0.12,
    Speaker.hostMashhad => 0.10,
    Speaker.hostYazd => 0.11,
  };

  /// Skin tone around the mouth, for the soft patch under the animated lips.
  /// Sheet mouth-viseme crops, when the character has a supplied
  /// sheet; null means the painted mouth layer is used instead.
  Map<Viseme, String>? get visemeImages => switch (this) {
    Speaker.narrator => const {
      Viseme.closed: 'assets/characters/narrator/mouth_closed.webp',
      Viseme.slight: 'assets/characters/narrator/mouth_slight.webp',
      Viseme.open: 'assets/characters/narrator/mouth_open.webp',
      Viseme.round: 'assets/characters/narrator/mouth_round.webp',
      Viseme.teeth: 'assets/characters/narrator/mouth_teeth.webp',
      Viseme.smile: 'assets/characters/narrator/mouth_teeth.webp',
    },
    Speaker.rahi => const {
      Viseme.closed: 'assets/characters/rahi/mouth_closed.webp',
      Viseme.slight: 'assets/characters/rahi/mouth_slight.webp',
      Viseme.open: 'assets/characters/rahi/mouth_open.webp',
      Viseme.round: 'assets/characters/rahi/mouth_round.webp',
      Viseme.teeth: 'assets/characters/rahi/mouth_teeth.webp',
      Viseme.smile: 'assets/characters/rahi/mouth_teeth.webp',
    },
    Speaker.nane => const {
      Viseme.closed: 'assets/characters/naneh/mouth_closed.webp',
      Viseme.slight: 'assets/characters/naneh/mouth_slight.webp',
      Viseme.open: 'assets/characters/naneh/mouth_open.webp',
      Viseme.round: 'assets/characters/naneh/mouth_round.webp',
      Viseme.teeth: 'assets/characters/naneh/mouth_teeth.webp',
      Viseme.smile: 'assets/characters/naneh/mouth_teeth.webp',
    },
    Speaker.osta => const {
      Viseme.closed: 'assets/characters/osta/mouth_closed.webp',
      Viseme.slight: 'assets/characters/osta/mouth_slight.webp',
      Viseme.open: 'assets/characters/osta/mouth_open.webp',
      Viseme.round: 'assets/characters/osta/mouth_round.webp',
      Viseme.teeth: 'assets/characters/osta/mouth_teeth.webp',
      Viseme.smile: 'assets/characters/osta/mouth_teeth.webp',
    },
    Speaker.hostTehran => const {
      Viseme.closed: 'assets/characters/host_tehran/mouth_closed.webp',
      Viseme.slight: 'assets/characters/host_tehran/mouth_slight.webp',
      Viseme.open: 'assets/characters/host_tehran/mouth_open.webp',
      Viseme.round: 'assets/characters/host_tehran/mouth_round.webp',
      Viseme.teeth: 'assets/characters/host_tehran/mouth_teeth.webp',
      Viseme.smile: 'assets/characters/host_tehran/mouth_teeth.webp',
    },
    Speaker.hostIsfahan => const {
      Viseme.closed: 'assets/characters/host_isfahan/mouth_closed.webp',
      Viseme.slight: 'assets/characters/host_isfahan/mouth_slight.webp',
      Viseme.open: 'assets/characters/host_isfahan/mouth_open.webp',
      Viseme.round: 'assets/characters/host_isfahan/mouth_round.webp',
      Viseme.teeth: 'assets/characters/host_isfahan/mouth_teeth.webp',
      Viseme.smile: 'assets/characters/host_isfahan/mouth_teeth.webp',
    },
    Speaker.hostShiraz => const {
      Viseme.closed: 'assets/characters/host_shiraz/mouth_closed.webp',
      Viseme.slight: 'assets/characters/host_shiraz/mouth_slight.webp',
      Viseme.open: 'assets/characters/host_shiraz/mouth_open.webp',
      Viseme.round: 'assets/characters/host_shiraz/mouth_round.webp',
      Viseme.teeth: 'assets/characters/host_shiraz/mouth_teeth.webp',
      Viseme.smile: 'assets/characters/host_shiraz/mouth_teeth.webp',
    },
    Speaker.hostTabriz => const {
      Viseme.closed: 'assets/characters/host_tabriz/mouth_closed.webp',
      Viseme.slight: 'assets/characters/host_tabriz/mouth_slight.webp',
      Viseme.open: 'assets/characters/host_tabriz/mouth_open.webp',
      Viseme.round: 'assets/characters/host_tabriz/mouth_round.webp',
      Viseme.teeth: 'assets/characters/host_tabriz/mouth_teeth.webp',
      Viseme.smile: 'assets/characters/host_tabriz/mouth_teeth.webp',
    },
    Speaker.hostMashhad => const {
      Viseme.closed: 'assets/characters/host_mashhad/mouth_closed.webp',
      Viseme.slight: 'assets/characters/host_mashhad/mouth_slight.webp',
      Viseme.open: 'assets/characters/host_mashhad/mouth_open.webp',
      Viseme.round: 'assets/characters/host_mashhad/mouth_round.webp',
      Viseme.teeth: 'assets/characters/host_mashhad/mouth_teeth.webp',
      Viseme.smile: 'assets/characters/host_mashhad/mouth_teeth.webp',
    },
    Speaker.hostYazd => const {
      Viseme.closed: 'assets/characters/host_yazd/mouth_closed.webp',
      Viseme.slight: 'assets/characters/host_yazd/mouth_slight.webp',
      Viseme.open: 'assets/characters/host_yazd/mouth_open.webp',
      Viseme.round: 'assets/characters/host_yazd/mouth_round.webp',
      Viseme.teeth: 'assets/characters/host_yazd/mouth_teeth.webp',
      Viseme.smile: 'assets/characters/host_yazd/mouth_teeth.webp',
    },
  };

  /// Eyes-closed expression head used for blinking in the puppet rig.
  String? get blinkPortrait => switch (this) {
    Speaker.narrator => 'assets/characters/narrator/blink.webp',
    Speaker.hostTehran => 'assets/characters/host_tehran/blink.webp',
    Speaker.hostIsfahan => 'assets/characters/host_isfahan/blink.webp',
    Speaker.hostShiraz => 'assets/characters/host_shiraz/blink.webp',
    Speaker.hostTabriz => 'assets/characters/host_tabriz/blink.webp',
    Speaker.hostMashhad => 'assets/characters/host_mashhad/blink.webp',
    Speaker.hostYazd => 'assets/characters/host_yazd/blink.webp',
    Speaker.rahi => 'assets/characters/rahi/blink.webp',
    Speaker.nane => 'assets/characters/naneh/blink.webp',
    Speaker.osta => 'assets/characters/osta/blink.webp',
  };

  /// Mouth patch width as a fraction of the medallion size, matched to
  /// the sheet's own mouth-to-head proportions.
  double get visemePatchFraction => switch (this) {
    Speaker.rahi => 0.56,
    Speaker.nane => 0.52,
    Speaker.osta => 0.58,
    Speaker.narrator => 0.56,
    Speaker.hostTehran => 0.54,
    Speaker.hostIsfahan => 0.52,
    Speaker.hostShiraz => 0.50,
    Speaker.hostTabriz => 0.52,
    Speaker.hostMashhad => 0.50,
    Speaker.hostYazd => 0.52,
  };

  /// Jaw-drop amplitude factor. اوستا's mustache rides with the mouth
  /// crops, so his jaw travel is kept small to stay registered.
  double get jawFactor => switch (this) {
    // Mustache/beard speakers: small jaw travel keeps facial hair
    // registered to the face while talking.
    Speaker.osta ||
    Speaker.narrator ||
    Speaker.hostTehran ||
    Speaker.hostIsfahan ||
    Speaker.hostTabriz ||
    Speaker.hostMashhad ||
    Speaker.hostYazd => 0.35,
    _ => 1.0,
  };

  Color get mouthSkin => switch (this) {
    Speaker.narrator => const Color(0xFFE3AC7E),
    Speaker.rahi => const Color(0xFFF4BC8E),
    Speaker.nane => const Color(0xFFEABD97),
    Speaker.osta => const Color(0xFFE2A173),
    Speaker.hostTehran => const Color(0xFFF0B183),
    Speaker.hostIsfahan => const Color(0xFFF6C9A3),
    Speaker.hostShiraz => const Color(0xFFF7C9A8),
    Speaker.hostTabriz => const Color(0xFFEDB58C),
    Speaker.hostMashhad => const Color(0xFFE8B48E),
    Speaker.hostYazd => const Color(0xFFE5A87B),
  };

  Color get lipColor => switch (this) {
    Speaker.narrator => const Color(0xFF9C5A44),
    Speaker.rahi => const Color(0xFFB85C48),
    Speaker.nane => const Color(0xFFA85A4C),
    Speaker.osta => const Color(0xFF9C5540),
    Speaker.hostTehran => const Color(0xFFA85A44),
    Speaker.hostIsfahan => const Color(0xFFB46655),
    Speaker.hostShiraz => const Color(0xFFB86A5C),
    Speaker.hostTabriz => const Color(0xFF9C5540),
    Speaker.hostMashhad => const Color(0xFF9C5A44),
    Speaker.hostYazd => const Color(0xFF9C5540),
  };

  static Speaker fromName(String name) => switch (name) {
    'ننه‌قصه' => Speaker.nane,
    'اوستا' => Speaker.osta,
    'رهی' => Speaker.rahi,
    'برزو' => Speaker.hostTehran,
    'کمال' => Speaker.hostIsfahan,
    'گل‌محمد' => Speaker.hostShiraz,
    'رضا' => Speaker.hostTabriz,
    'مش‌حسن' => Speaker.hostMashhad,
    'یزدان' => Speaker.hostYazd,
    _ => Speaker.narrator,
  };
}
