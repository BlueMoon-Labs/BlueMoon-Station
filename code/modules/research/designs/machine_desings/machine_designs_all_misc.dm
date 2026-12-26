////////////////////////////////////////
//////////////MISC Boards///////////////
////////////////////////////////////////

/datum/design/board/recycler
	name = "Machine Design (Recycler Board)"
	desc = "Печатная плата для переработчика."
	id = "recycler"
	build_path = /obj/item/circuitboard/machine/recycler
	category = list ("Production Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/autoloom
	name = "Machine Design (Autoloom Board)"
	desc = "Плата для ткацкого станка."
	id = "autoloom"
	build_path = /obj/item/circuitboard/machine/autoloom
	category = list ("Production Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/board/holopad
	name = "Machine Design (AI Holopad Board)"
	desc = "Плата голографической площадки."
	id = "holopad"
	build_path = /obj/item/circuitboard/machine/holopad
	category = list ("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/autolathe
	name = "Machine Design (Autolathe Board)"
	desc = "Плата для токарного станка."
	id = "autolathe"
	build_path = /obj/item/circuitboard/machine/autolathe
	category = list ("Production Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/*
/datum/design/board/autolathe_secure
	name = "Machine Design (Secure Autolathe Board)"
	desc = "The circuit board for an autolathe. This one is programmed to not allow hacking."
	id = "autolathe_secure"
	build_path = /obj/item/circuitboard/machine/autolathe/secure
	category = list ("Production Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL
*/

/datum/design/board/recharger
	name = "Machine Design (Weapon Recharger Board)"
	desc = "Печатная плата зарядного устройства для оружия."
	id = "recharger"
	materials = list(/datum/material/glass = 1000, /datum/material/gold = 2000)
	build_path = /obj/item/circuitboard/machine/recharger
	category = list("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/vendor
	name = "Machine Design (Vendor Board)"
	desc = "Плата автомата продаж, марка выбирается отвёрткой. Собранный кастомный автомат бесплатно привязывается к первому, кто проведёт по нему ID-картой с личным счётом. Платная аренда только у прилавков, стоящих на станции с начала смены."
	id = "vendor"
	build_type = AUTOLATHE
	build_path = /obj/item/circuitboard/machine/vendor
	category = list ("initial", "Electronics")

/datum/design/board/donksofttoyvendor
	name = "Machine Design (Donksoft Toy Vendor Board)"
	desc = "Печатная плата торгового автомата с игрушками Donksoft."
	id = "donksofttoyvendor"
	build_path = /obj/item/circuitboard/machine/vending/donksofttoyvendor
	category = list ("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/space_heater
	name = "Machine Design (Space Heater Board)"
	desc = "Печатная плата обогревателя."
	id = "space_heater"
	build_path = /obj/item/circuitboard/machine/space_heater
	category = list ("Engineering Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/electrolyzer
	name = "Machine Design (Electrolyzer Board)"
	desc = "Монтажная плата космического электролизера."
	id = "electrolyzer"
	build_path = /obj/item/circuitboard/machine/electrolyzer
	category = list ("Engineering Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING

/datum/design/board/reagentgrinder
	name = "Machine Design (All-In-One Grinder)"
	desc = "Печатная плата универсального измельчителя."
	id = "reagentgrinder"
	build_path = /obj/item/circuitboard/machine/reagentgrinder
	category = list ("Medical Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/microwave
	name = "Machine Design (Microwave Board)"
	desc = "Плата для микроволновой печи."
	id = "microwave"
	build_path = /obj/item/circuitboard/machine/microwave
	category = list ("Culinary Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/smartfridge
	name = "Machine Design (Smartfridge Board)"
	desc = "Печатная плата умного холодильника."
	id = "smartfridge"
	build_path = /obj/item/circuitboard/machine/smartfridge
	category = list ("Culinary Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/cell_charger
	name = "Machine Design (Cell Charger Board)"
	desc = "Печатная плата зарядного устройства для аккумуляторов."
	id = "cell_charger"
	build_path = /obj/item/circuitboard/machine/cell_charger
	category = list ("Engineering Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/cell_charger_multi
	name = "Machine Design (Multi-Cell Charger Board)"
	desc = "Печатная плата зарядного устройства для нескольких аккумуляторов."
	id = "multi_cell_charger"
	build_path = /obj/item/circuitboard/machine/cell_charger_multi
	category = list ("Engineering Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/board/vr_sleeper
	name = "Machine Design (VR Sleeper Board)"
	desc = "Печатная плата капсулы виртуальной реальности."
	id = "vr_sleeper"
	build_path = /obj/item/circuitboard/machine/vr_sleeper
	departmental_flags = DEPARTMENTAL_FLAG_ALL
	category = list ("Misc. Machinery")

/datum/design/board/paystand
	name = "Machine Design (Pay Stand)"
	desc = "Плата для платёжной стойки."
	id = "paystand"
	build_path = /obj/item/circuitboard/machine/paystand
	category = list ("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/vendatray
	name = "Machine Design (Vend-A-Tray)"
	desc = "Витрина со считывателем ID-карт. Используйте свою ID-карту для покупки содержимого."
	id = "vendatray"
	build_path = /obj/item/circuitboard/machine/vendatray
	category = list ("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/autoylathe
	name = "Machine Design (Autoylathe)"
	desc = "Плата автолата для изготовления игрушек."
	id = "autoylathe"
	build_path = /obj/item/circuitboard/machine/autolathe/toy
	departmental_flags = DEPARTMENTAL_FLAG_ALL
	category = list("Production Machinery")

/datum/design/board/hypnochair
	name = "Machine Design (Enhanced Interrogation Chamber)"
	desc = "Позволяет создавать печатные платы, используемые для создания улучшенной камеры для допросов."
	id = "hypnochair"
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	build_path = /obj/item/circuitboard/machine/hypnochair
	category = list("Misc. Machinery")

/datum/design/board/engine_plasma
	name = "Machine Design (Plasma Thruster Board)"
	desc = "Печатная плата плазменного двигателя."
	id = "engine_plasma"
	build_path = /obj/item/circuitboard/machine/shuttle/engine/plasma
	category = list ("Shuttle Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/board/engine_void
	name = "Machine Design (Void Thruster Board)"
	desc = "Печатная плата пустотного двигателя."
	id = "engine_void"
	build_path = /obj/item/circuitboard/machine/shuttle/engine/void
	category = list ("Shuttle Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/board/engine_heater
	name = "Machine Design (Engine Heater Board)"
	desc = "Плата подогревателя двигателя."
	id = "engine_heater"
	build_path = /obj/item/circuitboard/machine/shuttle/heater
	category = list ("Shuttle Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ENGINEERING | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/board/sheetifier
	name = "Sheetifier"
	desc = "Эта машина превращает странные вещи в листы."
	id = "sheetifier"
	build_path = /obj/item/circuitboard/machine/sheetifier
	category = list ("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL

/datum/design/board/colormate
	name = "ColorMate"
	desc = "Эта машина позволяет красить ваше снаряжение."
	id = "colormate"
	build_path = /obj/item/circuitboard/machine/colormate
	category = list ("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_ALL
