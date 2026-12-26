# سیستم طراحی «باغ زنده» — «سیستم زندگی شخصی» (Personal Life OS)

- **نقش سند:** زبان طراحی طبیعت‌محور، لوکس و آرامش‌بخش برای بازطراحی کامل رابط کاربری. اپ فارسی، کاملاً RTL، تاریخ شمسی، ارقام فارسی. کد و commit انگلیسی، متن رابط فارسی.
- **وضعیت:** مرحله ۱ از ترتیب اجرای پرامپت طراحی — فقط سند. پیاده‌سازی پس از تأیید مالک شروع می‌شود.
- **قانون مراجع:** پنج مرجع بصری کپی نمی‌شوند؛ یک سیستم واحد با دستور زبان منسجم از حس همه آن‌ها ساخته می‌شود (نگاشت کامل در بخش ۹).

## ۱. ایده مرکزی

زندگی کاربر یک باغ است. هر بخش اپ یک عنصر طبیعت:

| بخش اپ | عنصر طبیعت |
|---|---|
| وظایف و برنامه | مسیر سنگفرش |
| عادت‌ها | گیاهانی که با هر روز انجام یک مرحله رشد می‌کنند (دانه، جوانه، نهال، گیاه کامل، گل‌داده) |
| تمرکز | رودخانه و جریان آب |
| اهداف | کوه‌های دوردست |
| سلامت (ورزش، تغذیه) | خاک و آب |
| ترک عادت | پاک‌سازی علف هرز و بازگشت سبزی |
| یادگیری | درختی که شاخه می‌دهد |

تصویر دیورامای فعلی (`v4-diorama`) هسته هویت بصری است؛ باغ کاربر روی همین جزیره رشد می‌کند. استعاره فقط زینت نیست: با داده واقعی کاربر همگام است و حس پیشرفت می‌دهد، بدون تنبیه با پژمردن — گیاه فقط «تشنه» می‌شود، هرگز نمی‌میرد.

## ۲. توکن‌های رنگ (ThemeExtension — هیچ مقدار سخت‌کد در ویجت‌ها)

| توکن | Hex | نقش |
|---|---|---|
| Forest 950 | `#0B1F16` | پس‌زمینه حالت تیره |
| Forest 800 | `#163A2A` | سطوح تیره |
| Pine 600 | `#2F6B4A` | رنگ اصلی برند |
| Moss 400 | `#6FA07A` | موفقیت، تیک، پیشرفت |
| Sage 200 | `#C9DCC4` | چیپ، هایلایت ملایم |
| Mist 50 | `#EEF3EC` | پس‌زمینه حالت روشن |
| Cream | `#F4EEE3` | متن تیتر روی تیره |
| Terracotta | `#C47A4D` | گلدان، اکسنت گرم (streak، کالری) |
| Amber | `#E3A53C` | هشدار ملایم، آتش streak |
| River | `#4FB3C2` | تمرکز، آب |
| Berry | `#B5566B` | خطا و حذف (نه قرمز تند) |

### ۲٫۱ کنتراست WCAG AA (محاسبه‌شده، نه حدسی)

نسبت‌ها با فرمول روشنایی نسبی WCAG 2.x محاسبه شده‌اند. آستانه متن عادی 4.5:1 و متن بزرگ/عنصر رابط 3:1 است.

| جفت | نسبت | متن عادی (≥4.5) | بزرگ/رابط (≥3) |
|---|---|---|---|
| Cream `#F4EEE3` روی Forest 950 | **14.88** | ✅ | ✅ |
| Cream روی Forest 800 | **10.87** | ✅ | ✅ |
| Sage 200 روی Forest 950 | **11.88** | ✅ | ✅ |
| Sage 200 روی Forest 800 | **8.68** | ✅ | ✅ |
| سفید ۹۰٪ روی Forest 800 | **10.46** | ✅ | ✅ |
| Forest 950 روی Mist 50 | **15.28** | ✅ | ✅ |
| Forest 950 روی Sage 200 | **11.88** | ✅ | ✅ |
| Pine 600 روی Mist 50 | **5.62** | ✅ | ✅ |
| Pine 600 روی سفید | **6.32** | ✅ | ✅ |
| Moss 400 روی Forest 950 | **5.72** | ✅ | ✅ |
| Moss 400 روی Mist 50 | **2.67** | ❌ | ❌ |
| Terracotta روی Forest 950 | **5.11** | ✅ | ✅ |
| Terracotta روی Mist 50 | **2.99** | ❌ | ❌ (کمی زیر آستانه) |
| Amber روی Forest 950 | **7.95** | ✅ | ✅ |
| River روی Forest 950 | **7.01** | ✅ | ✅ |
| River روی Mist 50 | **2.18** | ❌ | ❌ |
| Berry روی Mist 50 | **4.14** | ❌ | ✅ |
| Berry روی Forest 950 | **3.69** | ❌ | ✅ |
| Cream روی Pine 600 | **5.47** | ✅ | ✅ |
| سفید روی Pine 600 | **6.32** | ✅ | ✅ |
| سفید روی Terracotta | **3.37** | ❌ | ✅ |

**مدل شیشه روی پس‌زمینه تخت:**

| مدل | پس‌زمینه مؤثر | متن | نسبت |
|---|---|---|---|
| شیشه تیره سفید ۶٪ روی Forest 950 | `#1A2C24` | Cream / Sage 200 | 12.72 / 10.15 ✅ |
| شیشه تیره سفید ۸٪ روی Forest 950 | `#1F3129` | Cream / Sage 200 | 11.89 / 9.49 ✅ |
| شیشه تیره سفید ۱۰٪ روی Forest 950 | `#23352D` | Cream / Sage 200 | 11.24 / 8.97 ✅ |
| شیشه روشن سفید ۵۵٪ روی Mist 50 | `#F7FAF6` | Forest 950 / Pine 600 | 16.34 / 6.01 ✅ |
| شیشه روشن سفید ۶۰٪ روی Mist 50 | `#F8FAF7` | Forest 950 / Pine 600 | 16.38 / 6.02 ✅ |
| شیشه روشن سفید ۶۵٪ روی Mist 50 | `#F9FBF8` | Forest 950 / Pine 600 | 16.52 / 6.07 ✅ |
| شیشه روشن سفید ۷۰٪ روی Mist 50 | `#FAFBF9` | Forest 950 / Pine 600 | 16.56 / 6.09 ✅ |

> ⚠️ **هشدار مهم:** اعداد شیشه پس‌زمینه *تخت* Forest 950/Mist 50 را فرض می‌کنند. کد فعلی دقیقاً به این دلیل پر ۸۰٪ دارد که دیورامای واقعی پیکسل روشن دارد. شیشه تیره سفید ۶ تا ۱۰٪ روی پیکسل روشن برگ/آسمانِ تصویر پس‌زمینه، متن Cream را بسیار زیر 4.5:1 می‌برد. دستور ۶ تا ۱۰٪ فقط روی دارایی‌های `bg_*` پیش‌مات و تیره‌شده با سقف روشنایی امن است، یا با اسکریم Forest 950 حدود ۳۵ تا ۴۵٪ زیر شیشه. شیشه روشن ۵۵ تا ۷۰٪ روی Mist عملاً نزدیک سفید و روی تخت امن است، ولی روی تصویر باید بررسی بدترین پیکسل برای هر پس‌زمینه دوباره اجرا شود.

**گونه‌های اصلاح‌شده برای موارد مردود** (کمترین آمیزش sRGB به سوی سیاه/سفید تا رسیدن به 4.5:1؛ اصل رنگ برای پرکردن/نمایش بزرگ/حالت تیره حفظ شود):

| کاربرد مردود | گونه اصلاح‌شده | نسبت اصلاح‌شده |
|---|---|---|
| متن Moss 400 روی Mist 50 | `#52765A` (۲۶٪ تیره‌تر) | 4.56 ✅ |
| متن Terracotta روی Mist 50 | `#9B603D` (۲۱٪ تیره‌تر) | 4.52 ✅ |
| متن River روی Mist 50 | `#347680` (۳۴٪ تیره‌تر) | 4.61 ✅ |
| متن Berry روی Mist 50 | `#AA5165` (۶٪ تیره‌تر) | 4.58 ✅ |
| متن Berry روی Forest 950 | `#BE6A7D` (۱۲٪ روشن‌تر) | 4.54 ✅ |
| متن سفید روی پر Terracotta | پر تیره‌تر `#A56641` (۱۶٪) | 4.59 ✅ — یا همان پر `#C47A4D` با متن Forest 950 = 5.11 ✅ |

**قانون کلی سیستم:** Moss/Terracotta/Amber/River رنگ متن حالت تیره و رنگ پر/تزئین حالت روشن‌اند؛ روی Mist برای هر متن کوچک‌تر از بزرگ، گونه تیره‌شده بالا لازم است. Berry در هر دو حالت برای متن بدنه گونه جدا می‌خواهد.

## ۳. شیشه (Glass)

- **تیره:** پر سفید ۶ تا ۱۰٪، حاشیه ۱px سفید ۱۲٪، هایلایت گرادیانی لبه بالایی، blur 24 — فقط روی پس‌زمینه پیش‌مات تیره‌شده یا با اسکریم (هشدار بخش ۲٫۱).
- **روشن:** پر سفید ۵۵ تا ۷۰٪، حاشیه سفید ۶۰٪، سایه سبز بسیار نرم (نه مشکی).
- **سه سطح ارتفاع:** base، raised، floating (داک و شیت‌ها).
- **سقف blur زنده:** حداکثر ۲ لایه `BackdropFilter` زنده در هر صفحه (داک و شیت)؛ بقیه کارت‌ها شیشه جعلی‌اند (رنگ نیمه‌شفاف روی پس‌زمینه پیش‌مات‌شده). همه داخل `RepaintBoundary`.
- **حالت کارایی** خودکار برای دستگاه ضعیف (بدون blur و ذرات) + گزینه در تنظیمات.
- شیشه روی شیشه ممنوع؛ فهرست متراکم، فرم و متن بلند روی کارت مات.

## ۴. تایپوگرافی

