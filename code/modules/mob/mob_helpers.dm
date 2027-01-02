
// see _DEFINES/is_helpers.dm for mob type checks

/mob/proc/lowest_buckled_mob()
	. = src
	if(buckled && ismob(buckled))
		var/mob/Buckled = buckled
		. = Buckled.lowest_buckled_mob()

/proc/check_zone(zone)
	if(!zone)
		return BODY_ZONE_CHEST
	switch(zone)
		if(BODY_ZONE_PRECISE_EYES)
			zone = BODY_ZONE_HEAD
		if(BODY_ZONE_PRECISE_MOUTH)
			zone = BODY_ZONE_HEAD
		if(BODY_ZONE_PRECISE_L_HAND)
			zone = BODY_ZONE_L_ARM
		if(BODY_ZONE_PRECISE_R_HAND)
			zone = BODY_ZONE_R_ARM
		if(BODY_ZONE_PRECISE_L_FOOT)
			zone = BODY_ZONE_L_LEG
		if(BODY_ZONE_PRECISE_R_FOOT)
			zone = BODY_ZONE_R_LEG
		if(BODY_ZONE_PRECISE_GROIN)
			zone = BODY_ZONE_CHEST
	return zone


/proc/ran_zone(zone, probability = 95, list/weighted_list)
	zone = check_zone(zone)
	if(prob(probability))
		return zone
	if(weighted_list)
		return pickweight(weighted_list)
	// Even on a miss, still favor the targeted zone over a random limb.
	if(prob(45))
		return zone
	return pickweight(list(BODY_ZONE_HEAD = 1, BODY_ZONE_CHEST = 1, BODY_ZONE_L_ARM = 4, BODY_ZONE_R_ARM = 4, BODY_ZONE_L_LEG = 4, BODY_ZONE_R_LEG = 4))

/proc/above_neck(zone)
	var/list/zones = list(BODY_ZONE_HEAD, BODY_ZONE_PRECISE_MOUTH, BODY_ZONE_PRECISE_EYES)
	if(zones.Find(zone))
		return TRUE
	else
		return FALSE

/**
  * Convert random parts of a passed in message to stars
  *
  * * phrase - the string to convert
  * * probability - probability any character gets changed
  *
  * This proc is dangerously laggy, avoid it or die
  */
/proc/stars(phrase, probability = 25)
	if(probability <= 0)
		return phrase
	phrase = html_decode(phrase)
	var/leng = length(phrase)
	. = ""
	var/char = ""
	for(var/i = 1, i <= leng, i += length(char))
		char = phrase[i]
		if(char == " " || !prob(probability))
			. += char
		else
			. += "*"
	return sanitize(.)

/**
  * Makes you speak like you're drunk
  */
/proc/slur(phrase, strength = 50)
	strength = min(50, strength)
	phrase = html_decode(phrase)
	var/leng = length(phrase)
	. = ""
	var/newletter = ""
	var/rawchar = ""
	for(var/i = 1, i <= leng, i += length(rawchar))
		rawchar = newletter = phrase[i]
		if(rand(1,100)<=strength * 0.5)
			var/lowerletter = lowertext(newletter)
			if(lowerletter == "o")
				newletter = "u"
			else if(lowerletter == "s")
				newletter = "ch"
			else if(lowerletter == "a")
				newletter = "ah"
			else if(lowerletter == "u")
				newletter = "oo"
			else if(lowerletter == "c")
				newletter = "k"
		if(rand(1,100) <= strength * 0.25)
			if(newletter == " ")
				newletter = "...huuuhhh..."
			else if(newletter == ".")
				newletter = " *BURP*."
		switch(rand(1,100) <= strength * 0.5)
			if(1)
				newletter += "'"
			if(10)
				newletter += "[newletter]"
			if(20)
				newletter += "[newletter][newletter]"
		. += "[newletter]"
	return sanitize(.)

