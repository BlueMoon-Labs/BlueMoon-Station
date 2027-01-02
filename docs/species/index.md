# Указатель видов для миграции

Актуальный состав органов вынесен в [индекс схем](organ-layout-index.md): база и 84 производственных подтипа из DME, 48 владельцев карт и исключения регенерации. [Видовые каталоги и баланс](organ-catalogues.md) описывают настройки физических органов и автоген групп редактора. Скелеты используют единственный костномозговой носитель, креветка — отдельную схему ракообразного; таблица ниже сохраняет указатель типов, ID и этапов исходного аудита. [Матрица жизненного цикла](lifecycle.md) связывает семейства и проверки переходов.

[План работ и зависимости](roadmap.md) · [Журнал реализации](README.md) · [Контракты физиологии](physiology.md) · [Потребители мозга](brain-consumers.md) · [Эффекты видов](effects.md) · [Конечности и операции](limbs.md) · [Питание](physiology.md#body-power) · [Теплообмен и HUD](physiology.md#thermal) · [Сигналы сканера](physiology.md#medical-scan)

Срез рабочего дерева `refactor/species` от `32b8853d08`. Семантический обход потомков `/datum/species` дал 84 игровых и служебных типа с 83 начальными ID. Отдельно в таблицу включён тестовый `human/test_physiology`. За ID `golem` закреплён базовый вид. Служебный путь `golem/random` выбирает конечный материал до начала перехода и не попадает в реестр.

В таблице опущен префикс `/datum/species/`. «Вид» в столбце родителя означает сам `/datum/species`. Ссылка ведёт к определению начального ID, включая унаследованный ID. В других файлах могут быть дополнительные определения того же типа. Этап указывает основное место проверки семейства. Общие проверки R01–R09 применяются по используемым механизмам. Таблица не определяет доступность расы при старте. [Питание и носители](physiology.md#body-power) проверяются также в R07. У Android, Spectre, синтетического ящера и антропоморфа разъём находится в голове, у IPC и HK в груди. В этих схемах допускается [обычный ММИ](physiology.md#mmi) вместо штатного позитронного мозга. На каждом этапе проверяйте [сигналы конкретного тела](physiology.md#body-signals), включая снятие подписок при смене вида, пересадке и удалении. Для каждого семейства учитывайте [дополнения от квирков](physiology.md#quirk-organs) поверх штатной схемы и [владение действиями](effects.md) при смене вида.

В [схеме предметов](physiology.md#body-power) IPC и HK используют основной разъём ячейки, синтетические ящер и антропоморф получают заполненный дополнительный разъём, Android и Spectre начинают с пустым. Подключённое радио определяет доступ к панели и ключам независимо от типа получателя. [Желе](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm) привязывает `recover_jelly` к частичной замене восстановления крови. Возможности трансплантата проверяются на текущем владельце.

Общие проверки включают [отказ смены схемы и перестановку кистей](limbs.md#layout-change), [повторный вход при выдаче органов](effects.md#сигналы-тела), [опрос сканером](physiology.md#medical-scan) и [реанимацию](physiology.md#resuscitation). Дополнительные руки и резервный накопитель используются в CI. Состав игровых видов этими сценариями не расширяется.

| Тип | Родитель | ID и исходник | Этап |
| --- | --- | --- | --- |
| `abductor` | Вид | [`abductor`](../../code/modules/mob/living/carbon/human/species_types/abductor.dm) | [R17](roadmap.md#r17) |
| `android` | Вид | [`android`](../../code/modules/mob/living/carbon/human/species_types/android.dm) | [R15](roadmap.md#r15) |
| `arachnid` | Вид | [`arachnid`](../../code/modules/mob/living/carbon/human/species_types/arachnid.dm) | [R10](roadmap.md#r10) |
| `corporate` | Вид | [`agent`](../../code/modules/mob/living/carbon/human/species_types/corporate.dm) | [R17](roadmap.md#r17) |
| `diona` | Вид | [`diona`](../../modular_bluemoon/diona/code/diona_species.dm) | [R12](roadmap.md#r12) |
| `diona/pod` | `diona` | [`diomorph`](../../modular_bluemoon/diona/code/diona_species.dm) | [R12](roadmap.md#r12) |
| `dwarf` | Вид | [`dwarf`](../../code/modules/mob/living/carbon/human/species_types/dwarves.dm) | [R10](roadmap.md#r10) |
| `ethereal` | Вид | [`ethereal`](../../code/modules/mob/living/carbon/human/species_types/ethereal.dm) | [R14](roadmap.md#r14), [обмен зарядом](physiology.md#bioelectricity), [свечение](physiology.md#radiation) |
| `fly` | Вид | [`fly`](../../code/modules/mob/living/carbon/human/species_types/flypeople.dm) | [R10](roadmap.md#r10) |
| `golem` | Вид | [`golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/adamantine` | `golem` | [`adamantine golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/alloy` | `golem` | [`alloy golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/bananium` | `golem` | [`bananium golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/bluespace` | `golem` | [`bluespace golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/bone` | `golem` | [`bone golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/bronze` | `golem` | [`bronze golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/cardboard` | `golem` | [`cardboard golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/clockwork` | `golem` | [`clockwork golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/clockwork/no_scrap` | `golem/clockwork` | [`clockwork golem servant`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/cloth` | `golem` | [`cloth golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/diamond` | `golem` | [`diamond golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/durathread` | `golem` | [`durathread golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/glass` | `golem` | [`glass golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/gold` | `golem` | [`gold golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/leather` | `golem` | [`leather golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/plasma` | `golem` | [`plasma golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/plasteel` | `golem` | [`plasteel golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/plastic` | `golem` | [`plastic golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/plastitanium` | `golem` | [`plastitanium golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/random` | `golem` | [Выбор материала](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/runic` | `golem` | [`runic golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/sand` | `golem` | [`sand golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/silver` | `golem` | [`silver golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/titanium` | `golem` | [`titanium golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/uranium` | `golem` | [`uranium golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `golem/wood` | `golem` | [`wood golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm) | [R14](roadmap.md#r14) |
| `human` | Вид | [`human`](../../code/modules/mob/living/carbon/human/species_types/humans.dm) | [R10](roadmap.md#r10) |
| `human/felinid` | `human` | [`felinid`](../../code/modules/mob/living/carbon/human/species_types/felinid.dm) | [R10](roadmap.md#r10) |
| `human/test_physiology` | `human` | [`test_physiology`](../../code/modules/unit_tests/species_physiology.dm) | [R01](roadmap.md#r01) |
| `insect` | Вид | [`insect`](../../code/modules/mob/living/carbon/human/species_types/bugmen.dm) | [R10](roadmap.md#r10) |
| `insect/undead` | `insect` | [`undead_insect`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/zombies2.dm) | [R13](roadmap.md#r13) |
| `ipc` | Вид | [`ipc`](../../code/modules/mob/living/carbon/human/species_types/ipc.dm) | [R07](roadmap.md#r07) |
| `ipc/hk` | `ipc` | [`hk_droid`](../../modular_bluemoon/code/modules/hk_droids/species.dm) | [R07](roadmap.md#r07) |
| `ipc/hk/hk47` | `ipc/hk` | [`hk_droid_47`](../../modular_bluemoon/code/modules/hk_droids/species.dm) | [R07](roadmap.md#r07) |
| `ipc/hk/hk50` | `ipc/hk` | [`hk_droid_50`](../../modular_bluemoon/code/modules/hk_droids/species.dm) | [R07](roadmap.md#r07) |
| `ipc/hk/hk51` | `ipc/hk` | [`hk_droid_51`](../../modular_bluemoon/code/modules/hk_droids/species.dm) | [R07](roadmap.md#r07) |
| `jelly` | Вид | [`jelly`](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm) | [R11](roadmap.md#r11) |
| `jelly/luminescent` | `jelly` | [`slimelumi`](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm) | [R11](roadmap.md#r11), [свечение](physiology.md#radiation) |
| `jelly/roundstartslime` | `jelly` | [`slimeperson`](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm) | [R11](roadmap.md#r11) |
| `jelly/slime` | `jelly` | [`slime`](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm) | [R11](roadmap.md#r11) |
| `jelly/stargazer` | `jelly` | [`stargazer`](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm) | [R11](roadmap.md#r11) |
| `krokodil_addict` | Вид | [`goofzombies`](../../code/modules/mob/living/carbon/human/species_types/zombies.dm) | [R13](roadmap.md#r13) |
| `lizard` | Вид | [`lizard`](../../code/modules/mob/living/carbon/human/species_types/lizardpeople.dm) | [R10](roadmap.md#r10) |
| `lizard/ashwalker` | `lizard` | [`ashlizard`](../../code/modules/mob/living/carbon/human/species_types/lizardpeople.dm) | [R17](roadmap.md#r17) |
| `lizard/ashwalker/eastern` | `lizard/ashwalker` | [`ashlizard_east`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/ashwalker.dm) | [R17](roadmap.md#r17) |
| `lizard/ashwalker/western` | `lizard/ashwalker` | [`ashlizard_west`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/ashwalker.dm) | [R17](roadmap.md#r17) |
| `lizard/undead` | `lizard` | [`ghoul_lizard`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/zombies2.dm) | [R13](roadmap.md#r13) |
| `mammal` | Вид | [`mammal`](../../code/modules/mob/living/carbon/human/species_types/anthropomorph.dm) | [R10](roadmap.md#r10) |
| `mammal/shadekin` | `mammal` | [`shadekin`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/shadekin.dm) | [R17](roadmap.md#r17) |
| `mammal/synthetic` | `mammal` | [`mammal_synthetic`](../../code/modules/mob/living/carbon/human/species_types/anthropomorph.dm) | [R15](roadmap.md#r15) |
| `mammal/teshari` | `mammal` | [`teshari`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/teshari.dm) | [R10](roadmap.md#r10) |
| `mammal/undead` | `mammal` | [`undead_mammal`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/zombies2.dm) | [R13](roadmap.md#r13) |
| `mammal/vox` | `mammal` | [`vox`](../../modular_bluemoon/kovac_shitcode/code/vox.dm) | [R10](roadmap.md#r10) |
| `mammal/xenochimera` | `mammal` | [`xenochimera`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/xenochimera.dm) | [R17](roadmap.md#r17) |
| `mush` | Вид | [`mush`](../../code/modules/mob/living/carbon/human/species_types/mushpeople.dm) | [R12](roadmap.md#r12) |
| `nucleation` | Вид | [`nucleation`](../../modular_bluemoon/krashly/code/modules/mobs/carbon/nucleation/code/nucleation.dm) | [R14](roadmap.md#r14), [свечение](physiology.md#radiation) |
| `plasmaman` | Вид, среда и экипировка через сигналы | [`plasmaman`](../../code/modules/mob/living/carbon/human/species_types/plasmamen.dm) | [R14](roadmap.md#r14), [контракт](physiology.md#plasmaman) |
| `pod` | Вид | [`pod`](../../code/modules/mob/living/carbon/human/species_types/podpeople.dm) | [R12](roadmap.md#r12) |
| `pod/pseudo_weak` | `pod` | [`podweak`](../../code/modules/mob/living/carbon/human/species_types/podpeople.dm) | [R12](roadmap.md#r12) |
| `mammal/protean` | `mammal` | [`protean`](../../code/modules/mod/protean/protean_species.dm) | [R16](roadmap.md#r16) |
| `shadow` | Вид | [`shadow`](../../code/modules/mob/living/carbon/human/species_types/shadowpeople.dm) | [R17](roadmap.md#r17) |
| `shadow/nightmare` | `shadow` | [`nightmare`](../../code/modules/mob/living/carbon/human/species_types/shadowpeople.dm) | [R17](roadmap.md#r17) |
| `shrimp` | Вид | [`shrimp`](../../modular_bluemoon/fishing/code/shrimp_boat.dm) | [R10](roadmap.md#r10) |
| `skeleton` | Вид | [`skeleton`](../../code/modules/mob/living/carbon/human/species_types/skeletons.dm) | [R13](roadmap.md#r13) |
| `skeleton/space` | `skeleton` | [`spaceskeleton`](../../code/modules/mob/living/carbon/human/species_types/skeletons.dm) | [R13](roadmap.md#r13) |
| `spectrebot` | Вид | [`spectre_bot`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/spectrebot.dm) | [R15](roadmap.md#r15) |
| `synth` | Вид | [`synth`](../../code/modules/mob/living/carbon/human/species_types/synths.dm) | [R15](roadmap.md#r15) |
| `synth/military` | `synth` | [`military_synth`](../../code/modules/mob/living/carbon/human/species_types/synths.dm) | [R15](roadmap.md#r15) |
| `synthliz` | Вид | [`synthliz`](../../code/modules/mob/living/carbon/human/species_types/synthliz.dm) | [R15](roadmap.md#r15) |
| `vampire` | Вид | [`vampire`](../../code/modules/mob/living/carbon/human/species_types/vampire.dm) | [R13](roadmap.md#r13) |
| `vampire/roundstart` | `vampire` | [`vampire_roundstart`](../../code/modules/mob/living/carbon/human/species_types/vampire.dm) | [R13](roadmap.md#r13) |
| `xeno` | Вид | [`xeno`](../../code/modules/mob/living/carbon/human/species_types/xeno.dm) | [R17](roadmap.md#r17) |
| `zombie` | Вид | [`zombie`](../../code/modules/mob/living/carbon/human/species_types/zombies.dm) | [R13](roadmap.md#r13) |
| `zombie/infectious` | `zombie` | [`memezombies`](../../code/modules/mob/living/carbon/human/species_types/zombies.dm) | [R13](roadmap.md#r13) |
| `zombie/notspaceproof` | `zombie` | [`notspaceproofzombie`](../../code/modules/mob/living/carbon/human/species_types/zombies.dm) | [R13](roadmap.md#r13) |

## Как обновить указатель

1. Получить все семантические подтипы `/datum/species` через `dm_find_subtypes` с полем `id`, областью `effective` и переходом по страницам до конца одной ревизии. Проверить полноту результата и ошибки разбора. Родителя брать из `parentType`. Например, у `protean` родитель `mammal`.
2. Сравнить начальные значения с [реестром](../../code/modules/mob/living/carbon/human/species.dm) и [проверкой ID](../../code/modules/unit_tests/species_registry.dm). Отделить условно включаемые тестовые типы. Для новых исключений описать, как вид создаётся, сохраняется и загружается.
3. Для нового семейства указать этап, зависимости, отличия от родителя и проверку обратного перехода. Проверить пути с учётом регистра и связанные модульные определения.

## Проверка формы тела R09

Виды с выбором ног, тавры и наги используют [общие события формы](limbs.md#форма-конечностей-и-одежда). Вокс определяет доступность хвоста и его цвет. HK управляет светом глаз вне отрисовки. Маскировка синта делегирует запросы слоёв экземпляру выбранного облика. [Журнал проверок](README.md) разделяет сценарии CI и сравнение в клиенте.

## Варианты нежити R13

Общие реакции `mammal/undead`, `lizard/undead` и `insect/undead` подключаются через [сигналы формы и установленные органы](physiology.md#undead-life). `zombie/infectious` добавляет собственный орган Romerol и блокирует утомление сигналом. `zombie/notspaceproof` сохраняет сезонную доступность и ограничения среды. `krokodil_addict` использует внешний вид и язык зомби без свойств заразной формы.

У [вампира](physiology.md#organ-readouts) обычный и стартовый варианты различаются возможностью превращения. `skeleton/space` закрыт для старта даже на Хэллоуин. [Гибрид xeno](../../modular_bluemoon/code/modules/mob/living/carbon/human/species/xeno.dm) получает железу слабой смолы. Касты `/mob/living/carbon/alien` живут вне реестра видов и пользуются теми же [контрактами органов](physiology.md#xeno-organs).
