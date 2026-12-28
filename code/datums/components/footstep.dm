///Footstep component. Plays footsteps at parents location when it is appropriate.
/datum/component/footstep
	///How many steps the parent has taken since the last time a footstep was played
	var/steps = 0
	///volume determines the extra volume of the footstep. This is multiplied by the base volume, should there be one.
	var/volume
	///e_range stands for extra range - aka how far the sound can be heard. This is added to the base value and ignored if there isn't a base value.
	var/e_range
	///footstep_type is a define which determines what kind of sounds should get chosen.
	var/footstep_type
	///This can be a list OR a soundfile OR null. Determines whatever sound gets played.
	var/footstep_sounds

/datum/component/footstep/Initialize(footstep_type_ = FOOTSTEP_MOB_BAREFOOT, volume_ = 0.5, e_range_ = -1)
	if(!isliving(parent))
		return COMPONENT_INCOMPATIBLE
	volume = volume_
	e_range = e_range_
	footstep_type = footstep_type_
	switch(footstep_type)
		if(FOOTSTEP_MOB_HUMAN)
			if(!ishuman(parent))
				return COMPONENT_INCOMPATIBLE
			RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(play_humanstep))
			return
		if(FOOTSTEP_MOB_CLAW)
			footstep_sounds = GLOB.clawfootstep
		if(FOOTSTEP_MOB_BAREFOOT)
			footstep_sounds = GLOB.barefootstep
		if(FOOTSTEP_MOB_HEAVY)
			footstep_sounds = GLOB.heavyfootstep
		if(FOOTSTEP_MOB_SHOE)
			footstep_sounds = GLOB.footstep
		if(FOOTSTEP_MOB_SLIME)
			footstep_sounds = FOOTSTEP_SOUND_SLIME
		if(FOOTSTEP_MOB_CRAWL)
			footstep_sounds = FOOTSTEP_SOUND_CRAWL
		if(FOOTSTEP_MOB_BONE)
			footstep_sounds = FOOTSTEP_SOUND_BONE
		if(FOOTSTEP_OBJ_ROBOT)
			footstep_sounds = FOOTSTEP_SOUND_OBJ_ROBOT
			RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(play_simplestep_machine))
			return
	RegisterSignal(parent, COMSIG_MOVABLE_MOVED, PROC_REF(play_simplestep)) //Note that this doesn't get called for humans.

///Prepares a footstep. Determines if it should get played. Returns the turf it should get played on. Note that it is always a /turf/open
/datum/component/footstep/proc/prepare_step()
	if(SSlag_switch.measures[DISABLE_FOOTSTEPS] && !HAS_TRAIT(parent, TRAIT_BYPASS_MEASURES))
		return
	var/turf/open/T = get_turf(parent)
	if(!istype(T))
		return

	var/mob/living/LM = parent
	if(!T.footstep || LM.buckled || !CHECK_MOBILITY(LM, MOBILITY_STAND) || LM.throwing || (LM.movement_type & (VENTCRAWLING | FLYING)))
		if(LM.lying && !LM.buckled)
			playsound(T, FOOTSTEP_SOUND_CRAWL, 15 * volume, TRUE, frequency = get_rand_frequency_medium_range(), falloff_distance = 1)
		return

	if(HAS_TRAIT(LM, TRAIT_SILENT_STEP))
		return

	// Walking in VR is silent for every avatar, including heavy characters who
	// are exempt from the regular carbon walking-sound suppression below.
	if(iscarbon(LM) && LM.m_intent == MOVE_INTENT_WALK && LM.GetComponent(/datum/component/virtual_reality))
		return

	if(iscarbon(LM) && (LM.mob_weight < MOB_WEIGHT_HEAVY)) // BLUEMOON CHANGES - добавлена проверка для квирков сверхтяжёлого и тяжёлого
		var/mob/living/carbon/C = LM
		if(!C.get_bodypart(BODY_ZONE_L_LEG) && !C.get_bodypart(BODY_ZONE_R_LEG))
			return
		if(C.m_intent == MOVE_INTENT_WALK)
			return
	steps++

	if(steps >= 6)
		steps = 0

	if(steps % 2)
		return

	if(steps != 0 && !LM.has_gravity(T)) // don't need to step as often when you hop around
		return
	return T

/datum/component/footstep/proc/play_simplestep()
	var/mob/living/LM = parent
	var/turf/open/T = prepare_step()
	if(!T)
		return
	if(isfile(footstep_sounds) || istext(footstep_sounds))
		var/vol = volume
		if(footstep_type == FOOTSTEP_MOB_BONE)
			vol *= 50
		playsound(T, footstep_sounds, vol, TRUE, frequency = get_rand_frequency_medium_range(), falloff_distance = 1)
	else
		var/turf_footstep
		switch(footstep_type)
			if(FOOTSTEP_MOB_CLAW)
				turf_footstep = T.clawfootstep
			if(FOOTSTEP_MOB_BAREFOOT)
				turf_footstep = T.barefootstep
			if(FOOTSTEP_MOB_HEAVY)
				turf_footstep = T.heavyfootstep
			if(FOOTSTEP_MOB_SHOE)
				turf_footstep = T.footstep

		if(!turf_footstep)
			return
		var/list/footstep_entry = footstep_sounds[turf_footstep]
		if(!footstep_entry)
			return
		playsound(
			T,
			pick(footstep_entry[1]),
			footstep_entry[2] * volume * rand(90, 110) / 100,
			TRUE,
			footstep_entry[3] + e_range,
			frequency = get_rand_frequency_medium_range(), falloff_distance = 1
		)
	play_fov_effect(LM, 3, "footstep", dir = LM.dir, ignore_self = FALSE)

