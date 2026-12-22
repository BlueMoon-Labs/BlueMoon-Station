/datum/action/changeling/resonant_shriek
	name = "Resonant Shriek"
	desc = "Лёгкие и голосовые связки меняются, позволяя издать короткий звук, оглушающий и сбивающий с толку слабовольных. Стоимость: 20 ед. химикатов."
	helptext = "Издаёт высокочастотный звук, который сбивает с толку и оглушает людей, гасит ближайшее освещение и перегружает сенсоры киборгов. Применение заметно окружающим и несёт небольшой риск опасной реакции нашей крови на нагрев."
	button_icon_state = "resonant_shriek"
	chemical_cost = 20
	dna_cost = 2
	loudness = 1
	req_human = TRUE
	gamemode_restriction_type = ANTAG_DYNAMIC

//A flashy ability, good for crowd control and sowing chaos.
/datum/action/changeling/resonant_shriek/sting_action(mob/user)
	for(var/mob/living/M in get_hearers_in_view(4, user))
		if(iscarbon(M))
			var/mob/living/carbon/C = M
			if(!C.mind || !C.mind.has_antag_datum(/datum/antagonist/changeling))
				C.adjustEarDamage(15, 30)
				C.confused += 25
				C.Jitter(50)
				C.DefaultCombatKnockdown(25)
				C.apply_damage(8, BRUTE)
			else
				SEND_SOUND(C, sound('sound/effects/screech.ogg'))

		if(issilicon(M))
			SEND_SOUND(M, sound('sound/weapons/flash.ogg'))
			M.DefaultCombatKnockdown(rand(100,200))

	for(var/obj/machinery/light/L in range(4, user))
		L.on = 1
		INVOKE_ASYNC(L, TYPE_PROC_REF(/obj/machinery/light, break_light_tube))

	playsound(get_turf(user), 'sound/effects/lingscreech.ogg', 75, TRUE, 5)
	return TRUE

/datum/action/changeling/dissonant_shriek
	name = "Dissonant Shriek"
	desc = "Изменяем голосовые связки, чтобы издать высокочастотный звук и перегрузить ближайшую электронику. Стоимость: 20 ед. химикатов."
	helptext = "Издаёт высокочастотный звук, перегружающий ближайшую электронику. Применение заметно окружающим и несёт небольшой риск опасной реакции нашей крови на нагрев."
	button_icon_state = "dissonant_shriek"
	chemical_cost = 20
	dna_cost = 2
	loudness = 1
	gamemode_restriction_type = ANTAG_DYNAMIC

//A flashy ability, good for crowd control and sowing chaos.
/datum/action/changeling/dissonant_shriek/sting_action(mob/user)
	for(var/obj/machinery/light/L in range(5, usr))
		L.on = 1
		L.break_light_tube()
	empulse_using_range(get_turf(user), 8, TRUE)
	playsound(get_turf(user), 'sound/effects/lingempscreech.ogg', 75, TRUE, 5)
	return TRUE
