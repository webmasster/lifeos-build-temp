import 'package:flutter/material.dart';

import '../state.dart';

/// Achievements («افتخارهای سفر»): 37 badges across story, words, hidden
/// content, daily, skill and economy. None requires a purchase or an ad.
/// Rewards are granted exactly once by GameState.checkAchievements().
enum AchievementTier { bronze, silver, gold }

extension AchievementTierFa on AchievementTier {
  String get label => switch (this) {
    AchievementTier.bronze => 'برنزی',
    AchievementTier.silver => 'نقره‌ای',
    AchievementTier.gold => 'طلایی',
  };
  int get rewardCoins => switch (this) {
    AchievementTier.bronze => 30,
    AchievementTier.silver => 60,
    AchievementTier.gold => 120,
  };
  Color get color => switch (this) {
    AchievementTier.bronze => const Color(0xFFB07A45),
    AchievementTier.silver => const Color(0xFF8FA3AD),
    AchievementTier.gold => const Color(0xFFD9A441),
  };
}

class Achievement {
  final String id;
  final String category;
  final AchievementTier tier;
  final String name;
  final String description;
  final IconData icon;
  final int target;
  final int Function(GameState state) progress;
  const Achievement({
    required this.id,
    required this.category,
    required this.tier,
    required this.name,
    required this.description,
    required this.icon,
    required this.target,
    required this.progress,
  });
}

int _chapterDone(GameState s, int i) =>
    s.chapterCompleted(s.chapterAt(i)) >= s.chapterAt(i).levelCount ? 1 : 0;

