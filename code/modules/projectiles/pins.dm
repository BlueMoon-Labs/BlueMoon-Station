/obj/item/firing_pin
	name = "Electronic Firing Pin"
	desc = "Небольшое устройство аутентификации, которое должно быть вставлено в приемник огнестрельного оружия, чтобы позволить сделать выстрел. Правила безопасности NT требуют, чтобы все новые конструкции включали это."
	icon = 'icons/obj/device.dmi'
	icon_state = "firing_pin"
	item_state = "pen"
	flags_1 = CONDUCT_1
	w_class = WEIGHT_CLASS_TINY
	attack_verb = list("poked")
	var/fail_message = "<span class='warning'>НЕИЗВЕСТНЫЙ ПОЛЬЗОВАТЕЛЬ.</span>"
	var/selfdestruct = FALSE // Explode when user check is failed.
	var/force_replace = FALSE // Can forcefully replace other pins.
	var/pin_removeable = FALSE // Can be replaced by any pin.
	var/emag_removeable = FALSE
	/// Впаян в оружие: не извлекается ни инструментами, ни взломом, ни заменой.
	var/permanent = FALSE
	var/obj/item/gun/gun

/obj/item/firing_pin/Initialize(mapload, newloc)
	. = ..()
	if(istype(newloc, /obj/item/gun))
		gun = newloc

/obj/item/firing_pin/Destroy()
	if(gun)
		gun.pin = null
	return ..()

/obj/item/firing_pin/afterattack(atom/target, mob/user, proximity_flag)
	. = ..()
	if(proximity_flag)
		if(istype(target, /obj/item/gun))
			var/obj/item/gun/G = target
			var/obj/item/firing_pin/old_pin = G.pin
			if(old_pin && !old_pin.can_be_extracted(G, user))
				return
			if(old_pin && (force_replace || old_pin.pin_removeable))
				to_chat(user, span_notice("Убираю [old_pin] из [G]."))
				if(Adjacent(user))
					user.put_in_hands(old_pin)
				else
					old_pin.forceMove(G.drop_location())
				gun_remove(user, G)

			if(!G.pin)
				if(!user.temporarilyRemoveItemFromInventory(src))
					return
				gun_insert(user, G)
				to_chat(user, span_notice("Вставляю [src] в [G]."))
			else
				to_chat(user, span_notice("Это оружие уже имеет боек."))

/obj/item/firing_pin/emag_act(mob/user)
	. = ..()
	if(obj_flags & EMAGGED)
		return
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	obj_flags |= EMAGGED
	to_chat(user, "<span class='notice'>You override the authentication mechanism.</span>")
	return TRUE

/obj/item/firing_pin/proc/gun_insert(mob/living/user, obj/item/gun/G)
	gun = G
	forceMove(gun)
	gun.pin = src
	// Уведомляем говорящее оружие
	if(istype(gun, /obj/item/gun/energy/e_gun/hos/dreadmk3/talking))
		var/obj/item/gun/energy/e_gun/hos/dreadmk3/talking/talking_gun = gun
		talking_gun.on_pin_inserted()

	return

/obj/item/firing_pin/proc/gun_remove(mob/living/user, obj/item/gun/G)
	gun = G
	gun.pin = null
	gun = null
	return

/obj/item/firing_pin/proc/can_be_extracted(obj/item/gun/G, mob/living/user)
	if(permanent)
		to_chat(user, span_warning("[src] впаян в [G] намертво, его не извлечь."))
		return FALSE
	if(emag_removeable && !(G.obj_flags & EMAGGED))
		to_chat(user, span_warning("[src] зафиксирован в [G] намертво. Сначала взломайте электронику оружия."))
		return FALSE
	return TRUE

/obj/item/firing_pin/proc/pin_auth(mob/living/user)
	return TRUE

