#if defined(HUMAN_LIFE_BENCH) || defined(HUMAN_LIFE_BENCH_MATRIX) || defined(HUMAN_LIFE_BENCH_LOAD)
///Сколько людей в бенче Life().
#define HUMAN_LIFE_BENCH_MOBS 16
///Сколько фаеров SSmobs прогоняет бенч.
#define HUMAN_LIFE_BENCH_FIRES 48
///Сколько раз на человека вызывается каждая часть Life в поштучном замере.
#define HUMAN_LIFE_BENCH_PART_REPS 40

// HUMAN_LIFE_BENCH разбирает Life по частям. MATRIX разделяет замер времени и учёт вызовов.
/datum/unit_test/human_life_benchmark
	priority = TEST_LONGER
#ifdef HUMAN_LIFE_BENCH_LOAD
	var/rotate_load_cohorts = FALSE

// Отдельный диагностический порядок выявляет влияние первого замера без исключения нагрузки.
/datum/unit_test/human_life_benchmark/rotated_load
	rotate_load_cohorts = TRUE
#endif

/datum/unit_test/human_life_benchmark/Run()
	var/list/organic = list(/datum/species/human, /datum/species/mammal, /datum/species/lizard, /datum/species/human/felinid)
#if defined(HUMAN_LIFE_BENCH_MATRIX) || defined(HUMAN_LIFE_BENCH_LOAD)
#ifdef HUMAN_LIFE_BENCH_LOAD
	var/list/humans = list(/datum/species/human)
	var/list/cohorts = list(
		"human_50" = humans, "human_100" = humans, "human_200" = humans, "ipc_100" = list(/datum/species/ipc),
		"mixed" = organic + list(/datum/species/jelly/roundstartslime, /datum/species/ipc),
		"damaged" = humans, "species" = humans, "organ" = humans,
	)
	if(rotate_load_cohorts)
		cohorts -= "human_50"
		cohorts["human_50"] = humans
	var/list/sizes = list("human_50" = 50, "human_200" = 200)
	var/report_path = "[GLOB.log_directory]/human_life_load.json"
#else
	var/list/cohorts = list("organic" = organic, "ipc" = list(/datum/species/ipc), "slime" = list(/datum/species/jelly/roundstartslime))
	var/report_path = "[GLOB.log_directory]/human_life_matrix.json"
#endif
	var/list/report = list()
	// Сначала все замеры времени, затем те же нагрузки на свежих телах с профилировщиком.
	world.Profile(PROFILE_STOP)
	world.Profile(PROFILE_CLEAR)
	for(var/with_profile in list(FALSE, TRUE))
		for(var/cohort in cohorts)
#ifdef HUMAN_LIFE_BENCH_LOAD
			var/list/summary = measure_life(cohorts[cohort], cohort, with_profile, sizes[cohort] || 100, 8)
#else
			var/list/summary = measure_life(cohorts[cohort], cohort, with_profile)
#endif
			if(!with_profile)
				report[cohort] = summary
	fdel(report_path)
	text2file(json_encode(report), report_path)
#ifdef HUMAN_LIFE_BENCH_LOAD
	var/list/conditions = list(
		"schema" = 1, "byond_version" = world.byond_version, "byond_build" = world.byond_build,
		"map" = SSmapping.config.map_name, "fps" = world.fps, "tick_lag" = world.tick_lag,
		"delta_time" = SSMOBS_DT, "warmup" = 4, "rounds" = 8, "clients" = FALSE,
		"nearby_player" = TRUE, "timings_profiled" = FALSE,
		"cohort_order" = jointext(cohorts, ","),
	)
	text2file(json_encode(conditions), "[GLOB.log_directory]/human_life_conditions.json")
#endif
#else
	measure_life(organic)
#endif

/datum/unit_test/human_life_benchmark/proc/measure_life(list/species_types, cohort, with_profile = TRUE, body_count = HUMAN_LIFE_BENCH_MOBS, rounds = HUMAN_LIFE_BENCH_FIRES)
	var/list/outfits = list(/datum/outfit/job/assistant, /datum/outfit/job/engineer, /datum/outfit/job/doctor, /datum/outfit/job/security, /datum/outfit/job/scientist, /datum/outfit/job/cook, /datum/outfit/job/cargo_tech, /datum/outfit/job/bartender)
	var/list/turfs = block(run_loc_floor_bottom_left, run_loc_floor_top_right)
	var/list/humans = list()
	var/with_reagents = !cohort || cohort == "organic"
