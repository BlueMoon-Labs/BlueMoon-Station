#define OUTBREAK_RANDOM "Случайная вспышка"
#define OUTBREAK_ADVANCED "Усиленный случайный штамм"
#define OUTBREAK_DISEASE "Выбрать болезнь"
#define OUTBREAK_SYMPTOM "Выбрать симптом"

GLOBAL_LIST_INIT(disease_outbreak_weights, list(
	/datum/disease/advance/random/outbreak = 50,
	/datum/disease/tuberculosis = 10,
	/datum/disease/fluspanish = 10,
	/datum/disease/brainrot = 10,
	/datum/disease/dnaspread = 5,
	/datum/disease/magnitis = 5,
	/datum/disease/weightlessness = 5,
	/datum/disease/parasite = 5,
))

GLOBAL_LIST_INIT(minor_outbreak_diseases, list(
	/datum/disease/anaphylaxis,
	/datum/disease/adrenal_crisis,
	/datum/disease/nebula_nausea,
	/datum/disease/stardust_allergy,
	/datum/disease/wizarditis,
	/datum/disease/pierrot_throat,
	/datum/disease/beesease,
	/datum/disease/anxiety,
	/datum/disease/cold,
	/datum/disease/fake_gbs,
))

/datum/round_event_control/disease_outbreak
	name = "Disease Outbreak"
	typepath = /datum/round_event/disease_outbreak
	max_occurrences = 2
	min_players = 15
	weight = 30
	category = EVENT_CATEGORY_HEALTH
	min_staffing = list(DIRECTOR_DEPT_MEDICAL = 1)
	disruption = DIRECTOR_DISRUPTION_DISRUPTIVE
	description = "Заражает 4–8 человек активной болезнью со второй стадии. В 50% случаев — общий усиленный штамм с 4–6 вредными симптомами."
	admin_setup = list(/datum/event_admin_setup/disease_outbreak)
	required_round_type = list(ROUNDTYPE_DYNAMIC_TEAMBASED, ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_LIGHT) // Только не в Эксту.

/datum/round_event_control/disease_outbreak/minor
	name = "Minor Disease Outbreak"
	description = "У 2–4 членов экипажа начинается одна из лёгких болезней или полноценный Wizarditis. Без объявления."
	typepath = /datum/round_event/disease_outbreak/minor
	severity = DIRECTOR_SEVERITY_MINOR
	disruption = DIRECTOR_DISRUPTION_MILD
	alert_observers = FALSE
	required_round_type = null

/datum/round_event/disease_outbreak
	announce_when	= 15

	var/virus_type

	/// Верхняя граница числа симптомов; уровень доступных симптомов всегда до восьмого.
	var/max_severity = VIRUS_SYMPTOM_LIMIT
	var/symptom_type
	var/outbreak_mode = OUTBREAK_RANDOM
	var/is_minor = FALSE

/datum/round_event/disease_outbreak/minor
	announce_when = 0
	announce_chance = 0
	fakeable = FALSE
	is_minor = TRUE

/datum/round_event/disease_outbreak/minor/setup()
	return

// Ручной запуск может переопределить шанс объявления даже для тихого события.
/datum/round_event/disease_outbreak/minor/announce(fake)
	return

/datum/round_event/disease_outbreak/minor/start()
	if(virus_type in GLOB.minor_outbreak_diseases)
		outbreak_mode = OUTBREAK_DISEASE
	else
		virus_type = pick(GLOB.minor_outbreak_diseases)
	infect_candidates(shuffle_inplace(get_outbreak_candidates()), FALSE, rand(2, 4))

/datum/round_event_control/disease_outbreak/can_fire(datum/director_signals/signals)
	. = ..()
	if(!.)
		return
	return director_has_living_role(list("Medical Doctor","Chief Medical Officer","Paramedic","AI","Chemist","Virologist","Captain","Head of Personnel", "Geneticist"))

/datum/round_event/disease_outbreak/announce(fake)
	priority_announce("Подтвержденная вспышка вирусной биологической опасности уровня 7 на борту [station_name()]. Весь персонал должен противостоять эпидемии.", "Биологическая тревога", "outbreak7", type = "outbreak7")
	if(!fake)
		SSmarket?.station_event("disease_outbreak")

/datum/round_event/disease_outbreak/setup()
	announce_when = rand(15, 30)


