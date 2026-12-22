# راهنمای نوع کارت‌ها و مکانیک‌های GWENT 11.10

این راهنما بر اساس `Templates.xml` و Tooltipهای نسخه آنلاین موجود در بسته کاربر تهیه شده است. هدف آن، تبدیل نام کارت‌ها و کلیدواژه‌ها به یک مدل قابل استفاده برای Deck Builder، پاداش‌های نقشه و AI دشمنان است.

## ۱. نوع اصلی کارت با برچسب/زیرنوع فرق دارد

در داده‌های نسخه آنلاین پنج مقدار اصلی Type دیده می‌شود:

| نوع اصلی | معنی در بازی | رفتار کلی |
|---|---|---|
| Unit | واحد رزمی | روی ردیف قرار می‌گیرد و Power دارد؛ اثرش می‌تواند Deploy، Trigger، Order و غیره باشد. |
| Special | کارت اثر فوری | معمولاً یک اثر را اجرا می‌کند و مثل Unit روی برد نمی‌ماند؛ ممکن است Spell، Tactic، Alchemy، Organic، Warfare، Crime و برچسب‌های دیگر داشته باشد. |
| Artifact | اثر ماندگار/شیء | معمولاً روی برد باقی می‌ماند و ممکن است Order، Resilience، Deploy یا منطق ویژه داشته باشد. |
| Leader | توانایی رهبر | در Deck Builder جدا انتخاب می‌شود؛ با کارت‌های اصلی ۲۵تایی یکی نیست و Provision اضافه می‌کند. |
| Stratagem | تمهید آغازین | اسلات جدا دارد؛ در GWENT آنلاین برای بازیکنی که شروع‌کننده است روی برد قرار می‌گیرد. |

**نکته:** `Location` و `Scenario` نوع اصلی جداگانه نیستند؛ هر دو در داده کارت‌های این نسخه زیرمجموعه/خانواده‌ای از Artifact هستند.

## ۲. Location — مکان

Location یک Artifact است. الگوی متداول آن شامل Resilience، یک اثر Deploy که چیزی را Spawn می‌کند، و یک Order قابل فعال‌سازی است. این باعث می‌شود Location نه یک Special یک‌بارمصرف باشد و نه Unit دارای Power.

نمونه‌های واقعی از کاتالوگ 11.10:

- **Gorthur Gvaed** — کارت 202793، Nilfgaard، 8 Provision. با Deploy یکی از Viper Witcherها را Spawn و بازی می‌کند؛ با Order کارتی از Graveyard حریف را به بالای Deck او منتقل می‌کند.
- **Baccalà** — کارت 203239، Nilfgaard، 13 Provision. با Deploy دو واحد Imperial Fleet و Imperial Marine را کنار خود Spawn می‌کند؛ Order چند واحد متحد را Boost کرده و جای آن‌ها را عوض می‌کند.
- **Chapter of Wizards** — کارت 203049، Northern Realms، 13 Provision. با Deploy کارت Runeword را Spawn و بازی می‌کند؛ Order یک نسخه پایه از آخرین Mage برنزی متحد را Spawn می‌کند.
- **Land of a Thousand Fables** — کارت 202193، Neutral، 10 Provision. با Deploy یک Special از Deck بازی می‌کند؛ با Order یک Special دست را به Unit تصادفی هم‌هزینه از همان Faction تبدیل می‌کند.

برای سیستم ما، Location باید در فیلتر و سازگاری به‌عنوان `Artifact + Location` شناخته شود؛ نه `Special`.

## ۳. Scenario — سناریو

Scenario هم Artifact است، اما به‌جای یک اثر ساده، یک زنجیره پیشرفت دارد:

- Prologue: اثر ورود اولیه.
- Chapter 1 و Chapter 2: فصل‌هایی که با شرط پیشرفت فعال می‌شوند.
- شرط Progress معمولاً به بازی‌کردن کارت/کلیدواژه/گونه مشخصی وابسته است.

نمونه‌های واقعی:

- **Masquerade Ball** — کارت 202544، Nilfgaard، 14 Provision. با بازی‌کردن Aristocrat روی سمت خود پیشرفت می‌کند؛ Prologue یک Thirsty Dame می‌سازد و فصل‌ها Fangs of the Empire را وارد بازی می‌کنند.
- **Haunt** — کارت 202526، Monsters، 14 Provision. با بازی‌کردن Unit دارای Deathwish پیشرفت می‌کند؛ در فصل‌ها Desert Banshee، Barghest و Nightwraith را وارد بازی می‌کند.
- **Ragh Nar Roog** — کارت 113101، Neutral، 13 Provision. با بازی‌کردن Unit طلایی پیشرفت می‌کند؛ ابتدا Cataclysm روی ردیف‌های دشمن می‌سازد، سپس Damage و Clear Skies اجرا می‌کند.

پس Scenario را نباید مثل یک Special فوری یا Location معمولی اجرا کنیم. برایش یک state/counter و chapter progression لازم است. اگر موتور Rogue Mage همین خانواده را پشتیبانی نکند، این بخش باید در لایه سازگاری پیاده‌سازی شود.

## ۴. Special و برچسب‌هایش

Special یک نوع اصلی است، اما برچسب‌های مختلف رفتار یا هم‌افزایی آن را مشخص می‌کنند. نمونه: `Royal Decree` (کارت 200154، Neutral، 9 Provision) یک Special است که Unit را از Deck بازی می‌کند. در مقابل Location/Scenarioها Artifactاند و ممکن است چند نوبت روی برد بمانند.

بنابراین AI نباید فقط به `CardType` نگاه کند؛ باید Tooltip، AbilityId، Category و Semantic Tags را هم بخواند.

## ۵. Leader و Stratagem در Deck Builder

- Leader Ability جدا از کارت‌های ۲۵تایی انتخاب می‌شود و به سقف Provision اضافه می‌کند.
- Stratagem هم اسلات جدا دارد؛ در قواعد آنلاین معمولاً یک عدد برای هر Deck انتخاب می‌شود و فقط در وضعیت شروع‌کننده روی برد قرار می‌گیرد.
- Rogue Mage تک‌نفره الزاماً coin/first-player آنلاین را عیناً ندارد. بنابراین اتصال Stratagem به شروع نبرد را بعد از بررسی Battle flow تعیین می‌کنیم؛ در دیتابیس نوع و کارت آن را از همین ابتدا جدا نگه می‌داریم.

## ۶. اثر این شناخت روی AI

برای تصمیم‌گیری درست، AI باید دست‌کم این مفاهیم را از هم جدا کند:

1. Unit/Engine: ارزش زنده‌ماندن، رشد تدریجی و حفاظت.
2. Removal/Control: ارزش هدف بر اساس تهدید و engine بودن.
3. Special: اثر فوری و هزینه فرصت.
4. Artifact/Location: دوام، Orderهای باقی‌مانده و ارزش هدف.
5. Scenario: شمارش پیشرفت، فصل بعدی و بهترین زمان فعال‌سازی.
6. Synergy tags: Faction، Race/Category، Keyword، Special tags و شرط‌های Deck.
7. Spawn/Play/Summon: تفاوت ایجاد کارت، بازی‌کردن کارت و فراخوانی از Deck/Graveyard.

AI را بر پایه همین معناها تقویت می‌کنیم؛ نه با تغییر Power یا Provision کارت‌ها.


## نکته تکمیلی برای پیاده‌سازی Expansion
نوع اصلی کارت (Type)، برچسب/Keyword، زیرنوع معنایی (مانند Location/Scenario) و رفتار اجرایی Ability چهار مفهوم جدا هستند. هر کدام باید در Card Registry ستون مستقل داشته باشند. Deck Builder، Reward Pool و Enemy AI نباید صرفاً از نام نمایشی کارت تصمیم‌گیری کنند؛ باید Template type، faction، tags، ability graph و وضعیت runtime compatibility را بخوانند.