/// Makes you talk like you got cult stunned, which is slurring but with some dark messages
/proc/cultslur(phrase) // Inflicted on victims of a stun talisman
	phrase = html_decode(phrase)
	var/leng = length(phrase)
	. = ""
	var/newletter = ""
	var/rawchar = ""
	for(var/i = 1, i <= leng, i += length(rawchar))
		rawchar = newletter = phrase[i]
		if(rand(1, 2) == 2)
			var/lowerletter = lowertext(newletter)
			if(lowerletter == "o")
				newletter = "u"
			else if(lowerletter == "t")
				newletter = "ch"
			else if(lowerletter == "a")
				newletter = "ah"
			else if(lowerletter == "u")
				newletter = "oo"
			else if(lowerletter == "c")
				newletter = " NAR "
			else if(lowerletter == "s")
				newletter = " SIE "
		if(rand(1, 4) == 4)
			if(newletter == " ")
				newletter = " no hope... "
			else if(newletter == "H")
				newletter = " IT COMES... "

		switch(rand(1, 15))
			if(1)
				newletter = "'"
			if(2)
				newletter += "agn"
			if(3)
				newletter = "fth"
			if(4)
				newletter = "nglu"
			if(5)
				newletter = "glor"
			else
		. += newletter
	return sanitize(.)

//Ratvarian Slurring!

#define CLOCK_CULT_SLUR(phrase) sanitize(text2ratvar(phrase))

///Adds stuttering to the message passed in
/proc/stutter(phrase)
	phrase = html_decode(phrase)
	var/leng = length(phrase)
	. = ""
	var/newletter = ""
	var/rawchar
	for(var/i = 1, i <= leng, i += length(rawchar))
		rawchar = newletter = phrase[i]
		if(prob(80) && !(lowertext(newletter) in list("a", "e", "i", "o", "u", " ")))
			if(prob(10))
				newletter = "[newletter]-[newletter]-[newletter]-[newletter]"
			else if(prob(20))
				newletter = "[newletter]-[newletter]-[newletter]"
			else if (prob(5))
				newletter = ""
			else
				newletter = "[newletter]-[newletter]"
		. += newletter
	return sanitize(.)

/proc/derpspeech(message, stuttering)
	message = replacetext(message, " am ", " ")
	message = replacetext(message, " is ", " ")
	message = replacetext(message, " are ", " ")
	message = replacetext(message, "you", "u")
	message = replacetext(message, "help", "halp")
	message = replacetext(message, "grief", "grife")
	message = replacetext(message, "space", "spess")
	message = replacetext(message, "carp", "crap")
	message = replacetext(message, "reason", "raisin")
	if(prob(50))
		message = uppertext(message)
		message += "[stutter(pick("!", "!!", "!!!"))]"
	if(!stuttering && prob(15))
		message = stutter(message)
	return message

// BLUEMOON ADD START - заикание для роботов
///Slur proc for robotic humans
/proc/machine_slur(message, replace_characters = FALSE, strength = 20)
	strength = min(strength, 50)
	var/chance_for_big_bullshit = strength / 8
	message = html_decode(message)
	var/leng = length(message)
	var/rawchar = ""
	var/char = ""
	var/final_text = ""
	for(var/i = 1, i <= leng, i += length(rawchar))
		rawchar = char = message[i]
		if(prob(strength))
			if(replace_characters)
				char = ""
			char += "[pick("'", "??", "$", "#", "@", "#$@", "&", "!!")]"
			if(prob(chance_for_big_bullshit))
				char += "[pick("...bzzz...",  "SSSSSS", "... ERROR: MICROPHONE FAILURE...", "..beep...", "..!VOICEB@X ERR^R...")]"
		final_text += char
	return sanitize(final_text)
// BLUEMOON ADD END

/proc/Gibberish(text, replace_characters = FALSE, chance = 50)
	text = html_decode(text)
	. = ""
	var/rawchar = ""
	var/letter = ""
	var/lentext = length(text)
	for(var/i = 1, i <= lentext, i += length(rawchar))
		rawchar = letter = text[i]
		if(prob(chance))
			if(replace_characters)
				letter = ""
			for(var/j in 1 to rand(0, 2))
				letter += pick("#", "@", "*", "&", "%", "$", "/", "<", ">", ";", "*", "*", "*", "*", "*", "*", "*")
		. += letter
	return sanitize(.)