#ifdef HUMAN_LIFE_BENCH_CLEAN
	with_reagents = FALSE
#endif
	for(var/i in 1 to body_count)
		var/mob/living/carbon/human/subject = allocate(/mob/living/carbon/human, turfs[(i % length(turfs)) + 1])
		var/species_type = species_types[(i % length(species_types)) + 1]
		subject.set_species(species_type)
		TEST_ASSERT_EQUAL(subject.dna?.species?.type, species_type, "Не удалось создать тело для замера Life.")
		subject.equipOutfit(outfits[(i % length(outfits)) + 1], TRUE)
		// половина - с едой и питьём в крови, половина - пустая
		if((i % 2) && with_reagents)
			subject.reagents.add_reagent(/datum/reagent/consumable/nutriment, 30)
			subject.reagents.add_reagent(/datum/reagent/water, 30)
			subject.reagents.add_reagent(/datum/reagent/consumable/coffee, 20)
			// каждый четвёртый - после бара и медбея: десяток реагентов разом
			if(i % 4 == 3)
				subject.reagents.add_reagent_list(list(/datum/reagent/consumable/sugar = 10, /datum/reagent/consumable/sodiumchloride = 5, /datum/reagent/consumable/tea = 15, /datum/reagent/consumable/space_cola = 15, /datum/reagent/consumable/ethanol/beer = 10, /datum/reagent/medicine/salglu_solution = 10, /datum/reagent/medicine/bicaridine = 10, /datum/reagent/iron = 5))
		if(cohort == "damaged")
			subject.adjustBruteLoss(25)
			subject.adjustFireLoss(15)
			subject.adjustOrganLoss(ORGAN_SLOT_LIVER, 15)
		humans += subject

	var/bench_z = run_loc_floor_bottom_left.z
	var/saved_can_fire = SSmobs.can_fire
	SSmobs.can_fire = FALSE
	SSmobs.clients_by_zlevel[bench_z] |= humans[1]
	// прогрев: кэши органов, гравитации, подписи мобильности
	var/fire = 1000
	for(var/warm in 1 to 4)
		fire++
		for(var/mob/living/carbon/human/subject as anything in humans)
			subject.cached_nearby_player = TRUE
			subject.cached_nearby_player_fire = fire
			subject.Life(SSMOBS_DT, fire)
		sleep(world.tick_lag)

	// Число подписок тела считаем после прогрева вне измеряемой части.
	var/listeners = 0
	if(cohort && !with_profile)
		for(var/mob/living/carbon/human/subject as anything in humans)
			for(var/signal in subject.comp_lookup)
				var/targets = subject.comp_lookup[signal]
				listeners += islist(targets) ? length(targets) : 1
	if(with_profile)
		world.Profile(PROFILE_CLEAR)
		world.Profile(PROFILE_START)
	var/list/samples = list()
	var/list/fed_samples = list()
	var/list/heavy_samples = list()
	var/list/clean_samples = list()
	for(var/round in 1 to rounds)
		fire++
		for(var/mob/living/carbon/human/subject as anything in humans)
			subject.cached_nearby_player = TRUE
			subject.cached_nearby_player_fire = fire
			var/cost
			switch(cohort)
				if("species")
					var/target_type = round % 2 ? /datum/species/lizard : /datum/species/human
					var/start = TICK_USAGE_REAL
					subject.set_species(target_type)
					cost = TICK_DELTA_TO_MS(TICK_USAGE_REAL - start) * 1000
					if(subject.dna?.species?.type != target_type)
						TEST_FAIL("Не удалось сменить вид в нагрузочной группе.")
				if("organ")
					var/obj/item/organ/liver/liver = subject.getorganslot(ORGAN_SLOT_LIVER)
					if(QDELETED(liver))
						TEST_FAIL("Нет печени для повторной установки.")
						continue
					var/start = TICK_USAGE_REAL
					liver.Remove(TRUE)
					var/removed = !liver.owner && !subject.getorganslot(ORGAN_SLOT_LIVER)
					liver.Insert(subject, TRUE)
					cost = TICK_DELTA_TO_MS(TICK_USAGE_REAL - start) * 1000
					if(!removed || liver.owner != subject || subject.getorganslot(ORGAN_SLOT_LIVER) != liver)
						TEST_FAIL("Печень не вернулась в исходное тело.")
				else
					var/start = TICK_USAGE_REAL
					subject.Life(SSMOBS_DT, fire)
					cost = TICK_DELTA_TO_MS(TICK_USAGE_REAL - start) * 1000
			samples += cost
			if(cohort == "species")
				CHECK_TICK
			if(length(subject.reagents.reagent_list) > 5)
				heavy_samples += cost
			else if(length(subject.reagents.reagent_list))
				fed_samples += cost
			else
				clean_samples += cost
		sleep(world.tick_lag)
	var/profile_data
	if(with_profile)
		profile_data = world.Profile(PROFILE_REFRESH, format = "json")
		world.Profile(PROFILE_STOP)
		world.Profile(PROFILE_CLEAR)
	if(cohort)
		SSmobs.clients_by_zlevel[bench_z] -= humans[1]
		SSmobs.can_fire = saved_can_fire
		for(var/mob/living/carbon/human/subject as anything in humans)
			if(QDELETED(subject) || subject.stat != CONSCIOUS || subject.client || subject.life_next_fire)
				TEST_FAIL("Группа [cohort]: требуется живое тело без клиента и пропусков Life.")
		allocated -= humans
		QDEL_LIST(humans)
		if(with_profile)
			TEST_ASSERT(length(profile_data), "Нет профиля для [cohort].")
			var/profile_path = "[GLOB.log_directory]/human_life_profile_[cohort].json"
			fdel(profile_path)
			text2file(profile_data, profile_path)
			return
		var/list/summary = summarize_samples(samples)
		summary["bodies"] = body_count
		summary["subscriptions"] = listeners
		return summary

