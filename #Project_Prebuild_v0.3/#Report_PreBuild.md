#Report_PreBuild

# چک‌پوینت پیش‌ساخت — Rogue Mage Expansion

**نسخه:** Prebuild v0.3  
**تاریخ:** 2026-12-21  
**وضعیت:** طراحی تثبیت‌شده + داده‌کاوی اولیه؛ هنوز هیچ ماد اجرایی ساخته یا روی بازی نصب نشده است.

## 1) هدف پروژه
ساخت یک Expansion تک‌نفره برای Rogue Mage با حفظ هسته اصلی بازی. نقشه و ساختار Adventure از Rogue Mage گرفته/بازاستفاده می‌شود؛ کارت‌ها و الگوی Deck Building از GWENT Online با مبنای داده 11.10 تأمین می‌شوند. هدف ساخت DLC شخصی است، نه انتشار تجاری و نه افزودن Lore اجباری.

## 2) تصمیم‌های قطعی Matrix
1. مرجع کارت‌ها GWENT Online build marker `111000` (داده شاخه 11.10) است؛ ترجیح به مجموعه‌ای که تغییرات کارتی طراحی‌شده توسط CDPR را دارد، نه بالانس‌های بعدی Balance Council.
2. داده خام آنلاین باید بدون overwrite حفظ شود. در Runtime، هر کارت از طریق Adapter/Mapping با ساختار Rogue Mage تطبیق داده می‌شود.
3. نقشه Rogue Mage و اجزای آن تا حد امکان حفظ/بازاستفاده شوند: مسیرها، nodeها، Treasure، Event، Places of Power، پاداش‌ها و ظاهر موجود.
4. کارت‌های پیشنهادی میان مسیر و پاداش‌ها از مخزن کارت‌های Online انتخاب شوند؛ کارت‌های Location، Scenario و Artifact نیز باید رفتار واقعی خود را حفظ کنند و با کارت فوری اشتباه گرفته نشوند.
5. Deck Builder قبل از Run شبیه Constructed آنلاین باشد؛ داخل Run، Deck طبق منطق پاداش و پیشرفت Rogue Mage تغییر کند.
6. هسته مبارزه و قوانین اصلی Rogue Mage حفظ شوند؛ برای نسخه اول قانون مبارزه جدید اختراع نشود.
7. هوش دشمن‌ها ارتقا یابد: ارزیابی تهدید، Engine، Combo، Removal، وضعیت Row، Order، Scenario progress و انتخاب کارت/هدف/زمان.
8. سطح برخوردها: Normal Enemy، Mini-boss با استفاده از ساختار Elite موجود، Final Boss. Boss tier جداگانه فعلاً حذف/تعویق داده می‌شود تا زمان توسعه کنترل شود.
9. در صورت سنگین‌شدن پیاده‌سازی باس جدید، از ساختار باس/Elite موجود استفاده می‌کنیم؛ اولویت با مسیر سریع و پایدار است.
10. هر چک‌پوینت زمانی باید با نام `#Report_PreBuild.md` داخل ZIP اصلی پروژه ثبت شود تا نشست بعدی وضعیت دقیق را بازیابی کند.

## 3) قواعد Deck Builder مرجع
- حداقل 25 کارت اصلی.
- حداقل 13 Unit.
- حداکثر دو کپی از هر Bronze و یک کپی از هر Gold.
- Provision بر اساس مقدار پایه و امتیاز Leader؛ در داده‌های نسخه مرجع، مقدار پایه 150 است و مقدار نهایی باید از Leader انتخابی محاسبه شود.
- کارت‌های جناح انتخابی و Neutral مجاز باشند؛ کارت Dual-Faction فقط وقتی مجاز است که یکی از جناح‌هایش با جناح Deck تطبیق داشته باشد.
- Leader و Stratagem اسلات‌های جدا هستند و جزو 25 کارت اصلی حساب نمی‌شوند.
- این قوانین برای Deck ذخیره‌شده قبل از Run هستند. Rewardهای Rogue Mage داخل Run لزوماً نباید دوباره از تمام محدودیت‌های Constructed عبور کنند؛ این لایه باید جدا بماند.

## 4) مدل انواع کارت
نوع‌های اصلی استخراج‌شده از XML آنلاین: `Unit`, `Special`, `Artifact`, `Leader`, `Stratagem`.
- `Location`: خانواده/زیرنوع Artifact با Deploy/Order/گاهی Resilience؛ نه Special.
- `Scenario`: Artifact با Prologue/Chapter و شمارنده پیشرفت؛ نباید مثل Special یک‌بارمصرف اجرا شود.
- Tagها/Keywordها مثل Deathwish، Deploy، Order، Spawn، Assimilate، Thrive، Scenario، Location و غیره باید جدا از Type اصلی مدل شوند.

