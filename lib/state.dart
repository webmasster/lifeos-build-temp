import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/achievements.dart';
import 'data/lines.dart';
import 'data/hidden.dart';
import 'data/levels.dart';
import 'game_logic.dart';

/// Persistent player state: progress, coins, stars, settings, daily streak.
/// Stored locally with SharedPreferences; the core game is fully offline.
class GameState extends ChangeNotifier {
  static const _kCoins = 'coins';
  static const _kStars = 'stars_json';
  static const _kLargeFont = 'large_font';
  static const _kAdsRemoved = 'ads_removed';
  static const _kDailyStreak = 'daily_streak';
  static const _kDailyLast = 'daily_last';
  static const _kDailyBest = 'daily_best';
  static const _kSeenTutorial = 'seen_tutorial';
  static const _kFoundExtras = 'found_extras_json';
  static const _kSecretsFound = 'secrets_found_json';
  static const _kDailySecretDate = 'daily_secret_date';
  static const _kStats = 'stats_json';
  static const _kAchievements = 'achievements_json';
  static const _kStorySeen = 'story_seen_json';
  static const _kNarratorVoice = 'narrator_voice';
  static const _kMoments = 'moments_json';
  static const _kMusicTrack = 'music_track';
  static const _kMusicVolume = 'music_volume';
  static const _kSfxOn = 'sfx_on';

  SharedPreferences? _prefs;
  bool loaded = false;

  int coins = 200;
  Map<int, int> stars = {}; // level index -> 1..3
  bool largeFont = false;
  bool adsRemoved = false;
  int dailyStreak = 0;
  DateTime? dailyLastPlayed;
  int dailyBest = 0;
  bool seenTutorial = false;

  /// «گنجینهٔ واژه‌ها»: extra words ever found, per level index.
  Map<int, Set<String>> foundExtras = {};

  /// Chapter indices whose secret word has been found.
  Set<int> secretsFound = {};

  String? dailySecretDate; // yyyy-mm-dd of last daily-secret claim

  // Lifetime stats (achievements + story).
  int wordsFound = 0;
  int maxWordLength = 0;
  int noHintLevels = 0;
  int fastLevels = 0;
  int coinsEarned = 0;
  int dailySecretCount = 0;
  int bestStreak = 0;

  // Player profile + timed duel («رقابت زمانی»).
  String playerName = 'مسافر';
  int avatarIndex = 1; // legacy cast portrait (kept for save compat)
  int avatarFrame = 0; // frame part 0..3 from the avatar-parts sheet
  int avatarFace = 0; // face part 0..3
  int avatarHat = 0; // hat part 0..3
  int avatarOutfit = 0; // outfit part 0..3
  int duelWins = 0;
  int duelBestScore = 0;
  int duelStreak = 0;
  int duelBestStreak = 0;

  /// Achievement id -> unlock date (ISO). Rewards granted exactly once.
  Map<String, String> unlockedAchievements = {};

  /// Newly unlocked achievements waiting for their celebration toast.
  final List<String> pendingAchievements = [];

  /// Chapters whose story intro has been shown.
  Set<int> storySeen = {};

  /// Narrator read-aloud (device TTS, fa-IR where available).
  /// On by default so the storyteller speaks; the player can mute it and
  /// the choice is remembered.
  bool narratorVoice = true;

  /// Music: 0 caravan, 1 night story, 2 bazaar, 3 off (SvAudio).
  int musicTrack = 0;
  double musicVolume = 0.7;
  bool sfxOn = true;

  /// «لحظه‌های من»: unlocked funny lines the player can re-view/share.
  /// Each: {speaker, line, event, rare, date}. Capped, deduped by line.
  List<Map<String, Object?>> moments = [];

  int get totalLevels => kLevels.length;
  int get completedLevels => stars.keys.where((i) => i < totalLevels).length;
  int get totalExtrasFound =>
      foundExtras.values.fold(0, (a, s) => a + s.length);

