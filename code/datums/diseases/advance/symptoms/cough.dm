/*
//////////////////////////////////////

Coughing

	Noticable.
	Little Resistance.
	Doesn't increase stage speed much.
	Transmissibile.
	Low Level.

BONUS
	Will force the affected mob to drop small items!

//////////////////////////////////////
*/

/datum/symptom/cough

	name = "Cough"
	desc = "Вирус раздражает горло хозяина, вызывая периодический кашель."
	stealth = -1
	resistance = 3
	stage_speed = 1
	transmittable = 2
	level = 1
	severity = 1
	base_message_chance = 15
	symptom_delay_min = 2
	symptom_delay_max = 15
	var/infective = FALSE
	threshold_desc = list(
		"Стойкость 11" = "Хозяин будет ронять мелкие предметы при кашле.",
		"Стойкость 15" = "Иногда вызывает приступы кашля, оглушающие хозяина. Дополнительные кашли не распространяют вирус.",
		"Скорость стадий 6" = "Увеличивает частоту кашля.",
		"Заразность 7" = "Кашель теперь заражает окружающих в радиусе до 2 клеток.",
		"Скрытность 4" = "Симптом остаётся скрытым до активации.",
	)
/datum/symptom/cough/Start(datum/disease/advance/A)
	if(!..())
		return FALSE
	// Refresh() может поменять характеристики уже активной болезни: сбрасываем старые усиления.
	suppress_warning = A.properties["stealth"] >= 4
	infective = A.properties["transmittable"] >= 7
	power = 1
	symptom_delay_max = initial(symptom_delay_max)
	if(A.properties["resistance"] >= 11) //strong enough to drop items
		power = 1.5
	if(A.properties["resistance"] >= 15) //strong enough to stun (rarely)
		power = 2
	if(A.properties["stage_rate"] >= 6) //cough more often
		symptom_delay_max = 10
	return TRUE

/datum/symptom/cough/Activate(datum/disease/advance/A)
	if(!..() || HAS_TRAIT(A.affected_mob,TRAIT_NOBREATH))
		return
	var/mob/living/M = A.affected_mob
	switch(A.stage)
		if(1, 2, 3)
			if(prob(base_message_chance) && !suppress_warning)
				to_chat(M, "<span notice='warning'>[pick("Вы глотаете избыточную слизь.", "Вы слегка кашляете.")]</span>")
		else
			M.emote("cough")
			if(power >= 1.5)
				var/obj/item/I = M.get_active_held_item()
				if(I && I.w_class <= WEIGHT_CLASS_SMALL)
					M.dropItemToGround(I)
			if(power >= 2 && prob(10))
				to_chat(M, "<span notice='userdanger'>[pick("У вас приступ кашля!", "Вы не можете перестать кашлять!")]</span>")
				M.Stun(20)
				M.emote("cough")
				addtimer(CALLBACK(M, TYPE_PROC_REF(/mob, emote), "cough"), 6)
				addtimer(CALLBACK(M, TYPE_PROC_REF(/mob, emote), "cough"), 12)
				addtimer(CALLBACK(M, TYPE_PROC_REF(/mob, emote), "cough"), 18)
			if(infective && M.CanSpreadAirborneDisease())
				A.spread(2)

