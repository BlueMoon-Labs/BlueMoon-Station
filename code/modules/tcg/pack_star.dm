/datum/tcg_card/pack_star
	pack = 'icons/obj/tcg/pack_star.dmi'

/datum/tcg_card/pack_star/golem
	name = "Adamantine Golem"
	desc = "Адамантиновый голем, невосприимчивый к магии и способный координировать действия других големов, обладает огромной силой в бою."
	rules = "Holy. Taunt."
	icon_state = "golem"

	mana_cost = 4
	attack = 4
	health = 5

	faction = "Unique"
	rarity = "Rare"
	card_type = "Unit"

/obj/item/tcg_card/special/golem
	datum_type = /datum/tcg_card/pack_star/golem

/datum/tcg_card/pack_star/xenomaid
	name = "Lusty Xenomorph Maid"
	desc = "Просто похотливая служанка-ксеноморф, здесь не на что смотреть."
	rules = "Blocker. Each turn, gain -1/-1."
	icon_state = "xenomaid"

	mana_cost = 3
	attack = 6
	health = 6

	faction = "Unique"
	rarity = "Epic"
	card_type = "Unit"

/obj/item/tcg_card/special/xenomaid
	datum_type = /datum/tcg_card/pack_star/xenomaid

/datum/tcg_card/pack_star/morph
	name = "Morph"
	desc = "Отвратительная, пульсирующая куча плоти, которая может имитировать все, что видит."
	rules = "On summon: Copy stats of an opponent's card."
	icon_state = "morph"

	mana_cost = 4
	attack = 0
	health = 1

	faction = "Unique"
	rarity = "Common"
	card_type = "Unit"

/obj/item/tcg_card/special/morph
	datum_type = /datum/tcg_card/pack_star/morph

/datum/tcg_card/pack_star/demonic_miner
	name = "Demonic Miner"
	desc = "Душа чрезвычайно подготовленного шахтера, сошедшего с ума или одержимого здешними демоническими силами, в любом случае ужасный враг."
	rules = "Each turn: Deal 1 damage to all the creatures on the field."
	icon_state = "demonic_miner"

	mana_cost = 7
	attack = 4
	health = 5

	faction = "Unique"
	rarity = "Rare"
	card_type = "Unit"

/obj/item/tcg_card/special/demonic_miner
	datum_type = /datum/tcg_card/pack_star/demonic_miner

/datum/tcg_card/pack_star/wendigo
	name = "Wendigo"
	desc = "Мифологическое легендарное существо-людоед, вы, вероятно, этого не переживете."
	rules = ""
	icon_state = "wendigo"

	mana_cost = 6
	attack = 5
	health = 3

	faction = "Unique"
	rarity = "Common"
	card_type = "Unit"

/obj/item/tcg_card/special/wendigo
	datum_type = /datum/tcg_card/pack_star/wendigo

/datum/tcg_card/pack_star/honk
	name = "H.O.N.K. Mech"
	desc = "Этот экзокостюм, созданный \"Tyranny of Honk, INC\", спроектирован как тяжелая клоунская опора. Используется для распространения веселья и радости жизни. ГУДОК!"
	rules = "Taunt."
	icon_state = "honk"

	mana_cost = 8
	attack = 6
	health = 8

	faction = "Unique"
	rarity = "Epic"
	card_type = "Unit"

/obj/item/tcg_card/special/honk
	datum_type = /datum/tcg_card/pack_star/honk

/datum/tcg_card/pack_star/ratvar
	name = "Clockwork Slab"
	desc = "Связь между механическими слугами и Небесным Реликтом. Он содержит информацию, декламирует Священные Писания и является самым важным инструментом Слуги."
	rules = "Equipped unit gains Clockwork and can't attack units with Holy."
	icon_state = "ratvar"

	mana_cost = 2
	attack = 3
	health = 0

	faction = "Unique"
	rarity = "Common"
	card_type = "Equipment"

/obj/item/tcg_card/special/ratvar
	datum_type = /datum/tcg_card/pack_star/ratvar

/datum/tcg_card/pack_star/hierophant
	name = "Hierophant Club"
	desc = "Странная технология этой большой дубинки позволяет совершать почти магические подвиги. Раньше он тебя бил, но теперь ты можешь задавать ритм."
	rules = "Give equipped unit First Strike."
	icon_state = "hierophant"

	mana_cost = 4
	attack = 2
	health = 0

	faction = "Unique"
	rarity = "Rare"
	card_type = "Equipment"

/obj/item/tcg_card/special/hierophant
	datum_type = /datum/tcg_card/pack_star/hierophant

/datum/tcg_card/pack_star/abductor
	name = "Alien Gland"
	desc = "Вызывающий тошноту кусок извивающейся плоти и металла. Эти вещи часто находят после того, как людей похитили серокожие инопланетяне."
	rules = "Each turn: Flip a coin. If heads, unit gain +1/+1. If tails, unit gains -2/-1."
	icon_state = "abductor"

	mana_cost = 2
	attack = 0
	health = 0

	faction = "Unique"
	rarity = "Common"
	card_type = "Equipment"

/obj/item/tcg_card/special/abductor
	datum_type = /datum/tcg_card/pack_star/abductor

