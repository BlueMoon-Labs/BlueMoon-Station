#define COIL_PIXEL_OFFSET 12

/datum/species/proc/sync_coiling_action(mob/living/carbon/human/body, datum/sprite_accessory/taur/taur)
	// Только две исходные формы имеют соответствующую позу.
	var/can_coil = taur && (taur.type == /datum/sprite_accessory/taur/naga || taur.type == /datum/sprite_accessory/taur/naga/coiled)
	if(can_coil && (!HAS_TRAIT(body, TRAIT_NAGA_ANATOMY) || body.get_bodypart(BODY_ZONE_L_LEG)))
		grant_species_action(body, /datum/action/innate/ability/coiling)
		return
	if(!length(species_actions))
		return
	var/datum/action/innate/ability/coiling/owned = locate() in species_actions
	if(!QDELETED(owned))
		qdel(owned)

/datum/sprite_accessory/taur/naga/display_variant(mob/living/carbon/human/body)
	if(type == /datum/sprite_accessory/taur/naga && HAS_TRAIT(body, TRAIT_TAIL_COILED))
		return GLOB.taur_list[/datum/sprite_accessory/taur/naga/coiled::name] || src
	return src

/datum/action/innate/ability/coiling
	name = "Coil Grabbed Mob"
	check_flags = AB_CHECK_CONSCIOUS
	button_icon_state = "coil_icon"
	icon_icon = 'icons/mob/actions/actions_snake.dmi'
	background_icon_state = "bg_alien"
	required_mobility_flags = MOBILITY_STAND
	var/mob/living/carbon/human/currently_coiled

/datum/action/innate/ability/coiling/Activate()
	if(!IsAvailable() || !ishuman(owner))
		return
	var/mob/living/carbon/human/user = owner
	if(!currently_coiled)
		if(ishuman(user.pulling))
			coil_mob(user.pulling)
		return
	if(user.pulling != currently_coiled || QDELETED(currently_coiled))
		cancel_coil()
		return
	if(user.grab_state == GRAB_AGGRESSIVE && user.voremode)
		user.vore_attack(user, currently_coiled, user)
	else
		currently_coiled.grabbedby(user)

/datum/action/innate/ability/coiling/proc/update_coil_offset(atom/source, old_dir, new_dir)
	SIGNAL_HANDLER
	if(QDELETED(currently_coiled) || source != owner)
		return
	var/offset = (new_dir == NORTH || new_dir == EAST) ? -COIL_PIXEL_OFFSET : COIL_PIXEL_OFFSET
	currently_coiled.pixel_x = currently_coiled.get_standard_pixel_x_offset() + offset

/datum/action/innate/ability/coiling/proc/coil_mob(mob/living/carbon/human/victim)
	var/mob/living/carbon/human/user = owner
	if(currently_coiled || !istype(user) || QDELETED(victim) || user.pulling != victim || user == victim || HAS_TRAIT(user, TRAIT_TAIL_COILED))
		return
	var/previous_grab = user.grab_state
	var/turf/location = get_turf(user)
	if(!location || (victim.loc != location && !victim.forceMove(location)) || QDELETED(src) || QDELETED(user) || QDELETED(victim) || owner != user || victim.loc != location || get_turf(user) != location)
		return
	if(!user.pulling)
		user.start_pulling(victim)
	if(QDELETED(src) || QDELETED(user) || QDELETED(victim) || owner != user || user.pulling != victim)
		return
	currently_coiled = victim
	RegisterSignals(user, list(COMSIG_LIVING_RESTING, COMSIG_LIVING_STOPPED_PULLING), PROC_REF(cancel_coil))
	RegisterSignal(user, COMSIG_ATOM_DIR_CHANGE, PROC_REF(update_coil_offset))
	RegisterSignal(victim, COMSIG_PARENT_QDELETING, PROC_REF(cancel_coil))
	ADD_TRAIT(user, TRAIT_TAIL_COILED, REF(src))
	// Смещение слоёв уже учитывает захват и снимается штатным reset_pull_layer().
	for(var/index in 1 to previous_grab)
		if(currently_coiled != victim || QDELETED(victim) || user.grab_state >= previous_grab)
			break
		var/grip = user.grab_state
		victim.grabbedby(user)
		if(QDELETED(src) || QDELETED(user) || QDELETED(victim) || owner != user || user.pulling != victim || user.grab_state <= grip)
			break
	if(QDELETED(src) || QDELETED(victim) || QDELETED(user) || currently_coiled != victim || owner != user)
		return
	if(user.pulling != victim)
		cancel_coil()
		return
	victim.visible_message(span_warning("[user] обвивает [victim] хвостом!"), span_userdanger("[user] обвивает вас хвостом!"))
	user.update_pull_layer(victim)
	update_coil_offset(user, null, user.dir)
	user.update_mutant_bodyparts()

/datum/action/innate/ability/coiling/proc/cancel_coil(datum/source)
	SIGNAL_HANDLER
	if(!currently_coiled)
		return
	var/mob/living/carbon/human/user = owner
	var/mob/living/carbon/human/victim = currently_coiled
	currently_coiled = null
	UnregisterSignal(victim, COMSIG_PARENT_QDELETING)
	UnregisterSignal(user, list(COMSIG_LIVING_RESTING, COMSIG_LIVING_STOPPED_PULLING, COMSIG_ATOM_DIR_CHANGE))
	if(!QDELETED(victim) && !victim.buckled)
		victim.pixel_x = victim.get_standard_pixel_x_offset()
		if(!QDELETED(user) && user.pulling == victim)
			user.set_pull_offsets(victim, user.grab_state)
	if(!QDELETED(user))
		REMOVE_TRAIT(user, TRAIT_TAIL_COILED, REF(src))
		if(user.dna?.species && !user.dna.losing_species)
			user.update_mutant_bodyparts()

/datum/action/innate/ability/coiling/Remove(mob/remove_from)
	cancel_coil()
	return ..()

#undef COIL_PIXEL_OFFSET