#ifndef HUMAN_LIFE_BENCH_LOAD
	// Части Life по отдельности используют API текущей ветки; общий LOAD не зависит от них.
	var/list/parts = list("noop", "signal_life", "physical", "biological", "status_effects", "environment", "species_environment", "thermal_cold", "affecting_pressure", "plasma_clothing", "fire", "gravity", "visible_name", "organs", "breathing", "breathe", "blood", "bodyparts", "stamina", "mobility_dirty", "mobility_signature", "update_mobility", "sprint_regen", "brain_damage", "liver", "corruption", "diseases", "wounds", "mutations", "random_events", "stomach", "block_parry", "traits", "active_genes", "heart", "spec_life", "updatehealth", "mood_clear", "breath_gas", "check_breath", "internal", "smell")
	var/list/part_costs = list()
	for(var/part in parts)
		var/part_start = TICK_USAGE_REAL
		for(var/rep in 1 to HUMAN_LIFE_BENCH_PART_REPS)
			fire++
			for(var/mob/living/carbon/human/subject as anything in humans)
				run_part(subject, part, fire)
		part_costs[part] = TICK_DELTA_TO_MS(TICK_USAGE_REAL - part_start) * 1000 / (HUMAN_LIFE_BENCH_PART_REPS * length(humans))
		sleep(world.tick_lag)
	// органы по типам: мкс на один on_life
	var/list/organ_costs = list()
	var/list/organ_calls = list()
	for(var/rep in 1 to HUMAN_LIFE_BENCH_PART_REPS)
		fire++
		for(var/mob/living/carbon/human/subject as anything in humans)
			for(var/obj/item/organ/organ as anything in subject.internal_organs)
				if(!organ.processes_on_life)
					continue
				var/organ_start = TICK_USAGE_REAL
				organ.on_life(SSMOBS_DT, fire)
				organ_costs["[organ.type]"] += TICK_DELTA_TO_MS(TICK_USAGE_REAL - organ_start) * 1000
				organ_calls["[organ.type]"] += 1
	for(var/organ_type in organ_costs)
		organ_costs[organ_type] = round(organ_costs[organ_type] / organ_calls[organ_type], 0.1)
	// профиль процов внутри самых дорогих частей
	for(var/part in list("check_breath", "species_environment", "organs", "biological", "physical"))
		world.Profile(PROFILE_CLEAR)
		world.Profile(PROFILE_START)
		for(var/rep in 1 to HUMAN_LIFE_BENCH_PART_REPS * 5)
			fire++
			for(var/mob/living/carbon/human/subject as anything in humans)
				run_part(subject, part, fire)
		var/part_profile = world.Profile(PROFILE_REFRESH, format = "json")
		world.Profile(PROFILE_STOP)
		world.Profile(PROFILE_CLEAR)
		fdel("data/human_life_part_[part].json")
		text2file(part_profile, "data/human_life_part_[part].json")
		sleep(world.tick_lag)
	var/noop_cost = part_costs["noop"]
	for(var/part in parts)
		part_costs[part] = round(part_costs[part] - noop_cost, 0.1)

	SSmobs.clients_by_zlevel[bench_z] -= humans[1]
	SSmobs.can_fire = saved_can_fire

	var/list/report = list(
		"all" = summarize_samples(samples),
		"fed" = summarize_samples(fed_samples),
		"heavy" = summarize_samples(heavy_samples),
		"clean" = summarize_samples(clean_samples),
		"parts_us" = part_costs,
		"organs_us" = organ_costs,
	)
	fdel("data/human_life_bench.json")
	text2file(json_encode(report), "data/human_life_bench.json")
	fdel("data/human_life_profile.json")
	text2file(profile_data, "data/human_life_profile.json")
	for(var/mob/living/carbon/human/subject as anything in humans)
		TEST_ASSERT(subject.stat == CONSCIOUS, "[subject] умер или потерял сознание за бенч - замер не про живого игрока")

