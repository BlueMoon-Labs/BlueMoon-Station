#define ESTROUS_CYCLE_LENGTH 32
#define ESTROUS_CYCLE_OFFSET 11
#define ASH_AGE_DRAGON_STAGE 4
#define ASH_AGE_FIREBALL_STAGE 5
#define ASH_AGE_RESISTANCE_STAGE 2
#define ASH_AGE_LAVA_STAGE 3
#define ASH_AGE_RESISTANCE_FACTOR 0.9
#define ASH_AGE_BURN_FACTOR 0.25

/datum/component/ash_age
	/// the amount of minutes after each upgrade
	var/stage_time = 20 MINUTES
	/// the current stage of the ash
	var/current_stage = 0
	/// the time when upgraded/attached
	var/evo_time = 0
	/// the human target the element is attached to
	var/mob/living/carbon/human/human_target
	COOLDOWN_DECLARE(ash_regen)
	var/list/granted_quirks
	var/datum/weakref/dragon_ref
	var/datum/weakref/fireball_ref

/datum/component/ash_age/process()
	var/bruteheal = human_target.getBruteLoss()
	var/burnheal = human_target.getFireLoss()
	if(burnheal+bruteheal>0 && human_target.health >= human_target.crit_threshold)
		human_target.heal_overall_damage(1, 1)
	COOLDOWN_START(src, ash_regen, 10 SECONDS)

/datum/component/ash_age/Initialize()
	if(!ishuman(parent))
		return COMPONENT_INCOMPATIBLE
	// set the target for the element so we can reference in other parts
	human_target = parent
	human_target.grant_factions(src, FACTION_ASHWALKER)
	grant_ashwalker_quirks()
	// set the time that it was attached then we will compare current world time versus the evo_time plus stage_time
	evo_time = world.time
	// when the rune successfully completes the age ritual, it will send the signal... do the proc when we receive the signal
	RegisterSignal(human_target, COMSIG_RUNE_EVOLUTION, PROC_REF(check_evolution))
	RegisterSignal(human_target, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))

/datum/component/ash_age/Destroy(force, silent)
	STOP_PROCESSING(SSprocessing, src)
	if(!QDELETED(human_target))
		REMOVE_TRAIT(human_target, TRAIT_LAVA_IMMUNE, REF(src))
		for(var/datum/weakref/quirk_ref as anything in granted_quirks)
			var/datum/quirk/granted_quirk = quirk_ref.resolve()
			if(granted_quirk?.quirk_holder == human_target)
				qdel(granted_quirk)
	// Утрата возраста не должна отрезать обратный путь из облика дракона.
	var/obj/effect/proc_holder/spell/dragon = dragon_ref?.resolve()
	var/obj/effect/proc_holder/spell/fireball = fireball_ref?.resolve()
	dragon?.revoke()
	fireball?.revoke()
	dragon_ref = null
	fireball_ref = null
	granted_quirks = null
	human_target = null
	return ..()

/datum/component/ash_age/proc/grant_ashwalker_quirk(quirk_type)
	if(human_target.has_quirk(quirk_type) || !human_target.add_quirk(quirk_type, spawn_effects = TRUE))
		return
	var/datum/quirk/granted_quirk = locate(quirk_type) in human_target.roundstart_quirks
	if(granted_quirk)
		LAZYADD(granted_quirks, WEAKREF(granted_quirk))

/datum/component/ash_age/proc/grant_ashwalker_quirks()
	grant_ashwalker_quirk(/datum/quirk/estrous_detection)
	var/round_id = text2num(GLOB.round_id) || null
	var/round_season = ((round_id + (ESTROUS_CYCLE_OFFSET + 2)) % ESTROUS_CYCLE_LENGTH)

	// Без номера раунда сезон по умолчанию активен.
	if((!round_id) || round_season <= 2 && round_season >= 0)
		to_chat(human_target, span_userlove("Снова наступил брачный сезон. Вас охватывает желание найти партнёра."))
		grant_ashwalker_quirk(/datum/quirk/estrous_active)

