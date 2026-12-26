# گزارش فاز ۱ — Personal Life OS (زیرساخت)

**تاریخ:** ۱۴۰۵/۰۸/۲۰ (2026-11-11) — **وضعیت: کد فاز ۱ کامل و تست‌شده است؛ وریفیکیشن تصویری در ۱۴۰۵/۰۸/۲۱ تکمیل و PASS شد (بخش ۱۲، `VERIFICATION.md`). تم فعلی: آبی کبالت #2563EB + سبز جنگلی #15803D، بدون گرادیان.**
**پروژه:** `~/workspace/personal-life-os/app` — پکیج `ir.misan.lifeos`، نام `personal_life_os`، نسخه `0.1.0 — فاز ۱ (زیرساخت)`

---

## ۱. خلاصه

فاز ۱ طبق سند `01-audit-architecture-plan.md` ساخته شد: اسکلت Flutter، توکن‌های طراحی اسپرسو + تم روشن/تیره با ذخیره‌سازی، RTL فارسی + فونت وزیرمتن، شل ناوبری، تنظیمات پایدار، دیتابیس محلی Drift/SQLite با مایگریشن v1، و پروفایل محلی بدون هیچ تماس شبکه‌ای.

**آنچه قطعی و اندازه‌گیری‌شده است:**
- `flutter analyze`: **No issues found!** (۵۱٫۱ ثانیه؛ بعد از آخرین ویرایش دوباره تایید شد، ۵۵٫۵ ثانیه)
- `flutter test`: **۲۳ از ۲۳ تست گذشت — «All tests passed!»** (حدود ۲۳ ثانیه)
- `flutter build web --release`: **موفق، ۱۱۰٫۲ ثانیه، خروجی ۳۱ مگابایت** (`app/build/web`)
- `dart run build_runner build`: ۱۳۶ ثانیه، ۳۵ خروجی، فایل تولیدشده `app_database.g.dart` (۹۱ کیلوبایت، ۳۰۰۰ خط)
- سرو محلی وب: `index.html` با curl کد **۲۰۰** (۱۲۱۳ بایت)، `main.dart.js` کد **۲۰۰**

**به‌روزرسانی ۱۴۰۵/۰۸/۲۱ — وریفیکیشن تکمیل شد (بخش ۱۲، `VERIFICATION.md`):** رندر واقعی با اسکرین‌شات تایید شد — خانه دسکتاپ و موبایل، نمایه، تنظیمات و تم تیره همه PASS. علت صفحه سفید فقط CDN نبود: باگ واقعی `driftDatabase()` بدون پارامتر `web` بود که با `DriftWebOptions` + `sqlite3.wasm` + `drift_worker.js` رفع شد.

---

## ۲. چه ساخته شد — فایل‌ها

`lib/` — **۱۱۷۴ خط دارت دست‌نویس** (بدون فایل تولیدشده)؛ `test/` — **۲۸۴ خط**:

| فایل | کار |
|---|---|
| `lib/main.dart` | بوت‌استرپ محلی: SharedPreferences + AppDatabase را پیش از اولین فریم باز می‌کند؛ `MaterialApp` با locale ‏`fa-IR`‏، تم از تنظیمات |
| `lib/app_shell.dart` | شل ناوبری: موبایل BottomNavigationBar، دسکتاپ (≥۸۰۰px) NavigationRail؛ ۳ مقصد: خانه / نمایه / تنظیمات |
| `lib/core/theme/app_tokens.dart` | توکن‌ها: اسپرسو `#3E2723`، deep ‏`#2B1B17`‏، ivory ‏`#FAF7F2`‏، soft ‏`#F3ECE6`‏، ink ‏`#1C1C1C`‏، border ‏`#E0E0E2`‏؛ شعاع ۳/۴/۵ |
| `lib/core/theme/app_theme.dart` | تم روشن + تیره (فونت وزیرمتن)، کارت با بوردر نازک، بدون سایه |
| `lib/core/l10n/fa_strings.dart` | همه رشته‌های UI فارسی (کلاس `Fa`)؛ فاز ۱ فقط فارسی |
| `lib/core/time/jalali.dart` | تبدیل جلالی با `shamsi_date`: فرمت «۲۰ آبان ۱۴۰۵»، نام روز هفته، ارقام فارسی، سلام بر اساس ساعت |
| `lib/core/settings/app_settings.dart` | `AppThemeMode` ‏(system/light/dark)‏، `SettingsRepository` ‏(SharedPreferences)‏، `SettingsController` ‏(Riverpod)‏ |
| `lib/data/database/app_database.dart` | اسکیمای Drift ‏v1‏: جداول `profiles`، `settings`، `tasks`، `habits`، `goals` (سه تای آخر خالی، آماده فاز ۲)؛ `ensureReady()`، `getLocalProfile()`، `upsertProfile()`، `counts()`، `deleteAllLocalData()` |
| `lib/data/database/app_database.g.dart` | تولیدشده با build_runner (۹۱ کیلوبایت) |
| `lib/features/home/home_page.dart` | سلام، تاریخ امروز جلالی + میلادی، شمارنده‌های واقعی از دیتابیس (تا فاز ۲ صفر، با متن صادقانه «هنوز چیزی ثبت نشده است»)، کارت صادقانه «در فاز ۲ چه می‌آید؟»، شاخه خطا به‌جای هنگ کردن |
| `lib/features/profile/profile_page.dart` | ویرایش نام + ساعت بیداری/خواب با `showTimePicker`، اعتبارسنجی، ذخیره در Drift، SnackBar «ذخیره شد.» |
| `lib/features/profile/profile_repository.dart` | `LocalProfile`، `validateProfile()` (نام خالی / بیداری=خواب نامعتبر، پیام فارسی) |
| `lib/features/settings/settings_page.dart` | تم (SegmentedButton، پایدار)، اعلان (ذخیره می‌شود؛ زیرنویس صادقانه: زمان‌بندی واقعی در فاز ۲)، زبان ثابت فارسی، درباره (نسخه + «محلی، روی همین دستگاه؛ بدون همگام‌سازی ابری»)، «حذف داده‌های محلی» با دیالوگ تایید (واقعاً پاک می‌کند) |
| `assets/fonts/` | وزیرمتن v33.003 واقعی: Regular 400، Medium 500، Bold 700 (TTF، بررسی‌شده) |
| `app/.github/workflows/build.yml` | CI: ‏`analyze-test`‏، ‏`build-android`‏ (APK)، ‏`build-windows`‏ (EXE)، ‏`build-web`‏ (با `--no-web-resources-cdn`) |

**تایید عدم شبکه:** `grep -rn -i -E "http|dio|socket|url_launcher|connectivity|firebase|supabase" lib/ pubspec.yaml` → ‏`NONE_FOUND`‏.

**نکته staging:** فایل‌های `staging/` پیش‌نویس اولیه‌اند و برای ۵ اصلاح بعد از کپی (حذف import اضافه، `CardThemeData`، import مفقود drift، `hide isNull, isNotNull` در تست، شاخه خطای home) به‌روز نشده‌اند. **مرجع نهایی `app/` است.**

---

## ۳. نصب Flutter و `flutter doctor`

- دانلود `flutter_linux_3.35.7-stable.tar.xz` ‏(۱٫۳۷ گیگابایت)‏، SHA-256 با رکورد رسمی مطابقت دقیق داشت: `146df531f9ac6a11a918013c1a70faafc053d4811c8cb69a413fd70748d51c3d`
- مسیر: `tools/flutter` — Flutter **3.35.7**، Framework ‏`adc9010625`‏ (2025-10-21)، Engine ‏`035316565a`‏، Dart **3.9.2**، DevTools 2.48.0
- قلق استخراج: `tar xf` ساده با خطای مالکیت (uid 1000) شکست خورد؛ با `tar --no-same-owner -xf` حل شد.

خروجی واقعی `flutter doctor` (کامل در `tools/flutter-doctor.txt`):

```
[✓] Flutter (Channel stable, 3.35.7, on Ubuntu 24.04.5 LTS) — Dart 3.9.2
[✗] Android toolchain — Unable to locate Android SDK (مورد انتظار؛ در این VM نیست)
[✗] Chrome — Cannot find Chrome executable at google-chrome (کروم Playwright جداگانه موجود است، بخش ۶)
[✗] Linux toolchain — clang++/ninja/GTK 3.0 missing (برای این فاز لازم نیست)
[!] Android Studio (not installed)
[✓] Proxy Configuration — HTTP_PROXY is set
[✓] Connected device (1 available) — Linux (desktop)
[✓] Network resources — All expected network resources are available.
! Doctor found issues in 4 categories.
```