/*
The difference with stutter is that this proc can stutter more than 1 letter
The issue here is that anything that does not have a space is treated as one word (in many instances). For instance, "LOOKING," is a word, including the comma.
It's fairly easy to fix if dealing with single letters but not so much with compounds of letters./N
*/
/proc/ninjaspeak(phrase) //NINJACODE
	. = ""
	var/lentext = length_char(phrase)
	var/rawchars = ""
	var/letter = ""
	for(var/i = 1, i <= lentext, i += length_char(rawchars))
		var/end = i + rand(1,4)
		letter = rawchars = copytext_char(phrase, i, end > lentext ? 0 : end)
		if (prob(50))
			if (prob(30))
				letter = "[letter]-[letter]-[letter]"
			else
				letter = "[letter]-[letter]"
		. += letter
	return copytext_char(sanitize(.),1,MAX_MESSAGE_LEN)

/proc/muffledspeech(message, strength = 100)
	// Сила искажения текста в процентах (0-100)
	strength = max(0, min(100, strength))
	if(strength <= 0)
		return message

	message = html_decode(message)

	var/final_text = ""
	var/current_word = ""

	// copytext_char для корректной работы с Unicode
	for(var/i = 1, i <= length_char(message), i++)
		var/ch = copytext_char(message, i, i+1)

		// Является ли символ разделителем? (пробел, тире, знаки препинания)
		if(ch in list(" ", "-", "\t", "!", "?", ".", ","))
			// Прежде чем добавить разделитель, процессим слово
			if(length(current_word) > 0)
				current_word = muffledword(current_word, strength)
				final_text += current_word
				current_word = ""

			// Оставляем разделитель без изменений и сохраняем структуру речи
			final_text += ch
		else
			// Добавляем букву для обработки слова
			current_word += ch

	// Не забываем обработать последнее слово в конце
	if(length(current_word) > 0)
		current_word = muffledword(current_word, strength)
		final_text += current_word

	return sanitize(final_text)

/proc/muffledword(word, strength)
	// Обработка слова и возврат искажённой версии: чем выше strength, тем больше скремблирования
	var/leng = length_char(word)

	// Короткие слова (1-3 символа) = более агрессивная обработка
	if(leng <= 3)
		return muffle_small_word(word, strength)

	var/result = ""
	for(var/i = 1, i <= leng, i++)
		var/ch = copytext_char(word, i, i+1)

		if(prob(strength))
			if(lowertext(ch) in GLOB.vowels_for_muffledspeech)
				result += "пф"
			else
				result += "м"
		else
			result += ch

	return result

/proc/muffle_small_word(word, strength)
	// Для коротких слов (1-3 символа): случайно заменяем слово или добавляем префикс/суффикс к нему в зависимости от рандома

	var/scrambled = ""
	for(var/i = 1, i <= length_char(word), i++)
		var/ch = copytext_char(word, i, i+1)

		if(prob(strength))
			if(lowertext(ch) in GLOB.vowels_for_muffledspeech)
				scrambled += "пф"
			else
				scrambled += "м"
		else
			scrambled += ch

	// 40% шанс полностью заменить, 60% сохранить с добавлением префикса/суффикса
	if(prob(40))
		return pick(scrambled, "м", "пф")
	else
		var/addition = pick("м", "пф", "мпф", "пфм")
		return pick("[addition][word]", "[word][addition]")

/proc/shake_camera(mob/M, duration, strength=1)
	set waitfor = FALSE
	if(!M || !M.client || duration <= 0)
		return
	var/client/C = M.client
	if (C.prefs.screenshake==0)
		return
	var/oldx = C.pixel_x
	var/oldy = C.pixel_y
	var/clientscreenshake = (C.prefs.screenshake * 0.01)
	var/max = (strength*clientscreenshake) * world.icon_size
	var/min = -((strength*clientscreenshake) * world.icon_size)
	var/roundedduration = -round(-duration) // round() with only one arg will always round down. so uh. this is Something all right

	for(var/i in 0 to roundedduration-1)
		if (i == 0)
			animate(C, pixel_x=rand(min,max), pixel_y=rand(min,max), time=1, flags=ANIMATION_END_NOW, tag="camera_shake")
		else
			animate(pixel_x=rand(min,max), pixel_y=rand(min,max), time=1)
	animate(pixel_x=oldx, pixel_y=oldy, time=1)

