GLOBAL_DATUM_INIT(default_living_biology, /datum/biology, new)
GLOBAL_DATUM_INIT(default_carbon_biology, /datum/biology/carbon, new)

#define CLIENTLESS_ORGAN_INTERVAL_SECONDS (4 SECONDS / (1 SECONDS))

// Контекст принадлежит одному вызову BiologicalLife и не хранится на теле.
/datum/biological_tick
	var/mob/living/body
	var/datum/dna/dna
	var/datum/species/species
	var/list/organ_layout
	var/processed = NONE
	var/mob/living/carbon/carbon_body

/datum/biological_tick/New(mob/living/new_body)
	..()
	body = new_body
	carbon_body = astype(new_body, /mob/living/carbon)
	dna = body?.has_dna()
	species = dna?.species
	organ_layout = species?.organ_layout

/datum/biological_tick/Destroy()
	body = null
	dna = null
	species = null
	organ_layout = null
	carbon_body = null
	. = ..()
	// Этот снимок живёт только на стеке синхронной рассылки. Не ставим его в очередь на каждый Life.
	if(type == /datum/biological_tick && . == QDEL_HINT_QUEUE)
		return QDEL_HINT_IWILLGC

// allow_dead сохраняет посмертные этапы, но не разрешает смену ДНК или вида.
/datum/biological_tick/proc/valid(allow_dead = FALSE)
	return BIOLOGICAL_TICK_VALID(src, allow_dead)

// Один контракт для установленного органа и статического обработчика его отсутствия.
/datum/biological_tick/proc/valid_organ_context(obj/item/organ/organ, slot)
	if(!BIOLOGICAL_TICK_VALID(src, FALSE) || !carbon_body)
		return FALSE
	var/mob/living/carbon/carbon = carbon_body
	if(organ)
		return ORGAN_INSTALLED_IN(organ, carbon)
	return species?.resolve_organ_type(slot) && !carbon.get_anatomy_item(slot)

// Общая последовательность не содержит состояния конкретного тела или тика.
/datum/biology

// Сохраняем только ссылки на исходную схему. После каждого внешнего вызова сверяем актуальное состояние.
#define BIOLOGY_CHANGED(actual_dna) (QDELETED(tick) || tick.body != body || QDELETED(body) \
	|| LIFE_ANATOMY_CHANGED(actual_dna, original_dna, original_species, original_layout))
#define BIOLOGY_INTERRUPTED(actual_dna) (BIOLOGY_CHANGED(actual_dna) || body.stat == DEAD)
// Используем существующий индекс анатомии; устаревший индекс сначала обрабатывает обычный путь.
#define BIOLOGY_HAS_ORGAN_STAGE(stage) (body.comp_lookup?[stage] || (original_species \
	&& (original_species.indexed_organ_layout != original_layout || !original_species.organ_slot_index || original_species.absent_organ_functions?[stage])))

/datum/biology/proc/run_biological_tick(mob/living/body, delta_time, times_fired, datum/biological_tick/tick)
	SHOULD_CALL_PARENT(TRUE)
	if(!tick || tick.body != body || !BIOLOGICAL_TICK_VALID(tick, TRUE))
		return FALSE
	var/datum/dna/original_dna = tick.dna
	var/datum/species/original_species = tick.species
	var/list/original_layout = tick.organ_layout
	var/mob/living/carbon/carbon = astype(body, /mob/living/carbon)
	if(body.comp_lookup?[COMSIG_LIVING_BIOLOGICAL_LIFE])
		SEND_SIGNAL(body, COMSIG_LIVING_BIOLOGICAL_LIFE, delta_time, times_fired)
		if(BIOLOGY_CHANGED(carbon ? carbon.dna : body.has_dna()))
			return FALSE
	if(!carbon || length(body.diseases))
		body.handle_diseases()
		if(BIOLOGY_CHANGED(carbon ? carbon.dna : body.has_dna()))
			return FALSE
	if(!carbon || length(carbon.all_wounds))
		body.handle_wounds()
		if(BIOLOGY_INTERRUPTED(carbon ? carbon.dna : body.has_dna()))
			return FALSE
	else if(body.stat == DEAD)
		return FALSE

	body.handle_mutations_and_radiation()
	if(BIOLOGY_INTERRUPTED(carbon ? carbon.dna : body.has_dna()))
		return FALSE
	var/breathing_handled = FALSE
	if(BIOLOGY_HAS_ORGAN_STAGE(COMSIG_LIVING_HANDLE_BREATHING))
		breathing_handled = process_organ_stage(body, COMSIG_LIVING_HANDLE_BREATHING, delta_time, times_fired, tick)
	if(BIOLOGY_INTERRUPTED(carbon ? carbon.dna : body.has_dna()))
		return FALSE
	if(!breathing_handled)
		body.handle_breathing(times_fired)
		if(BIOLOGY_INTERRUPTED(carbon ? carbon.dna : body.has_dna()))
			return FALSE

	body.handle_random_events()
	if(BIOLOGY_INTERRUPTED(carbon ? carbon.dna : body.has_dna()))
		return FALSE
	// Это содержимое тела, проглоченное целиком; питание обрабатывает орган.
	if(!carbon || length(carbon.stomach_contents))
		body.handle_stomach()
		if(BIOLOGY_INTERRUPTED(carbon ? carbon.dna : body.has_dna()))
			return FALSE
	if(body.combat_flags & COMBAT_FLAG_ACTIVE_BLOCKING)
		body.handle_block_parry(delta_time)
		if(BIOLOGY_INTERRUPTED(carbon ? carbon.dna : body.has_dna()))
			return FALSE
	body.handle_traits()
	if(BIOLOGY_INTERRUPTED(carbon ? carbon.dna : body.has_dna()))
		return FALSE
	if(!body.comp_lookup?[COMSIG_CARBON_BRAIN_EFFECTS])
		return TRUE
	SEND_SIGNAL(body, COMSIG_CARBON_BRAIN_EFFECTS, delta_time, times_fired, tick)
	return !BIOLOGY_INTERRUPTED(carbon ? carbon.dna : body.has_dna())

