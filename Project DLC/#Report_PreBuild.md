#Report_PreBuild.md — Checkpoint v0.5

## وضعیت
در این checkpoint پنج UnityFS Bundle واقعی از MapSource با parser داخلی استخراج شدند. این کار از مرحله تشخیص Header عبور کرده و داده CAB و فایل‌های resource جانبی را از هر Bundle جدا کرده است. نسخه Unity در Header همه این Bundleها `2018.4.12f1` و نسخه فایل UnityFS برابر 6 است.

## Bundleهای استخراج‌شده
- `bundledassets/gui/prefabs/map` — یک CAB، 20,164 بایت؛ حاوی TextAsset با نام `PrefabMap`.
- `bundledassets/gui/prefabs/adventure` — CAB به حجم 4,749,540 بایت + فایل `.resS` به حجم 122,426,136 بایت.
- `bundledassets/adventure/mapvisuals` — CAB به حجم 7,606,436 بایت + `.resS` به حجم 13,434,880 بایت.
- `bundledassets/adventure/fogofwar` — CAB به حجم 18,336 بایت + `.resS` به حجم 1,114,112 بایت.
- `bundledassets/timeline_assets/transition_exploration_mapnode_directorwrapper` — CAB به حجم 281,156 بایت + `.resS` به حجم 743,664 بایت.

## یافته قطعی جدید
`PrefabMap` از CAB مربوط به `prefabs/map` استخراج و به JSON معتبر تبدیل شد. این registry شامل **67 Prefab** است. از جمله موارد Adventure: `UIAdventureExplorationPanel`, `UIAdventureVisualMapPanel`, `UIAdventureEventPanel`, `UIAdventureRunSetupPanel`, `UIAdventurePlaceOfPowerPanel`, `UIAdventureTreasureChestPanel`, `UIAdventureStoryboardPanel`, `UIAdventureMainMenuPanel` و پنل‌های Laboratory. همچنین Prefabهای Battle مانند `UIBattlePrefab`, `UIBattleIntroPanel`, `UIBattleOutcomePanel`, `UIMulliganPrefab` و `UIBattleCardPresentationPrefab` ثبت شده‌اند. فهرست کامل در `Adventure_Analysis/PrefabMap_Registry.csv` و JSON خام استخراج‌شده در `PrefabMap_Extracted.json` است.

این موضوع ثابت می‌کند که UI نقشه/Adventure در بازی از Prefabهای مشخصی مانند `UIAdventureVisualMapPanel` و `UIAdventureExplorationPanel` استفاده می‌کند؛ اما به‌تنهایی ساختار گراف Node/Edge نقشه یا ترتیب مسیرها را ثابت نمی‌کند.

## فایل‌های خروجی استخراج
- `Adventure_Analysis/UnityFS_Extracted/` شامل CAB و `.resS` استخراج‌شده از پنج Bundle بالاست.
- `UnityFS_Extracted_Assets.csv` فهرست nodeهای استخراج‌شده، اندازه و SHA256 را ثبت می‌کند.
- `UnityFS_Referenced_AssetPaths.csv` رشته‌های مسیر asset قابل شناسایی در CABها را فهرست می‌کند.
- `PrefabMap_Extracted.json` و `PrefabMap_Registry.csv` رجیستری 67 Prefab را نگه می‌دارند.

## محدودیت فعلی
استخراج CAB انجام شده، اما هنوز SerializedFile را با TypeTree کامل Unity بازسازی نکرده‌ایم؛ بنابراین hierarchy اجزای Prefab، PPtrها، MonoBehaviourها و مقادیر فیلدهای داخلی هنوز استخراج/تأیید نشده‌اند. در نتیجه فعلاً ادعای استخراج کامل Prefab یا نقشه Node/Edge نمی‌کنیم. مرحله بعدی: parse کردن SerializedFile و TypeTree با پشتیبانی Unity 2018.4، سپس تطبیق GUID/PPtrها و یافتن داده واقعی Map Nodeها.

## فایل‌های منبع
تمام فایل‌های اصلی `RogueMage_MapSource` از v0.4 دست‌نخورده نگه داشته شده‌اند. خروجی‌های استخراج‌شده فقط در `Project GWENT DLC/Adventure_Analysis` اضافه شده‌اند.
