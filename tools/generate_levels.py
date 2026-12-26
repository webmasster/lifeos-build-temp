#!/usr/bin/env python3
"""Generate validated levels for Safar Vazheha from a curated word list.

Every target/extra word is constructible from the level letters by
construction (letter-multiset subset check). Output: lib/data/levels.dart
and lib/data/dictionary.dart. Words below are common everyday Persian,
hand-curated for this game; no third-party dictionary is bundled.
"""
from collections import Counter
import json
import random

WORDS = """
آب آتش آفتاب آسمان ابر باران برف باد خاک زمین دریا رود کوه جنگل درخت گل برگ چمن سنگ شن موج ساحل جزیره
صحرا دشت دره قله غار چشمه آبشار برکه ماه ستاره خورشید شب روز صبح عصر غروب طلوع هوا دما فصل بهار تابستان
پاییز زمستان نور سایه رنگ صدا بو مزه
خانه در پنجره دیوار سقف کف اتاق آشپزخانه حمام حیاط باغچه پله درگاه کلید قفل چراغ لامپ میز صندلی تخت
کمد فرش پرده آینه ساعت کتاب دفتر قلم مداد کاغذ کیف جعبه سبد بطری لیوان بشقاب قاشق چنگال چاقو قابلمه
کتری قوری سماور بخاری کولر یخچال تلویزیون تلفن رادیو کامپیوتر ماشین دوچرخه موتور قطار هواپیما کشتی قایق
اتوبوس تاکسی خیابان کوچه میدان پل بازار مغازه مدرسه دانشگاه بیمارستان داروخانه مسجد پارک سینما تئاتر
موزه کتابخانه رستوران هتل فرودگاه ایستگاه اداره بانک پست
نان برنج گوشت مرغ ماهی تخم شیر ماست پنیر کره عسل شکر نمک فلفل زردچوبه روغن آرد چای قهوه آبمیوه سیب
گلابی پرتقال لیمو موز انگور هندوانه خربزه انار هلو زردآلو آلبالو گیلاس توت انجیر خرما گردو بادام پسته
فندق خیار گوجه پیاز سیبزمینی هویج کاهو اسفناج کدو بادمجان فلفلدلمه سبزی ریحان نعنا جعفری گشنیز شوید
سیر زنجبیل دارچین هل زعفران آش سوپ خورشت کباب جوجه قورمه قیمه فسنجان تهچین کوکو کتلت سالاد ماستوخیار
دوغ نوشابه بستنی کیک شیرینی شکلات آبنبات
سر صورت چشم ابرو بینی دهان لب دندان زبان گوش گردن شانه بازو دست انگشت ناخن سینه شکم پشت پا زانو
قلب مغز خون استخوان پوست مو ریش سبیل
سگ گربه اسب گاو گوسفند بز مرغ خروس اردک کبوتر گنجشک بلبل قناری ماهی پروانه زنبور مورچه عنکبوت مار
لاکپشت خرگوش روباه گرگ شیر پلنگ خرس فیل زرافه میمون شتر الاغ موش خفاش جغد عقاب شاهین کلاغ طوطی
پدر مادر برادر خواهر پسر دختر بچه کودک نوزاد پیرمرد پیرزن دوست رفیق همسایه مهمان معلم دانشآموز
دانشجو پزشک پرستار مهندس کارگر کشاورز نانوا قصاب راننده پلیس سرباز هنرمند نقاش نویسنده شاعر خواننده
بازیگر ورزشکار مربی داور مدیر کارمند فروشنده خریدار
کتابخانه کلاس درس مشق امتحان نمره سوال جواب تمرین تکلیف زنگ تفریح نیمکت تخته گچ ماژیک خطکش پاککن
تراش مدادرنگی نقاشی موسیقی آهنگ ترانه شعر قصه داستان رمان فیلم نمایش بازی توپ شطرنج کارت پازل عروسک
بادکنک تفنگ شمشیر سپر تاج گنج نقشه قطب نما
شهر روستا دهکده محله منطقه استان کشور پایتخت مرز ساحل بندر جزیره کویر جنگل مرتع مزرعه باغ تاکستان
گلخانه دامداری کندو لانه آشیانه
سفر مسافرت گردش تفریح تعطیلات بلیط چمدان کوله دوربین عکس فیلم خاطره سوغات هتل مسافرخانه چادر آتش
صبحانه ناهار شام میانوعده مهمانی جشن عروسی تولد عید نوروز یلدا سفره هفتسین سبزه سمنو سنجد سماق سرکه
سکه اسکناس کیفپول کارت حساب وام قسط اجاره حقوق دستمزد قیمت تخفیف فروش خرید سود زیان بازار تجارت
کار شغل حرفه صنعت کشاورزی دامداری هنر علم دانش فرهنگ تاریخ جغرافیا ریاضی فیزیک شیمی زیست ادبیات
زبان انگلیسی عربی فرانسه آلمانی
قرمز آبی سبز زرد نارنجی بنفش صورتی قهوهای خاکستری سفید سیاه طلایی نقرهای کرم سرمهای فیروزهای
بزرگ کوچک بلند کوتاه پهن باریک سنگین سبک سخت نرم گرم سرد داغ خنک خشک خیس روشن تاریک تمیز کثیف
زیبا زشت خوب بد خوشحال ناراحت خسته گرسنه تشنه بیمار سالم قوی ضعیف سریع کند آسان سخت ساده پیچیده
جدید قدیمی جوان پیر ارزان گران پر خالی باز بسته دور نزدیک بالا پایین راست چپ جلو عقب داخل خارج
شیرین ترش تلخ شور تند خوشمزه بدمزه خوشبو بدبو
رفتن آمدن خوردن نوشیدن خوابیدن بیدار نشستن ایستادن دویدن پریدن خندیدن گریستن خواندن نوشتن دیدن
شنیدن گفتن پرسیدن پاسخ دادن خریدن فروختن ساختن شکستن باز کردن بستن گرفتن دادن آوردن بردن گذاشتن
برداشتن انداختن کشیدن هل دادن چرخیدن رقصیدن آواز خواندن نقاشی کردن شنا کردن بازی کردن کار کردن
درس خواندن یاد گرفتن یاد دادن فکر کردن دانستن خواستن توانستن دوست داشتن
صبح ظهر عصر شب امروز فردا دیروز هفته ماه سال ساعت دقیقه ثانیه لحظه همیشه هرگز گاهی زود دیر اکنون
بعد قبل اول آخر آغاز پایان وسط کنار میان بین
لباس پیراهن شلوار دامن کت پالتو کلاه شال روسری دستکش جوراب کفش چکمه صندل کمربند کراوات عینک ساعت
انگشتر گردنبند دستبند گوشواره
باران برفی آفتابی ابری طوفان رعد برق رنگینکمان مه شبنم یخ تگرگ سیل زلزله آتشفشان
گل رز لاله نرگس یاس بنفشه آفتابگردان مریم ارکیده شمعدانی ریحان نعناع
درخت چنار سرو کاج بلوط گردو بادام سیب گلابی انار انجیر توت بید تبریزی
میوه سبزیجات حبوبات عدس لوبیا نخود ماش برنج گندم جو ذرت کنجد
برج میلاد آزادی انقلاب ولیعصر تجریش دربند درکه بازار بزرگ کاخ موزه باغ فردوس پل طبیعت دریاچه چیتگر
نقش جهان سیوسهپل خواجو منارجنبان عالیقاپو چهلستون هشتبهشت باغ گلها زایندهرود
حافظ سعدی ارگ کریمخان بازار وکیل باغ ارم دروازه قرآن شاهچراغ نارنجستان
ارک تبریز بازار تبریز ائلگلی مقبرهالشعرا مسجد کبود
حرم رضوی آرامگاه فردوسی کوهسنگی طرقبه شاندیز باغ نادری
امیرچخماق مسجد جامع باغ دولتآباد آتشکده دخمه بادگیر قنات
باغ فین خانه بروجردیها مسجد آقابزرگ تیمچه امینالدوله
قلعه فلکالافلاک دریاچه کیو آبشار بیشه
طاق بستان بیستون معبد آناهیتا بازار کرمانشاه
ارگ بم باغ شاهزاده ماهان گنبد جبلیه بازار کرمان
قلعه رودخان ماسوله بازار رشت شهرداری سبزمیدان
ساحل خزر جنگل ابر دریاچه شورمست آبشار کبودوال
کویر مرنجاب دریاچه نمک کاروانسرا رمل
جزیره کیش قشم هرمز هنگام لارک
خلیج فارس دریای خزر اروند کارون زاینده رود
سفره خانه چایخانه قهوهخانه زورخانه حمام سنتی کاروانسرا بازارچه
کوزه سفال قالی گلیم جاجیم ترمه خاتم مینا فیروزه عقیق مس برنج نقره طلا
دف تنبک تار سهتار سنتور کمانچه نی چنگ رباب عود
مینیاتور خوشنویسی تذهیب نقاشی خطاطی سفالگری قالیبافی
ساختمان آپارتمان مهربانی خوشحالی ناراحتی سلامتی بیماری ورزشگاه نمایشگاه فروشگاه باغبانی نانوایی
خیاطی نجاری آهنگری کفاشی قصابی عطاری زرگری مسگری عکاسی روزنامه خبرنگار گزارشگر نویسندگی خوانندگی
بازیگری کارگردان کوهستان بیابان چمنزار گلزار سبزهزار رودخانه چشمهسار خوراکی نوشیدنی شکلاتی
دانشکده آموزشگاه پرورشگاه درمانگاه زایشگاه آزمایشگاه کارگاه کارخانه انبار سردخانه
گلستان بوستان بهارستان
""".split()

