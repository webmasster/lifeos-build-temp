import 'dart:convert';

/// Timed-duel («رقابت زمانی») service interface.
///
/// Live online play needs a deployed game server (accounts, matchmaking,
/// server-side scoring/anti-cheat, leaderboard storage). Until that
/// server exists this interface is served locally: escalating timed
/// rounds against a target score, plus async challenges exchanged as
/// shareable codes. No fake opponents, rankings or prizes are shown.
abstract interface class DuelService {
  bool get onlineAvailable;
  String encodeChallenge({
    required String playerName,
    required int score,
    required int tier,
  });
  DuelChallenge? decodeChallenge(String code);
}

class DuelChallenge {
  final String playerName;
  final int score;
  final int tier;
  const DuelChallenge({
    required this.playerName,
    required this.score,
    required this.tier,
  });
}

class LocalDuelService implements DuelService {
  const LocalDuelService();

  @override
  bool get onlineAvailable => false;

  @override
  String encodeChallenge({
    required String playerName,
    required int score,
    required int tier,
  }) {
    final payload = jsonEncode({'n': playerName, 's': score, 't': tier});
    return 'SV1-${base64Url.encode(utf8.encode(payload))}';
  }

  @override
  DuelChallenge? decodeChallenge(String code) {
    try {
      final trimmed = code.trim();
      if (!trimmed.startsWith('SV1-')) return null;
      final payload = utf8.decode(base64Url.decode(trimmed.substring(4)));
      final map = jsonDecode(payload) as Map<String, dynamic>;
      return DuelChallenge(
        playerName: (map['n'] as String?) ?? 'مسافر',
        score: (map['s'] as num?)?.toInt() ?? 0,
        tier: (map['t'] as num?)?.toInt() ?? 0,
      );
    } catch (_) {
      return null;
    }
  }
}

/// Escalating timed tiers: less time pressure early, harder targets
/// and bigger letter sets as the player climbs.
class DuelTier {
  final String name;
  final int seconds;
  final int targetScore;
  final int minLevel;
  final int maxLevel;
  const DuelTier({
    required this.name,
    required this.seconds,
    required this.targetScore,
    required this.minLevel,
    required this.maxLevel,
  });
}

const kDuelTiers = [
  DuelTier(
    name: 'آغازین',
    seconds: 90,
    targetScore: 300,
    minLevel: 0,
    maxLevel: 24,
  ),
  DuelTier(
    name: 'میانی',
    seconds: 75,
    targetScore: 500,
    minLevel: 25,
    maxLevel: 59,
  ),
  DuelTier(
    name: 'حرفه‌ای',
    seconds: 60,
    targetScore: 700,
    minLevel: 60,
    maxLevel: 99,
  ),
];
