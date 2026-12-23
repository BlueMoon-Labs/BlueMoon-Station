/datum/blackmarket_item/syndi/clothing/ds_hardsuit
	price = 0
	stock = 0
	availability_prob = 0	//Zeroing this out so it can't be used at all
//normal

/datum/blackmarket_item/clothing/stalker
	name = "S.T.A.L.K.E.R. mask"
	desc = "Пахнет четвертым реактором."
	item = /obj/item/clothing/mask/gas/stalker
	price_min = 400
	price_max = 800
	stock_min = 1
	stock_max = 3
	availability_prob = 80

/datum/blackmarket_item/clothing/military
	name = "Military Gas Mask"
	desc = "Редкий противогаз ЧВК из числа очень дорогих. Судя по внутренней отделке, в нём будет удобно даже при длительном ношении. Однако кроваво-красные глаза, кажется, смотрят на вас в ответ. Жутко."
	item = /obj/item/clothing/mask/gas/military
	price_min = 400
	price_max = 800
	stock_min = 1
	stock_max = 3
	availability_prob = 80

//syndis

/datum/blackmarket_item/syndi/clothing/tactical
	name = "Tactical turtleneck"
	desc = "Невзрачная и немного подозрительно выглядящая водолазка и брюки-карго с цифровым камуфляжем."
	item = /obj/item/clothing/under/syndicate
	price = 50000
	stock_min = 1
	stock_max = 10
	availability_prob = 75

/datum/blackmarket_item/syndi/clothing/tacticalskirt
	name = "Tactical skirtleneck"
	desc = "Невзрачная и немного подозрительная на вид водолазка с юбкой."
	item = /obj/item/clothing/under/syndicate/tacticool
	price = 50000
	stock_min = 1
	stock_max = 10
	availability_prob = 75

/datum/blackmarket_item/syndi/clothing/tacticalskirt
	name = "Combat uniform"
	desc = "В костюме с таким количеством карманов вы готовы к работе."
	item = /obj/item/clothing/under/syndicate/combat
	price = 50000
	stock_min = 1
	stock_max = 10
	availability_prob = 50

/datum/blackmarket_item/syndi/clothing/fullred_spacesuit_set
	name = "Red Spacesuit Box"
	desc = "Космический скафандр Синдиката в коробке."
	item = /obj/item/storage/box
	price = 75000
	stock_min = 1
	stock_max = 2
	availability_prob = 30


/datum/blackmarket_item/syndi/clothing/fullred_spacesuit_set/spawn_item(loc)
	var/obj/item/storage/box/B = ..()
	B.name = "Spacesuit Box"
	B.desc = "На нем есть логотип NT, перечеркнутый маркером."
	new /obj/item/clothing/head/helmet/space/syndicate(B)
	new /obj/item/clothing/suit/space/syndicate(B)
	return B

/datum/blackmarket_item/syndi/clothing/fullgreen_spacesuit_set
	name = "Green Spacesuit Box"
	desc = "Космический скафандр Синдиката в коробке."
	item = /obj/item/storage/box
	price = 75000
	stock_min = 1
	stock_max = 2
	availability_prob = 30

/datum/blackmarket_item/syndi/clothing/fullgreen_spacesuit_set/spawn_item(loc)
	var/obj/item/storage/box/B = ..()
	B.name = "Spacesuit Box"
	B.desc = "На нем есть логотип NT, перечеркнутый маркером."
	new /obj/item/clothing/head/helmet/space/syndicate/green(B)
	new /obj/item/clothing/suit/space/syndicate/green(B)
	return B

/datum/blackmarket_item/syndi/clothing/fullgreen_spacesuit_set
	name = "Dark Green Spacesuit Box"
	desc = "Космический скафандр Синдиката в коробке."
	item = /obj/item/storage/box
	price = 75000
	stock_min = 1
	stock_max = 2
	availability_prob = 30

/datum/blackmarket_item/syndi/clothing/fullgreen_spacesuit_set/spawn_item(loc)
	var/obj/item/storage/box/B = ..()
	B.name = "Spacesuit Box"
	B.desc = "На нем есть логотип NT, перечеркнутый маркером."
	new /obj/item/clothing/head/helmet/space/syndicate/green/dark(B)
	new /obj/item/clothing/suit/space/syndicate/green/dark(B)
	return B
