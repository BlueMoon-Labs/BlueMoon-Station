/obj/item/bodypart/chest
	name = BODY_ZONE_CHEST
	ru_name = "туловище"
	ru_name_v = "туловище"
	ru_name_y = "туловище"
	ru_name_capital = "Туловище"
	desc = "It's impolite to stare at a person's chest."
	icon_state = "default_human_chest"
	max_damage = 200
	body_zone = BODY_ZONE_CHEST
	body_part = CHEST
	as_mob_layer = CHEST_PART_LAYER
	px_x = 0
	px_y = 0
	stam_damage_coeff = 1
	max_stamina_damage = 200
	var/obj/item/cavity_item

/obj/item/bodypart/chest/can_dismembered()
	if(!((owner.stat == DEAD) || owner.InFullCritical()) || !get_organs())
		return FALSE
	return ..()

// Содержимое полости находится в теле, а после отделения остаётся в самой части.
/obj/item/bodypart/chest/proc/bind_cavity_item(obj/item/item)
	if(cavity_item || QDELETED(item) || item.loc != (owner || src) || (item.item_flags & IN_INVENTORY))
		return FALSE
	cavity_item = item
	RegisterSignal(item, list(COMSIG_MOVABLE_MOVED, COMSIG_ITEM_EQUIPPED, COMSIG_PARENT_QDELETING), PROC_REF(release_cavity_item))
	return TRUE

/obj/item/bodypart/chest/proc/release_cavity_item(obj/item/item)
	SIGNAL_HANDLER
	if(item != cavity_item || !item)
		return
	UnregisterSignal(item, list(COMSIG_MOVABLE_MOVED, COMSIG_ITEM_EQUIPPED, COMSIG_PARENT_QDELETING))
	cavity_item = null

/obj/item/bodypart/chest/proc/transfer_cavity_item(mob/living/carbon/destination)
	var/obj/item/item = cavity_item
	if(QDELETED(item) || QDELETED(owner) || item.loc != owner || QDELETED(destination))
		return
	var/obj/item/bodypart/chest/target = destination.limbs_by_id?[limb_slot_id]
	var/atom/fallback = destination.drop_location() || owner.drop_location()
	release_cavity_item(item)
	if(!istype(target) || target.cavity_item)
		item.forceMove(fallback)
		return
	item.forceMove(destination)
	if(QDELETED(item) || item.loc != destination || (item.item_flags & IN_INVENTORY))
		return
	if(!QDELETED(target) && target.owner == destination && (target.cavity_item == item || target.bind_cavity_item(item)))
		return
	item.forceMove(fallback)

/obj/item/bodypart/chest/Destroy()
	var/obj/item/item = cavity_item
	if(item)
		release_cavity_item(item)
		if(item.loc == (owner || src))
			qdel(item)
	return ..()

/obj/item/bodypart/chest/drop_organs(mob/user)
	if(cavity_item)
		cavity_item.forceMove(user.drop_location())
	return ..()

/obj/item/bodypart/chest/on_limb_attached(mob/living/carbon/body, special)
	..()
	var/obj/item/item = cavity_item
	if(!QDELETED(item) && item.loc == src)
		item.forceMove(body)
		if(!QDELETED(src) && !QDELETED(item) && item.loc == body && !bind_cavity_item(item) && !(item.item_flags & IN_INVENTORY))
			item.forceMove(body.drop_location())

/obj/item/bodypart/chest/monkey
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "default_monkey_chest"
	animal_origin = MONKEY_BODYPART

/obj/item/bodypart/chest/alien
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "alien_chest"
	dismemberable = 0
	max_damage = 500
	animal_origin = ALIEN_BODYPART

/obj/item/bodypart/chest/devil
	dismemberable = 0
	max_damage = 5000
	animal_origin = DEVIL_BODYPART

/obj/item/bodypart/chest/larva
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "larva_chest"
	dismemberable = 0
	max_damage = 50
	animal_origin = LARVA_BODYPART

/obj/item/bodypart/l_arm
	name = "left arm"
	ru_name = "левая рука"
	ru_name_v = "левой руке"
	ru_name_y = "левую руку"
	ru_name_capital = "Левая рука"
	desc = "Did you know that the word 'sinister' stems originally from the \
		Latin 'sinestra' (left hand), because the left hand was supposed to \
		be possessed by the devil? This arm appears to be possessed by no \
		one though."
	icon_state = "default_human_l_arm"
	attack_verb = list("slapped", "punched")
	max_damage = 50
	disable_threshold = 75
	max_stamina_damage = 50
	body_zone = BODY_ZONE_L_ARM
	module_sockets = list(LIMB_SOCKET_AUGMENT = /obj/item/organ/cyberimp/arm)
	body_part = ARM_LEFT
	as_mob_layer = ARMS_PART_LAYER
	aux_icons = list(BODY_ZONE_PRECISE_L_HAND = HANDS_PART_LAYER, "l_hand_behind" = BODY_BEHIND_LAYER)
	body_damage_coeff = 0.75
	held_index = 1
	px_x = -6
	px_y = 0
	stam_heal_tick = STAM_RECOVERY_LIMB

