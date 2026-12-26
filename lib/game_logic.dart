// Core, UI-free game logic for Safar Vazheha.
//
// Persian normalization, letter-multiset checks, scoring and the
// deterministic daily challenge live here so they can be unit-tested
// without widgets.

class LevelData {
  final String letters;
  final List<String> targets;
  final List<String> extras;
  const LevelData({
    required this.letters,
    required this.targets,
    required this.extras,
  });
}

class ChapterData {
  final String city;
  final String tagline;
  final int startLevel; // inclusive, 0-based
  final int endLevel; // exclusive
  const ChapterData(this.city, this.tagline, this.startLevel, this.endLevel);
  int get levelCount => endLevel - startLevel;
}

/// Six city chapters over the 100 generated levels (difficulty rises with
/// letter count, so later cities are genuinely harder).
const List<ChapterData> kChapters = [
  ChapterData('تهران', 'آغاز سفر از پایتخت', 0, 17),
  ChapterData('اصفهان', 'نصف جهان و واژه‌هایش', 17, 34),
  ChapterData('شیراز', 'شهر شعر و بهارنارنج', 34, 51),
  ChapterData('تبریز', 'شهر اولین‌ها', 51, 68),
  ChapterData('مشهد', 'سفر به خراسان', 68, 85),
  ChapterData('یزد', 'شهر بادگیرها، پایان راه', 85, 100),
];

/// Normalize Persian/Arabic variants so equivalent spellings match:
/// ي→ی، ك→ک، ة→ه، ؤ→و، إ/أ→ا، removes ZWNJ, tatweel and vowel marks.
String normalizeFa(String input) {
  final b = StringBuffer();
  for (final rune in input.runes) {
    var c = String.fromCharCode(rune);
    switch (c) {
      case 'ي':
        c = 'ی';
        break;
      case 'ك':
        c = 'ک';
        break;
      case 'ة':
        c = 'ه';
        break;
      case 'ؤ':
        c = 'و';
        break;
      case 'إ':
      case 'أ':
        c = 'ا';
        break;
      case '‌': // ZWNJ
      case 'ـ': // tatweel
      case 'ً':
      case 'ٌ':
      case 'ٍ':
      case 'َ':
      case 'ُ':
      case 'ِ':
      case 'ّ':
      case 'ْ':
        continue;
    }
    b.write(c);
  }
  return b.toString().trim();
}

Map<String, int> letterCounts(String s) {
  final m = <String, int>{};
  for (final ch in normalizeFa(s).split('')) {
    if (ch.isEmpty) continue;
    m[ch] = (m[ch] ?? 0) + 1;
  }
  return m;
}

/// True when [word] can be built from [letters], respecting counts.
bool isConstructible(String word, String letters) {
  final avail = letterCounts(letters);
  for (final e in letterCounts(word).entries) {
    if ((avail[e.key] ?? 0) < e.value) return false;
  }
  return true;
}

/// Coins for a found word: longer words pay more.
int coinsForWord(String word) {
  final n = normalizeFa(word).length;
  if (n <= 3) return 5;
  if (n == 4) return 10;
  if (n == 5) return 15;
  if (n == 6) return 25;
  return 40;
}

const int kHintLetterCost = 30;
const int kHintWordCost = 80;
const int kExtraWordCoins = 8;
const int kLevelWinBaseCoins = 50;

/// Stars: 3 when solved with at most one hint, 2 with a few, else 1.
int starsForHints(int hintsUsed) {
  if (hintsUsed <= 1) return 3;
  if (hintsUsed <= 4) return 2;
  return 1;
}

/// Persian digits for display: 123 -> ۱۲۳, with thousands separator ٬.
String faNum(num value) {
  const digits = ['۰', '۱', '۲', '۳', '۴', '۵', '۶', '۷', '۸', '۹'];
  final s = value.toInt().toString();
  final out = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) out.write('٬');
    out.write(digits[int.parse(s[i])]);
  }
  return out.toString();
}

/// Deterministic daily-challenge seed from a date (same for every player
/// on the same calendar day, no server needed).
int dailySeed(DateTime date) => date.year * 372 + date.month * 31 + date.day;

/// Pick the daily letters from [pool] deterministically by date.
/// [pool] entries are letter strings (level letter sets).
String dailyLetters(DateTime date, List<String> pool) {
  if (pool.isEmpty) return '';
  var x = dailySeed(date);
  // Small LCG so consecutive days do not simply step by one.
  x = (x * 1103515245 + 12345) & 0x7fffffff;
  x = (x * 1103515245 + 12345) & 0x7fffffff;
  return pool[x % pool.length];
}

/// Streak update: returns the new streak given the last played day.
int nextStreak({
  required DateTime today,
  required DateTime? lastPlayed,
  required int currentStreak,
}) {
  if (lastPlayed == null) return 1;
  final t = DateTime(today.year, today.month, today.day);
  final l = DateTime(lastPlayed.year, lastPlayed.month, lastPlayed.day);
  final diff = t.difference(l).inDays;
  if (diff == 0) return currentStreak < 1 ? 1 : currentStreak;
  if (diff == 1) return currentStreak + 1;
  return 1;
}
