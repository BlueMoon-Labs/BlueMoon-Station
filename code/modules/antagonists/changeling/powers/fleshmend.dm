/datum/action/changeling/fleshmend
	name = "Fleshmend"
	desc = "Наша плоть быстро регенерирует, залечивая ожоги и ушибы и устраняя одышку. Стоимость: 20 ед. химикатов."
	helptext = "Не действует, пока мы горим. Не отращивает конечности и не восстанавливает потерянную кровь. Работает без сознания."
	button_icon_state = "fleshmend"
	chemical_cost = 20
	loudness = 2
	dna_cost = 2
	req_stat = UNCONSCIOUS
	gamemode_restriction_type = ANTAG_DYNAMIC

//Starts healing you every second for 10 seconds.
//Can be used whilst unconscious.
/datum/action/changeling/fleshmend/sting_action(mob/living/user)
	if(user.has_status_effect(STATUS_EFFECT_FLESHMEND))
		to_chat(user, "<span class='warning'>We are already fleshmending!</span>")
		return
	to_chat(user, "<span class='notice'>We begin to heal rapidly.</span>")
	user.apply_status_effect(STATUS_EFFECT_FLESHMEND)
	return TRUE

//Check buffs.dm for the fleshmend status effect code