/proc/directional_recoil(mob/M, strength=1, angle = 0)
	if(!M || !M.client)
		return
	if(HAS_TRAIT(M, TRAIT_NO_RECOIL)) // имплант рук-горилл гасит отдачу
		return
	var/client/C = M.client
	var/client_screenshake = (C.prefs.recoil_screenshake * 0.01)
	strength *= client_screenshake
	var/recoil_x = -sin(angle)*4*strength + rand(-strength, strength)
	var/recoil_y = -cos(angle)*4*strength + rand(-strength, strength)
	animate(C, pixel_x=recoil_x, pixel_y=recoil_y, time=1, easing=SINE_EASING|EASE_OUT, flags=ANIMATION_PARALLEL|ANIMATION_RELATIVE)
	animate(pixel_x=0, pixel_y=0, time=3, easing=SINE_EASING|EASE_IN) // according to bhjin this works on more recent byond versions
	// if you havent updated uuh sucks to be you then

/proc/findname(msg)
	if(!istext(msg))
		msg = "[msg]"
	for(var/i in GLOB.mob_list)
		var/mob/M = i
		if(!M)
			continue
		if(M.real_name == msg)
			return M
	return FALSE

/mob/proc/first_name()
	var/static/regex/firstname = new("^\[^\\s-\]+") //First word before whitespace or "-"
	firstname.Find(real_name)
	return firstname.match


//change a mob's act-intent. Input the intent as a string such as "help" or use "right"/"left
/mob/verb/a_intent_change(input = null as text|null)
	set name = "a-intent"
	set hidden = 1

	if(!possible_a_intents || !possible_a_intents.len)
		return

	if(isnull(input))
		input = tgui_input_list(src, "Выберите намерение.", "Выбор намерения", possible_a_intents, a_intent)
		if(QDELETED(src) || !(input in possible_a_intents))
			return

	apply_a_intent(input)

// Игровые события передают готовое намерение и не открывают меню в обработчике сигнала.
/mob/proc/apply_a_intent(input)
	SHOULD_NOT_SLEEP(TRUE)
	if(!length(possible_a_intents) || isnull(input))
		return
	if(input in possible_a_intents)
		a_intent = input
	else
		var/current_intent = possible_a_intents.Find(a_intent)

		if(!current_intent)
			// Failsafe. Just in case some badmin was playing with VV.
			current_intent = 1

		if(input == INTENT_HOTKEY_RIGHT)
			current_intent += 1
		if(input == INTENT_HOTKEY_LEFT)
			current_intent -= 1

		// Handle looping
		if(current_intent < 1)
			current_intent = possible_a_intents.len
		if(current_intent > possible_a_intents.len)
			current_intent = 1

		a_intent = possible_a_intents[current_intent]

	if(hud_used && hud_used.action_intent)
		hud_used.action_intent.update_icon()


/proc/is_blind(A)
	if(ismob(A))
		var/mob/B = A
		return B.eye_blind
	return FALSE

/mob/proc/hallucinating()
	return FALSE

/proc/is_special_character(mob/M) // returns 1 for special characters and 2 for heroes of gamemode //moved out of admins.dm because things other than admin procs were calling this.
	if(!SSticker.HasRoundStarted())
		return FALSE
	if(!istype(M))
		return FALSE
	if(issilicon(M))
		if(iscyborg(M)) //For cyborgs, returns 1 if the cyborg has a law 0 and special_role. Returns 0 if the borg is merely slaved to an AI traitor.
			return FALSE
		else if(isAI(M))
			var/mob/living/silicon/ai/A = M
			if(A.laws && A.laws.zeroth && A.mind && A.mind.special_role)
				return TRUE
		return FALSE
	if(M.mind && M.mind.special_role)//If they have a mind and special role, they are some type of traitor or antagonist.
		switch(SSticker.mode.config_tag)
			if("revolution")
				if(is_revolutionary(M))
					return 2
			if("cult")
				if(M.mind in SSticker.mode.cult)
					return 2
			if("nuclear")
				if(M.mind.has_antag_datum(/datum/antagonist/nukeop,TRUE))
					return 2
			if("slaver")
				if(M.mind.has_antag_datum(/datum/antagonist/slaver,TRUE))
					return 2
			if("changeling")
				if(M.mind.has_antag_datum(/datum/antagonist/changeling,TRUE))
					return 2
			if("wizard")
				if(iswizard(M))
					return 2
			if("apprentice")
				if(M.mind in SSticker.mode.apprentices)
					return 2
			if("alive_bones")
				if(M.mind.has_antag_datum(/datum/antagonist/alive_bones, TRUE))
					return 2
			if("monkey")
				if(isliving(M))
					var/mob/living/L = M
					if(L.diseases && (locate(/datum/disease/transformation/jungle_fever) in L.diseases))
						return 2
		return TRUE
	if(M.mind && LAZYLEN(M.mind.antag_datums)) //they have an antag datum!
		return TRUE
	return FALSE

