//GUNCASES//
/obj/structure/guncase
	name = "gun locker"
	desc = "Шкафчик, в котором хранится оружие."
	icon = 'icons/obj/closet.dmi'
	icon_state = "shotguncase"
	anchored = FALSE
	density = TRUE
	opacity = 0
	var/case_type = ""
	var/gun_category = /obj/item/gun
	var/open = TRUE
	var/capacity = 4

/obj/structure/guncase/Initialize(mapload)
	. = ..()
	if(mapload)
		for(var/obj/item/I in loc.contents)
			if(istype(I, gun_category))
				I.forceMove(src)
			if(contents.len >= capacity)
				break
	update_icon()

/obj/structure/guncase/update_overlays()
	. = ..()
	if(case_type && LAZYLEN(contents))
		var/mutable_appearance/gun_overlay = mutable_appearance(icon, case_type)
		for(var/i in 1 to contents.len)
			gun_overlay.pixel_x = 3 * (i - 1)
			. += gun_overlay
	if(open)
		. += "[icon_state]_open"
	else
		. += "[icon_state]_door"

/obj/structure/guncase/attackby(obj/item/I, mob/user, params)
	if(iscyborg(user) || isalien(user))
		return
	if(istype(I, gun_category) && open)
		if(LAZYLEN(contents) < capacity)
			if(!user.transferItemToLoc(I, src))
				return
			to_chat(user, "<span class='notice'>You place [I] in [src].</span>")
			update_icon()
		else
			to_chat(user, "<span class='warning'>[src] is full.</span>")
		return

	else if(user.a_intent != INTENT_HARM)
		open = !open
		update_icon()
	else
		return ..()

/obj/structure/guncase/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(iscyborg(user) || isalien(user))
		return
	if(contents.len && open)
		ShowWindow(user)
	else
		open = !open
		update_icon()

/obj/structure/guncase/proc/ShowWindow(mob/user)
	ui_interact(user)

/obj/structure/guncase/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, name)

/obj/structure/guncase/ui_data(mob/user)
	var/list/rows = list()
	if(open)
		for(var/obj/item/item in contents)
			rows += list(tgui_menu_row(item.name, null, list(tgui_menu_button("Взять", "retrieve", list("ref" = REF(item))))))
	return list("sections" = list(tgui_menu_section("Оружие", rows, open ? null : "Шкаф закрыт.")))

/obj/structure/guncase/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if(action == "retrieve")
		var/obj/item/O = locate(params["ref"]) in contents
		if(!O || !istype(O))
			return
		if(!usr.canUseTopic(src, BE_CLOSE) || !open)
			return
		if(ishuman(usr))
			if(!usr.put_in_hands(O))
				O.forceMove(get_turf(src))
			update_icon()
			return TRUE

/obj/structure/guncase/handle_atom_del(atom/A)
	update_icon()

/obj/structure/guncase/contents_explosion(severity, target, origin)
	for(var/atom/A in contents)
		A.ex_act(severity++, target, origin)
		CHECK_TICK

/obj/structure/guncase/shotgun
	name = "shotgun locker"
	desc = "Шкафчик, в котором хранятся дробовики."
	case_type = "shotgun"
	gun_category = /obj/item/gun/ballistic/shotgun

/obj/structure/guncase/ecase
	name = "energy gun locker"
	desc = "Шкафчик, в котором хранятся энергетические пушки."
	icon_state = "ecase"
	case_type = "egun"
	gun_category = /obj/item/gun/energy/e_gun
