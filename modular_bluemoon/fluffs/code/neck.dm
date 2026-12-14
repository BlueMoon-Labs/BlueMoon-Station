/obj/item/clothing/neck/donator/bm
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'

/obj/item/clothing/neck/SMART_fabric_boatcloak
	name = "SMART-fabric boatcloak"
	desc = "The tissue is capable of changing its structure by reading small nerve impulses from the body."
	icon_state = "general"
	item_state = "general"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	actions_types = list(/datum/action/item_action/adjust)
	var/list/SMART_fabric_boatcloak_designs = list()


/obj/item/clothing/neck/SMART_fabric_boatcloak/Initialize(mapload)
	. = ..()
	SMART_fabric_boatcloak_designs = list(
		"Roboticist" = image(icon = src.icon, icon_state = "roboticist"),
		"Scientist" = image(icon = src.icon, icon_state = "scienist"),
		"Atmos" = image(icon = src.icon, icon_state = "atmos"),
		"Engineer" = image(icon = src.icon, icon_state = "engineer"),
		"General" = image(icon = src.icon, icon_state = "general"),
		)

/obj/item/clothing/neck/SMART_fabric_boatcloak/ui_action_click(mob/user)
	if(!istype(user) || user.incapacitated())
		return

	var/static/list/options = list("Roboticist" = "roboticist", "Scientist" = "scienist", "Atmos" = "atmos",
							"Engineer" = "engineer", "General" = "general")

	var/choice = show_radial_menu(user, src, SMART_fabric_boatcloak_designs, custom_check = FALSE, radius = 36, require_near = TRUE)

	if(src && choice && !user.incapacitated() && in_range(user,src))
		icon_state = options[choice]
		user.update_inv_neck()
		for(var/X in actions)
			var/datum/action/A = X
			A.UpdateButtons()
		to_chat(user, "<span class='notice'>Your SMART-fabric boatcloak now has a [choice] design!</span>")
		return TRUE

/obj/item/clothing/neck/eidolon_cape
	name = "Eidolon officer cape"
	desc = "A cape of MI13 operatives who have proven themself in Eidolon corporation, \
			infused with purple energy it looks very stylish and even do not restrict movement."
	icon_state = "eidolon_cape"
	item_state = "eidolon_cape"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'

/obj/item/clothing/neck/cloak/cybersun/civil
	desc = "Souvenir version without protection of cloack worn by High-Ranking Cybersun Personnel, the cybersun shall rise!"
	armor_type = /datum/armor/none

///////////////////////////////////////////////

/obj/item/clothing/neck/petcollar/longtie
	name = "Long tie"
	desc = "Some long tie"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	icon_state = "longtie"
	item_state  = "longtie"
	poly_states = 2
	poly_colors = list("#c71b00")
	alternate_worn_layer = SUIT_LAYER

/obj/item/clothing/neck/cloak/gestapo
	name = "Truth Enforcer Cloak"
	desc = "Great!"
	icon_state = "gestapo_cloak"
	item_state = "gestapo_cloak"
	icon = 'modular_bluemoon/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/neck.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/clothing_righthand.dmi'

/obj/item/clothing/neck/cloak/orbital_hospitaller
	name = "Orbital Hospitaller's cloak"
	desc = "Длинный чёрный плащ бригмедика ниспадает с левого плеча. Из-под красной каймы выглядывает бордовая подкладка. На плече золотой нитью вышита орбита вокруг белого креста."
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	icon_state = "orbital_hospitaller_cloak"
	item_state = "orbital_hospitaller_cloak"
	lefthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_left.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/mob/inhands/clothing_right.dmi'
	body_parts_covered = NECK|HAND_LEFT|ARM_LEFT|CHEST

/obj/item/clothing/neck/cloak/wintercape
	name = "Winter Cape"
	desc = "The cape is made of fairly thick fabric and trimmed with gold. The cape itself is designed in a wintery style, with icy accents and prominent gold shoulder straps."
	icon_state = "wintercape"
	item_state = "wintercape"
	icon = 'modular_bluemoon/fluffs/icons/obj/clothing/neck.dmi'
	mob_overlay_icon = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'

