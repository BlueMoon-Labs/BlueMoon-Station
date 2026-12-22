/obj/effect/proc_holder/spell/targeted/lichdom
	name = "Bind Soul"
	desc = "Темный некромантский договор, который может навсегда связать вашу душу с предметом \
	по вашему выбору. Пока и ваше тело, и предмет остаются \
	неповрежденными и находятся на одном плане, вы можете возродиться после смерти, хотя время \
	между реинкарнациями неуклонно растет по мере использования вместе со слабостью \
	, которую новое тело скелета испытает при «рождении». Обратите внимание, что \
	, становясь личем, уничтожает все внутренние органы, кроме мозга."
	school = "necromancy"
	charge_max = 10
	clothes_req = NONE
	centcom_cancast = 0
	invocation = "NECREM IMORTIUM!"
	invocation_type = "shout"
	range = -1
	level_max = 0 //cannot be improved
	cooldown_min = 10
	include_user = 1

	action_icon = 'icons/mob/actions/actions_spells.dmi'
	action_icon_state = "skeleton"

/obj/effect/proc_holder/spell/targeted/lichdom/cast(list/targets,mob/user = usr)
	for(var/mob/M in targets)
		var/list/hand_items = list()
		if(iscarbon(M))
			hand_items = list(M.get_active_held_item(),M.get_inactive_held_item())
		if(!hand_items.len)
			to_chat(M, "<span class='caution'>You must hold an item you wish to make your phylactery...</span>")
			return

		var/obj/item/marked_item

		for(var/obj/item/item in hand_items)
			// I ensouled the nuke disk once. But it's probably a really
			// mean tactic, so probably should discourage it.
			if((item.item_flags & ABSTRACT) || HAS_TRAIT(item, TRAIT_NODROP) || SEND_SIGNAL(item, COMSIG_ITEM_IMBUE_SOUL, user))
				continue
			marked_item = item
			to_chat(M, "<span class='warning'>You begin to focus your very being into [item]...</span>")
			break

		if(!marked_item)
			to_chat(M, "<span class='warning'>None of the items you hold are suitable for emplacement of your fragile soul.</span>")
			return

		playsound(user, 'sound/effects/pope_entry.ogg', 100)

		if(!do_after(M, 5 SECONDS, marked_item, timed_action_flags = (IGNORE_USER_LOC_CHANGE|IGNORE_HELD_ITEM)))
			to_chat(M, "<span class='warning'>Your soul snaps back to your body as you stop ensouling [marked_item]!</span>")
			return

		marked_item.name = "ensouled [marked_item.name]"
		marked_item.desc += "\n Этот предмет окружает ужасная аура, само его существование оскорбительно для самой жизни..."
		marked_item.add_atom_colour("#003300", ADMIN_COLOUR_PRIORITY)

		new /obj/item/phylactery(marked_item, M.mind)

		to_chat(M, "<span class='userdanger'>With a hideous feeling of emptiness you watch in horrified fascination as skin sloughs off bone! Blood boils, nerves disintegrate, eyes boil in their sockets! As your organs crumble to dust in your fleshless chest you come to terms with your choice. You're a lich!</span>")
		M.set_species(/datum/species/skeleton/space)
		if(ishuman(M))
			var/mob/living/carbon/human/H = M
			H.dropItemToGround(H.w_uniform)
			H.dropItemToGround(H.wear_suit)
			H.dropItemToGround(H.head)
			H.equip_to_slot_or_del(new /obj/item/clothing/suit/wizrobe/black(H), ITEM_SLOT_OCLOTHING)
			H.equip_to_slot_or_del(new /obj/item/clothing/head/wizard/black(H), ITEM_SLOT_HEAD)
			H.equip_to_slot_or_del(new /obj/item/clothing/under/color/black(H), ITEM_SLOT_ICLOTHING)

		// you only get one phylactery.
		M.mind.RemoveSpell(src)


/obj/item/phylactery
	name = "phylactery"
	desc = "Хранит души. Оживляет личей. Также отпугивает комаров."
	icon = 'icons/obj/projectiles.dmi'
	icon_state = "bluespace"
	color = "#003300"
	light_color = "#003300"
	var/lon_range = 3
	var/resurrections = 0
	var/datum/mind/mind
	var/respawn_time = 1800

	var/static/active_phylacteries = 0

