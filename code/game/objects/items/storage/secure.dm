/*
 *	Absorbs /obj/item/secstorage.
 *	Reimplements it only slightly to use existing storage functionality.
 *
 *	Contains:
 *		Secure Briefcase
 *		Wall Safe
 */

// -----------------------------
//         Generic Item
// -----------------------------
/obj/item/storage/secure
	name = "secstorage"
	var/icon_locking = null //"secureb"
	var/icon_sparking = null //"securespark"
	var/icon_opened = null //"secure0"
	var/code = ""
	var/l_code = null
	var/l_set = 0
	var/l_setshort = 0
	var/l_hacking = 0
	var/open = FALSE
	w_class = WEIGHT_CLASS_NORMAL
	desc = "Этого не должно существовать. Если да, создайте отчет о проблеме."

/obj/item/storage/secure/Initialize(mapload)
	. = ..()
	update_icon()

/obj/item/storage/secure/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_w_class = WEIGHT_CLASS_SMALL
	STR.max_combined_w_class = 14

/obj/item/storage/secure/examine(mob/user)
	. = ..()
	. += "The service panel is currently <b>[open ? span_warning("unscrewed") : "screwed shut"]</b>."

/obj/item/storage/secure/update_icon_state()
	. = ..()
	var/chosen_state
	if(l_hacking)
		chosen_state = icon_locking
	else
		chosen_state = SEND_SIGNAL(src, COMSIG_IS_STORAGE_LOCKED) ? initial(icon_state) : icon_opened
	icon_state = chosen_state ? chosen_state : initial(icon_state)

/obj/item/storage/secure/attackby(obj/item/W, mob/user, params)
	if(SEND_SIGNAL(src, COMSIG_IS_STORAGE_LOCKED))
		if(W.tool_behaviour == TOOL_SCREWDRIVER)
			if (W.use_tool(src, user, 20))
				open =! open
				to_chat(user, "<span class='notice'>You [open ? "open" : "close"] the service panel.</span>")
			return
		if(W.tool_behaviour == TOOL_WIRECUTTER)
			to_chat(user, "<span class='danger'>[src] is protected from this sort of tampering, yet it appears the internal memory wires can still be <b>pulsed</b>.</span>")
		if((W.tool_behaviour == TOOL_MULTITOOL) && (!l_hacking))
			if(open == 1)
				to_chat(user, "<span class='danger'>Now attempting to reset internal memory, please hold.</span>")
				l_hacking = 1
				update_icon()
				if (W.use_tool(src, user, 400))
					to_chat(user, "<span class='danger'>Internal memory reset - lock has been disengaged.</span>")
					l_set = 0
					l_hacking = 0
				else
					l_hacking = 0
				update_icon()
			else
				to_chat(user, "<span class='notice'>You must <b>unscrew</b> the service panel before you can pulse the wiring.</span>")
			return
		//At this point you have exhausted all the special things to do when locked
		// ... but it's still locked.
		return

	// -> storage/attackby() what with handle insertion, etc
	return ..()

/obj/item/storage/secure/attack_self(mob/user)
	ui_interact(user)

/obj/item/storage/secure/ui_interact(mob/user, datum/tgui/ui)
	open_simple_menu(user, ui, "Кодовый замок")

/obj/item/storage/secure/ui_data(mob/user)
	var/locked = SEND_SIGNAL(src, COMSIG_IS_STORAGE_LOCKED)
	var/list/rows = list(tgui_menu_row("Состояние", locked ? "Закрыт" : "Открыт"), tgui_menu_row("Ввод", locked ? code : "*****"))
	for(var/first in list(1, 4, 7))
		var/list/buttons = list()
		for(var/digit in first to first + 2)
			buttons += list(tgui_menu_button("[digit]", "key", list("key" = "[digit]")))
		rows += list(tgui_menu_row("", null, buttons))
	rows += list(tgui_menu_row("", null, list(
		tgui_menu_button("Сброс / закрыть", "key", list("key" = "R")),
		tgui_menu_button("0", "key", list("key" = "0")),
		tgui_menu_button("Ввод", "key", list("key" = "E"))
	)))
	var/notice = l_setshort ? "Ошибка системы памяти: 6040 201." : (!l_set ? "Задайте новый пятизначный код." : null)
	return list("sections" = list(tgui_menu_section("Замок", rows, notice)))