# remove multiword fragments accidentally split (keep single tokens only, all are)
WORDS = [w for w in WORDS if len(w) >= 2]

# Wrong-orthography compounds (need ZWNJ) — never shown to players.
REMOVE = set("سیبزمینی میانوعده دانشآموز مدادرنگی کیفپول سیوسهپل سبزمیدان رودخان سرمهای فیروزهای آقابزرگ کریمخان کوهسنگی شورمست فلفلدلمه ماستوخیار مقبرهالشعرا فلکالافلاک بروجردیها امینالدوله هفتسین".split())
WORDS = [w for w in WORDS if w not in REMOVE]

# Proper names / obscure words: allowed as bonus extras, never required targets.
TARGET_BLOCK = set("ارم ارک اروند بیستون دربند درکه رشت شاندیز فردوسی ماسوله ماهان مرنجاب نادری فارس کیو".split())

NORM = str.maketrans({"ي": "ی", "ك": "ک", "ة": "ه", "ؤ": "و", "إ": "ا", "أ": "ا", "‌": "", "ٰ": ""})


def norm(w: str) -> str:
    return w.translate(NORM).strip()


words = sorted({norm(w) for w in WORDS if all("\u0600" <= c <= "\u06FF" for c in norm(w))})
counters = {w: Counter(w) for w in words}


