/datum/round_event_control/disease_outbreak
	name = "Disease Outbreak"
	typepath = /datum/round_event/disease_outbreak
	max_occurrences = 2
	min_players = 15
	weight = 30
	category = EVENT_CATEGORY_HEALTH
	min_staffing = list(DIRECTOR_DEPT_MEDICAL = 1)
	disruption = DIRECTOR_DISRUPTION_DISRUPTIVE
	description = "Заражает 2–6 человек активной болезнью со второй стадии. В 80% случаев — общий усиленный штамм с 4–6 вредными симптомами."

/datum/round_event/disease_outbreak
	announce_when	= 15

	var/virus_type

	/// Верхняя граница числа симптомов; уровень доступных симптомов всегда до восьмого.
	var/max_severity = VIRUS_SYMPTOM_LIMIT
	var/advanced_virus_chance = 80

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
	if(announce_chance <= 0)
		SSmarket?.station_event("disease_outbreak")
	var/advanced_virus = FALSE
	var/player_count = get_active_player_count(alive_check = TRUE, afk_check = TRUE, human_check = TRUE)
	max_severity = clamp(4 + FLOOR(player_count / 40, 1), 4, VIRUS_SYMPTOM_LIMIT)
	var/patient_count = clamp(CEILING(player_count / 20, 1), 2, 6)
	// Явно заданный админом тип не должен подменяться случайным advanced-вирусом.
	advanced_virus = virus_type ? ispath(virus_type, /datum/disease/advance) : prob(advanced_virus_chance)

	if(!virus_type && !advanced_virus)
		virus_type = pick(
			/datum/disease/dnaspread,
			/datum/disease/tuberculosis,
			/datum/disease/brainrot,
			/datum/disease/magnitis,
			/datum/disease/fluspanish,
			/datum/disease/weightlessness,
			/datum/disease/parasite,
			/datum/disease/anaphylaxis,
			/datum/disease/adrenal_crisis,
			/datum/disease/nebula_nausea)

	infect_candidates(shuffle(get_outbreak_candidates()), advanced_virus, patient_count)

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

/// У первых пациентов один и тот же штамм и лекарство, а не несколько независимых эпидемий.
/datum/round_event/disease_outbreak/proc/infect_candidates(list/candidates, advanced_virus, patient_count)
	var/datum/disease/template
	if(advanced_virus)
		if(virus_type)
			template = new virus_type()
		else
			template = new /datum/disease/advance/random/outbreak(TRUE, rand(4, max_severity), 8)
	var/infected_count = 0
	for(var/mob/living/carbon/human/H as anything in candidates)
		if(infected_count >= patient_count)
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
		if(!H.ForceContractDisease(D, FALSE, TRUE))
			continue
		D.update_stage(min(2, D.max_stages))
		infected_count++

		if(advanced_virus)
			message_admins("An event has triggered an advanced virus outbreak on [ADMIN_LOOKUPFLW(H)]! [D.admin_details()]")
			log_game("An event has triggered an advanced virus outbreak on [key_name(H)]! [D.admin_details()]")
		CHECK_TICK
	qdel(template)
	return infected_count
