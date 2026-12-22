/datum/supply_pack/security/armory/ballistic
    desc = "Для тех случаев, когда противника обязательно нужно заменить свинцом. Содержит три боевых дробовика, разработанных Aussec, три патронташа для дробовика, а также семь картечек и 12-граммовые пули для дробовика. Для открытия требуется доступ к Оружейной."

/datum/supply_pack/security/armory/riotshotgun
	name = "Riot Shotguns Crate"
	desc = "Мир нарушен, пора подавить бунт. Содержит 3 дробовика Riot Control производства NT и соответствующие боеприпасы. В комплект также входят три патронташа для дробовика. Для открытия требуется доступ к Оружейной."
	cost = 6000 //BLUEMOON REBALANCE 8000 --> 6000
	contains = list(/obj/item/gun/ballistic/shotgun/riot,
					/obj/item/gun/ballistic/shotgun/riot,
					/obj/item/gun/ballistic/shotgun/riot,
					/obj/item/storage/belt/bandolier,
					/obj/item/storage/belt/bandolier,
					/obj/item/storage/belt/bandolier,
					/obj/item/storage/box/rubbershot,
					/obj/item/storage/box/rubbershot)
	crate_name = "riot shotguns crate"

/datum/supply_pack/security/armory/shortshotguns
	name = "Super Short Shotguns Crate"
	desc = "Содержит 3 сверхкоротких компактных дробовика на основе дробовика Riot и соответствующие боеприпасы. В комплект также входят три патронташа для дробовика. Для открытия требуется доступ к Оружейной."
	cost = 5000
	contains = list(/obj/item/gun/ballistic/shotgun/shorty,
					/obj/item/gun/ballistic/shotgun/shorty,
					/obj/item/gun/ballistic/shotgun/shorty,
					/obj/item/storage/belt/bandolier,
					/obj/item/storage/belt/bandolier,
					/obj/item/storage/belt/bandolier,
					/obj/item/storage/box/lethalshot,
					/obj/item/storage/box/rubbershot)
	crate_name = "super short shotguns crate"

/datum/supply_pack/security/armory/e45ammo
	name = "Enforcer Non-lethal Ammo Crate"
	desc = "Содержит 10 магазинов на 8 патронов для Mk. 58 Инфорсер. Для открытия требуется доступ к Оружейной."
	cost = 1750
	contains = list(/obj/item/ammo_box/magazine/e45,
					/obj/item/ammo_box/magazine/e45/taser,
					/obj/item/ammo_box/magazine/e45/trac,
					/obj/item/ammo_box/magazine/e45,
					/obj/item/ammo_box/magazine/e45/taser,
					/obj/item/ammo_box/magazine/e45/trac,
					/obj/item/ammo_box/magazine/e45,
					/obj/item/ammo_box/magazine/e45/taser,
					/obj/item/ammo_box/magazine/e45/trac,
					/obj/item/ammo_box/magazine/e45)
	crate_name = "pistol ammo crate"

/datum/supply_pack/security/armory/e45ammolethal
	name = "Enforcer Lethal Ammo Crate"
	desc = "Содержит 10 магазинов на 8 патронов для Mk. 58 Инфорсер. Для открытия требуется доступ к Оружейной."
	cost = 2100
	contains = list(/obj/item/ammo_box/magazine/e45/lethal,
					/obj/item/ammo_box/magazine/e45/hydra,
					/obj/item/ammo_box/magazine/e45/hotshot,
					/obj/item/ammo_box/magazine/e45/hydra,
					/obj/item/ammo_box/magazine/e45/lethal,
					/obj/item/ammo_box/magazine/e45/hydra,
					/obj/item/ammo_box/magazine/e45/hotshot,
					/obj/item/ammo_box/magazine/e45/hotshot,
					/obj/item/ammo_box/magazine/e45/lethal,
					/obj/item/ammo_box/magazine/e45/hydra)
	crate_name = "pistol ammo crate"

/datum/supply_pack/security/armory/riotgun
	name = "Riot Gun Crate"
	desc = "Содержит 3 гранатомета Riot. Для открытия требуется доступ к Оружейной."
	cost = 1500
	contains = list(/obj/item/gun/grenadelauncher,
					/obj/item/gun/grenadelauncher,
					/obj/item/gun/grenadelauncher)
	crate_name = "riot gun crate"

/datum/supply_pack/security/armory/enforcer
	name = "Enforcer pistol crate"
	desc = "Содержит 3 пистолета Enforcer. Для открытия требуется доступ к Оружейной."
	cost = 3500
	contains = list(/obj/item/gun/ballistic/automatic/pistol/enforcer,
					/obj/item/gun/ballistic/automatic/pistol/enforcer,
					/obj/item/gun/ballistic/automatic/pistol/enforcer)
	crate_name = "enforcer pistol crate"

/datum/supply_pack/security/armory/cap_e45 // I am mad I even have to do this. -Radar Fuckers keep exploting this, moved it to the armory section
	name = "Captain's Enforcer .45"
	desc = "Золотой пистолет, предназначенный для капитана."
	access = ACCESS_CAPTAIN
	cost = 6000
	contains = list(/obj/item/gun/ballistic/automatic/pistol/enforcergold,
    /obj/item/ammo_box/magazine/e45/lethal,
    /obj/item/ammo_box/magazine/e45/lethal,
    /obj/item/ammo_box/magazine/e45,
    /obj/item/ammo_box/magazine/e45,
    /obj/item/ammo_box/magazine/e45,
    /obj/item/ammo_box/magazine/e45/taser,
    /obj/item/ammo_box/magazine/e45/taser,
    /obj/item/ammo_box/magazine/e45/taser)
	crate_name = "captain's .45"

/datum/supply_pack/security/armory/blaster
	name = "Pump-action Particle Blaster Crate"
	desc = "Содержит 3 несмертельных частичных бластера. Для открытия требуется доступ к Оружейной."
	cost = 2500
	contains = list(/obj/item/gun/energy/pumpaction/blaster,
					/obj/item/gun/energy/pumpaction/blaster,
					/obj/item/gun/energy/pumpaction/blaster)
	crate_name = "Partical blasters crate"
