/// Original mystery-adventure story for «سفر واژه‌ها»:
/// «کاروان گمشدهٔ واژه‌ها» — a legendary caravan that carried the stories
/// and words of Iran's cities has vanished, its letters scattered city to
/// city. Someone is quietly erasing words. رهی the guide and the player
/// recover them chapter by chapter. Short, skippable, family-friendly;
/// secret words are story keys, hidden levels reveal extra fragments,
/// postcards assemble pieces of the caravan's map.
class StoryBeat {
  final String speaker;
  final String line;
  const StoryBeat(this.speaker, this.line);
}

class ChapterStory {
  final String title;
  final List<StoryBeat> intro;
  final String cliffhanger; // shown when the chapter is complete
  final String secretLore; // revealed by the chapter secret word
  final String hiddenFragment; // revealed by finishing the hidden level
  final String nextTeaser; // «ادامهٔ داستان» hook toward the next city
  const ChapterStory({
    required this.title,
    required this.intro,
    required this.cliffhanger,
    required this.secretLore,
    required this.hiddenFragment,
    required this.nextTeaser,
  });
}

const List<ChapterStory> kChapterStories = [
  ChapterStory(
    title: 'فصل یکم: کاروانی که نبود',
    intro: [
      StoryBeat(
        'راوی',
        'قصه از یک صبح معمولی در تهران شروع شد؛ البته اگر گم شدن یک کاروان افسانه‌ای را معمولی بدانیم.',
      ),
      StoryBeat(
        'رهی',
        'مسافر! دیشب کاروان واژه‌ها از تهران راه افتاد، اما صبح فقط ردّ چرخ‌هایش مانده بود و حروف پراکنده روی زمین.',
      ),
      StoryBeat('راوی', 'رهی همیشه همین‌قدر هیجان‌زده است. حتی برای صبحانه.'),
      StoryBeat(
        'رهی',
        'کاروان، قصه‌های همهٔ شهرهای ایران را حمل می‌کرد. اگر واژه‌ها برنگردند، قصه‌ها کم‌کم فراموش می‌شوند.',
      ),
      StoryBeat(
        'ننه‌قصه',
        'من ننه‌قصه‌ام، نگهبان دفتر کاروان. کسی دارد واژه‌ها را پاک می‌کند، بچه‌جان. از تهران شروع کن و چشم از راز شهر برندار!',
      ),
      StoryBeat(
        'راوی',
        'ننه‌قصه هفتاد سال است نگهبان دفتر است و هنوز یک صفحه را هم گم نکرده. خب، تا امروز.',
      ),
    ],
    cliffhanger:
        'ردّ کاروان از تهران به سمت اصفهان می‌رود... اما روی زمین، جای پای کوچکی هست که مال هیچ‌کدام از ما نیست. چه کسی جلوتر از ما راه می‌رود؟',
    secretLore:
        'راز تهران: روی اولین کارت‌پستال نوشته شده: «سفر از جایی شروع می‌شود که دلت می‌خواهد برگردی.» امضا: ساربان.',
    hiddenFragment:
        'تکهٔ پنهان تهران: در بازار، پیرمردی گفت کاروان را دیده که بی‌صدا می‌رفت؛ انگار زنگوله‌هایش را کسی دزدیده بود.',
    nextTeaser: 'در اصفهان، منارها چیزی شنیده‌اند که نباید می‌شنیدند...',
  ),
  ChapterStory(
    title: 'فصل دوم: منارهای شنوا',
    intro: [
      StoryBeat(
        'راوی',
        'کاروان به اصفهان رسید؛ شهری که حتی کاشی‌هایش هم حرف برای گفتن دارند.',
      ),
      StoryBeat(
        'رهی',
        'اصفهان، نصف جهان! می‌گویند منارهایش هر شب قصه‌های کاروان را برای هم تعریف می‌کنند.',
      ),
      StoryBeat(
        'اوستا',
        'من اوستام؛ کاشی‌کار، فرش‌باف، هر کاری بگی! دیشب یک کاشی آبی افتاد و پشتش یک حرف بود: «م». کار نشد ندارد، فقط چکشش کم است!',
      ),
      StoryBeat(
        'راوی',
        'اوستا برای هر مشکلی یک چکش دارد. برای این یکی هم، ظاهراً.',
      ),
      StoryBeat(
        'رهی',
        'حرف «م»... یعنی واژهٔ راز این شهر با م شروع می‌شود؟ واژه‌ها را بساز تا منارها زبان باز کنند.',
      ),
    ],
    cliffhanger:
        'منارها گفتند کاروان به شیراز رفته، اما یک نفر قبل از ما رسیده و اسم یک کوچه را از روی تابلو پاک کرده بود. او همیشه یک قدم جلوتر است...',
    secretLore:
        'راز اصفهان: منارها زمزمه کردند: «کسی که واژه‌ها را پاک می‌کند، خودش زمانی ساربان کاروان بوده.»',
    hiddenFragment:
        'تکهٔ پنهان اصفهان: در کاروانسرا، دفتر ثبت مسافرها یک اسم دارد که با جوهر نامرئی نوشته شده؛ فقط زیر نور ماه خوانده می‌شود.',
    nextTeaser: 'در شیراز، غزلی هست که مصرع آخرش گم شده...',
  ),
  ChapterStory(
    title: 'فصل سوم: غزل ناتمام',
    intro: [
      StoryBeat(
        'رهی',
        'شیراز، شهر شعر و بهارنارنج. بلبل‌های باغ ارم از دیشب ساکت‌اند؛ انگار واژه‌ای از آوازشان کم شده.',
      ),
      StoryBeat(
        'ننه‌قصه',
        'کاروان اینجا توقف کرده تا غزل شهر را کامل کند، اما مصرع آخرش را کسی برداشته. تو باید پیدایش کنی، بچه‌جان.',
      ),
      StoryBeat(
        'رهی',
        'من یک مصرع بلدم: «واژه بساز، سکه بگیر»... قافیه‌اش جور نیست؟',
      ),
      StoryBeat('راوی', 'نبود. ولی تلاشش قابل تحسین بود.'),
    ],
    cliffhanger:
        'مصرع آخر پیدا شد: «...و کاروان به تبریز می‌رود.» اما خط بعدی با دست‌خطی لرزان نوشته شده: «نگذارید او به یزد برسد.» او کیست؟',
    secretLore:
        'راز شیراز: باغ ارم رازش را گفت؛ ساربان پیر عاشق قصه‌ها بوده و نمی‌خواسته سفرشان تمام شود.',
    hiddenFragment:
        'تکهٔ پنهان شیراز: زیر درخت بهارنارنج، یک زنگولهٔ کاروان پیدا شد؛ هنوز بوی گل می‌دهد و گاهی خودش صدا می‌کند.',
    nextTeaser:
        'در تبریز، فرش‌باف‌ها نقشه‌ای بافته‌اند که هیچ‌کس سفارشش نداده...',
  ),
  ChapterStory(
    title: 'فصل چهارم: فرش بی‌سفارش',
    intro: [
      StoryBeat('راوی', 'تبریز سرد بود؛ آن‌قدر که حروف هم کلاه پوشیده بودند.'),
      StoryBeat(
        'رهی',
        'تبریز سرد است، اما بازارش گرم و پرهیاهو. می‌گویند فرشی اینجا بافته شده که نقشهٔ راه کاروان رویش است.',
      ),
      StoryBeat(
        'اوستا',
        'باز منم! این فرش را هیچ‌کس سفارش نداد؛ خودش هر شب یک رج بیشتر می‌بافد. من فقط چای‌اش را می‌ریزم.',
      ),
      StoryBeat(
        'راوی',
        'فرشی که خودش بافته می‌شود و اوستایی که چای می‌ریزد. یک روز عادی در تبریز.',
      ),
    ],
    cliffhanger:
        'رج آخر فرش بافته شد: کاروان به مشهد می‌رود و سایه‌ای دنبالش است. سایه، کلاه ساربان را بر سر دارد...',
    secretLore:
        'راز تبریز: ارگ شهر به یاد آورد؛ ساربان پیر وقتی جوان بود، قول داده بود قصه‌ها را به همهٔ شهرها برساند.',
    hiddenFragment:
        'تکهٔ پنهان تبریز: در گلستان، پیرزنی گفت سایه را دیده که گریه می‌کرده و واژه‌ها را با دست پاک می‌کرده، نه با دشمنی، با دلتنگی.',
    nextTeaser:
        'در مشهد، زعفران‌فروش‌ها از مسافری می‌گویند که با سکهٔ واژه خرید می‌کرد...',
  ),
  ChapterStory(
    title: 'فصل پنجم: مسافر بی‌نام',
    intro: [
      StoryBeat(
        'رهی',
        'مشهد، شهر زیارت و زعفران. فقط دو شهر مانده و حقیقت دارد نزدیک می‌شود.',
      ),
      StoryBeat(
        'ننه‌قصه',
        'مسافر بی‌نام اینجاست، بچه‌جان. او واژه‌ها را نمی‌دزدد؛ دارد آن‌ها را پس می‌گیرد، چون فکر می‌کند قصه‌ها مال خود اوست.',
      ),
    ],
    cliffhanger:
        'مسافر بی‌نام را از دور دیدیم؛ پیرمردی با دفتر خالی. گفت: «اگر واژه‌ها تمام شوند، من هم تمام می‌شوم.» و به سمت یزد رفت...',
    secretLore:
        'راز مشهد: نادرشاه هم روزگاری از کاروان قصه شنیده بود؛ راز این شهر می‌گوید ساربان، آخرین نگهبان قصه‌هاست.',
    hiddenFragment:
        'تکهٔ پنهان مشهد: در بازار، مسافر بی‌نام برای یک بچه قصه گفت و بچه خندید؛ او برای اولین بار لبخند زد و یک واژه را پس داد.',
    nextTeaser: 'یزد، شهر بادگیرها؛ جایی که باد، آخرین قصه را نگه داشته...',
  ),
  ChapterStory(
    title: 'فصل ششم: بادگیر و باد',
    intro: [
      StoryBeat(
        'راوی',
        'و سرانجام یزد؛ شهری که باد در آن قصه‌گوست و ستاره‌ها تماشاچی.',
      ),
      StoryBeat(
        'رهی',
        'یزد، آخرین شهر. بادگیرها باد کویر را می‌گیرند و قصه‌ها را به خانه‌ها می‌رسانند.',
      ),
      StoryBeat(
        'ننه‌قصه',
        'امشب باد آخرین واژه‌ها را می‌آورد. اگر همه را بسازی، کاروان برمی‌گردد و ساربان پیر هم قصهٔ خودش را پیدا می‌کند.',
      ),
    ],
    cliffhanger:
        'کاروان برگشت و ساربان پیر حالا خودش قصه‌گوی شهرهاست. اما ننه‌قصه لبخند زد و گفت: «این فقط دفتر اول بود، بچه‌جان...» ادامه دارد!',
    secretLore:
        'راز یزد: کویر راز آخر را گفت؛ قصه‌ها وقتی زنده می‌مانند که تعریف شوند، نه وقتی پنهان شوند.',
    hiddenFragment:
        'تکهٔ پنهان یزد: روی بام بادگیر، ساربان پیر دفتر تازه‌ای باز کرد و اولین قصه‌اش را برای بچه‌های شهر نوشت.',
    nextTeaser: 'دفتر دوم سفر در راه است؛ شهرهای تازه و رازهای تازه...',
  ),
];

