import '../art.dart';

/// Chapter hosts: one original funny character per city, hosting the
/// chapter like a named «میرزا» the player progresses past — with intro
/// dialogue, in-chapter reactions and a farewell that teases the next city.
/// Ensemble cast total: narrator + رهی/ننه‌قصه/اوستا + 6 hosts = 10.
class ChapterHost {
  final Speaker speaker;
  final String name;
  final String title; // role + city
  final String sprite;
  final String introLine;
  final String reactionLine;
  final String farewellLine;
  const ChapterHost({
    required this.speaker,
    required this.name,
    required this.title,
    required this.sprite,
    required this.introLine,
    required this.reactionLine,
    required this.farewellLine,
  });
}

const kChapterHosts = <ChapterHost>[
  ChapterHost(
    speaker: Speaker.hostTehran,
    name: 'برزو',
    title: 'قهوه‌چی خندان تهران',
    sprite: 'assets/characters/host_tehran/tray.webp',
    introLine:
        'سلام مسافر! من برزوام، قهوه‌چی تهران. بشین، چای تازه‌دم دارم؛ بهای هر استکان، یک واژهٔ قشنگه!',
    reactionLine: 'آفرین! این واژه مثل چای لب‌سوز، داغ و تازه بود!',
    farewellLine:
        'تهران تموم شد، ولی صبر کن... توی اصفهان یه کاشی‌کار منتظرته که حرفاش از کاشی‌هاش قشنگ‌تره.',
  ),
  ChapterHost(
    speaker: Speaker.hostIsfahan,
    name: 'کمال',
    title: 'کاشی‌کار اصفهان',
    sprite: 'assets/characters/host_isfahan/tile.webp',
    introLine:
        'به اصفهان خوش آمدی! من کمال‌ام، کاشی‌کار؛ هر واژه‌ای که بسازی، یک کاشی روی گنبد قصه می‌شود.',
    reactionLine: 'چه واژهٔ فیروزه‌ای! این را روی دیوار کارگاهم می‌چسبانم.',
    farewellLine:
        'گنبد قصه کامل شد. حالا برو شیراز؛ گل‌محمد آنجا با یک بلبل و یک راز منتظر است.',
  ),
  ChapterHost(
    speaker: Speaker.hostShiraz,
    name: 'گل‌محمد',
    title: 'باغبان شیراز',
    sprite: 'assets/characters/host_shiraz/rose.webp',
    introLine:
        'سلام مسافر! من گل‌محمدم، باغبان شیراز؛ این بلبل روی شانه‌ام هم شاهد است: اینجا هر واژه یک گل است!',
    reactionLine: 'به‌به! این واژه بوی بهارنارنج می‌دهد، بلبل هم تأیید کرد!',
    farewellLine:
        'سبدت پر از گل شد. در تبریز، رضا فرش‌چی یک فرش دارد که نقشش شبیه نقشهٔ کاروان است...',
  ),
  ChapterHost(
    speaker: Speaker.hostTabriz,
    name: 'رضا',
    title: 'فرش‌فروش تبریز',
    sprite: 'assets/characters/host_tabriz/carpet.webp',
    introLine:
        'خوش گَلدین! من رضام، فرش‌فروش بازار تبریز. واژه بباف، من هم نقشش را نشان می‌دهم.',
    reactionLine: 'این واژه مثل فرش تبریز، گره‌اش محکم و نقشش بی‌نقص است!',
    farewellLine:
        'فرش قصه بافته شد. مشهد که رسیدی، مش‌حسن عطار توی کتابش خبر مهمی برایت دارد.',
  ),
  ChapterHost(
    speaker: Speaker.hostMashhad,
    name: 'مش‌حسن',
    title: 'عطار و کتاب‌خوان مشهد',
    sprite: 'assets/characters/host_mashhad/herbs.webp',
    introLine:
        'سلام پسرم، سلام دخترم! من مش‌حسنم، عطار مشهد؛ توی کتابم نوشته کاروان واژه‌ها از اینجا رد شده.',
    reactionLine:
        'آفرین! این واژه را توی دفترم می‌نویسم، کنار بهترین داروهایم!',
    farewellLine:
        'توی کتاب نوشته: آخرین ردّ کاروان در یزد است، پیش یزدان معمار و نقشه‌هایش. مواظب تاریکی باش...',
  ),
  ChapterHost(
    speaker: Speaker.hostYazd,
    name: 'یزدان',
    title: 'معمار بادگیرهای یزد',
    sprite: 'assets/characters/host_yazd/pointing.webp',
    introLine:
        'به یزد خوش آمدی، مسافر! من یزدانم، معمار بادگیرها؛ نقشه‌ام را باز می‌کنم تا آخرین واژه‌ها را پیدا کنیم.',
    reactionLine: 'بادگیر هم به نشانهٔ تأیید، یک نسیم خنک فرستاد! آفرین!',
    farewellLine:
        'کاروان نزدیک است... اما آن سایهٔ بی‌نام هنوز یک دفتر دیگر از قصه را پنهان کرده.',
  ),
];
