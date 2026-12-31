/datum/action/changeling/chameleon_skin
	name = "Chameleon Skin"
	desc = "Пигментация нашей кожи быстро подстраивается под окружение."
	helptext = "Позволяет стать невидимыми, если несколько секунд не двигаться. Способность можно включать и выключать."
	button_icon_state = "chameleon_skin"
	dna_cost = 2
	req_human = TRUE

/datum/action/changeling/chameleon_skin/sting_action(mob/user)
	var/mob/living/carbon/human/H = user //SHOULD always be human, because req_human = 1
	if(!istype(H)) // req_human could be done in can_sting stuff.
		return
	if(H.dna.get_mutation(CHAMELEON))
		H.dna.remove_mutation(CHAMELEON)
	else
		H.dna.add_mutation(CHAMELEON)
	return TRUE

/datum/action/changeling/chameleon_skin/Remove(mob/user)
	if(user.has_dna())
		var/mob/living/carbon/C = user
		C.dna.remove_mutation(CHAMELEON)
	..()