هشدار «running flutter as root» بی‌ضرر است.

---

## ۴. وابستگی‌ها — داستان پین کردن drift (مهم برای آینده)

Flutter 3.35.7 دارت **3.9.2** می‌دهد، اما drift جدید دارت ≥3.10 می‌خواهد. چهار دور `flutter pub get` ناموفق، هر بار با پرس‌وجو از API واقعی pub.dev حل شد. ست نهایی (پین دقیق در `pubspec.yaml`):

- **drift 2.31.0، drift_dev 2.31.0، drift_flutter 0.2.8، build_runner 2.15.1** (دقیق)
- flutter_riverpod ‏^2.6.1‏، shared_preferences ‏^2.5.3‏، shamsi_date 1.1.1، flutter_lints ‏^5.0.0‏
- نتیجه: `Changed 74 dependencies!`

**مسیر ارتقا:** با Flutter جدیدتر (دارت ≥3.10) می‌شود drift را به 2.35 رساند. فعلاً 2.31.0 کار می‌کند و تست‌ها می‌گذرند.

---

## ۵. تست‌ها — همه گذشتند (اعداد دقیق)

| آزمون | نتیجه |
|---|---|
| `flutter analyze` | **No issues found!** (۵۱٫۱ ثانیه؛ تایید مجدد ۵۵٫۵ ثانیه) |
| `flutter test` | **۲۳/۲۳ — All tests passed!** (~۲۳ ثانیه) |
| `dart run build_runner build` | ۱۳۶ ثانیه، ۳۵ خروجی نوشته شد |

تفکیک ۲۳ تست:
- `jalali_test` — **۹ تست:** نوروز ۱۴۰۵ = 2026-03-21؛ کبیسه ۱۴۰۳ (اسفند ۳۰ روزه، 1403-12-30 = 2025-03-20)؛ ۱۴۰۴ کبیسه نیست (اسفند ۲۹ روزه)؛ رفت‌وبرگشت میلادی↔جلالی شامل 2024-02-29؛ 2026-11-11 = چهارشنبه؛ نوروز ۱۴۰۵ = شنبه؛ ارقام فارسی؛ فرمت میلادی؛ سلام بر اساس ساعت
- `settings_test` — **۵ تست:** پیش‌فرض‌ها، ذخیره/بارگذاری مجدد، تم ناشناخته → system، رفت‌وبرگشت، clearAll
- `profile_validation_test` — **۴ تست:** نام خالی نامعتبر، بیداری=خواب نامعتبر
- `database_test` — **۴ تست:** مایگریشن v1 هر ۵ جدول را می‌سازد؛ upsert/read-back پروفایل (بدون تکرار در upsert دوم)؛ جداول فاز ۲ خالی شروع می‌شوند؛ deleteAllLocalData
- `app_smoke_test` — **۱ تست:** اپ بوت می‌شود و «سیستم زندگی شخصی»، «خانه»، «تنظیمات» را نشان می‌دهد

**دو شکستِ دور اول که ریشه‌یابی و حل شدند (ثبت برای شفافیت):**
1. چهار تست دیتابیس با «Failed to load dynamic library 'libsqlite3.so'» شکست خوردند — پکیج sqlite3 فایل بدون نسخه می‌خواهد و سیستم فقط `libsqlite3.so.0` داشت. **رفع:** symlink ‏`/usr/lib/x86_64-linux-gnu/libsqlite3.so -> libsqlite3.so.0`‏ + ‏`ldconfig`‏ (تایید با ctypes: `LOADS_OK`). **این رفع بیرون از workspace است و با تعویض VM پاک می‌شود** — باید در گزارش نگهداری شود.
2. تست smoke روی `pumpAndSettle` تایم‌اوت خورد چون خطای باز شدن دیتابیس باعث می‌شد FutureBuilder برای همیشه بچرخد. **رفع:** شاخه خطا در home_page (پیام به‌جای چرخش بی‌نهایت).

