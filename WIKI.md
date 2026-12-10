# Внутриигровая википедия

Программа «Википедия» (`ntwiki`) скачивается через NTNet Downloader и после установки не требует сети. Данные находятся в `tgui/packages/tgui/interfaces/wikiData.js`, интерфейс — в `NtosWiki.js`, программа — в `code/modules/modular_computers/file_system/programs/wiki.dm`.

## Как добавить статью

Добавьте объект `{ id, title, icon, content }` в `sections[].articles` нужной категории. `id` должен быть уникален во всей вики. `content` — доверенная статическая HTML-строка; `raw: true` включает вывод обычного текста. Не вставляйте HTML с сайта без проверки и очистки.

Для перехода к другой статье используйте `<a class='wiki-link' data-article='guide-chemistry'>Химия</a>`. Поиск уже индексирует название, идентификатор и содержимое. Для таблиц используйте `wiki-table`, для примечаний — `wiki-notice info`, `warning` или `danger`. Интерфейс сам добавляет прокрутку таблиц.

Практический гайд должен содержать условия применения, последовательность действий и диагностику частых ошибок. Проверяйте не только базовые определения, но и переопределения в модульных каталогах и фактические проверки в процедурах. Цены, выплаты и лимиты из настроек сервера лучше оставлять в динамической справке соответствующего устройства. Справочные статьи не создают новых норм КЗ или НРП.

## Источники КЗ и НРП

Дата обновления: 10 декабря 2026. Категории КЗ и НРП сверены с предоставленными Markdown-документами. Даты редакций взяты из самих документов:

| Документ | Редакция | SHA-256 исходного файла |
| --- | --- | --- |
| `ВМ Космический Закон (КЗ).md` | 02.05.2565 | `1818bf71de9fc474e3ff145c78a723a456638c25f8bec5278b7db849e7512376` |
| `Нормы рабочих процедур. (1).md` | 26.12.2565 | `2c501e25006cad12d0afaffb03b2f7d22312d85ebbae526b27592c288499fa91` |
| `Нормы рабочих процедур..md` | 26.12.2565 | `2c501e25006cad12d0afaffb03b2f7d22312d85ebbae526b27592c288499fa91` |

Оба файла НРП побайтово одинаковы. Перенесены полные формулировки статей, обязанностей должностей, политик и правовых процедур, включая ордера, назначение наказаний, УДО и суд. Политики антагонистов и призрачных ролей вынесены в отдельный раздел оглавления. Идентификаторы прежних статей сохранены.

Разметка преобразована в статический HTML: удалены пустые строки и столбцы таблиц, декоративные изображения профессий и служебные якоря экспорта; схема вертикали власти представлена текстовой таблицей. Общая таблица КЗ разделена на таблицу статей, тяжести и обозначений Z, чтобы не смешивать категории преступлений с видами наказаний. Внутренние ссылки ведут на статьи офлайн-вики. Гайды сохранены без изменения.

### Расхождения в исходных документах

Вики сохраняет формулировки каждого документа отдельно и явно отмечает противоречия. Самостоятельные изменения норм не вносились. Приоритет правоприменения из преамбулы НРП: решения ЦК → НРП уровня тревоги → НРП отделов → политики → Космический Закон.

| Расхождение | Где проверить во внутриигровой вики |
| --- | --- |
| КЗ и процедуры назначения наказания НРП указывают пороги 35/60 минут для пермабрига и пожизненного заключения; раздел видов наказания НРП — 60/90 минут | `law-rules`, `law-punish-detail`, `sop-law-sentencing`, `sop-law-punishments` |
| Таблицы врагов корпорации различаются составом и категориями | `law-enemies`, `sop-law-enemies` |
| Иерархия НРП дополнена Специалистом Синдиката по защите диска и Офицером СБ; полномочия офицера до 3XX противоречат ограничению устным выговором в разделе малых правонарушений | `law-authorized`, `sop-law-general`, `sop-law-sentencing`, `sop-law-punishments` |
| В таблице модификаторов КЗ есть О-7; таблица НРП заканчивается О-6, но пособничество описано ниже | `law-modifiers`, `sop-law-modifiers` |
| В медицинской таблице имплантов дополнительно указан гражданский Welding shield implant | `policy-15`, `policy-medical-implants` |
| Гамма упомянута только в памятке процедур, отдельного регламента нет | `alert-gamma`, `sop-sec-code-procedures` |

При следующих обновлениях сверяйте положения с исходным документом, включая исключения и таблицы. Не объединяйте расходящиеся нормы в новую формулировку без изменения самих источников.

Проверка обновления: синтаксис JavaScript, ESLint, сохранение прежних идентификаторов, все 242 внутренних перехода и структура 63 таблиц прошли проверку. Всего в вики 237 статей; 20 практических гайдов сохранены без изменения. Полную сборку TGUI проверить до конца не удалось: после преобразования 793 модулей esbuild завершился ошибкой Windows `Access is denied` при удалении своего временного файла. Повтор с отдельным каталогом `TEMP` дал ту же ошибку.