/datum/round_event/disease_outbreak/start()
	var/player_count = get_active_player_count(alive_check = TRUE, afk_check = TRUE, human_check = TRUE)
	max_severity = clamp(4 + FLOOR(player_count / 40, 1), 4, VIRUS_SYMPTOM_LIMIT)
	var/patient_count = clamp(CEILING(player_count / 20, 1), 4, 8)
	if(symptom_type)
		outbreak_mode = OUTBREAK_SYMPTOM
		virus_type = /datum/disease/advance
	else if(virus_type)
		outbreak_mode = virus_type == /datum/disease/advance/random/outbreak ? OUTBREAK_ADVANCED : OUTBREAK_DISEASE
	else
		virus_type = pickweight(GLOB.disease_outbreak_weights)

	var/advanced_virus = ispath(virus_type, /datum/disease/advance)
	if(!infect_candidates(shuffle_inplace(get_outbreak_candidates()), advanced_virus, patient_count))
		announce_chance = 0
		announce_when = start_when
		return
	if(announce_chance <= 0)
		SSmarket?.station_event("disease_outbreak")

/datum/round_event/disease_outbreak/proc/get_outbreak_candidates()
	var/list/candidates = list()
	for(var/mob/living/carbon/human/H in GLOB.alive_mob_list)
		var/turf/T = get_turf(H)
		if(!T)
			continue
		if(!is_station_level(T.z))
			continue
		if(!H.client)
			continue
		if(HAS_TRAIT(H,TRAIT_EXEMPT_HEALTH_EVENTS))
			continue
		if(H.stat == DEAD)
			continue
		if(HAS_TRAIT(H, TRAIT_VIRUSIMMUNE)) //Don't pick someone who's virus immune, only for it to not do anything.
			continue
		if(length(H.diseases))
			continue
		candidates += H
	return candidates

// У первых пациентов один и тот же штамм и лекарство, а не несколько независимых эпидемий.
/datum/round_event/disease_outbreak/proc/infect_candidates(list/candidates, advanced_virus, patient_count)
	var/datum/disease/template
	if(advanced_virus)
		if(symptom_type)
			var/datum/disease/advance/custom_strain = new
			custom_strain.AddSymptom(new symptom_type())
			custom_strain.Refresh()
			template = custom_strain
		else if(!virus_type || virus_type == /datum/disease/advance/random/outbreak)
			template = new /datum/disease/advance/random/outbreak(TRUE, rand(4, max_severity), 8)
		else
			template = new virus_type()
	var/list/admin_patients = list()
	var/list/log_patients = list()
	var/disease_details = template?.admin_details()
	for(var/mob/living/carbon/human/H as anything in candidates)
		if(length(admin_patients) >= patient_count)
			break
		if(QDELETED(H) || length(H.diseases))
			continue

		var/datum/disease/D
		if(!advanced_virus)
			if(virus_type == /datum/disease/dnaspread)		//Dnaspread needs strain_data set to work.
				if(!H.dna || (HAS_TRAIT(H, TRAIT_BLIND)))	//A blindness disease would be the worst.
					continue
				D = new virus_type()
				var/datum/disease/dnaspread/DS = D
				DS.strain_data["name"] = H.real_name
				DS.strain_data["UI"] = H.dna.uni_identity
				DS.strain_data["SE"] = H.dna.mutation_index
			else
				D = new virus_type()
		else
			D = template.Copy()
		D.carrier = FALSE
		if(is_minor)
			configure_minor_disease(D)
		if(!H.ForceContractDisease(D, make_copy = FALSE, del_on_fail = TRUE))
			continue
		D.update_stage(min(2, D.max_stages))
		if(QDELETED(D) || D.affected_mob != H || !(D in H.diseases))
			continue
		disease_details ||= D.admin_details()
		admin_patients += ADMIN_LOOKUPFLW(H)
		log_patients += key_name(H)
		CHECK_TICK
	disease_details ||= virus_type
	qdel(template)
	var/infected_count = length(admin_patients)
	var/report = "[is_minor ? "Лёгкая вспышка" : "Вспышка болезни"], режим «[outbreak_mode]» ([disease_details]) — заражено [infected_count] из [patient_count]"
	if(!infected_count)
		report += length(candidates) ? ". Никто из кандидатов не заразился." : ". Нет подходящих кандидатов."
		message_admins(report)
		log_game(report)
		return 0
	message_admins("[report]: [jointext(admin_patients, ", ")].")
	log_game("[report]: [jointext(log_patients, ", ")].")
	return infected_count