def constructible(word: str, letters: Counter) -> bool:
    return all(letters[c] >= n for c, n in counters[word].items())


random.seed(14051226)

# candidate seeds: words of length 5..8 with enough constructible subwords
candidates = []
for seed in words:
    if not (5 <= len(seed) <= 8) or seed in TARGET_BLOCK:
        continue
    letters = Counter(seed)
    subs = [w for w in words if 3 <= len(w) <= len(seed) and constructible(w, letters)]
    if len(subs) < 5:
        continue
    candidates.append((seed, subs))

print(f"dictionary={len(words)} candidate_seeds={len(candidates)}")

# score: prefer many subwords, varied lengths, not too many repeated letters
def score(item):
    seed, subs = item
    lens = {len(w) for w in subs}
    return len(subs) + 3 * len(lens) - (len(seed) - len(set(seed))) * 2


candidates.sort(key=score, reverse=True)

# pick 100 levels spread across difficulty (letter count), unique letter multisets
picked = []
used_multisets = set()
by_len = {5: [], 6: [], 7: [], 8: []}
for item in candidates:
    by_len[len(item[0])].append(item)

quota = {5: 24, 6: 34, 7: 28, 8: 14}
for length, q in quota.items():
    n = 0
    for seed, subs in by_len[length]:
        if n >= q:
            break
        key = tuple(sorted(seed))
        if key in used_multisets:
            continue
        used_multisets.add(key)
        picked.append((seed, subs))
        n += 1
    print(f"len={length} picked={n}/{q} available={len(by_len[length])}")

