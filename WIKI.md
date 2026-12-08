# Внутриигровая википедия

Программа «Википедия» (`ntwiki`) скачивается через NTNet Downloader и после установки не требует сети. Данные находятся в `tgui/packages/tgui/interfaces/wikiData.js`, интерфейс — в `NtosWiki.js`, программа — в `code/modules/modular_computers/file_system/programs/wiki.dm`.

## Как добавить статью

Добавьте объект `{ id, title, icon, content }` в `sections[].articles` нужной категории. `id` должен быть уникален во всей вики. `content` — доверенная статическая HTML-строка; `raw: true` включает вывод обычного текста. Не вставляйте HTML с сайта без проверки и очистки.

Для перехода к другой статье используйте `<a class='wiki-link' data-article='guide-chemistry'>Химия</a>`. Поиск уже индексирует название, идентификатор и содержимое. Для таблиц используйте `wiki-table`, для примечаний — `wiki-notice info`, `warning` или `danger`. Интерфейс сам добавляет прокрутку таблиц.

Практический гайд должен содержать условия применения, последовательность действий и диагностику частых ошибок. Проверяйте не только базовые определения, но и переопределения в модульных каталогах и фактические проверки в процедурах. Цены, выплаты и лимиты из настроек сервера лучше оставлять в динамической справке соответствующего устройства. Справочные статьи не создают новых норм КЗ или НРП.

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
| `guide-cooking` | [Рецепты еды, 3605](https://wiki.ss13-bluemoon.ru/index.php?oldid=3605) | `code/modules/food_and_drinks/recipes/tablecraft/recipes_burger.dm`, `recipes/food_mixtures.dm` |
| `guide-drinks` | [Рецепты напитков, 4047](https://wiki.ss13-bluemoon.ru/index.php?oldid=4047) | `code/modules/food_and_drinks/recipes/drinks_recipes.dm`, `food_mixtures.dm` |

### Существенные расхождения и уточнения

- Консоль ксенобиологии: в статье сайта указаны 5 слаймов; в локальном `max_slimes` — 10. Ограничение в 64 обезьяны из статьи не перенесено: у загрузки консоли нет такого условия. Ctrl-клик перерабатывает обезьян с ненулевым `stat`, поэтому возможна переработка и бессознательной обезьяны.
- Серый экстракт с водой: рецепт требует 5 единиц воды, результат — 3 единицы эпинефрина. Обобщение «для любой реакции достаточно 1 единицы» неверно.
- Криоксадон: фактическая проверка — температура тела ниже `T0C` и `IsSleeping()`. Описание реагента упоминает 270 K, но условие процедуры другое; гайд следует процедуре. Закомментированное лечение органов и мозга не представлено как действующая возможность.
- Хирургия: утверждение внешней страницы, что наркоз не даёт преимуществ, не соответствует локальным штрафам за боль и требованиям к сознанию. Учтены завершающий шаг прижигателем при лечении переломов и вред от провалов.
- Сканер: активация в руке открывает сохранённый отчёт, Alt-клик меняет способ отображения; для новой оценки состояния нужен новый скан.
- Дефибриллятор: ограничения 180 Brute / 180 Burn относятся к обычной модели; отдельные проверки для специальных моделей сохранены. Разряд в погибшего синтетика с установленной батареей опасен. Не перенесено универсальное короткое окно реанимации из других сборок.
- Баунти-консоль открывает `ContractBoard`. Гайды описывают актуальную систему контрактов, а не старую схему ручного получения награды за баунти. Зарплаты, налоги, доли выплат и сроки из конфигурации не зафиксированы числами в статическом тексте.
- Составные химические и барные рецепты указаны как пропорции готовых компонентов. Выход продукта не всегда равен сумме входов; отдельно указаны катализаторы и нагрев угля.

Статьи о блюспейс-добытчиках и приглашениях в смену существовали до этой сверки и сохранены без изменения содержания.

## Проверка изменений

Для правок текста проверьте синтаксис JavaScript, уникальность идентификаторов, существование целей `data-article`, корректность HTML и сборку TGUI. Новая статья должна открываться из оглавления и находиться поиском по её основным терминам. Проверьте таблицы в узком окне КПК, если меняете разметку или стили.