/obj/item/firing_pin/proc/auth_fail(mob/living/user)
	if(user)
		user.show_message(fail_message, MSG_VISUAL)
	if(selfdestruct)
		if(user)
			user.show_message("<span class='danger'>АКТИВИРОВАНО САМОУНИЧТОЖЕНИЕ...</span><br>", MSG_VISUAL)
			to_chat(user, "<span class='userdanger'>[gun] взрывается!</span>")
		explosion(get_turf(gun), -1, 0, 2, 3)
		if(gun)
			qdel(gun)

/obj/item/firing_pin/magic
	name = "magic crystal shard"
	desc = "Небольшой зачарованный осколок, позволяющий стрелять магическому оружию."

// Test pin, works only near firing range.
/obj/item/firing_pin/test_range
	name = "test-range firing pin"
	desc = "Этот предохранительный ударник позволяет стрелять из оружия в непосредственной близости от стрельбища."
	fail_message = "<span class='warning'>TEST RANGE CHECK FAILED.</span>"
	pin_removeable = TRUE

/obj/item/firing_pin/test_range/pin_auth(mob/living/user)
	if(!istype(user))
		return FALSE
	for(var/obj/machinery/magnetic_controller/M in range(user, 3))
		return TRUE
	return FALSE


// Implant pin, checks for implant
/obj/item/firing_pin/implant
	name = "Implant-Keyed Firing Pin"
	desc = "Это предохранительный ударник, который авторизует только пользователей, которым имплантировано определенное устройство."
	fail_message = "<span class='warning'>IMPLANT CHECK FAILED.</span>"
	var/obj/item/implant/req_implant = null

/obj/item/firing_pin/implant/pin_auth(mob/living/user)
	if(user)
		for(var/obj/item/implant/I in user.implants)
			if(req_implant && I.type == req_implant)
				return TRUE
	return FALSE

/obj/item/firing_pin/implant/mindshield
	name = "Mindshield Firing Pin"
	desc = "Этот предохранительный ударник разрешает использовать оружие только пользователям с имплантированными мысленными щитами."
	icon_state = "firing_pin_loyalty"
	req_implant = /obj/item/implant/mindshield

/obj/item/firing_pin/implant/pindicate
	name = "Illegal Firing Pin"
	icon_state = "firing_pin_pindi"
	req_implant = /obj/item/implant/weapons_auth



// Honk pin, clown's joke item.
// Can replace other pins. Replace a pin in cap's laser for extra fun!
/obj/item/firing_pin/clown
	name = "Hilarious Firing Pin"
	desc = "Передовая клоунская технология, способная превратить любое огнестрельное оружие в гораздо более полезный предмет."
	color = "#FFFF00"
	fail_message = "<span class='warning'>HONK!</span>"
	force_replace = TRUE

/obj/item/firing_pin/clown/pin_auth(mob/living/user)
	playsound(src, 'sound/items/bikehorn.ogg', 50, 1)
	return FALSE

// Ultra-honk pin, clown's deadly joke item.
// A gun with ultra-honk pin is useful for clown and useless for everyone else.
/obj/item/firing_pin/clown/ultra/pin_auth(mob/living/user)
	playsound(src.loc, 'sound/items/bikehorn.ogg', 50, 1)
	if(user && (!(HAS_TRAIT(user, TRAIT_CLUMSY)) && !(user.mind && HAS_TRAIT(user.mind, TRAIT_CLOWN_MENTALITY))))
		return FALSE
	return TRUE

/obj/item/firing_pin/clown/ultra/gun_insert(mob/living/user, obj/item/gun/G)
	..()
	G.clumsy_check = FALSE

/obj/item/firing_pin/clown/ultra/gun_remove(mob/living/user)
	gun.clumsy_check = initial(gun.clumsy_check)
	..()

// Now two times deadlier!
/obj/item/firing_pin/clown/ultra/selfdestruct
	desc = "Передовая клоунская технология, способная превратить любое огнестрельное оружие в гораздо более полезный предмет. На нем имеется небольшой заряд нитробанана."
	selfdestruct = TRUE


