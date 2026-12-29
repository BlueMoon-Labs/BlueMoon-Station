/mob/living/carbon/death(gibbed)
	if(stat == DEAD)
		return

	silent = FALSE
	losebreath = 0
	breathing_loop.stop()

	if(!gibbed && !HAS_TRAIT(src, TRAIT_DEATHCOMA))
		emote("deathgasp")

	. = ..()

	for(var/T in get_traumas())
		var/datum/brain_trauma/BT = T
		BT.on_death()

	if(SSticker.mode)
		SSticker.mode.check_win() //Calls the rounds wincheck, mainly for wizard, malf, and changeling now

/mob/living/carbon/gib(no_brain, no_organs, no_bodyparts, datum/explosion/was_explosion, drop_items = FALSE)
	var/atom/Tsec = drop_location()
	for(var/mob/M in src)
		if(M in stomach_contents)
			remove_from_stomach(M)
		M.forceMove(Tsec)
		M.visible_message("<span class='danger'>[M] bursts out of [src]!</span>",
			"<span class='danger'>You burst out of [src]!</span>")
	..()

/// Removes and gibs the head only (e.g. point-blank KS-23/sniper headshot). Used by nutcracker and projectile on_hit.
/mob/living/carbon/proc/gib_head()
	var/obj/item/bodypart/head = get_bodypart(BODY_ZONE_HEAD)
	if(!head)
		return
	var/turf/T = get_turf(src)
	var/list/organs = getorganszone(BODY_ZONE_HEAD) + getorganszone("eyes") + getorganszone("mouth")
	for(var/internal_organ in organs)
		var/obj/item/organ/I = internal_organ
		I.Remove()
		I.forceMove(T)
	head.drop_limb()
	qdel(head)
	new gib_type(T, 1, get_static_viruses())
	add_splatter_floor(T)
	playsound(src, 'sound/effects/splat.ogg', 50, 1)

/mob/living/carbon/spill_organs(no_brain, no_organs, no_bodyparts, datum/explosion/was_explosion)
	var/atom/Tsec = drop_location()
	if(consciousness_carrier && !no_brain)
		var/obj/item/item = remove_consciousness_carrier()
		if(item && was_explosion)
			LAZYADD(item.acted_explosions, was_explosion.explosion_id)
	if(!no_bodyparts)
		if(no_organs)//so the organs don't get transfered inside the bodyparts we'll drop.
			for(var/X in internal_organs)
				if(no_brain || !istype(X, /obj/item/organ/brain))
					qdel(X)
		else //we're going to drop all bodyparts except chest, so the only organs that needs spilling are those inside it.
			for(var/X in internal_organs)
				var/obj/item/organ/O = X
				if(no_brain && istype(O, /obj/item/organ/brain))
					qdel(O) //so the brain isn't transfered to the head when the head drops.
					continue
				if(!(O.organ_flags & ORGAN_NO_DISMEMBERMENT) && check_zone(O.zone) == BODY_ZONE_CHEST)
					if(was_explosion)
						LAZYADD(O.acted_explosions, was_explosion.explosion_id)
					O.Remove()
					O.forceMove(Tsec)
					O.throw_at(get_edge_target_turf(src,pick(GLOB.alldirs)),rand(1,3),5)
	else
		for(var/X in internal_organs)
			var/obj/item/organ/I = X
			if(I.organ_flags & ORGAN_NO_DISMEMBERMENT || (no_brain && istype(I, /obj/item/organ/brain)) || (no_organs && !istype(I, /obj/item/organ/brain)))
				qdel(I)
				continue
			if(was_explosion)
				LAZYADD(I.acted_explosions, was_explosion.explosion_id)
			I.Remove()
			I.forceMove(Tsec)
			I.throw_at(get_edge_target_turf(src,pick(GLOB.alldirs)),rand(1,3),5)

/mob/living/carbon/spread_bodyparts(keep_head = FALSE, datum/explosion/was_explosion)
	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		if(keep_head && BP.body_part == HEAD)
			continue
		if(was_explosion)
			LAZYADD(BP.acted_explosions, was_explosion.explosion_id)
		BP.drop_limb()
		BP.throw_at(get_edge_target_turf(src,pick(GLOB.alldirs)),rand(1,3),5)
