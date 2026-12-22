//Copypaste from clothing/suit/toggle but for underwear.

/obj/item/clothing/underwear/shirt/toggle //it should allow us to use togglename(questionmark)
    icon = 'icons/obj/clothing/suits.dmi'
    name = "This item should never be used. Ahelp if you somehow found this."
    var/togglename = null
    var/suittoggled = FALSE

/obj/item/clothing/underwear/shirt/toggle/AltClick(mob/user)
    . = ..()
    if(!user.canUseTopic(src, BE_CLOSE, ismonkey(user)))
        return
    suit_toggle(user)
    return TRUE

/obj/item/clothing/underwear/shirt/toggle/proc/on_toggle(mob/user) // override this, not suit_toggle, which does checks
    to_chat(usr, span_notice("Вы изменили [togglename] на [src]."))

/obj/item/clothing/underwear/shirt/toggle/ui_action_click()
    suit_toggle()

/obj/item/clothing/underwear/shirt/toggle/proc/suit_toggle()
    set src in usr

    if(!can_use(usr))
        return FALSE

    on_toggle(usr)
    if(src.suittoggled)
        src.icon_state = "[initial(icon_state)]"
        src.suittoggled = FALSE
    else if(!src.suittoggled)
        src.icon_state = "[initial(icon_state)]_t"
        src.suittoggled = TRUE
    usr.update_inv_wear_suit()
    for(var/X in actions)
        var/datum/action/A = X
        A.UpdateButtons()

/obj/item/clothing/underwear/shirt/toggle/examine(mob/user)
    . = ..()
    . += "Alt-клик, чтобы изменить [togglename] на [src]."

//Copypaste ends

/obj/item/clothing/underwear/shirt/shoulderless_shirt
	name = "shoulderless shirt"
	desc = "Действительно рубашка без плеч."
	icon = 'modular_bluemoon/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "shoulderless_shirt"
	item_state = "shoulderless_shirt"

/obj/item/clothing/underwear/shirt/garland_bra
	slot_flags = ITEM_SLOT_TOP
	name = "garland bra"
	desc = "Бюстгальтер с рождественской гирляндой."
	icon = 'modular_bluemoon/icons/obj/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mutantrace_variation = STYLE_NO_ANTHRO_ICON
	icon_state = "garland_shirt"
	item_state = "garland_shirt"

/obj/item/clothing/underwear/shirt/cheese
	slot_flags = ITEM_SLOT_TOP
	name = "cheese-kini bra"
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "bra_cheese-kini"

/obj/item/clothing/underwear/shirt/blouse_female
	name = "feminie blouse"
	desc = "Женственная блузка."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "blouse_female"
	under_type = /obj/item/clothing/underwear/shirt
	body_parts_covered = CHEST | ARMS
	slot_flags = ITEM_SLOT_SHIRT
	fitted = NO_FEMALE_UNIFORM

/obj/item/clothing/underwear/shirt/longsleeve_croptop
	name = "longsleeve croptop"
	desc = "Укороченный топ с длинными рукавами."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "longsleeve_croptop"
	under_type = /obj/item/clothing/underwear/shirt
	body_parts_covered = CHEST | ARMS
	slot_flags = ITEM_SLOT_TOP

/obj/item/clothing/underwear/shirt/longsleeve_croptop_female
	name = "feminie longsleeve croptop"
	desc = "Укороченный топ с длинными рукавами. Этот вариант создан для женщин."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "longsleeve_croptop_female"
	under_type = /obj/item/clothing/underwear/shirt
	body_parts_covered = CHEST | ARMS
	slot_flags = ITEM_SLOT_TOP
	fitted = NO_FEMALE_UNIFORM

/obj/item/clothing/underwear/shirt/formalshirt
	name = "formal shirt"
	desc = "Формальная рубашка."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "formalshirt"
	body_parts_covered = CHEST | ARMS

/obj/item/clothing/underwear/shirt/poly_shirt
	name = "polychromic shirt"
	desc = "Полихромная рубашка с длинными рукавами."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "poly_shirt"
	body_parts_covered = CHEST | ARMS
	var/polychromic = TRUE

/obj/item/clothing/underwear/shirt/poly_shirt/ComponentInitialize()
	. = ..()
	if(polychromic)
		AddElement(/datum/element/polychromic, list("#ffffff"), 1)

/obj/item/clothing/underwear/shirt/poly_lightshirt
	name = "polychromic light shirt"
	desc = "Легкая полихромная рубашка без длинных рукавов."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "poly_lightshirt"
	body_parts_covered = CHEST | ARMS
	var/polychromic = TRUE

/obj/item/clothing/underwear/shirt/poly_lightshirt/ComponentInitialize()
	. = ..()
	if(polychromic)
		AddElement(/datum/element/polychromic, list("#ffffff"), 1)

/obj/item/clothing/underwear/shirt/formalshirt_light
	name = "light formal shirt"
	desc = "Легкая строгая рубашка без рукавов."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "formalshirt_light"
	body_parts_covered = CHEST

