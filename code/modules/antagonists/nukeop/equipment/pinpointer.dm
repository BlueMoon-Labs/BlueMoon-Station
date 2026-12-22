/obj/item/pinpointer/nuke
	var/mode = TRACK_NUKE_DISK

/obj/item/pinpointer/nuke/examine(mob/user)
	. = ..()
	var/msg = "Its tracking indicator reads "
	switch(mode)
		if(TRACK_NUKE_DISK)
			msg += "\"nuclear_disk\"."
		if(TRACK_MALF_AI)
			msg += "\"01000001 01001001\"."
		if(TRACK_INFILTRATOR)
			msg += "\"vasvygengbefuvc\"."
		if(TRACK_SYNDICATE_OPERATIVE)
			msg += "\"operative\"."
		else
			msg = "Its tracking indicator is blank."
	. += msg
	for(var/obj/machinery/nuclearbomb/bomb in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/nuclearbomb))
		if(bomb.timing && is_antag_training_atom(bomb) == is_antag_training_atom(src))
			. += "Extreme danger. Arming signal detected. Time remaining: [bomb.get_time_left()]."

/obj/item/pinpointer/nuke/process()
	..()
	if(active) // If shit's going down
		for(var/obj/machinery/nuclearbomb/bomb in GLOB.nuke_list)
			if(bomb.timing)
				if(!alert)
					alert = TRUE
					playsound(src, 'sound/items/nuke_toy_lowpower.ogg', 50, 0)
					if(isliving(loc))
						var/mob/living/L = loc
						to_chat(L, "<span class='userdanger'>Your [name] vibrates and lets out a tinny alarm. Uh oh.</span>")

/obj/item/pinpointer/nuke/scan_for_target()
	target = null
	switch(mode)
		if(TRACK_NUKE_DISK)
			var/obj/item/disk/nuclear/N = locate() in GLOB.poi_list
			target = N
		if(TRACK_MALF_AI)
			for(var/V in GLOB.ai_list)
				var/mob/living/silicon/ai/A = V
				if(A.nuking)
					target = A
			for(var/V in GLOB.apcs_list)
				var/obj/machinery/power/apc/A = V
				if(A.malfhack && A.occupier)
					target = A
		if(TRACK_INFILTRATOR)
			target = SSshuttle.getShuttle("syndicate")
		if(TRACK_SYNDICATE_OPERATIVE)
			target = find_closest_syndicate_operative(src)
	..()

/proc/find_closest_syndicate_operative(atom/source)
	var/list/possible_targets = list()
	var/turf/here = get_turf(source)
	for(var/datum/mind/M in get_antag_minds(/datum/antagonist/nukeop))
		if(ishuman(M.current) && M.current.stat != DEAD)
			possible_targets |= M.current
	return get_closest_atom(/mob/living/carbon/human, possible_targets, here)

/obj/item/pinpointer/nuke/proc/switch_mode_to(new_mode)
	if(isliving(loc))
		var/mob/living/L = loc
		to_chat(L, "<span class='userdanger'>Your [name] beeps as it reconfigures it's tracking algorithms.</span>")
		playsound(L, 'sound/machines/triple_beep.ogg', 50, 1)
	mode = new_mode
	scan_for_target()

/obj/item/pinpointer/nuke/syndicate // Syndicate pinpointers automatically point towards the infiltrator once the nuke is active.
	name = "syndicate pinpointer"
	desc = "Ручное устройство слежения, наводящееся на определённые сигналы. Переключается в режим поиска ядерного устройства, обнаружив его сигнал активации."
	icon_state = "pinpointer_syndicate"
	item_state = "pinpointer_black"

/obj/item/pinpointer/syndicate_cyborg
	name = "cyborg syndicate pinpointer"
	desc = "Встроенный трекер, настроенный на Диск Ядерной Аутентификации. ALT-ЛКМ переключает режим на поиск союзных оперативников."
	flags_1 = NONE
	var/mode = TRACK_NUKE_DISK

/obj/item/pinpointer/spider_cyborg // Cyborg pinpointers just look for a random space ninja.
	name = "cyborg spider clan pinpointer"
	desc = "Встроенное устройство слежения, кустарно настроенное на поиск живых членов Клана Паука."
	flags_1 = NONE

/obj/item/pinpointer/syndicate_cyborg/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CYBORG_ITEM_TRAIT)

/obj/item/pinpointer/syndicate_cyborg/examine(mob/user)
	. = ..()
	var/mode_name = (mode == TRACK_NUKE_DISK) ? "Диск Ядерной Аутентификации" : "союзных оперативников"
	. += "Сейчас отслеживается: [mode_name]. ALT-ЛКМ переключает режим."

/obj/item/pinpointer/syndicate_cyborg/scan_for_target()
	target = null
	switch(mode)
		if(TRACK_NUKE_DISK)
			var/obj/item/disk/nuclear/N = locate() in GLOB.poi_list
			target = N
		if(TRACK_SYNDICATE_OPERATIVE)
			target = find_closest_syndicate_operative(src)
	..()

/obj/item/pinpointer/syndicate_cyborg/AltClick(mob/living/user)
	switch_tracking_mode(user)

/obj/item/pinpointer/syndicate_cyborg/proc/switch_tracking_mode(mob/living/user)
	if(!user || !user.canUseTopic(src, BE_CLOSE, FALSE))
		return
	mode = (mode == TRACK_NUKE_DISK) ? TRACK_SYNDICATE_OPERATIVE : TRACK_NUKE_DISK
	if(isliving(loc))
		playsound(loc, 'sound/machines/triple_beep.ogg', 50, TRUE)
	scan_for_target()
	update_icon()
	var/mode_name = (mode == TRACK_NUKE_DISK) ? "Диск Ядерной Аутентификации" : "союзных оперативников"
	to_chat(user, "<span class='notice'>Пинпоинтер переключён на отслеживание: [mode_name].</span>")

/obj/item/pinpointer/spider_cyborg/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CYBORG_ITEM_TRAIT)

/obj/item/pinpointer/spider_cyborg/scan_for_target()
	target = null
	var/list/possible_targets = list()
	var/turf/here = get_turf(src)
	for(var/V in get_antag_minds(/datum/antagonist/ninja))
		var/datum/mind/M = V
		if(ishuman(M.current) && M.current.stat != DEAD && is_antag_training_atom(M.current) == is_antag_training_atom(src))
			possible_targets |= M.current
	var/mob/living/closest_weeaboo = get_closest_atom(/mob/living/carbon/human, possible_targets, here)
	if(closest_weeaboo)
		target = closest_weeaboo
	..()
