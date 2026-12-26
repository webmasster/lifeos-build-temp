# قانون Toggle در برابر Checkbox — Personal Life OS

**تاریخ:** ۲۰۲۶-۱۱-۱۶ · **منبع محرک:** ویدیوی Uxy با عنوان «Toggle or checkbox?» (۳۴ ثانیه، `workspace/user/media_library/video/4a/4a9ed29b6ead7efa339dbc797e4f40cd9536c8d54f71213fd1940397714b333c.mp4`)
**دامنه:** فقط اپ Personal Life OS (فلاتر) — **پژوهش + ممیزی، بدون تغییر کد.** دور اصلاح (با تست + تأیید بصری CDP) جداگانه اجرا می‌شود، وقتی پنجرهٔ shell-write باز شود.
**وضعیت پنجره هنگام این دور:** بسته بود — استخراج فریم ویدیو با EPERM خورد، پس نقل‌قول‌های ویدیو از ترنسکریپت ارائه‌شده در پیام کاربر است، نه بازبینی مستقیم فریم‌ها (به §۸ مراجعه شود).

## ۰. وضعیت دور اصلاح — ۲۰۲۶-۱۱-۱۶ ~۲۱:۱۱ (انجام شد)

- **P1 انجام شد:** دو سوییچ تنظیمات فوکوس (`focus_page.dart`، شروع خودکار استراحت/فوکوس) سوئیچ ماندند و در `onChanged` مستقیماً ذخیره می‌شوند (`_saveCurrent()` — کل شیت ذخیره می‌شود تا دو سوییچ در فلیپ سریع ناسازگار نشوند)؛ دکمهٔ «ذخیره» برای مقادیر stepper باقی است. تست جدید `test/focus_settings_toggle_test.dart` (۳ تست: ذخیرهٔ فوری هر دو سوییچ بدون زدن Save + ماندگاری بعد از ترک و بازگشت به صفحه).
- **P2 تصمیم نهایی (۲۰۲۶-۱۱-۱۶): ۵ چک‌باکس تکمیل تسک/مرحله دست نخورده می‌مانند.** مهارت `toggle_checkbox_law` این را قطعی می‌کند: «چک‌مارک تکمیل آیتم در لیست، اصطلاح جهانی اپ‌های تسک است» — استثنای §۶ قانون نهایی سیستم است، نه یک پیشنهاد موقت. فایل‌های مربوط (خانه، وظایف، تقویم، جزئیات هدف، جزئیات مسیر یادگیری) در دور اصلاح تغییر نکردند و نخواهند کرد.

---

## ۱. قانون حاکم — در یک قاب

> **سوئیچ (Toggle) = تنظیمی که بلافاصله اثر می‌کند؛ بدون دکمهٔ ذخیره.**
> **چک‌باکس (Checkbox) = یک «بله» که منتظر یک دکمه می‌ماند، یا انتخاب چند گزینه از یک لیست.**
>
> تست یک‌ثانیه‌ای: «اگر کاربر این را عوض کند و بدون زدن هیچ دکمه‌ای از صفحه برود، تغییر باید اعمال شده باشد؟» — اگر بله → سوئیچ. اگر نه → چک‌باکس.
>
> **اقدام مخرب هرگز سوئیچ نیست** — دکمه + تأیید.
> **انتخاب «دقیقاً یکی» از چند گزینه = رادیو، نه چک‌باکس.**

### کوییز پایانی ویدیو — «Remember me» در صفحهٔ ورود

**جواب: چک‌باکس.** چون تیک «مرا به خاطر بسپار» به‌تنهایی هیچ کاری نمی‌کند؛ فقط وقتی دکمهٔ **Sign in** زده شود اعمال می‌شود. GOV.UK و NN/g هم «Remember me» را مثال کلاسیک single checkbox می‌دانند. (در اپ ما صفحهٔ ورود وجود ندارد — اپ کاملاً لوکال است — پس این مورد در ممیزی مصداق نداشت.)

---

