/datum/action/innate/spin_cocoon/wrap_target(mob/living/carbon/human/user, atom/movable/subject, datum/mind/expected_mind, expected_key)
	if(!can_continue(user, subject, expected_mind, expected_key))
		return
	var/mob/living/victim = subject
	if(istype(victim) && victim.key)
		to_chat(user, span_warning("Вы готовитесь обернуть [victim] в кокон..."))
		var/response = tgui_alert(victim, "Вы хотите, чтобы вас обернули коконом?", "Обернуть коконом", list("Нет", "Да"))
		if(!can_continue(user, victim, expected_mind, expected_key))
			return
		if(response != "Да")
			to_chat(user, span_warning("[victim] сопротивляется попытке сплести кокон!"))
			return
	return ..()