- **متن و رابط:** Vazirmatn با وزن‌های 400/500/700 (باندل فعلی؛ فایل w600 نیست و w500 نقش نیم‌پررنگ را دارد). ارقام فارسی تبولار برای تایمر و آمار.
- **مقیاس:** Display 32، H1 24، H2 20، Title 17، Body 15، Caption 12؛ line-height فارسی حداقل 1.6.
- **فونت نمایشی (تیتر بزرگ، نقل‌قول، نام هدف):** حس نسخ مراجع ب و ه. گزینه‌های بررسی‌شده با لایسنس مستند:

| فونت | لایسنس (تأییدشده) | جاسازی تجاری در اپ | وزن‌ها | پوشش فارسی | منبع |
|---|---|---|---|---|---|
| Vazirmatn (فعلی) | SIL OFL 1.1 | ✅ | 100 تا 900 متغیر؛ اپ 400/500/700 دارد | طراحی‌شده برای فارسی؛ بهترین فرم‌های پ چ گ ژ ی ک و ارقام فارسی. سنس است، نسخ نیست | newfonts.net/fonts/vazirmatn |
| **Noto Naskh Arabic (پیشنهاد)** | SIL OFL 1.1 | ✅ | 400/500/600/700، متغیر 400 تا 700 | بلوک کامل عربی شامل حروف فارسی (پ چ گ)؛ نسخ تمیز صفحه‌نمایش، امن‌ترین رفتار گلیف | fontarray.com/font/google-noto-naskh-arabic |
| Amiri | SIL OFL 1.1 | ✅ | 400/700 | احیای نسخ کلاسیک چاپ بولاق، حدود ۶۷۰۰ گلیف. زیباترین صدای کتاب/نقل‌قول، ولی طراحی عربی‌اول است — فرم‌های پ چ گ ژ و ی/ک باید پیش از پذیرش با نمونه فارسی بررسی شود | fontsource.org/fonts/amiri/about |
| Scheherazade New | SIL OFL 1.1 (نام‌های رزروشده «Scheherazade» و «SIL») | ✅ | 400/500/600/700 | نسخ سنتی، پشتیبانی همه نویسه‌های خط عربی یونیکد 14.0 — گسترده‌ترین پوشش؛ حس کمی علمی/قدیمی | fontarray.com/font/google-scheherazade-new |
| Gulzar | SIL OFL 1.1 | ✅ | فقط 400 | نستعلیق است نه نسخ؛ آبشار قطری line-height حدود 2.0 و اندازه بزرگ می‌خواهد — فقط تأکید شعر/نقل‌قول، سلسله‌مراتب تیتر را تنها نمی‌کشد | fontarray.com/font/google-gulzar |
| Estedad | SIL OFL 1.1 | ✅ | 100 تا 900 متغیر، ۹ ایستا | سنس طراحی‌شده برای فارسی؛ وزن‌های سنگین 800/900 صدای نمایشی مدرن می‌دهد ولی همچنان سنس است | fontsource.org/fonts/estedad/about |
| Dana / IRANYekanX / IRANSansX | **پولی اختصاصی — شرایط دقیق تأییدنشده** (منابع ثانویه متناقض‌اند؛ Dana حدود ۲۰۰ تا ۸۰۰ هزار تومان بسته به منبع/سطح لایسنس نقل شده) | فقط با خرید لایسنس اپ؛ سطح دقیق (به‌ازای اپ؟ نصب؟ جاسازی؟) باید در صفحه فروشنده (fontiran) خوانده شود | Dana طبق منبع ثانویه ۱۳ وزن (تأییدنشده) | سنس هندسی فارسی‌اول؛ چهره نسخ نمایشی نیست | منبع ثانویه، تأییدنشده |

در همه گزینه‌های OFL: جاسازی تجاری در اپ مجاز است، خود فونت را نمی‌شود فروخت، فایل لایسنس و اعلان کپی‌رایت باید همراه فایل‌های باندل‌شده سفر کند، نسخه اصلاح‌شده OFL می‌ماند و نام رزروشده باید حذف شود.

**پیشنهاد:** مسیر رایگان OFL — **Noto Naskh Arabic با وزن‌های 600/700 برای تیترهای Display/H1 و نقل‌قول**، Vazirmatn برای بدنه و رابط می‌ماند. تنها گزینه‌ای است که صدای واقعی نسخ، نیم‌پررنگ برای سلسله‌مراتب، پوشش فارسی تأییدشده و هزینه/ریسک لایسنس صفر را با هم دارد. گزینه اختیاری بعدی: Gulzar 400 برای یک سطح شعر/نقل‌قول (line-height برابر 2.0، حداقل 20px). Amiri Bold چهره زیباتری برای نقل‌قول است ولی فرم‌های عربی‌اولش اول نمونه فارسی می‌خواهد.

**تصمیم مالک:** (الف) OFL رایگان (Noto Naskh Arabic، پیشنهادشده — همین حالا قابل ارسال، فایل لایسنس باندل شود) یا (ب) لایسنس پولی فونت ایرانی (رده Dana/IRANYekanX) — صدای سنس فارسی متمایزتری می‌خرد، ولی کسی باید سطح دقیق جاسازی اپ و قیمت را در fontiran تأیید و فاکتور/لایسنس را نگه دارد؛ چهره نسخ نمایشی نمی‌خرد. هر فونتی اضافه شود فقط وزن‌های لازم باندل شود (600+700 یعنی ۲ فایل) و `OFL.txt` در دارایی‌ها/صفحه درباره بیاید.

**به‌روزرسانی ۲۰۲۶-۱۲-۱۲ (دستور مالک، گام‌های ۴–۵):** مالک سه فونت خودش را داد و همین‌ها جایگزین پیشنهاد بالا شدند: **پینار DS1 FD** فونت اصلی متن/رابط (۴ وزن)، **لیلا** فونت نمایشی تیتر/نقل‌قول (جای Noto Naskh Arabic که حذف شد)، **کاغذ الف بولد** فقط تیتر تزئینی باغ/آنبوردینگ/جشن دانه؛ وزیرمتن فالبک ماند. هیچ سند لایسنسی همراه فایل‌ها نبود — راستی‌آزمایی لایسنس هر سه پیش از انتشار تجاری الزامی است. جزئیات کامل در `FONTS.md`.

## ۵. شکل، فاصله و حرکت

- **شکل:** شعاع کارت 24، چیپ و دکمه کاملاً کپسولی، شبکه فاصله 4/8، حاشیه صفحه 20، فاصله کارت‌ها 12.
- **Motion:** مدت ۱۸۰ تا ۳۲۰ms، منحنی `easeOutCubic` و فنری نرم؛ همه انیمیشن‌ها با reduce motion سیستم و اپ خاموش یا ساده شوند. شعاع blur هرگز متحرک نشود.

## ۶. پس‌زمینه زنده (امضای اپ)

- **چهار حالت بر اساس ساعت محلی:** سپیده‌دم (مه و نور طلایی)، روز (مریم‌گلی روشن)، غروب (کهربایی گرم)، شب (جنگل تیره با کرم‌شبتاب‌های آرام). گذار نرم بین حالت‌ها.
- لایه‌های پارالاکس سبک (کوه دور، درختان، مه) که با اسکرول کمی جابه‌جا می‌شوند.
- ذرات بسیار کم (گرده گل، برگ یا کرم‌شبتاب) با سقف تعداد و قابل خاموش‌کردن؛ در حالت کارایی و reduce motion خاموش.
- پس‌زمینه **پیش‌مات‌شده** (pre-blurred WebP) تا نیاز به `BackdropFilter` سنگین کم شود؛ روشنایی پس‌زمینه سقف دارد تا نسبت‌های شیشه بخش ۲٫۱ برقرار بماند و کنتراست بدترین پیکسل برای هر پس‌زمینه پیش از انتشار بررسی شود.

## ۷. کامپوننت‌های امضادار

همه در صفحه Widgetbook/Gallery با حالت‌های light، dark، RTL و متن بزرگ نمایش داده شوند؛ برای هر کدام golden test (light/dark/RTL/متن بزرگ).

- **GlassCard** — سه ارتفاع (base/raised/floating)، حالت لمس با فشردگی ۹۸٪ و درخشش حاشیه.
- **BreakoutHero** — تصویر طبیعت که از قاب کارت بالا می‌زند (تصویر پس‌زمینه شفاف + ماسک پایین)؛ فقط هدر صفحه جزئیات و کارت آنبوردینگ، نه کارت فهرست متراکم.
- **FloatingDock** — کپسول شناور ۵ تب، RTL، تب فعال با انیمیشن گسترش و نام، لرزش لمسی سبک، فاصله از gesture bar. (داک فعلی وجود دارد؛ رنگ‌آمیزی به شیشه جنگلی کافی است.)
- **PlantGrowth** — گیاه هر عادت با ۵ مرحله رشد + حالت تشنه؛ انیمیشن رشد هنگام ثبت (Rive یا Lottie، یا رندر WebP با cross-fade). گیاه هرگز نمی‌میرد.
- **ProgressRing** — شمارنده فارسی (۳/۵) و پر شدن نرم؛ مسیر حلقه حداقل 3:1 با پس‌زمینه.
- **BentoStat** — کاشی آمار با آیکون دایره‌ای، عدد بزرگ، برچسب وضعیت؛ متن بدنه روی شیشه بنتو نیاید، فقط عدد بزرگ و برچسب Cream/Sage.
- **CapsuleBarChart** و **SoftAreaChart** — هفته از شنبه شروع شود، روز جاری برجسته (Amber/Pine)؛ میله Moss روی روشن ممنوع (2.67 ❌).
- **SegmentedPills** — امروز/پیش رو/انجام‌شده، هفته/ماه/۳ ماه.
- **MoodCheckIn** — پنج حالت با آیکون طبیعت‌محور اختصاصی (خورشید، برگ، ابر، باران، طوفان) به‌جای ایموجی عمومی؛ مشخصات برداری در بخش ۸.
- **TaskTile** — تیک دایره‌ای با انیمیشن رشد برگ، سوایپ برای تعویق و حذف با Undo.
- **QuoteCard** — با فونت نمایشی (حداقل 20px، line-height حداقل 1.8؛ نستعلیق حداقل 2.0).
- **PillTag** — برچسب کپسولی کوچک (مثل NATURE در مرجع ب).
- **EmptyState** — تصویر گلدان خالی و جمله دعوت، همیشه با CTA.