# top up if short
if len(picked) < 100:
    for seed, subs in candidates:
        if len(picked) >= 100:
            break
        key = tuple(sorted(seed))
        if key in used_multisets:
            continue
        used_multisets.add(key)
        picked.append((seed, subs))

picked.sort(key=lambda it: (len(it[0]), -len(it[1])))

levels = []
for idx, (seed, subs) in enumerate(picked[:100]):
    # targets: seed word + spread of lengths, 4..7 targets
    subs_sorted = sorted(subs, key=lambda w: (-len(w), w))
    targets = [seed] if seed in subs and seed not in TARGET_BLOCK else []
    # add longest others, then mid, then short
    pool = [w for w in subs_sorted if w not in targets and w not in TARGET_BLOCK]
    want = 4 + (idx % 4)  # 4..7
    # interleave lengths for variety
    by_l = {}
    for w in pool:
        by_l.setdefault(len(w), []).append(w)
    order = []
    for L in sorted(by_l, reverse=True):
        order.extend(by_l[L][:2])
    for w in pool:
        if w not in order:
            order.append(w)
    for w in order:
        if len(targets) >= want:
            break
        targets.append(w)
    extras = [w for w in subs if w not in targets][:24]
    targets_sorted = sorted(targets, key=lambda w: (len(w), w))
    letters = list(seed)
    random.Random(idx * 7919 + 13).shuffle(letters)
    levels.append({
        "letters": "".join(letters),
        "targets": targets_sorted,
        "extras": sorted(extras, key=lambda w: (len(w), w)),
    })

# validate
for i, lv in enumerate(levels):
    letters = Counter(lv["letters"])
    assert len(set(lv["targets"])) == len(lv["targets"]), i
    for w in lv["targets"] + lv["extras"]:
        assert constructible(w, letters), (i, w, lv["letters"])
        assert w in counters, (i, w)

print(f"levels={len(levels)}")
for lv in levels[:5] + levels[-3:]:
    print(lv)

def dart_str(s):
    return "'" + s.replace("'", "\\'") + "'"

out = []
out.append("// GENERATED by tools/generate_levels.py — do not edit by hand.")
out.append("// Every target/extra word is validated constructible from the level letters.")
out.append("import '../game_logic.dart';")
out.append("")
out.append("const List<LevelData> kLevels = [")
for lv in levels:
    t = ", ".join(dart_str(w) for w in lv["targets"])
    e = ", ".join(dart_str(w) for w in lv["extras"])
    out.append(f"  LevelData(letters: {dart_str(lv['letters'])}, targets: [{t}], extras: [{e}]),")
out.append("];")
out.append("")

with open("lib/data/levels.dart", "w", encoding="utf-8") as f:
    f.write("\n".join(out))

out2 = ["// GENERATED by tools/generate_levels.py — curated everyday Persian words.",
        "const List<String> kDictionary = ["]
for i in range(0, len(words), 8):
    out2.append("  " + ", ".join(dart_str(w) for w in words[i:i+8]) + ",")
out2.append("];")
out2.append("")
with open("lib/data/dictionary.dart", "w", encoding="utf-8") as f:
    f.write("\n".join(out2))

print("wrote lib/data/levels.dart and lib/data/dictionary.dart")
