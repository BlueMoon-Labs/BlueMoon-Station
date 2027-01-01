/obj/item/implantpad
	name = "implantpad"
	desc = "Используется для модификации имплантатов."
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "implantpad-0"
	item_state = "electronic"
	lefthand_file = 'icons/mob/inhands/misc/devices_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/devices_righthand.dmi'
	throw_speed = 3
	throw_range = 5
	w_class = WEIGHT_CLASS_SMALL
	var/obj/item/implantcase/case = null
	var/broadcasting = null
	var/listening = 1

/obj/item/implantpad/examine(mob/user)
	. = ..()
	if(case)
		. += "<span class='notice'>Alt-click [src] to remove the inserted implant case.</span>"

/obj/item/implantpad/update_icon_state()
	icon_state = "implantpad-[case ? TRUE : FALSE]"

/obj/item/implantpad/AltClick(mob/user)
	. = ..()
	if(case && user.can_hold_items() && user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		user.put_in_hands(case)

		case.add_fingerprint(user)
		case = null

		add_fingerprint(user)
		update_icon()
		return TRUE

/obj/item/implantpad/attackby(obj/item/implantcase/C, mob/user, params)
	if(istype(C))
		if(!case && user.transferItemToLoc(C, src))
			case = C
			update_icon()
	else
		return ..()

/obj/item/implantpad/attack_self(mob/user)
	ui_interact(user)

/obj/item/implantpad/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, "Считыватель имплантов")

/obj/item/implantpad/ui_data(mob/user)
	var/details = "Вставьте футляр с имплантом."
	if(case)
		if(case.imp)
			if(istype(case.imp, /obj/item/implant))
				details = html_decode(strip_html(replacetext(replacetext(case.imp.get_data(), "<BR>", "\n"), "<br>", "\n"), 0))
		else
			details = "Футляр пуст."
	return list("sections" = list(tgui_menu_section("Сведения об импланте", list(), details)))