## ۸. صفحه‌های کلیدی (ناوبری ۵ تبی: امروز، برنامه، باغ، سلامت، من)

- **الف) امروز** (مرجع ه + د): هدر منظره زنده با سلام متناسب ساعت و تاریخ شمسی؛ چک‌این حال؛ دو BentoStat (streak، امتیاز روز)؛ «تمرکز امروز» با دکمه شروع یک‌لمسی؛ فهرست فشرده کارهای امروز؛ یک پیشنهاد مربی.
- **ب) باغ** (مرجع الف + دیورامای فعلی): نمای جزیره کاربر با گیاهان عادت‌ها در بالا، شبکه کارت‌های گیاه، لمس روی گیاه = ثبت امروز با انیمیشن آبیاری.
- **ج) جزئیات هدف و ترک** (مرجع ب + ج): BreakoutHero، استاندهای مراقبت شبیه Care Overview (روزهای پاک، بهترین رکورد، صرفه‌جویی)، دکمه اصلی بزرگ پایین.
- **د) سلامت** (مرجع د): آمار Bento، نمودار کپسولی، کارت تمرین امروز با تصویر و دکمه پخش.
- **ه) مربی و گزارش هفتگی** (نمای تیره مرجع ه): نمودار روند، توزیع حال، یک بینش برجسته، بنر منظره با جمله انگیزشی، قابل ذخیره به‌صورت تصویر.
- **و) آنبوردینگ:** ۴ صفحه BreakoutHero؛ در پایان باغ کاربر با اولین دانه متولد می‌شود.

## ۹. نگاشت مراجع بصری (چه بگیریم، چه کپی نکنیم)

| مرجع | کاربرد در اپ | بگیریم | کپی نکنیم |
|---|---|---|---|
| الف) گالری گیاه روی سبز جنگلی تیره، کارت شیشه‌ای، گیاه سه‌بعدی روی سکو، نور نرم از بالا، glow | باغ عادت‌ها، حالت تیره (زبان اصلی سطح تیره) | زمین Forest 950، کارت شیشه‌ای سفید ۶ تا ۱۰٪، ارائه سکویی `plant_stage_*`، نور کلیدی از بالا-چپ + glow نرم، سلسله‌مراتب متن Cream/Sage | تراکم گرید گالری (عادت‌ها شخصی‌اند، کاتالوگ نیستند)؛ سکوی سنگی همه‌جا — فقط گیاه قهرمان؛ glow آن‌قدر قوی که روشنایی پس‌زمینه زیر متن شیشه را بالا ببرد |
| ب) جنگل کاج که از قاب کارت بیرون می‌زند، کارت مشکی، برچسب کپسولی، تیتر بزرگ، جداکننده نازک | هدر جزئیات (هدف/یادگیری/ترک) + کارت آنبوردینگ | ترکیب breakout (تصویر از لبه بالای کارت فرار می‌کند)، برچسب کپسولی دسته، تیتر Display 32، جداکننده ۱px، کارت تیره روی زمین روشن‌تر | کارت مشکی خالص (Forest 800 `#163A2A` استفاده شود)؛ هم‌پوشانی تیتر با ناحیه متن تصویر؛ breakout روی کارت متراکم/فهرست — فقط هدر |
| ج) شیشه مات مریم‌گلی روی برگ مات، فهرست مراقبت، تب امروز/پیش‌رو/انجام‌شده، تیک دایره‌ای سبز، کارت راهنما با آبجکت سه‌بعدی | وظایف + امروز، حالت روشن | شیشه روشن ۵۵ تا ۷۰٪ روی `bg_day`، تب کپسولی بخش‌بندی‌شده، تیک دایره‌ای (پر Pine 600، تیک سفید = 6.32 ✅)، کارت راهنما با یک آبجکت سه‌بعدی (`watering_can`) | متن مستقیم روی برگ مات‌نشده؛ کنتراست کم مریم‌گلی روی مریم‌گلی (متن Moss روی Mist مردود است — گونه `#52765A`)؛ بیش از یک آبجکت سه‌بعدی در هر صفحه |
| د) شیشه خاکستری‌سبز، داک کپسولی شناور، آمار Bento، نمودار میله‌ای کپسولی با برجسته‌کردن امروز | داک ناوبری، ورزش/آمار | داک کپسولی شناور (موجود است — به شیشه جنگلی رنگ شود)، گرید Bento آمار، میله کپسولی با امروز برجسته در Amber/Pine | ته‌رنگ خاکستری (بی‌روح) — هویت سبز حفظ شود؛ کاشی Bento با متن بدنه روی شیشه؛ میله نمودار Moss روی روشن (2.67 ❌) |
| ه) هدر کوهستان مه‌آلود، چک‌این حال، حلقه پیشرفت ۳/۵، نقل‌قول سریف | خانه، مربی، اهداف، گزارش هفتگی | نوار هدر مه‌آلود (`bg_dawn`/`hero_coach`)، ردیف حال با آیکون برداری، حلقه پیشرفت با کسر، بلوک نقل‌قول نسخ (فونت بخش ۴) | نقل‌قول سریف در اندازه کوچک (حداقل 20px، line-height حداقل 1.8؛ نستعلیق حداقل 2.0)؛ مسیر حلقه آن‌قدر کم‌رنگ که دیده نشود (حداقل 3:1 با پس‌زمینه)؛ آیکون حال به‌صورت ایموجی/رستر |

**نکته عرضی:** کد فعلی داک، رده‌های شیشه، زبان کپسولی و شعاع کارت 24 را دارد؛ مهاجرت، پالت + شفافیت شیشه + مقیاس تایپ + دارایی‌هاست، نه بازنویسی کامپوننت. دو ریسکی که در راستی‌آزمایی باید دروازه شوند: (۱) شیشه تیره ۶ تا ۱۰٪ روی تصویر (کنتراست بدترین پیکسل)، (۲) متن اکسنت روی Mist (گونه‌های اصلاح‌شده بخش ۲٫۱).

## ۱۰. دارایی‌های تصویری

سبک واحد همه دارایی‌ها: رندر نیمه‌واقعی نرم همسان با دیورامای فعلی، نور از بالا-چپ، پالت توکن‌های بخش ۲. قالب WebP، پس‌زمینه شفاف برای گیاهان، نسخه‌های 2x و 3x، هر دارایی زیر 150KB (کیفیت ۷۲ تا ۸۲، پس از خروجی بررسی شود). ابعاد زیر پیکسل خروجی نهایی است (حدود 3x اندازه dp). α یعنی پس‌زمینه شفاف.

**بلوک STYLE — عیناً ابتدای هر پرامپت رستر بیاید؛ پرامپت هر دارایی = STYLE + سوژه، آماده کپی:**

> `Semi-realistic soft 3D render, calm luxurious garden, soft diffused light from top-left, gentle rim light, matte clay-like materials with subtle subsurface scattering on leaves, shallow depth of field, color palette strictly deep forest green #0B1F16, pine green #2F6B4A, moss #6FA07A, sage #C9DCC4, mist #EEF3EC, warm cream #F4EEE3, terracotta #C47A4D, amber #E3A53C, river teal #4FB3C2, berry #B5566B, serene premium wellness-app illustration, no text, no letters, no people, no hands, no watermark, no logo`