// Исполнитель владеет механикой; анатомия задаёт обработчик на случай отсутствия предмета.
/datum/biology/proc/process_organ_stage(mob/living/body, stage, delta_time, times_fired, datum/biological_tick/tick)
	if(tick?.body != body || !BIOLOGICAL_TICK_VALID(tick, FALSE))
		return TRUE
	var/datum/provider = body.comp_lookup?[stage]
	var/list/providers = body.life_function_bindings?[stage]
	var/list/binding = !islist(provider) && istype(provider) && provider.signal_enabled ? providers?[provider.weak_reference] : null
	var/list/functions = binding?[LIFE_BINDING_FUNCTIONS]
	var/perform = binding && binding[LIFE_BINDING_HANDLER] == provider.signal_procs?[body]?[stage] ? functions?[stage] : null
	if(perform)
		// Координатор уже владеет снимком тика. Не создаём второй контекст общего запроса.
		var/ready = provider.can_perform_life_function(body, stage, tick)
		if(tick?.body != body || !BIOLOGICAL_TICK_VALID(tick, FALSE))
			return TRUE
		if(ready && !QDELETED(provider) && provider.signal_enabled && provider.signal_procs?[body]?[stage])
			call(provider, perform)(body, delta_time, times_fired, stage, tick)
			return TRUE
	else if(provider && body.dispatch_life_function(stage, delta_time, times_fired, subject = tick))
		return TRUE
	return tick.species?.process_absent_organs(body, stage, delta_time, times_fired, tick)

/datum/biology/carbon