/obj/item/storage/secure/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return
	if ((usr.stat || usr.restrained()) || (get_dist(src, usr) > 1))
		return
	var/key = params["key"]
	if(action != "key" || !(key in list("0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "R", "E")))
		return
	if(key)
		if(key == "E")
			if ((l_set == 0) && (length(code) == 5) && (!l_setshort) && (code != "ERROR"))
				l_code = code
				l_set = 1
			else if ((code == l_code) && (l_set == 1))
				SEND_SIGNAL(src, COMSIG_TRY_STORAGE_SET_LOCKSTATE, FALSE)
				update_icon()
				code = null
			else
				code = "ERROR"
		else
			if ((key == "R") && (!l_setshort))
				SEND_SIGNAL(src, COMSIG_TRY_STORAGE_SET_LOCKSTATE, TRUE)
				update_icon()
				code = null
				SEND_SIGNAL(src, COMSIG_TRY_STORAGE_HIDE_FROM, usr)
			else
				code += key
				if (length(code) > 5)
					code = "ERROR"
		add_fingerprint(usr)
	return TRUE


// -----------------------------
//        Secure Briefcase
// -----------------------------
/obj/item/storage/secure/briefcase
	name = "secure briefcase"
	icon = 'icons/obj/storage.dmi'
	icon_state = "secure"
	item_state = "sec-case"
	lefthand_file = 'icons/mob/inhands/equipment/briefcase_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/briefcase_righthand.dmi'
	desc = "Большой портфель с цифровым замком."
	force = 8
	hitsound = "swing_hit"
	throw_speed = 2
	throw_range = 4
	w_class = WEIGHT_CLASS_BULKY
	attack_verb = list("bashed", "battered", "bludgeoned", "thrashed", "whacked")

/obj/item/storage/secure/briefcase/PopulateContents()
	new /obj/item/paper(src)
	new /obj/item/pen(src)
	new /obj/item/storage/box/gum/happiness(src)

/obj/item/storage/secure/briefcase/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.max_combined_w_class = 21
	STR.max_w_class = WEIGHT_CLASS_NORMAL

//Syndie variant of Secure Briefcase. Contains space cash, slightly more robust.
/obj/item/storage/secure/briefcase/syndie
	force = 15

/obj/item/storage/secure/briefcase/syndie/PopulateContents()
	..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	for(var/i = 0, i < STR.max_items - 2, i++)
		new /obj/item/stack/spacecash/c1000(src)
		new /obj/item/stack/spacecash/c1000(src)
/obj/item/storage/secure/briefcase/mws_pack
	name = "\improper \'MWS\' gun kit"
	desc = "Кейс для хранения универсального пистолета. Час разнообразия!"

/obj/item/storage/secure/briefcase/mws_pack/PopulateContents()
	new /obj/item/gun/ballistic/revolver/mws(src)
	new /obj/item/ammo_box/magazine/mws_mag(src)
	for(var/path in subtypesof(/obj/item/ammo_casing/mws_batt))
		new path(src)

/obj/item/storage/secure/briefcase/hos/mws_pack_hos
	name = "\improper \'MWS\' gun kit"
	desc = "Кейс для хранения универсального пистолета. Час разнообразия!"

/obj/item/storage/secure/briefcase/hos/mws_pack_hos/PopulateContents()
	new /obj/item/gun/ballistic/revolver/mws(src)
	new /obj/item/ammo_box/magazine/mws_mag(src)
	new /obj/item/ammo_box/magazine/mws_mag(src)
	new /obj/item/ammo_box/magazine/mws_mag(src)
	new /obj/item/ammo_casing/mws_batt/stun(src)
	new /obj/item/ammo_casing/mws_batt/stun(src)
	new /obj/item/ammo_casing/mws_batt/stun(src)
	new /obj/item/ammo_casing/mws_batt/lethal(src)
	new /obj/item/ammo_casing/mws_batt/lethal(src)
	new /obj/item/ammo_casing/mws_batt/xray(src)
	new /obj/item/ammo_casing/mws_batt/xray(src)
	new /obj/item/ammo_casing/mws_batt/ion(src)
	new /obj/item/ammo_casing/mws_batt/taser(src)

/obj/item/storage/secure/briefcase/hos/multiphase_box
	name = "\improper X-01 Multiphase energy gun box"
	desc = "Кейс для хранения высокотехнологичного энергетического оружия."

/obj/item/storage/secure/briefcase/hos/multiphase_box/PopulateContents()
	new /obj/item/gun/energy/e_gun/hos(src)

/obj/item/storage/secure/briefcase/hos/katyusha
	name = "\improper Katysha shotgun box"
	desc = "Кейс для хранения высокотехнологичного огнестрельного оружия."

/obj/item/storage/secure/briefcase/hos/katyusha/PopulateContents()
	new /obj/item/gun/ballistic/automatic/shotgun/katyusha(src)
	new /obj/item/ammo_box/magazine/katyusha/buckshot(src)
	new /obj/item/ammo_box/magazine/katyusha/buckshot(src)

/* /obj/item/storage/secure/briefcase/hos/cqc_implant
	name = "\improper CQC implanter box"
	desc = "Kept you waitin, huh?."

/* /obj/item/storage/secure/briefcase/hos/cqc_implant/PopulateContents()
	new /obj/item/implanter/cqc(src) */ */

// -----------------------------
//        Secure Safe
// -----------------------------

/obj/item/storage/secure/safe
	name = "secure safe"
	icon = 'icons/obj/storage.dmi'
	plane = ABOVE_WALL_PLANE
	icon_state = "safe"
	icon_opened = "safe0"
	icon_locking = "safeb"
	icon_sparking = "safespark"
	desc = "Отлично защищает вещи от грязных рук."
	force = 8
	w_class = WEIGHT_CLASS_GIGANTIC
	anchored = TRUE
	density = FALSE

/obj/item/storage/secure/safe/ComponentInitialize()
	. = ..()
	var/datum/component/storage/STR = GetComponent(/datum/component/storage)
	STR.cant_hold = typecacheof(list(/obj/item/storage/secure/briefcase))
	STR.max_w_class = 8						//??

/obj/item/storage/secure/safe/PopulateContents()
	new /obj/item/paper(src)
	new /obj/item/pen(src)

/obj/item/storage/secure/safe/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	return attack_self(user)

/obj/item/storage/secure/safe/HoS
	name = "head of security's safe"

// departmental lathe cases

/obj/item/storage/lockbox/departmental_lathe/security
	name = "Spare techfab (Security) circuit"
	desc = "Кейс для хранения запасной платы техфаба."
	armor_type = /datum/armor/bomb30_fire100_acid100
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF //на случай если какой то гений захочет заманчить платы
	req_access = list(ACCESS_HOS)

/obj/item/storage/lockbox/departmental_lathe/security/PopulateContents()
	new /obj/item/circuitboard/machine/techfab/department/security(src)

/obj/item/storage/lockbox/departmental_lathe/engineering
	name = "Spare techfab (Engineering) circuit"
	desc = "Кейс для хранения запасной платы техфаба."
	armor_type = /datum/armor/bomb30_fire100_acid100
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	req_access = list(ACCESS_CE)

/obj/item/storage/lockbox/departmental_lathe/engineering/PopulateContents()
	new /obj/item/circuitboard/machine/techfab/department/engineering(src)

/obj/item/storage/lockbox/departmental_lathe/medical
	name = "Spare techfab (Medical) circuit"
	desc = "Кейс для хранения запасной платы техфаба."
	armor_type = /datum/armor/bomb30_fire100_acid100
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	req_access = list(ACCESS_CMO)

/obj/item/storage/lockbox/departmental_lathe/medical/PopulateContents()
	new /obj/item/circuitboard/machine/techfab/department/medical(src)

/obj/item/storage/lockbox/departmental_lathe/cargo
	name = "Spare techfab (Cargo) circuit"
	desc = "Кейс для хранения запасной платы техфаба."
	armor_type = /datum/armor/bomb30_fire100_acid100
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	req_access = list(ACCESS_QM)

/obj/item/storage/lockbox/departmental_lathe/cargo/PopulateContents()
	new /obj/item/circuitboard/machine/techfab/department/cargo(src)

/obj/item/storage/lockbox/departmental_lathe/service
	name = "Spare techfab (Service) circuit"
	desc = "Кейс для хранения запасной платы техфаба."
	armor_type = /datum/armor/bomb30_fire100_acid100
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	req_access = list(ACCESS_HOP)

/obj/item/storage/lockbox/departmental_lathe/service/PopulateContents()
	new /obj/item/circuitboard/machine/techfab/department/service(src)

/obj/item/storage/lockbox/departmental_lathe/science
	name = "Spare techfab (Science) circuit"
	desc = "Кейс для хранения запасной платы техфаба."
	armor_type = /datum/armor/bomb30_fire100_acid100
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	req_access = list(ACCESS_RD)

/obj/item/storage/lockbox/departmental_lathe/science/PopulateContents()
	new /obj/item/circuitboard/machine/techfab/department/science(src)