| فایل | کاربرد | ابعاد px | قالب | سوژه پرامپت (پس از STYLE) |
|---|---|---|---|---|
| `plant_stage_1.webp` | دانه عادت | 900×900 | WebP α | `a single glossy seed resting on dark rich soil in a small terracotta pot, one tiny cream root tip emerging, centered, lots of empty space above` |
| `plant_stage_2.webp` | جوانه | 900×900 | WebP α | `a young sprout with two small sage-green cotyledon leaves in a terracotta pot of dark soil, centered, lots of empty space above` |
| `plant_stage_3.webp` | نهال | 900×900 | WebP α | `a young plant with six fresh moss-green leaves on a slender stem in a terracotta pot, centered` |
| `plant_stage_4.webp` | گیاه در حال رشد | 900×900 | WebP α | `a lush leafy plant with layered pine-green and moss leaves and one small amber bud, terracotta pot, centered` |
| `plant_stage_5.webp` | گیاه کامل/گل‌داده | 900×900 | WebP α | `a mature flourishing plant in full bloom, layered green leaves, soft berry-pink and amber flowers, gentle golden glow, terracotta pot, centered` |
| `plant_thirsty.webp` | عادت جاافتاده (تشنه) | 900×900 | WebP α | `a wilting plant with drooping sage leaves and dry cracked soil in a terracotta pot, muted desaturated greens, one falling leaf, centered` |
| `hero_goal.webp` | هدر اهداف | 1600×1000 | WebP | `a small stone path winding up a mossy hill toward a single glowing amber lantern and a young tree at the summit, misty forest background, wide composition with empty sky in upper third` |
| `hero_quit.webp` | هدر ترک عادت | 1600×1000 | WebP | `a broken chain of grey stone links on forest floor transforming into green vines and small white flowers, soft light breaking through pine trees` |
| `hero_learning.webp` | هدر یادگیری | 1600×1000 | WebP | `an open book made of layered leaves on a mossy stone, small glowing fireflies rising like sparks of ideas, pine forest bokeh background` |
| `hero_fitness.webp` | هدر ورزش | 1600×1000 | WebP | `a winding river-teal stream flowing between smooth river stones and fresh green banks, morning mist, sense of gentle movement` |
| `hero_focus.webp` | هدر تمرکز | 1600×1000 | WebP | `a single perfectly round moss stone in still misty water with one concentric ripple, a small pine sapling beside it, minimal zen composition` |
| `hero_coach.webp` | هدر مربی | 1600×1000 | WebP | `a wise old olive-like tree with a warm amber lantern hanging from a branch, circular stone bench beneath, dawn mist` |
| `hero_tasks.webp` | هدر وظایف/امروز | 1600×1000 | WebP | `neat rows of young seedlings in dark soil at dawn, one row freshly watered and glistening, soft sage mist` |
| `hero_calendar.webp` | هدر تقویم | 1600×1000 | WebP | `a circular stone sundial in a forest clearing surrounded by four seasonal saplings, soft top-left light` |
| `bg_dawn.webp` | پس‌زمینه پیش‌مات سپیده‌دم | 1080×1920 | WebP، مات در پس‌پردازش (sigma حدود 40) + تیره‌شده | `misty pine forest at dawn, soft amber sunrise glow through layered green ridges, very soft, low detail, dark foreground` |
| `bg_day.webp` | پس‌زمینه پیش‌مات روز | 1080×1920 | WebP، مات | `bright sage and mist-green forest canopy with soft daylight filtering through leaves, very soft, low detail` |
| `bg_dusk.webp` | پس‌زمینه پیش‌مات غروب | 1080×1920 | WebP، مات + تیره‌شده | `pine forest at dusk, deep forest-green shadows, last terracotta-amber light on ridge tops, very soft, low detail` |
| `bg_night.webp` | پس‌زمینه پیش‌مات شب | 1080×1920 | WebP، مات + تیره‌شده | `dark forest at night, deep green-black pine silhouettes, faint river-teal moonlight and tiny warm fireflies, very soft, low detail` |
| `diorama_island.webp` | جزیره خانه | 1600×1200 | WebP α | `a floating circular island diorama of a miniature garden: layered green terraces, tiny pine trees, a small river-teal pond, stone path and one amber lantern, cutaway soil and rock underside, centered on transparent background` |
| `empty_pot.webp` | حالت‌های خالی | 900×900 | WebP α | `an empty terracotta pot with fresh dark soil and a small wooden plant marker, waiting to be planted, centered, hopeful mood` |
| `celebration_bloom.webp` | streak/هدف انجام‌شده | 900×900 | WebP α | `a burst of soft petals, leaves and golden pollen particles rising in a gentle spiral, berry, amber and sage tones, centered on transparent background` |
| `watering_can.webp` | کنش مراقبت | 600×600 | WebP α | `a small matte sage-green watering can with a gentle arc of sparkling water droplets, centered` |
| `onboarding_1_garden.webp` | آنبوردینگ ۱ | 1200×1200 | WebP α | `a miniature garden diorama island with five plants at different growth stages in a row, terracotta pots, soft glow` |
| `onboarding_2_habits.webp` | آنبوردینگ ۲ | 1200×1200 | WebP α | `a hand-free scene of a watering can pouring light droplets onto a sprouting plant, morning sun rays, calendar-like stone tiles beneath` |
| `onboarding_3_focus.webp` | آنبوردینگ ۳ | 1200×1200 | WebP α | `a quiet forest clearing with a circular stone, still pond and one beam of soft light from top-left` |
| `onboarding_4_growth.webp` | آنبوردینگ ۴ | 1200×1200 | WebP α | `a young tree growing through concentric rings of moss and stone, rising amber sun behind layered ridges` |
| `app_icon_foreground.png` | پیش‌زمینه آیکون adaptive | 432×432 (مستر 1024×1024 هم خروجی شود) | PNG α | `a single elegant sprout with two sage leaves and one amber bud rising from a terracotta pot, bold simple silhouette, centered with generous padding, flat soft 3D, deep green and cream only` |
| `app_icon_background.png` | پس‌زمینه آیکون adaptive | 432×432 (+ مستر 1024) | PNG | `deep forest green #0B1F16 background with a very soft radial glow of pine green #2F6B4A in the upper left, subtle blurred leaf shapes at edges, no central object` |
| `app_icon_monochrome.png` | آیکون Themed اندروید ۱۳+ | 432×432 | PNG α، تک‌رنگ | `the same sprout-and-pot silhouette as a single solid white shape on transparent background, bold simple forms` (از ردیابی پیش‌زمینه مشتق شود؛ جدا تولید نشود اگر سیلوئت منحرف می‌شود) |

**آیکون‌های حال — مشخصات برداری (نه رستر):** آیکون خطی سفارشی 24×24dp، ضخامت خط 1.8px، سر و اتصال گرد، تک‌رنگ (`currentColor`)، به‌صورت مجموعه مسیر SVG/`CustomPaint` هم‌وزن Material outlined: `mood_sun` (دایره + ۸ پرتو کوتاه)، `mood_leaf` (طرح برگ + رگبرگ مرکزی)، `mood_cloud` (طرح ابر گرد)، `mood_rain` (ابر + ۳ قطره کج)، `mood_storm` (ابر + صاعقه). حالت‌ها: انتخاب‌نشده = Sage 200/Moss روی تیره، Pine 600 روی روشن؛ انتخاب‌شده = دیسک پر (Amber برای خورشید، Moss برگ، River باران، Berry طوفان) با گلیف Forest 950. ناحیه لمس حداقل 48dp، گلیف 24dp.

**یادداشت دارایی:** صفحه‌های جزئیات BreakoutHero از `hero_*` دوباره استفاده می‌کنند (سوژه وسط افقی، فضای سر در یک‌سوم بالایی؛ اگر breakout لفظی است نسخه α تولید و روی کارت Forest 800 ترکیب شود). `bg_*` باید مات **و** سقف‌روشنایی‌شده در پس‌پردازش باشد تا نسبت‌های شیشه بخش ۲٫۱ برقرار بماند؛ کنتراست بدترین پیکسل هر پس‌زمینه پیش از انتشار بررسی شود. بودجه کل رستر جدید حدود ۲۸ فایل × حداکثر 150KB ≈ حداکثر 4.2MB؛ مراحل گیاه یک چیدمان گلدان/خاک/نور مشترک دارند — به‌صورت یک شیت یا با seed ثابت تولید شوند تا یکدست بمانند.

**آیکون‌های رابط:** مجموعه خطی گرد با ضخامت ثابت (رده Phosphor یا Lucide) یا ادامه Material outlined فعلی؛ آیکون جهت‌دار برای RTL آینه‌ای شود (با `matchTextDirection`، نه انتخاب دستی — `AUDIT.md` یافته ۱۴). **آیکون اپ:** گیاه یا جزیره کوچک روی سبز جنگلی، adaptive + monochrome (ردیف‌های پایانی جدول) + اسپلش با `androidx SplashScreen` و `flutter_native_splash`.

## ۱۱. وضعیت فعلی کد در برابر هدف

خوانده‌شده از `lib/core/theme/app_tokens.dart`، `glass.dart`، `app_theme.dart`، `nature_motif.dart` و `pubspec.yaml` روی `main` فعلی.

**توکن‌های رنگ فعلی** (همه در `app_tokens.dart`، کلاس `AppTokens`) — سیستم teal‌محور v4.1/v6:
- اکسنت‌ها: `tealDeep #0F766E`، `tealAccent #14B8A6` (فقط پر/بزرگ؛ سفید رویش 2.49:1)، `tealDark #5EEAD4`، `darkTealDesat #68E0CD`، `tealSoft #D9EDE7`، `tealText #0B5E57`، `darkTeal #033236` (پایه شیشه تیره)، `darkTealInk #061E24`، `darkPrimaryContainer #0D3A42`، خزه‌ای `primary #4A7C59`، `primaryDeep #3C6A48`، `primarySoft #DCE8D4`، سفالی `accent #C4703F` (فقط پر/نمایش)، `accentDeep #9A5226`، `accentSoft #F3E2D3`، خطا `error #9C3A2A` و `darkError #FFB4AB`.
- سطوح روشن: `background #F6F1E7` (کرم گرم)، `surface #FFFDF8`، `surfaceTint #EFE8DA`، `ink #2B2620`، `mutedText #5F5346`، `cardBorder #E4DCCB`، گرادیان روشن `[#DCE6EA → #F4F7F9]`.
- سطوح تیره: `darkBackground #1E1B16` (پوست گرم، نه سبز)، `darkSurface #2A251F`، `darkSurfaceTint #362F26`، `darkSurfaceElevated #332D25`، `darkSurfaceSecondary #3E372C`، `darkSurfaceOverlay #453D30`، `darkPrimary #8FB996`، `darkAccent #D89A6A`، `darkText #F3EEE3`، `darkMutedText #B8D4CE`، `darkBorder #3A332A`، `darkBackgroundDeep #14120F`، گرادیان تیره `[#061E24 → #0D3A42 → #12808A]`.
- رنگ شناسه ماژول: `teal #7FA98A` (مریم‌گلی، مربی)، `skyBlue #5B7A8C` (تقویم)، `leafGreen = primary #4A7C59` (عادت/وظیفه)، `amber #B98A2F` (یادگیری)، `coral #A85A2E`، `pink #B0715C` (سلامت). رنگ صحنه: `darkAmber #C99A4A`، `darkRidgeFar #33503C`، `darkRidgeNear #24402E`، `darkLake #2A3B45`.
- سیم‌کشی تم (`app_theme.dart`): Material 3، `ColorScheme` روشن/تیره دست‌ساز از توکن‌ها (روشن: primary برابر tealDeep، secondary برابر accent، tertiary برابر skyBlue؛ تیره: primary برابر tealDark، secondary برابر darkAccent). کارت ساده سطح کار **مات** است (`surface`/`darkSurfaceElevated`، شعاع 24، حاشیه مویی، elevation صفر) — شیشه فقط قهرمان/کروم انتخابی است. دکمه/چیپ/بخش‌بندی کپسولی (`StadiumBorder`)، ورودی شعاع 20، شیت/دیالوگ/FAB شعاع 28.

