/datum/disease/parasite // прям как паразиты с ново тг, только у нас они у любого карпа, а не в конкретном батончике
	form = "Parasite"
	name = "Parasitic Infection"
	max_stages = 4
	agent = "Печёночный паразит"
	spread_text = "При употреблении сырых морепродуктов"
	cure_text = "Fernet or surgical removal of the liver."
	cures = list(/datum/reagent/consumable/ethanol/fernet)
	cure_chance = 10 // мы лечим алкашкой то, что даёт урон по печени, небольшая скидка за процесс лечения
	viable_mobtypes = list(/mob/living/carbon/human)
	permeability_mod = 1
	desc = "При отсутсвии лечения субъект будет терять питательные вещества с последующей утерей функциональности печени."
	severity = DISEASE_SEVERITY_HARMFUL
	disease_flags = CAN_CARRY|CAN_RESIST|CURABLE
	spread_flags = DISEASE_SPREAD_NON_CONTAGIOUS
	required_organs = list(/obj/item/organ/liver)
	bypasses_immunity = TRUE

/datum/disease/parasite/try_infect(var/mob/living/carbon/human/target, make_copy = TRUE)
	if(!istype(target)) // sanity check
		return FALSE

	var/obj/item/organ/liver/affected_liver = target.getorganslot(ORGAN_SLOT_LIVER)
	if(!affected_liver)
		return FALSE
	if(CHECK_BITFIELD(affected_liver.organ_flags, ORGAN_SYNTHETIC))
		return FALSE
	if(target.dna?.species)
		if(CHECK_BITFIELD(target.dna.species.liked_food, RAW) || CHECK_BITFIELD(target.dna.species.liked_food, SEAFOOD))
			return FALSE

	return ..()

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
					to_chat(affected_mob, span_notice("Вы чувствуете странную лёгкость и потерю веса!"))
				affected_mob.adjust_nutrition(-3)
		if(3)
			if(prob(10))
				if(prob(20))
					to_chat(affected_mob, span_warning("Вы... ДЕЙСТВИТЕЛЬНО начинаете чувствовать потерю веса."))
				affected_mob.adjust_nutrition(-6)
		if(4)
			var/obj/item/organ/liver/affected_liver = affected_mob.getorganslot(ORGAN_SLOT_LIVER)
			if(!affected_liver)
				cure(FALSE)
				return FALSE
			affected_liver.applyOrganDamage(0.5)

			if(prob(16))
				if(affected_mob.nutrition >= 100)
					if(prob(10))
						to_chat(affected_mob, span_warning("Кажется, тело быстро теряет вес!"))
					affected_mob.adjust_nutrition(-12)
				else
					to_chat(affected_mob, span_warning("Вы чувствуете себя намного НАМНОГО легче!"))
					affected_mob.vomit(20, TRUE)