/obj/item/clothing/underwear/shirt/transparent_top
	slot_flags = ITEM_SLOT_TOP
	name = "transparent top"
	desc = "Прозрачный топ, созданный для наложниц и танцовщиц живота!"
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "transparent_top"
	body_parts_covered = CHEST

/obj/item/clothing/underwear/shirt/poly_corset
	slot_flags = ITEM_SLOT_TOP
	name = "polychromic corset"
	desc = "Полихромный корсет. НаноТрейзен не несет ответственности за повреждение органов."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "poly_corset"
	body_parts_covered = CHEST
	var/polychromic = TRUE

/obj/item/clothing/underwear/shirt/poly_corset/ComponentInitialize()
	. = ..()
	if(polychromic)
		AddElement(/datum/element/polychromic, list("#ffffff"), 1)

/obj/item/clothing/underwear/shirt/revealing_shirt
	name = "revealing shirt"
	desc = "Сексуальная офисная униформа с низкой укороченной передней частью, позволяющей продемонстрировать грудь или бюстгальтер."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "revealing_shirt"
	body_parts_covered = ARMS
	fitted = NO_FEMALE_UNIFORM

/obj/item/clothing/underwear/shirt/poly_shortertop
	slot_flags = ITEM_SLOT_TOP
	name = "polychromic short top"
	desc = "Короткий полихромный топ."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "poly_shortertop"
	body_parts_covered = CHEST
	var/polychromic = TRUE

/obj/item/clothing/underwear/shirt/poly_shortertop/ComponentInitialize()
	. = ..()
	if(polychromic)
		AddElement(/datum/element/polychromic, list("#ffffff"), 1)

/obj/item/clothing/underwear/shirt/formalshirt_thin
	name = "thin formal shirt"
	desc = "Деловая рубашка из тонкого материала."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "formalshirt_thin"
	body_parts_covered = CHEST | ARMS

/obj/item/clothing/underwear/shirt/poly_mesh
	slot_flags = ITEM_SLOT_TOP
	name = "polychromic mesh top"
	desc = "Прозрачный полихромный топ для тех, кто любит стильно обнажать грудь. С колготками отлично!"
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "poly_mesh"
	body_parts_covered = CHEST
	var/polychromic = TRUE

/obj/item/clothing/underwear/shirt/poly_mesh/ComponentInitialize()
	. = ..()
	if(polychromic)
		AddElement(/datum/element/polychromic, list("#ffffff"), 1)

/obj/item/clothing/underwear/shirt/poly_sweater
	name = "polychromic sweater"
	desc = "Полихромный свитер."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "poly_sweater"
	body_parts_covered = CHEST | ARMS
	var/polychromic = TRUE

/obj/item/clothing/underwear/shirt/poly_sweater/ComponentInitialize()
	. = ..()
	if(polychromic)
		AddElement(/datum/element/polychromic, list("#ffffff"), 1)

/obj/item/clothing/underwear/shirt/poly_sweater/verb/worn_layer()
	set name = "Change worn layer"
	set category = "Object"
	set src in usr
	if(iscarbon(usr) && usr.get_item_by_slot(ITEM_SLOT_SHIRT) == src)
		to_chat(span_notice("You must take it off first!"))
		return
	else
		var/choice = tgui_alert(usr, "Select worn layer.", "Layer", list("Accessory", "Undershirt",  "Uniform"))
		switch(choice)
			if("Accessory")
				new /obj/item/clothing/accessory/poly_sweater(usr.loc)
				for(var/obj/item/clothing/accessory/poly_sweater/C in usr.loc)
					C.color = src.color
					C.name = src.name
					C.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Undershirt")
				new /obj/item/clothing/underwear/shirt/poly_sweater(usr.loc)
				for(var/obj/item/clothing/underwear/shirt/poly_sweater/A in usr.loc)
					A.color = src.color
					A.name = src.name
					A.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Uniform")
				new /obj/item/clothing/under/poly_sweater(usr.loc)
				for(var/obj/item/clothing/under/poly_sweater/U in usr.loc)
					U.color = src.color
					U.name = src.name
					U.desc = src.desc
				to_chat(usr, span_notice("Now wearing as uniform!"))
				qdel(src)

/obj/item/clothing/underwear/shirt/poly_sweater_shoulderless
	name = "shoulderless polychromic sweater"
	desc = "Полихромный свитер создан для девушек, которые любят блистать плечами."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "poly_sweater_shoulderless"
	body_parts_covered = CHEST | ARMS
	var/polychromic = TRUE

/obj/item/clothing/underwear/shirt/poly_sweater_shoulderless/ComponentInitialize()
	. = ..()
	if(polychromic)
		AddElement(/datum/element/polychromic, list("#ffffff"), 1)