**شیشه فعلی** (`glass.dart`، `nature_motif.dart`، `mobile_nav_dock.dart`):
- **۹ محل کد `BackdropFilter`**: `GlassBackground`، `GlassCapsule`، `GlassCard`، `_GlassAppBarBackground`، `ProgressiveBlurEdge` ×۳ نوار، `GlassPanel`، دایره جزیره جستجو.
- سیگما: کروم/ناو/نوار اپ **8** (در P0 از ۲۰/۲۴ کم شد)، کارت **12**، قهرمان/شیت **20**، لبه پیشرونده **10/6/2** روی نوار 24px. شعاع blur هرگز متحرک نیست.
- پر: روشن `glass = 0xCCFFFFFF` یعنی **سفید ۸۰٪**؛ تیره `darkGlass = 0xCC033236` یعنی `#033236` با ۸۰٪. (بازه ۶۵ تا ۷۲٪ دروازه AA روی تیره‌ترین پیکسل دیوراما را رد نکرد؛ ۸۰٪ مقدار امن اندازه‌گیری‌شده است.) شیت پایین و چیپ/بخش انتخاب‌نشده همان پر را بدون blur خودشان دارند.
- حاشیه: روشن سفید ۵۰٪، تیره سفید ۳۵٪؛ لبه specular بالایی روشن ۶۰٪، تیره ۴۰٪، به‌صورت overlay یک‌پیکسلی جدا با فاصله 28px از دو سر. لنز ناو: روشن پر سفید ۷۸٪/حاشیه ۷۵٪، تیره پر سفید ۱۴٪/حاشیه ۳۰٪.
- سایه: شیشه روشن `0 12 32 rgba(6,30,36,0.18)`، تیره مشکی ۴۰٪؛ کارت `0 8 24 rgba(43,38,32,0.08)`.
- قوانین در کد: شیشه فقط لایه عملکردی + قهرمان انتخابی؛ **شیشه روی شیشه ممنوع**؛ فهرست متراکم/فرم/متن بلند روی کارت مات.

**تایپوگرافی فعلی:** یک خانواده باندل‌شده: Vazirmatn وزن‌های **400/500/700 فقط** (فایل w600 نیست؛ w500 نیم‌پررنگ است و کامنت کد تحمیلش می‌کند). فایل‌ها در `assets/fonts/`: Regular ‏122,752B، Medium ‏122,656B، Bold ‏123,036B (مجموع حدود 368KB). **هیچ `textTheme` سفارشی نیست** — مقیاس پیش‌فرض Material 3 با `fontFamily: 'Vazirmatn'` در کل تم. اندازه‌های واقعی کد: تیتر خانه `headlineSmall` بازنویسی‌شده به **30**، `titleLarge` پیش‌فرض 22، `titleMedium` 16، `bodyLarge` 16، `bodyMedium` 14، `bodySmall` 12، برچسب چیپ **13** با w500، برچسب ناو **10** با w500 و ارتفاع 1.2، به‌علاوه `fontSize: 12` پراکنده ×۱۸، 13 ×۶، 11 ×۲. line-height تقریباً هیچ‌جا صریح نیست (فقط ناو 1.2)؛ متن بدنه پیش‌فرض M3 را ارث می‌برد (حدود 1.43 برای bodyMedium) — زیر هدف حداقل 1.6 فارسی. تله مستند در کد: سبک برچسب سطح تم **باید** `fontFamily` را نام ببرد وگرنه برچسب‌ها در CanvasKit وب ناپدید می‌شوند؛ تم `SegmentedButton` هرگز نباید `textStyle` بگیرد.

**فاصله/شعاع/حرکت فعلی:** توکن فاصله فقط `spacingSmall 8`، `spacingMedium 16`، `spacingLarge 24` و `maxContentWidth 720`؛ پدینگ صفحه در عمل 16، حاشیه عمودی کارت 8 (یعنی 16px بین کارت‌ها). شعاع: `radiusSmall 12`، `radiusMedium 20`، `radiusCard 24`، `radiusLarge 28`، `radiusCapsule 999`؛ ناو: ارتفاع کپسول 64، لنز 52 با شعاع 26، فاصله داک 16 از طرفین و 44 از پایین، آیکون 24 (باریک 22)، برچسب 10. حرکت: `transitionFast 180ms`، `transitionSpring 350ms`، `transitionStagger 350ms`، `springCurve = easeOutCubic`؛ فنر ناو سختی 280/میرایی 30، لغزش لنز 280ms، کوچک‌شدن 300ms، مورف جستجو 420ms، hover ‏120/150ms، فشردن 120ms با مقیاس 0.94 (چیپ 0.97/100ms)، تغییر رنگ 160ms. منحنی‌های کل اپ: `easeOut` ×۸، `easeOutCubic` ×۲. مدت‌های بیرون از مجموعه توکن هم هست: 450/600/1200ms.

**دارایی فعلی:** `assets/` دقیقاً ۵ فایل دارد. تصویرها: `assets/images/v4-diorama-light.webp` ‏52,530B ابعاد 1200×800 و `v4-diorama-dark.webp` ‏57,292B ابعاد 1200×800 (WebP RGB). `AppBackground` = گرادیان + دیوراما cover + (فقط تیره) ۳ چاه نور شعاعی + اسکریم (سفید ۲۰٪ روشن / `#061E24` با ۳۰٪ تیره) + دانه کدساخته. `NatureHero` = نوار دیوراما 110px + `GlassPanel` پایین با شعاع 20. جایگزین‌های `NatureScene`/`SproutMotif` نقاشی `CustomPaint`‌اند. هیچ دارایی مرحله گیاه، قهرمان، حال یا آنبوردینگ هنوز نیست.

**آیکون فعلی:** فقط Material Icons (`uses-material-design: true`، **هیچ بسته آیکونی** در pubspec نیست؛ وابستگی‌ها Riverpod/Drift/SharedPreferences/shamsi_date/notifications/timezone است). ۱۰۹ گلیف متمایز `Icons.*`، بیشتر گونه `_outlined`. `ClayGlassIcon` گلیف Material را در دیسک رنگی + کمان specular برای جای حداقل 40px می‌پیچد.

### جدول تفاوت فعلی و هدف

| جنبه | فعلی | هدف | شکاف |
|---|---|---|---|
| پس‌زمینه تیره | پوست گرم `#1E1B16`، پایه شیشه teal `#033236` | Forest 950 `#0B1F16`، Forest 800 `#163A2A` | چرخش رنگ قهوه‌ای/teal به سبز جنگلی عمیق؛ همه سطوح تیره دوباره مشتق شوند |
| پس‌زمینه روشن | کرم `#F6F1E7`، سطح `#FFFDF8` | Mist 50 `#EEF3EC`، Cream `#F4EEE3` | گرم به مه خنک؛ Cream نزدیک پس‌زمینه فعلی است (قابل استفاده دوباره به‌عنوان متن روی تیره) |
| اکسنت اصلی | Teal `#0F766E` / `#5EEAD4` | Pine 600 `#2F6B4A`، Moss 400 `#6FA07A`، Sage 200 `#C9DCC4` | teal بازنشسته شود؛ خزه‌ای `#4A7C59` بین Pine و Moss است — نزدیک‌ترین توکن موجود |
| اکسنت گرم | سفالی `#C4703F`/`#9A5226`، اخرایی `#B98A2F` | Terracotta `#C47A4D`، Amber `#E3A53C` | خانواده بسیار نزدیک؛ نسخه هدف روشن‌تر است (مردودی‌های روی روشن در بخش ۲٫۱) |
| اکسنت سرد | تخته‌سنگی `#5B7A8C`، مریم‌گلی `#7FA98A`، رز غبارآلود `#B0715C` | River `#4FB3C2`، Berry `#B5566B` | River بسیار اشباع‌تر/فیروزه‌ای‌تر است؛ Berry تقریباً صورتی تیره‌شده |
| پر شیشه | ۸۰٪ مات در هر دو حالت | تیره: سفید ۶ تا ۱۰٪؛ روشن: سفید ۵۵ تا ۷۰٪ | **بزرگ‌ترین تغییر:** شیشه تیره واقعاً نیمه‌شفاف می‌شود (کنتراست به پس‌زمینه وابسته می‌شود — بخش ۲٫۱)؛ شیشه روشن کمی شفاف‌تر |
| مقیاس تایپ | پیش‌فرض M3، تیتر 30، بدنه 14 | Display 32/H1 24/H2 20/Title 17/Body 15/Caption 12، ارتفاع خط حداقل 1.6 | `textTheme` صریح لازم است؛ بدنه +۱، تیتر +۲، ارتفاع خط همه‌جا بالا |
| شعاع | کارت 24 ✅، چیپ/دکمه کپسولی ✅، ورودی 20، شیت 28 | کارت 24، چیپ/دکمه کپسولی | همین حالا منطبق است |
| حاشیه/فاصله | صفحه 16، فاصله کارت 16، فاصله 8/16/24 | صفحه 20، فاصله کارت 12، شبکه 4/8 | صفحه +۴، فاصله کارت −۴، گام‌های 4/12/20 اضافه شود |
| حرکت | 180/350ms، easeOutCubic، فنر ناو 280/30، بیرون‌زدگی تا 1200ms | ۱۸۰ تا ۳۲۰ms | بیشتر منطبق است؛ فنر 350ms + مورف 420ms + بیرون‌زدگی‌ها از بازه بیرون‌اند |
| دارایی | ۲ دیوراما 1200×800 | مجموعه کامل «باغ زنده» (بخش ۱۰) | حدود ۲۸ دارایی رستر جدید |
| آیکون | Material outlined ×۱۰۹ | آیکون حال به‌صورت مشخصات برداری؛ بقیه نامشخص | Material بماند؛ مجموعه حال سفارشی اضافه شود |

## ۱۲. محدودیت فنی و ترتیب اجرا

**محدودیت‌های اجباری:**
- `BackdropFilter` روی گوشی میان‌رده اندروید گران است: حداکثر ۲ لایه blur زنده در هر صفحه (داک و شیت)؛ بقیه کارت‌ها شیشه جعلی (رنگ نیمه‌شفاف روی پس‌زمینه پیش‌مات‌شده). همه داخل `RepaintBoundary`.
- حالت «کارایی» خودکار دستگاه ضعیف (بدون blur و ذرات) + گزینه در تنظیمات.
- هدف 60fps پایدار روی گوشی در حد Galaxy A52؛ با DevTools پروفایل و گزارش اعداد.
- کنتراست متن روی شیشه حداقل 4.5:1؛ اگر نه، پر کارت پررنگ‌تر شود.
- semanticLabel همه المان‌های تصویری، ناحیه لمس حداقل 48dp، متن بزرگ تا ۲۰۰٪.
- تغییرات فقط روی لایه presentation؛ منطق، Riverpod providers و دیتابیس دست نخورند مگر داده رشد گیاه (با migration).