/mob/proc/reagent_check(datum/reagent/R) // utilized in the species code
	return TRUE

#if defined(UNIT_TESTS) || defined(SPACEMAN_DMM)
/// Пока тест держит здесь список, каждый notify_ghosts дописывает в него сообщение.
GLOBAL_LIST(unit_test_ghost_notifications)
#endif
/proc/notify_ghosts(message, ghost_sound, enter_link, atom/source, mutable_appearance/alert_overlay, action = NOTIFY_JUMP, flashwindow = TRUE, ignore_mapload = TRUE, ignore_key, ignore_dnr_observers = FALSE, header) //Easy notification of ghosts.
#if defined(UNIT_TESTS) || defined(SPACEMAN_DMM)
	if(GLOB.unit_test_ghost_notifications)
		GLOB.unit_test_ghost_notifications += message
#endif
	if(ignore_mapload && SSatoms.initialized != INITIALIZATION_INNEW_REGULAR)	//don't notify for objects created during a map load
		return
	var/atom/training_source = (length(GLOB.antag_training_z) && isatom(source) && is_antag_training_atom(source)) ? source : null
	for(var/mob/dead/observer/O in GLOB.player_list)
		if(O.client)
			if ((ignore_key && (O.ckey in GLOB.poll_ignore[ignore_key])) || (ignore_dnr_observers && !O.can_reenter_round(TRUE)))
				continue
			if(training_source && !antag_training_observer_hears(O, training_source))
				continue
			to_chat(O, "<span class='ghostalert'>[message][(enter_link) ? " [enter_link]" : ""]</span>")
			if(ghost_sound)
				SEND_SOUND(O, sound(ghost_sound))
			if(flashwindow)
				window_flash(O.client)
			if(source)
				var/atom/movable/screen/alert/notify_action/A = O.throw_alert("[REF(source)]_notify_action", /atom/movable/screen/alert/notify_action)
				if(A)
					if(O.client.prefs && O.client.prefs.UI_style)
						A.icon = ui_style2icon(O.client.prefs.UI_style)
					if (header)
						A.name = header
					A.desc = message
					A.action = action
					A.target = source
					if(!alert_overlay)
						alert_overlay = new(source)
					alert_overlay.layer = FLOAT_LAYER
					alert_overlay.plane = FLOAT_PLANE
					A.add_overlay(alert_overlay)

/proc/item_heal_robotic(mob/living/carbon/human/H, mob/user, brute_heal, burn_heal)
	var/obj/item/bodypart/affecting = H.get_bodypart(check_zone(user.zone_selected))
	if(affecting && affecting.is_robotic_limb())
		var/dam //changes repair text based on how much brute/burn was supplied
		if(brute_heal > burn_heal)
			dam = 1
		else
			dam = 0
		if((brute_heal > 0 && affecting.brute_dam > 0) || (burn_heal > 0 && affecting.burn_dam > 0))
			if(affecting.heal_damage(brute_heal, burn_heal, 0, TRUE, FALSE))
				H.update_damage_overlays()
			user.visible_message(span_notice("[user] частично восстанавливает [dam ? "обшивку" : "проводку"]: [affecting.ru_name] персонажа [H]."), \
			span_notice("Вы частично восстанавливаете [dam ? "обшивку" : "проводку"]: [affecting.ru_name] персонажа [H]."))
			return TRUE //successful heal
		else
			to_chat(user, span_warning("Ремонт не требуется: [affecting.ru_name] персонажа [H]."))