## ۲. قانون ویدیو، دقیق (از ترنسکریپت)

- **سوئیچ = تغییر تنظیم، همین حالا.** مثال‌های ویدیو: Dark mode و Notifications در Settings — با فلیپ سوئیچ، اثر فوری است و دکمهٔ Save وجود ندارد.
- **چک‌باکس = یک «بله» که منتظر دکمه است.** مثال ویدیو: «I agree to the Terms» در ثبت‌نام (مثال‌های Zipp / Wally / Nova Bank) — با تیک‌زدن هیچ اتفاقی نمی‌افتد؛ فقط وقتی Sign up زده شود حساب می‌شود.
- **چک‌باکس = انتخاب چند گزینه از لیست** (صفر تا همه).
- **اقدام مخرب هرگز سوئیچ نیست.**

---

## ۳. جدول مقایسهٔ استانداردها

| منبع | قانون Switch | قانون Checkbox | نقل‌قول کلیدی | لینک |
|---|---|---|---|---|
| **Nielsen Norman Group** — «Toggle-Switch Guidelines» (۲۰۱۸، به‌روز ۲۰۲۵-۰۱-۳۱) | فقط وقتی تغییر **فوری** اعمال می‌شود؛ بدون Save/Submit. هرگز در فرم طولانی با دکمهٔ Submit استفاده نشود. | انتخابی که **بعد از Submit** اعمال می‌شود؛ جایگزین توصیه‌شده وقتی نتیجهٔ فوری ممکن نیست. | «Toggle switches should take immediate effect and should not require the user to click Save or Submit to apply the new state.» | https://www.nngroup.com/articles/toggle-switch-guidelines/ |
| **Material 3 (Google)** — Switch / Checkbox | بهترین راه برای تنظیم settingها؛ گزینه‌ای که مستقل قابل کنترل است. (در M2 صریح‌تر: «Immediately activate or deactivate something») | انتخاب یک یا چند آیتم از یک مجموعه. (M2: «Select one or multiple items from a list») | «Switches are the best way to let people adjust settings» / «Switches toggle the state of a single setting on or off. They are the preferred way to adjust settings on mobile.» | https://m3.material.io/components/switch/overview و https://m3.material.io/components/checkbox/overview |
| **Apple HIG** — Toggles (iOS / macOS) | در iOS استایل switch **فقط داخل list row**؛ بیرون از لیست از دکمه‌ای که مثل toggle رفتار می‌کند استفاده شود. در macOS سوئیچ برای settingهایی که می‌خواهید **تأکید** شوند. | در macOS چک‌باکس برای **سلسله‌مراتب settingها**؛ و «به‌طور کلی چک‌باکس را با سوئیچ جایگزین نکنید». | «In general, don't replace a checkbox with a switch.» / «Use a checkbox instead of a switch if you need to present a hierarchy of settings.» | https://developer.apple.com/design/human-interface-guidelines/toggles |
| **Carbon (IBM)** — Forms pattern | انتخاب یکی از دو گزینهٔ باینری؛ تغییر setting کاربر، On/Off، Show/hide. «در فرم‌هایی که فوراً به‌روز می‌شوند و submit لازم ندارند بسیار رایج است.» | انتخاب/عدم‌انتخاب یک یا چند گزینه: «Agree to terms and conditions, add optional items, select all that apply». | «A standalone toggle or a checkbox can be used for a single option that a user can turn on or off.» | https://www.carbondesignsystem.com/building-blocks/core/patterns/forms |
| **Fluent 2 (Microsoft)** — ToggleSwitch vs Checkbox | وقتی تغییر **بلافاصله** بعد از flip اعمال می‌شود و استعارهٔ کلید فیزیکی معنا دارد. | وقتی کاربر باید قدم اضافه بردارد (Submit/Next)؛ برای آیتم‌های اختیاری؛ برای انتخاب چند آیتم مرتبط. | «Use toggle switch controls to present users with two mutually exclusive options (such as on/off), where choosing an option provides immediate results.» / «Use a checkbox when the user has to perform extra steps for changes to be effective.» | https://learn.microsoft.com/en-us/windows/apps/design/controls/toggles |
| **Ant Design** — Switch vs Checkbox | «Switch will trigger a state change directly when you toggle it». | «Checkbox is generally used for state marking, which should work in conjunction with submit operation.» | همان دو جملهٔ ستون قبل. | https://3x.ant.design/components/switch/ |
| **Radix UI** — Switch / Checkbox | فقط تعریف API؛ **هیچ راهنمای «کی استفاده کنیم» ندارد** (کتابخانهٔ unstyled است). | همان. | «A control that allows the user to toggle between checked and not checked.» | https://www.radix-ui.com/primitives/docs/components/switch |
| **shadcn/ui** — Switch / Checkbox | داک رسمی فقط همان جملهٔ Radix را تکرار می‌کند؛ راهنمای «کی» ندارد. اما کیت Symfony UX بر پایهٔ shadcn صریح می‌گوید: | همان منبع: «Use Checkbox when the value is only committed on submit.» | «A switch applies its change immediately. Use Checkbox when the value is only committed on submit.» | https://ui.shadcn.com/docs/components/switch و https://ux.symfony.com/toolkit/kits/shadcn/components/switch |
| **Adobe Spectrum** — Switch / Checkbox | «turn an individual option on or off»؛ برای **activation** (روشن/خاموش) نه selection. | برای **selection** (مثلاً انتخاب چند ردیف جدول). | «Switches are best used for communicating activation (e.g. on/off states), while checkboxes are best used for communicating selection (e.g. multiple table rows).» | https://reactspectrum.blob.core.windows.net/reactspectrum/e02113a675bd142e9d37cb737f571e978a7d73c0/verdaccio/docs/react-spectrum/Switch.html و https://opensource.adobe.com/spectrum-web-components/components/switch/ |
| **Atlassian Design System** — Toggle | «let people turn something on or off instantly»؛ «Toggles should never require people to press a button to apply the settings.» | «For options that require a button press to apply the setting, use a checkbox.» | «The toggle component doesn't work within the form component by default. This is because the toggle is supposed to make change happen instantly, not after pressing a submit button.» | https://atlassian.design/components/toggle/usage |
| **GOV.UK Design System** — Checkboxes (سوئیچ ندارد) | — (GOV.UK اصلاً کامپوننت toggle ندارد) | انتخاب چند گزینه از لیست، یا «toggle a single option on or off»؛ اگر فقط یک گزینه قابل انتخاب است از Radios استفاده شود؛ گزینه‌ها را از قبل تیک نزنید. | «Use the checkboxes component when you need to help users: select multiple options from a list; toggle a single option on or off.» | https://design-system.service.gov.uk/components/checkboxes/ |
| **Shopify Polaris** — Setting toggle | «Use to give merchants control over a feature or option that can be turned on or off»؛ فقط وقتی setting مستقل و دو گزینهٔ On/Off دارد؛ اگر وابسته است یا progressive disclosure دارد، Checkbox یا Radio. | برای settingهای کم‌اولویت‌تر. | «The setting toggle component should only be used when: The setting is stand alone; There are two binary options that are 'On'/'Off'.» | https://a71e.s5y-polaris-site-prod-ki-483d.prod.shopifyapps.com/components/deprecated/setting-toggle |

