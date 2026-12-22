# وضعیت جامع پروژه GWENT — برای ادامه در چت جدید

## هدف
ساخت Expansion تک‌نفره و محلی برای GWENT: Rogue Mage با استفاده از Adventure/Map و زیرساخت مبارزه Rogue Mage، و استفاده از کارت‌ها و قواعد Deck Building مرجع GWENT Online شاخه 11.10 (build marker ثبت‌شده: `111000`). منابع اصلی فقط‌خواندنی باقی می‌مانند؛ اتصال داده‌ها باید با Adapter/Mapping انجام شود.

## مسیر نصب بازی‌ها
- GWENT Online: `D:\Gamer\SteamLibrary\steamapps\common\GWENT The Witcher Card Game`
- GWENT Rogue Mage: `D:\Games !\GWENT - Rogue Mage`

هر دو نصب در Runtime Probe قبلی پیدا شدند و هر دو دارای `GameAssembly.dll`، `UnityPlayer.dll` و `global-metadata.dat` بودند.

## مسیرهای منبع محلی
- `G:\GWENT\Info\Project DLC\Adventure_Analysis`
- `G:\GWENT\Info\Project DLC\RogueMage_MapSource`
- `G:\GWENT\Info\#Project_Prebuild_v0.3`

## کارهای اثبات‌شده قبلی
### نصب و Adventure
- هر دو پوشه نصب محلی پیدا شدند.
- `RogueMage_Data\StreamingAssets\FTUX__FTUX_Adventure.json` با موفقیت Parse شد.
- کلیدهای سطح اول Adventure: `version`, `ux_flow_id`, `ux_flow_type`, `logic_version`, `starting_step`, `step_array`, `shared_feature_groups`, `shared_content_groups`.
- در Audit اولیه، منابع Adventure/Rogue Mage شامل `mapvisuals`, `fogofwar`, prefabهای adventure/map، sprite atlasها و timeline resource شناسایی شدند.
- GWENT Online در نصب محلی، Adventure JSON و پوشه `bundledassets\adventure` نداشت؛ این با نقش Online و Rogue Mage هم‌خوان است و نقص نصب تلقی نشده است.

### مقایسه داده کارت‌ها
- Initial comparison: 1652 ردیف.
- GWENT 11.10 card catalog: 1450 کارت واقعی.
- Online-to-Rogue compatibility matrix: 1450 ردیف.
- در بررسی قبلی، شناسه‌های مشترک واقعی 1264؛ Online-only برابر 186؛ Rogue-only برابر 195 گزارش شده‌اند.
- در اختلاف گسترده داده‌ها، 767 گراف مشترک تفاوت‌دار و 49 نوع Node Online خارج از تعاریف XML Rogue Mage گزارش شده‌اند. این شاخص‌های کلی‌اند و برای هر کارت باید ردیف مستقل آن بررسی شود.

### Card Adapter Selector v0.2.0
- Shared rows با متادیتای پایدار و ردیف کارت واقعی Online: 788.
- Compatible: 314؛ Adaptable: 471؛ Unsupported/needs review: 3؛ Rejected: 483.
- انتخاب معتبر: `Geralt of Rivia`, TemplateId `112103`, نوع `Unit`.
- 6 تست واحد موفق و 0 ناموفق.
- این مرحله فقط Join کاتالوگ‌ها و Canonical Metadata Adapter را اثبات کرد؛ نه بارگذاری در Unity یا اجرای Ability.

