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
	var/added_faction = FALSE
	var/list/granted_quirks
	var/list/granted_spells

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
	if(!(FACTION_ASHWALKER in human_target.faction))
		human_target.faction |= FACTION_ASHWALKER
		added_faction = TRUE
	grant_ashwalker_quirks()
	// set the time that it was attached then we will compare current world time versus the evo_time plus stage_time
	evo_time = world.time
	// when the rune successfully completes the age ritual, it will send the signal... do the proc when we receive the signal
	RegisterSignal(human_target, COMSIG_RUNE_EVOLUTION, PROC_REF(check_evolution))
	RegisterSignal(human_target, COMSIG_PARENT_EXAMINE, PROC_REF(on_examine))

/datum/component/ash_age/Destroy(force, silent)
	STOP_PROCESSING(SSprocessing, src)
	if(!QDELETED(human_target))
		if(added_faction)
			human_target.faction -= FACTION_ASHWALKER
		REMOVE_TRAIT(human_target, TRAIT_LAVA_IMMUNE, REF(src))
		for(var/datum/weakref/quirk_ref as anything in granted_quirks)
			var/datum/quirk/granted_quirk = quirk_ref.resolve()
			if(granted_quirk?.quirk_holder == human_target)
				qdel(granted_quirk)
	// У разума может быть другое заклинание того же типа. При удалении
	// конкретного экземпляра mind.on_spell_qdeleting убирает его из списка.
	for(var/datum/weakref/spell_ref as anything in granted_spells)
		qdel(spell_ref.resolve())
	granted_quirks = null
	granted_spells = null
	human_target = null
	return ..()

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
		if(4)
			if(human_target.mind)
				to_chat(human_target, "<span class='notice'>Вы чувствуете, будто были избраны Некрополисом для его охраны.</span>")
				var/obj/effect/proc_holder/spell/targeted/shapeshift/dragon/D = new
				human_target.mind.AddSpell(D)
				LAZYADD(granted_spells, WEAKREF(D))
		if(5)
			// кидание огненных шаров
			if(human_target.mind)
				var/obj/effect/proc_holder/spell/aimed/fireball/F = new
				human_target.mind.AddSpell(F)
				LAZYADD(granted_spells, WEAKREF(F))
		if(6 to INFINITY)
			to_chat(human_target, span_warning("Вы уже достигли вершины своего нынешнего тела!"))


/datum/component/ash_age/proc/on_examine(atom/target_atom, mob/user, list/examine_list)
	SIGNAL_HANDLER
	if(world.time < (evo_time + stage_time))
		examine_list += span_notice("[human_target] еще не достиг возраста для развития.")
		return
	examine_list += span_warning("[human_target] достиг возраста для развития!")

#undef ASH_AGE_RESISTANCE_STAGE
#undef ASH_AGE_LAVA_STAGE
#undef ASH_AGE_RESISTANCE_FACTOR
#undef ASH_AGE_BURN_FACTOR