/datum/unit_test/human_life_benchmark/proc/run_part(mob/living/carbon/human/subject, part, fire)
	switch(part)
		if("noop")
			return
		if("signal_life")
			SEND_SIGNAL(subject, COMSIG_LIVING_LIFE, SSMOBS_DT, fire)
		if("physical")
			subject.PhysicalLife(SSMOBS_DT, fire)
		if("biological")
			subject.BiologicalLife(SSMOBS_DT, fire)
		if("status_effects")
			subject.handle_status_effects()
		if("environment")
			subject.handle_environment(subject.loc.return_air())
		if("species_environment")
			subject.dna.species.handle_environment(subject.loc.return_air(), subject)
		if("thermal_cold")
			subject.get_thermal_protection(T20C, TRUE)
		if("affecting_pressure")
			subject.calculate_affecting_pressure(ONE_ATMOSPHERE)
		if("plasma_clothing")
			subject.handle_plasma_clothing(subject.loc.return_air())
		if("fire")
			subject.handle_fire()
		if("gravity")
			subject.handle_gravity()
		if("visible_name")
			subject.get_visible_name()
		if("organs")
			var/datum/biological_tick/tick = new(subject)
			GLOB.default_carbon_biology.process_organs(subject, SSMOBS_DT, fire, tick)
			qdel(tick)
		if("breathing")
			var/datum/biological_tick/tick = new(subject)
			if(!GLOB.default_carbon_biology.process_organ_stage(subject, COMSIG_LIVING_HANDLE_BREATHING, SSMOBS_DT, fire, tick))
				subject.handle_breathing(fire)
			qdel(tick)
		if("breathe")
			subject.breathe()
		if("blood")
			subject.handle_blood(SSMOBS_DT, fire)
		if("bodyparts")
			subject.handle_bodyparts()
		if("stamina")
			subject.update_stamina()
		if("mobility_dirty")
			subject.update_mobility_if_dirty(fire)
		if("mobility_signature")
			subject.mobility_input_signature()
		if("update_mobility")
			subject.update_mobility()
		if("sprint_regen")
			subject.doSprintBufferRegen()
		if("brain_damage")
			var/datum/biological_tick/tick = new(subject)
			GLOB.default_carbon_biology.process_organ_stage(subject, COMSIG_CARBON_BRAIN_TRAUMAS, SSMOBS_DT, fire, tick)
			qdel(tick)
		if("liver")
			var/datum/biological_tick/tick = new(subject)
			GLOB.default_carbon_biology.process_organ_stage(subject, COMSIG_CARBON_LIVER_FAILURE, SSMOBS_DT, fire, tick)
			qdel(tick)
		if("corruption")
			SEND_SIGNAL(subject, COMSIG_CARBON_POST_METABOLISM, SSMOBS_DT, fire)
		if("diseases")
			subject.handle_diseases()
		if("wounds")
			subject.handle_wounds()
		if("mutations")
			subject.handle_mutations_and_radiation()
		if("random_events")
			subject.handle_random_events()
		if("stomach")
			subject.handle_stomach()
		if("block_parry")
			subject.handle_block_parry(SSMOBS_DT)
		if("traits")
			subject.handle_traits()
		if("active_genes")
			subject.handle_active_genes()
		if("heart")
			var/datum/biological_tick/tick = new(subject)
			GLOB.default_carbon_biology.process_organ_stage(subject, COMSIG_CARBON_HEARTBEAT, SSMOBS_DT, fire, tick)
			qdel(tick)
		if("spec_life")
			subject.dna.species.run_species_life(subject)
		if("updatehealth")
			subject.updatehealth()
		if("mood_clear")
			SEND_SIGNAL(subject, COMSIG_CLEAR_MOOD_EVENT, "jittery")
		if("breath_gas", "check_breath", "smell")
			var/datum/gas_mixture/environment = subject.loc.return_air()
			var/datum/gas_mixture/breath = subject.loc.remove_air_ratio(BREATH_VOLUME / environment.return_volume())
			breath.set_volume(BREATH_VOLUME)
			if(part == "check_breath")
				subject.check_breath(breath)
			else if(part == "smell")
				subject.smell(breath)
			subject.loc.assume_air(breath)
			qdel(breath)
			subject.air_update_turf()
		if("internal")
			subject.get_breath_from_internal(BREATH_VOLUME)