// При передаче болезни Copy() сохраняет ограничения стадий.
/datum/round_event/disease_outbreak/proc/configure_minor_disease(datum/disease/disease)
	if(istype(disease, /datum/disease/wizarditis))
		return
	disease.severity = DISEASE_SEVERITY_MINOR
	if(disease.spread_flags & DISEASE_SPREAD_AIRBORNE)
		// Обычный шанс в 65% за тик быстро охватил бы весь экипаж.
		disease.infectivity = 1
		disease.spread_text = "Воздушно-капельным путём и при контакте"
	switch(disease.type)
		if(/datum/disease/anaphylaxis)
			var/datum/disease/anaphylaxis/allergy = disease
			allergy.max_stages = 1
			allergy.temperature_drop_per_stage = 0
			allergy.desc = "Лёгкая аллергическая реакция. Возможны зуд и дрожь в конечностях."
		if(/datum/disease/adrenal_crisis)
			disease.max_stages = 1
			disease.desc = "Временное недомогание вызывает вялость и лёгкое головокружение."
		if(/datum/disease/nebula_nausea)
			// На пятой стадии рвота повторяется почти каждый тик.
			disease.max_stages = 4
		if(/datum/disease/pierrot_throat)
			disease.max_stages = 2
			disease.desc = "Иногда вместо одного из слов у пациента вырывается клоунский гудок."
		if(/datum/disease/beesease)
			disease.max_stages = 2
			disease.desc = "Пациент ощущает привкус мёда. Вместо урчания в животе слышно жужжание."
		if(/datum/disease/anxiety)
			disease.max_stages = 2
			disease.desc = "От лёгкого волнения в животе порхают бабочки. Иногда их видят и окружающие."
		if(/datum/disease/cold)
			disease.max_stages = 2
			disease.desc = "Лёгкая простуда с чиханием, кашлем и болью в горле. Помогает постельный режим."
		if(/datum/disease/fake_gbs)
			disease.max_stages = 3
			disease.desc = "Имитирует первые признаки GBS. Вызывает чихание, кашель и ощущение слабости."

/datum/event_admin_setup/disease_outbreak
	var/chosen_type

/datum/event_admin_setup/disease_outbreak/prompt_admins()
	var/minor = istype(event_control, /datum/round_event_control/disease_outbreak/minor)
	var/list/modes = minor ? list(OUTBREAK_RANDOM, OUTBREAK_DISEASE) : list(OUTBREAK_RANDOM, OUTBREAK_ADVANCED, OUTBREAK_DISEASE, OUTBREAK_SYMPTOM)
	var/mode = tgui_input_list(usr, "Как запустить вспышку?", event_control.name, modes)
	if(!(mode in modes) || !check_rights(R_FUN))
		return ADMIN_CANCEL_EVENT
	var/list/options = list()
	switch(mode)
		if(OUTBREAK_RANDOM)
			chosen_type = null
			return
		if(OUTBREAK_ADVANCED)
			chosen_type = /datum/disease/advance/random/outbreak
			return
		if(OUTBREAK_DISEASE)
			var/list/diseases = minor ? GLOB.minor_outbreak_diseases : (GLOB.disease_outbreak_weights | GLOB.minor_outbreak_diseases)
			for(var/datum/disease/disease_type as anything in diseases)
				if(disease_type != /datum/disease/advance/random/outbreak)
					options["[initial(disease_type.name)] ([disease_type])"] = disease_type
		if(OUTBREAK_SYMPTOM)
			for(var/datum/symptom/symptom_type as anything in SSdisease.list_symptoms)
				if(initial(symptom_type.level) > 0)
					options["[initial(symptom_type.name)] ([symptom_type])"] = symptom_type
		else
			return ADMIN_CANCEL_EVENT
	var/choice = tgui_input_list(usr, mode, event_control.name, sort_list(options))
	if(!choice || !options[choice] || !check_rights(R_FUN))
		return ADMIN_CANCEL_EVENT
	chosen_type = options[choice]

/datum/event_admin_setup/disease_outbreak/apply_to_event(datum/round_event/disease_outbreak/event)
	if(ispath(chosen_type, /datum/symptom))
		event.symptom_type = chosen_type
	else
		event.virus_type = chosen_type
	chosen_type = null

#undef OUTBREAK_RANDOM
#undef OUTBREAK_ADVANCED
#undef OUTBREAK_DISEASE
#undef OUTBREAK_SYMPTOM