  bool isHiddenLevel(int level) => level >= totalLevels;
  int hiddenLevelIndex(int chapter) => totalLevels + chapter;
  bool hiddenUnlocked(int chapter) => secretsFound.contains(chapter);
  bool hiddenDone(int chapter) => stars.containsKey(hiddenLevelIndex(chapter));
  int get hiddenDoneCount =>
      [for (var i = 0; i < kChapters.length; i++) i].where(hiddenDone).length;
  int get threeStarLevels => stars.values.where((v) => v >= 3).length;
  ChapterData chapterAt(int i) => kChapters[i];
  bool get hasPerfectChapter =>
      kChapters.any((c) => chapterStars(c) >= c.levelCount * 3);
  Set<int> get chaptersComplete => {
    for (var i = 0; i < kChapters.length; i++)
      if (chapterCompleted(kChapters[i]) >= kChapters[i].levelCount) i,
  };
  Set<int> get hiddenDoneChapters => {
    for (var i = 0; i < kChapters.length; i++)
      if (hiddenDone(i)) i,
  };
  int get totalStars => stars.values.fold(0, (a, b) => a + b);

  /// Highest unlocked level index (0-based). Level i unlocks when i-1 done.
  int get unlockedUpTo {
    var i = 0;
    while (i < totalLevels && stars.containsKey(i)) {
      i++;
    }
    return i >= totalLevels ? totalLevels - 1 : i;
  }

  bool isUnlocked(int level) {
    if (isHiddenLevel(level)) return hiddenUnlocked(level - totalLevels);
    return level <= unlockedUpTo || stars.containsKey(level);
  }

  int chapterCompleted(ChapterData c) =>
      stars.keys.where((i) => i >= c.startLevel && i < c.endLevel).length;

  int chapterStars(ChapterData c) => stars.entries
      .where((e) => e.key >= c.startLevel && e.key < c.endLevel)
      .fold(0, (a, e) => a + e.value);