/datum/component/ash_age/proc/update_resistances(datum/species/target, old_stage, new_stage)
	if((old_stage >= ASH_AGE_RESISTANCE_STAGE) != (new_stage >= ASH_AGE_RESISTANCE_STAGE))
		var/factor = new_stage >= ASH_AGE_RESISTANCE_STAGE ? ASH_AGE_RESISTANCE_FACTOR : 1 / ASH_AGE_RESISTANCE_FACTOR
		target.brutemod *= factor
		target.burnmod *= factor
		target.coldmod *= factor
	if((old_stage >= ASH_AGE_LAVA_STAGE) != (new_stage >= ASH_AGE_LAVA_STAGE))
		target.burnmod *= new_stage >= ASH_AGE_LAVA_STAGE ? ASH_AGE_BURN_FACTOR : 1 / ASH_AGE_BURN_FACTOR

/datum/component/ash_age/proc/check_evolution(mob/living/carbon/human/user)
	SIGNAL_HANDLER
	// if the world time hasn't yet passed the time required for evolution
	if(world.time < (evo_time + stage_time))
		to_chat(human_target, span_warning("Для эволюции необходимо больше времени — двадцать минут между каждой эволюцией..."))
		return
	// since it was time, go up a stage and now we check what to add
	current_stage++
	// since we went up a stage, we need to update the evo_time for the next comparison
	evo_time = world.time
	update_resistances(human_target.dna.species, current_stage - 1, current_stage)
	switch(current_stage)
		if(1)
			to_chat(human_target, "<span class='notice'>Ты чувствуешь, как твои раны затягиваются</span>")
			START_PROCESSING(SSprocessing, src)
		if(ASH_AGE_RESISTANCE_STAGE)
			to_chat(human_target, "<span class='notice'>Вы чувствуете себя более крепким.</span>")
		if(ASH_AGE_LAVA_STAGE)
			ADD_TRAIT(human_target, TRAIT_LAVA_IMMUNE, REF(src))
			to_chat(human_target, span_notice("Ты чувствуешь, как тело становится горячее..."))
		if(ASH_AGE_DRAGON_STAGE)
			to_chat(human_target, span_notice("Вы чувствуете, будто были избраны Некрополисом для его охраны."))
			var/obj/effect/proc_holder/spell/targeted/shapeshift/dragon/ashwalker/dragon = new
			if(human_target.AddSpell(dragon))
				dragon_ref = WEAKREF(dragon)
			else
				qdel(dragon)
		if(ASH_AGE_FIREBALL_STAGE)
			var/obj/effect/proc_holder/spell/aimed/fireball/fireball = new
			if(human_target.AddSpell(fireball))
				fireball_ref = WEAKREF(fireball)
			else
				qdel(fireball)
		if((ASH_AGE_FIREBALL_STAGE + 1) to INFINITY)
			to_chat(human_target, span_warning("Вы уже достигли вершины своего нынешнего тела!"))


/datum/component/ash_age/proc/on_examine(atom/target_atom, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(world.time < (evo_time + stage_time))
		examine_list += span_notice("[human_target] еще не достиг возраста для развития.")
		return
	examine_list += span_warning("[human_target] достиг возраста для развития!")

// Огненный шар следует только за драконом от этой же эволюции.
/obj/effect/proc_holder/spell/targeted/shapeshift/dragon/ashwalker

/obj/effect/proc_holder/spell/targeted/shapeshift/dragon/ashwalker/on_shift(mob/living/caster, mob/living/shape)
	var/datum/component/ash_age/age = caster.GetComponent(/datum/component/ash_age)
	var/obj/effect/proc_holder/spell/fireball = age?.fireball_ref?.resolve()
	if(age?.dragon_ref?.resolve() == src && fireball && (fireball in caster.mob_spell_list))
		shape.AddSpell(fireball)

/obj/effect/proc_holder/spell/targeted/shapeshift/dragon/ashwalker/on_return(mob/living/caster, mob/living/shape)
	var/datum/component/ash_age/age = caster.GetComponent(/datum/component/ash_age)
	var/obj/effect/proc_holder/spell/fireball = age?.fireball_ref?.resolve()
	if(age?.dragon_ref?.resolve() == src && fireball && (fireball in shape.mob_spell_list))
		caster.AddSpell(fireball)

#undef ESTROUS_CYCLE_LENGTH
#undef ESTROUS_CYCLE_OFFSET
#undef ASH_AGE_DRAGON_STAGE
#undef ASH_AGE_FIREBALL_STAGE
#undef ASH_AGE_RESISTANCE_STAGE
#undef ASH_AGE_LAVA_STAGE
#undef ASH_AGE_RESISTANCE_FACTOR
#undef ASH_AGE_BURN_FACTOR