/obj/item/phylactery/Initialize(mapload, datum/mind/newmind)
	. = ..()
	if(!newmind)
		stack_trace("A phylactery was created with no target mind")
		return INITIALIZE_HINT_QDEL
	mind = newmind
	name = "phylactery of [mind.name]"

	active_phylacteries++
	GLOB.poi_list |= src
	START_PROCESSING(SSobj, src)
	RegisterSignal(SSactivity, COMSIG_THREAT_CALC, PROC_REF(get_threat))
	set_light(lon_range)
	if(initial(SSticker.mode.round_ends_with_antag_death))
		SSticker.mode.round_ends_with_antag_death = FALSE

/obj/item/phylactery/Destroy(force=FALSE)
	STOP_PROCESSING(SSobj, src)
	UnregisterSignal(SSactivity, COMSIG_THREAT_CALC)
	active_phylacteries--
	GLOB.poi_list -= src
	if(!active_phylacteries)
		SSticker.mode.round_ends_with_antag_death = initial(SSticker.mode.round_ends_with_antag_death)
	. = ..()

/obj/item/phylactery/process()
	if(QDELETED(mind))
		qdel(src)
		return

	if(!mind.current || (mind.current && mind.current.stat == DEAD))
		addtimer(CALLBACK(src, PROC_REF(rise)), respawn_time, TIMER_UNIQUE)

/obj/item/phylactery/proc/get_threat(datum/source, list/threat_list)
	SIGNAL_HANDLER
	if(mind?.current?.stat == DEAD)
		if(!("phylactery" in threat_list))
			threat_list["phylactery"] = 0
		threat_list["phylactery"] += 25

/obj/item/phylactery/proc/rise()
	if(mind.current && mind.current.stat != DEAD)
		return "[mind] already has a living body: [mind.current]"

	var/turf/item_turf = get_turf(src)
	if(!item_turf)
		return "[src] is not at a turf? NULLSPACE!?"

	var/mob/living/old_body = mind.current
	var/mob/living/carbon/human/lich_fetch = new(item_turf)

	lich_fetch.real_name = mind.name
	var/mob/living/carbon/human/lich = lich_fetch
	lich.set_species(/datum/species/skeleton/space)
	lich.dna.update_dna_identity()

	lich.equip_to_slot_or_del(new /obj/item/clothing/shoes/sandal/magic(lich), ITEM_SLOT_FEET)
	lich.equip_to_slot_or_del(new /obj/item/clothing/under/color/black(lich), ITEM_SLOT_ICLOTHING)
	lich.equip_to_slot_or_del(new /obj/item/clothing/suit/wizrobe/black(lich), ITEM_SLOT_OCLOTHING)
	lich.equip_to_slot_or_del(new /obj/item/clothing/head/wizard/black(lich), ITEM_SLOT_HEAD)

	mind.transfer_to(lich)
	mind.grab_ghost(force=TRUE)
	to_chat(lich, "<span class='warning'>Your bones clatter and shudder as you are pulled back into this world!</span>")
	var/turf/body_turf = get_turf(old_body)
	lich.forceMove(item_turf)
	lich.DefaultCombatKnockdown(200 + 200*resurrections)
	resurrections++
	if(old_body && old_body.loc)
		if(iscarbon(old_body))
			var/mob/living/carbon/C = old_body
			for(var/obj/item/W in C)
				C.dropItemToGround(W)
			for(var/X in C.internal_organs)
				var/obj/item/organ/I = X
				I.Remove()
				I.forceMove(body_turf)
		var/wheres_wizdo = dir2text(get_dir(body_turf, item_turf))
		if(wheres_wizdo)
			old_body.visible_message("<span class='warning'>Suddenly [old_body.name]'s corpse falls to pieces! You see a strange energy rise from the remains, and speed off towards the [wheres_wizdo]!</span>")
			body_turf.Beam(item_turf,icon_state="lichbeam",time=10+10*resurrections,maxdistance=INFINITY)
		old_body.dust()


	return "Respawn of [mind] successful."
