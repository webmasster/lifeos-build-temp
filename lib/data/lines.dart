import 'dart:math' as math;

/// Shareable reaction lines («لحظه‌های بامزه»): original, clean, family
/// humor. Each event has a pool plus RARE lines (about 1 in 12) players
/// will want to capture. Catchphrases per character are in cast.dart and
/// repeated here as signature lines.
enum ReactionEvent {
  correctWord,
  wrongWord,
  hint,
  secret,
  levelWin,
  dailyStreak,
  achievement,
}

extension ReactionEventFa on ReactionEvent {
  String get label => switch (this) {
    ReactionEvent.correctWord => 'واژهٔ درست',
    ReactionEvent.wrongWord => 'واژهٔ اشتباه',
    ReactionEvent.hint => 'راهنما',
    ReactionEvent.secret => 'کشف راز',
    ReactionEvent.levelWin => 'برد مرحله',
    ReactionEvent.dailyStreak => 'زنجیرهٔ روزانه',
    ReactionEvent.achievement => 'افتخار تازه',
  };
}

class ReactionLine {
  final String speaker;
  final String line;
  final bool rare;
  const ReactionLine(this.speaker, this.line, {this.rare = false});
}

const Map<ReactionEvent, List<ReactionLine>> kReactionLines = {
  ReactionEvent.correctWord: [
    ReactionLine('رهی', 'آفرین! این واژه خودش دوید و نشست سر جایش!'),
    ReactionLine('رهی', 'دقیقاً همان بود؛ کاروان یک قدم نزدیک‌تر شد.'),
    ReactionLine(
      'ننه‌قصه',
      'بچه‌جان، قصه خودش راه را بلد است؛ تو فقط صدایش زدی.',
    ),
    ReactionLine('اوستا', 'کار نشد ندارد! دیدی؟ چکش هم لازم نشد.'),
    ReactionLine('راوی', 'واژه پیدا شد. رهی وانمود می‌کند از اول می‌دانست.'),
    ReactionLine(
      'رهی',
      'این واژه را باید قاب گرفت! کاش دوربین داشتم...',
      rare: true,
    ),
    ReactionLine(
      'ننه‌قصه',
      'هفتاد سال نگهبان دفترم، این یکی را خودم هم بلد نبودم!',
      rare: true,
    ),
  ],
  ReactionEvent.wrongWord: [
    ReactionLine('رهی', 'این واژه در این مرحله نیست؛ ولی قشنگ بود!'),
    ReactionLine('ننه‌قصه', 'هر واژهٔ اشتباه، یک قصهٔ کوتاه است بچه‌جان.'),
    ReactionLine('اوستا', 'چکشش کم است، نه هوش تو! دوباره بچین.'),
    ReactionLine('راوی', 'حروف به هم نگاه کردند و شانه بالا انداختند.'),
    ReactionLine('رهی', 'کاروان این واژه را نمی‌شناسد؛ یکی دیگر بساز.'),
    ReactionLine(
      'راوی',
      'این واژه آن‌قدر تازه بود که واژه‌نامه هم تعجب کرد.',
      rare: true,
    ),
    ReactionLine(
      'اوستا',
      'من هم یک بار به جای میخ، انگشتم را کوبیدم. ادامه بده!',
      rare: true,
    ),
  ],
  ReactionEvent.hint: [
    ReactionLine('راوی', 'تقلب نیست؛ همکاری است.'),
    ReactionLine('رهی', 'یک حرف روشن شد؛ بقیه‌اش با تو، مسافر!'),
    ReactionLine('ننه‌قصه', 'قصه‌ها گاهی باید یواشکی راه را نشان بدهند.'),
    ReactionLine(
      'اوستا',
      'راهنما مثل چکش است؛ وقتی لازم شد، برش دار!',
      rare: true,
    ),
  ],
  ReactionEvent.secret: [
    ReactionLine('رهی', 'واژهٔ راز پیدا شد! کاروان دارد برمی‌گردد!'),
    ReactionLine('ننه‌قصه', 'راز شهر را پیدا کردی بچه‌جان؛ دفتر دارد می‌خندد!'),
    ReactionLine('راوی', 'و این‌جا بود که قصه، یک صفحه جلو افتاد.'),
    ReactionLine('اوستا', 'این راز را من با چکش هم پیدا نمی‌کردم!', rare: true),
  ],
  ReactionEvent.levelWin: [
    ReactionLine('رهی', 'مرحله تمام شد؛ رهی به تو افتخار می‌کند، مسافر!'),
    ReactionLine('ننه‌قصه', 'یک صفحهٔ دیگر از دفتر برگشت، بچه‌جان.'),
    ReactionLine('راوی', 'کاروان نزدیک‌تر شد. سایهٔ مسافر بی‌نام، دورتر.'),
    ReactionLine(
      'رهی',
      'اگر کاروان زبان داشت، الان داشت برایت دست می‌زد!',
      rare: true,
    ),
  ],
  ReactionEvent.dailyStreak: [
    ReactionLine('رهی', 'زنجیره‌ات ادامه دارد؛ کاروان هر روز منتظر توست!'),
    ReactionLine('ننه‌قصه', 'قصه‌ها عاشق مسافرهای وفادارند، بچه‌جان.'),
    ReactionLine(
      'راوی',
      'روز دیگری، واژه‌های دیگری، و رهی که هنوز هیجان‌زده است.',
      rare: true,
    ),
  ],
  ReactionEvent.achievement: [
    ReactionLine('رهی', 'افتخار تازه! این یکی را باید به همه نشان داد!'),
    ReactionLine('اوستا', 'نشان را با چکش هم نمی‌شود این‌قدر تمیز کوبید!'),
    ReactionLine(
      'ننه‌قصه',
      'این افتخار را می‌گذارم لای دفتر، کنار بهترین قصه‌ها.',
      rare: true,
    ),
  ],
};

/// Pick a reaction line; rare lines appear with about 1-in-12 odds.
/// [random] is injectable for tests.
ReactionLine pickReaction(ReactionEvent event, {math.Random? random}) {
  final rng = random ?? math.Random();
  final pool = kReactionLines[event]!;
  final rare = pool.where((l) => l.rare).toList();
  final common = pool.where((l) => !l.rare).toList();
  if (rare.isNotEmpty && rng.nextInt(12) == 0) {
    return rare[rng.nextInt(rare.length)];
  }
  return common[rng.nextInt(common.length)];
}

/// Ready-to-post caption for a share card. No personal data, ever.
String shareCaption({required String headline, required String line}) {
  return '$headline\n«$line»\n'
      'در بازی سفر واژه‌ها، کاروان گمشدهٔ واژه‌ها را پیدا کن!\n'
      '#سفر_واژه‌ها #بازی_کلمات';
}