#endif

/datum/unit_test/human_life_benchmark/proc/summarize_samples(list/samples)
	var/count = length(samples)
	if(!count)
		return list("calls" = 0)
	sortTim(samples, GLOBAL_PROC_REF(cmp_numeric_asc))
	var/total = 0
	for(var/sample in samples)
		total += sample
	return list(
		"calls" = count,
		"mean_us" = total / count,
		"p10_us" = samples[max(1, round(count * 0.1))],
		"p50_us" = samples[max(1, round(count * 0.5))],
		"p90_us" = samples[max(1, round(count * 0.9))],
		"max_us" = samples[count],
	)

#undef HUMAN_LIFE_BENCH_MOBS
#undef HUMAN_LIFE_BENCH_FIRES
#undef HUMAN_LIFE_BENCH_PART_REPS
#endif

/// Рецепт для проверок памяти разбора реакций. required_reagents пуст на уровне типа,
/// поэтому build_chemical_reactions_list() его не индексирует - в игре его нет.
/datum/chemical_reaction/unit_test_scan_memo
	name = "unit test scan memo"
	results = list(/datum/reagent/consumable/sodiumchloride = 1)
	mix_message = null
	mix_sound = null
	var/special_allowed = TRUE

/datum/chemical_reaction/unit_test_scan_memo/check_special_react(datum/reagents/holder)
	return special_allowed

/// Разбор реакций запоминает "ничего не реагирует" и не повторяет его, пока объёмы только
/// убывают. Всё, что может включить реакцию, обязано память сбросить.
/datum/unit_test/reaction_scan_memo
	var/datum/chemical_reaction/unit_test_scan_memo/recipe

/datum/unit_test/reaction_scan_memo/Destroy()
	unregister_recipe()
	return ..()

/datum/unit_test/reaction_scan_memo/proc/register_recipe(list/required, required_temp = 0, special = FALSE)
	recipe = new
	recipe.required_reagents = required
	recipe.required_temp = required_temp
	recipe.special_react = special
	LAZYADD(GLOB.chemical_reactions_list[required[1]], recipe)

/datum/unit_test/reaction_scan_memo/proc/unregister_recipe()
	if(!recipe)
		return
	for(var/reagent_type in recipe.required_reagents)
		LAZYREMOVE(GLOB.chemical_reactions_list[reagent_type], recipe)
	QDEL_NULL(recipe)

/datum/unit_test/reaction_scan_memo/proc/fresh_beaker()
	var/obj/item/reagent_containers/glass/beaker/beaker = allocate(/obj/item/reagent_containers/glass/beaker, run_loc_floor_bottom_left)
	beaker.reagents.chem_temp = T20C
	return beaker.reagents

/datum/unit_test/reaction_scan_memo/Run()
	// снижение объёма не будит разбор, и состав при этом считается как раньше
	var/datum/reagents/holder = fresh_beaker()
	holder.add_reagent(/datum/reagent/iron, 5, reagtemp = T20C)
	TEST_ASSERT(holder.reaction_scan_still_empty(), "После разбора без реакций память обязана совпадать с составом")
	holder.remove_reagent(/datum/reagent/iron, 1)
	TEST_ASSERT(holder.reaction_scan_still_empty(), "Убыль объёма не может включить реакцию - память должна остаться")
	TEST_ASSERT_EQUAL(holder.total_volume, 4, "Пропуск разбора обязан пересчитать total_volume")

