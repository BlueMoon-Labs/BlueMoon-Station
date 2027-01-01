/datum/action/changeling/mimicvoice
	name = "Mimic Voice"
	desc = "Изменяем голосовые железы, чтобы говорить выбранным голосом. Поддержание способности замедляет выработку химикатов."
	button_icon_state = "mimic_voice"
	helptext = "Позволяет говорить голосом персонажа с указанным именем. Пока способность активна, выработка химикатов замедлена. Повторное применение возвращает наш голос."
	chemical_cost = 0 //constant chemical drain hardcoded
	dna_cost = 1
	req_human = TRUE

// Fake Voice
/datum/action/changeling/mimicvoice/sting_action(mob/user)
	var/datum/antagonist/changeling/changeling = user.mind.has_antag_datum(/datum/antagonist/changeling)
	if(changeling.mimicing)
		changeling.mimicing = ""
		changeling.chem_recharge_slowdown -= 0.5
		to_chat(user, "<span class='notice'>We return our vocal glands to their original position.</span>")
		return

	var/mimic_voice = stripped_input(user, "Enter a name to mimic.", "Mimic Voice", null, MAX_NAME_LEN)
	if(!mimic_voice)
		return

	changeling.mimicing = mimic_voice
	changeling.chem_recharge_slowdown += 0.5
	to_chat(user, "<span class='notice'>We shape our glands to take the voice of <b>[mimic_voice]</b>, this will slow down regenerating chemicals while active.</span>")
	to_chat(user, "<span class='notice'>Use this power again to return to our original voice and return chemical production to normal levels.</span>")
	return TRUE