**ترتیب اجرا:**
۱. `DESIGN_SYSTEM.md` (همین سند) — منتظر تأیید مالک.
۲. پیاده‌سازی توکن‌ها و کتابخانه کامپوننت + صفحه Gallery.
۳. بازطراحی صفحه «امروز» به‌عنوان نمونه مرجع؛ اسکرین‌شات روشن و تیره.
۴. باغ و سیستم رشد گیاه، سپس بقیه صفحه‌ها به ترتیب اهمیت.
۵. golden test هر کامپوننت (light/dark/RTL/متن بزرگ) و گزارش کارایی.

پایان هر مرحله: `flutter analyze` بدون خطا، تست‌ها سبز، بیلد release موفق روی GitHub Actions و گزارش کوتاه با اسکرین‌شات.

## ۱۳. سیستم طراحی نسخه ۲ (2026-12-12 — بازطراحی کامل لایه UI)

هویت «باغ زنده» عوض نشده؛ v2 همان زبان را به استاندارد تجاری پریمیوم می‌رساند: سلسله‌مراتب عمدی، ریتم فاصله، مقیاس تایپ بدون برخورد، موشن یکدست. معیارها: گرمای Finch، پرداخت Fabulous، وضوح Structured، سادگی Streaks، زیبایی Forest — الگو، نه کپی. همه APIهای v1 سر جایشان‌اند؛ v2 افزایشی است (فیلدهای تازه توکن اختیاری‌اند، کامپوننت تازه اضافه شده، هیچ امضای عمومی نشکسته).

### ۱۳٫۱ نقش‌های رنگی تازه (همه اندازه‌گیری‌شده، قفل‌شده با تست)

| نقش | روشن | نسبت | تیره | نسبت |
|---|---|---|---|---|
| `mutedText` (بازبینی‌شده) | `#47624E` | 5.97 روی Mist، 6.39 روی Surface | Sage 200 (بدون تغییر) | 11.88 روی 950 |
| `faintText` (آرام‌ترین متن AA) | `#5A7263` | 4.64 روی Mist، 4.96 روی Surface | `#9DB89E` | 8.01 روی 950، 5.85 روی 800 |
| `surfaceSunken` (چاه فرورفته) | `#E2EBDF` | متن اصلی رویش 14.06 | `#08170F` | کرم رویش 15.96 |
| `amberText` | `#8A5A10` | 5.26 روی Mist | Amber `#E3A53C` | 7.95 روی 950 |
| `focusRing` (رابط، ≥3) | Pine 600 | 5.62 | Amber | 7.95 |
| `disabledFill/onDisabled` | `#DCE4DA/#6B7A6E` | 3.49 (معاف WCAG، بالای 3) | `#22392C/#8FA393` | 4.63 |
| `successContainer/on…` | `#DCEAD8/#23402E` | 9.11 | `#1E4A36/#C9DCC4` | 6.95 |
| `warningContainer/on…` | `#F6E7C8/#6B4A12` | 6.57 | `#4A3814/#F2D492` | 7.82 |
| `errorContainer/on…` | `#F3DDE0/#7A2E3E` | 7.09 | `#4A2430/#F0C4CE` | 8.51 |
| `infoContainer/on…` | `#D9ECEE/#1F4E57` | 7.52 | `#173F47/#BFE3EA` | 8.37 |

- `chartPalette`: پنج رنگ سری نمودار که در هر دو حالت ≥4.5 روی پس‌زمینه‌اند، پس برچسب سری هم‌رنگ خود نشان است.
- شیشه جعلی پیش‌فرض می‌ماند؛ blur زنده فقط داک+شیت (سقف ۲ لایه/صفحه). سایه‌ها دولایه و رنگ‌باغی شدند (`shadowsFor(0..3)`: تماس تنگ + هاله محیطی سبز) و `glow()` درخشش نرم عنصر فعال/اصلی است — تزئینی، هرگز تنها حامل وضعیت نیست.
- ریتم فاصله: حاشیه صفحه 20، فاصله کارت 12، `sectionGap` ‏28 پیش از هدر بخش، `sectionHeaderGap` ‏12 زیر آن. شبکه 4/8 سر جایش است.

### ۱۳٫۲ مقیاس تایپ v2 (`GardenType` + متدهای نقش روی توکن)

Display 34 (لیلا، یکی در هر صفحه) / Headline 26 (لیلا) / Title 20 پینار بولد / Subtitle 17 نیم‌بولد / Body 15 (ارتفاع خط 1.65–1.7) / BodySmall 13 / Caption 12 با `faintText` / Stat 28 و Timer 44 با ارقام تبولار فارسی (`FontFeature.tabularFigures`) تا شمارنده و تایمر نلرزند. برخوردهای v1 (20/20، 17/17، 15/15) حذف شدند؛ هر گام هم اندازه هم وزن متفاوت دارد. `textTheme` تم دقیقاً همین مقیاس است.

### ۱۳٫۳ موشن v2 (`GardenMotion`)

| قصد | مدت | منحنی |
|---|---|---|
| فشردن (مقیاس 98٪) | 120ms | easeOutCubic |
| تغییر کوچک (چیپ، آیکون، hover) | 180ms | easeOutCubic |
| کامپوننت (قرص بخش‌بندی، برچسب داک، شیت) | 240ms | easeOutCubic |
| گذار صفحه | 320ms | emphasized ‏(0.2,0,0,1) برای رانش، easeOutCubic برای محو |
| جشن موفقیت (گل‌برگ) | 640ms تک‌شات | easeOutCubic |
| ورود پلکانی | گام 40ms، سقف ۸ آیتم | fade + برخاستن 12dp |

- گذار صفحه: fade-through + رانش shared-axis کوتاه آگاه از RTL (در RTL از چپ می‌آید)؛ در `AppTheme.pageTransitionsTheme` سیم‌کشی شده تا همه `MaterialPageRoute`ها بدون تغییر call-site بگیرندش. با reduce-motion سیستم، فقط cross-fade می‌ماند.
- همه موشن‌ها از `gardenMotion()`/`GardenEffects` رد می‌شوند: reduce-motion یا حالت کارایی = فوری/بدون سفر. شعاع blur هرگز متحرک نمی‌شود. جشن (`GardenCelebration`) فقط با flip ‏false→true یک بار می‌ترکد؛ در reduce-motion فقط نشان موفقیت ثابت است.

### ۱۳٫۴ آیکونوگرافی

فقط خانواده گرد Material (`_rounded`/`_outlined`)، سه اندازه 20/24/28 (`GardenIcon`)، ضخامت خط آیکون دست‌ساز 1.8 در باکس 24. جهت‌دارها در RTL آینه می‌شوند (`GardenDirectionalIcon`/`matchTextDirection`)؛ تیک، ساعت، پخش و جستجو آینه نمی‌شوند. ممیزی v2: آخرین `Icons.check` تیز در کروم به `check_rounded` رسید.

### ۱۳٫۵ کامپوننت‌ها

- **تازه:** `GardenButton` (اصلی/ثانویه/شبح/خطر، لودینگ بدون تغییر اندازه، 52dp)، `GardenChip` (هدف 48dp، قرص انتخاب‌شده با glow)، `GardenSectionHeader`، `GardenIconButton`، `showGardenSheet`/`showGardenDialog`/`showGardenSnackBar` (بالای داک)، اسکلتون‌های هم‌چیدمان (`GardenSkeletonCard/Tile/BentoPair/Chart/Page` با اعلام یک‌باره «در حال بارگذاری…»)، `GardenStagger`، `GardenCelebration`، `GardenAnimatedNumber`، `GardenFadeThrough`، `GardenV2Showcase` (همان ویجت گالری و گلدن‌ها).
- **ارتقایافته درجا (API ثابت):** GlassCard سایه دولایه+glow فشردن؛ داک سایه شناور+glow تب فعال؛ SegmentedPills ریل فرورفته+هپتیک؛ BentoStat عدد قهرمان 28 تبولار؛ ProgressRing کمان گرادیانی خزه→کاج و نوک کهربایی در تکمیل؛ QuoteCard صدای Headline لیلا؛ BreakoutHero تیتر Headline؛ EmptyState تیتر Headline؛ TaskTile پس‌زمینه حذف با جفت اندازه‌گیری‌شده errorContainer (کرم روی Berry زیر AA بود).
- **تم:** دکمه‌ها 52dp با حالت غیرفعال توکنی، ورودی چاه فرورفته با حلقه فوکوس 2px، شیت با دستگیره 40×4، popup/tooltip/badge توکنی.
- یادداشت هماهنگی: `GardenSectionHeader` و `GardenSkeleton` از barrel پنهان‌اند چون صفحه‌های فیچر فعلاً هم‌نامشان را از `features/coach/garden_presentation.dart` می‌گیرند؛ نسخه دیزاین‌سیستم با ایمپورت مستقیم در دسترس است و باید روی همین‌ها یکدست شود.

## ۱۴. سیستم طراحی نسخه ۳ — شیشهٔ مایع «باغ زنده» (2026-12-12)

v3 از زبان طراحی Liquid Glass اپل **الهام** می‌گیرد؛ ادعای انطباق با HIG اپل نیست. مبنای تصمیم‌ها `LIQUID-GLASS-RESEARCH.md` است: اصول از منابع اولیهٔ اپل خوانده شده‌اند، اما تقریباً همهٔ عددها (سیگمای بلور، آلفای پرکننده، فنرها) تصمیم خودمان‌اند، نه مقدار منتشرشدهٔ اپل — اپل تقریباً هیچ عدد مادی منتشر نمی‌کند. انحراف آگاهانه: کارت‌های محتوا هم شیشه‌ای می‌مانند (هویت «باغ زنده»)، درحالی‌که قانون دولایهٔ اپل شیشه را فقط برای لایهٔ عملکردی می‌خواهد؛ این انتخاب برند است، نه انطباق. شیشهٔ Clear برای هیچ سطح متن‌داری استفاده نمی‌شود؛ همه‌جا معادل Regular است.

