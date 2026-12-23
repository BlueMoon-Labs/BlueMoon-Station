///////////////////
///CIV Boards///
///////////////////
/datum/design/board/gibber
	name = "Machine Design (Gibber Board)"
	desc = "Печатная плата для гиббера."
	id = "gibber"
	build_path = /obj/item/circuitboard/machine/gibber
	category = list ("Culinary Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/board/seed_extractor
	name = "Machine Design (Seed Extractor Board)"
	desc = "Печатная плата экстрактора семян."
	id = "seed_extractor"
	build_path = /obj/item/circuitboard/machine/seed_extractor
	category = list ("Hydroponics Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/board/soda_dispenser
	name = "Machine Design (Portable Soda Dispenser Board)"
	desc = "Печатная плата портативного автомата для газировки."
	id = "soda_dispenser"
	build_path = /obj/item/circuitboard/machine/chem_dispenser/drinks
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE
	category = list ("Culinary Machinery")

/datum/design/board/beer_dispenser
	name = "Machine Design (Portable Booze Dispenser Board)"
	desc = "Печатная плата портативного диспенсера для выпивки."
	id = "beer_dispenser"
	build_path = /obj/item/circuitboard/machine/chem_dispenser/drinks/beer
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE
	category = list ("Culinary Machinery")

/datum/design/board/plantgenes
	name = "Machine Design (Plant DNA Manipulator Board)"
	desc = "Печатная плата манипулятора ДНК растений."
	id = "plantgenes"
	build_path = /obj/item/circuitboard/machine/plantgenes
	category = list ("Hydroponics Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/board/ayyplantgenes
	name = "Machine Design (Alien Plant DNA Manipulator Board)"
	desc = "Печатная плата усовершенствованного манипулятора ДНК растений, использующего инопланетные технологии."
	id = "ayyplantgenes"
	build_path = /obj/item/circuitboard/machine/plantgenes/vault
	category = list ("Hydroponics Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/board/deepfryer
	name = "Machine Design (Deep Fryer)"
	desc = "Печатная плата фритюрницы."
	id = "deepfryer"
	build_path = /obj/item/circuitboard/machine/deep_fryer
	category = list ("Culinary Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/board/dish_drive
	name = "Machine Design (Dish Drive)"
	desc = "Печатная плата устройства сбора посуды."
	id = "dish_drive"
	build_path = /obj/item/circuitboard/machine/dish_drive
	category = list ("Culinary Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/board/biogenerator
	name = "Machine Design (Biogenerator Board)"
	desc = "Плата биогенератора."
	id = "biogenerator"
	build_path = /obj/item/circuitboard/machine/biogenerator
	category = list ("Hydroponics Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/board/hydroponics
	name = "Machine Design (Hydroponics Tray Board)"
	desc = "Печатная плата лотка для гидропоники."
	id = "hydro_tray"
	build_path = /obj/item/circuitboard/machine/hydroponics
	category = list ("Hydroponics Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/board/hydroponics/auto
	name = "Machine Design (Automatic Hydroponics Tray Board)"
	desc = "Печатная плата автоматического лотка для гидропоники. ДАЙ МНЕ РАСТЕНИЕ, КАПИТАН."
	id = "autohydrotray"
	build_path = /obj/item/circuitboard/machine/hydroponics/automagic
	category = list ("Hydroponics Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE

/datum/design/board/monkey_recycler
	name = "Machine Design (Monkey Recycler Board)"
	desc = "Печатная плата переработчика обезьян."
	id = "monkey_recycler"
	build_path = /obj/item/circuitboard/machine/monkey_recycler
	category = list ("Misc. Machinery")
	departmental_flags =  DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/board/processor
	name = "Machine Design (Food/Slime Processor Board)"
	desc = "Печатная плата перерабатывающего устройства. Используйте отвёртку на плате, чтобы переключиться между переработкой еды (по умолчанию) и слаймов."
	id = "processor"
	build_path = /obj/item/circuitboard/machine/processor
	category = list ("Culinary Machinery")
	departmental_flags =  DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/board/griddle
	name = "Machine Design (Griddle Board)"
	desc = "Печатная плата жарочной поверхности."
	id = "griddle"
	build_path = /obj/item/circuitboard/machine/griddle
	category = list("Culinary Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/board/cooking_range
	name = "Machine Design (Cooking Range Board)"
	desc = "Печатная плата комбинированной духовки и плиты."
	id = "cooking_range"
	build_path = /obj/item/circuitboard/machine/oven/range
	category = list("Culinary Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_SCIENCE

/datum/design/board/oven
	name = "Machine Design (Oven Board)"
	desc = "Плата для духовки."
	id = "oven"
	build_path = /obj/item/circuitboard/machine/oven
	category = list("Culinary Machinery")
	departmental_flags = DEPARTMENTAL_FLAG_SERVICE | DEPARTMENTAL_FLAG_SCIENCE