لاگ‌ها در `tools/`: ‏`flutter-analyze.txt`‏، ‏`flutter-analyze2.txt`‏، ‏`flutter-test.txt`‏ (دور اول)، ‏`flutter-test2.txt`‏ (دور موفق)، ‏`flutter-build-web.txt`‏.

---

## ۶. بیلد وب + وریفیکیشن — چه شد و چه نشد

**بیلد (موفق):** `flutter build web --release` — ‏`BUILD_EXIT:0`‏، **۱۱۰٫۲ ثانیه**، خروجی **۳۱ مگابایت** (`build/web`: ‏`index.html`‏، ‏`main.dart.js`‏، ‏`flutter.js`‏، ‏`canvaskit/`‏، ‏`manifest.json`‏). رندر JS (dart2js). یک هشدار خوش‌خیم: «Expected to find fonts for (MaterialIcons, packages/cupertino_icons/CupertinoIcons), but found (MaterialIcons)» — پکیج cupertino_icons از pubspec حذف شده و اپ فقط آیکون Material دارد؛ دنبالش نروید. پیام «Wasm dry run succeeded» یعنی ساخت با `--wasm` هم ممکن است.

**سرو محلی (موفق):** `tools/serve-web.py` روی `127.0.0.1:8765` با هدرهای COOP/COEP؛ curl: ‏`index.html`‏ **۲۰۰** (۱۲۱۳ بایت)، ‏`main.dart.js`‏ **۲۰۰**؛ ‏`main.dart.wasm`‏ **۴۰۴** (مورد انتظار — بیلد JS است، فایل wasm ندارد).

**اسکرین‌شات (ناموفق — علت پیدا شد):** کروم headless (Playwright ‏`chromium-1248`‏) دو اسکرین‌شات گرفت: موبایل ۳۹۰×۸۴۴ (۲٫۷ کیلوبایت) و دسکتاپ ۱۲۸۰×۸۰۰ (۴٫۷ کیلوبایت) — **هر دو سفید خالی**. کنسول مرورگر علت را نشان داد:

```
Flutter Web engine failed to complete HTTP request to fetch
  "https://fonts.gstatic.com/s/roboto/v32/KFOmCnqEu92Fr1Me4GZLCzYlKw.woff2"
Uncaught (in promise) Error: TypeError: Failed to fetch dynamically imported module:
  https://www.gstatic.com/flutter-canvaskit/035316565a.../chromium/canvaskit.js
```

بیلد وب به‌صورت پیش‌فرض CanvasKit را از CDN گوگل می‌خواند. curl از طریق پروکسی به gstatic می‌رسد (HTTP 200 در ~۰٫۹ ثانیه)، اما **کروم متغیرهای پروکسی محیط را نمی‌شناسد** و مستقیم وصل می‌شود → fetch شکست → صفحه سفید. این فقط مشکل این VM نیست: برای کاربر در ایران هم وابستگی به gstatic ریسک است.

**راه‌حل درست (اعمال‌شده در CI):** ساخت با `--no-web-resources-cdn` که CanvasKit را کاملاً محلی باندل می‌کند (فایل‌های `build/web/canvaskit/` از قبل در خروجی هستند؛ فقط `flutter_bootstrap.js` به‌صورت پیش‌فرض به CDN اشاره می‌کند). دستور:

```
flutter build web --release --no-web-resources-cdn
```

**وضعیت نهایی وریفیکیشن:** بیلد دوباره با این فلگ به‌خاطر بلوک بخش ۷ انجام **نشد**؛ اسکرین‌شات با پروکسی هم به‌خاطر همان بلوک (کروم نمی‌تواند پروفایل/اسکرین‌شات بنویسد) انجام نشد. **تا وقتی این دو قدم انجام نشود، رندر وب را تاییدشده نمی‌دانم.**

---

## ۷. بلوک محیطی — قفل نوشتن فایل از طریق شل (EPERM)

از حدود **۲۰:۳۰ UTC روز 2026-11-11**، همه نوشتن‌های داده از طریق شل در کل VM با خطای **«Operation not permitted»** شکست می‌خورند: فایل ساخته می‌شود ولی ۰ بایت می‌ماند. بررسی‌شده:

- `/tmp`، ‏`~/workspace`‏، پوشه پروژه، پوشه کش Flutter — همه EPERM (فایل خالی ساخته می‌شود، نوشتن محتوا نه)
- دیسک پر نیست: ۱۴۱ گیگابایت خالی (۶٪)، ‏`/tmp`‏ ‏۴٪‏، ‏`/run`‏ ‏۱٪‏؛ `df -i` مشکلی نشان نمی‌دهد
- حذف فایل (`rm`) کار می‌کند — فقط نوشتن داده قفل است
- ابزار نوشتن فایل Muse (مسیر متفاوت) **سالم است** — همین گزارش با آن نوشته شد
- این همان «file-write EPERM» شناخته‌شده محیط است (در بررسی دقت کیت هم ۱۰ مورد env-blocked ثبت شده بود)

**اثر مستقیم:** خود `flutter` هم بالا نمی‌آید — `bin/internal/update_engine_version.sh` خط ۷۴ موقع نوشتن `bin/cache/engine.stamp` با EPERM می‌میرد (exit 1، بدون خروجی). دو تلاش بیلد دوباره (۲۰:۳۰ و ۲۰:۳۱) همین‌طور شکست خوردند؛ یک تلاش مجدد بعد از ۴ دقیقه صبر هم ناموفق بود. **بنابراین بیلد `--no-web-resources-cdn` و اسکرین‌شات وریفیکیشن به اولین جلسه‌ای موکول می‌شود که نوشتن شل برگردد.** اگر بعد از تعویض VM یا رفع بلوک برگشت، دستور دقیق:

```
export PATH="$HOME/workspace/personal-life-os/tools/flutter/bin:$PATH"
cd ~/workspace/personal-life-os/app
flutter build web --release --no-web-resources-cdn
# سپس serve-web.py و اسکرین‌شات ۳۹۰×۸۴۴ و ۱۲۸۰×۸۰۰
```

---

## ۸. چه ساخته نشد (فاز ۲ به بعد — عمداً)

- داشبورد، وظایف، تقویم، عادت‌ها، مربی (همه فاز ۲+؛ جداولشان خالی در دیتابیس آماده است)
- اعلان واقعی / زمان‌بندی (تاگل فقط ذخیره می‌شود؛ در فاز ۲)
- **EXE ویندوز و APK اندروید — اینجا ساخته نشدند** (بدون Android SDK و Windows؛ فقط CI آن‌ها را می‌سازد — بخش ۹)
- همگام‌سازی ابری / سرور (پیش‌فرض: محلی‌فقط)
- ماژول مالی (پیش‌فرض: ندارد)

## ۹. محدودیت‌های شناخته‌شده

1. **رندر وب با چشم تایید شد** (بخش ۱۲، `VERIFICATION.md` — ۱۴۰۵/۰۸/۲۱).
2. **بدون EXE/APK در این VM**؛ بدون تست اندروید/ویندوز در اینجا.
3. **Symlink ‏`libsqlite3.so`‏ موقت است** (بخش ۵) — با تعویض VM باید دوباره ساخته شود؛ در CI لینوکسی هم ممکن است لازم شود.
4. **drift پین‌شده به 2.31.0** چون دارت 3.9.2 است (بخش ۴) — با Flutter جدیدتر قابل ارتقاست.
5. هشدار خوش‌خیم CupertinoIcons در بیلد وب (بخش ۶).
6. موتور وب در استارتاپ فونت Roboto را از `fonts.gstatic.com` می‌خواهد؛ اگر نرسد، رندر با وزیرمتن ادامه می‌یابد (غیرکشنده — در کنسول دیده شد) ولی متن لاتین ممکن است فونت جایگزین بگیرد؛ با بیلد `--no-web-resources-cdn` و اسکرین‌شات باید بررسی شود.
7. اعلان‌ها / Doze در headless تست نشده‌اند.
8. وب‌سرور پیش‌نمایش (`serve-web.py`، پورت 8765) از قبل از بلوک در حال اجراست و هنوز سرو می‌کند؛ بعد از اتمام کار باید متوقف شود.

---

## ۱۰. ساخت EXE و APK — دستورات دقیق
### راه A — با GitHub Actions (توصیه‌شده؛ بدون نیاز به نصب چیزی)

