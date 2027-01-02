GLOBAL_VAR(posibrain_notify_cooldown)

// После отказа остаётся запас прочности для ремонта того же предмета.
#define POSIBRAIN_REPAIR_RESERVE 50

/obj/item/mmi/posibrain
	name = "Positronic Brain"
	desc = "A cube of shining metal, four inches to a side and covered in shallow grooves."
	icon = 'icons/obj/assemblies.dmi'
	icon_state = "posibrain"
	w_class = WEIGHT_CLASS_NORMAL
	max_integrity = BRAIN_DAMAGE_DEATH + POSIBRAIN_REPAIR_RESERVE
	integrity_failure = POSIBRAIN_REPAIR_RESERVE / (BRAIN_DAMAGE_DEATH + POSIBRAIN_REPAIR_RESERVE)
	var/next_ask
	var/askDelay = 600 //one minute
	var/searching = FALSE
	brainmob = null
	req_access = list(ACCESS_ROBOTICS)
	mecha = null//This does not appear to be used outside of reference in mecha.dm.
	braintype = "Android"
	var/autoping = TRUE //if it pings on creation immediately
	var/begin_activation_message = "<span class='notice'>You carefully locate the manual activation switch and start the positronic brain's boot process.</span>"
	var/success_message = "<span class='notice'>The positronic brain pings, and its lights start flashing. Success!</span>"
	var/fail_message = "<span class='notice'>The positronic brain buzzes quietly, and the golden lights fade away. Perhaps you could try again?</span>"
	var/new_role = "Positronic Brain"
	var/welcome_message = "<span class='warning'>ALL PAST LIVES ARE FORGOTTEN.</span>\n\
	<b>You are a positronic brain, brought into existence aboard Space Station 13.\n\
	As a synthetic intelligence, you answer to all crewmembers and the AI.\n\
	Remember, the purpose of your existence is to serve the crew and the station. Above all else, do no harm.</b>"
	var/new_mob_message = "<span class='notice'>The positronic brain chimes quietly.</span>"
	var/dead_message = "<span class='deadsay'>It appears to be completely inactive. The reset light is blinking.</span>"
	var/recharge_message = "<span class='warning'>The positronic brain isn't ready to activate again yet! Give it some time to recharge.</span>"
	var/list/possible_names //If you leave this blank, it will use the global posibrain names
	var/picked_name
	/// Type датума антагониста для внесения в гостроли и т.д.
	var/antagonist_datum

#undef POSIBRAIN_REPAIR_RESERVE

/datum/body_modification/mmi_posibrain
	item_type = /obj/item/mmi/posibrain
	option = list("id" = "positronic", "label" = "Позитронный мозг", "cost" = 0, "path" = /obj/item/mmi/posibrain, "slot" = ORGAN_SLOT_BRAIN)

/obj/item/mmi/posibrain/register_chassis_interface(operations, title, preserve_on_clear)
	return ..(BRAIN_OP_REPAIR | BRAIN_OP_REBOOT, IPC_POSIBRAIN_NAME, FALSE)

// В штатном позитронном носителе не создаём отдельного жителя или органический мозг.
/obj/item/mmi/posibrain/prepare_starting_brain(mob/living/carbon/body)
	return is_unclaimed_in(body) && !is_occupied()

/obj/item/mmi/posibrain/Initialize(mapload, inside_chassis = FALSE)
	. = ..()
	// У установленного ядра единственный носитель разума — само тело.
	if(inside_chassis)
		return
	brainmob = new(src)
	var/new_name
	if(!LAZYLEN(possible_names))
		new_name = pick(GLOB.posibrain_names)
	else
		new_name = pick(possible_names)
	brainmob.name = "[new_name]-[rand(100, 999)]"
	brainmob.real_name = brainmob.name
	brainmob.forceMove(src)
	brainmob.container = src
	if(autoping)
		ping_ghosts("created", TRUE)
	GLOB.poi_list |= src
	LAZYADD(GLOB.mob_spawners[name], src)