/obj/item/bodypart/l_arm/is_disabled()
	//owner null у отсоединённой конечности - null-гард живёт в родителе
	if(owner && HAS_TRAIT(owner, TRAIT_PARALYSIS_L_ARM))
		return BODYPART_DISABLED_PARALYSIS
	return ..()

/obj/item/bodypart/l_arm/set_disabled(new_disabled, silent = FALSE)
	. = ..()
	if(!.)
		return
	if(owner.stat < UNCONSCIOUS && !silent)
		switch(disabled)
			if(BODYPART_DISABLED_DAMAGE)
				if(!HAS_TRAIT(owner, TRAIT_ROBOTIC_ORGANISM)) // BLUEMOON ADD - роботы не кричат от боли
					owner.emote("scream")
				to_chat(owner, "<span class='userdanger'>Your [name] is too damaged to function!</span>")
			if(BODYPART_DISABLED_PARALYSIS)
				to_chat(owner, "<span class='userdanger'>You can't feel your [name]!</span>")
	if(held_index)
		owner.dropItemToGround(owner.get_item_for_held_index(held_index))
	if(owner.hud_used)
		var/atom/movable/screen/inventory/hand/L = owner.hud_used.hand_slots["[held_index]"]
		if(L)
			L.update_icon()

/obj/item/bodypart/l_arm/monkey
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "default_monkey_l_arm"
	animal_origin = MONKEY_BODYPART
	px_x = -5
	px_y = -3

/obj/item/bodypart/l_arm/alien
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "alien_l_arm"
	px_x = 0
	px_y = 0
	dismemberable = 0
	max_damage = 100
	animal_origin = ALIEN_BODYPART

/obj/item/bodypart/l_arm/devil
	dismemberable = 0
	max_damage = 5000
	animal_origin = DEVIL_BODYPART

/obj/item/bodypart/r_arm
	name = "right arm"
	ru_name = "правая рука"
	ru_name_v = "правой руке"
	ru_name_y = "правую руку"
	ru_name_capital = "Правая рука"
	desc = "Over 87% of humans are right handed. That figure is much lower \
		among humans missing their right arm."
	icon_state = "default_human_r_arm"
	attack_verb = list("slapped", "punched")
	max_damage = 50
	disable_threshold = 75
	body_zone = BODY_ZONE_R_ARM
	module_sockets = list(LIMB_SOCKET_AUGMENT = /obj/item/organ/cyberimp/arm)
	body_part = ARM_RIGHT
	as_mob_layer = ARMS_PART_LAYER
	aux_icons = list(BODY_ZONE_PRECISE_R_HAND = HANDS_PART_LAYER, "r_hand_behind" = BODY_BEHIND_LAYER)
	body_damage_coeff = 0.75
	held_index = 2
	px_x = 6
	px_y = 0
	stam_heal_tick = STAM_RECOVERY_LIMB
	max_stamina_damage = 50

/obj/item/bodypart/r_arm/is_disabled()
	if(owner && HAS_TRAIT(owner, TRAIT_PARALYSIS_R_ARM))
		return BODYPART_DISABLED_PARALYSIS
	return ..()

/obj/item/bodypart/r_arm/set_disabled(new_disabled, silent = FALSE)
	. = ..()
	if(!.)
		return
	if(owner.stat < UNCONSCIOUS && !silent)
		switch(disabled)
			if(BODYPART_DISABLED_DAMAGE)
				if(!HAS_TRAIT(owner, TRAIT_ROBOTIC_ORGANISM)) // BLUEMOON ADD - роботы не кричат от боли
					owner.emote("scream")
				to_chat(owner, "<span class='userdanger'>Your [name] is too damaged to function!</span>")
			if(BODYPART_DISABLED_PARALYSIS)
				to_chat(owner, "<span class='userdanger'>You can't feel your [name]!</span>")
	if(held_index)
		owner.dropItemToGround(owner.get_item_for_held_index(held_index))
	if(owner.hud_used)
		var/atom/movable/screen/inventory/hand/R = owner.hud_used.hand_slots["[held_index]"]
		if(R)
			R.update_icon()


/obj/item/bodypart/r_arm/monkey
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "default_monkey_r_arm"
	animal_origin = MONKEY_BODYPART
	px_x = 5
	px_y = -3

/obj/item/bodypart/r_arm/alien
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "alien_r_arm"
	px_x = 0
	px_y = 0
	dismemberable = 0
	max_damage = 100
	animal_origin = ALIEN_BODYPART

/obj/item/bodypart/r_arm/devil
	dismemberable = 0
	max_damage = 5000
	animal_origin = DEVIL_BODYPART