### نتیجهٔ مقایسه

**قانون ویدیو کاملاً درست است و با همهٔ مرجع‌ها می‌خواند.** NN/g، Fluent، Ant Design و Atlassian همگی همان تست را می‌دهند («فوری است؟ سوئیچ؛ وگرنه چک‌باکس»)؛ Material 3، Carbon، Spectrum و Polaris هم همین خط را می‌کشند. هیچ مرجعی خلاف این قانون نگفت.

### نکاتی که ویدیو جا انداخت (از پژوهش)

1. **رادیو در برابر چک‌باکس:** برای انتخاب «دقیقاً یکی» از چند گزینه باید رادیو باشد، نه چک‌باکس؛ چک‌باکس یعنی صفر تا همه. NN/g صریح می‌گوید استفاده از چک‌باکس جای رادیو «آماتور» است.
2. **سوئیچِ نیازمند تأیید، تناقض است:** اگر فلیپ سوئیچ پیامد غافلگیرکننده دارد، به‌جای دیالوگ تأیید باید Snackbar با Undo نشان داد (M3)؛ سوئیچ با دیالوگ تأیید، وعدهٔ خودش را می‌شکند. و برای اقدام مخرب، اصلاً سوئیچ نه — دکمه + تأیید (@aydadex همین را با مثال Delete Account می‌گوید).
3. **تفاوت پلتفرمی اپل:** اپل در iOS سوئیچ را فقط داخل list row می‌خواهد و در macOS برای settingهای سلسله‌مراتبی چک‌باکس را اجباری می‌کند («don't replace a checkbox with a switch») — و GOV.UK اصلاً سوئیچ ندارد؛ یعنی قانون «فوری = سوئیچ» جهانی است، اما شکل پیاده‌سازی‌اش پلتفرم‌به‌پلتفرم فرق می‌کند.
4. **نکتهٔ کامنت‌های ویدیوی uxy:** iOS کامپوننت checkbox بومی ندارد — یعنی در عمل تیم‌های iOS گاهی از روی اجبار toggle می‌زنند؛ تنش واقعی بین best practice و محدودیت فریم‌ورک. (در فلاتر این محدودیت نیست — `Checkbox` و `CheckboxListTile` بومی‌اند.)
5. **آزمایش first-click از Sparkbox** (به نقل از ivyforms، ۲۱۴ شرکت‌کنندهٔ ۱۸ تا ۷۴ سال، روی setting نوتیفیکیشن باینری): چک‌باکس سریع‌ترین بود (میانه ۶٫۶ ثانیه در برابر ۷٫۵ ثانیهٔ سوئیچ و ۸٫۹ ثانیهٔ رادیو)، اما کمترین نرخ موفقیت را داشت (۹۱٫۵٪ در برابر ۹۴٫۴٪ سوئیچ و ۹۳٫۰٪ رادیو) — یعنی سرعتِ لمسِ اول، برابری با فهمِ درست نیست؛ سوئیچ فهمیده‌تر است. (منبع دست‌دوم — به §۸ مراجعه شود.)

### اینستاگرام — پست‌های هم‌موضوع

- **ویدیوی خود uxy.app** — پست‌شده ۲۰۲۶-۱۱-۰۳، اکانت @uxy.app: «Toggle = switches a setting right away; Checkbox = a yes that waits for a button» + مثال‌های Zipp/Wally/Nova Bank برای «I agree to the Terms» و سؤال «Remember me». https://www.instagram.com/reel/DfTHHGyIEM6/ و https://www.instagram.com/reel/DfTHXNfoJKC/
- **@aydadex** (آیدا دهقان، ۳۹K فالوور) — ویدیوی ۲۰۲۶-۱۰-۲۴ با همان قانون + نکتهٔ «اگر اقدام نیاز به تأیید دارد، toggle نزن؛ مثال Delete Account»: https://www.instagram.com/reel/De4RE9Ht4CL/
- **@mockittofficial** — کاروسل «UI DESIGN RULES: Toggle or checkbox?» با ۵ کیس + نکتهٔ segmented control برای دو گزینه: https://www.instagram.com/p/DfGYuSsmkkR/
- **@khalid_uiux** — «UX Rules for Using Checkboxes and Toggles»: https://www.instagram.com/p/DfhiGjRiGdD/
- **@ductuyendesign** — ویدیوی ۲۰۲۶-۱۱-۱۳ با همان قانون و مثال «Remember me»: https://www.instagram.com/reel/Dfr-KZyBtXy/
- **@wayan.design** — کوییز Settings با دکمهٔ Save (جواب: چک‌باکس): https://www.instagram.com/p/DfYnVrDmFKn/

---

## ۴. ممیزی اپ — جدول کامل (۱۱ کنترل)

دامنه: `app/lib` — فقط خواندنی، هیچ فایلی تغییر نکرد. جستجو با grep روی `Switch`، `Checkbox`، `CupertinoSwitch`، `ToggleButtons`، `Radio`، `toggle` و `checkbox` انجام شد و رفتار `onChanged` هر مورد در متن کد خوانده شد.

| # | فایل:خط | ویجت | چه چیزی را کنترل می‌کند | بستر | رأی |
|---|---|---|---|---|---|
| ۱ | `features/settings/settings_page.dart:119` | `SwitchListTile` | اعلان‌ها (Notifications) — `setNotificationsEnabled` + `applyNotificationSetting` بلافاصله اعمال می‌شود | تنظیمات | ✅ CORRECT |
| ۲ | `features/settings/settings_page.dart:234` | `SwitchListTile` | حالت محتاطانهٔ ترک عادت (Discreet) — `setDiscreet` بلافاصله اعمال می‌شود | تنظیمات | ✅ CORRECT |
| ۳ | `features/focus/focus_page.dart:1017` | `SwitchListTile` | شروع خودکار استراحت (`autoStartBreak`) — فقط state محلی را عوض می‌کند و `_saved = false` می‌شود؛ تا دکمهٔ «ذخیره» (خط ~۱۰۳۷) زده نشود اعمال **نمی‌شود** | تنظیمات فوکوس | ❌ WRONG |
| ۴ | `features/focus/focus_page.dart:1027` | `SwitchListTile` | شروع خودکار فوکوس (`autoStartFocus`) — دقیقاً همان الگوی مورد ۳ | تنظیمات فوکوس | ❌ WRONG |
| ۵ | `features/home/home_page.dart:369` | `Checkbox` | تکمیل‌شدن تسک در کارت «امروز» (bento خانه) — با ضربه بلافاصله `toggleComplete` اجرا می‌شود | خانه (bento) | ❌ WRONG (لفظی) |
| ۶ | `features/tasks/tasks_page.dart:362` | `Checkbox` | تکمیل‌شدن تسک — بلافاصله اعمال می‌شود | لیست تسک‌ها | ❌ WRONG (لفظی) |
| ۷ | `features/calendar/calendar_page.dart:278` | `Checkbox` | تکمیل‌شدن تسک روز انتخاب‌شده — بلافاصله اعمال می‌شود | تقویم | ❌ WRONG (لفظی) |
| ۸ | `features/goals/goal_detail_page.dart:178` | `Checkbox` | تکمیل‌شدن تسک متصل به هدف — بلافاصله اعمال می‌شود | جزئیات هدف | ❌ WRONG (لفظی) |
| ۹ | `features/learning/path_detail_page.dart:425` | `CheckboxListTile` | تکمیل‌شدن مرحلهٔ مسیر یادگیری (`step.completed`) — بلافاصله اعمال می‌شود | جزئیات مسیر یادگیری | ❌ WRONG (لفظی) |
| ۱۰ | `features/fitness/parq_sheet.dart:100` | `CheckboxListTile` | «با پزشک مشورت کردم» — فقط وقتی دکمهٔ «شروع» فعال می‌شود (`_canStart = !_anyYes \|\| _consulted`)؛ تا آن دکمه زده نشود هیچ اتفاقی نمی‌افتد | PAR-Q / رضایت پزشکی | ✅ CORRECT |
| ۱۱ | `features/fitness/session_runner_page.dart:705` | `Checkbox` | «ست گرم‌کردن» (`_isWarmup`) — فقط یک پرچم محلی است؛ ست فقط با دکمهٔ «ثبت ست» (`fitnessLogSet`، خط ~۷۴۴) ذخیره می‌شود | ثبت ست تمرینی | ✅ CORRECT |

**جمع‌بندی شمارش:** کل ۱۱ کنترل — **۴ درست، ۷ غلط** (۲ نقض واقعی + ۵ نقض لفظی).

**یافت‌نشده‌ها (مهم):**
- `CupertinoSwitch`، `ToggleButtons`، `Radio`، `RadioListTile`: **هیچ‌کدام در کل اپ وجود ندارد.**
- «Remember me»: **وجود ندارد** — در اپ هیچ صفحهٔ ورود/ثبت‌نامی نیست (اپ کاملاً لوکال است).
- اقدام مخرب با toggle: **هیچ‌کدام** — حذف داده‌ها در `settings_page.dart` با `AlertDialog` و دکمه‌های «لغو/حذف» انجام می‌شود (خطوط ۲۱–۷۵)، صحیح است.
- لیست چندانتخابی (multi-select) با چک‌باکس: **هیچ‌کدام یافت نشد** — انتخاب تک‌گزینه‌ای همه‌جا با `SegmentedButton` / `ChoiceChip` / tap-to-select انجام می‌شود که صحیح است.

### موارد بررسی‌شده و صحیح (زمینه، نه نقض)

- **SegmentedButton (انتخاب تک‌گزینه‌ای — صحیح):** تم در `settings_page.dart:95` (سیستم/روشن/تیره)، اولویت در `task_editor_sheet.dart:283`، بخش‌ها و نوع جلسه در `coach_page.dart:117, 204`، بخش یادگیری `learning_page.dart:35`، بخش و نوع ترک در `quit_page.dart:38` و `quit_editor_sheet.dart:226`، `slip_sheet.dart:173`، بخش تغذیه `nutrition_page.dart:63`، بخش فیتنس `fitness_page.dart:118`، بخش و حالت فوکوس `focus_page.dart:83, 200`، ناوبری دسکتاپ `app_shell.dart:395`، و پاسخ بله/خیر هر سؤال PAR-Q در `parq_sheet.dart:75` — همه انتخاب تک‌گزینه‌ای‌اند و SegmentedButton معادل صحیح radio است.
- **ChoiceChip تک‌گزینه‌ای (صحیح):** فیلتر تسک‌ها `tasks_page.dart:231, 250, 261`، پاسخ آزمون `learning/quiz_page.dart:133`، واحد و وعدهٔ غذایی `nutrition/food_log_sheet.dart:279–328`، فیلتر عضله/تجهیزات `fitness_page.dart:469`.
- **انتخاب تک‌گزینه‌ای با tap + آیکون چک (صحیح، معادل radio):** انتخاب جایگزین در `quit/replacement_picker_sheet.dart:153–165` (با ضربه بلافاصله انتخاب و بسته می‌شود)، انتخاب تسک فوکوس در `focus/task_picker_sheet.dart:50, 138`، انتخاب رنگ پروژه در `tasks_page.dart:163` (انتخاب تا دکمهٔ تأیید دیالوگ صبر می‌کند).
- **عادت‌ها:** در `habits_page.dart:230–239` به‌جای چک‌باکس از دکمهٔ «علامت بزن/انجام شد» استفاده شده که اقدام فوری با دکمه است — صحیح.
- **نوار فرمان مربی (coach prompt bar):** در `coach_page.dart` هیچ Switch/Checkboxای نیست؛ فقط SegmentedButton بخش‌ها و چیپ‌های اقدام واقعی — بررسی شد، موردی نیست.
- **آیکون‌های چکِ صرفاً نمایشی (نه کنترل):** وضعیت تکمیل هدف `coach_page.dart:458`، مدال‌های ترک `quit/quit_detail_page.dart:418`، نشان حالت انتخاب‌شده در سوئیچر تم `core/theme/glass.dart:299` — هیچ‌کدام قابل ضربه برای تغییر وضعیت نیستند.

---

## ۵. لیست اصلاحات (به ترتیب اولویت)

### P1 — نقض واقعی، کاربر را گمراه می‌کند (دور اصلاح)

| # | فایل:خط | مشکل | اصلاح |
|---|---|---|---|
| ۱ | `features/focus/focus_page.dart:1017` | سوئیچ «شروع خودکار استراحت» وانمود می‌کند اثر فوری دارد، اما مقدار فقط در state محلی می‌نشیند و اگر کاربر بدون زدن «ذخیره» از صفحه خارج شود، تغییر بی‌صدا از دست می‌رود. | **گزینهٔ الف (توصیه‌شده):** تبدیل به `CheckboxListTile` + دکمهٔ «ذخیره» (که همین حالا هم هست). **گزینهٔ ب:** `onChanged` مستقیماً `saveSettings` را صدا بزند تا سوئیچ واقعاً فوری شود. |
| ۲ | `features/focus/focus_page.dart:1027` | سوئیچ «شروع خودکار فوکوس» — همان مشکل، همان الگو. | همان دو گزینه؛ با مورد ۱ یکسان انتخاب شود تا هر دو سوییچِ یک صفحه یک رفتار داشته باشند. |

### P2 — نقض لفظی قانون، اما اصطلاح استاندارد پلتفرم (تصمیم با کاربر، نه دور اصلاح)

| # | فایل:خط | موضوع |
|---|---|---|
| ۳ | `features/home/home_page.dart:369` | چک‌باکس تکمیل تسک در bento خانه |
| ۴ | `features/tasks/tasks_page.dart:362` | چک‌باکس تکمیل تسک |
| ۵ | `features/calendar/calendar_page.dart:278` | چک‌باکس تکمیل تسک روز |
| ۶ | `features/goals/goal_detail_page.dart:178` | چک‌باکس تکمیل تسک هدف |
| ۷ | `features/learning/path_detail_page.dart:425` | `CheckboxListTile` تکمیل مرحلهٔ مسیر |

طبق متن لفظی قانون، چون اثرشان فوری است باید Switch باشند — اما چک‌مارک «انجام شد» برای تسک/مرحله، اصطلاح جهانی همهٔ اپ‌های تسک است (و Spectrum هم چک‌باکس را دقیقاً برای همین «selection/completion» می‌خواهد) و تبدیل آن به Switch در هر ردیف تسک تجربهٔ کاربری را خراب می‌کند.

**تصمیم نهایی (۲۰۲۶-۱۱-۱۶، قطعی):** این ۵ مورد با استثنای §۶ دست نخورده می‌مانند — چک‌مارک تکمیل آیتم در لیست از قانون مستثناست و تبدیل آن به Switch توصیه نمی‌شود. مهارت `toggle_checkbox_law` همین استثنا را به‌عنوان قانون سیستم ثبت کرده است؛ دور اصلاح سراغ P2 نرفت.

---

## ۶. قانون نهایی برای سیستم (جمع‌بندی قابل چسباندن به دیزاین‌سیستم)

1. **فوری = سوئیچ.** تنظیم مستقل که با فلیپ اعمال می‌شود (اعلان‌ها، تم، حالت محتاطانه) → `SwitchListTile`.
2. **منتظر دکمه = چک‌باکس.** رضایت، توافق، پرچمِ ثبتِ بعدی (PAR-Q، «ست گرم‌کردن») → `Checkbox` / `CheckboxListTile` + دکمه.
3. **چندگزینه‌ای = چک‌باکس.** صفر تا همه از یک لیست.
4. **تک‌گزینه‌ای = رادیو / SegmentedButton / ChoiceChip.** هرگز چک‌باکس برای «دقیقاً یکی».
5. **مخرب = هرگز سوئیچ.** دکمه + دیالوگ تأیید.
6. **سوئیچِ نیازمند تأیید = تناقض.** اگر پیامد غافلگیرکننده دارد، Snackbar با Undo، نه دیالوگ تأیید.
7. **استثنا:** چک‌مارک تکمیل آیتم در لیست (تسک/مرحله) از قانون مستثناست.
8. **iOS:** سوئیچ فقط داخل list row (HIG)؛ در فلاتر این محدودیتِ چیدمان را با `SwitchListTile` رعایت می‌کنیم.

---

## ۷. موارد تأییدنشده (UNVERIFIED)

- **فریم‌های ویدیو مستقیم بازبینی نشدند** — استخراج فریم با ffmpeg به‌خاطر بسته‌بودن پنجرهٔ shell-write با EPERM خورد؛ قانون ویدیو از ترنسکریپت ارائه‌شده در پیام کاربر نقل شده است. (فایل ویدیو موجود و ۳۴ ثانیه‌ای است؛ مدت و ابعاد با ffprobe تأیید شد: ۷۲۰×۱۲۸۰، h264.)
- **صفحهٔ اصلی Toggles در HIG اپل مستقیم fetch نشد** (JS-rendered) — متن از mirror رسمی HIG تأیید شد: https://apple-docs.everest.mt/docs/design/human-interface-guidelines/toggles/ — قبل از دروازهٔ انتشار دوباره بررسی شود.
- **آزمایش first-click از Sparkbox** مستقیم از Sparkbox تأیید نشده — به نقل از ivyforms (منبع دست‌دوم) است.
- **آرشیو کامل پست‌های دیگر uxy.app = UNVERIFIED** — بازدید مستقیم پروفایل به‌خاطر login-gate اینستاگرام ممکن نشد؛ محتوا از طریق ایندکس جستجو خوانده شد.
- **Baymard:** در جستجو نتیجهٔ مستقیمی دربارهٔ toggle-vs-checkbox پیدا نشد — UNVERIFIED.
- **Radix UI و shadcn/ui** راهنمای «کی استفاده کنیم» ندارند — این «نبودِ راهنما» خودش تأیید شد (داک آن‌ها فقط API است).

---

## ۸. منابع

- ویدیوی Uxy «Toggle or checkbox?» — https://www.instagram.com/reel/DfTHHGyIEM6/ ، https://www.instagram.com/reel/DfTHXNfoJKC/
- Nielsen Norman Group, «Toggle-Switch Guidelines» — https://www.nngroup.com/articles/toggle-switch-guidelines/
- Material 3, Switch — https://m3.material.io/components/switch/overview ؛ Checkbox — https://m3.material.io/components/checkbox/overview
- Apple HIG, Toggles — https://developer.apple.com/design/human-interface-guidelines/toggles (mirror: https://apple-docs.everest.mt/docs/design/human-interface-guidelines/toggles/)
- Carbon (IBM), Forms pattern — https://www.carbondesignsystem.com/building-blocks/core/patterns/forms
- Fluent 2 (Microsoft), Toggles — https://learn.microsoft.com/en-us/windows/apps/design/controls/toggles
- Ant Design, Switch — https://3x.ant.design/components/switch/
- Radix UI, Switch — https://www.radix-ui.com/primitives/docs/components/switch
- shadcn/ui, Switch — https://ui.shadcn.com/docs/components/switch ؛ Symfony UX shadcn kit — https://ux.symfony.com/toolkit/kits/shadcn/components/switch
- Adobe Spectrum, Switch — https://opensource.adobe.com/spectrum-web-components/components/switch/
- Atlassian Design System, Toggle — https://atlassian.design/components/toggle/usage
- GOV.UK Design System, Checkboxes — https://design-system.service.gov.uk/components/checkboxes/
- Shopify Polaris, Setting toggle — https://a71e.s5y-polaris-site-prod-ki-483d.prod.shopifyapps.com/components/deprecated/setting-toggle
- Instagram هم‌موضوع: @aydadex — https://www.instagram.com/reel/De4RE9Ht4CL/ ؛ @mockittofficial — https://www.instagram.com/p/DfGYuSsmkkR/ ؛ @khalid_uiux — https://www.instagram.com/p/DfhiGjRiGdD/ ؛ @ductuyendesign — https://www.instagram.com/reel/Dfr-KZyBtXy/ ؛ @wayan.design — https://www.instagram.com/p/DfYnVrDmFKn/