  bool chapterUnlocked(int chapterIndex) {
    if (chapterIndex == 0) return true;
    return isUnlocked(kChapters[chapterIndex].startLevel);
  }

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();
    final p = _prefs!;
    coins = p.getInt(_kCoins) ?? 200;
    largeFont = p.getBool(_kLargeFont) ?? false;
    narratorVoice = p.getBool(_kNarratorVoice) ?? true;
    musicTrack = (p.getInt(_kMusicTrack) ?? 0).clamp(0, 3);
    musicVolume = (p.getDouble(_kMusicVolume) ?? 0.7).clamp(0, 1);
    sfxOn = p.getBool(_kSfxOn) ?? true;
    adsRemoved = p.getBool(_kAdsRemoved) ?? false;
    dailyStreak = p.getInt(_kDailyStreak) ?? 0;
    dailyBest = p.getInt(_kDailyBest) ?? 0;
    seenTutorial = p.getBool(_kSeenTutorial) ?? false;
    final last = p.getString(_kDailyLast);
    dailyLastPlayed = last == null ? null : DateTime.tryParse(last);
    final raw = p.getString(_kStars);
    if (raw != null && raw.isNotEmpty) {
      try {
        final map = jsonDecode(raw) as Map<String, dynamic>;
        stars = map.map((k, v) => MapEntry(int.parse(k), (v as num).toInt()));
      } catch (_) {
        stars = {};
      }
    }
    dailySecretDate = p.getString(_kDailySecretDate);
    final rawExtras = p.getString(_kFoundExtras);
    if (rawExtras != null && rawExtras.isNotEmpty) {
      try {
        final map = jsonDecode(rawExtras) as Map<String, dynamic>;
        foundExtras = map.map(
          (k, v) => MapEntry(
            int.parse(k),
            (v as List).map((e) => e.toString()).toSet(),
          ),
        );
      } catch (_) {
        foundExtras = {};
      }
    }
    final rawSecrets = p.getString(_kSecretsFound);
    if (rawSecrets != null && rawSecrets.isNotEmpty) {
      try {
        secretsFound = (jsonDecode(rawSecrets) as List)
            .map((e) => (e as num).toInt())
            .toSet();
      } catch (_) {
        secretsFound = {};
      }
    }
    final rawStats = p.getString(_kStats);
    if (rawStats != null && rawStats.isNotEmpty) {
      try {
        final m = jsonDecode(rawStats) as Map<String, dynamic>;
        wordsFound = (m['wordsFound'] as num?)?.toInt() ?? 0;
        maxWordLength = (m['maxWordLength'] as num?)?.toInt() ?? 0;
        noHintLevels = (m['noHintLevels'] as num?)?.toInt() ?? 0;
        fastLevels = (m['fastLevels'] as num?)?.toInt() ?? 0;
        coinsEarned = (m['coinsEarned'] as num?)?.toInt() ?? 0;
        dailySecretCount = (m['dailySecretCount'] as num?)?.toInt() ?? 0;
        bestStreak = (m['bestStreak'] as num?)?.toInt() ?? 0;
        playerName = (m['playerName'] as String?) ?? 'مسافر';
        avatarIndex = (m['avatarIndex'] as num?)?.toInt() ?? 1;
        avatarFrame = (m['avatarFrame'] as num?)?.toInt() ?? 0;
        avatarFace = (m['avatarFace'] as num?)?.toInt() ?? 0;
        avatarHat = (m['avatarHat'] as num?)?.toInt() ?? 0;
        avatarOutfit = (m['avatarOutfit'] as num?)?.toInt() ?? 0;
        duelWins = (m['duelWins'] as num?)?.toInt() ?? 0;
        duelBestScore = (m['duelBestScore'] as num?)?.toInt() ?? 0;
        duelStreak = (m['duelStreak'] as num?)?.toInt() ?? 0;
        duelBestStreak = (m['duelBestStreak'] as num?)?.toInt() ?? 0;
      } catch (_) {}
    }
    if (dailyStreak > bestStreak) bestStreak = dailyStreak;
    final rawAch = p.getString(_kAchievements);
    if (rawAch != null && rawAch.isNotEmpty) {
      try {
        unlockedAchievements = (jsonDecode(rawAch) as Map<String, dynamic>).map(
          (k, v) => MapEntry(k, v.toString()),
        );
      } catch (_) {
        unlockedAchievements = {};
      }
    }
    final rawStory = p.getString(_kStorySeen);
    if (rawStory != null && rawStory.isNotEmpty) {
      try {
        storySeen = (jsonDecode(rawStory) as List)
            .map((e) => (e as num).toInt())
            .toSet();
      } catch (_) {
        storySeen = {};
      }
    }
    final rawMoments = p.getString(_kMoments);
    if (rawMoments != null && rawMoments.isNotEmpty) {
      try {
        moments = (jsonDecode(rawMoments) as List)
            .map((e) => Map<String, Object?>.from(e as Map))
            .toList();
      } catch (_) {
        moments = [];
      }
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final p = _prefs;
    if (p == null) return;
    await p.setInt(_kCoins, coins);
    await p.setBool(_kLargeFont, largeFont);
    await p.setBool(_kNarratorVoice, narratorVoice);
    await p.setInt(_kMusicTrack, musicTrack);
    await p.setDouble(_kMusicVolume, musicVolume);
    await p.setBool(_kSfxOn, sfxOn);
    await p.setString(_kMoments, jsonEncode(moments));
    await p.setBool(_kAdsRemoved, adsRemoved);
    await p.setInt(_kDailyStreak, dailyStreak);
    await p.setInt(_kDailyBest, dailyBest);
    await p.setBool(_kSeenTutorial, seenTutorial);
    if (dailyLastPlayed != null) {
      await p.setString(_kDailyLast, dailyLastPlayed!.toIso8601String());
    }
    if (dailySecretDate != null) {
      await p.setString(_kDailySecretDate, dailySecretDate!);
    }
    await p.setString(
      _kFoundExtras,
      jsonEncode(foundExtras.map((k, v) => MapEntry(k.toString(), v.toList()))),
    );
    await p.setString(_kSecretsFound, jsonEncode(secretsFound.toList()));
    await p.setString(
      _kStats,
      jsonEncode({
        'wordsFound': wordsFound,
        'maxWordLength': maxWordLength,
        'noHintLevels': noHintLevels,
        'fastLevels': fastLevels,
        'coinsEarned': coinsEarned,
        'dailySecretCount': dailySecretCount,
        'bestStreak': bestStreak,
        'playerName': playerName,
        'avatarIndex': avatarIndex,
        'avatarFrame': avatarFrame,
        'avatarFace': avatarFace,
        'avatarHat': avatarHat,
        'avatarOutfit': avatarOutfit,
        'duelWins': duelWins,
        'duelBestScore': duelBestScore,
        'duelStreak': duelStreak,
        'duelBestStreak': duelBestStreak,
      }),
    );
    await p.setString(_kAchievements, jsonEncode(unlockedAchievements));
    await p.setString(_kStorySeen, jsonEncode(storySeen.toList()));
    await p.setString(
      _kStars,
      jsonEncode(stars.map((k, v) => MapEntry(k.toString(), v))),
    );
  }

