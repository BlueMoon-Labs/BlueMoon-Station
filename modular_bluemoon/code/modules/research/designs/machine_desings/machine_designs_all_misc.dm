/datum/design/board/pdapainter
	name = "Machine Design (PDA painter Board)"
	desc = "Плата для маляра КПК."
	id = "pdapainter"
	build_path = /obj/item/circuitboard/machine/pdapainter
	category = list ("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/board/aug_manipulator
	name = "Machine Design (Augment manipulator Board)"
	desc = "Печатная плата аугментационного манипулятора."
	id = "aug_manipulator"
	build_path = /obj/item/circuitboard/machine/aug_manipulator
	category = list ("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

// Дизайн для фабрикатора платы генератора жидкостей
/datum/design/board/robo_liquid_generator
	name = "Machine Design (RoboLiquid Generator)"
	desc = "Позволяет создавать печатные платы, используемые для создания генератора RoboLiquid."
	id = "roboliq"
	build_path = /obj/item/circuitboard/machine/robo_liquid_generator
	category = list("Production Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

// Дизайн верстака для патрон
/datum/design/board/ammo_workbench
	name = "Machine Design (Ammunitions Workbench)"
	desc = "Станок, чем-то похожий на токарный станок, сделанный специально для изготовления боеприпасов. У него есть слот для контейнеров с боеприпасами, таких как магазины или зажимы для съемников."
	id = "ammo_workbench"
	build_path = /obj/item/circuitboard/machine/ammo_workbench
	category = list("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY


// Дизайны Авангарда
/datum/design/board/contrabandpadterminal
	name = "Computer Design (Contraband exchange terminal)"
	desc = "Консоль для обмена контрабанды на очки баунти."
	id = "contrabandpadterminal"
	build_path = /obj/item/circuitboard/computer/contrabandpad
	category = list("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE

/datum/design/board/contrabandpad
	name = "Machine Design (Contraband exchange pad)"
	desc = "Машина, предназначенная для отправки контрабанды в ЦентКом на переработку."
	id = "contrabandpad"
	build_path = /obj/item/circuitboard/machine/contrabandpad
	category = list("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE


/datum/design/board/boyntyvend
	name = "Machine Design (Bounty Vend)"
	desc = "Защищенный терминал для реквизиции специализированного контрабандного оборудования за баллы."
	id = "bountyvend"
	build_path = /obj/item/circuitboard/machine/bountyvend
	category = list("Misc. Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SCIENCE
