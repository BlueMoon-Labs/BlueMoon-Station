/datum/disease/pierrot_throat
	name = "Pierrot's Throat"
	max_stages = 4
	spread_text = "Воздушно-капельный"
	cure_text = "Банановые продукты, особенно банановый хлеб."
	cures = list(/datum/reagent/consumable/banana)
	cure_chance = 75
	agent = "H0NI<42 Virus"
	viable_mobtypes = list(/mob/living/carbon/human)
	permeability_mod = 0.75
	desc = "Если не лечить, субъект, вероятно, сведёт других с ума."
	severity = DISEASE_SEVERITY_MEDIUM

/datum/disease/pierrot_throat/stage_act()
	..()
	if(QDELETED(src) || carrier || QDELETED(affected_mob))
		return
	if(severity == DISEASE_SEVERITY_MINOR)
		if(prob(1))
			to_chat(affected_mob, span_notice("При каждом глотке в горле тихонько пищит клаксон."))
		return
	switch(stage)
		if(1)
			if(prob(10))
				to_chat(affected_mob, "<span class='danger'>Вы чувствуете себя немного глупо.</span>")
		if(2)
			if(prob(10))
				to_chat(affected_mob, "<span class='danger'>Вы начинаете видеть радуги.</span>")
		if(3)
			if(prob(10))
				to_chat(affected_mob, "<span class='danger'>Ваши мысли прерываются громким <b>ХОНК!</b></span>")
		if(4)
			if(prob(5))
				affected_mob.say( pick( list("HONK!", "Honk!", "Honk.", "Honk?", "Honk!!", "Honk?!", "Honk...") ) , forced = "pierrot's throat")

/datum/disease/pierrot_throat/after_add()
	RegisterSignal(affected_mob, COMSIG_MOB_SAY, PROC_REF(handle_speech))

/datum/disease/pierrot_throat/proc/handle_speech(datum/source, list/speech_args)
	SIGNAL_HANDLER
	if(carrier)
		return
	var/list/split_message = splittext(speech_args[SPEECH_MESSAGE], " ")
	var/minor = severity == DISEASE_SEVERITY_MINOR
	var/replacement_limit = minor ? 1 : stage + 2
	var/applied = 0
	for(var/i in 1 to length(split_message))
		var/word = split_message[i]
		if(!word || !prob(3 * stage) || findtext(word, "*") || findtext(word, ";") || findtext(word, ":"))
			continue
		split_message[i] = minor ? "ХОНК" : "HONK"
		if(++applied >= replacement_limit)
			break
	if(applied)
		speech_args[SPEECH_SPANS] |= SPAN_CLOWN
		speech_args[SPEECH_MESSAGE] = jointext(split_message, " ")

/datum/disease/pierrot_throat/Destroy()
	UnregisterSignal(affected_mob, COMSIG_MOB_SAY)
	return ..()

/datum/disease/pierrot_throat/remove_disease()
	UnregisterSignal(affected_mob, COMSIG_MOB_SAY)
	return ..()