// DNA-keyed pin.
// When you want to keep your toys for yourself.
/obj/item/firing_pin/dna
	name = "DNA-keyed firing pin"
	desc = "Это боек, заблокированный ДНК, который разрешает использовать только одному пользователю. Попытайтесь выстрелить один раз по ДНК-связи."
	icon_state = "firing_pin_dna"
	fail_message = "<span class='warning'>DNA CHECK FAILED.</span>"
	var/unique_enzymes = null

/obj/item/firing_pin/dna/afterattack(atom/target, mob/user, proximity_flag)
	. = ..()
	if(proximity_flag && iscarbon(target))
		var/mob/living/carbon/M = target
		if(M.dna && M.dna.unique_enzymes)
			unique_enzymes = M.dna.unique_enzymes
			to_chat(user, "<span class='notice'>DNA-LOCK SET.</span>")

/obj/item/firing_pin/dna/pin_auth(mob/living/carbon/user)
	if(user && user.dna && user.dna.unique_enzymes)
		if(user.dna.unique_enzymes == unique_enzymes)
			return TRUE
	return FALSE

/obj/item/firing_pin/dna/auth_fail(mob/living/carbon/user)
	if(!unique_enzymes)
		if(user && user.dna && user.dna.unique_enzymes)
			unique_enzymes = user.dna.unique_enzymes
			to_chat(user, "<span class='notice'>ДНК-БЛОКИРОВКА ВЫСТАВЛЕНА.</span>")
	else
		..()

/obj/item/firing_pin/dna/dredd
	desc = "Это боек, заблокированный ДНК, который разрешает использовать только одному пользователю. Попытайтесь выстрелить один раз по ДНК-связи. На нем находится небольшой заряд взрывчатого вещества."
	selfdestruct = TRUE

/obj/item/firing_pin/holy
	name = "blessed pin"
	desc = "Боек, который реагирует только на тех, кто святее тебя."

/obj/item/firing_pin/holy/pin_auth(mob/living/user)
	if(user.mind.isholy)
		return TRUE
	return FALSE

// Laser tag pins
/obj/item/firing_pin/tag
	name = "laser tag firing pin"
	desc = "Развлекательный ударник, используемый в лазертаг-устройствах, чтобы гарантировать, что пользователи наденут жилеты."
	fail_message = "<span class='warning'>SUIT CHECK FAILED.</span>"
	var/obj/item/clothing/suit/suit_requirement = null
	var/tagcolor = ""

/obj/item/firing_pin/tag/pin_auth(mob/living/user)
	if(ishuman(user))
		var/mob/living/carbon/human/M = user
		if(istype(M.wear_suit, suit_requirement))
			return TRUE
	to_chat(user, "<span class='warning'>You need to be wearing [tagcolor] laser tag armor!</span>")
	return FALSE

/obj/item/firing_pin/tag/red
	name = "red laser tag firing pin"
	icon_state = "firing_pin_red"
	suit_requirement = /obj/item/clothing/suit/redtag
	tagcolor = "red"

/obj/item/firing_pin/tag/blue
	name = "blue laser tag firing pin"
	icon_state = "firing_pin_blue"
	suit_requirement = /obj/item/clothing/suit/bluetag
	tagcolor = "blue"

/obj/item/firing_pin/access
	name = "access lock firing pin"
	fail_message = span_warning("ACCESS CHECK FAILED!")
	// Для определения доступов используйте req_one_access

/obj/item/firing_pin/access/examine(mob/user)
	. = ..()
	if(LAZYLEN(req_one_access))
		var/list/temp = list()
		for(var/access_to_show in req_one_access)
			temp += get_access_desc(access_to_show)
		. += span_notice("Accesses are required for activation: [english_list(temp, and_text = ", ")].")

