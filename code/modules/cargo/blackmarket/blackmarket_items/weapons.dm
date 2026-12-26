/datum/blackmarket_item/weapon
	category = "Weapons"

/datum/blackmarket_item/weapon/bear_trap
	name = "Bear Trap"
	desc = "Отомстите уборщику его же методами с помощью этого недорогого набора для розыгрышей."
	item = /obj/item/restraints/legcuffs/beartrap
	price_min = 300
	price_max = 550
	stock_max = 3
	availability_prob = 40

/datum/blackmarket_item/weapon/shotgun_dart
	name = "Shotgun Dart"
	desc = "Эти удобные дротики можно наполнить любым химикатом и стрелять из дробовика! \
	Разыграйте друзей, выстрелив в них порцией смеха! \
	Не рекомендуется для коммерческого использования."
	item = /obj/item/ammo_casing/shotgun/dart
	price_min = 10
	price_max = 50
	stock_min = 5
	stock_max = 30
	availability_prob = 40

/datum/blackmarket_item/weapon/bone_spear
	name = "Bone Spear"
	desc = "Подлинное племенное копьё из настоящих костей! Выгодная покупка за любые деньги, особенно если ты пещерный человек."
	item = /obj/item/spear/bonespear
	price_min = 200
	price_max = 300
	stock_max = 0
	availability_prob = 0

/datum/blackmarket_item/weapon/emp_grenade
	name = "EMP Grenade"
	desc = "Используйте эту гранату, чтобы получить ШОКИРУЮЩИЕ результаты!"
	item = /obj/item/grenade/empgrenade
	price_min = 300
	price_max = 600
	stock_max = 2
	availability_prob = 20

/datum/blackmarket_item/weapon/smoke_grenade
	name = "Smoke Grenade"
	desc = "Используется, чтобы скрыть большую область за густым дымом."
	item = /obj/item/grenade/smokebomb
	price_min = 100
	price_max = 300
	stock_max = 3
	availability_prob = 40

/datum/blackmarket_item/weapon/derringer
	name = ".38 Derringer"
	desc = "Компактная защита! Теперь по завышенной цене!"
	item = /obj/item/gun/ballistic/derringer
	price_min = 500
	price_max = 1500
	stock_max = 3
	availability_prob = 30
