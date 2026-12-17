/datum/disease/parasite
	form = "Parasite"
	name = "Parasitic Infection"
	max_stages = 4
	cure_text = "Surgical removal of the liver."
	agent = "Печёночный паразит"
	spread_text = "При употреблении сырых морепродуктов"
	viable_mobtypes = list(/mob/living/carbon/human)
	permeability_mod = 1
	desc = "Если не лечить, субъект будет пассивно терять питательные вещества, а в конце концов потеряет печень."
	severity = DISEASE_SEVERITY_HARMFUL
	disease_flags = CAN_CARRY|CAN_RESIST
	spread_flags = DISEASE_SPREAD_NON_CONTAGIOUS
	required_organs = list(/obj/item/organ/liver)
	bypasses_immunity = TRUE

/datum/disease/parasite/stage_act()
	..()
	if(QDELETED(src) || carrier || QDELETED(affected_mob))
		return

	switch(stage)
		if(1)
			if(prob(2))
				affected_mob.emote("cough")
		if(2)
			if(prob(5))
				if(prob(50))
					to_chat(affected_mob, span_notice("Вы уже чувствуете потерю веса!"))
				affected_mob.adjust_nutrition(-3)
		if(3)
			if(prob(10))
				if(prob(20))
					to_chat(affected_mob, span_notice("Вы... ДЕЙСТВИТЕЛЬНО начинаете чувствовать потерю веса."))
				affected_mob.adjust_nutrition(-6)
		if(4)
			if(prob(16))
				if(affected_mob.nutrition >= 100)
					if(prob(10))
						to_chat(affected_mob, span_warning("Кажется, тело быстро теряет вес!"))
					affected_mob.adjust_nutrition(-12)
				else
					to_chat(affected_mob, span_warning("Вы чувствуете себя намного НАМНОГО легче!"))
					affected_mob.vomit(20, TRUE)
					var/obj/item/organ/liver/affected_liver = affected_mob.getorganslot(ORGAN_SLOT_LIVER)
					if(!affected_liver)
						cure(FALSE)
						return FALSE
					// При удалении печени болезнь снимается и теряет ссылку на пациента.
					var/turf/drop_turf = get_turf(affected_mob)
					affected_liver.Remove()
					affected_liver.forceMove(drop_turf)
					return FALSE
