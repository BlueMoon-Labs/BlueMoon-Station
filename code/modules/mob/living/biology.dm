GLOBAL_DATUM_INIT(default_living_biology, /datum/biology, new)
GLOBAL_DATUM_INIT(default_carbon_biology, /datum/biology/carbon, new)

// Контекст принадлежит одному вызову BiologicalLife и не хранится на теле.
/datum/biological_tick
	var/mob/living/body
	var/datum/dna/dna
	var/datum/species/species
	var/list/organ_layout
	var/processed = NONE

/datum/biological_tick/New(mob/living/new_body)
	..()
	body = new_body
	dna = body?.has_dna()
	species = dna?.species
	organ_layout = species?.organ_layout

/datum/biological_tick/Destroy()
	body = null
	dna = null
	species = null
	organ_layout = null
	return ..()

// allow_dead сохраняет посмертные этапы, но не разрешает смену ДНК или вида.
/datum/biological_tick/proc/valid(allow_dead = FALSE)
	if(QDELETED(src) || QDELETED(body) || body.has_dna() != dna)
		return FALSE
	if((dna && QDELETED(dna)) || (species && QDELETED(species)) || dna?.species != species || dna?.losing_species || species?.organ_layout != organ_layout)
		return FALSE
	return allow_dead || body.stat != DEAD

// Один контракт для установленного органа и статического обработчика его отсутствия.
/datum/biological_tick/proc/valid_organ_context(obj/item/organ/organ, slot)
	if(!valid() || !iscarbon(body))
		return FALSE
	var/mob/living/carbon/carbon = body
	if(organ)
		return !QDELETED(organ) && organ.installed_in(carbon)
	return species?.resolve_organ_type(slot) && !carbon.get_anatomy_item(slot)

// Общая последовательность не содержит состояния конкретного тела или тика.
/datum/biology

/datum/biology/proc/run_biological_tick(mob/living/body, delta_time, times_fired, datum/biological_tick/tick)
	SHOULD_CALL_PARENT(TRUE)
	if(!tick.valid(TRUE))
		return FALSE
	SEND_SIGNAL(body, COMSIG_LIVING_BIOLOGICAL_LIFE, delta_time, times_fired)
	if(!tick.valid(TRUE))
		return FALSE
	body.handle_diseases()
	if(!tick.valid(TRUE))
		return FALSE
	body.handle_wounds()
	if(!tick.valid())
		return FALSE

	body.handle_mutations_and_radiation()
	if(!tick.valid())
		return FALSE
	var/breathing_handled = process_organ_stage(body, COMSIG_LIVING_HANDLE_BREATHING, delta_time, times_fired, tick)
	if(!tick.valid())
		return FALSE
	if(!breathing_handled)
		body.handle_breathing(times_fired)
	if(!tick.valid())
		return FALSE

	body.handle_random_events()
	if(!tick.valid())
		return FALSE
	// Это содержимое тела, проглоченное целиком; питание обрабатывает орган.
	body.handle_stomach()
	if(!tick.valid())
		return FALSE
	body.handle_block_parry(delta_time)
	if(!tick.valid())
		return FALSE
	body.handle_traits()
	if(!tick.valid())
		return FALSE
	SEND_SIGNAL(body, COMSIG_CARBON_BRAIN_EFFECTS, delta_time, times_fired, tick)
	return tick.valid()

// Исполнитель владеет механикой; анатомия задаёт обработчик на случай отсутствия предмета.
/datum/biology/proc/process_organ_stage(mob/living/body, stage, delta_time, times_fired, datum/biological_tick/tick)
	if(tick?.body != body || !tick.valid())
		return TRUE
	var/handled = body.dispatch_life_function(stage, delta_time, times_fired, subject = tick)
	if(handled || !tick.valid())
		return TRUE
	return tick.species?.process_absent_organs(body, stage, delta_time, times_fired, tick)

/datum/biology/carbon

