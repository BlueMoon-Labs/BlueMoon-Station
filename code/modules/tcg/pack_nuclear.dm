/datum/tcg_card/pack_nuclear
	pack = 'icons/obj/tcg/pack_nuclear.dmi'

/datum/tcg_card/pack_nuclear/cayenne
	name = "Cayenne"
	desc = "Неудачный эксперимент Синдиката по использованию в качестве оружия технологии космического карпа, теперь он служит привлекательным талисманом."
	rules = "Only playable when there are other Syndicate units on the field."
	icon_state = "cayenne"

	mana_cost = 4
	attack = 4
	health = 3

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/esword
	name = "Energy Sword"
	desc = "Жесткий легкий меч, не оставляющий ожогов. Не задавайте вопросы."
	rules = ""
	icon_state = "esword"

	mana_cost = 3
	attack = 2
	health = 0

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/stechkin
	name = "Stechkin Pistol"
	desc = "Небольшой, легко скрываемый пистолет калибра 10 мм. Имеет ствол с резьбой для глушителей."
	rules = "When equipping this card, flip it so opponent won't see it. Flip the card after the first attack."
	icon_state = "stechkin"

	mana_cost = 2
	attack = 2
	health = 0

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/c20r
	name = "C-20R SMG"
	desc = "Пистолет-пулемет .45 калибра .45 с двухзарядной очередью булл-пап, обозначенный как C-20r. Имеет на прикладе штамп «Герб Скарборо — Per falcis, per pravitas»."
	rules = "After attack, flip a coin. If heads, leave the weapon. If tails, unequip this card."
	icon_state = "c20r"

	mana_cost = 4
	attack = 4
	health = 0

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/l6saw
	name = "L6 Saw LMG"
	desc = "Сильно модифицированный ручной пулемет калибра 7,12x82 мм, получивший обозначение L6 SAW. На ствольной коробке под обозначением выгравировано «Aussec Armory - 2531»."
	rules = "After equipped unit dies, this card goes to the bottom of draw deck"
	icon_state = "l6saw"

	mana_cost = 8
	attack = 6
	health = 0

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/bulldog
	name = "Bulldog Shotgun"
	desc = "Полуавтоматическое ружье с магнитным питанием для боя в узких коридорах, прозванное абордажами «Бульдогом». Совместим только со специализированными барабанными магазинами на 8 патронов."
	rules = "After attack, deal 1 damage to enemy units next to the attacked one."
	icon_state = "bulldog"

	mana_cost = 3
	attack = 3
	health = 0

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/nuke_op_leader
	name = "Nuclear Team Commander"
	desc = "Все командиры элитных ядерных отрядов оснащены высокоуровневой экипировкой и вооружением. И, иногда, игровые карты."
	rules = "Squad Tactics. Give all Syndicate units on your side +1/0."
	icon_state = "nuke_op_leader"

	mana_cost = 5
	attack = 3
	health = 4

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/nuke_op
	name = "Nuclear Team Commander"
	desc = "Неэкипированный ядерный оперативник, готовый купить кое-какое снаряжение и приступить к работе в полную силу!"
	rules = "Squad Tactics. On summon: Search your deck for Syndicate equipment. Equip it on this unit. Shuffle it afterwards."
	icon_state = "nuke_op"

	mana_cost = 3
	attack = 2
	health = 3

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/dark_gygax
	name = "Dark Gygax"
	desc = "Легкий экзокостюм, окрашенный в темную гамму. Эта модель, похоже, имеет некоторые модификации."
	rules = "Squad Tactics."
	icon_state = "dark_gygax"

	mana_cost = 6
	attack = 8
	health = 4

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/mauler
	name = "Mauler"
	desc = "Сверхмощный боевой экзокостюм, созданный на основе существующей модели Marauder. Идеальная машина для убийства, оснащенная лучшим в мире оружием."
	rules = "Squad Tactics. Deadeye."
	icon_state = "mauler"

	mana_cost = 8
	attack = 8
	health = 8

	faction = "Syndicate"
	rarity = "Legendary"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/saboteur
	name = "Syndicate Saboteur Cyborg"
	desc = "Обтекаемый инженерный киборг, оснащенный скрытными модулями. Позволяет саботировать все системы, которые вы хотите, не вызывая подозрений."
	rules = "Block the first spell your opponent plays against your hero."
	icon_state = "saboteur"

	mana_cost = 3
	attack = 1
	health = 3

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/medic
	name = "Syndicate Medical Cyborg"
	desc = "Боевой медицинский киборг. Имеет ограниченный наступательный потенциал, но с лихвой компенсирует его возможностями поддержки."
	rules = "Each turn you can give one of your units 0/+1."
	icon_state = "medic"

	mana_cost = 4
	attack = 1
	health = 2

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/combat
	name = "Syndicate Assault Cyborg"
	desc = "Киборг, созданный и запрограммированный для систематического уничтожения сотрудников, не принадлежащих к Синдикату."
	rules = "Squad Tactics. Fury."
	icon_state = "combat"

	mana_cost = 5
	attack = 4
	health = 4

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/emag
	name = "Cryptographic Sequencer"
	desc = "Это карта с магнитной полосой, прикрепленной к какой-то схеме."
	rules = "Convert an enemy silicon unit to your side."
	icon_state = "emag"

	mana_cost = 4

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_nuclear/bomb
	name = "Syndicate Bomb"
	desc = "Большое и угрожающее устройство, украденное у Синдиката. Можно закрутить гаечным ключом."
	rules = "Deal 6 damage to all units on the field after 2 turns."
	icon_state = "bomb"

	mana_cost = 6

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Spell"