/// Рецепт, появившийся после разбора: рандомные рецепты грузятся позже карты.
/datum/unit_test/reaction_scan_memo/new_recipe/Run()
	var/datum/reagents/holder = fresh_beaker()
	holder.add_reagent(/datum/reagent/iron, 5, reagtemp = T20C)
	register_recipe(list(/datum/reagent/iron = 1))
	holder.handle_reactions()
	TEST_ASSERT(holder.has_reagent(/datum/reagent/consumable/sodiumchloride), "Новый рецепт на уже лежащий реагент обязан сработать")

/// Объём, выросший мимо add_reagent.
/datum/unit_test/reaction_scan_memo/direct_volume/Run()
	register_recipe(list(/datum/reagent/iron = 10))
	var/datum/reagents/holder = fresh_beaker()
	holder.add_reagent(/datum/reagent/iron, 5, reagtemp = T20C)
	TEST_ASSERT(!holder.has_reagent(/datum/reagent/consumable/sodiumchloride), "Пяти единиц на рецепт из десяти мало")
	var/datum/reagent/iron = holder.has_reagent(/datum/reagent/iron)
	iron.volume += 10
	holder.handle_reactions()
	TEST_ASSERT(holder.has_reagent(/datum/reagent/consumable/sodiumchloride), "Реагент, прибавивший напрямую, обязан будить разбор")

/datum/unit_test/reaction_scan_memo/heating/Run()
	register_recipe(list(/datum/reagent/iron = 1), required_temp = 400)
	var/datum/reagents/holder = fresh_beaker()
	holder.add_reagent(/datum/reagent/iron, 5, reagtemp = T20C)
	TEST_ASSERT(!holder.has_reagent(/datum/reagent/consumable/sodiumchloride), "Рецепт на 400 К не должен идти при 293 К")
	holder.chem_temp = 450
	holder.handle_reactions()
	TEST_ASSERT(holder.has_reagent(/datum/reagent/consumable/sodiumchloride), "Нагрев обязан будить разбор")

/// Особое условие смотрит не в объёмы - такой разбор не запоминается.
/datum/unit_test/reaction_scan_memo/special/Run()
	register_recipe(list(/datum/reagent/iron = 1), special = TRUE)
	recipe.special_allowed = FALSE
	var/datum/reagents/holder = fresh_beaker()
	holder.add_reagent(/datum/reagent/iron, 5, reagtemp = T20C)
	TEST_ASSERT(!holder.has_reagent(/datum/reagent/consumable/sodiumchloride), "Особое условие запретило реакцию")
	recipe.special_allowed = TRUE
	holder.handle_reactions()
	TEST_ASSERT(holder.has_reagent(/datum/reagent/consumable/sodiumchloride), "Особое условие стало разрешать - реакция обязана пройти")

/// clear_mood_event_if_set снимает мудлет, если он есть, и молчит, если нет.
/datum/unit_test/clear_mood_event_if_set

/datum/unit_test/clear_mood_event_if_set/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/datum/component/mood/mood = patient.GetComponent(/datum/component/mood) || patient.AddComponent(/datum/component/mood)
	SEND_SIGNAL(patient, COMSIG_ADD_MOOD_EVENT, "jittery", /datum/mood_event/jittery)
	TEST_ASSERT(mood.mood_events["jittery"], "Мудлет не повесился - проверять нечего")
	patient.clear_mood_event_if_set("jittery")
	TEST_ASSERT(!mood.mood_events["jittery"], "Висящий мудлет обязан сняться")
	patient.clear_mood_event_if_set("jittery")
	TEST_ASSERT(!mood.mood_events["jittery"], "Повторное снятие ничего не ломает")

/// Тестовая травма считает свои on_life.
/datum/brain_trauma/unit_test_counter
	random_gain = FALSE
	var/life_ticks = 0

/datum/brain_trauma/unit_test_counter/on_life()
	life_ticks++

// Сигнал травм мозга не теряет живые травмы и допускает пустой список.
/datum/unit_test/brain_damage_ticks_traumas

/datum/unit_test/brain_damage_ticks_traumas/Run()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	patient.dispatch_life_function(COMSIG_CARBON_BRAIN_TRAUMAS, 2, 1)
	var/datum/brain_trauma/unit_test_counter/trauma = patient.gain_trauma(/datum/brain_trauma/unit_test_counter, TRAUMA_RESILIENCE_ABSOLUTE)
	TEST_ASSERT_NOTNULL(trauma, "Травма не повесилась")
	patient.dispatch_life_function(COMSIG_CARBON_BRAIN_TRAUMAS, 2, 1)
	TEST_ASSERT_EQUAL(trauma.life_ticks, 1, "Живая травма обязана получить on_life")
