# Implementation Backlog — Prebuild v0.3

| ID | Task | وضعیت | معیار تکمیل |
|---|---|---|---|
| DATA-01 | قفل‌کردن Online 11.10 build `111000` به‌عنوان baseline | Done | manifest و ورودی خام ذخیره شده |
| DATA-02 | Card Registry و کاتالوگ Online | Done | کارت‌ها با ID/type/faction/tier/rarity/power/provision/ability ثبت شده‌اند |
| DATA-03 | ماتریس سازگاری Online ↔ Rogue | Done (تحلیل داده) | اختلاف Template/Ability/Node ثبت شده؛ Runtime هنوز تست نشده |
| DATA-04 | مدل Type/Tag شامل Location و Scenario | Done (مدل مفهومی) | Location/Scenario به‌عنوان رفتارهای Artifact تفکیک شده‌اند |
| MAP-01 | دریافت Map JSON و Adventure bundles | Next | ZIP واقعی از نصب محلی دریافت شود |
| MAP-02 | استخراج schema و route graph | Pending | nodeها و edgeها و resource refs مستند شود |
| GAME-01 | اثبات یک کارت Online در Runtime Rogue | Pending | load/display/deck/battle بدون crash و خطای Node |
| DECK-01 | مدل Deck validator | Pending | 25/13/copy/provision/faction/leader/stratagem تست‌پذیر |
| DECK-02 | Deck Builder UI | Pending | افزودن/حذف/فیلتر/ذخیره/بارگذاری و پنل خلاصه |
| CARD-01 | Online card reward pool | Pending | پاداش‌های قابل اجرا از registry انتخاب شوند |
| AI-01 | ارزیابی بهتر حرکت دشمن | Pending | تست سناریو ثابت، انتخاب بهتر و قابل توضیح |
| MAP-03 | Adventure variant کوچک | Pending | نسخه مجزا از گراف، بدون دستکاری محتوای اصلی |
| BOSS-01 | ارزیابی Boss tier مستقل | Deferred | فقط اگر پس از نسخه اول کم‌هزینه باشد |