/datum/tcg_card/pack_nuclear/honkbomb
	name = "H.O.N.K. Bomb"
	desc = "Бомба, доверху наполненная бананом и обезвоженными клоунами!"
	rules = "Search your deck for up to 3 Clowns. Play them for free. Shuffle the deck afterwards."
	icon_state = "honkbomb"

	mana_cost = 8

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Spell"

/datum/tcg_card/pack_nuclear/assault_pod
	name = "Assault Pod"
	desc = "Стальной дождь. Ничего личного, просто дискуссионный."
	rules = "Summon up to 3 units from your hand with 4 mana discount each."
	icon_state = "assault_pod"

	mana_cost = 8

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Spell"

/datum/tcg_card/pack_nuclear/c4
	name = "C4"
	desc = "Связка пластиковой взрывчатки."
	rules = "Deal 2 damage to an enemy unit."
	icon_state = "c4"

	mana_cost = 1

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_nuclear/emp
	name = "EMP Grenade"
	desc = "Современная граната, создающая при активации мощный ЭМИ. Не ешьте."
	rules = "Deal 2 damage to an enemy silicon unit."
	icon_state = "emp"

	mana_cost = 0

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_nuclear/zombie
	name = "Romerol Zombie"
	desc = "Ужасная мерзость, похожая на мертвого человека. Имеет зеленую кожу и красные когти. Подождите, из них кровь капает?"
	rules = "After killing an enemy unit, search your deck for a Zombie and summon it for free."
	icon_state = "zombie"

	mana_cost = 8
	attack = 4
	health = 3

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/north_star
	name = "North Star Armbands"
	desc = "Нарукавные повязки смертоносного мастера боевых искусств. Заставляет вас очень сильно хотеть положить конец злу чрезвычайно жестоким способом."
	rules = "Equipped unit can attack twice per turn."
	icon_state = "north_star"

	mana_cost = 4

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/fastdetonation
	name = "Big-Ass Red Button"
	desc = "Угрожающая красная кнопка. Что оно могло сделать?"
	rules = "Activate all spells that require several turns to occur."
	icon_state = "fastdetonation"

	mana_cost = 2

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_nuclear/rpg
	name = "PML-9 Rocket Launcher"
	desc = "Многоразовый реактивный гранатомет. Рядом с стволом написаны слова \"NT вот так \" и стрелка."
	rules = "When equipped unit attacks enemy units, flip a coin. If heads, destroy the unit. If tails, deal 1/2 damage instead of the full blow."
	icon_state = "rpg"

	mana_cost = 8
	attack = 6

	faction = "Syndicate"
	rarity = "Legendary"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/darkhonk
	name = "Dark H.O.N.K. Mech"
	desc = "Этот экзокостюм, созданный \"Tyranny of Honk, INC\", спроектирован как тяжелая клоунская опора. Этот был покрашен в черный цвет, чтобы максимально ГУДОВИТЬ!"
	rules = "Taunt. Squad Tactics. Blocker."
	icon_state = "darkhonk"

	mana_cost = 8
	attack = 6
	health = 8

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/shielded_hardsuit
	name = "Shielded Blood-red Hardsuit"
	desc = "Усовершенствованная версия скафандра Gorlex Maradeurs со встроенной энергетической защитой."
	rules = "Give equipped unit First Strike."
	icon_state = "shielded_hardsuit"

	mana_cost = 4
	attack = 0
	health = 4

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/nuclear_disk
	name = "Nuclear Authentication Disk"
	desc = "Лучше сохраните это."
	rules = "Give equipped unit Taunt. After the equipped unit dies, re-equip this card to the killer."
	icon_state = "nuclear_disk"

	mana_cost = 0
	attack = 1
	health = 1

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/buzzkill
	name = "Buzzkill grenade"
	desc = "Целый рой разъяренных пчел, наполненных смертельными токсинами. Противный!"
	rules = "Hivemind."
	icon_state = "buzzkill"

	mana_cost = 4
	attack = 1
	health = 5

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/syndicate_minibomb
	name = "Syndicate Minibomb"
	desc = "Синдикат изготовил взрывчатку, используемую для сеяния разрушения и хаоса."
	rules = "Deal 3 damage to an enemy unit and units adjacent to it."
	icon_state = "syndicate_minibomb"

	mana_cost = 3

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_nuclear/viscerator
	name = "Viscerator"
	desc = "Маленькая, но смертоносная машина, созданная для того, чтобы разрывать свои цели на части."
	rules = "Gain +1/+1 for every other viscerator on field."
	icon_state = "viscerator"

	mana_cost = 2
	attack = 3
	health = 1

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/cqc
	name = "CQC Manual"
	desc = "Руководство, обучающее одного пользователя тактическому бою в ближнем бою перед самоуничтожением."
	rules = "Give equipped unit Deadeye and First Strike."
	icon_state = "cqc"

	mana_cost = 4
	attack = 4
	health = 3

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/holoparasite
	name = "Holoparasite"
	desc = "Таинственное существо, которое всегда начеку и всегда начеку."
	rules = "On summon: \"Link\" this unit to another unit. Whenever this unit takes damage, instead, transfer all damage to the linked unit."
	icon_state = "holoparasite"

	mana_cost = 6
	attack = 8
	health = 0

	faction = "Syndicate"
	rarity = "Legendary"
	card_type = "Unit"