/obj/item/firing_pin/access/pin_auth(mob/living/user)
	return !gun.chambered || allowed(user)

/obj/item/firing_pin/access/med
	name = "medical emergency firing pin"
	req_one_access = list(ACCESS_MEDICAL)
	fail_message = span_warning("ONLY FOR MEDICAL STAFF!")

/obj/item/firing_pin/security_level
	name = "security level firing pin"
	desc = "Сложный ударник, который разрешает работу на основе его настроек и текущего уровня безопасности."
	icon_state = "firing_pin_sec_level"
	var/min_sec_level = SEC_LEVEL_GREEN
	var/max_sec_level = SEC_LEVEL_DELTA
	var/only_lethals = FALSE
	var/can_toggle = TRUE

/obj/item/firing_pin/security_level/Initialize(mapload)
	. = ..()
	fail_message = "<span class='warning'>INVALID SECURITY LEVEL. CURRENT: [uppertext(NUM2SECLEVEL(GLOB.security_level))]. \
					MIN: [uppertext(NUM2SECLEVEL(min_sec_level))]. MAX: [uppertext(NUM2SECLEVEL(max_sec_level))]. \
					ONLY LETHALS: [only_lethals ? "YES" : "NO"].</span>"
	update_icon()

/obj/item/firing_pin/security_level/examine(mob/user)
	. = ..()
	var/lethal = only_lethals ? "only lethal " : ""
	if(min_sec_level != max_sec_level)
		. += "<span class='notice'>It's currently set to disallow [lethal]operation when the security level isn't between <b>[NUM2SECLEVEL(min_sec_level)]</b> and <b>[NUM2SECLEVEL(max_sec_level)]</b>.</span>"
	else
		. += "<span class='notice'>It's currently set to disallow [lethal]operation when the security level isn't <b>[NUM2SECLEVEL(min_sec_level)]</b>.</span>"
	if(can_toggle)
		. += "<span class='notice'>You can use a <b>multitool</b> to modify its settings.</span>"

/obj/item/firing_pin/security_level/multitool_act(mob/living/user, obj/item/I)
	. = TRUE
	if(!can_toggle || !user.canUseTopic(src, BE_CLOSE))
		return
	var/selection = alert(user, "Which setting would you want to modify?", "Firing Pin Settings", "Minimum Level Setting", "Maximum Level Setting", "Lethals Only Toggle")
	if(QDELETED(src) || QDELETED(user) || !user.canUseTopic(src, BE_CLOSE))
		return
	var/static/list/till_designs_pr_isnt_merged = list("green", "blue", "amber", "red", "lambda", "gamma", "epsilon", "delta")
	switch(selection)
		if("Minimum Level Setting")
			var/input = input(user, "Input the new minimum level setting.", "Firing Pin Settings", NUM2SECLEVEL(min_sec_level)) as null|anything in till_designs_pr_isnt_merged
			if(!input)
				return
			min_sec_level = till_designs_pr_isnt_merged.Find(input) - 1
			if(min_sec_level > max_sec_level)
				max_sec_level = SEC_LEVEL_DELTA
		if("Maximum Level Setting")
			var/input = input(user, "Input the new maximum level setting.", "Firing Pin Settings", NUM2SECLEVEL(max_sec_level)) as null|anything in till_designs_pr_isnt_merged
			if(!input)
				return
			max_sec_level = till_designs_pr_isnt_merged.Find(input) - 1
			if(max_sec_level < max_sec_level)
				min_sec_level = SEC_LEVEL_GREEN
		if("Lethals Only Toggle")
			only_lethals = !only_lethals

	fail_message = "<span class='warning'>INVALID SECURITY LEVEL. CURRENT: [uppertext(NUM2SECLEVEL(GLOB.security_level))]. \
					MIN: [uppertext(NUM2SECLEVEL(min_sec_level))]. MAX: [uppertext(NUM2SECLEVEL(max_sec_level))]. \
					ONLY LETHALS: [only_lethals ? "YES" : "NO"].</span>"
	update_icon()