## کارت منتخب و اطلاعات معتبر آن
- شناسه: `112103`
- نام: `Geralt of Rivia`
- Type: `Unit`; Tier: `Gold`; Rarity: `Legendary`
- Faction معنایی: Neutral
- Online faction ID: `1`; Rogue Mage faction ID: `8` — باید با نگاشت معنایی مدیریت شوند، نه انتقال عددی مستقیم.
- Power: `3` در هر دو
- Provision: `10` در هر دو
- Ability ID: `112103` در هر دو
- Art ID: `1009`; Audio ID: `1005`
- TemplateDiff و AbilityGraphDiff برای ردیف منتخب `false` گزارش شده‌اند.
- متن Online: `Deploy: Destroy an enemy unit with {power} or more power.`
- Node references: `DestroyCardsNode`, `FilterCardListNode`, `FilterCardPowerNode`, `GetAbilityOwnerNode`, `GetCardsNode`, `GetOwnerOpponentPlayerIdNode`, `GetVarNode`, `PlayedTrigger`, `RequestCardTargetsNode`.
- مقدار واقعی `{power}`، اتصالات و ترتیب اجرای Graph، و معنای دقیق انتخاب هدف هنوز معلوم نیستند.

## Trace v0.2.0 — نتیجه اجرای واقعی کاربر
- سه Source Root پیدا شدند.
- 21 فایل متنی اسکن شدند.
- 8 تطبیق متنی پیدا شد؛ تطبیق‌ها عمدتاً از CSV کاتالوگ و Compatibility Matrix و تکراری بودند، نه تعریف کامل Ability.
- یک ZIP پیدا شد: `G:\GWENT\Info\Project DLC\Adventure_Analysis\UnityFS_Extracted\bundledassets\gui\prefabs\adventure\CAB-f76a916a128c8221f51b1559c4c3d0ef.zip`.
- آن ZIP یک ورودی داشت، صفر ورودی متنی شناخته‌شده و صفر match. احتمالاً ورودی یک فایل باینری/AssetBundle است؛ نسخه 0.2.0 نام و اندازه ورودی را ذخیره نکرد.
- اسکریپت بعد از اسکن و هنگام جمع‌بندی با `Argument types do not match` متوقف شد؛ به همین دلیل پوشه خروجی خالی ساخته شد.

## اصلاح نسخه جاری: Ability Trace v0.2.1
- علت فنی محتمل: Windows PowerShell 5.1 و عبور Generic List مستقیم به Pipeline/Sort-Object در مرحله جمع‌بندی.
- نسخه 0.2.1 قبل از Pipeline با `.ToArray()` فهرست‌ها را به آرایه عادی تبدیل می‌کند.
- قبل از ZIP کردن، فایل‌های JSON/TXT/CSV را می‌نویسد.
- در خطای fatal، `FATAL_ERROR.txt` در پوشه خروجی باقی می‌گذارد.
- نام و اندازه ورودی‌های هر ZIP را در Inventory ثبت می‌کند.
- ابزار همچنان فقط‌خواندنی است و AssetBundle باینری را Decode یا بازی را Patch نمی‌کند.

## اقدام بعدی — بدون تکرار تحقیقات قبلی
1. فقط نسخه 0.2.1 را اجرا کن.
2. ZIP خروجی را بررسی کن؛ به‌خصوص `ZIP_ARCHIVE_INVENTORY.csv` و ستون `entryNameSamples`.
3. اگر همان ورودی باینری/بدون پسوند بود، مسیر مناسب برای AssetBundle inspection فقط‌خواندنی انتخاب شود؛ کاتالوگ‌های CSV دوباره از اول تحلیل نشوند.
4. Ability Definition و graph واقعی را پیدا کن؛ سپس مقدار `{power}`، target rules و اتصال Nodeها را مستند کن.
5. بعد از استخراج semantics، یک harness مستقل برای رفتار Geralt بساز. این تست مستقل را با اجرای کارت در بازی اصلی اشتباه نگیریم.
6. فقط پس از اثبات مسیر رسمی/پشتیبانی‌شده بارگذاری، Integration در Runtime بررسی شود.

## محدودیت قطعی فعلی
هیچ‌کدام از مراحل زیر هنوز اثبات نشده‌اند: Unity runtime integration، بارگذاری Geralt در Rogue Mage، اجرای واقعی Ability، تکمیل Battle، یا بارگذاری AssetBundle تغییریافته. ادعای موفقیت در این موارد نکن تا تست واقعی انجام شود.