/datum/biology/carbon/run_biological_tick(mob/living/body, delta_time, times_fired, datum/biological_tick/tick)
	var/mob/living/carbon/carbon = body
	if(!tick.valid(TRUE))
		return FALSE
	if(carbon.stat != DEAD && tick.species && !(carbon.status_flags & GODMODE) && !carbon.has_vital_organs(require_functional = TRUE, life_tick = TRUE))
		carbon.death()
		if(!tick.valid(TRUE))
			return FALSE

	if(carbon.stat != DEAD)
		var/handled = carbon.dispatch_life_function(COMSIG_CARBON_BIOLOGY, delta_time, times_fired)
		if(!handled && tick.valid())
			if(carbon.dispatch_life_function(COMSIG_CARBON_METABOLISM, delta_time, times_fired))
				tick.processed |= ORGAN_TICK_METABOLIZED
			if(tick.valid() && carbon.dispatch_life_function(COMSIG_CARBON_DIGESTION, delta_time, times_fired))
				tick.processed |= ORGAN_TICK_DIGESTED
		if(QDELETED(carbon))
			return FALSE
		if(handled || !tick.valid(TRUE))
			// При полной замене или прерывании родительского этапа оповещаем один раз.
			SEND_SIGNAL(carbon, COMSIG_LIVING_BIOLOGICAL_LIFE, delta_time, times_fired)
			return FALSE

	// Реагенты обрабатываются до дыхания, каденс органов без клиента сохранён.
	if(carbon.client || ((times_fired + carbon.life_periodic_phase) % 2 == 0))
		process_organs(carbon, carbon.client ? delta_time : delta_time * 2, times_fired, tick)
	if(QDELETED(carbon))
		return FALSE
	if(!tick.valid(TRUE))
		SEND_SIGNAL(carbon, COMSIG_LIVING_BIOLOGICAL_LIFE, delta_time, times_fired)
		return FALSE
	. = ..()
	if(!tick.valid(TRUE))
		return FALSE
	if(carbon.stat == DEAD)
		carbon.stop_sound_channel(CHANNEL_HEARTBEAT)
		carbon.handle_death()
		if(!tick.valid(TRUE))
			return FALSE
		carbon.rot()
		return FALSE
	if(!.)
		return FALSE

	var/blood_handled = carbon.dispatch_life_function(COMSIG_CARBON_BLOOD, delta_time, times_fired)
	if(!tick.valid(TRUE))
		return FALSE
	if(!blood_handled)
		carbon.handle_blood(delta_time, times_fired)
	if(!tick.valid(TRUE))
		return FALSE
	if(carbon.stat != DEAD)
		var/bodypart_result = carbon.handle_bodyparts()
		if(!tick.valid(TRUE))
			return FALSE
		if(bodypart_result & BODYPART_LIFE_UPDATE_HEALTH)
			carbon.updatehealth()
	if(!tick.valid(TRUE))
		return FALSE
	carbon.update_stamina()
	if(!tick.valid(TRUE))
		return FALSE
	carbon.update_mobility_if_dirty(times_fired)
	if(!tick.valid(TRUE))
		return FALSE
	carbon.doSprintBufferRegen()
	if(!tick.valid(TRUE))
		return FALSE

	if(carbon.stat != DEAD)
		process_organ_stage(carbon, COMSIG_CARBON_BRAIN_TRAUMAS, delta_time, times_fired, tick)
	if(!tick.valid())
		return FALSE
	if(!(tick.processed & ORGAN_TICK_METABOLIZED))
		process_organ_stage(carbon, COMSIG_CARBON_LIVER_FAILURE, delta_time, times_fired, tick)
	if(!tick.valid())
		return FALSE
	SEND_SIGNAL(carbon, COMSIG_CARBON_POST_METABOLISM, delta_time, times_fired)
	if(!tick.valid())
		return FALSE
	if(!ishuman(carbon))
		return TRUE

	var/mob/living/carbon/human/human = carbon
	human.handle_active_genes()
	if(!tick.valid())
		return FALSE
	process_organ_stage(human, COMSIG_CARBON_HEARTBEAT, delta_time, times_fired, tick)
	if(!tick.valid())
		return FALSE
	SEND_SIGNAL(human, COMSIG_CARBON_POST_BIOLOGY, delta_time, times_fired)
	return tick.valid()

// Снимок получателей создаёт DCS; каждый орган проверяет контекст перед работой.
/datum/biology/carbon/proc/process_organs(mob/living/carbon/body, seconds_per_tick, times_fired, datum/biological_tick/tick)
	SHOULD_CALL_PARENT(TRUE)
	if(!tick.valid(TRUE))
		return
	if(body.stat != DEAD)
		SEND_SIGNAL(body, COMSIG_CARBON_ORGAN_LIFE, seconds_per_tick, times_fired, tick)
		return
	if(body.reagents?.has_reagent(/datum/reagent/toxin/formaldehyde, 1) || body.reagents?.has_reagent(/datum/reagent/preservahyde, 1))
		return
	SEND_SIGNAL(body, COMSIG_CARBON_ORGAN_DECAY, seconds_per_tick, times_fired, tick)