/// One-line flavor رهی says on ordinary levels, rotating by level index.
const List<String> kLevelFlavor = [
  'ردّ چرخ‌های کاروان از همین‌جا رد شده...',
  'یک حرف دیگر از قصه پیدا شد!',
  'ننه‌قصه می‌گوید واژه‌های خوب، راه را نشان می‌دهند.',
  'صدای زنگوله شنیدی؟ کاروان نزدیک است.',
  'سایهٔ مسافر بی‌نام از اینجا گذشته، اما واژه‌ها مال همه‌اند.',
  'هر واژه، یک قدم به کاروان نزدیک‌تر.',
  'استاد کاشی‌کار برایت دعا کرده، مسافر.',
  'باد دارد قصه‌ای را زمزمه می‌کند...',
];

String flavorForLevel(int levelIndex) =>
    kLevelFlavor[levelIndex % kLevelFlavor.length];

/// Which story pieces are unlocked, derived purely from progress so the
/// album and tests share one source of truth.
class StoryProgress {
  final Set<int> introsSeen;
  final Set<int> chaptersComplete;
  final Set<int> secretsFound;
  final Set<int> hiddenDone;
  const StoryProgress({
    required this.introsSeen,
    required this.chaptersComplete,
    required this.secretsFound,
    required this.hiddenDone,
  });

  bool introUnlocked(int chapter) =>
      chapter == 0 || chaptersComplete.contains(chapter - 1);
  bool cliffhangerUnlocked(int chapter) => chaptersComplete.contains(chapter);
  bool loreUnlocked(int chapter) => secretsFound.contains(chapter);
  bool fragmentUnlocked(int chapter) => hiddenDone.contains(chapter);

  int get unlockedPieces =>
      kChapterStories.length +
      chaptersComplete.length +
      secretsFound.length +
      hiddenDone.length;
}
