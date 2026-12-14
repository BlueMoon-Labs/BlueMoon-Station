/datum/disease/cold
	name = "The Cold"
	max_stages = 3
	cure_text = "Отдых и спейсациллин"
	cures = list(/datum/reagent/medicine/spaceacillin)
	agent = "XY-rhinovirus"
	viable_mobtypes = list(/mob/living/carbon/human, /mob/living/carbon/monkey)
	permeability_mod = 0.5
	desc = "Если не лечить, субъект заболеет гриппом."
	severity = DISEASE_SEVERITY_NONTHREAT

/datum/disease/cold/stage_act()
	..()
	if(QDELETED(src) || carrier || QDELETED(affected_mob))
		return
	switch(stage)
		if(2)
			if(affected_mob.lying && prob(40))  //changed FROM prob(10) until sleeping is fixed
				to_chat(affected_mob, "<span class='notice'>Вы чувствуете себя лучше.</span>")
				cure()
				return
			if(prob(1) && prob(5))
				to_chat(affected_mob, "<span class='notice'>Вы чувствуете себя лучше.</span>")
				cure()
				return
			if(prob(1))
				affected_mob.emote("sneeze")
			if(prob(1))
				affected_mob.emote("cough")
			if(prob(1))
				to_chat(affected_mob, "<span class='danger'>Ваше горло болит.</span>")
			if(prob(1))
				to_chat(affected_mob, "<span class='danger'>Слизь стекает по задней стенке горла.</span>")
		if(3)
			if(affected_mob.lying && prob(25))  //changed FROM prob(5) until sleeping is fixed
				to_chat(affected_mob, "<span class='notice'>Вы чувствуете себя лучше.</span>")
				cure()
				return
			if(prob(1) && prob(1))
				to_chat(affected_mob, "<span class='notice'>Вы чувствуете себя лучше.</span>")
				cure()
				return
			if(prob(1))
				affected_mob.emote("sneeze")
			if(prob(1))
				affected_mob.emote("cough")
			if(prob(1))
				to_chat(affected_mob, "<span class='danger'>Ваше горло болит.</span>")
			if(prob(1))
				to_chat(affected_mob, "<span class='danger'>Слизь стекает по задней стенке горла.</span>")
			if(prob(1) && prob(50))
				if(!affected_mob.disease_resistances.Find(/datum/disease/flu))
					var/datum/disease/Flu = new /datum/disease/flu()
					affected_mob.ForceContractDisease(Flu, FALSE, TRUE)
					cure()