## Сверка гайдов с MoonWiki и сборкой

Дата проверки: 8 декабря 2026. Начальная страница: [Гайды для BlueMoon, редакция 3336](https://wiki.ss13-bluemoon.ru/index.php?oldid=3336). Статьи ниже написаны как краткие практические руководства; это не полный перенос внешней вики.

На момент проверки несколько ссылок каталога ведут на отсутствующие страницы. «Генетика» (редакция 4452) содержит только сообщение об отсутствии руководства; «Рецепты еды» (3605) — краткую подсказку о крафте, «Рецепты напитков» (4047) — ссылку на внешний справочник. Поэтому недостающие инструкции и примеры рецептов проверены по локальной реализации. Указанные ниже пути относятся к текущему репозиторию.

| Статьи | Материалы MoonWiki | Основные места проверки в сборке |
| --- | --- | --- |
| `guide-sm` | В каталоге руководство по суперматерии отсутствует | `code/modules/power/supermatter/supermatter.dm`: монитор, обработка газов, повреждения и деламинация |
| `guide-atmos` | В каталоге руководство по атмосферике отсутствует | `code/modules/atmospherics/machinery/components/`: `binary_devices/pump.dm`, `volume_pump.dm`, `trinary_devices/filter.dm`, `mixer.dm`; подписи портов и горячие клавиши проверены по реализации |
| `guide-construction` | [Строительство, 4336](https://wiki.ss13-bluemoon.ru/index.php?oldid=4336) | `code/game/machinery/constructable_frame.dm`, `code/game/machinery/computer/buildandrepair.dm` |
| `guide-solars` | В каталоге руководство по солнечным панелям отсутствует | `code/modules/power/solar.dm`: сборка, поиск сети, Auto и трекер, выработка и погодный множитель |
| `guide-telecomms` | [Телекоммуникации, 4041](https://wiki.ss13-bluemoon.ru/index.php?oldid=4041) | `code/game/machinery/telecomms/machine_interactions.dm`, `machines/receiver.dm`, `bus.dm`, `processor.dm`, `broadcaster.dm` |
| `guide-medical-basic`, `guide-wounds` | [Общая медицина, 4474](https://wiki.ss13-bluemoon.ru/index.php?oldid=4474) | `code/game/objects/items/devices/scanners.dm`, `code/modules/mob/living/blood.dm`, `code/modules/surgery/bone_mending.dm`, `code/modules/reagents/chemistry/reagents/medicine_reagents.dm` |
| `guide-surgery` | [Хирургия, 3838](https://wiki.ss13-bluemoon.ru/index.php?oldid=3838) | `code/modules/surgery/helpers.dm`, `surgery.dm`, `surgery_step.dm`: начало, одежда, боль, сознание, поверхность, инструмент, намеренный провал |
| `guide-resuscitation` | Общая медицина и хирургия | `code/game/objects/items/defib.dm`: `do_help`; `code/modules/reagents/chemistry/reagents/medicine_reagents.dm`: `cryoxadone/on_mob_life` |
| `guide-chemistry` | [Химия, 4470](https://wiki.ss13-bluemoon.ru/index.php?oldid=4470) | `code/modules/reagents/chemistry/recipes/medicine.dm`, `reagents/medicine_reagents.dm`, `machinery/chem_master.dm` |
| `guide-sec-procedure` | Существующие КЗ и НРП внутриигровой вики | Ссылки на `policy-7`, `policy-8`, `sop-sec-force`, `sop-brig-proc`, `law-rules`, `law-modifiers`; статья — памятка, без новых полномочий и наказаний |
| `guide-robotics` | [Робототехника, 4232](https://wiki.ss13-bluemoon.ru/index.php?oldid=4232); страница предупреждает о другой исходной сборке | `code/game/objects/items/robot/robot_parts.dm`, `robot_upgrades.dm`; `code/modules/mob/living/silicon/robot/robot_defense.dm`, `robot.dm` |
| `guide-xenobiology` | [Ксенобиология, 4382](https://wiki.ss13-bluemoon.ru/index.php?oldid=4382) | `code/modules/research/xenobiology/xenobio_camera.dm`, `xenobiology.dm`; `code/modules/reagents/chemistry/recipes/slime_extracts.dm` |
| `guide-economy`, `guide-contracts` | В каталоге руководства по снабжению и заказам отсутствуют | `modular_bluemoon/code/modules/economy/guide.dm`, `contracts/_contract.dm`; `code/modules/cargo/bounty_console.dm` |
| `guide-hydroponics` | В каталоге руководство по гидропонике отсутствует | `code/modules/hydroponics/hydroponics.dm`, `seed_extractor.dm` |
| `guide-cooking` | [Рецепты еды, 3605](https://wiki.ss13-bluemoon.ru/index.php?oldid=3605); обновлено 10 декабря 2026 под новую готовку | `code/modules/food_and_drinks/recipes/cooking.dm`, `recipes/tablecraft/recipes_burger.dm`, `recipes_egg.dm`, `recipes_soup.dm`, `recipes/food_mixtures.dm`, `food/cooking_preparation.dm`, `kitchen_machinery/oven.dm`, `griddle.dm`, `soup_pot.dm`, `deep_fryer.dm`; `modular_bluemoon/code/modules/food_and_drinks/recipes/tablecraft/recipes_tg_cuisine.dm` |
| `guide-drinks` | [Рецепты напитков, 4047](https://wiki.ss13-bluemoon.ru/index.php?oldid=4047) | `code/modules/food_and_drinks/recipes/drinks_recipes.dm`, `food_mixtures.dm` |

### Исправления по результатам сверки

Все восемь пунктов прежнего списка «Существенные расхождения и уточнения» учтены во внутриигровых статьях. Описание криоксадона в данных реагента также приведено к действующим условиям лечения. Механики и баланс сохранены; внешний сайт MoonWiki не изменялся.

| Пункт | Что исправлено | Где |
| --- | --- | --- |
| Консоль ксенобиологии | Указаны вместимость 10 слаймов, отсутствие лимита 64 на загрузку кубиков, дробные остатки запаса, выпуск всех сохранённых слаймов и переработка как погибших, так и бессознательных обезьян | `guide-xenobiology`; `xenobio_camera.dm`: `max_slimes`, `attackby`, `XenoTurfClickShift`, `XenoTurfClickCtrl`, `XenoMonkeyClickCtrl` |
| Серый экстракт | Указан точный рецепт: 5 ед. воды дают 3 ед. эпинефрина. Объяснено, что 1 ед. воды недостаточно, а следующие рецепты требуют нового экстракта или оставшихся использований усиленного | `guide-xenobiology`; `recipes/slime_extracts.dm`: `slimeinaprov` |
| Криоксадон | Гайд и описание реагента требуют сна и температуры тела ниже 273,15 K. Удалено старое указание 270 K из описания. Явно исключено лечение повреждений органов и мозга | `guide-resuscitation`; `reagents/medicine_reagents.dm`: `cryoxadone/description`, `cryoxadone/on_mob_life` |
| Хирургия | Объяснено влияние боли, обезболивания, сна и требования бодрствования. Полностью перечислены отдельные шаги сложного перелома: вправление, костный гель или хирургическая лента, затем прижигатель. Сохранено предупреждение о вреде провалов | `guide-surgery`, `guide-wounds`; `surgery.dm`, `surgery_step.dm`, `bone_mending.dm` |
| Медицинский сканер | Указано, что отчёт — снимок на момент обследования; открытие окна не обновляет показатели. Описаны новый скан, время обследования и Alt-клик вместо устаревшего переключения режимов | `guide-medical-basic`; `devices/scanners.dm`: `attack_self`, `AltClick`, `store_scan`, `ui_interact` |
| Дефибриллятор | Разделены обычные и боевые модели и особый режим Сектора H. Указаны пороги 180 Brute / Burn, требования к органам, опасность синтетической батареи и базовое окно 250 минут; отдельно пояснено, что срок не гарантирует возможность возвращения | `guide-resuscitation`; `defib.dm`: `do_help`, `tlimit`; `code/__DEFINES/misc.dm`: `DEFIB_TIME_LIMIT = 1500`, умножение на 100 даёт 150000 децисекунд, или 250 минут |
| Баунти и экономика | Явно указано, что бывшая консоль баунти открывает доску контрактов NT. Описаны выполнение и прогресс; текущие доли, налоги и сроки отнесены к динамической справке | `guide-contracts`, `guide-economy`; `bounty_console.dm`, `economy/contracts/_contract.dm`, `economy/guide.dm` |
| Химические и барные рецепты | Добавлен выход каждой порции в таблицах лекарств, напитков и пищевых реакций. Для Cuba Libre приведены оба этапа с объёмами и выходом. Катализаторы и нагрев угля указаны отдельно | `guide-chemistry`, `guide-drinks`, `guide-cooking`; `recipes/medicine.dm`, `drinks_recipes.dm`, `food_mixtures.dm` |

Статьи о блюспейс-добытчиках и приглашениях в смену существовали до этой сверки и сохранены без изменения содержания.

## Проверка изменений

Для правок текста проверьте синтаксис JavaScript, уникальность идентификаторов, существование целей `data-article`, корректность HTML и сборку TGUI. Новая статья должна открываться из оглавления и находиться поиском по её основным терминам. Проверьте таблицы в узком окне КПК, если меняете разметку или стили.