/obj/item/firing_pin/security_level/update_overlays()
	. = ..()
	var/offset = 0
	for(var/level in list(min_sec_level, max_sec_level))
		var/mutable_appearance/overlay = mutable_appearance(icon, "pin_sec_level_overlay")
		overlay.pixel_x += offset
		offset += 4
		switch(level)
			if(SEC_LEVEL_GREEN)
				overlay.color = "#b2ff59" //light green
			if(SEC_LEVEL_BLUE)
				overlay.color = "#99ccff" //light blue
			if(SEC_LEVEL_RED)
				overlay.color = "#ff3f34" //light red
			if(SEC_LEVEL_AMBER)
				overlay.color = "#ffae42" //light yellow/orange
			if(SEC_LEVEL_GAMMA)
				overlay.color = "#7f7f7f"
			if(SEC_LEVEL_EPSILON)
				overlay.color = "#ffffff"
			else
				overlay.color = "#fe59c2" //neon fuchsia
		. += overlay
	var/mutable_appearance/overlay = mutable_appearance(icon, "pin_sec_level_overlay")
	overlay.pixel_x += offset
	overlay.color = only_lethals ? "#b2ff59" : "#ff3f34"
	. += overlay

/obj/item/firing_pin/security_level/pin_auth(mob/living/user)
	return !gun.chambered || (only_lethals && !(gun.chambered.harmful)) || ISINRANGE(GLOB.security_level, min_sec_level, max_sec_level)

// Explorer Firing Pin- Prevents use on station Z-Level, so it's justifiable to give Explorers guns that don't suck.
/obj/item/firing_pin/explorer
	name = "outback firing pin"
	desc = "Боёк для оружия, когда-то использовавшийся австралийскими силами обороны, модернизированный для предотвращения выстрелов на станции."
	icon_state = "firing_pin_explorer"
	fail_message = "<span class='boldwarning'>НЕЛЬЗЯ ШМАЛЯТЬ НА СТАНЦИИ, ПРИЯТЕЛЬ!</span>"
	pin_removeable = FALSE
	emag_removeable = TRUE

// This checks that the user isn't on the station Z-level, unless the alert is red or higher.
/obj/item/firing_pin/explorer/pin_auth(mob/living/user)
	var/turf/station_check = get_turf(user)
	if(!station_check)
		return FALSE
	if(is_station_level(station_check.z) && GLOB.security_level < SEC_LEVEL_RED)
		to_chat(user, span_warning("Боёк воспрепятствовал выстрелу!"))
		return FALSE
	return TRUE

/obj/item/firing_pin/alert_level
	name = "alert level firing pin"
	var/desired_minimium_alert = SEC_LEVEL_AMBER
	desc = "Небольшое устройство аутентификации, которое вставляется в ствольную коробку огнестрельного оружия для обеспечения работы. Этот настроен на срабатывание только при тревоге желтого цвета или выше."
	fail_message = "<span class='warning'>НЕКОРРЕКТНЫЙ УРОВЕНЬ ТРЕВОГИ!</span>"

/obj/item/firing_pin/alert_level/pin_auth(mob/living/user)
	if(!gun || gun.chambered?.harmful == FALSE)
		return TRUE
	return (isnum(GLOB.security_level) && GLOB.security_level >= desired_minimium_alert)

/obj/item/firing_pin/alert_level/blue
	name = "alert level firing pin"
	desired_minimium_alert = SEC_LEVEL_BLUE
	desc = "Небольшое устройство аутентификации, которое вставляется в ствольную коробку огнестрельного оружия для обеспечения работы. Этот настроен на стрельбу только при синем оповещении или выше."
	fail_message = "<span class='warning'>НЕКОРРЕКТНЫЙ УРОВЕНЬ ТРЕВОГИ!</span>"