### ۱۴٫۱ سطوح ماده (`GardenMaterialLevel` در `garden_liquid_glass.dart`)

| سطح | کجا | بلور زنده | دستور |
|---|---|---|---|
| `chrome` | داک، هدر، شیت، دیالوگ، اسنک‌بار | تنها سطح مجاز | گرادیان پرکننده (روشن: سفید ۹۰٪→۸۴٪؛ تیره: جنگلی ۹۵۰ حدود ۷۶٪ با برق سفید)، لبهٔ آینه‌ای ۱px بالا، حاشیهٔ داخلی روشن‌بالا→تیره‌پایین (حس شکست نور)، سایهٔ دولایهٔ باغی |
| `content` | کارت‌ها | هرگز | شیشهٔ جعلی: گرادیان نیمه‌شفاف + لبهٔ آینه‌ای، فقط روی پس‌زمینهٔ پیش‌بلورشده/اسکریمِ سقف‌دار |
| `sunken` | ورودی، ریل سگمنت، اسکلتون | نه | چاه مات فرورفته، لبهٔ معکوس (خط تیرهٔ بالا، لب روشن پایین) |
| `prominent` | تنها اقدام اصلی هر صفحه | نه | رنگ روی پرکننده است، هرگز روی گلیف/متن؛ بقیهٔ کنترل‌ها خنثی می‌مانند — یک عنصر رنگی در هر ناحیهٔ صفحه |

حالت کارایی یا «کاهش شفافیت شیشه» هر چهار سطح را با همان چیدمان مات می‌کند (`chromeOpaque`/`contentOpaque`/sunken) و بلور زنده را خاموش می‌کند؛ هیچ پرش چیدمانی نباید رخ دهد.

### ۱۴٫۲ بودجهٔ بلور

حداکثر **دو** `BackdropFilter` زنده در هر صفحه، داک حساب‌شده. در حالت استراحت فقط داک است (هدر شیشهٔ جعلی + محو لبهٔ اسکرول است)؛ بازشدن شیت یا دیالوگ دومی را خرج می‌کند. دو سطح مودال شیشه‌ای هرگز روی هم نمی‌نشینند — دیالوگ روی شیت باید `liveBlur: false` بدهد. هیچ آیتم لیستی بلور زنده ندارد و شعاع بلور هرگز متحرک نمی‌شود. سیگماهای فعلی توکن: داک و شیت ۲۴، بقیهٔ کروم ۲۰ (`blurDock`/`blurSheet`/`blurChrome`)؛ پژوهش بازهٔ پایین‌تری پیشنهاد کرده بود، پس کالیبراسیون روی دستگاه و پروفایل اسکرول هنوز بدهکار است — عدد فعلی را «بهینهٔ ثابت‌شده» ندانید.

### ۱۴٫۳ شبکهٔ فاصله و شکل

شبکهٔ سخت ۴/۸: گام‌های `GardenSpace` ‏(4/8/12/16/20/24/32/40/48)؛ حاشیهٔ صفحه ۲۰، فاصلهٔ کارت ۱۲، فاصلهٔ بخش ۲۸، زیر هدر بخش ۱۲، پدینگ داخلی کارت ۱۶. مقدار خارج از شبکه در کد تازه ممنوع است؛ خط مویی ۱px و حلقهٔ فوکوس ۲px تنها استثناهای زیر ۴ هستند. شعاع‌ها: کوچک ۱۲، ورودی ۲۰، کارت ۲۴، شیت ۲۸، کپسول ۹۹۹؛ فرزندِ تو در تو هم‌مرکز است: `GardenRadius.concentric(parent, padding) = max(4, parent − padding)` تا مرکز گوشه‌ها یکی بماند.

### ۱۴٫۴ تایپوگرافی: لیلا قهرمان، کاغذ فقط یک واژه

تیتر قهرمان و تیتر صفحه همیشه **لیلا** است (`heroStyle`/`headlineStyle`، حداکثر یک قهرمان در هر صفحه)؛ تیتر هرگز کاغذ نیست — فرم‌های متراکم کاغذ در اندازهٔ تیتر خوانایی را می‌کشند. **کاغذ** فقط برای یک واژهٔ تزئینی کوتاه می‌ماند (`decorativeWordStyle`: حداکثر ۳ واژه، بدون رقم — کاغذ رقم فارسی ندارد — و حداقل ۲۸). بقیهٔ متن و رابط پینار است؛ روی شیشه وزن متن حداقل ۵۰۰ و تیتر ۶۰۰–۷۰۰، بدون وزن مویی و بدون متن کوچک رنگی روی شیشه.

### ۱۴٫۵ کنتراست و دسترس‌پذیری ماده

متن بدنه حداقل ۴٫۵ به ۱ و متن بزرگ/رابط حداقل ۳ به ۱، اندازه‌گیری‌شده روی **بدترین پیکسل** پشت سطح، نه میانگین — شیشه پس‌زمینهٔ ثابت ندارد. روی شیشهٔ کروم فقط `onSurface`/`mutedText` می‌نشیند؛ `faintText` روی کروم یا چاه فرورفته AA نیست و ممنوع است. سه تعدیل‌گر ماده کنار هم‌اند: «کاهش حرکت» (تنظیم داخل برنامه یا پرچم سیستم)، «کاهش شفافیت شیشه» (تنظیم داخل برنامه؛ پرچم کنتراست بالای سیستم هم به آن نگاشت می‌شود چون فلاتر پرچم مستقیم کاهش شفافیت ندارد) و حالت کارایی. هدف لمسی حداقل ۴۸dp و مقیاس متن تا ۲۰۰٪ بدون بریدن برچسب داک.

### ۱۴٫۶ داک شناور

کپسول شیشهٔ کروم پنج‌تبی روی خود صفحه شناور است؛ محتوا زیرش اسکرول می‌شود و از زیر شیشه دیده می‌شود. تب فعال قرص `prominent` با برچسب بازشونده و مورف مایع (فنر لنز، `nav_lens.dart`) دارد، بقیه فقط آیکن‌اند؛ ارتفاع کپسول و فاصلهٔ امن پایین از `SafeArea`/اینست واقعی سیستم حساب می‌شود، نه عدد سخت‌کد، و با مقیاس متن رشد می‌کند تا آخرین ردیف زیر داک پنهان نشود (`gardenDockClearance`). داک تنها بلور زندهٔ حالت استراحت است؛ وقتی مینی‌پلیر تمرکز دیده می‌شود داک به شیشهٔ جعلی می‌رود تا بودجهٔ دو بلور نشکند.

### ۱۴٫۷ مجموعهٔ دارایی سه‌بعدی

رندرهای سفالی سه‌بعدی جای عناصر تخت دوبعدی را گرفتند: پنج مرحلهٔ رشد گیاه، گیاه تشنه، گلدان خالی، آب‌پاش (نشان آبیاری گیاه تشنه) و شکوفهٔ جشن — قرارداد کامل در `app/assets/images/garden/V3-ASSETS.md`. همه روی بوم شفاف ۶۴۰×۶۴۰ با گلدان هم‌شکل و خط پایهٔ مشترک (پایین گلدان در y=600) ساخته شده‌اند تا رشد، رشد گیاه خوانده شود نه تغییر اندازهٔ گلدان؛ سایهٔ زمین در رابط کشیده می‌شود، در تصویر پخته نیست. هر فایل زیر ۶۰KB است و جداگانه در `pubspec.yaml` فهرست می‌شود تا `raw/` هرگز وارد بسته نشود.

## ۱۵. سیستم آیکون نسخهٔ ۴ (2026-12-13 — رأی مالک: آیکون‌ها بی‌کیفیت‌اند)

ممیزی: ۵۶۴ ارجاع به گلیف‌های عمومی متریال در ۷۵ فایل، ۱۹۹ نام متمایز؛ ترکیب پر/توخالی ناهمگون (قلب پر کنار برگ نازک در داک)، وزن خط و اندازهٔ نوری متفاوت هر گلیف، و هویت صفر — آیکون‌ها «قالب آماده» خوانده می‌شدند و کنار تایپوگرافی پینار/لیلا و گیاه سه‌بعدی ارزان به نظر می‌رسیدند.

سیستم تازه (`app/lib/core/design_system/garden_icons.dart`): یک مجموعهٔ برداری اختصاصی برای کل برنامه، بدون فونت آیکون و بدون تصویر رستری در رابط. هر گلیف هندسه روی شبکهٔ ۲۴×۲۴ با خط یکدست ۱٫۹، سر و اتصال گرد، ناحیهٔ زندهٔ نوری حدود ۲۰ واحد (ساخت‌وساز هم‌سطح Lucide)؛ در هر اندازه و DPI تیز است و کنار متن فارسی یک وزن بصری دارد. مقیاس اندازه سخت است: ۱۶/۲۰/۲۴/۲۸ (`GardenIcon.tiny/small/medium/large`). گونهٔ توخالی و پر جفت طراحی شده‌اند؛ جزئیات داخلی گونهٔ پر از سیلوئت بریده می‌شود (تیک داخل دایرهٔ پر، سوراخ کلید داخل قفل پر). گلیف‌های جهت‌دار (پیکان، شورون، پاسخ/برگشت/ارسال) در RTL آینه می‌شوند؛ متقارن‌ها نه.

آیکون‌های هویتی باغی‌اند: طلوع (امروز)، تقویم با تیک (برنامه)، جوانهٔ دولبرگ (باغ)، قلب با خط نبض (سلامت)، شخص (من)، قطرهٔ آبیاری، شعلهٔ زنجیره، لالهٔ عادت‌ها و برگ. داک در استراحت توخالی و در انتخاب پر است. مجموعهٔ حال‌وهوا و برگ موفقیت هم به همان خط ۱٫۹ رفتند تا هیچ آیکونی با وزن دیگر نماند. هر ۲۱۶ گلیف در تست نقاشی می‌شوند و شیت تماس طلایی روشن/تیره قفل است (`test/design_system/garden_icons_test.dart`)؛ گالری داخلی هم بخش «سیستم آیکون باغ» دارد.