/obj/item/bodypart/l_leg
	name = "left leg"
	ru_name = "левая нога"
	ru_name_v = "левой ноге"
	ru_name_y = "левую ногу"
	ru_name_capital = "Левая нога"
	desc = "Some athletes prefer to tie their left shoelaces first for good \
		luck. In this instance, it probably would not have helped."
	icon_state = "default_human_l_leg"
	attack_verb = list("kicked", "stomped")
	max_damage = 50
	disable_threshold = 75
	body_zone = BODY_ZONE_L_LEG
	module_sockets = list(LIMB_SOCKET_AUGMENT = /obj/item/organ/cyberimp/leg)
	body_part = LEG_LEFT
	as_mob_layer = LEGS_FRONT_PART_LAYER
	behind_mob_layer = LEGS_PART_LAYER
	body_damage_coeff = 0.75
	px_x = -2
	px_y = 12
	stam_heal_tick = STAM_RECOVERY_LIMB
	max_stamina_damage = 50

/obj/item/bodypart/l_leg/is_disabled()
	if(owner && HAS_TRAIT(owner, TRAIT_PARALYSIS_L_LEG))
		return BODYPART_DISABLED_PARALYSIS
	return ..()

/obj/item/bodypart/l_leg/set_disabled(new_disabled, silent = FALSE)
	. = ..()
	if(!. || owner.stat >= UNCONSCIOUS)
		return
	if(!silent)
		switch(disabled)
			if(BODYPART_DISABLED_DAMAGE)
				if(!HAS_TRAIT(owner, TRAIT_ROBOTIC_ORGANISM)) // BLUEMOON ADD - роботы не кричат от боли
					owner.emote("scream")
				to_chat(owner, "<span class='userdanger'>Your [name] is too damaged to function!</span>")
			if(BODYPART_DISABLED_PARALYSIS)
				to_chat(owner, "<span class='userdanger'>You can't feel your [name]!</span>")

/obj/item/bodypart/l_leg/digitigrade
	name = "left digitigrade leg"
	use_digitigrade = FULL_DIGITIGRADE
	digitigrade_type = "digitigrade"

/obj/item/bodypart/l_leg/monkey
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "default_monkey_l_leg"
	animal_origin = MONKEY_BODYPART
	px_y = 4

/obj/item/bodypart/l_leg/alien
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "alien_l_leg"
	px_x = 0
	px_y = 0
	dismemberable = 0
	max_damage = 100
	animal_origin = ALIEN_BODYPART

/obj/item/bodypart/l_leg/devil
	dismemberable = 0
	max_damage = 5000
	animal_origin = DEVIL_BODYPART

/obj/item/bodypart/r_leg
	name = "right leg"
	ru_name = "правая нога"
	ru_name_v = "правой ноге"
	ru_name_y = "правую ногу"
	ru_name_capital = "Правая нога"
	desc = "You put your right leg in, your right leg out. In, out, in, out, \
		shake it all about. And apparently then it detaches.\n\
		The hokey pokey has certainly changed a lot since space colonisation."
	// alternative spellings of 'pokey' are availible
	icon_state = "default_human_r_leg"
	attack_verb = list("kicked", "stomped")
	max_damage = 50
	body_zone = BODY_ZONE_R_LEG
	module_sockets = list(LIMB_SOCKET_AUGMENT = /obj/item/organ/cyberimp/leg)
	body_part = LEG_RIGHT
	as_mob_layer = LEGS_FRONT_PART_LAYER
	behind_mob_layer = LEGS_PART_LAYER
	body_damage_coeff = 0.75
	px_x = 2
	px_y = 12
	max_stamina_damage = 50
	stam_heal_tick = STAM_RECOVERY_LIMB

/obj/item/bodypart/r_leg/is_disabled()
	if(owner && HAS_TRAIT(owner, TRAIT_PARALYSIS_R_LEG))
		return BODYPART_DISABLED_PARALYSIS
	return ..()

/obj/item/bodypart/r_leg/set_disabled(new_disabled, silent = FALSE)
	. = ..()
	if(!. || owner.stat >= UNCONSCIOUS)
		return
	if(!silent)
		switch(disabled)
			if(BODYPART_DISABLED_DAMAGE)
				if(!HAS_TRAIT(owner, TRAIT_ROBOTIC_ORGANISM)) // BLUEMOON ADD - роботы не кричат от боли
					owner.emote("scream")
				to_chat(owner, "<span class='userdanger'>Your [name] is too damaged to function!</span>")
			if(BODYPART_DISABLED_PARALYSIS)
				to_chat(owner, "<span class='userdanger'>You can't feel your [name]!</span>")

/obj/item/bodypart/r_leg/digitigrade
	name = "right digitigrade leg"
	use_digitigrade = FULL_DIGITIGRADE
	digitigrade_type = "digitigrade"

/obj/item/bodypart/r_leg/monkey
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "default_monkey_r_leg"
	animal_origin = MONKEY_BODYPART
	px_y = 4

/obj/item/bodypart/r_leg/alien
	icon = 'icons/mob/animal_parts.dmi'
	icon_state = "alien_r_leg"
	px_x = 0
	px_y = 0
	dismemberable = 0
	max_damage = 100
	animal_origin = ALIEN_BODYPART

/obj/item/bodypart/r_leg/devil
	dismemberable = 0
	max_damage = 5000
	animal_origin = DEVIL_BODYPART
