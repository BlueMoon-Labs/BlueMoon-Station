# Индекс штатной анатомии

[Каталоги и баланс](organ-catalogues.md) · [Контракты физиологии](physiology.md) · [Виды и ID](index.md)

Статический срез рабочего дерева `refactor/species` поверх `b940ccc427d` после специализации органов големов, креветки и автономных форм: 85 производственных объявлений из `tgstation.dme`, включая базовый вид, и 48 владельцев дерева. Семантическая сверка DM MCP подтвердила 84 производственных потомка; отдельный `human/test_physiology` и не подключённый старый SPLURT Vox в индекс не включены. Его исходник также переведён на дерево без включения в сборку.

`organ_layout` задаёт физическую часть → вложенные зоны доступа → роли с описаниями `/datum/organ_socket`. Органы, носители сознания и предметные разъёмы объявляются в одном поле. Индекс вида вычисляется автоматически; физические экземпляры и их состояние принадлежат телу. Полное переопределение заменяет унаследованное дерево целиком.

Предыдущая сверка с сохранёнными снимками охватила 85 объявлений и 393 записи в 47 перенесённых схемах. Текущий индекс содержит 382 сокета в 48 схемах владельцев. Креветка получила восемь собственных органов; големы — физическое ядро и минеральные сенсоры. У Jelly, големов, Nucleation, насекомых, мух, арахнидов, дион, подлюдей и грибных форм исключён аппендикс, включая отдельную схему насекомого-нежити. У Android, Synth и Abductor удалён желудочный слот, химический обмен выполняет собственный процессор. Это статическое сравнение исходников; оно не подтверждает исполнение игровых сценариев.

В таблицах опущены префиксы `/datum/species/` и `ORGAN_SLOT_`. Число сокетов включает пустые предметные разъёмы. Сторонние трансплантаты и индивидуальные дополнения квирков не входят в штатное дерево. Отсутствие зарядника справа в стартовом дереве не запрещает установить перенастроенный отвёрткой кабель в подходящее гнездо правой руки.

Големные ядро, зрительная и слуховая решётки, артикулятор, химическая матрица и узел усвоения имеют `ORGAN_NO_SPOIL`; бронзовый слух, сплавной канал и костная речь сохраняют свои особые свойства. Эти минеральные детали не получают `ORGAN_SYNTHETIC` и синтетическую уязвимость к ЭМИ. Отказ, извлечение и возвращение ядра сохраняют общий контракт физического носителя личности.

У креветки все восемь позиций видовые. Ганглии отображаются в анатомии, но выбор другого носителя в редакторе закрыт: это органический мозг, а специальная группа мозга предназначена для предметных ММИ-сокетов. Химический процессор Android работает отдельно от уже существующего разъёма батареи; у Synth нет нового батарейного разъёма. Пища не превращается этими процессорами в энергию. Новые сценарии CI зарегистрированы, игровая сборка и их исполнение для этого дополнения ещё не выполнялись.

## Все объявления и владельцы