  /// Earn coins through gameplay (never purchases): tracked for the
  /// economy achievements, then achievements are re-checked.
  void _earn(int amount) {
    if (amount <= 0) return;
    coins += amount;
    coinsEarned += amount;
  }

  void saveProfile({
    String? name,
    int? avatar,
    int? frame,
    int? face,
    int? hat,
    int? outfit,
  }) {
    if (name != null && name.trim().isNotEmpty) playerName = name.trim();
    if (avatar != null) avatarIndex = avatar;
    if (frame != null) avatarFrame = frame.clamp(0, 3);
    if (face != null) avatarFace = face.clamp(0, 3);
    if (hat != null) avatarHat = hat.clamp(0, 3);
    if (outfit != null) avatarOutfit = outfit.clamp(0, 3);
    notifyListeners();
    _save();
  }

  /// Record a finished timed duel. [won] = beat the challenge target
  /// (or the async opponent's score). Returns prize coins granted.
  int recordDuel({required int score, required bool won}) {
    if (score > duelBestScore) duelBestScore = score;
    var prize = 0;
    if (won) {
      duelWins++;
      duelStreak++;
      if (duelStreak > duelBestStreak) duelBestStreak = duelStreak;
      prize = score >= 900
          ? 150
          : score >= 600
          ? 100
          : score >= 350
          ? 60
          : 30;
      _earn(prize);
    } else {
      duelStreak = 0;
    }
    checkAchievements();
    notifyListeners();
    _save();
    return prize;
  }

  void addCoins(int amount) {
    _earn(amount);
    checkAchievements();
    notifyListeners();
    _save();
  }

  /// Unlock every achievement whose condition is now met. Each reward is
  /// granted exactly once; new unlocks queue for the celebration toast.
  List<String> checkAchievements() {
    final newly = <String>[];
    var changed = true;
    while (changed) {
      changed = false;
      for (final a in kAchievements) {
        if (unlockedAchievements.containsKey(a.id)) continue;
        if (a.progress(this) >= a.target) {
          unlockedAchievements[a.id] = DateTime.now().toIso8601String();
          pendingAchievements.add(a.id);
          newly.add(a.id);
          _earn(a.tier.rewardCoins);
          changed = true;
        }
      }
    }
    if (newly.isNotEmpty) {
      notifyListeners();
      _save();
    }
    return newly;
  }

  void recordWord(String word) {
    wordsFound++;
    if (word.length > maxWordLength) maxWordLength = word.length;
    checkAchievements();
    _save();
  }

  void recordWords(int count, int longest) {
    wordsFound += count;
    if (longest > maxWordLength) maxWordLength = longest;
    checkAchievements();
    _save();
  }

  /// Skill stats for a finished level (first completion only counts for
  /// no-hint/fast so replays cannot farm them).
  void recordLevelSkill({
    required bool firstCompletion,
    required int hintsUsed,
    required Duration elapsed,
  }) {
    if (!firstCompletion) return;
    if (hintsUsed == 0) noHintLevels++;
    if (elapsed.inSeconds < 90) fastLevels++;
    checkAchievements();
    _save();
  }

  /// Record a funny moment for the gallery (deduped, newest first).
  void recordMoment(ReactionEvent event, ReactionLine line) {
    if (moments.any((m) => m['line'] == line.line)) return;
    moments.insert(0, {
      'speaker': line.speaker,
      'line': line.line,
      'event': event.name,
      'rare': line.rare,
      'date': DateTime.now().toIso8601String(),
    });
    if (moments.length > 100) moments = moments.sublist(0, 100);
    notifyListeners();
    _save();
  }

