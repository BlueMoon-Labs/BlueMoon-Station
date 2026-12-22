/obj/item/clothing/gloves/color
	dying_key = DYE_REGISTRY_GLOVES

/obj/item/clothing/gloves/color/yellow
	desc = "Эти перчатки защитят пользователя от поражения электрическим током."
	name = "Insulated Gloves"
	icon_state = "yellow"
	item_state = "ygloves"
	siemens_coefficient = 0
	permeability_coefficient = 0.05
	resistance_flags = NONE
	custom_price = PRICE_EXPENSIVE
	custom_premium_price = PRICE_ALMOST_ONE_GRAND
	var/can_be_cut = 1
	var/fingerstrait = TRAIT_CHUNKYFINGERS

/obj/item/clothing/gloves/color/yellow/equipped(mob/user, slot)
	..()
	if(slot == ITEM_SLOT_GLOVES)
		ADD_TRAIT(user, fingerstrait, GLOVE_TRAIT)

/obj/item/clothing/gloves/color/yellow/dropped(mob/user)
	..()
	REMOVE_TRAIT(user, fingerstrait, GLOVE_TRAIT)

/obj/item/toy/sprayoncan
	name = "spray-on insulation applicator"
	desc = "Какая проблема номер один стоит сегодня перед нашей станцией?"
	icon = 'icons/obj/clothing/gloves.dmi'
	icon_state = "sprayoncan"

/obj/item/toy/sprayoncan/afterattack(atom/target, mob/living/carbon/user, proximity)
	if(iscarbon(target) && proximity)
		var/mob/living/carbon/C = target
		var/mob/living/carbon/U = user
		var/success = C.equip_to_slot_if_possible(new /obj/item/clothing/gloves/color/yellow/sprayon, ITEM_SLOT_GLOVES, TRUE, TRUE, clothing_check = TRUE)
		if(success)
			if(C == user)
				C.visible_message("<span class='notice'>[U] sprays their hands with glittery rubber!</span>")
			else
				C.visible_message("<span class='warning'>[U] sprays glittery rubber on the hands of [C]!</span>")
		else
			user.visible_message("<span class='warning'>The rubber fails to stick to [C]'s hands!</span>",
				"<span class='warning'>The rubber fails to stick to [C]'s [(ITEM_SLOT_GLOVES in C.check_obscured_slots()) ? "unexposed" : ""] hands!</span>")

		qdel(src)

/obj/item/clothing/gloves/color/yellow/sprayon
	desc = "Как ты собираешься их снять, ботаник?"
	name = "spray-on insulated gloves"
	icon_state = "sprayon"
	item_state = "sprayon"
	permeability_coefficient = 0
	resistance_flags = ACID_PROOF
	fingerstrait = null
	var/shocks_remaining = 10

/obj/item/clothing/gloves/color/yellow/sprayon/Initialize(mapload)
	.=..()
	ADD_TRAIT(src, TRAIT_NODROP, GLOVE_TRAIT)

/obj/item/clothing/gloves/color/yellow/sprayon/equipped(mob/user, slot)
	. = ..()
	RegisterSignal(user, COMSIG_LIVING_SHOCK_PREVENTED, PROC_REF(Shocked))

/obj/item/clothing/gloves/color/yellow/sprayon/proc/Shocked()
	shocks_remaining--
	if(shocks_remaining < 0)
		qdel(src) //if we run out of uses, the gloves crumble away into nothing, just like my dreams after working with .dm

/obj/item/clothing/gloves/color/yellow/sprayon/dropped()
	.=..()
	qdel(src) //loose nodrop items bad

/obj/item/clothing/gloves/color/fyellow                             //Cheap Chinese Crap
	desc = "Эти перчатки — дешевая подделка заветных перчаток, и это никак не может закончиться плохо."
	name = "budget insulated gloves"
	icon_state = "yellow"
	item_state = "ygloves"
	siemens_coefficient = 1			//Set to a default of 1, gets overridden in New()
	permeability_coefficient = 0.05
	resistance_flags = NONE
	var/can_be_cut = 1

/obj/item/clothing/gloves/color/fyellow/New()
	..()
	siemens_coefficient = pick(0,0.5,0.5,0.5,0.5,0.75,1.5)