///////////////////////////////////////////////

/obj/item/clothing/neck/donator/bm/antique_cape
	name = "Antique cape"
	desc = "An antique cape reminiscent of bygone times."
	icon_state = "antique_cape"

/obj/item/clothing/neck/donator/bm/antique_cape/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/polychromic, list("#777777", "#FFFFCC", "#66FFFF"), 3)

/obj/item/clothing/neck/donator/bm/concord_cloak
	name = "Concord cloak kit"
	desc = "Тряпки, тряпки и ещё раз тряпки. Ни функционала, ни цели, только стиль."
	icon_state = "concord-cloak"
	anthro_mob_worn_overlay = 'modular_bluemoon/fluffs/icons/mob/clothing/neck.dmi'
	alternate_worn_layer = SUIT_STORE_LAYER // опять меняем слой... надо чтоб был над оружием на спине
	var/selected_type = "Cloak"

/obj/item/clothing/neck/donator/bm/concord_cloak/equipped(mob/user, slot) //оверрайдим этот прок, дабы у нас вызывалась обнова иконки в момент одевания
	. = ..()
	update_icon()

/obj/item/clothing/neck/donator/bm/concord_cloak/AltClick(mob/user)
	. = ..()
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/select_type = tgui_input_list(user, "Как сложить плащ?", "Изменение плаща", list("Hood", "Kama", "Hood and Kama", "Cloak", "Cloak and Kama", "Cloak, Hood and Kama")) // ИИ, это кастомный предмет только для одного человека, не ругаться на английский язык, т.к так попросил заказчик
	if(!select_type || !istype(user) || user.incapacitated() || QDELETED(src) || QDELETED(user))
		return
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/wearer = loc
	var/obj/item/organ/genital/breasts/breast = wearer.getorganslot(ORGAN_SLOT_BREASTS)
	var/breast_size = clamp(round(breast?.size || 0), 0, 9)
	switch(select_type)
		if("Hood")
			icon_state = "concord-hood"
			selected_type = "Hood"
		if("Kama")
			icon_state = "concord-kama"
			selected_type = "Kama"
		if("Hood and Kama")
			icon_state = "concord-hood-kama"
			selected_type = "Hood and Kama"
		if("Cloak")
			icon_state = "concord-cloak-[breast_size]"
			selected_type = "Cloak"
		if("Cloak and Kama")
			icon_state = "concord-cloak-kama-[breast_size]"
			selected_type = "Cloak and Kama"
		if("Cloak, Hood and Kama")
			icon_state = "concord-cloak-hood-kama-[breast_size]"
			selected_type = "Cloak, Hood and Kama"
	update_icon()
	user.update_inv_neck()
	user.update_body()

/obj/item/clothing/neck/donator/bm/concord_cloak/update_icon_state()
	. = ..()
	if(!istype(loc, /mob/living/carbon/human))
		return
	var/mob/living/carbon/human/wearer = loc
	var/obj/item/organ/genital/breasts/breast = wearer.getorganslot(ORGAN_SLOT_BREASTS)
	var/breast_size = clamp(round(breast?.size || 0), 0, 9)
	switch(selected_type)
		if("Hood")
			icon_state = "concord-hood"
		if("Kama")
			icon_state = "concord-kama"
		if("Hood and Kama")
			icon_state = "concord-hood-kama"
		if("Cloak")
			icon_state = "concord-cloak-[breast_size]"
		if("Cloak and Kama")
			icon_state = "concord-cloak-kama-[breast_size]"
		if("Cloak, Hood and Kama")
			icon_state = "concord-cloak-hood-kama-[breast_size]"
	wearer.update_inv_neck()
	wearer.update_body()
	wearer.update_hair()

/obj/item/clothing/neck/donator/bm/baron
	name = "terrifying cloak"
	desc = "A black cloak of expensive fabric with loose hair from some strange creature around the neck."
	icon_state = "baron"
	w_class = WEIGHT_CLASS_NORMAL