ویجت صفحهٔ اصلی همان هندسه را به‌صورت بردار اندرویدی دارد (جوانه، قطره، طلوع، کرونومتر تمرکز) و نقطه‌های رنگی قبلی حذف شدند. آیکون لانچر از منبع ۴۳۲×۴۳۲ با WebP بدون افت بازرندر شد: لایه‌های تطبیقی (پس‌زمینه/پیش‌زمینه/تک‌رنگ) و همهٔ چگالی‌های قدیمی با ماسک گرد؛ سوژه با اینست ۱۳٪ در ناحیهٔ امن ۶۱٪ می‌نشیند (ارتفاع سوژه ۵۷٫۷٪) و اسپلش همان پیش‌زمینه را با اینست ۱۸٪ می‌گیرد.

## 16. Style v4 — calm luxury (owner reference, 2026-12-13)

Owner direction: «طراحی میخوام تو این سبک باشه» with a meditation-app
reference. Mapped decisions:

- **Palette (warm muted sage/olive/cream/stone, both themes).**
  Brand: forest950 `#22261C`, forest800 `#333A2A`, pine600
  `#5F6F4E`, moss400 `#93A07A`, sage200 `#D3D8BE`, mist50/cream
  `#F2EEE3`/`#F4EEE3`, terracotta `#B98A63`, warm gold `#C9A35C`,
  stone-teal river `#7E968C`, berry `#A96A72`. Light = warm cream
  ground `#F2EEE3`, surface `#F8F4EA`, primary olive `#5F6F4E`;
  dark = deep warm olive-charcoal ground `#1E211A` (never
  blue-black), surface `#282C22`, primary sage `#A8B08C`. All text
  pairs re-measured; contrast suite locks >= 4.5:1 (light
  onSurface/bg 11.98, muted 5.85, faint 4.60; dark 13.56 / 9.64 /
  7.08; accents 4.55+ light, 6.10+ dark).
- **Photographic nature imagery** replaces illustration in the
  living header (4 time states), page heroes, onboarding and the
  paywall artwork card: magnolia bloom in sage mist (dawn/day) and
  river stones with cream silk (dusk/night), soft directional
  light, shallow depth. WebP, every file < 60 KB. Header text sits
  on the existing forest scrim; worst-pixel cream contrast
  measured 8.19–10.84:1 across the four states.
- **Material**: frosted glass over photo, hairline specular edge,
  soft warm shadows (olive-tinted). Category/row leading marks are
  frosted **squircle chips** (radius 0.34×size) with the v4
  thin-line icons. Primary CTA is a **cream pill with dark text**
  in dark mode; in light mode the pill inverts to deep olive with
  cream text (a cream pill on cream ground would fail contrast —
  same quiet pill, inverted per theme). Warm gold is the sparing
  accent (secondary, focus ring, amber text).
- **Typography**: lighter hierarchy — card/section titles w600
  (never bold), Leila display heroes, hierarchy by size/weight/
  colour only; no letter-spacing on connected Persian script.
- 3D plants/pots unchanged (already warm terracotta/olive); they
  now stand inside photographic cards (paywall) and over photo
  headers. Garden identity, thirsty-never-dies copy, features,
  gating and prices unchanged.
- **@uidesignmahsa patterns applied** (research doc
  `UIDESIGNMAHSA-RESEARCH.md`, honest limits there): (1) امروز
  first screen answers without scroll — living header + mood +
  watering strip above the fold; (2) one persistent pill primary
  CTA in the thumb zone (cream pill dark / deep-olive pill light)
  above the floating dock; (3) floating glass pill nav = the dock,
  warm sage chrome; (4) photographic hero with title before
  scroll (living header, paywall artwork card); (5) glanceable
  stat cards, one fact + big tabular numeral (امروز tiles, باغ
  stats); (6) grouping by meaning (امروز/برنامه hubs, day
  timeline); (7) soft highlight for the one important item —
  thirsty plant lifted warm card, never punitive colour;
  (8) count badges on the dock: thirsty plants on باغ, today's
  open tasks on برنامه, warm-gold pill with spoken label;
  (9) glass chips with clear active state (segmented pills,
  GardenChip); (10) bigger type + consolidated controls, 3D plant
  as the real face in editors/paywall. Anti-patterns avoided:
  garden identity kept stronger than generic Apple look, hero
  does not eat daily space, density not hidden for calm, no
  glass-for-glass's-sake (blur budget unchanged), commercial
  logic untouched, 200% Persian text and old-phone performance
  rules unchanged.

## 17. Style v6 — Iconly minimal commercial (owner reference, 2026-12-13)

Owner order: redesign from zero exactly in the Iconly sample style —
awesome, minimal, uncluttered, commercial; 3D clay icons +
professional 2D icons; icons cloned in geometry with soft, smooth
animation like the reference video. Research + honest coverage:
`ICONLY-RESEARCH.md` (9 owner files/8 unique, video frame-read,
5 iconly.pro pages, 0 Instagram posts direct — not linked).
License: Iconly asset files are NOT used; geometry/style only,
all glyphs drawn in-house.

- **Mesh hero**: soft mesh-gradient (garden-adapted peach/clay →
  sage/teal, dark = deep warm charcoal + muted mesh), giant real
  number (56/w700 tabular), tiny quiet label, frosted segmented
  pill toggle. White-on-mesh measured 5.24–6.21:1, test-locked.
- **Cards**: white (light) / deep warm charcoal (dark), radius 32,
  borderless, soft shadow, generous padding, one fact per card,
  minimal text. Black pill primary CTA full-width (cream inversion
  in dark). Gradient progress teal→deep on light track.
- **Dock**: floating-over-content preserved; Iconly look —
  icon-only, filled-black active / grey outline inactive, red
  count badges, BIG black circular + quick-add at the end
  (wired to NL quick-add on tasks).
- **Icons**: garden_icons refined to Iconly geometry — stroke
  2.1, rounder/bolder/simpler silhouettes, filled/outline pairs
  (home/calendar/trophy/chat/moon/bell/bed/face direct models).
- **Animated icons**: `AnimatedGardenIcon` — outline↔filled morph
  crossfade + differential squash, stroke-draw (check), spring
  scale/bounce, subtle rotation; 280–420ms, spring
  Cubic(0.34,1.35,0.64,1), interruptible, reduce-motion instant.
  Moments: dock switch, watering, task check, mood, focus
  start/pause, badge pop, theme toggle, onboarding/paywall.
- **3D clay icons**: 24-icon set in `assets/images/clay/`
  (512×512, each <26 KB, total 356 KB; manifest CLAY-ICONS.md)
  for categories/objects in grids/cards; outline icons for UI
  chrome. 3D plants unchanged.
- Every page rebuilt: امروز، برنامه، باغ، سلامت، من، onboarding,
  paywall, lock, challenges, settings (theme control stays in
  Settings). Features/gating/prices/identity unchanged.
  Contrast ≥4.5:1 test-locked, ≥48dp, 200% text, blur budget
  unchanged (no new BackdropFilter in feature lanes).

## 18. Alignment + breathing law (v7, owner 2026-12-14)

Owner: «دکمه افزودن بازم شکلش مشکل داره؛ اندازه همه دکمه‌ها و
المان‌ها هم از نظر سایز و هم از نظر جایگاه تراز و الاین باشه» +
«متن‌ها و المان‌ها خیلی به هم نزدیک نباشن؛ چشم کاربر راحت
المان‌ها رو از هم تشخیص بده» + «UX به اندازه UI مهمه».
Tokens: `GardenV6Tokens` (garden_v6_tokens.dart); geometry
locked by `test/design_system/alignment_law_test.dart`.

| Role | Height | Radius | Side padding | Label |
|---|---|---|---|---|
| Primary CTA (BlackPill / GardenButton primary) | 56 | pill if width ≥ 3×height, else 20 | 20 | 16 w600, lh 1.25 even |
| Secondary / ghost / danger | 48 (56 when paired with a primary in one row) | 20 (pill only if expanded wide) | 20 | 15 w700, lh 1.25 even |
| Chip (filter/preview/project) | 40 visual / 48 touch | 20 | 16 | 14, lh 1.25 even |
| Tag (non-tappable) | 32 | 16 | 12 | 13 w700 |
| Icon button | 48 touch / 40 visual disc | circle | — | icon 24 (20 in rows) |
| Segmented | 48 segment + 4 inset all sides = 56 track | 24 / track 28 | 8–12 | 14, lh 1.25 even |
| Quick-add pair | field 56 = submit 56×96 | 20 both | 20 | matched pair, 12 gap |
| Dock | 64 capsule, tabs 48, icon 26, big + 64 circle | capsule/circle | edges on page inset 20, 12 gap to + | badge 20, clear of glyph |
| PIN keys | 64×64, 12 gaps | circle | — | digit 26 |

Rules:
- **One height per role, everywhere.** Same-row elements share
  identical height and one centre line (dialog actions centre;
  paired secondary/danger takes `height: ctaHeight`).
- **Radius family**: full pill only for wide CTAs, the dock
  capsule and circles. Short buttons/fields/chips radius 20 —
  a short stadium reads as a fat oval/egg (owner shot).
- **Persian optical centering**: control labels lh 1.25 +
  `leadingDistribution: even` + trimmed first-ascent/last-
  descent; icon+label gap 8, optically centred both axes.
- **Icons never stretch** to a tight parent box (GardenIcon
  centres at exact size; v6 pencil rendered 48 instead of 20).
- **Breathing space** (4pt grid): related 8–12, groups 16–20,
  sibling cards 16 apart, sections 32, header→content 16,
  page/card inset 20/24 shared everywhere. Adjacent tappables
  ≥48dp targets with ≥8dp real separation. Surfaces separate
  by soft fill contrast — never hairlines (hard rule stands).
  Squint test: every element distinguishable at a glance.
- **UX**: one clear next action per screen; primary in thumb
  zone; every tap instant feedback (press/haptic/animation);
  destructive = Undo (or confirm for bulk); empty state = one
  honest line + one action; save/submit disabled until valid
  (never a silent dead tap); keyboard submit + field visible;
  honest skeleton/loading; no dead ends.
