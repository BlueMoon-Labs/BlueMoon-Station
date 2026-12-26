/datum/blackmarket_item/misc
	category = "Miscellaneous"

/datum/blackmarket_item/misc/cap_gun
	name = "Cap Gun"
	desc = "Разыграйте друзей с помощью этого безобидного пистолета! Безвредность гарантирована."
	item = /obj/item/toy/gun
	price_min = 50
	price_max = 200
	stock_max = 6
	availability_prob = 80

/datum/blackmarket_item/misc/clear_pda
	name = "Clear PDA"
	desc = "Продемонстрируйте свой стиль с этим прозрачным КПК, выпущенным ограниченным тиражом!"
	item = /obj/item/modular_computer/pda/clear
	price_min = 250
	price_max = 600
	stock_max = 4
	availability_prob = 50

/datum/blackmarket_item/misc/shoulder_holster
	name = "Shoulder holster"
	desc = "Ура, крутые друзья! Эта кобура — первый шаг к вашей мечте стать детективом и получить возможность стрелять из настоящего оружия!"
	item = /obj/item/storage/belt/holster
	price_min = 400
	price_max = 800
	stock_max = 8
	availability_prob = 60

/datum/blackmarket_item/misc/holywater
	name = "Flask of holy water"
	desc = "Готовая святая вода собственного производства отца Лоотия."
	item = /obj/item/reagent_containers/food/drinks/bottle/holywater
	price_min = 400
	price_max = 600
	stock_max = 3
	availability_prob = 40

/datum/blackmarket_item/misc/holywater/spawn_item(loc)
	if (prob(6.66))
		return new /obj/item/reagent_containers/glass/beaker/unholywater(loc)
	return ..()

/datum/blackmarket_item/misc/strange_seed
	name = "Strange Seeds"
	desc = "Экзотический сорт семян, который может содержать что угодно — от свечения до кислоты."
	item = /obj/item/seeds/random
	price_min = 450
	price_max = 650
	stock_min = 2
	stock_max = 5
	availability_prob = 100

/datum/blackmarket_item/misc/smugglers_satchel
	name = "Smuggler's Satchel"
	desc = "Эта легко скрываемая сумка станет универсальным инструментом для тех, кто хочет убрать некоторые вещи с глаз долой, чтобы о них никто не вспоминал."
	item = /obj/item/storage/backpack/satchel/flat/with_tools
	price_min = 750
	price_max = 1000
	stock_max = 2
	availability_prob = 30

/datum/blackmarket_item/misc/internals_box
	name = "Internals Box"
	desc = "Тот самый набор, который выдаёт вам НаноТрейзен перед началом смены. Совершенно точно не украден у мёртвого космонавта, дрейфующего в космосе."
	item = /obj/item/storage/box/survival
	price_min = 250
	price_max = 350
	stock_min = 3
	stock_max = 6
	availability_prob = 100

/datum/blackmarket_item/misc/mod_tanner
	name = "MOD Tanning Module"
	desc = "Для тех, кто хочет загорать, не покидая рабочего места."
	item = /obj/item/mod/module/tanner
	price_min = CARGO_CRATE_VALUE * 2
	price_max = CARGO_CRATE_VALUE * 3
	stock_max = 2
	availability_prob = 30

/datum/blackmarket_item/misc/mod_hat_stabilizer
	name = "MOD Hat Stabilizer Module"
	desc = "Крепление для любимой шляпы на шлеме MOD. Шляпа продаётся отдельно."
	item = /obj/item/mod/module/hat_stabilizer
	price_min = CARGO_CRATE_VALUE * 2
	price_max = CARGO_CRATE_VALUE * 3
	stock_max = 2
	availability_prob = 35

/datum/blackmarket_item/misc/mod_shove_blocker
	name = "MOD Bulwark Module"
	desc = "Снять этот модуль с охранного MOD оказалось непросто."
	item = /obj/item/mod/module/shove_blocker
	price_min = CARGO_CRATE_VALUE * 4
	price_max = CARGO_CRATE_VALUE * 5.75
	stock_max = 1
	availability_prob = 25