/datum/component/footstep/proc/play_humanstep()
	var/turf/open/T = prepare_step()
	if(!T)
		return
	var/mob/living/carbon/human/H = parent
	// Индивидуальный набор звуков аватара сохраняет частоту шагов и правила тишины из prepare_step().
	if(islist(footstep_sounds))
		var/list/sounds = footstep_sounds[T.footstep] || footstep_sounds[FOOTSTEP_FLOOR]
		if(length(sounds))
			playsound(T, pick(sounds), 75 * volume, TRUE, e_range, frequency = get_rand_frequency_medium_range(), falloff_distance = 1)
			play_fov_effect(H, 3, "footstep", dir = H.dir, ignore_self = FALSE)
			return
	if(HAS_TRAIT(H, TRAIT_NAGA_ANATOMY))
		playsound(T, FOOTSTEP_SOUND_CRAWL, 35 * volume, TRUE, frequency = get_rand_frequency_medium_range(), falloff_distance = 1)
		play_fov_effect(H, 3, "footstep", dir = H.dir, ignore_self = FALSE)
		return
	var/list/L = GLOB.barefootstep
	var/turf_footstep = T.barefootstep
	var/special = FALSE
	if(H.physiology.footstep_type)
		switch(H.physiology.footstep_type)
			if(FOOTSTEP_MOB_CLAW)
				turf_footstep = T.clawfootstep
				L = GLOB.clawfootstep
			if(FOOTSTEP_MOB_BAREFOOT)
				turf_footstep = T.barefootstep
				L = GLOB.barefootstep
			if(FOOTSTEP_MOB_HEAVY)
				turf_footstep = T.heavyfootstep
				L = GLOB.heavyfootstep
			if(FOOTSTEP_MOB_SHOE)
				turf_footstep = T.footstep
				L = GLOB.footstep
			if(FOOTSTEP_MOB_SLIME)
				playsound(T, FOOTSTEP_SOUND_SLIME, 50 * volume, TRUE, frequency = get_rand_frequency_medium_range(), falloff_distance = 1)
				play_fov_effect(H, 3, "footstep", dir = H.dir, ignore_self = FALSE)
				return
			if(FOOTSTEP_MOB_CRAWL)
				playsound(T, FOOTSTEP_SOUND_CRAWL, 50 * volume, TRUE, frequency = get_rand_frequency_medium_range(), falloff_distance = 1)
				play_fov_effect(H, 3, "footstep", dir = H.dir, ignore_self = FALSE, time = 3 SECONDS)
				return
		special = TRUE
	else
		var/feetCover = (H.wear_suit && (H.wear_suit.body_parts_covered & FEET)) \
			|| (H.w_uniform && (H.w_uniform.body_parts_covered & FEET)) \
			|| (H.shoes && (H.shoes.body_parts_covered & FEET))

		if(feetCover)
			var/list/shoe_entry = GLOB.footstep[T.footstep]
			if(shoe_entry)
				playsound(
					T,
					pick(shoe_entry[1]),
					shoe_entry[2] * volume * rand(90, 110) / 100,
					TRUE,
					shoe_entry[3] + e_range,
					frequency = get_rand_frequency_medium_range(), falloff_distance = 1
				)
			play_fov_effect(H, 3, "footstep", dir = H.dir, ignore_self = FALSE)
			return

	if(!turf_footstep)
		return

	if(!special && H.dna.species.special_step_sounds)
		playsound(T, pick(H.dna.species.special_step_sounds), 50, TRUE, frequency = get_rand_frequency_medium_range(), falloff_distance = 1)
	else
		var/list/footstep_entry = L[turf_footstep]
		if(footstep_entry)
			playsound(
				T,
				pick(footstep_entry[1]),
				footstep_entry[2] * volume * rand(90, 110) / 100,
				TRUE,
				footstep_entry[3] + e_range,
				frequency = get_rand_frequency_medium_range(), falloff_distance = 1
			)

	play_fov_effect(H, 3, "footstep", dir = H.dir, ignore_self = FALSE)

/datum/component/footstep/proc/play_simplestep_machine(atom/movable/source)
	SIGNAL_HANDLER

	var/turf/open/source_loc = get_turf(source)
	if(!istype(source_loc))
		return
	playsound(source_loc, footstep_sounds, 50, TRUE, frequency = get_rand_frequency_medium_range(), falloff_distance = 1)
	if(istype(source, /mob/living))
		play_fov_effect(source, 3, "footstep", dir = source.dir, ignore_self = FALSE)
