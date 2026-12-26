import '../game_logic.dart';

/// Hidden discovery content (original to «سفر واژه‌ها»):
/// - «گنجینهٔ واژه‌ها»: extra valid words in every level (see levels.dart).
/// - One secret word per chapter, hidden in a designated level. Finding it
///   awards bonus coins once, unlocks that chapter's hidden level, and
///   adds a postcard to the travel album.
/// - One hidden level per chapter with a bigger first-completion reward.
/// Secret/hidden words pass the same constructibility + normalization
/// validation as targets (covered by tests) and never block main progress.

const int kSecretWordCoins = 200;
const int kHiddenLevelBaseCoins = 150;
const int kDailySecretCoins = 60;

class SecretWord {
  final int chapterIndex;
  final int levelIndex; // main level where the word is hidden
  final String word;
  final String postcardTitle;
  final String postcardText;
  const SecretWord({
    required this.chapterIndex,
    required this.levelIndex,
    required this.word,
    required this.postcardTitle,
    required this.postcardText,
  });
}

const List<SecretWord> kSecrets = [
  SecretWord(
    chapterIndex: 0,
    levelIndex: 4,
    word: 'سفر',
    postcardTitle: 'کارت‌پستال تهران',
    postcardText: 'هر سفر بزرگی از یک واژهٔ کوچک شروع می‌شود.',
  ),
  SecretWord(
    chapterIndex: 1,
    levelIndex: 24,
    word: 'منار',
    postcardTitle: 'کارت‌پستال اصفهان',
    postcardText: 'منارهای اصفهان هنوز قصهٔ شهر را برای مسافرها می‌گویند.',
  ),
  SecretWord(
    chapterIndex: 2,
    levelIndex: 37,
    word: 'ارم',
    postcardTitle: 'کارت‌پستال شیراز',
    postcardText: 'باغ ارم، جایی که بهار شیراز خانه دارد.',
  ),
  SecretWord(
    chapterIndex: 3,
    levelIndex: 59,
    word: 'ارک',
    postcardTitle: 'کارت‌پستال تبریز',
    postcardText: 'ارگ تبریز، نگهبان پیر و باوقار شهر.',
  ),
  SecretWord(
    chapterIndex: 4,
    levelIndex: 73,
    word: 'نادر',
    postcardTitle: 'کارت‌پستال مشهد',
    postcardText: 'یادگار نادرشاه در قلب مشهد هنوز پابرجاست.',
  ),
  SecretWord(
    chapterIndex: 5,
    levelIndex: 90,
    word: 'کویر',
    postcardTitle: 'کارت‌پستال یزد',
    postcardText: 'کویر یزد، دریای شن و ستاره.',
  ),
];

SecretWord? secretForLevel(int levelIndex) {
  for (final s in kSecrets) {
    if (s.levelIndex == levelIndex) return s;
  }
  return null;
}

/// Hidden levels live after the main levels: index = kLevels.length + chapter.
/// Their targets/extras are validated like main levels.
const List<LevelData> kHiddenLevels = [
  // تهران: بازار
  LevelData(
    letters: 'یاهارازب',
    targets: ['باز', 'بهار', 'بازی', 'زیبا', 'ابری', 'بازار'],
    extras: ['ابر'],
  ),
  // اصفهان: کاروانسرا
  LevelData(
    letters: 'ارسناوارک',
    targets: ['نور', 'انار', 'کنار', 'کارون', 'کاروانسرا'],
    extras: ['ارک', 'سرو', 'کار'],
  ),
  // شیراز: بهارنارنج
  LevelData(
    letters: 'جنرانراهب',
    targets: ['انار', 'بهار', 'برنج', 'باران', 'انبار', 'اجاره'],
    extras: ['ابر', 'برج', 'نان', 'هنر', 'ناهار', 'جهان'],
  ),
  // تبریز: گلستان
  LevelData(
    letters: 'اهناتسلگ',
    targets: ['سال', 'سنگ', 'لانه', 'استان', 'گلستان'],
    extras: ['گلها', 'هتل'],
  ),
  // مشهد: زعفران
  LevelData(
    letters: 'اهنارفعز',
    targets: ['انار', 'هنر', 'ارزان', 'ناهار', 'زرافه', 'زعفران'],
    extras: [],
  ),
  // یزد: بادگیر
  LevelData(
    letters: 'اهریگداب',
    targets: [
      'باد',
      'برگ',
      'دریا',
      'گربه',
      'بیدار',
      'درگاه',
      'اداره',
      'بادگیر',
    ],
    extras: ['ابر', 'ارگ', 'بید', 'بهار', 'ابری', 'گاهی'],
  ),
];