final List<Achievement> kAchievements = [
  // ---- داستان سفر (story) ----
  Achievement(
    id: 'first_level',
    category: 'داستان سفر',
    tier: AchievementTier.bronze,
    name: 'اولین قدم',
    description: 'اولین مرحلهٔ سفر را تمام کن.',
    icon: Icons.flag_rounded,
    target: 1,
    progress: (s) => s.completedLevels,
  ),
  for (var i = 0; i < 6; i++)
    Achievement(
      id: 'city_$i',
      category: 'داستان سفر',
      tier: i < 2
          ? AchievementTier.bronze
          : i < 4
          ? AchievementTier.silver
          : AchievementTier.gold,
      name: 'مسافر ${['تهران', 'اصفهان', 'شیراز', 'تبریز', 'مشهد', 'یزد'][i]}',
      description:
          'همهٔ مرحله‌های ${['تهران', 'اصفهان', 'شیراز', 'تبریز', 'مشهد', 'یزد'][i]} را تمام کن.',
      icon: Icons.location_city_rounded,
      target: 1,
      progress: (s) => _chapterDone(s, i),
    ),
  Achievement(
    id: 'all_levels',
    category: 'داستان سفر',
    tier: AchievementTier.gold,
    name: 'نگهبان واژه‌ها',
    description: 'هر ۱۰۰ مرحلهٔ سفر را تمام کن.',
    icon: Icons.menu_book_rounded,
    target: 100,
    progress: (s) => s.completedLevels,
  ),
  Achievement(
    id: 'chapter_perfect',
    category: 'داستان سفر',
    tier: AchievementTier.gold,
    name: 'شهر بی‌نقص',
    description: 'در یک شهر، همهٔ ستاره‌ها را بگیر.',
    icon: Icons.stars_rounded,
    target: 1,
    progress: (s) => s.hasPerfectChapter ? 1 : 0,
  ),
  Achievement(
    id: 'stars_100',
    category: 'داستان سفر',
    tier: AchievementTier.silver,
    name: 'ستاره‌چین',
    description: '۱۰۰ ستاره جمع کن.',
    icon: Icons.star_rounded,
    target: 100,
    progress: (s) => s.totalStars,
  ),
  Achievement(
    id: 'stars_250',
    category: 'داستان سفر',
    tier: AchievementTier.gold,
    name: 'آسمان پرستاره',
    description: '۲۵۰ ستاره جمع کن.',
    icon: Icons.auto_awesome_rounded,
    target: 250,
    progress: (s) => s.totalStars,
  ),
  // ---- واژه‌ها (words) ----
  Achievement(
    id: 'words_100',
    category: 'واژه‌ها',
    tier: AchievementTier.bronze,
    name: 'واژه‌ساز',
    description: '۱۰۰ واژه پیدا کن.',
    icon: Icons.spellcheck_rounded,
    target: 100,
    progress: (s) => s.wordsFound,
  ),
  Achievement(
    id: 'words_500',
    category: 'واژه‌ها',
    tier: AchievementTier.silver,
    name: 'استاد واژه',
    description: '۵۰۰ واژه پیدا کن.',
    icon: Icons.psychology_rounded,
    target: 500,
    progress: (s) => s.wordsFound,
  ),
  Achievement(
    id: 'words_1000',
    category: 'واژه‌ها',
    tier: AchievementTier.gold,
    name: 'افسانهٔ واژه‌ها',
    description: '۱۰۰۰ واژه پیدا کن.',
    icon: Icons.emoji_events_rounded,
    target: 1000,
    progress: (s) => s.wordsFound,
  ),
  Achievement(
    id: 'long_word_7',
    category: 'واژه‌ها',
    tier: AchievementTier.silver,
    name: 'واژهٔ بلند',
    description: 'یک واژهٔ هفت‌حرفی بساز.',
    icon: Icons.straighten_rounded,
    target: 7,
    progress: (s) => s.maxWordLength,
  ),
  Achievement(
    id: 'long_word_8',
    category: 'واژه‌ها',
    tier: AchievementTier.gold,
    name: 'واژهٔ غول‌پیکر',
    description: 'یک واژهٔ هشت‌حرفی بساز.',
    icon: Icons.fitness_center_rounded,
    target: 8,
    progress: (s) => s.maxWordLength,
  ),
  // ---- رازها و گنجینه (hidden) ----
  Achievement(
    id: 'first_extra',
    category: 'رازها و گنجینه',
    tier: AchievementTier.bronze,
    name: 'اولین گنج',
    description: 'اولین واژهٔ اضافه را در گنجینه بگذار.',
    icon: Icons.diamond_rounded,
    target: 1,
    progress: (s) => s.totalExtrasFound,
  ),
  Achievement(
    id: 'extras_50',
    category: 'رازها و گنجینه',
    tier: AchievementTier.silver,
    name: 'گنجینه‌دار',
    description: '۵۰ واژهٔ اضافه پیدا کن.',
    icon: Icons.inventory_2_rounded,
    target: 50,
    progress: (s) => s.totalExtrasFound,
  ),
  Achievement(
    id: 'extras_150',
    category: 'رازها و گنجینه',
    tier: AchievementTier.gold,
    name: 'صندوق گنج',
    description: '۱۵۰ واژهٔ اضافه پیدا کن.',
    icon: Icons.lock_open_rounded,
    target: 150,
    progress: (s) => s.totalExtrasFound,
  ),
  Achievement(
    id: 'first_secret',
    category: 'رازها و گنجینه',
    tier: AchievementTier.silver,
    name: 'رازگشا',
    description: 'اولین واژهٔ راز یک شهر را پیدا کن.',
    icon: Icons.key_rounded,
    target: 1,
    progress: (s) => s.secretsFound.length,
  ),
  Achievement(
    id: 'all_secrets',
    category: 'رازها و گنجینه',
    tier: AchievementTier.gold,
    name: 'همهٔ رازها',
    description: 'واژهٔ راز هر شش شهر را پیدا کن.',
    icon: Icons.vpn_key_rounded,
    target: 6,
    progress: (s) => s.secretsFound.length,
  ),
  Achievement(
    id: 'first_hidden_done',
    category: 'رازها و گنجینه',
    tier: AchievementTier.silver,
    name: 'درِ پنهان',
    description: 'اولین مرحلهٔ مخفی را تمام کن.',
    icon: Icons.door_front_door_rounded,
    target: 1,
    progress: (s) => s.hiddenDoneCount,
  ),
  Achievement(
    id: 'all_hidden_done',
    category: 'رازها و گنجینه',
    tier: AchievementTier.gold,
    name: 'شش درِ پنهان',
    description: 'هر شش مرحلهٔ مخفی را تمام کن.',
    icon: Icons.castle_rounded,
    target: 6,
    progress: (s) => s.hiddenDoneCount,
  ),
  Achievement(
    id: 'collection_complete',
    category: 'رازها و گنجینه',
    tier: AchievementTier.gold,
    name: 'آلبوم کامل',
    description: 'همهٔ کارت‌پستال‌ها و نشان‌های مخفی را جمع کن.',
    icon: Icons.photo_album_rounded,
    target: 12,
    progress: (s) => s.secretsFound.length + s.hiddenDoneCount,
  ),
  // ---- چالش روزانه (daily) ----
  Achievement(
    id: 'streak_3',
    category: 'چالش روزانه',
    tier: AchievementTier.bronze,
    name: 'سه روز پیاپی',
    description: 'زنجیرهٔ چالش روزانه را به سه روز برسان.',
    icon: Icons.local_fire_department_rounded,
    target: 3,
    progress: (s) => s.bestStreak,
  ),
  Achievement(
    id: 'streak_7',
    category: 'چالش روزانه',
    tier: AchievementTier.silver,
    name: 'یک هفتهٔ کامل',
    description: 'زنجیرهٔ چالش روزانه را به هفت روز برسان.',
    icon: Icons.calendar_month_rounded,
    target: 7,
    progress: (s) => s.bestStreak,
  ),
  Achievement(
    id: 'streak_30',
    category: 'چالش روزانه',
    tier: AchievementTier.gold,
    name: 'ماهِ وفادار',
    description: 'زنجیرهٔ چالش روزانه را به سی روز برسان.',
    icon: Icons.workspace_premium_rounded,
    target: 30,
    progress: (s) => s.bestStreak,
  ),
  Achievement(
    id: 'daily_secret_1',
    category: 'چالش روزانه',
    tier: AchievementTier.silver,
    name: 'راز امروز',
    description: 'واژهٔ راز چالش روزانه را پیدا کن.',
    icon: Icons.visibility_rounded,
    target: 1,
    progress: (s) => s.dailySecretCount,
  ),
  Achievement(
    id: 'daily_secret_7',
    category: 'چالش روزانه',
    tier: AchievementTier.gold,
    name: 'شکارچی رازها',
    description: 'واژهٔ راز روزانه را هفت بار پیدا کن.',
    icon: Icons.radar_rounded,
    target: 7,
    progress: (s) => s.dailySecretCount,
  ),
  // ---- مهارت (skill) ----
  Achievement(
    id: 'no_hint_1',
    category: 'مهارت',
    tier: AchievementTier.bronze,
    name: 'بدون کمک',
    description: 'یک مرحله را بدون راهنما تمام کن.',
    icon: Icons.lightbulb_rounded,
    target: 1,
    progress: (s) => s.noHintLevels,
  ),
  Achievement(
    id: 'no_hint_10',
    category: 'مهارت',
    tier: AchievementTier.silver,
    name: 'ذهن تیز',
    description: 'ده مرحله را بدون راهنما تمام کن.',
    icon: Icons.psychology_alt_rounded,
    target: 10,
    progress: (s) => s.noHintLevels,
  ),
  Achievement(
    id: 'fast_level',
    category: 'مهارت',
    tier: AchievementTier.silver,
    name: 'برق‌وباد',
    description: 'یک مرحله را در کمتر از نود ثانیه تمام کن.',
    icon: Icons.bolt_rounded,
    target: 1,
    progress: (s) => s.fastLevels,
  ),
  Achievement(
    id: 'three_star_10',
    category: 'مهارت',
    tier: AchievementTier.silver,
    name: 'ده طلایی',
    description: 'در ده مرحله، سه ستاره بگیر.',
    icon: Icons.military_tech_rounded,
    target: 10,
    progress: (s) => s.threeStarLevels,
  ),
  Achievement(
    id: 'three_star_50',
    category: 'مهارت',
    tier: AchievementTier.gold,
    name: 'پنجاه طلایی',
    description: 'در پنجاه مرحله، سه ستاره بگیر.',
    icon: Icons.shield_rounded,
    target: 50,
    progress: (s) => s.threeStarLevels,
  ),
  // ---- سکه (economy, earned only) ----
  Achievement(
    id: 'earned_1000',
    category: 'سکه',
    tier: AchievementTier.bronze,
    name: 'کیسهٔ سکه',
    description: 'در مجموع ۱۰۰۰ سکه از بازی به دست بیاور.',
    icon: Icons.savings_rounded,
    target: 1000,
    progress: (s) => s.coinsEarned,
  ),
  Achievement(
    id: 'earned_5000',
    category: 'سکه',
    tier: AchievementTier.silver,
    name: 'خزانهٔ سفر',
    description: 'در مجموع ۵۰۰۰ سکه از بازی به دست بیاور.',
    icon: Icons.account_balance_wallet_rounded,
    target: 5000,
    progress: (s) => s.coinsEarned,
  ),
  Achievement(
    id: 'earned_20000',
    category: 'سکه',
    tier: AchievementTier.gold,
    name: 'گنج ایران',
    description: 'در مجموع ۲۰۰۰۰ سکه از بازی به دست بیاور.',
    icon: Icons.diamond_rounded,
    target: 20000,
    progress: (s) => s.coinsEarned,
  ),
  // ---- رقابت زمانی (timed duel) ----
  Achievement(
    id: 'duel_first_win',
    category: 'رقابت زمانی',
    tier: AchievementTier.bronze,
    name: 'اولین پیروزی',
    description: 'اولین رقابت زمانی را ببر.',
    icon: Icons.emoji_events_rounded,
    target: 1,
    progress: (s) => s.duelWins,
  ),
  Achievement(
    id: 'duel_streak_3',
    category: 'رقابت زمانی',
    tier: AchievementTier.silver,
    name: 'سه برد پیاپی',
    description: 'سه رقابت زمانی را پشت سر هم ببر.',
    icon: Icons.local_fire_department_rounded,
    target: 3,
    progress: (s) => s.duelBestStreak,
  ),
  Achievement(
    id: 'duel_master',
    category: 'رقابت زمانی',
    tier: AchievementTier.gold,
    name: 'استاد زمان',
    description: 'در یک رقابت زمانی به امتیاز ۹۰۰ برس.',
    icon: Icons.timer_rounded,
    target: 900,
    progress: (s) => s.duelBestScore,
  ),
];

Achievement? achievementById(String id) {
  for (final a in kAchievements) {
    if (a.id == id) return a;
  }
  return null;
}
