// Cold
/datum/disease/advance/cold
	copy_type = /datum/disease/advance

/datum/disease/advance/cold/New(make_typecache = TRUE)
	name = "Cold"
	symptoms = list(new/datum/symptom/sneeze)
	..()

// Flu
/datum/disease/advance/flu
	copy_type = /datum/disease/advance

/datum/disease/advance/flu/New(make_typecache = TRUE)
	name = "Flu"
	symptoms = list(new/datum/symptom/cough)
	..()

// Viral Evolutionary Acceleration
/datum/disease/advance/viral_elolutionary
	copy_type = /datum/disease/advance

/datum/disease/advance/viral_elolutionary/New(make_typecache = TRUE)
	symptoms = list(new/datum/symptom/viralevolution)
	..()

//Randomly generated Disease, for virus crates and events
/datum/disease/advance/random
	name = "Experimental Disease"
	copy_type = /datum/disease/advance
	var/min_symptom_severity = -INFINITY
	/// Гарантирует хотя бы один симптом указанной тяжести, если он доступен на max_level.
	var/min_disease_severity = 0
	var/list/symptom_weights = list()
	var/list/excluded_symptoms

/datum/disease/advance/random/New(make_typecache = TRUE, max_symptoms, max_level = 8)
	if(!max_symptoms)
		max_symptoms = rand(1, VIRUS_SYMPTOM_LIMIT)
	max_symptoms = clamp(max_symptoms, 1, VIRUS_SYMPTOM_LIMIT)
	var/list/datum/symptom/possible_symptoms = list()
	var/list/datum/symptom/dangerous_symptoms = list()
	for(var/symptom in subtypesof(/datum/symptom))
		var/datum/symptom/S = symptom
		if(LAZYFIND(excluded_symptoms, S))
			continue
		if(initial(S.level) > max_level)
			continue
		if(initial(S.level) <= 0) //unobtainable symptoms
			continue
		if(initial(S.severity) < min_symptom_severity)
			continue
		var/weight = symptom_weights[S] || 1
		possible_symptoms[S] = weight
		if(initial(S.severity) >= min_disease_severity)
			dangerous_symptoms[S] = weight
	for(var/i in 1 to max_symptoms)
		if(!length(possible_symptoms))
			break
		var/datum/symptom/chosen_symptom
		if(i == 1 && min_disease_severity > 0 && length(dangerous_symptoms))
			chosen_symptom = pickweight(dangerous_symptoms)
		else
			chosen_symptom = pickweight(possible_symptoms)
		possible_symptoms -= chosen_symptom
		var/datum/symptom/S = new chosen_symptom
		symptoms += S

	name = "Sample #[rand(1,10000)]"
	..()

/// Сильный случайный штамм для эпидемий и аномальных событий.
/datum/disease/advance/random/severe
	min_symptom_severity = 1
	min_disease_severity = 4
	property_minimums = list("resistance" = 15, "stage_rate" = 8, "transmittable" = 8)
	symptom_weights = list(/datum/symptom/cough = 8)

/datum/disease/advance/random/samosbor
	parent_type = /datum/disease/advance/random/severe
	strain_data = list("samosbor" = TRUE)
	excluded_symptoms = list(/datum/symptom/monkey_transform)

// При создании болезни Refresh() сохраняет независимую копию в архиве SSdisease.
/proc/create_samosbor_strain_id()
	var/datum/disease/advance/random/samosbor/strain = new(TRUE, rand(4, VIRUS_SYMPTOM_LIMIT))
	var/strain_id = strain.GetDiseaseID()
	qdel(strain)
	return strain_id

/// При любом количестве симптомов до лимита штамм остаётся воздушно-капельным.
/datum/disease/advance/random/outbreak
	parent_type = /datum/disease/advance/random/severe
	property_minimums = list("resistance" = 15, "stage_rate" = 8, "transmittable" = VIRUS_SYMPTOM_LIMIT + 5)
