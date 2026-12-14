/datum/disease/nebula_nausea
	name = "Nebula Nausea"
	desc = "Вы не можете сдержать красочную красоту космоса внутри."
	form = "Condition"
	agent = "Stars"
	cure_text = "Космический очиститель"
	cures = list(/datum/reagent/space_cleaner)
	viable_mobtypes = list(/mob/living/carbon/human)
	spread_flags = DISEASE_SPREAD_BLOOD | DISEASE_SPREAD_CONTACT_FLUIDS
	spread_text = "Через рвоту, кровь и другие биологические жидкости"
	severity = DISEASE_SEVERITY_MEDIUM
	required_organs = list(/obj/item/organ/stomach)
	max_stages = 5

/datum/disease/nebula_nausea/stage_act()
	..()
	if(QDELETED(src) || carrier || QDELETED(affected_mob))
		return

	switch(stage)
		if(2)
			if(prob(1) && affected_mob.stat == CONSCIOUS)
				to_chat(affected_mob, span_warning("Красочная красота космоса, кажется, сказалась на вашем равновесии."))
		if(3)
			if(prob(1) && affected_mob.stat == CONSCIOUS)
				to_chat(affected_mob, span_warning("Живот кружится цветами, невиданными человеческим глазом."))
		if(4)
			if(prob(1) && affected_mob.stat == CONSCIOUS)
				to_chat(affected_mob, span_warning("Кажется, вы плывёте сквозь водоворот небесных цветов."))
				affected_mob.vomit(stun = FALSE, vomit_type = VOMIT_NEBULA)
		if(5)
			if(prob(1) && affected_mob.stat == CONSCIOUS)
				to_chat(affected_mob, span_warning("Ваш живот превратился в бурную туманность, кружась калейдоскопическими узорами."))
			else
				affected_mob.vomit(distance = 2, vomit_type = VOMIT_NEBULA)

// Новая порция жидкости может попасть в уже существующую лужу. Оставляем одну копию инфекции.
/obj/effect/decal/cleanable/proc/add_nebula_nausea(list/viruses)
	if(!length(viruses))
		return
	var/datum/disease/nebula_nausea/incoming = locate() in viruses
	if(QDELETED(incoming))
		return
	for(var/datum/component/infective/infection in GetComponents(/datum/component/infective))
		if(locate(/datum/disease/nebula_nausea) in infection.diseases)
			return
	AddComponent(/datum/component/infective, incoming.Copy())

// Жидкости донора уже содержат копии болезней. При смешивании не переносим данные донора.
/datum/reagent/consumable/proc/handle_nebula_nausea(list/sample, atom/target, method = INGEST)
	if(!islist(sample) || !islist(sample["viruses"]))
		return
	var/datum/disease/nebula_nausea/infection = locate() in sample["viruses"]
	if(QDELETED(infection))
		return
	if(isliving(target))
		var/mob/living/patient = target
		if(method == TOUCH || method == VAPOR)
			patient.ContactContractDisease(infection)
		else
			patient.ForceContractDisease(infection)
		return
	if(istype(target, /obj/effect/decal/cleanable))
		var/obj/effect/decal/cleanable/pool = target
		pool.add_nebula_nausea(sample["viruses"])
	if(sample == data || (islist(data?["viruses"]) && (locate(/datum/disease/nebula_nausea) in data["viruses"])))
		return
	data = data ? data.Copy() : list()
	var/list/viruses = data["viruses"]
	data["viruses"] = islist(viruses) ? viruses + infection.Copy() : list(infection.Copy())

/datum/disease/stardust_allergy
	name = "Stardust Allergy"
	desc = "От звёздной пыли щекочет в носу. Приступ чихания можно унять глотком воды."
	form = "Аллергия"
	agent = "Звёздная пыль"
	max_stages = 2
	viable_mobtypes = list(/mob/living/carbon/human)
	spread_flags = DISEASE_SPREAD_SPECIAL
	spread_text = "При чихании"
	infectivity = 0
	severity = DISEASE_SEVERITY_MINOR
	disease_flags = CURABLE
	cures = list(/datum/reagent/water)
	cure_text = "Вода"
	cure_chance = 100

/datum/disease/stardust_allergy/stage_act()
	..()
	if(QDELETED(src) || carrier || QDELETED(affected_mob) || affected_mob.stat != CONSCIOUS)
		return
	if(!prob(1) || HAS_TRAIT(affected_mob, TRAIT_NOBREATH))
		return
	to_chat(affected_mob, span_notice("В носу щекочет, а перед глазами на миг вспыхивают крошечные звёзды."))
	if(stage == max_stages && affected_mob.emote("sneeze") && affected_mob.CanSpreadAirborneDisease())
		spread(2)