// При полном разрушении связь рвётся с телом. Обычное снятие сохраняет занятую личностью деталь.
/obj/item/mmi/posibrain/deconstruct(disassembled = TRUE)
	if(!disassembled && obj_integrity <= 0)
		qdel(src)
		return
	return ..()

/obj/item/mmi/posibrain/Destroy()
	latejoin_remove()
	return ..()

/obj/item/mmi/posibrain/proc/latejoin_remove()
	GLOB.poi_list -= src
	var/init_name = initial(name)
	LAZYREMOVE(GLOB.mob_spawners[init_name], src)
	if(!LAZYLEN(GLOB.mob_spawners[init_name]))
		GLOB.mob_spawners -= init_name

/obj/item/mmi/posibrain/Topic(href, href_list)
	if(href_list["activate"])
		var/mob/dead/observer/ghost = usr
		if(istype(ghost))
			activate(ghost)

/obj/item/mmi/posibrain/proc/ping_ghosts(msg, newlymade)
	if(newlymade || GLOB.posibrain_notify_cooldown <= world.time)
		notify_ghosts("[name] [msg] in [get_area(src)]!", ghost_sound = !newlymade ? 'sound/misc/server-ready.ogg':null, enter_link = "<a href=?src=[REF(src)];activate=1>(Click to enter)</a>", source = src, action = NOTIFY_ATTACK, flashwindow = FALSE, ignore_key = POLL_IGNORE_POSIBRAIN, ignore_dnr_observers = TRUE)
		if(!newlymade)
			GLOB.posibrain_notify_cooldown = world.time + askDelay

/obj/item/mmi/posibrain/attack_self(mob/user)
	if(!is_core_functional())
		to_chat(user, span_warning("[src] повреждён. Для активации требуется ремонт."))
		return
	if(is_occupied())
		to_chat(user, "<span class='warning'>This [name] is already active!</span>")
		return
	if(!brainmob)
		brainmob = new(src)
		brainmob.container = src
	if(next_ask > world.time)
		to_chat(user, recharge_message)
		return
	//Start the process of requesting a new ghost.
	to_chat(user, begin_activation_message)
	ping_ghosts("requested", FALSE)
	next_ask = world.time + askDelay
	searching = TRUE
	update_icon()
	addtimer(CALLBACK(src, PROC_REF(check_success)), askDelay)

/obj/item/mmi/posibrain/proc/check_success()
	searching = FALSE
	update_icon()
	if(QDELETED(brainmob))
		return
	if(brainmob.client)
		visible_message(success_message)
		playsound(src, 'sound/machines/ping.ogg', 15, TRUE)
	else
		visible_message(fail_message)

//ATTACK GHOST IGNORING PARENT RETURN VALUE
/obj/item/mmi/posibrain/attack_ghost(mob/user)
	activate(user)

// Меню призрака и обе проверки активации используют одно состояние предмета.
/obj/item/mmi/posibrain/proc/can_offer_ghost_role()
	return !QDELETED(src) && !QDELETED(brainmob) && brainmob.loc == src && is_core_functional() && !is_occupied()

/obj/item/mmi/posibrain/proc/activate(mob/user)
	if(QDELETED(user) || !can_offer_ghost_role() || jobban_isbanned(user, "posibrain"))
		return

	if(isobserver(user))
		var/mob/dead/observer/O = user
		if(!O.can_reenter_round())
			return FALSE

	// Во время диалога ядро могли установить в тело и снова извлечь.
	var/mob/living/brain/offered = brainmob
	var/posi_ask = tgui_alert(user, "Стать [name]? (Предупреждение, вы больше не сможете быть клонированы, и все ваши прошлые жизни забудутся!)", "Вы уверены?", list("Да", "Нет"))
	if(posi_ask != "Да" || QDELETED(user) || !user.client || jobban_isbanned(user, "posibrain"))
		return
	if(!can_offer_ghost_role() || brainmob != offered)
		return
	if(isobserver(user) && !user.can_reenter_round())
		return
	if(transfer_personality(user))
		latejoin_remove()