/proc/IsAdminGhost(var/mob/user)
	if(!user)		//Are they a mob? Auto interface updates call this with a null src
		return
	if(!user.client) // Do they have a client?
		return
	if(!isobserver(user)) // Are they a ghost?
		return
	if(!check_rights_for(user.client, R_ADMIN)) // Are they allowed?
		return
	if(!user.client.AI_Interact) // Do they have it enabled?
		return
	return TRUE

/atom/proc/hasSiliconAccessInArea(mob/user, flags = PRIVILEGES_SILICON)
	return user.silicon_privileges & (flags) || (user.siliconaccesstoggle && (get_area(src) in user.siliconaccessareas))

/mob/proc/toggleSiliconAccessArea(area/area)
	if (area in siliconaccessareas)
		siliconaccessareas -= area
		to_chat(src,"<span class='warning'>You lost control of [area]!</span>")
		return FALSE
	else
		if (LAZYLEN(siliconaccessareas) < HIJACK_APC_MAX_AMOUNT)
			siliconaccessareas += area
			to_chat(src,"<span class='notice'>You successfully took control of [area].</span>")
		else
			to_chat(src,"<span class='warning'>You are connected to too many APCs! Too many more will fry your brain.</span>")
			return FALSE
		return TRUE

/mob/proc/getImplant(type)
	return

/mob/living/getImplant(type)
	return locate(type) in implants

/proc/offer_control(mob/M,ignore_category=null)
	to_chat(M, "Control of your mob has been offered to dead players.")
	if(usr)
		log_admin("[key_name(usr)] has offered control of ([key_name(M)]) to ghosts.")
		message_admins("[key_name_admin(usr)] has offered control of ([ADMIN_LOOKUPFLW(M)]) to ghosts")
	var/poll_message = "Do you want to play as [M.real_name]?"
	if(M.mind && M.mind.assigned_role)
		poll_message = "[poll_message] Job:[M.mind.assigned_role]."
	if(M.mind && M.mind.special_role)
		poll_message = "[poll_message] Status:[M.mind.special_role]."
	else if(M.mind)
		var/datum/antagonist/A = M.mind.has_antag_datum(/datum/antagonist/)
		if(A)
			poll_message = "[poll_message] Status:[A.name]."
	var/list/mob/candidates = pollCandidatesForMob(poll_message, ROLE_PAI, null, FALSE, 100, M, ignore_category, priority_check = FALSE)

	if(LAZYLEN(candidates))
		var/mob/C = pick(candidates)
		to_chat(M, "Your mob has been taken over by a ghost!")
		message_admins("[key_name_admin(C)] has taken control of ([key_name_admin(M)])")
		M.ghostize(FALSE, TRUE)
		C.transfer_ckey(M, FALSE)
		return TRUE
	else
		to_chat(M, "There were no ghosts willing to take control.")
		message_admins("No ghosts were willing to take control of [ADMIN_LOOKUPFLW(M)])")
		return FALSE

/mob/proc/is_flying(mob/M = src)
	if(M.movement_type & FLYING)
		return TRUE
	else
		return FALSE

/mob/proc/click_random_mob()
	var/list/nearby_mobs = list()
	for(var/mob/living/L in range(1, src))
		if(L!=src)
			nearby_mobs |= L
	if(nearby_mobs.len)
		var/mob/living/T = pick(nearby_mobs)
		ClickOn(T)

