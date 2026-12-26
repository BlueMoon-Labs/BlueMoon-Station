/datum/blackmarket_item/clothing
	category = "Clothing"

/datum/blackmarket_item/clothing/ninja_mask
	name = "Space Ninja Mask"
	desc = "Не боится кислоты, лавы и огня, и её трудно снять с владельца. Сама по себе больше ничем особенным не примечательна."
	item = /obj/item/clothing/mask/gas/space_ninja
	price_min = 200
	price_max = 500
	stock_max = 3
	availability_prob = 40

/datum/blackmarket_item/clothing/durathread_vest
	name = "Durathread Vest"
	desc = "Не верьте тем, кто говорит, что это \"вроде асбеста\" или что его \"сняли с продажи из соображений безопасности\". С ним вы сможете дать сдачи, вместо того чтобы быть избитым."
	item = /obj/item/clothing/suit/armor/vest/durathread
	price_min = 200
	price_max = 400
	stock_max = 4
	availability_prob = 50

/datum/blackmarket_item/clothing/durathread_helmet
	name = "Durathread Helmet"
	desc = "Клиенты спрашивают, почему он называется шлемом, если он просто сделан из бронеткани, и я всегда говорю одно и то же: возврата денег нет."
	item = /obj/item/clothing/head/helmet/durathread
	price_min = 100
	price_max = 200
	stock_max = 4
	availability_prob = 50

/datum/blackmarket_item/clothing/full_spacesuit_set
	name = "Nanotrasen Branded Spacesuit Box"
	desc = "Несколько коробок со скафандрами \"старого образца\" случайно выпали из космического грузовика."
	item = /obj/item/storage/box
	price_min = 1500
	price_max = 4000
	stock_max = 3
	availability_prob = 30

/datum/blackmarket_item/clothing/full_spacesuit_set/spawn_item(loc)
	var/obj/item/storage/box/B = ..()
	B.name = "Spacesuit Box"
	B.desc = "На нем есть логотип NT."
	new /obj/item/clothing/suit/space(B)
	new /obj/item/clothing/head/helmet/space(B)
	return B

/datum/blackmarket_item/clothing/chameleon_hat
	name = "Chameleon Hat"
	desc = "С помощью этого удобного устройства выберите любую шляпу, которую захотите. Не проверено на качество."
	item = /obj/item/clothing/head/chameleon/broken
	price_min = 100
	price_max = 200
	stock_min = 3
	stock_max = 7
	availability_prob = 100

/datum/blackmarket_item/clothing/earmuffs
	name = "Earmuffs"
	desc = "Защитите свои драгоценные уши от светошумовых гранат СБ с помощью этого удобного устройства."
	item = /obj/item/clothing/ears/earmuffs
	price_min = 100
	price_max = 200
	stock_min = 3
	stock_max = 7
	availability_prob = 100

/* commented out until someone wants to port the actual boots
 * i am unsure they are in accordance with server design ideals

/datum/blackmarket_item/clothing/rocket_boots
	name = "Rocket Boots"
	desc = "We found a pair of jump boots and overclocked the hell out of them. No liability for grevious harm to or with a body."
	item = /obj/item/clothing/shoes/bhop/rocket
	price_min = 1500
	price_max = 3000
	stock_max = 1
	availability_prob = 30

*/