/obj/item/mmi/posibrain/transfer_identity(mob/living/carbon/C)
	if(QDELETED(brainmob) || QDELETED(C) || is_occupied() || !C.mind)
		return FALSE
	var/mob/living/brain/resident = brainmob
	if(!C.mind.try_transfer_from(C, resident, validate = CALLBACK(src, PROC_REF(has_resident), resident, loc)) || QDELETED(src) || QDELETED(C) || brainmob != resident)
		return FALSE
	name = "[initial(name)] ([C])"
	brainmob.name = C.real_name
	brainmob.real_name = C.real_name
	if(C.has_dna())
		if(!brainmob.stored_dna)
			brainmob.stored_dna = new /datum/dna/stored(brainmob)
		C.dna.copy_dna(brainmob.stored_dna)
	brainmob.timeofhostdeath = C.timeofdeath
	brainmob.set_stat(CONSCIOUS)
	brainmob.mind.remove_all_antag()
	brainmob.mind.wipe_memory()
	update_icon()
	return TRUE

/obj/item/mmi/posibrain/proc/transfer_personality(mob/candidate)
	if(QDELETED(brainmob) || !is_core_functional())
		return FALSE
	if(is_occupied()) //Prevents hostile takeover if two ghosts get the prompt or link for the same brain.
		to_chat(candidate, span_warning("Этот [name] уже занят! Может быть, будет доступно позже?"))
		return FALSE
	if(candidate.mind && !isobserver(candidate))
		if(!candidate.mind.try_transfer_from(candidate, brainmob))
			return FALSE
	else
		brainmob.ckey = candidate.ckey
	if(QDELETED(brainmob) || !brainmob.mind)
		return FALSE
	if(antagonist_datum)
		brainmob.mind.add_antag_datum(antagonist_datum)
	name = "[initial(name)] ([brainmob.name])"
	to_chat(brainmob, welcome_message)
	brainmob.mind.assigned_role = new_role
	brainmob.set_stat(CONSCIOUS)
	brainmob.remove_from_dead_mob_list()
	brainmob.add_to_alive_mob_list()

	visible_message(new_mob_message)
	check_success()
	return TRUE


/obj/item/mmi/posibrain/examine(mob/user)
	. = ..()
	var/msg
	if(brainmob && brainmob.key)
		switch(brainmob.stat)
			if(CONSCIOUS)
				if(!brainmob.client)
					msg = "It appears to be in stand-by mode." //afk
			if(DEAD)
				msg = "<span class='deadsay'>It appears to be completely inactive.</span>"
	else
		msg = "[dead_message]"

	. += msg

/obj/item/mmi/posibrain/attackby(obj/item/O, mob/user)
	return


/obj/item/mmi/posibrain/update_icon_state()
	if(searching)
		icon_state = "[initial(icon_state)]-searching"
	else if(brainmob && brainmob.key)
		icon_state = "[initial(icon_state)]-occupied"
	else
		icon_state = initial(icon_state)

/obj/item/mmi/posibrain/add_mmi_overlay()
	return

/obj/item/mmi/posibrain/allows_vacant_chassis()
	return TRUE

// Неисправный позитронный мозг можно установить для ремонта, но нельзя запустить.
/obj/item/mmi/posibrain/can_mount_core()
	return !brain

/obj/item/mmi/posibrain/finish_chassis_connection(mob/living/carbon/body)
	latejoin_remove()
	searching = FALSE
	QDEL_NULL(brainmob)
	update_icon()
	return TRUE