| Тип | Владелец дерева | Всего сокетов | Органов | Носителей | Предметных |
| --- | --- | ---: | ---: | ---: | ---: |
| [`Базовый вид`](../../code/modules/mob/living/carbon/human/species.dm#L15) | [`Базовый вид`](#layout-base) | 9 | 9 | 0 | 0 |
| [`abductor`](../../code/modules/mob/living/carbon/human/species_types/abductor.dm#L1) | [`abductor`](#layout-abductor) | 5 | 5 | 0 | 0 |
| [`android`](../../code/modules/mob/living/carbon/human/species_types/android.dm#L1) | [`android`](#layout-android) | 6 | 4 | 1 | 1 |
| [`arachnid`](../../code/modules/mob/living/carbon/human/species_types/arachnid.dm#L5) | [`arachnid`](#layout-arachnid) | 9 | 9 | 0 | 0 |
| [`corporate`](../../code/modules/mob/living/carbon/human/species_types/corporate.dm#L1) | [`corporate`](#layout-corporate) | 7 | 7 | 0 | 0 |
| [`diona`](../../modular_bluemoon/diona/code/diona_species.dm#L18) | [`diona`](#layout-diona) | 7 | 7 | 0 | 0 |
| [`diona/pod`](../../modular_bluemoon/diona/code/diona_species.dm#L226) | [`diona`](#layout-diona) | 7 | 7 | 0 | 0 |
| [`dwarf`](../../code/modules/mob/living/carbon/human/species_types/dwarves.dm#L5) | [`dwarf`](#layout-dwarf) | 10 | 10 | 0 | 0 |
| [`ethereal`](../../code/modules/mob/living/carbon/human/species_types/ethereal.dm#L3) | [`ethereal`](#layout-ethereal) | 8 | 8 | 0 | 0 |
| [`fly`](../../code/game/machinery/limbgrower.dm#L512) | [`fly`](#layout-fly) | 8 | 8 | 0 | 0 |
| [`golem`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L6) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/adamantine`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L89) | [`golem/adamantine`](#layout-golem-adamantine) | 8 | 8 | 0 | 0 |
| [`golem/alloy`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L249) | [`golem/alloy`](#layout-golem-alloy) | 7 | 7 | 0 | 0 |
| [`golem/bananium`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L504) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/bluespace`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L401) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/bone`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L1043) | [`golem/bone`](#layout-golem-bone) | 7 | 7 | 0 | 0 |
| [`golem/bronze`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L879) | [`golem/bronze`](#layout-golem-bronze) | 7 | 7 | 0 | 0 |
| [`golem/cardboard`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L965) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/clockwork`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L621) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/clockwork/no_scrap`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L667) | [`golem/clockwork/no_scrap`](#layout-golem-clockwork-no_scrap) | 5 | 5 | 0 | 0 |
| [`golem/cloth`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L695) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/diamond`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L173) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/durathread`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L1028) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/glass`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L367) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/gold`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L184) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/leather`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L1016) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/plasma`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L118) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/plasteel`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L208) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/plastic`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L866) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/plastitanium`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L237) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/random`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L71) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/runic`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L583) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/sand`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L326) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/silver`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L196) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/titanium`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L225) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/uranium`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L302) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`golem/wood`](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L281) | [`golem`](#layout-golem) | 7 | 7 | 0 | 0 |
| [`human`](../../code/game/machinery/limbgrower.dm#L496) | [`Базовый вид`](#layout-base) | 9 | 9 | 0 | 0 |
| [`human/felinid`](../../code/modules/mob/living/carbon/human/species_types/felinid.dm#L2) | [`human/felinid`](#layout-human-felinid) | 10 | 10 | 0 | 0 |
| [`insect`](../../code/game/machinery/limbgrower.dm#L508) | [`insect`](#layout-insect) | 8 | 8 | 0 | 0 |
| [`insect/undead`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/zombies2.dm#L62) | [`insect/undead`](#layout-insect-undead) | 8 | 8 | 0 | 0 |
| [`ipc`](../../code/modules/mob/living/carbon/human/species_types/ipc.dm#L458) | [`ipc`](#layout-ipc) | 10 | 8 | 1 | 1 |
| [`ipc/hk`](../../modular_bluemoon/code/modules/hk_droids/body_render.dm#L1) | [`ipc/hk`](#layout-ipc-hk) | 10 | 8 | 1 | 1 |
| [`ipc/hk/hk47`](../../modular_bluemoon/code/modules/hk_droids/species.dm#L158) | [`ipc/hk`](#layout-ipc-hk) | 10 | 8 | 1 | 1 |
| [`ipc/hk/hk50`](../../modular_bluemoon/code/modules/hk_droids/species.dm#L166) | [`ipc/hk`](#layout-ipc-hk) | 10 | 8 | 1 | 1 |
| [`ipc/hk/hk51`](../../modular_bluemoon/code/modules/hk_droids/hk51_droid.dm#L1) | [`ipc/hk`](#layout-ipc-hk) | 10 | 8 | 1 | 1 |
| [`jelly`](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm#L1) | [`jelly`](#layout-jelly) | 7 | 7 | 0 | 0 |
| [`jelly/luminescent`](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm#L628) | [`jelly/luminescent`](#layout-jelly-luminescent) | 8 | 7 | 0 | 1 |
| [`jelly/roundstartslime`](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm#L578) | [`jelly/roundstartslime`](#layout-jelly-roundstartslime) | 7 | 7 | 0 | 0 |
| [`jelly/slime`](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm#L240) | [`jelly`](#layout-jelly) | 7 | 7 | 0 | 0 |
| [`jelly/stargazer`](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm#L878) | [`jelly`](#layout-jelly) | 7 | 7 | 0 | 0 |
| [`krokodil_addict`](../../code/modules/mob/living/carbon/human/species_types/zombies.dm#L125) | [`krokodil_addict`](#layout-krokodil_addict) | 9 | 9 | 0 | 0 |
| [`lizard`](../../code/game/machinery/limbgrower.dm#L500) | [`lizard`](#layout-lizard) | 10 | 10 | 0 | 0 |
| [`lizard/ashwalker`](../../code/modules/mob/living/carbon/human/species_types/lizardpeople.dm#L75) | [`lizard/ashwalker`](#layout-lizard-ashwalker) | 10 | 10 | 0 | 0 |
| [`lizard/ashwalker/eastern`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/ashwalker.dm#L1) | [`lizard/ashwalker`](#layout-lizard-ashwalker) | 10 | 10 | 0 | 0 |
| [`lizard/ashwalker/western`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/ashwalker.dm#L7) | [`lizard/ashwalker`](#layout-lizard-ashwalker) | 10 | 10 | 0 | 0 |
| [`lizard/undead`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/zombies2.dm#L106) | [`lizard/undead`](#layout-lizard-undead) | 10 | 10 | 0 | 0 |
| [`mammal`](../../code/game/machinery/limbgrower.dm#L504) | [`Базовый вид`](#layout-base) | 9 | 9 | 0 | 0 |
| [`mammal/protean`](../../code/modules/mod/protean/protean_species.dm#L1) | [`mammal/protean`](#layout-mammal-protean) | 8 | 8 | 0 | 0 |
| [`mammal/shadekin`](../../modular_splurt/code/game/machinery/limbgrower.dm#L9) | [`Базовый вид`](#layout-base) | 9 | 9 | 0 | 0 |
| [`mammal/synthetic`](../../code/modules/mob/living/carbon/human/species_types/anthropomorph.dm#L29) | [`mammal/synthetic`](#layout-mammal-synthetic) | 11 | 9 | 1 | 1 |
| [`mammal/teshari`](../../modular_splurt/code/game/machinery/limbgrower.dm#L13) | [`mammal/teshari`](#layout-mammal-teshari) | 9 | 9 | 0 | 0 |
| [`mammal/undead`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/zombies2.dm#L14) | [`mammal/undead`](#layout-mammal-undead) | 9 | 9 | 0 | 0 |
| [`mammal/vox`](../../modular_bluemoon/kovac_shitcode/code/vox.dm#L89) | [`mammal/vox`](#layout-mammal-vox) | 8 | 8 | 0 | 0 |
| [`mammal/xenochimera`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/xenochimera.dm#L3) | [`mammal/xenochimera`](#layout-mammal-xenochimera) | 9 | 9 | 0 | 0 |
| [`mush`](../../code/modules/mob/living/carbon/human/species_types/mushpeople.dm#L1) | [`mush`](#layout-mush) | 7 | 7 | 0 | 0 |
| [`nucleation`](../../modular_bluemoon/krashly/code/modules/mobs/carbon/nucleation/code/nucleation.dm#L49) | [`nucleation`](#layout-nucleation) | 7 | 7 | 0 | 0 |
| [`plasmaman`](../../code/game/machinery/limbgrower.dm#L516) | [`plasmaman`](#layout-plasmaman) | 7 | 7 | 0 | 0 |
| [`pod`](../../code/modules/mob/living/carbon/human/species_types/podpeople.dm#L1) | [`pod`](#layout-pod) | 8 | 8 | 0 | 0 |
| [`pod/pseudo_weak`](../../code/modules/mob/living/carbon/human/species_types/podpeople.dm#L74) | [`pod`](#layout-pod) | 8 | 8 | 0 | 0 |
| [`shadow`](../../code/modules/mob/living/carbon/human/species_types/shadowpeople.dm#L3) | [`shadow`](#layout-shadow) | 7 | 7 | 0 | 0 |
| [`shadow/nightmare`](../../code/modules/mob/living/carbon/human/species_types/shadowpeople.dm#L45) | [`shadow/nightmare`](#layout-shadow-nightmare) | 7 | 7 | 0 | 0 |
| [`shrimp`](../../modular_bluemoon/fishing/code/shrimp_boat.dm#L206) | [`shrimp`](#layout-shrimp) | 8 | 8 | 0 | 0 |
| [`skeleton`](../../code/modules/mob/living/carbon/human/species_types/skeletons.dm#L1) | [`skeleton`](#layout-skeleton) | 1 | 1 | 0 | 0 |
| [`skeleton/space`](../../code/modules/mob/living/carbon/human/species_types/skeletons.dm#L41) | [`skeleton`](#layout-skeleton) | 1 | 1 | 0 | 0 |
| [`spectrebot`](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/spectrebot.dm#L1) | [`spectrebot`](#layout-spectrebot) | 10 | 8 | 1 | 1 |
| [`synth`](../../code/modules/mob/living/carbon/human/species_types/synths.dm#L1) | [`synth`](#layout-synth) | 6 | 6 | 0 | 0 |
| [`synth/military`](../../code/modules/mob/living/carbon/human/species_types/synths.dm#L42) | [`synth`](#layout-synth) | 6 | 6 | 0 | 0 |
| [`synthliz`](../../code/modules/mob/living/carbon/human/species_types/synthliz.dm#L1) | [`synthliz`](#layout-synthliz) | 11 | 9 | 1 | 1 |
| [`vampire`](../../code/modules/mob/living/carbon/human/species_types/vampire.dm#L1) | [`vampire`](#layout-vampire) | 7 | 7 | 0 | 0 |
| [`vampire/roundstart`](../../code/modules/mob/living/carbon/human/species_types/vampire.dm#L36) | [`vampire`](#layout-vampire) | 7 | 7 | 0 | 0 |
| [`xeno`](../../code/game/machinery/limbgrower.dm#L520) | [`xeno`](#layout-xeno) | 10 | 10 | 0 | 0 |
| [`zombie`](../../code/modules/mob/living/carbon/human/species_types/zombies.dm#L3) | [`zombie`](#layout-zombie) | 7 | 7 | 0 | 0 |
| [`zombie/infectious`](../../code/modules/mob/living/carbon/human/species_types/zombies.dm#L50) | [`zombie/infectious`](#layout-zombie-infectious) | 8 | 8 | 0 | 0 |
| [`zombie/notspaceproof`](../../code/modules/mob/living/carbon/human/species_types/zombies.dm#L39) | [`zombie`](#layout-zombie) | 7 | 7 | 0 | 0 |

## Деревья владельцев

Адрес состоит из постоянного ID физического места и точной хирургической зоны. Глаза и рот принадлежат голове, пах — торсу. `regenerates = FALSE` хранится в самом описании сокета. Совместимая смена модели сохраняет извлечённый модуль извлечённым. Последний столбец показывает объявленный флаг сокета, а не обещание медицинского отрастания: обычное лечение дополнительно исключает мозг, аппендикс и отсутствующие жизненно важные органы. Оно не создаёт нового носителя личности.

<a id="layout-base"></a>

### `Базовый вид`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species.dm#L242)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |

<a id="layout-abductor"></a>

### `abductor`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/abductor.dm#L13)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/abductor` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/chemical_processor` | Да |

<a id="layout-android"></a>

### `android`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/android.dm#L16)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/robot` | Да |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Носитель | `/obj/item/mmi/posibrain` | Нет |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/chemical_processor/synthetic` | Да |
| `POWER_CELL` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Предмет | Пустой разъём<br>`/datum/component/organ_socket/cell` | Нет |

<a id="layout-arachnid"></a>

### `arachnid`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/arachnid.dm#L26)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/night_vision/arachnid` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/arachnid` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/insect` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/arachnid` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/insect` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/insect` | Да |
| `SPINNERET` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/spinneret` | Нет |

<a id="layout-corporate"></a>

### `corporate`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/corporate.dm#L25)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |

<a id="layout-diona"></a>

### `diona`

[Исходник дерева](../../modular_bluemoon/diona/code/diona_species.dm#L74)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain/diona` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/diona` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/diona` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/diona` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/pod` | Да |

<a id="layout-dwarf"></a>

### `dwarf`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/dwarves.dm#L27)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/dwarf` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |
| `DWARF_GLAND` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/dwarfgland` | Нет |

<a id="layout-ethereal"></a>

### `ethereal`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/ethereal.dm#L31)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/ethereal` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/ethereal` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/ethereal` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/ethereal` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/ethereal` | Да |

<a id="layout-fly"></a>

### `fly`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/flypeople.dm#L18)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/fly` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/insect` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/tracheal` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/fly` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/fly` | Да |

<a id="layout-golem"></a>

### `golem`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L31)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain/golem` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/golem` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/golem` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/golem` | Да |
| `ADAMANTINE_RESONATOR` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/adamantine_resonator` | Нет |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/golem` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/golem` | Да |

<a id="layout-golem-adamantine"></a>

### `golem/adamantine`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L99)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain/golem` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/golem` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/golem` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/golem` | Да |
| `VOICE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/vocal_cords/adamantine` | Нет |
| `ADAMANTINE_RESONATOR` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/adamantine_resonator` | Нет |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/golem` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/golem` | Да |

<a id="layout-golem-alloy"></a>

### `golem/alloy`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L259)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain/golem` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/golem` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/golem` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/abductor/golem` | Да |
| `ADAMANTINE_RESONATOR` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/adamantine_resonator` | Нет |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/golem` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/golem` | Да |

<a id="layout-golem-bone"></a>

### `golem/bone`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L1060)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain/golem` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/golem` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/golem` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/bone` | Да |
| `ADAMANTINE_RESONATOR` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/adamantine_resonator` | Нет |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/golem` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/golem` | Да |

<a id="layout-golem-bronze"></a>

### `golem/bronze`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L888)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain/golem` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/golem` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/bronze/golem` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/golem` | Да |
| `ADAMANTINE_RESONATOR` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/adamantine_resonator` | Нет |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/golem` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/golem` | Да |

<a id="layout-golem-clockwork-no_scrap"></a>

### `golem/clockwork/no_scrap`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/golems.dm#L682)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain/golem` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/golem` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/golem` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/golem` | Да |
| `ADAMANTINE_RESONATOR` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/adamantine_resonator` | Нет |

<a id="layout-human-felinid"></a>

### `human/felinid`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/felinid.dm#L20)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/cat` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/feline` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |
| `TAIL` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/tail/cat` | Да |

<a id="layout-insect"></a>

### `insect`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/bugmen.dm#L32)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/insect` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/tracheal` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/insect` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/insect` | Да |

<a id="layout-insect-undead"></a>

### `insect/undead`

[Исходник дерева](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/zombies2.dm#L63)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/decayed` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/zombie` | Да |
| `ZOMBIE` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/infection/undead/insect` | Нет |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/decayed_heart` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/insect` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/insect` | Да |

<a id="layout-ipc"></a>

### `ipc`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/ipc.dm#L473)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/ipc` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/ipc` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/robot/ipc` | Да |
| `SYNTH_RADIO` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/synthetic_radio` | Нет |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/ipc` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/ipc` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/ipc` | Да |
| `BRAIN` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Носитель | `/obj/item/mmi/posibrain` | Нет |
| `POWER_CELL` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Предмет | `/obj/item/stock_parts/cell/super`<br>`/datum/component/organ_socket/cell/equipped/main` | Нет |
| `LEFT_ARM_AUG` | `BODY_ZONE_L_ARM` | `BODY_ZONE_L_ARM` | Орган | `/obj/item/organ/cyberimp/arm/power_cord` | Нет |

<a id="layout-ipc-hk"></a>

### `ipc/hk`

[Исходник дерева](../../modular_bluemoon/code/modules/hk_droids/species.dm#L16)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/ipc/hk` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/ipc` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/robot/ipc/hk` | Да |
| `SYNTH_RADIO` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/synthetic_radio` | Нет |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/ipc` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/ipc` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/ipc` | Да |
| `BRAIN` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Носитель | `/obj/item/mmi/posibrain` | Нет |
| `POWER_CELL` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Предмет | `/obj/item/stock_parts/cell/super`<br>`/datum/component/organ_socket/cell/equipped/main` | Нет |
| `LEFT_ARM_AUG` | `BODY_ZONE_L_ARM` | `BODY_ZONE_L_ARM` | Орган | `/obj/item/organ/cyberimp/arm/power_cord` | Нет |

<a id="layout-jelly"></a>

### `jelly`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm#L45)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/brain/slime` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/slime` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/slime` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/slime` | Да |
| `EYES` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/eyes/jelly` | Да |
| `EARS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/ears/jelly` | Да |
| `TONGUE` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/tongue/jelly` | Да |

<a id="layout-jelly-luminescent"></a>

### `jelly/luminescent`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm#L632)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/brain/slime` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/slime` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/slime` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/slime` | Да |
| `EYES` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/eyes/jelly` | Да |
| `EARS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/ears/jelly` | Да |
| `TONGUE` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/tongue/jelly` | Да |
| `SLIME_EXTRACT` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Предмет | Пустой разъём<br>`/datum/component/organ_socket/slime_extract` | Нет |

<a id="layout-jelly-roundstartslime"></a>

### `jelly/roundstartslime`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/jellypeople.dm#L597)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/brain/slime` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/slime` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/slime` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/slime` | Да |
| `EYES` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/eyes/roundstartslime` | Да |
| `EARS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/ears/jelly` | Да |
| `TONGUE` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/tongue/jelly` | Да |

<a id="layout-krokodil_addict"></a>

### `krokodil_addict`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/zombies.dm#L133)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/zombie` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |

<a id="layout-lizard"></a>

### `lizard`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/lizardpeople.dm#L37)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/lizard` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/lizard` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/lizard` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/lizard` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/lizard` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |
| `TAIL` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/tail/lizard` | Да |

<a id="layout-lizard-ashwalker"></a>

### `lizard/ashwalker`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/lizardpeople.dm#L85)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/night_vision` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/lizard` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/lizard` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/ashwalker` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/lizard` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/lizard` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |
| `TAIL` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/tail/lizard` | Да |

<a id="layout-lizard-undead"></a>

### `lizard/undead`

[Исходник дерева](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/zombies2.dm#L107)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/zombie` | Да |
| `ZOMBIE` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/infection/undead/lizard` | Нет |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/decayed_heart` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/lizard` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/lizard` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |
| `TAIL` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/tail/lizard` | Да |

<a id="layout-mammal-protean"></a>

### `mammal/protean`

[Исходник дерева](../../code/modules/mod/protean/protean_species.dm#L19)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/protean` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/protean` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/cybernetic/protean` | Да |
| `SYNTH_RADIO` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/synthetic_radio` | Нет |
| `BRAIN` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/brain/protean` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/protean` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/protean` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/protean` | Да |

<a id="layout-mammal-synthetic"></a>

### `mammal/synthetic`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/anthropomorph.dm#L50)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/ipc` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/ipc` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/robot/ipc` | Да |
| `SYNTH_RADIO` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/synthetic_radio` | Нет |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Носитель | `/obj/item/mmi/posibrain` | Нет |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/ipc` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/ipc` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/ipc` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/ipc` | Да |
| `POWER_CELL` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Предмет | `/obj/item/stock_parts/cell/super`<br>`/datum/component/organ_socket/cell/equipped` | Нет |
| `LEFT_ARM_AUG` | `BODY_ZONE_L_ARM` | `BODY_ZONE_L_ARM` | Орган | `/obj/item/organ/cyberimp/arm/power_cord` | Нет |

<a id="layout-mammal-teshari"></a>

### `mammal/teshari`

[Исходник дерева](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/teshari.dm#L64)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/teshari` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/teshari` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |

<a id="layout-mammal-undead"></a>

### `mammal/undead`

[Исходник дерева](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/zombies2.dm#L15)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/zombie` | Да |
| `ZOMBIE` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/infection/undead/mammal` | Нет |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/decayed_heart` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |

<a id="layout-mammal-vox"></a>

### `mammal/vox`

[Исходник дерева](../../modular_bluemoon/kovac_shitcode/code/vox.dm#L123)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain/vox` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/vox` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/heart/vox` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/vox` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/vox` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/vox` | Да |

<a id="layout-mammal-xenochimera"></a>

### `mammal/xenochimera`

[Исходник дерева](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/xenochimera.dm#L13)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/night_vision/chimera` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |

<a id="layout-mush"></a>

### `mush`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/mushpeople.dm#L31)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/night_vision/mushroom` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/mushroom` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/mushroom` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/mushroom` | Да |

<a id="layout-nucleation"></a>

### `nucleation`

[Исходник дерева](../../modular_bluemoon/krashly/code/modules/mobs/carbon/nucleation/code/nucleation.dm#L77)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain/crystal` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/luminescent_crystal` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/crystal` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/crystal` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/strange_crystal` | Нет |

<a id="layout-plasmaman"></a>

### `plasmaman`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/plasmamen.dm#L40)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/bone/plasmaman` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/plasmaman` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/plasmaman` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/plasmaman` | Да |

<a id="layout-pod"></a>

### `pod`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/podpeople.dm#L27)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/pod` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/pod` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/pod` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/pod` | Да |

<a id="layout-shadow"></a>

### `shadow`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/shadowpeople.dm#L21)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/night_vision` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |

<a id="layout-shadow-nightmare"></a>

### `shadow/nightmare`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/shadowpeople.dm#L57)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain/nightmare` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/night_vision/nightmare` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/nightmare` | Нет |

<a id="layout-shrimp"></a>

### `shrimp`

[Исходник дерева](../../modular_bluemoon/fishing/code/shrimp_boat.dm#L217)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain/shrimp` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/shrimp` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/shrimp` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/shrimp` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/shrimp` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/shrimp` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/shrimp` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/shrimp` | Да |

<a id="layout-skeleton"></a>

### `skeleton`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/skeletons.dm#L23)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain/bone_marrow` | Да |

<a id="layout-spectrebot"></a>

### `spectrebot`

[Исходник дерева](../../modular_splurt/code/modules/mob/living/carbon/human/species_types/spectrebot.dm#L17)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/spectre` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/ipc` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/robot/ipc` | Да |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Носитель | `/obj/item/mmi/posibrain` | Нет |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/ipc` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/ipc` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/ipc` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/ipc` | Да |
| `POWER_CELL` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Предмет | Пустой разъём<br>`/datum/component/organ_socket/cell` | Нет |
| `LEFT_ARM_AUG` | `BODY_ZONE_L_ARM` | `BODY_ZONE_L_ARM` | Орган | `/obj/item/organ/cyberimp/arm/power_cord` | Нет |

<a id="layout-synth"></a>

### `synth`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/synths.dm#L17)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/chemical_processor/synthetic` | Да |

<a id="layout-synthliz"></a>

### `synthliz`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/synthliz.dm#L28)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/ipc` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears/ipc` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/robot/ipc` | Да |
| `SYNTH_RADIO` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/synthetic_radio` | Нет |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Носитель | `/obj/item/mmi/posibrain` | Нет |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/ipc` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs/ipc` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver/ipc` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach/ipc` | Да |
| `POWER_CELL` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Предмет | `/obj/item/stock_parts/cell/super`<br>`/datum/component/organ_socket/cell/equipped` | Нет |
| `LEFT_ARM_AUG` | `BODY_ZONE_L_ARM` | `BODY_ZONE_L_ARM` | Орган | `/obj/item/organ/cyberimp/arm/power_cord` | Нет |

<a id="layout-vampire"></a>

### `vampire`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/vampire.dm#L19)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/vampire` | Да |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart/vampire` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |

<a id="layout-xeno"></a>

### `xeno`

[Исходник дерева](../../modular_bluemoon/code/modules/mob/living/carbon/human/species/xeno.dm#L14)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/night_vision/hybrids` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue` | Да |
| `RESIN_SPINNER` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/alien/resinspinner/hybrids` | Нет |
| `HEART` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/heart` | Да |
| `LUNGS` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/lungs` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |

<a id="layout-zombie"></a>

### `zombie`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/zombies.dm#L14)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/zombie` | Да |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |

<a id="layout-zombie-infectious"></a>

### `zombie/infectious`

[Исходник дерева](../../code/modules/mob/living/carbon/human/species_types/zombies.dm#L62)

| Роль | Физическое место | Зона доступа | Вид сокета | Штатный предмет | Флаг regenerates |
| --- | --- | --- | --- | --- | --- |
| `BRAIN` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/brain` | Да |
| `EYES` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_EYES` | Орган | `/obj/item/organ/eyes/night_vision/zombie` | Да |
| `EARS` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/ears` | Да |
| `TONGUE` | `BODY_ZONE_HEAD` | `BODY_ZONE_PRECISE_MOUTH` | Орган | `/obj/item/organ/tongue/zombie` | Да |
| `ZOMBIE` | `BODY_ZONE_HEAD` | `BODY_ZONE_HEAD` | Орган | `/obj/item/organ/infection/romerol` | Нет |
| `LIVER` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/liver` | Да |
| `STOMACH` | `BODY_ZONE_CHEST` | `BODY_ZONE_CHEST` | Орган | `/obj/item/organ/stomach` | Да |
| `APPENDIX` | `BODY_ZONE_CHEST` | `BODY_ZONE_PRECISE_GROIN` | Орган | `/obj/item/organ/appendix` | Да |