  void setNarratorVoice(bool v) {
    narratorVoice = v;
    notifyListeners();
    _save();
  }

  void setMusicTrack(int v) {
    musicTrack = v.clamp(0, 3);
    notifyListeners();
    _save();
  }

  void setMusicVolume(double v) {
    musicVolume = v.clamp(0, 1);
    notifyListeners();
    _save();
  }

  void setSfxOn(bool v) {
    sfxOn = v;
    notifyListeners();
    _save();
  }

  void markStorySeen(int chapter) {
    if (storySeen.add(chapter)) {
      notifyListeners();
      _save();
    }
  }

  /// Spend coins if affordable. Returns false (and changes nothing) if not.
  bool spendCoins(int amount) {
    if (coins < amount) return false;
    coins -= amount;
    notifyListeners();
    _save();
    return true;
  }

  /// Record a level win. Returns coins awarded for this completion
  /// (first completion pays full; replays pay a small bonus only when
  /// improving stars, so grinding one level cannot farm coins).
  int completeLevel(int level, int earnedStars) {
    final prev = stars[level] ?? 0;
    var award = 0;
    if (prev == 0) {
      award = isHiddenLevel(level)
          ? kHiddenLevelBaseCoins + earnedStars * 20
          : kLevelWinBaseCoins + earnedStars * 10;
    } else if (earnedStars > prev) {
      award = (earnedStars - prev) * 10;
    }
    if (earnedStars > prev) stars[level] = earnedStars;
    _earn(award);
    checkAchievements();
    notifyListeners();
    _save();
    return award;
  }

  /// Record an extra (treasury) word. Awards coins only the first time
  /// this word is ever found in this level, so it cannot be farmed.
  /// Returns coins awarded (0 if already in the treasury).
  int recordExtraWord(int level, String word) {
    final set = foundExtras.putIfAbsent(level, () => {});
    if (set.contains(word)) return 0;
    set.add(word);
    _earn(kExtraWordCoins);
    checkAchievements();
    notifyListeners();
    _save();
    return kExtraWordCoins;
  }

  int extrasFoundIn(int level) => foundExtras[level]?.length ?? 0;

  /// Record a chapter secret word. First find only: bonus coins, postcard,
  /// and the chapter hidden level unlocks. Returns coins awarded.
  int recordSecretWord(int chapter) {
    if (secretsFound.contains(chapter)) return 0;
    secretsFound.add(chapter);
    _earn(kSecretWordCoins);
    checkAchievements();
    notifyListeners();
    _save();
    return kSecretWordCoins;
  }

  /// Daily secret bonus: once per calendar day. Returns coins awarded.
  int claimDailySecret(DateTime day) {
    final key =
        '${day.year}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}';
    if (dailySecretDate == key) return 0;
    dailySecretDate = key;
    dailySecretCount++;
    _earn(kDailySecretCoins);
    checkAchievements();
    notifyListeners();
    _save();
    return kDailySecretCoins;
  }

  void setLargeFont(bool v) {
    largeFont = v;
    notifyListeners();
    _save();
  }

  void markTutorialSeen() {
    seenTutorial = true;
    notifyListeners();
    _save();
  }

  /// Record a finished daily challenge. Returns coins awarded.
  int completeDaily(int score) {
    final today = DateTime.now();
    final alreadyToday =
        dailyLastPlayed != null &&
        dailyLastPlayed!.year == today.year &&
        dailyLastPlayed!.month == today.month &&
        dailyLastPlayed!.day == today.day;
    dailyStreak = nextStreak(
      today: today,
      lastPlayed: dailyLastPlayed,
      currentStreak: dailyStreak,
    );
    dailyLastPlayed = today;
    if (score > dailyBest) dailyBest = score;
    if (dailyStreak > bestStreak) bestStreak = dailyStreak;
    final award = alreadyToday ? 0 : 30 + score * 2;
    _earn(award);
    checkAchievements();
    notifyListeners();
    _save();
    return award;
  }

  bool get dailyDoneToday {
    final d = dailyLastPlayed;
    if (d == null) return false;
    final t = DateTime.now();
    return d.year == t.year && d.month == t.month && d.day == t.day;
  }
}