/obj/item/clothing/gloves/color/fyellow/old
	desc = "Старые и изношенные утепленные перчатки, надеюсь, они еще работают."
	name = "worn out insulated gloves"

/obj/item/clothing/gloves/color/fyellow/old/Initialize(mapload)
	. = ..()
	siemens_coefficient = pick(0,0,0,0.5,0.5,0.5,0.75)

/obj/item/clothing/gloves/cut
	desc = "Эти перчатки защитили бы пользователя от поражения электрическим током... если бы пальцы были закрыты."
	name = "fingerless insulated gloves"
	icon_state = "yellowcut"
	item_state = "yglovescut"
	siemens_coefficient = 1
	permeability_coefficient = 1
	resistance_flags = NONE
	transfer_prints = TRUE
	strip_mod = 0.8

/obj/item/clothing/gloves/cut/family
	desc = "Старые перчатки, которые ваш прадедушка украл в инженерном отделе много лун назад. В последнее время они пережили трудные времена."
	name = "fingerless insulated gloves"

/obj/item/clothing/gloves/color/yellow/attackby(obj/item/I, mob/user, params)
	if(I.tool_behaviour == TOOL_WIRECUTTER)
		if(can_be_cut && icon_state == initial(icon_state))//only if not dyed
			to_chat(user, "<span class='notice'>You snip the fingertips off of [src].</span>")
			I.play_tool_sound(src)
			new /obj/item/clothing/gloves/cut(drop_location())
			qdel(src)
	..()

/obj/item/clothing/gloves/color/fyellow/attackby(obj/item/I, mob/user, params)
	if(I.tool_behaviour == TOOL_WIRECUTTER)
		if(can_be_cut && icon_state == initial(icon_state))//only if not dyed
			to_chat(user, "<span class='notice'>You snip the fingertips off of [src].</span>")
			I.play_tool_sound(src)
			new /obj/item/clothing/gloves/cut(drop_location())
			qdel(src)
	..()

/obj/item/clothing/gloves/color/black
	desc = "Эти перчатки огнестойкие."
	name = "black gloves"
	icon_state = "black"
	item_state = "blackgloves"
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT
	resistance_flags = NONE
	var/can_be_cut = TRUE
	strip_mod = 1.2

/obj/item/clothing/gloves/color/black/forensic
	desc = "Перчатки детектива. Они не оставляют следов, где их и так уже хватает."
	name = "forensic black gloves"
	icon_state = "black"
	item_state = "blackgloves"
	can_be_cut = FALSE
	transfer_prints = FALSE

/obj/item/clothing/gloves/color/black/attackby(obj/item/I, mob/user, params)
	if(I.tool_behaviour == TOOL_WIRECUTTER)
		if(can_be_cut && icon_state == initial(icon_state))//only if not dyed
			to_chat(user, "<span class='notice'>You snip the fingertips off of [src].</span>")
			I.play_tool_sound(src)
			new /obj/item/clothing/gloves/fingerless(drop_location())
			qdel(src)
	..()

/obj/item/clothing/gloves/color/orange
	name = "orange gloves"
	desc = "Пара перчаток, они ничем особенным не выглядят."
	icon_state = "orange"
	item_state = "orangegloves"

/obj/item/clothing/gloves/color/red
	name = "red gloves"
	desc = "Пара перчаток, они ничем особенным не выглядят."
	icon_state = "red"
	item_state = "redgloves"

/obj/item/clothing/gloves/color/red/insulated
	name = "insulated gloves"
	desc = "Эти перчатки защитят пользователя от поражения электрическим током."
	siemens_coefficient = 0
	permeability_coefficient = 0.05
	resistance_flags = NONE

/obj/item/clothing/gloves/color/rainbow
	name = "rainbow gloves"
	desc = "Пара перчаток, они ничем особенным не выглядят."
	icon_state = "rainbow"
	item_state = "rainbowgloves"

/obj/item/clothing/gloves/color/blue
	name = "blue gloves"
	desc = "Пара перчаток, они ничем особенным не выглядят."
	icon_state = "blue"
	item_state = "bluegloves"

