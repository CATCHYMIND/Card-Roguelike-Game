# چک‌پوینت اجرای Trace v0.2.0

تاریخ گزارش کاربر: 2026-12-22، حدود 07:22

## نتیجه اجرای واقعی
- هر سه Source Root پیدا شدند.
- 21 فایل متنی اسکن شدند.
- 8 تطبیق متنی پیدا شد؛ عمدتاً از کاتالوگ و ماتریس سازگاری و شامل تکرار متن همان رکورد در فایل‌های مختلف.
- آرشیو زیر پیدا شد:
  `G:\GWENT\Info\Project DLC\Adventure_Analysis\UnityFS_Extracted\bundledassets\gui\prefabs\adventure\CAB-f76a916a128c8221f51b1559c4c3d0ef.zip`
- آرشیو یک ورودی داشت، صفر ورودی متنی شناخته‌شده و صفر تطبیق.
- سپس اسکریپت با `Argument types do not match` متوقف شد و گزارش‌ها نوشته نشدند.

## علت توقف
کد نسخه 0.2.0 فهرست‌های Generic List را مستقیماً وارد pipeline مرتب‌سازی/فیلتر می‌کرد. Windows PowerShell 5.1 در این مسیر خطای binder می‌دهد. خطا در مرحله جمع‌بندی بعد از اسکن آرشیو رخ داده، نه در نصب بازی و نه در داده‌های کارت.

## یافته‌های تأییدشده از قبل
کارت `112103 — Geralt of Rivia` در هر سه کاتالوگ/ماتریس با ID مشترک دیده شده است:
- Online text: `Deploy: Destroy an enemy unit with {power} or more power.`
- Node references: `DestroyCardsNode`, `FilterCardListNode`, `FilterCardPowerNode`, `GetAbilityOwnerNode`, `GetCardsNode`, `GetOwnerOpponentPlayerIdNode`, `GetVarNode`, `PlayedTrigger`, `RequestCardTargetsNode`.
- اختلاف ثبت‌شده Template/Ability Graph/Node declaration برای همین ردیف گزارش نشده است.
- مقدار واقعی `{power}` و ترتیب اتصال Nodeها هنوز استخراج نشده است.

## وضعیت
این نتیجه فقط مدرک داده‌ای/متنی است. نه Unity Runtime، نه Battle و نه اجرای واقعی Ability آزمایش نشده‌اند.
