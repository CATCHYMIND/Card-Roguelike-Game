# Project GWENT DLC — Rogue Mage Expansion

این پوشه محل توسعه فعال پروژه است. گزارش جاری در `#Report_PreBuild.md` قرار دارد.

## ساختار
- `RogueMage_MapSource/`: فایل‌های اصلی جمع‌آوری‌شده از StreamingAssets بازی؛ بدون تغییر.
- `Adventure_Analysis/`: خروجی‌های استخراج اولیه Flow و Registry.
- `#Project_Prebuild_v0.3/`: اسناد، کاتالوگ‌ها، ممیزی‌ها و داده‌های خام نسخه پیش‌ساخت؛ نگهداری به‌عنوان مرجع.

## اصل کار
داده خام Read-only؛ تغییرات در فایل‌های جدید و جدا؛ هر نتیجه باید میان «داده خام»، «استنباط»، «Runtime پشتیبانی‌شده» و «تست‌شده در بازی» تفکیک شود.


## Checkpoint v0.5
پنج UnityFS Bundle استخراج شده‌اند. رجیستری 67 Prefab از CAB مربوط به `prefabs/map` استخراج شده است. گزارش کامل در `#Report_PreBuild.md` و فایل‌های تحلیل در `Adventure_Analysis` قرار دارند.
