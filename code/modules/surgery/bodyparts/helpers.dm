
/mob/living/proc/get_bodypart(zone)
	return

/mob/living/carbon/get_bodypart(zone)
	RETURN_TYPE(/obj/item/bodypart)

	if(!zone)
		zone = BODY_ZONE_CHEST
	zone = limb_aliases?[zone] || zone
	// Именованное место остаётся пустым при ампутации, даже если рядом есть ещё одна такая же часть.
	if(limb_slots?[zone])
		return limbs_by_id?[zone]
	for(var/obj/item/bodypart/part as anything in bodyparts)
		if(part.body_zone == zone)
			return part

///Get the bodypart for whatever hand we have active, Only relevant for carbons
/mob/proc/get_active_hand()
	return FALSE

/mob/living/carbon/get_active_hand()
	if(active_hand_index > 0 && active_hand_index <= length(hand_bodyparts))
		return hand_bodyparts[active_hand_index]

/mob/living/carbon/has_hand_for_held_index(i)
	if(i > 0 && i <= length(hand_bodyparts))
		var/obj/item/bodypart/hand = hand_bodyparts[i]
		if(hand && !hand.disabled)
			return hand
	return FALSE

/mob/living/carbon/put_in_hand(obj/item/I, hand_index, forced = FALSE, ignore_anim = TRUE)
	if(!forced && hand_index && length(hand_bodyparts) >= hand_index)
		var/obj/item/bodypart/arm = hand_bodyparts[hand_index]
		if(arm && arm.is_disabled() == BODYPART_DISABLED_WOUND)
			to_chat(src, span_warning("Ваша [arm.ru_name] слишком повреждена, чтобы удержать [I]!"))
			if(has_pain(arm))
				emote("realagony")
			return FALSE
	return ..()

/mob/proc/has_left_hand(check_disabled = TRUE)
	return TRUE

/mob/living/carbon/has_left_hand(check_disabled = TRUE)
	for(var/obj/item/bodypart/L in hand_bodyparts)
		if(L.held_index % 2)
			if(!check_disabled || !L.disabled)
				return TRUE
	return FALSE

/mob/living/carbon/alien/larva/has_left_hand()
	return TRUE


/mob/proc/has_right_hand(check_disabled = TRUE)
	return TRUE

/mob/living/carbon/has_right_hand(check_disabled = TRUE)
	for(var/obj/item/bodypart/L in hand_bodyparts)
		if(!(L.held_index % 2))
			if(!check_disabled || !L.disabled)
				return TRUE
	return FALSE

/mob/living/carbon/alien/larva/has_right_hand()
	return TRUE

/mob/proc/has_left_leg()
	return TRUE

/mob/living/carbon/has_left_leg()
	if(HAS_TRAIT(src, TRAIT_NAGA_ANATOMY))
		return FALSE
	var/obj/item/bodypart/l_leg = get_bodypart(BODY_ZONE_L_LEG)
	if(l_leg)
		return TRUE
	else
		return FALSE

/mob/proc/has_right_leg()
	return TRUE

/mob/living/carbon/has_right_leg()
	if(HAS_TRAIT(src, TRAIT_NAGA_ANATOMY))
		return FALSE
	var/obj/item/bodypart/r_leg = get_bodypart(BODY_ZONE_R_LEG)
	if(r_leg)
		return TRUE
	else
		return FALSE

//Limb numbers
/mob/proc/get_num_arms(check_disabled = TRUE)
	return 2

/mob/living/carbon/get_num_arms(check_disabled = TRUE)
	. = 0
	for(var/X in bodyparts)
		var/obj/item/bodypart/affecting = X
		if(affecting.body_part == ARM_RIGHT)
			if(!check_disabled || !affecting.disabled)
				.++
		if(affecting.body_part == ARM_LEFT)
			if(!check_disabled || !affecting.disabled)
				.++


//sometimes we want to ignore that we don't have the required amount of arms.
/mob/proc/get_arm_ignore()
	return FALSE

/mob/living/carbon/alien/larva/get_arm_ignore()
	return TRUE //so we can still handcuff larvas.


/mob/proc/get_num_legs(check_disabled = TRUE)
	return 2