// Logs a message in a mob's individual log, and in the global logs as well if log_globally is true
// target — optional atom (mob/obj) that is the target of this action, stored for LogViewer filtering
/mob/log_message(message, message_type, color=null, log_globally = TRUE, atom/target = null)
	if(QDELETED(src))
		return
	if(!LAZYLEN(message))
		stack_trace("Empty message")
		return

	var/smessage_type = num2text(message_type)

	if(client)
		if(!islist(client.player_details.logging[smessage_type]))
			client.player_details.logging[smessage_type] = list()

	if(!islist(logging[smessage_type]))
		logging[smessage_type] = list()

	var/log_time = TIME_STAMP("hh:mm:ss", FALSE)
	var/log_who = key_name_mentor(src, FALSE, FALSE, TRUE)
	var/log_where = loc_name(src)
	var/log_type_name = log_type_to_name(message_type)
	var/mob/living/L = src
	var/log_health = null
	if(istype(L) && (message_type == LOG_ATTACK || message_type == LOG_VICTIM))
		log_health = "[L.health]"

	var/colored_message = message
	if(color)
		if(color[1] == "#")
			colored_message = "<font color=[color]>[message]</font>"
		else
			colored_message = "<font color='[color]'>[message]</font>"

	switch(message_type)
		if(LOG_WHISPER)
			colored_message = "(WHISPER) [colored_message]"
		if(LOG_OOC)
			colored_message = "(OOC) [colored_message]"
		if(LOG_ASAY)
			colored_message = "(ASAY) [colored_message]"
		if(LOG_EMOTE)
			colored_message = "(EMOTE) [colored_message]"

	var/list/entry = list(
		"time" = log_time,
		"timestamp" = world.time,
		"who" = log_who,
		"what" = colored_message,
		"where" = log_where,
		"type" = log_type_name,
		"type_flag" = message_type,
		"ckey" = ckey,
		"color" = color,
		"health" = log_health,
		"target_name" = target?.name,
		"target_key" = ismob(target) ? target:ckey : null,
		"target_ref" = target ? REF(target) : null,
	)

	logging[smessage_type] += list(entry)
	trim_individual_log(logging[smessage_type])

	if(client)
		client.player_details.logging[smessage_type] += list(entry)
		trim_individual_log(client.player_details.logging[smessage_type])

	..(message, message_type, color, log_globally)

/**
 * Держит индивидуальный лог в границах: старые записи вытесняются пачкой.
 *
 * Лог рос без всякого предела до конца раунда, и запись тут не строка, а ассоциативный
 * список из тринадцати полей (у /tg/ на этом месте одна строка - тринадцать полей завёл
 * наш лог-вьювер). Держится он ДВАЖДЫ: у моба и у player_details, причём второй живёт весь
 * раунд по ckey и переживает смену тела. При сотне игроков это накопитель, растущий строго
 * пропорционально активности станции, а перепись памяти его не видит: прироста ИНСТАНСОВ
 * от него нет ни одного, растут только длины списков на уже живых объектах.
 *
 * Вытесняется четверть, а не одна запись: Cut(1, 2) на каждом сообщении означал бы сдвиг
 * всего списка на каждую реплику. Полная история никуда не девается - она в файлах раунда,
 * а этот лог нужен админу для недавнего, и его же он в лог-вьювере и открывает.
 */
/mob/proc/trim_individual_log(list/entries)
	if(length(entries) <= MOB_INDIVIDUAL_LOG_MAX)
		return
	entries.Cut(1, round(MOB_INDIVIDUAL_LOG_MAX / 4) + 1)

/mob/proc/can_hear()
	. = TRUE

/proc/bloodtype_to_color(var/type)
	. = BLOOD_COLOR_HUMAN
	switch(type)
		if("U")//Universal blood; a bit orange
			. = BLOOD_COLOR_UNIVERSAL
		if("SY")//Synthetics blood; blue
			. = BLOOD_COLOR_SYNTHETIC
		if("X*")//xeno blood; greenish yellow
			. = BLOOD_COLOR_XENO
		if("HF")// Oil/Hydraulic blood. something something why not. reee
			. = BLOOD_COLOR_OIL
		if("GEL")// slimepeople blood, rgb 0, 255, 144
			. = BLOOD_COLOR_SLIME
		if("BUG")// yellowish, like, y'know bug guts I guess.
			. = BLOOD_COLOR_BUG
		//add more stuff to the switch if you have more blood colors for different types
		// the defines are in _DEFINES/misc.dm

//Examine text for traits shared by multiple types. I wish examine was less copypasted.
/mob/proc/common_trait_examine(anonymous = FALSE, mob/examiner = usr)
	if(HAS_TRAIT(src, TRAIT_DISSECTED))
		var/dissectionmsg = ""
		if(HAS_TRAIT_FROM(src, TRAIT_DISSECTED,"Extraterrestrial Dissection"))
			dissectionmsg = " via Extraterrestrial Dissection. It is no longer worth experimenting on"
		else if(HAS_TRAIT_FROM(src, TRAIT_DISSECTED,"Experimental Dissection"))
			dissectionmsg = " via Experimental Dissection"
		else if(HAS_TRAIT_FROM(src, TRAIT_DISSECTED,"Thorough Dissection"))
			dissectionmsg = " via Thorough Dissection"
		. += "<span class='notice'>This body has been dissected and analyzed[dissectionmsg].</span><br>"