1. پوشه `app/` را در یک ریپوی گیت‌هاب بگذارید (فایل `.github/workflows/build.yml` داخل آن است).
2. Push کنید → تب **Actions** → ورک‌فلو اجرا می‌شود:
   - ‏`analyze-test`‏: ‏`flutter pub get`‏ + ‏`flutter analyze`‏ + ‏`flutter test`‏ (اوبونتو، Flutter ‏3.35.7‏)
   - ‏`build-android`‏: اوبونتو + Java 17 → ‏`flutter build apk --release`‏ → آرتیفکت **android-apk**
   - ‏`build-windows`‏: ‏`windows-latest`‏ → ‏`flutter build windows --release`‏ → آرتیفکت **windows-exe**
   - ‏`build-web`‏: ‏`flutter build web --release --no-web-resources-cdn`‏ → آرتیفکت **web-preview**
3. آرتیفکت‌ها را از صفحه همان run دانلود کنید. **این آرتیفکت‌ها هنوز وجود ندارند — فقط CI آن‌ها را می‌سازد.**

### راه B — روی کامپیوتر ویندوزی خودتان

```
# ۱) Flutter 3.35.7 را از flutter.dev نصب کنید و به PATH اضافه کنید
# ۲) Android Studio را نصب کنید (برای APK؛ برای EXE لازم نیست)
flutter doctor
cd app
flutter pub get
flutter analyze
flutter test
flutter build windows --release     # خروجی: build\windows\x64\runner\Release\personal_life_os.exe
flutter build apk --release         # خروجی: build\app\outputs\flutter-apk\app-release.apk
```

### راه C — پیش‌نمایش وب روی همین VM (بعد از رفع بلوک EPERM)

```
export PATH="$HOME/workspace/personal-life-os/tools/flutter/bin:$PATH"
cd ~/workspace/personal-life-os/app
flutter build web --release --no-web-resources-cdn
python3 ../tools/serve-web.py   # http://127.0.0.1:8765/
```

---

## ۱۱. قدم بعدی پیشنهادی

1. **تکمیل شد ۱۴۰۵/۰۸/۲۱:** وریفیکیشن تصویری PASS شد (بخش ۱۲) — رندر وب تایید شد.
2. **بعد:** اجرای CI برای اولین APK/EXE واقعی.
3. **بعد:** شروع فاز ۲ — نیازمند تصمیم‌های ۷گانه کاربر یا ادامه پیش‌فرض‌ها (فارسی‌فقط، محلی‌فقط، بدون مالی، وظایف/تقویم اول).

---

## ۱۲. وریفیکیشن تصویری — تکمیل شد ۱۴۰۵/۰۸/۲۱ (پس از این گزارش)

**نتیجه: PASS — اپ رندر می‌شود.** جزئیات کامل در `VERIFICATION.md`؛ خلاصه:
- بلوک EPERM رفع شد؛ `flutter analyze` تمیز و `flutter test` **۲۳/۲۳** (پس از ساخت دوباره سیم‌لینک موقت `libsqlite3.so` که با تعویض VM پاک شده بود).
- علت ریشه‌ای صفحه سفید فقط CDN نبود: باگ واقعی در `AppDatabase()` بود — `driftDatabase()` بدون پارامتر `web` روی وب throw می‌کرد و اپ قبل از اولین فریم می‌مرد. رفع شد با `DriftWebOptions` + `web/sqlite3.wasm` + `web/drift_worker.js` (کامپایل‌شده با `dart compile js`). بیلد وب `--no-web-resources-cdn`: exit 0، ۶۳ ثانیه، ۳۳ مگابایت.
- اسکرین‌شات‌های واقعی (CDP، با چشم دیده شد): خانه دسکتاپ ۱۲۸۰×۸۰۰، خانه موبایل ۳۹۰×۸۴۴، نمایه، تنظیمات، و تم تیره — همه PASS؛ ناوبری با تپ واقعی کار کرد؛ بدون exception؛ تم آبی کبالت #2563EB + سبز جنگلی #15803D یکدست و **بدون گرادیان** تأیید شد.
- موارد کوچک باقی‌مانده: «November ۱۱ ۲۰۲۶» ارقام قاطی دارد؛ Roboto در این VM لود نمی‌شود (غیرکشنده)؛ سیم‌لینک `libsqlite3.so` همچنان موقت است.
- هنوز وریفای نشده: EXE/APK (فقط CI)، اعلان واقعی روی گوشی، رندر در مرورگر واقعی کاربر.