/mob/living/carbon/get_num_legs(check_disabled = TRUE)
	. = 0
	for(var/X in bodyparts)
		var/obj/item/bodypart/affecting = X
		if(affecting.body_part == LEG_RIGHT)
			if(!check_disabled || !affecting.disabled)
				.++
		if(affecting.body_part == LEG_LEFT)
			if(!check_disabled || !affecting.disabled)
				.++

// Нормированная опора для движения отделена от наличия ног и ступней.
/mob/proc/get_num_supporting_limbs(check_disabled = TRUE)
	return get_num_legs(check_disabled)

/mob/living/carbon/get_num_supporting_limbs(check_disabled = TRUE)
	if(check_disabled && ishuman(src) && mind && (HAS_TRAIT(src, TRAIT_NAGA_ANATOMY) != HAS_MIND_TRAIT(src, TRAIT_NAGA_LOCOMOTION)))
		return 0
	. = 0
	for(var/obj/item/bodypart/part as anything in bodyparts)
		if(check_disabled && part.disabled)
			continue
		var/datum/limb_slot/place = limb_slots?[part.limb_slot_id]
		. += place?.support

//sometimes we want to ignore that we don't have the required amount of legs.
/mob/proc/get_leg_ignore()
	return FALSE

/mob/living/carbon/get_leg_ignore()
	if(movement_type & (FLYING|FLOATING))
		return TRUE
	return FALSE

/mob/living/carbon/alien/larva/get_leg_ignore()
	return TRUE

/mob/living/proc/get_missing_limbs(exclude_head = FALSE)
	return list()

/mob/living/carbon/get_missing_limbs(exclude_head = FALSE)
	. = list()
	for(var/id in limb_slots)
		var/datum/limb_slot/place = limb_slots[id]
		if(!place.report_missing || (exclude_head && place.zone == BODY_ZONE_HEAD))
			continue
		if(!limbs_by_id[id])
			. += id

/mob/living/proc/get_disabled_limbs()
	return list()

/mob/living/carbon/get_disabled_limbs()
	. = list()
	for(var/obj/item/bodypart/part as anything in bodyparts)
		var/datum/limb_slot/place = limb_slots?[part.limb_slot_id]
		if(part.disabled && place?.report_missing)
			. += part.limb_slot_id

///Remove a specific embedded item from the carbon mob
/mob/living/carbon/proc/remove_embedded_object(obj/item/I)
	SEND_SIGNAL(src, COMSIG_CARBON_EMBED_REMOVAL, I)

///Remove all embedded objects from all limbs on the carbon mob
/mob/living/carbon/proc/remove_all_embedded_objects()
	for(var/X in bodyparts)
		var/obj/item/bodypart/L = X
		for(var/obj/item/I in L.embedded_objects)
			remove_embedded_object(I)

/mob/living/carbon/proc/has_embedded_objects(include_harmless=FALSE)
	for(var/X in bodyparts)
		var/obj/item/bodypart/L = X
		for(var/obj/item/I in L.embedded_objects)
			if(!include_harmless && I.isEmbedHarmless())
				continue
			return TRUE


// Тип для регенерации берём из той же схемы, которая создала тело.
/mob/living/carbon/proc/newBodyPart(zone, robotic, fixed_icon)
	var/datum/limb_slot/place = limb_slots?[zone]
	if(!place)
		return null
	var/obj/item/bodypart/part = new place.part_type()
	part.limb_slot_id = zone
	part.held_index = place.hand_index
	part.update_limb(fixed_icon, src)
	if(robotic)
		part.change_bodypart_status(BODYPART_ROBOTIC)
		part.body_markings = null
	return part

/mob/living/carbon/proc/get_body_parts_flags()
	for(var/X in bodyparts)
		var/obj/item/bodypart/L = X
		switch(L.body_part)
			if(CHEST)
				. |= GROIN
			if(LEG_LEFT)
				. |= FOOT_LEFT
			if(LEG_RIGHT)
				. |= FOOT_RIGHT
			if(ARM_LEFT)
				. |= HAND_LEFT
			if(ARM_RIGHT)
				. |= HAND_RIGHT
		. |= L.body_part