## 5) وضعیت داده و اعداد ثبت‌شده در Manifest v0.2
- Online Template total با 7 تعریف متادیتا: 1457؛ کارت واقعی: 1450.
- Rogue Template total با 7 تعریف متادیتا: 1466؛ کارت واقعی: 1459.
- شناسه‌های مشترک کارت واقعی: 1264.
- Online-only: 186؛ Rogue-only: 195.
- Online Card Types: Artifact 78، Leader 52، Special 249، Stratagem 13، Unit 1058.
- Node typeهای تعریف‌شده در XML: Online 336، Rogue 294.
- طبق manifest، 49 نوع Node متمایز در گراف‌های Online وجود دارد که در Abilities.xml Rogue تعریف نشده‌اند؛ 100 گراف توانایی آنلاین حداقل یک نوع Node خارج از تعاریف Rogue دارند.
- 767 گراف توانایی مشترک در XML دو نسخه متفاوت‌اند.
- 786 قالب مشترک تفاوت در فیلدهای گیم‌پلی دارند؛ 307 کارت Power متفاوت و 314 کارت Provision متفاوت دارند.

**رفع ابهام نسبت به متن گفت‌وگوی قبلی:** در یک پاسخ قبلی عدد 64 برای Node typeهای اضافه گفته شده بود؛ اما manifest داخل بسته v0.2 عدد 49 نوع متمایز را ثبت می‌کند. در ادامه، 49 عدد مرجع موقت است و باید در صورت بازتولید XML دوباره محاسبه شود. نبودن Node در XML Rogue به‌تنهایی ثابت نمی‌کند که IL2CPP runtime آن را نمی‌شناسد؛ فقط هشدار سازگاری داده است.

## 6) Deck Builder سایت رسمی
صفحه `https://www.playgwent.com/en/decks/builder` بررسی شد. متن قابل مشاهده صفحه این امکانات را نشان می‌دهد:
- Create Deck، Import Decks و Library.
- فیلترهای Faction، Crafting cost، Card Type، Color و Card Set.
- فیلترهای Tag/Keyword متنوع؛ از جمله Construct، Witcher، Mage، Scenario، Location و Keywordهایی مثل Deploy، Order، Deathwish، Veil، Poison، Resilience و غیره.
- این محیط فقط محتوای قابل دریافت وب/HTML را می‌بیند و نمی‌تواند به‌طور تضمین‌شده با UI زنده، ورود حساب، افزودن کارت در پنل Deck یا ذخیره Deck تعامل کند. بنابراین سایت فعلاً مرجع شناخت UI/فیلترهاست، نه ابزار انجام خودکار ساخت Deck.

## 7) وضعیت فنی
- Rogue Mage بر پایه Unity و مسیر IL2CPP است؛ فایل‌های نصب در Audit شامل GameAssembly و global metadata بوده‌اند.
- داده XML و فهرست فایل‌ها پردازش شده‌اند.
- هنوز Map JSON، AssetBundle واقعی، prefabها، sprite atlasها و manifestهای نقشه تجزیه نشده‌اند.
- اسکریپت جمع‌آوری فایل‌ها در `scripts/Collect_RogueMage_MapAssets.ps1` آماده است. مسیر پیش‌فرض اسکریپت نمونه است و باید با مسیر واقعی نصب بازی تنظیم شود.
- هیچ DLL یا فایل اجرایی patch نشده؛ هیچ ادعایی درباره اجرای موفق کارت جدید، Mod Loader یا نقشه تازه نداریم.

## 8) مرحله بعدی — دقیقاً از اینجا ادامه بده
1. کاربر اسکریپت را روی Windows اجرا کند و ZIP فایل‌های Map/Adventure را تولید کند.
2. ZIP خروجی در Project بارگذاری شود؛ اگر محدودیت آپلود باقی بود، یک لینک دانلود عمومی مستقیم/قابل دسترسی یا چند بخش ZIP ارائه شود.
3. فایل `FTUX__FTUX_Adventure.json` و manifest/AssetBundleها بررسی شوند؛ گراف نقشه، نوع Nodeها، مرجع Encounter، Treasure، Event و Places of Power استخراج شود.
4. یک Adventure variant کوچک و جدا ساخته شود که فقط مسیر/چیدمان را تغییر دهد و از encounter familyهای موجود استفاده کند.
5. پیش از import صدها کارت، یک کارت آزمایشی کم‌ریسک از Online انتخاب و مسیر ثبت/بارگذاری/نمایش/اجرا تست شود.
6. پس از تأیید مسیر Runtime، Card Adapter و Registry، سپس Deck Builder validation و Online reward pool ساخته شوند.
7. AI enemy در آخر روی وضعیت‌های واقعی Battle API گسترش یابد و با سناریوهای تست اندازه‌گیری شود.

## 9) منابع ورودی ذخیره‌شده در ZIP
- `source/GWENT_Online_and_RogueMage_DataDefinitions.zip`
- `source/RogueMage_FileAudit.csv`
- `source/GWENT_Online_FileAudit.csv`
- `source/Initial_Online_vs_RogueMage_CardCatalog.csv`
- `data/GWENT_11_10_CardCatalog.csv`
- `data/Online_to_RogueMage_CardCompatibility.csv`
- `data/Online_NodeTypes_NotIn_RogueDefinitions.csv`
- `data/project_manifest.json`

## 10) اصل کار
**اول خواندن و نقشه‌برداری؛ بعد تست کوچک؛ سپس توسعه مرحله‌ای.** فایل اصلی بازی همیشه Backup می‌شود. هیچ تغییر مخرب یا overwrite مستقیم روی داده خام Online/Rogue انجام نمی‌شود. هر مرحله باید در `#Report_PreBuild.md` نسخه بعدی ثبت شود.
