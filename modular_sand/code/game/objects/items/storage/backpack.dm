/obj/item/storage/backpack/case
	name = "compartment case"
	desc = "Большой кейс для хранения большого количества вещей."
	icon = 'modular_sand/icons/obj/storage.dmi'
	icon_state = "infiltrator_case_basic"
	item_state = "infiltrator_case_basic"
	lefthand_file = 'modular_sand/icons/mob/inhands/equipment/case_lefthand.dmi'
	righthand_file = 'modular_sand/icons/mob/inhands/equipment/case_righthand.dmi'
	slot_flags = null

/obj/item/storage/backpack/case/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_combined_w_class = 25
	STR.max_w_class = WEIGHT_CLASS_NORMAL
	STR.max_items = 25

/obj/item/storage/backpack/case/security
	name = "secure compartment case"
	desc = "Это дело для людей, которые хотят причинить людям вред."
	icon_state = "infiltrator_case_security"
	item_state = "infiltrator_case_security"

/obj/item/storage/backpack/case/command
	name = "command compartment case"
	desc = "Это особый случай, созданный специально для офицеров НаноТрейзен."
	icon_state = "infiltrator_case_command"
	item_state = "infiltrator_case_command"

/obj/item/storage/backpack/case/command/freak
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/storage/backpack/case/command/freak/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_w_class = WEIGHT_CLASS_NORMAL
	STR.max_combined_w_class = 15
	STR.max_items = 15
	STR.can_hold = typecacheof(list(/obj/item/reagent_containers/food))

/obj/item/storage/backpack/case/command/freak/PopulateContents()
	..()
	for(var/i in 1 to 5)
		var/food_path = get_random_food()
		if(food_path)
			new food_path(src)
	for(var/i in 1 to 5)
		var/drink_path = get_random_drink()
		if(drink_path)
			new drink_path(src)
	for(var/i in 1 to 5)
		var/drug_path = get_random_drug()
		if(drug_path)
			new drug_path(src)

/obj/item/storage/backpack/case/medical
	name = "medical compartment case"
	desc = "Это футляр, специально созданный для хранения всего, что может помочь спасти коллегу."
	icon_state = "infiltrator_case_medical"
	item_state = "infiltrator_case_medical"

/obj/item/storage/backpack/case/engineering
	name = "industrial compartment case"
	desc = "Большой кейс для хранения инструментов и расходных материалов для крупных строительных работ."
	icon_state = "infiltrator_case_engineering"
	item_state = "infiltrator_case_engineering"

/obj/item/storage/backpack/case/mining
	name = "mining compartment case"
	desc = "Большой кейс для хранения добычи и снаряжения."
	icon_state = "infiltrator_case_mining"
	item_state = "infiltrator_case_mining"

/obj/item/storage/backpack/case/science
	name = "science compartment case"
	desc = "Большой кейс для хранения научных принадлежностей."
	icon_state = "infiltrator_case_science"
	item_state = "infiltrator_case_science"

/obj/item/storage/backpack/case/cosmos
	name = "cosmos compartment case"
	desc = "Большой кейс для хранения большого количества вещей. \n Этот чехол выглядит просторным и аккуратным."
	icon_state = "infiltrator_case_cosmos"
	item_state = "infiltrator_case_cosmos"