/obj/item/clothing/gloves/color/purple
	name = "purple gloves"
	desc = "Пара перчаток, они ничем особенным не выглядят."
	icon_state = "purple"
	item_state = "purplegloves"

/obj/item/clothing/gloves/color/green
	name = "green gloves"
	desc = "Пара перчаток, они ничем особенным не выглядят."
	icon_state = "green"
	item_state = "greengloves"

/obj/item/clothing/gloves/color/grey
	name = "grey gloves"
	desc = "Пара перчаток, они ничем особенным не выглядят."
	icon_state = "gray"
	item_state = "graygloves"

/obj/item/clothing/gloves/color/light_brown
	name = "light brown gloves"
	desc = "Пара перчаток, они ничем особенным не выглядят."
	icon_state = "lightbrown"
	item_state = "lightbrowngloves"

/obj/item/clothing/gloves/color/brown
	name = "brown gloves"
	desc = "Пара перчаток, они ничем особенным не выглядят."
	icon_state = "brown"
	item_state = "browngloves"

/obj/item/clothing/gloves/color/captain
	desc = "Королевские синие перчатки с красивой золотой отделкой, алмазным противоударным покрытием и встроенным термобарьером. Шикарный."
	name = "captain's gloves"
	icon_state = "captain"
	item_state = "egloves"
	siemens_coefficient = 0
	permeability_coefficient = 0.05
	cold_protection = HANDS
	min_cold_protection_temperature = GLOVES_MIN_TEMP_PROTECT
	heat_protection = HANDS
	max_heat_protection_temperature = GLOVES_MAX_TEMP_PROTECT
	strip_delay = 60
	armor_type = /datum/armor/glove_captain

/obj/item/clothing/gloves/color/latex
	name = "Latex Gloves"
	desc = "Дешёвые стерильные перчатки из латекса. Наночипы, при ношении, дают навыки базовой парамедической подготовки о переносе пациентов."
	icon_state = "latex"
	item_state = "lgloves"
	siemens_coefficient = 0.3
	permeability_coefficient = 0.01
	transfer_prints = TRUE
	resistance_flags = NONE
	var/carrytrait = TRAIT_QUICK_CARRY

/obj/item/clothing/gloves/color/latex/equipped(mob/user, slot)
	..()
	if(slot == ITEM_SLOT_GLOVES)
		ADD_TRAIT(user, carrytrait, GLOVE_TRAIT)

/obj/item/clothing/gloves/color/latex/dropped(mob/user)
	..()
	REMOVE_TRAIT(user, carrytrait, GLOVE_TRAIT)

/obj/item/clothing/gloves/color/latex/nitrile
	name = "nitrile gloves"
	desc = "Стерильные перчатки, более дорогого образца и прочнее латексных. Наночипы, при ношении, дают навыки продвинутой парамедической подготовки о переносе пациентов."
	icon_state = "nitrile"
	item_state = "nitrilegloves"
	transfer_prints = FALSE
	carrytrait = TRAIT_QUICKER_CARRY

/obj/item/clothing/gloves/color/latex/nitrile/infiltrator
	name = "insidious combat gloves"
	desc = "Специализированные боевые перчатки для переноски людей. Передает пользователю тактические знания о похищениях людей с помощью наночипов."
	icon_state = "infiltrator"
	item_state = "infiltrator"
	siemens_coefficient = 0
	permeability_coefficient = 0.3
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/clothing/gloves/color/latex/engineering
	name = "tinker's gloves"
	desc = "Усовершенствованные инженерные перчатки, в которые включены автоматические строительные подпрограммы, позволяющие быстрее строить во время ношения."
	icon = 'icons/obj/clothing/clockwork_garb.dmi'
	icon_state = "clockwork_gauntlets"
	item_state = "clockwork_gauntlets"
	siemens_coefficient = 0.8
	permeability_coefficient = 0.3
	carrytrait = TRAIT_QUICK_BUILD
	custom_materials = list(/datum/material/iron=2000, /datum/material/silver=1500, /datum/material/gold = 1000)

/obj/item/clothing/gloves/color/white
	name = "white gloves"
	desc = "Они выглядят довольно причудливо."
	icon_state = "white"
	item_state = "wgloves"
