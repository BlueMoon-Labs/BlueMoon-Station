/obj/item/teleportation_scroll
	name = "scroll of teleportation"
	desc = "A scroll for moving around."
	icon = 'icons/obj/wizard.dmi'
	icon_state = "scroll"
	var/uses = 4
	w_class = WEIGHT_CLASS_SMALL
	item_state = "paper"
	throw_speed = 3
	throw_range = 7
	resistance_flags = FLAMMABLE

/obj/item/teleportation_scroll/apprentice
	name = "lesser scroll of teleportation"
	uses = 1



/obj/item/teleportation_scroll/attack_self(mob/user)
	ui_interact(user)

/obj/item/teleportation_scroll/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/teleportation_scroll/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, "Свиток телепортации")

/obj/item/teleportation_scroll/ui_data(mob/user)
	return list("sections" = list(tgui_menu_section("Телепортация", list(
		tgui_menu_row("Осталось использований", uses, list(tgui_menu_button("Телепортироваться", "teleport", disabled = !uses)))
	), "Не забудьте снаряжение: оно необходимо для большинства заклинаний. С уважением, Федерация волшебников.")))

/obj/item/teleportation_scroll/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if(action != "teleport" || !ishuman(usr) || !usr.is_holding(src) || !uses)
		return
	teleportscroll(usr)
	return TRUE

/obj/item/teleportation_scroll/proc/teleportscroll(mob/user)

	var/A

	A = tgui_input_list(user, "Выберите область назначения.", "Телепортация", GLOB.teleportlocs)
	if(!src || QDELETED(src) || !user || !user.is_holding(src) || user.incapacitated() || !A || !uses)
		return
	var/area/thearea = GLOB.teleportlocs[A]

	var/datum/effect_system/smoke_spread/smoke = new
	smoke.set_up(2, user.loc)
	smoke.attach(user)
	smoke.start()
	var/list/L = list()
	for(var/turf/T in get_area_turfs(thearea.type))
		if(!is_blocked_turf(T))
			L += T

	if(!L.len)
		to_chat(user, "The spell matrix was unable to locate a suitable teleport destination for an unknown reason. Sorry.")
		return

	if(do_teleport(user, pick(L), forceMove = TRUE, channel = TELEPORT_CHANNEL_MAGIC, forced = TRUE))
		smoke.start()
		uses--
	else
		to_chat(user, "The spell matrix was disrupted by something near the destination.")
