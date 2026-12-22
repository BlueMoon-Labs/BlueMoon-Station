
/*
	Uplink Items:
	Unlike categories, uplink item entries are automatically sorted alphabetically on server init in a global list,
	When adding new entries to the file, please keep them sorted by category.
*/

// Pointless (Badassery)

/datum/uplink_item/badass/costumes/obvious_chameleon
	name = "Broken Chameleon Kit"
	desc = "Набор предметов, содержащих технологию хамелеона, позволяющую замаскировать практически все, что угодно на станции, и многое другое! \
			Обратите внимание, что данный комплект НЕ прошел контроль качества."
	item = /obj/item/storage/box/syndie_kit/chameleon/broken

/datum/uplink_item/badass/costumes
	cost = 4
	cant_discount = TRUE
	purchasable_from = UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/badass/costumes/centcom_official
	name = "CentCom Official Costume"
	desc = "Попросите экипаж \"осмотреть \" их ядерный диск и систему вооружения, а затем, когда они откажутся, вытащите полностью автоматическую винтовку и застрелите капитана. \
			Радиогарнитура не включает ключ шифрования. В комплект не входит пистолет."
	item = /obj/item/storage/box/syndie_kit/centcom_costume

/datum/uplink_item/badass/costumes/clown
	name = "Clown Costume"
	desc = "Нет ничего страшнее клоунов с полностью автоматическим оружием."
	item = /obj/item/storage/backpack/duffelbag/clown/syndie

/datum/uplink_item/badass/plastitanium_toolbox
	name = "Plastitanium Toolbox"
	desc = "Очень эффективный набор инструментов. Превосходно разрушает стационарные конструкции."
	item = /obj/item/storage/toolbox/plastitanium
	cost = 2		//18 damage on mobs, 50 on objects, 4.5 stam/hit
	purchasable_from = ~UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/badass/balloon
	name = "Syndicate Balloon"
	desc = "Для подтверждения того, что вы являетесь членом Синдиката: бесполезный красный шарик с логотипом Синдиката. \
			Может взорвать самые глубокие укрытия. Серьезно, сегодня это совершенно бесполезно. Договор о дружбе как есть."
	item = /obj/item/toy/syndicateballoon
	cost = 20
	cant_discount = TRUE
	illegal_tech = FALSE
	purchasable_from = UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/badass/balloon/inteq_ballon
	name = "InteQ Balloon"
	desc = "Для тех, кто хочет заявить о своём причастии к InteQ: Бесполезный оранжевый шар с логотипом ЧВК. \
			Может подорвать даже самое идеальное прикрытие. Серьёзно, это бесполезный шарик."
	item = /obj/item/toy/inteqballoon
	cost = 20
	purchasable_from = (UPLINK_TRAITORS | UPLINK_NUKE_OPS)

/datum/uplink_item/badass/syndiecash
	name = "Briefcase Full of Cash"
	desc = "Защищенный портфель с 5000 космическими кредитами. Полезно для подкупа персонала или приобретения товаров \
			и услуг по выгодным ценам. Портфель также кажется немного тяжелее держать; он \
			создан для того, чтобы принести еще больше пользы, если вашего клиента нужно убедить."
	item = /obj/item/storage/secure/briefcase/syndie
	cost = 1
	restricted = TRUE
	purchasable_from = (UPLINK_TRAITORS | UPLINK_NUKE_OPS) //bluemoon change никакого фарма денег через ВР

/datum/uplink_item/badass/syndiecards
	name = "Syndicate Playing Cards"
	desc = "Специальная колода игральных карт космического класса с мономолекулярным краем и металлическим усилением \
			, что делает их немного более прочными, чем обычная колода карт. \
			Вы также можете играть с ними в карточные игры или оставлять их своим жертвам."
	item = /obj/item/toy/cards/deck/syndicate
	cost = 1
	surplus = 40
	illegal_tech = FALSE

/datum/uplink_item/badass/syndiecigs
	name = "Syndicate Smokes"
	desc = "Сильный вкус, густой дым, настоянный на омнизине."
	item = /obj/item/storage/fancy/cigarettes/cigpack_syndicate
	cost = 2
	illegal_tech = FALSE
	purchasable_from = UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW // Bluemoon Changes

/datum/uplink_item/badass/inteqcigs // Bluemoon Changes
	name = "InteQ Smokes"
	desc = "Крепкий вкус, густой дым, пропитано омнизином."
	item = /obj/item/storage/fancy/cigarettes/cigpack_inteq
	cost = 2
	illegal_tech = FALSE
	purchasable_from = ~(UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW)

/datum/uplink_item/badass/tactical_naptime
	name = "Sleepy Time Pajama Bundle"
	desc = "Даже солдатам нужен хороший ночной отдых. В комплект входит чертовски уютная одежда для сна, одеяло, чтобы согреться в глубоком космосе, кружка горячего какао для вас и вашего пушистого друга."
	item = /obj/item/storage/box/syndie_kit/sleepytime
	cost = 4
	limited_stock = 1
	cant_discount = TRUE
	purchasable_from = UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE

/datum/uplink_item/badass/gaming_cardpack
	name = "TCG Card Operatives Bundle"
	desc = "Набор вкусностей, необходимых для работы оперативником по картам TCG. Теплая пижама, кружка какао, плюшевая игрушка и две пачки редких карт Базового набора 2560!"
	item = /obj/item/storage/box/syndie_kit/sleepytime/cardpack
	cost = 20
	purchasable_from = UPLINK_NUKE_OPS | UPLINK_CLOWN_OPS | UPLINK_SYNDICATE

/datum/uplink_item/badass/cardpack
	name = "TCG Nuclear Cardpack"
	desc = "Набор карточек, наполненный картами TCG высшего уровня."
	item = /obj/item/cardpack/syndicate
	cost = 1

/datum/uplink_item/badass/toy_inteq
	name = "InteQ Operative Toy"
	desc = "Покажи им, кто тут главный."
	item = /obj/item/toy/figure/inteq
	cost = 1
	cant_discount = TRUE
	illegal_tech = FALSE
	purchasable_from = ~(UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW)

/datum/uplink_item/badass/syndie_spraycan
	name = "Syndicate Spraycan"
	desc = "Стильный баллончик краски Синдиката. \
		Этим баллончиком можно нанести узор областью 3х3. Краски хватает ровно на один финальный слой."
	item = /obj/item/traitor_spraycan
	cost = 1
	purchasable_from = (UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW)

/datum/uplink_item/badass/inteq_spraycan
	name = "InteQ Spraycan"
	desc = "Стильный балончик InteQ. \
		Этим баллончиком можно нанести узор областью 3х3. Краски хватает ровно на один финальный слой, который будет устрашать окружающих."
	item = /obj/item/traitor_spraycan/inteq
	cost = 1
	purchasable_from = (UPLINK_TRAITORS | UPLINK_NUKE_OPS)
