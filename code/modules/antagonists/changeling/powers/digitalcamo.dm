/datum/action/changeling/digitalcamo
	name = "Digital Camouflage"
	desc = "Искажая форму и пропорции тела, мы обманываем стандартные алгоритмы обнаружения живых существ на камерах."
	helptext = "Пока способность активна, камеры не могут нас отследить, а ИИ не видит нас. Однако людям мы покажемся... странными. Применение заметно окружающим и несёт небольшой риск опасной реакции нашей крови на нагрев."
	button_icon_state = "digital_camo"
	dna_cost = 1
	loudness = 1

//Prevents AIs tracking you but makes you easily detectable to the human-eye.
/datum/action/changeling/digitalcamo/sting_action(mob/user)

	if(user.digitalcamo)
		to_chat(user, "<span class='notice'>We return to normal.</span>")
		user.digitalinvis = FALSE
		user.digitalcamo = FALSE
	else
		to_chat(user, "<span class='notice'>We distort our form to hide from the AI.</span>")
		user.digitalcamo = TRUE
		user.digitalinvis = TRUE
	return TRUE

/datum/action/changeling/digitalcamo/Remove(mob/user)
	user.digitalcamo = FALSE
	user.digitalinvis = FALSE
	..()