//gets ID card object from special clothes slot or null.
/mob/proc/get_idcard(hand_first = TRUE)
	var/obj/item/held_item = get_active_held_item()
	. = held_item ? held_item.GetID() : null
	if(!.) //If so, then check the inactive hand
		held_item = get_inactive_held_item()
		. = held_item ? held_item.GetID() : null

/mob/proc/get_id_in_hand()
	var/obj/item/held_item = get_active_held_item()
	if(!held_item)
		return
	return held_item.GetID()

//Can the mob see reagents inside of containers?
/mob/proc/can_see_reagents()
	return isobserver(src) || stat == DEAD || silicon_privileges || HAS_TRAIT(src, TRAIT_REAGENT_SCANNER) //Ghosts, dead guys and silicons can always see reagents

/mob/proc/is_blind()
	SHOULD_BE_PURE(TRUE)
	return eye_blind ? TRUE : HAS_TRAIT(src, TRAIT_BLIND)

/mob/proc/can_read(obj/O)
	if(is_blind())
		to_chat(src, "<span class='warning'>As you are trying to read [O], you suddenly feel very stupid!</span>")
		return
	if(!is_literate())
		to_chat(src, "<span class='notice'>You try to read [O], but can't comprehend any of it.</span>")
		return
	return TRUE

/mob/living/carbon/human/proc/load_client_appearance(client/client, quirks = TRUE)
	if(!client)
		client = src.client
	if(!client)
		return
	var/old_name = real_name
	SEND_SOUND(src, 'sound/misc/server-ready.ogg')
	client.prefs.copy_to(src)
	client.prefs.apply_prefs_modified_limbs(src)
	client.prefs.apply_prefs_body_mods(src)
	update_body()
	// BLUEMOON ADD START - загрузка татуировок для ghost roles (после copy_to, чтобы set_species() не уничтожил данные)
	client.prefs.apply_tattoos_to_human(src)
	// BLUEMOON ADD END
	if(quirks)
		load_client_quirks(client)
	var/obj/item/card/id/id_card = get_idcard() //Time to change their ID card as well if they have one.
	if(id_card)
		id_card.registered_name = real_name
		id_card.update_label()

	// Переоформление пермитов, если у нас была загрузка из префов
	client.prefs.apply_combat_implant_permits(src)
	if(istype(w_uniform, /obj/item/clothing/under))
		var/obj/item/clothing/under/U = w_uniform
		for(var/obj/item/clothing/accessory/permit/special/permit in U.accessories_attached)
			if(permit.first_inited && permit.owner_name == real_name)
				continue
			permit.bind_to_user(src, TRUE)

	fully_replace_character_name(old_name, real_name)
	ADD_TRAIT(src, TRAIT_EXEMPT_HEALTH_EVENTS, GHOSTROLE_TRAIT) //Makes sure they are exempt from health events.
	ADD_TRAIT(src, TRAIT_NO_MIDROUND_ANTAG, GHOSTROLE_TRAIT)
	SEND_SOUND(src, 'sound/magic/charge.ogg') //Fluff
	to_chat(src, "<span class='boldannounce'>Ваша голова немного побаливает.</span>")
	log_game("[key_name(src)] has loaded their default appearance for a ghost role.")
	message_admins("[ADMIN_LOOKUPFLW(src)] has loaded their default appearance for a ghost role.")
	return

//This Assigns the selected character's quirks
/mob/living/carbon/human/proc/load_client_quirks(client/client)
	if(!client)
		client = src.client
	SSquirks.AssignQuirks(src, client, TRUE, FALSE, job, FALSE, creating_character = TRUE)

///Returns a mob's real name between brackets. Useful when you want to display a mob's name alongside their real name
/mob/proc/get_realname_string()
	if(real_name && real_name != name)
		return " \[[real_name]\]"
	return ""