/datum/tcg_card/pack_nuclear/rapier
	name = "Rapier"
	desc = "Элегантная пластитановая рапира с алмазным наконечником, покрытая специальным нокаутирующим ядом."
	rules = ""
	icon_state = "rapier"

	mana_cost = 2
	attack = 3
	health = 0

	faction = "Syndicate"
	rarity = "Rare"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/sniper
	name = "Sniper Rifle"
	desc = "Оружие дальнего боя, наносящее значительный урон. Нет, вы не можете использовать быстрый обзор."
	rules = "Give equipped unit Deadeye."
	icon_state = "sniper"

	mana_cost = 6
	attack = 5
	health = 0

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/honksword
	name = "Bananium Sword"
	desc = "Элегантное оружие для более \"цивилизованной\" эпохи."
	rules = "Equipped unit does not deal damage. Instead, it taps the attacked card without activating it's effects."
	icon_state = "honksword"

	mana_cost = 3
	attack = 0
	health = 0

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Equipment"

/datum/tcg_card/pack_nuclear/mustache
	name = "Mustache Grenade"
	desc = "Красиво оформленная граната со слезоточивым газом."
	rules = "Unequip all enemy units. Unequipped equipment cards must be discarded."
	icon_state = "mustache"

	mana_cost = 5

	faction = "Syndicate"
	rarity = "Common"
	card_type = "Spell"

/datum/tcg_card/pack_nuclear/taeclowndo
	name = "Tae-Clown-Do"
	desc = "Пара клоунских туфель, настоянных на банане. Ходят слухи, что они могут научить своего владельца искусству таэ-клоун-до."
	rules = "Flip a coin. If heads, your enemy skips a turn. If tails, you skip a turn instead."
	icon_state = "taeclowndo"

	mana_cost = 3

	faction = "Syndicate"
	rarity = "Epic"
	card_type = "Spell"