/obj/item/clothing/underwear/shirt/poly_sweater_shoulderless/verb/worn_layer()
	set name = "Change worn layer"
	set category = "Object"
	set src in usr
	if(iscarbon(usr) && usr.get_item_by_slot(ITEM_SLOT_SHIRT) == src)
		to_chat(span_notice("You must take it off first!"))
		return
	else
		var/choice = tgui_alert(usr, "Select worn layer.", "Layer", list("Accessory", "Undershirt",  "Uniform"))
		switch(choice)
			if("Accessory")
				new /obj/item/clothing/accessory/poly_sweater_shoulderless(usr.loc)
				for(var/obj/item/clothing/accessory/poly_sweater_shoulderless/C in usr.loc)
					C.color = src.color
					C.name = src.name
					C.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Undershirt")
				new /obj/item/clothing/underwear/shirt/poly_sweater_shoulderless(usr.loc)
				for(var/obj/item/clothing/underwear/shirt/poly_sweater_shoulderless/A in usr.loc)
					A.color = src.color
					A.name = src.name
					A.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Uniform")
				new /obj/item/clothing/under/poly_sweater_shoulderless(usr.loc)
				for(var/obj/item/clothing/under/poly_sweater_shoulderless/U in usr.loc)
					U.color = src.color
					U.name = src.name
					U.desc = src.desc
				to_chat(usr, span_notice("Now wearing as uniform!"))
				qdel(src)

/obj/item/clothing/underwear/shirt/poly_sweater_shoulderlessalt
	name = "shoulderless polychromic sweater alt"
	desc = "Полихромный свитер создан для девушек, которые любят блистать плечами."
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "poly_sweater_shoulderlessalt"
	body_parts_covered = CHEST | ARMS
	var/polychromic = TRUE

/obj/item/clothing/underwear/shirt/poly_sweater_shoulderlessalt/ComponentInitialize()
	. = ..()
	if(polychromic)
		AddElement(/datum/element/polychromic, list("#ffffff"), 1)

/obj/item/clothing/underwear/shirt/poly_sweater_shoulderlessalt/verb/worn_layer()
	set name = "Change worn layer"
	set category = "Object"
	set src in usr
	if(iscarbon(usr) && usr.get_item_by_slot(ITEM_SLOT_SHIRT) == src)
		to_chat(span_notice("You must take it off first!"))
		return
	else
		var/choice = tgui_alert(usr, "Select worn layer.", "Layer", list("Accessory", "Undershirt",  "Uniform"))
		switch(choice)
			if("Accessory")
				new /obj/item/clothing/accessory/poly_sweater_shoulderlessalt(usr.loc)
				for(var/obj/item/clothing/accessory/poly_sweater_shoulderlessalt/C in usr.loc)
					C.color = src.color
					C.name = src.name
					C.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Undershirt")
				new /obj/item/clothing/underwear/shirt/poly_sweater_shoulderlessalt(usr.loc)
				for(var/obj/item/clothing/underwear/shirt/poly_sweater_shoulderlessalt/A in usr.loc)
					A.color = src.color
					A.name = src.name
					A.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Uniform")
				new /obj/item/clothing/under/poly_sweater_shoulderlessalt(usr.loc)
				for(var/obj/item/clothing/under/poly_sweater_shoulderlessalt/U in usr.loc)
					U.color = src.color
					U.name = src.name
					U.desc = src.desc
				to_chat(usr, span_notice("Now wearing as uniform!"))
				qdel(src)

/obj/item/clothing/underwear/shirt/poly_keyholesweater
	name = "polychromic keyhole sweater"
	desc = "Какой вообще в этом смысл?"
	icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/underwear.dmi'
	icon_state = "poly_keyholesweater"
	body_parts_covered = CHEST | ARMS
	var/polychromic = TRUE

/obj/item/clothing/underwear/shirt/poly_keyholesweater/ComponentInitialize()
	. = ..()
	if(polychromic)
		AddElement(/datum/element/polychromic, list("#ffffff"), 1)

/obj/item/clothing/underwear/shirt/poly_keyholesweater/verb/worn_layer()
	set name = "Change worn layer"
	set category = "Object"
	set src in usr
	if(iscarbon(usr) && usr.get_item_by_slot(ITEM_SLOT_SHIRT) == src)
		to_chat(span_notice("You must take it off first!"))
		return
	else
		var/choice = tgui_alert(usr, "Select worn layer.", "Layer", list("Accessory", "Undershirt",  "Uniform"))
		switch(choice)
			if("Accessory")
				new /obj/item/clothing/accessory/poly_keyholesweater(usr.loc)
				for(var/obj/item/clothing/accessory/poly_keyholesweater/C in usr.loc)
					C.color = src.color
					C.name = src.name
					C.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Undershirt")
				new /obj/item/clothing/underwear/shirt/poly_keyholesweater(usr.loc)
				for(var/obj/item/clothing/underwear/shirt/poly_keyholesweater/A in usr.loc)
					A.color = src.color
					A.name = src.name
					A.desc = src.desc
				to_chat(usr, span_notice("Now wearing as undershirt!"))
				qdel(src)
			if("Uniform")
				new /obj/item/clothing/under/poly_keyholesweater(usr.loc)
				for(var/obj/item/clothing/under/poly_keyholesweater/U in usr.loc)
					U.color = src.color
					U.name = src.name
					U.desc = src.desc
				to_chat(usr, span_notice("Now wearing as uniform!"))
				qdel(src)