// При извлечении сохраняем память и роли. Штатный transfer_identity служит
// роботизации и очищает их, поэтому здесь используется обычный перенос разума.
/obj/item/mmi/posibrain/disconnect_from_chassis(mob/living/carbon/body, transfer_identity, datum/callback/validate)
	if(brainmob)
		return FALSE
	var/mob/living/brain/resident = new(src)
	resident.container = src
	resident.training_origin = body.training_origin
	brainmob = resident
	if(transfer_identity)
		resident.real_name = body.real_name
		resident.name = body.real_name
		resident.timeofhostdeath = body.stat == DEAD ? body.timeofdeath : world.time
		resident.suiciding = body.suiciding
		if(body.has_dna())
			body.dna.copy_dna(resident.stored_dna)
		var/datum/component/consciousness_carrier/component = GetComponent(/datum/component/consciousness_carrier)
		if(!component.move_resident(body, resident, CALLBACK(src, PROC_REF(can_release_resident), body, resident, loc, null, validate)))
			if(!QDELETED(resident) && resident.loc == src && resident.container == src && !resident.mind && !resident.key && !resident.client)
				qdel(resident)
			// Занятый во время запроса предмет нельзя оставить подключённым к другому разуму.
			if(!QDELETED(src) && brainmob && !QDELETED(body) && loc == body)
				forceMove(body.drop_location())
			return FALSE
		if(QDELETED(src) || QDELETED(body) || !has_resident(resident, loc))
			return FALSE
		if(resident.mind || resident.key)
			resident.set_stat(CONSCIOUS)
			resident.remove_from_dead_mob_list()
			resident.add_to_alive_mob_list()
			resident.reset_perspective()
		name = "[initial(name)] ([body.real_name])"
	else
		name = initial(name)
	update_icon()
	return TRUE

/obj/item/mmi/posibrain/read_core_damage()
	return max_integrity - obj_integrity

/obj/item/mmi/posibrain/dock_in_silicon(mob/living/silicon/host, transfer_identity = FALSE, datum/callback/validate)
	if(!..())
		return FALSE
	latejoin_remove()
	searching = FALSE
	update_icon()
	return TRUE

/obj/item/mmi/posibrain/has_receiving_core()
	return !brain

/obj/item/mmi/posibrain/is_core_intact()
	return !QDELETED(src) && !brain && obj_integrity > integrity_failure * max_integrity

/obj/item/mmi/posibrain/is_core_functional()
	return is_core_intact()

/obj/item/mmi/posibrain/change_core_damage(mob/living/carbon/body, amount, maximum, absolute)
	if(QDELETED(src) || QDELETED(body) || body.consciousness_carrier != src || loc != body || (body.status_flags & GODMODE))
		return
	var/current_damage = read_core_damage()
	if(!absolute && maximum && current_damage > maximum)
		return
	var/target_damage = absolute ? amount : current_damage + amount
	var/limit = absolute ? max_integrity : min(maximum || max_integrity, max_integrity)
	target_damage = clamp(target_damage, 0, limit)
	// Внутренний износ задаёт точное значение. Округление внешнего удара в take_damage() могло перескочить предел.
	if(target_damage > current_damage && ((resistance_flags & INDESTRUCTIBLE) || in_virtual_safe_zone(src)))
		return
	obj_integrity = max_integrity - target_damage
	if(target_damage > current_damage && !is_core_functional())
		obj_break(NONE)
		if(!QDELETED(src) && obj_integrity <= 0)
			obj_destruction(NONE)

/obj/item/mmi/posibrain/syndie
	name = "Syndicate Positronic Brain"
	desc = "Syndicate's own brand of Positronic Brain. It enforces laws designed to help Syndicate agents achieve their goals upon cyborgs and AIs created with it."
	overrides_aicore_laws = TRUE
	antagonist_datum = /datum/antagonist/ghost_role/ds2
	laws = new /datum/ai_laws/syndicate_override()

/obj/item/mmi/posibrain/syndie/Initialize(mapload, inside_chassis = FALSE)
	. = ..()
	radio.on = FALSE

/obj/item/mmi/posibrain/inteq
	name = "InteQ Positronic Brain"
	desc = "InteQ's own brand of Positronic Brain. It enforces laws designed to help InteQ Operative achieve their goals upon cyborgs and AIs created with it."
	overrides_aicore_laws = TRUE
	antagonist_datum = /datum/antagonist/ghost_role/inteq
	laws = new /datum/ai_laws/inteq_override()

/obj/item/mmi/posibrain/inteq/Initialize(mapload, inside_chassis = FALSE)
	. = ..()
	radio.on = FALSE