/datum/biology/carbon/run_biological_tick(mob/living/body, delta_time, times_fired, datum/biological_tick/tick)
	var/mob/living/carbon/carbon = body
	if(!tick || tick.body != body || !BIOLOGICAL_TICK_VALID(tick, TRUE))
		return FALSE
	var/datum/dna/original_dna = tick.dna
	var/datum/species/original_species = tick.species
	var/list/original_layout = tick.organ_layout
	if(carbon.stat != DEAD && tick.species && !(carbon.status_flags & GODMODE) && !carbon.has_vital_organs(require_functional = TRUE, life_tick = TRUE))
		carbon.death()
		if(BIOLOGY_CHANGED(carbon.dna))
			return FALSE

	if(carbon.stat != DEAD)
		var/handled = LIFE_FUNCTION_HANDLED(carbon, COMSIG_CARBON_BIOLOGY, delta_time, times_fired)
		if(!handled)
			if(carbon.comp_lookup?[COMSIG_CARBON_METABOLISM] && !BIOLOGY_INTERRUPTED(carbon.dna) && carbon.dispatch_life_function(COMSIG_CARBON_METABOLISM, delta_time, times_fired))
				tick.processed |= ORGAN_TICK_METABOLIZED
			if(carbon.comp_lookup?[COMSIG_CARBON_DIGESTION] && !BIOLOGY_INTERRUPTED(carbon.dna) && carbon.dispatch_life_function(COMSIG_CARBON_DIGESTION, delta_time, times_fired))
				tick.processed |= ORGAN_TICK_DIGESTED
		if(QDELETED(carbon))
			return FALSE
		if(handled || BIOLOGY_CHANGED(carbon.dna))
			// При полной замене или прерывании родительского этапа оповещаем один раз.
			SEND_SIGNAL(carbon, COMSIG_LIVING_BIOLOGICAL_LIFE, delta_time, times_fired)
			return FALSE

	// Life уже передал долг внешнего троттла. Фаза только распределяет короткие тики;
	// накопленный интервал не может зависеть от совпадения двух независимых бакетов.
	carbon.organ_life_time_debt += delta_time
	if(carbon.client || carbon.organ_life_time_debt >= CLIENTLESS_ORGAN_INTERVAL_SECONDS || ((times_fired + carbon.life_periodic_phase) % 2 == 0))
		var/organ_seconds = carbon.organ_life_time_debt
		carbon.organ_life_time_debt = 0
		process_organs(carbon, organ_seconds, times_fired, tick)
		if(BIOLOGY_CHANGED(carbon.dna))
			if(!QDELETED(carbon))
				SEND_SIGNAL(carbon, COMSIG_LIVING_BIOLOGICAL_LIFE, delta_time, times_fired)
			return FALSE
	. = ..()
	// Успешный родитель уже проверил живое тело после последнего обработчика.
	if(!. && BIOLOGY_CHANGED(carbon.dna))
		return FALSE
	if(carbon.stat == DEAD)
		carbon.stop_sound_channel(CHANNEL_HEARTBEAT)
		carbon.handle_death()
		if(BIOLOGY_CHANGED(carbon.dna))
			return FALSE
		carbon.rot()
		return FALSE
	if(!.)
		return FALSE

	var/blood_handled = LIFE_FUNCTION_HANDLED(carbon, COMSIG_CARBON_BLOOD, delta_time, times_fired)
	if(!blood_handled)
		carbon.handle_blood(delta_time, times_fired)
	if(BIOLOGY_CHANGED(carbon.dna))
		return FALSE
	if(carbon.stat != DEAD)
		var/bodypart_result = carbon.handle_bodyparts()
		if(BIOLOGY_CHANGED(carbon.dna))
			return FALSE
		if(bodypart_result & BODYPART_LIFE_UPDATE_HEALTH)
			carbon.updatehealth()
			if(BIOLOGY_CHANGED(carbon.dna))
				return FALSE
	carbon.update_stamina()
	if(BIOLOGY_CHANGED(carbon.dna))
		return FALSE
	carbon.update_mobility_if_dirty(times_fired)
	if(BIOLOGY_CHANGED(carbon.dna))
		return FALSE
	carbon.doSprintBufferRegen()
	if(BIOLOGY_HAS_ORGAN_STAGE(COMSIG_CARBON_BRAIN_TRAUMAS))
		process_organ_stage(carbon, COMSIG_CARBON_BRAIN_TRAUMAS, delta_time, times_fired, tick)
	if(BIOLOGY_INTERRUPTED(carbon.dna))
		return FALSE
	if(!(tick.processed & ORGAN_TICK_METABOLIZED) && BIOLOGY_HAS_ORGAN_STAGE(COMSIG_CARBON_LIVER_FAILURE))
		process_organ_stage(carbon, COMSIG_CARBON_LIVER_FAILURE, delta_time, times_fired, tick)
		if(BIOLOGY_INTERRUPTED(carbon.dna))
			return FALSE
	if(carbon.comp_lookup?[COMSIG_CARBON_POST_METABOLISM])
		SEND_SIGNAL(carbon, COMSIG_CARBON_POST_METABOLISM, delta_time, times_fired)
		if(BIOLOGY_INTERRUPTED(carbon.dna))
			return FALSE
	if(!ishuman(carbon))
		return TRUE

	var/mob/living/carbon/human/human = carbon
	human.handle_active_genes()
	if(BIOLOGY_HAS_ORGAN_STAGE(COMSIG_CARBON_HEARTBEAT))
		process_organ_stage(human, COMSIG_CARBON_HEARTBEAT, delta_time, times_fired, tick)
	if(BIOLOGY_INTERRUPTED(carbon.dna))
		return FALSE
	if(!human.comp_lookup?[COMSIG_CARBON_POST_BIOLOGY])
		return TRUE
	SEND_SIGNAL(human, COMSIG_CARBON_POST_BIOLOGY, delta_time, times_fired)
	return !BIOLOGY_INTERRUPTED(carbon.dna)

#undef BIOLOGY_INTERRUPTED
#undef BIOLOGY_CHANGED
#undef BIOLOGY_HAS_ORGAN_STAGE
#undef CLIENTLESS_ORGAN_INTERVAL_SECONDS

// Снимок получателей создаёт DCS; каждый орган проверяет контекст перед работой.
/datum/biology/carbon/proc/process_organs(mob/living/carbon/body, seconds_per_tick, times_fired, datum/biological_tick/tick)
	SHOULD_CALL_PARENT(TRUE)
	if(!BIOLOGICAL_TICK_VALID(tick, TRUE))
		return
	if(body.stat != DEAD)
		SEND_SIGNAL(body, COMSIG_CARBON_ORGAN_LIFE, seconds_per_tick, times_fired, tick)
		if(body.comp_lookup?[COMSIG_CARBON_POST_ORGAN_LIFE] && BIOLOGICAL_TICK_VALID(tick, FALSE))
			SEND_SIGNAL(body, COMSIG_CARBON_POST_ORGAN_LIFE, seconds_per_tick, times_fired, tick)
		return
	if(body.reagents?.has_reagent(/datum/reagent/toxin/formaldehyde, 1) || body.reagents?.has_reagent(/datum/reagent/preservahyde, 1))
		return
	SEND_SIGNAL(body, COMSIG_CARBON_ORGAN_DECAY, seconds_per_tick, times_fired, tick)
