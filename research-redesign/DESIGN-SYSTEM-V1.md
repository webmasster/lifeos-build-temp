# PERSONAL LIFE OS — سیستم طراحی (Design System v1)
**تاریخ:** ۱۴۰۵/۰۸/۲۱ (2026-11-12) — **مرجع:** `app/lib/core/theme/`
**روش:** با اسکیل‌های نصب‌شده ساخته شد، نه سلیقه دستی — `ui-ux-pro-max` (جست‌وجوی دیتابیس) + `taste-skill v2` (قوانین ضد AI-slop). این سند Source of Truth است؛ هر تغییر تم باید اول اینجا بیاید.

## Design Read (taste-skill §0)
> «اپ مدیریت زندگی و بهره‌وری برای یک کاربر فارسی‌زبان، استفاده روزانه روی موبایل و ویندوز، با زبان رنگی و تخت، متکی بر Material 3 + وزیرمتن + داشبورد Bento.»

- **Dials:** Variance 7 (متعادل/مدرن)، Motion 5 (استاندارد)، Density 5 (استاندارد) — خروجی `--design-system` اسکیل.
- **مخاطب:** خود کاربر، استفاده روزانه؛ پس خوانایی و سرعت مهم‌تر از جلوه‌گری است.

## تصمیم‌های کلیدی — با دلیل و منبع

> **اصلاحیه نهایی رنگ — ۱۴۰۵/۰۸/۲۱ (انتخاب کاربر):** رنگ اصلی **ترکیب آبی کبالت #2563EB + سبز جنگلی #15803D** است — آبی رنگ اصلی، سبز رنگ دوم/CTA — **به‌صورت رنگ‌های یکدست و مجزا، بدون گرادیان** (تأکید صریح کاربر: ترکیب گرادیانی نباشد). پس فیروزه‌ایِ تک‌رنگِ قبلی (#0D9488) کنار رفت و نارنجی CTA هم حذف شد. جدول زیر تاریخچه را نشان می‌دهد؛ ردیف آخر، وضعیت فعلی است.

| تصمیم | منبع | چرا |
|---|---|---|
| رنگ اصلی فعلی: **آبی کبالت #2563EB + سبز جنگلی #15803D** (بدون گرادیان) | انتخاب کاربر 2026-11-12 از میان گزینه‌های اسکیل | ترکیب دو رنگ به‌صورت Solid؛ آبی اعتماد/تمرکز، سبز رشد/عادت |
| سبک: **Flat Design** (بدون سایه، بدون گرادیان) | ui-ux-pro-max `--design-system` برای همین محصول | کم‌هزینه، سریع، تمیز؛ مناسب اپ چندسکویی |
| **بنفش #6C4CF1 رد شد** | taste-skill §4.2 — LILA RULE | بنفش AI معروف‌ترین نشانه طراحی هوش مصنوعی است |
| اسپرسو/قهوه‌ای/کرم رد شد | دستور کاربر 2026-11-12 + taste-skill §4.2 (Palette Ban) | هیچ چیزی از چرم میسان در این اپ نیست |
| داشبورد: **Bento Grid** | ui-ux-pro-max `--domain style --rtl` (bento-box-grid) | کارت‌های ماژولار با اندازه‌های متفاوت، مناسب داشبورد زندگی |
| تایپوگرافی: **وزیرمتن** (فارسی) | تصمیم پروژه (فونت فارسی)؛ اسکیل Plus Jakarta Sans را برای لاتین پیشنهاد داد که برای فارسی کاربرد ندارد | پایه ۱۶، line-height 1.5؛ بدون سریف |
| شعاع: **۱۲ / ۱۶ / ۲۴** | Bento (۱۶–۲۴) + Shape Consistency Lock | یک مقیاس، همه‌جا |
| حرکت: ۱۵۰–۲۰۰ms، stagger ۳۰۰–۴۵۰ms | خروجی design-system (Motion: Stagger List) | فقط transform/opacity؛ احترام به prefers-reduced-motion |

## توکن‌ها (خلاصه — مقدار دقیق در `app_tokens.dart`)
- Primary آبی کبالت #2563EB، Deep #1D4ED8، Soft #DBEAFE؛ Secondary سبز جنگلی #15803D، Deep #166534، Soft #DCFCE7
- Light: Bg #EFF6FF، Surface #FFFFFF، Ink #1E293B، Muted #475569، Border #BFDBFE
- Dark: Bg #0B1526، Surface #12233D، Primary #60A5FA، Accent #4ADE80، Text #EFF6FF
- **بدون گرادیان در هیچ‌جای اپ** — ترکیب آبی+سبز فقط به‌صورت رنگ یکدست (دکمه آبی، دکمه دوم سبز، کارت‌های ماژول با رنگ خودشان).
- رنگ ماژول‌ها (فقط شناسه کارت، نه دکمه): وظایف فیروزه‌ای، تقویم آبی #2563EB، عادت‌ها سبز #16A34A، یادگیری کهربایی #D97706، سلامت صورتی #E11D48، مربی فیروزه‌ای روشن #14B8A6

## قوانین سخت (Pre-Delivery Checklist — از pro-rules + taste-skill)
- [ ] کنتراست متن ≥ 4.5:1؛ دکمه‌ها خوانا؛ focus ring مشخص
- [ ] هدف لمسی ≥ 44×44px؛ فاصله ≥ 8px
- [ ] بدون ایموجی به‌جای آیکون (فقط Material Symbols، یک خانواده)
- [ ] بدون سایه و گرادیان؛ سلسله‌مراتب با بوردر و رنگ
- [ ] بدون hero وسط‌چین کلیشه‌ای، بدون ۳ کارت مساوی، بدون eyebrow در هر سکشن (حداکثر ۱ به‌ازای ۳ سکشن)
- [ ] بدون عدد ساختگی؛ بدون lorem ipsum؛ هر دکمه واقعی یا حذف
- [ ] RTL: هر کامپوننت mirror-check شود (bento و dashboard در دیتابیس `rtl_level: partial` دارند) — آیکون‌ها، مسیر حرکت، چارت‌ها
- [ ] ریسپانسیو: 375 / 768 / 1024 / 1440؛ موبایل تک‌ستونه
- [ ] prefers-reduced-motion رعایت شود؛ حرکت فقط با دلیل (سلسله‌مراتب، بازخورد، تغییر وضعیت)

## چیزهایی که عمداً نیست
- گرادیان بنفش/آبی AI، شیشه (glassmorphism) روی همه‌چیز، سایه سنگین، serif نمایشی، کپی اغراق‌آمیز.
- توجه: کوئری `--domain style --rtl=full` برای «productivity dashboard colorful» نتیجه ۰ داشت (یک بار با «dashboard» تکرار شد و Bento برگشت)؛ پس بخش RTL از خروجی Bento + قوانین عمومی گرفته شد، نه از یک match مستقیم — صادقانه ثبت می‌شود.

## خروجی‌های اسکیل (قابل بازتولید)
```bash
python3 ~/workspace/custom-skills/ui-ux-pro-max/scripts/search.py \
  "productivity life management app colorful vibrant" \
  --design-system -p "Personal Life OS" --variance 7 --motion 5 --density 5
python3 ~/workspace/custom-skills/ui-ux-pro-max/scripts/search.py "dashboard" --domain style --rtl
python3 ~/workspace/custom-skills/ui-ux-pro-max/scripts/search.py "material 3 colorful theme navigation" --stack flutter
```