/datum/tcg_card/pack_star/space_carp
	name = "Space Carp"
	desc = "Неудачный эксперимент с оружием, похожий на свирепое существо с клыками, напоминающее рыбу."
	rules = ""
	icon_state = "space_carp"

	mana_cost = 1
	attack = 2
	health = 1

	faction = "Unique"
	rarity = "Common"
	card_type = "Unit"

/obj/item/tcg_card/special/space_carp
	datum_type = /datum/tcg_card/pack_star/space_carp

/datum/tcg_card/pack_star/spess_pirate
	name = "Space Pirate"
	desc = "Космический Пират делает все, что хочет, потому что он свободен. К сожалению, Space Rum не бесплатен."
	rules = "On summon: Draw 2 cards. If there are no spells, discard them."
	icon_state = "spess_pirate"

	mana_cost = 4
	attack = 3
	health = 2

	faction = "Unique"
	rarity = "Rare"
	card_type = "Unit"

/obj/item/tcg_card/special/spess_pirate
	datum_type = /datum/tcg_card/pack_star/spess_pirate

/datum/tcg_card/pack_star/gondola
	name = "Gondola"
	desc = "Гондола — бесшумный ходок. Не имея рук, он воплощает даосский принцип у-вэй (недействие), а его улыбающееся выражение лица показывает его полное и полное принятие мира таким, какой он есть. Его шкура чрезвычайно ценна."
	rules = "Taunt. Holy."
	icon_state = "gondola"

	mana_cost = 6
	attack = 0
	health = 6

	faction = "Unique"
	rarity = "Epic"
	card_type = "Unit"

/obj/item/tcg_card/special/gondola
	datum_type = /datum/tcg_card/pack_star/gondola

/datum/tcg_card/pack_star/phazon
	name = "Phazon"
	desc = "Вершина научных исследований и гордость НаноТрейзен, Фазон использует передовые блюспейс-технологии и дорогие материалы."
	rules = "Whenever this unit takes damage, flip a coin. If heads, take no damage. If tails, take double damage."
	icon_state = "phazon"

	mana_cost = 8
	attack = 5
	health = 7

	faction = "Unique"
	rarity = "Rare"
	card_type = "Unit"

/obj/item/tcg_card/special/phazon
	datum_type = /datum/tcg_card/pack_star/phazon

//Ultimate Exodia cards. I really, really doubt that someone will ever find them.

/datum/tcg_card/exodia
	pack = 'icons/obj/tcg/pack_star.dmi'

/datum/tcg_card/exodia/exodia_singulo
	name = "Singularity"
	desc = "Чудовищная гравитационная сингулярность, угольно-черная (но не тихая) и очень угрожающая."
	rules = "This card doesn't leave field. At the end of each turn: Remove all the cards(except other Exodia cards) from the field."
	icon_state = "exodia_singularity"

	mana_cost = 8

	faction = "Exodia"
	rarity = "Exodia"
	card_type = "Spell"

/datum/tcg_card/exodia/exodia_tesla
	name = "Energy Orb"
	desc = "Сфера, сделанная из гиперзаряженной плазмы. Идеальное средство борьбы с ошибками."
	rules = "This card doesn't leave field. Every turn all units take 4 damage."
	icon_state = "exodia_tesla"

	mana_cost = 8

	faction = "Exodia"
	rarity = "Exodia"
	card_type = "Spell"

/datum/tcg_card/exodia/exodia_narie
	name = "Nar-Sie"
	desc = "Аватар Нар-Си, одного из Жутких Богов."
	rules = "This card doesn't leave field. Every turn all units take 1 damage and you restore 1 lifeshard."
	icon_state = "exodia_narsie"

	mana_cost = 8

	faction = "Exodia"
	rarity = "Exodia"
	card_type = "Spell"

/datum/tcg_card/exodia/exodia_ratvar
	name = "Ratvar"
	desc = "Ратвар, бог шестеренок и часовых механизмов, давным-давно попал в ловушку Нар-Си."
	rules = "This card doesn't leave field. Every turn enemy hero recieves 2 lifeshard damage."
	icon_state = "exodia_ratvar"

	mana_cost = 8

	faction = "Exodia"
	rarity = "Exodia"
	card_type = "Spell"

/datum/tcg_card/exodia/exodia
	name = "Eldritch Horror"
	desc = "Жуткий Ужас — давно забытый демон, который был началом всего. После этого его творения восстали и оставили его в бесконечной пустоте."
	rules = "This card doesn't leave field. If all other 4 Exodia cards are on the field(Singularity, Energy Orb, Nar-Sie and Ratvar), the game is won."
	icon_state = "exodia_eldritch"

	mana_cost = 8

	faction = "Exodia"
	rarity = "Unique" //No drop lads
	card_type = "Spell"

/obj/item/tcg_card/special/exodia_singulo
	datum_type = /datum/tcg_card/exodia/exodia_singulo

/obj/item/tcg_card/special/exodia_tesla
	datum_type = /datum/tcg_card/exodia/exodia_tesla

/obj/item/tcg_card/special/exodia_narie
	datum_type = /datum/tcg_card/exodia/exodia_narie

/obj/item/tcg_card/special/exodia_ratvar
	datum_type = /datum/tcg_card/exodia/exodia_ratvar

/obj/item/tcg_card/special/exodia
	datum_type = /datum/tcg_card/exodia/exodia

