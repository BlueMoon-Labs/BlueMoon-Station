GLOBAL_LIST_INIT(department_radio_prefixes, list(":", "."))

GLOBAL_LIST_INIT(department_radio_keys, list(
	// Location
	MODE_KEY_R_HAND = MODE_R_HAND,
	MODE_KEY_L_HAND = MODE_L_HAND,
	MODE_KEY_INTERCOM = MODE_INTERCOM,

	// Department
	MODE_KEY_DEPARTMENT = MODE_DEPARTMENT,
	RADIO_KEY_COMMAND = RADIO_CHANNEL_COMMAND,
	RADIO_KEY_SCIENCE = RADIO_CHANNEL_SCIENCE,
	RADIO_KEY_MEDICAL = RADIO_CHANNEL_MEDICAL,
	RADIO_KEY_ENGINEERING = RADIO_CHANNEL_ENGINEERING,
	RADIO_KEY_SECURITY = RADIO_CHANNEL_SECURITY,
	RADIO_KEY_SUPPLY = RADIO_CHANNEL_SUPPLY,
	RADIO_KEY_SERVICE = RADIO_CHANNEL_SERVICE,
	RADIO_KEY_LAW = RADIO_CHANNEL_LAW,
	// Faction
	RADIO_KEY_SYNDICATE = RADIO_CHANNEL_SYNDICATE,
	RADIO_KEY_CENTCOM = RADIO_CHANNEL_CENTCOM,
	RADIO_KEY_HOTEL = RADIO_CHANNEL_HOTEL, //SPLURT EDIT ADDITION
	RADIO_KEY_PIRATE = RADIO_CHANNEL_PIRATE,
	RADIO_KEY_INTEQ = RADIO_CHANNEL_INTEQ,

	// Ghost-Roles
	RADIO_KEY_DS1 = RADIO_CHANNEL_DS1,
	RADIO_KEY_DS2 = RADIO_CHANNEL_DS2,
	RADIO_KEY_TARKOFF = RADIO_CHANNEL_TARKOFF,

	// Admin
	MODE_KEY_ADMIN = MODE_ADMIN,
	MODE_KEY_DEADMIN = MODE_DEADMIN,

	// Misc
	RADIO_KEY_AI_PRIVATE = RADIO_CHANNEL_AI_PRIVATE, // AI Upload channel
	MODE_KEY_VOCALCORDS = MODE_VOCALCORDS,		// vocal cords, used by Voice of God


	//kinda localization -- rastaf0
	//same keys as above, but on russian keyboard layout.
	// Location
	"к" = MODE_R_HAND,
	"л" = MODE_L_HAND,
	"ш" = MODE_INTERCOM,

	// Department
	"р" = MODE_DEPARTMENT,
	"с" = RADIO_CHANNEL_COMMAND,
	"т" = RADIO_CHANNEL_SCIENCE,
	"ь" = RADIO_CHANNEL_MEDICAL,
	"у" = RADIO_CHANNEL_ENGINEERING,
	"ы" = RADIO_CHANNEL_SECURITY,
	"г" = RADIO_CHANNEL_SUPPLY,
	"м" = RADIO_CHANNEL_SERVICE,
	"д" = RADIO_CHANNEL_LAW,
	// Faction
	"е" = RADIO_CHANNEL_SYNDICATE,
	"н" = RADIO_CHANNEL_CENTCOM,
	// Ghostrole
	"й" = RADIO_CHANNEL_DS1,
	"ц" = RADIO_CHANNEL_DS2,

	// Admin
	"з" = MODE_ADMIN,
	"в" = MODE_KEY_DEADMIN,

	// Misc
	"щ" = RADIO_CHANNEL_AI_PRIVATE,
	"ч" = MODE_VOCALCORDS
))
/proc/auto_capitalize(text)
	if(!text || text == "")
		return text

	text = trim_left(text)

	// если строка начинается с префикса языка (например ",r") — не трогаем его
	if(copytext_char(text, 1, 1) == "," && length_char(text) >= 2)
		var/prefix = copytext_char(text, 1, 2)
		var/body = copytext_char(text, 3)
		return prefix + auto_capitalize(body)
	var/result = ""
	var/next_cap = TRUE
	var/i = 1
	var/len = length_char(text)
	var/is_ellipsis = FALSE
	var/dot_start
	var/dot_end
	//custom say: "эмоут* речь" - глагол до звёздочки не капитализируем, но сохраняем
	var/custom_say = findtext_char(text, "*")
	if(custom_say != 0)
		result = copytext_char(text, 1, custom_say + 1)
		i = custom_say + 1
	while(i <= len)
		var/ch = copytext_char(text, i, i+1)
		var/nextch = (i < len) ? copytext_char(text, i+1, i+2) : ""
		var/nextnext = (i+1 < len) ? copytext_char(text, i+2, i+3) : ""
		var/prevch = (i > 1) ? copytext_char(text, i-1, i) : ""
		is_ellipsis = FALSE
		if(ch == ".")
			if(nextch == "." && nextnext == ".")
				is_ellipsis = TRUE
			else if(prevch == ".")
				dot_start = i
				while(dot_start > 1 && copytext_char(text, dot_start - 1, dot_start) == ".")
					dot_start--
				dot_end = i
				while(dot_end < len && copytext_char(text, dot_end + 1, dot_end + 2) == ".")
					dot_end++
				is_ellipsis = dot_end - dot_start >= 2
		if(next_cap && lowertext(ch) != uppertext(ch))
			if(i > 1 && !(prevch == " " || prevch == "\t" || prevch == "\n" || prevch == "." || prevch == "!" || prevch == "?" || prevch == "\"" || prevch == "«" || prevch == "“" || prevch == "," || prevch == ";"))
				result += ch
				next_cap = FALSE
				i += 1
				continue
			result += uppertext(ch)
			next_cap = FALSE
		else
			result += ch
		if(ch == "." || ch == "!" || ch == "?")
			if(!is_ellipsis)
				next_cap = TRUE
				if(i < len)
					if(nextch != " " && nextch != "." && nextch != "!" && nextch != "?" && nextch != "\t" && nextch != "\n")
						if(!isnum(text2num(nextch)))
							result += " "
			else
				next_cap = FALSE
		if(ch == "-" || ch == "%" || ch == "*" || ch == ":" || ch == ";" || ch == "'" || ch == ")" || ch == "]" || ch == "°")
			next_cap = FALSE
		if(ch == "\"" || ch == "«" || ch == "“")
			next_cap = TRUE
			if(i < len)
				var/nextch2 = copytext_char(text, i+1, i+2)
				if(nextch2 == " ")
					i += 1
		if(ch != " " && ch != "\t" && ch != "\n" && ch != "." && ch != "!" && ch != "?" && ch != "\"" && ch != "«" && ch != "“")
			next_cap = FALSE
		i += 1
	return result

/mob/living/proc/Ellipsis(original_msg, chance = 50, keep_words)
	if(chance <= 0)
		return "..."
	if(chance >= 100)
		return original_msg

	var/list/words = splittext(original_msg," ")
	var/list/new_words = list()

	var/new_msg = ""

	for(var/w in words)
		if(prob(chance))
			new_words += "..."
			if(!keep_words)
				continue
		new_words += w

	new_msg = jointext(new_words," ")

	return new_msg

/mob/living/say(message, bubble_type,var/list/spans = list(), sanitize = TRUE, datum/language/language = null, ignore_spam = FALSE, forced = null)
	set waitfor = FALSE
	// Данные режимы обходят проверку на крит и не превращаются в разговор "на последнем вздохе"
	var/static/list/special_crit_modes = list(MODE_CHANGELING = TRUE, MODE_ALIEN = TRUE)  // BLUEMOON EDIT - правки last breath'а
	var/static/list/unconscious_allowed_modes = list(MODE_CHANGELING = TRUE, MODE_ALIEN = TRUE)
	var/talk_key = get_key(message)

	var/static/list/one_character_prefix = list(MODE_HEADSET = TRUE, MODE_ROBOT = TRUE, MODE_WHISPER = TRUE, MODE_SING = TRUE)

	// Lag switch: per-client slowmode for IC chat (tg SLOWMODE_SAY)
	if(client && SSlag_switch.measures[SLOWMODE_SAY] && !forced && src == usr && !HAS_TRAIT(src, TRAIT_BYPASS_MEASURES))
		if(!COOLDOWN_FINISHED(client, say_slowmode))
			to_chat(src, "<span class='warning'>Включён слоумод чата: подождите [COOLDOWN_TIMELEFT(client, say_slowmode) / 10] сек перед следующим сообщением.</span>")
			return
		COOLDOWN_START(client, say_slowmode, SSlag_switch.slowmode_cooldown)

	var/ic_blocked = FALSE

	if(!isclownjob(src))
		if(!(src?.onCentCom()))
			if(client && !forced && CHAT_FILTER_CHECK(message))
				ic_blocked = TRUE


	if(sanitize)
		message = trim(copytext_char(sanitize(message), 1, MAX_MESSAGE_LEN))
	if(!message || message == "")
		return

	if(ic_blocked)
		var/matched_word = find_any_whole_word(message, config.ic_filter_regex)
		SSblackbox.record_feedback("tally", "ic_blocked_words", 1, lowertext(matched_word))
		to_chat(src, "<span class='warning'>Вы сказали:\n<span replaceRegex='show_filtered_ic_chat'>\"[lowertext(matched_word)]\".</span> Это плохое слово. Вы будете за это наказаны повреждением мозга.</span>")
		log_admin("[ADMIN_LOOKUPFLW(usr)] сказал плохое слово: [lowertext(matched_word)].")
		message_admins("[ADMIN_LOOKUPFLW(usr)] сказал плохое слово: [lowertext(matched_word)].")
		src.adjustOrganLoss(ORGAN_SLOT_BRAIN, 25, 175)

	var/datum/saymode/saymode = SSradio.saymodes[talk_key]
	var/message_mode = get_message_mode(message)
	var/original_message = message
	var/in_critical = InCritical()
	var/fullcrit = InFullCritical() // BLUEMOON EDIT - правки last breath'а

	if(one_character_prefix[message_mode])
		message = copytext_char(message, 2)
	else if(message_mode || saymode)
		message = copytext_char(message, 3)
	message = trim_left(message)
	if(copytext_char(message, 1, 2) == " ")
		message = copytext_char(message, 2)
	if(!message)
		return
	if(message_mode == MODE_ADMIN)
		if(client)
			client.cmd_admin_say(message)
		return

	if(message_mode == MODE_DEADMIN)
		if(client)
			client.dsay(message)
		return

	if(stat == DEAD)
		say_dead(original_message)
		return

	if(check_emote(original_message) || !can_speak_basic(original_message, ignore_spam))
		return

	else if(stat == UNCONSCIOUS && !fullcrit) // BLUEMOON EDIT - правки last breath'а
		if(!(unconscious_allowed_modes[message_mode]))
			return

	// language comma detection.
	var/datum/language/message_language = get_message_language(message)
	if(message_language)
		// No, you cannot speak in xenocommon just because you know the key
		if(can_speak_language(message_language))
			language = message_language
		message = copytext_char(message, 3)

		// Trim the space if they said ",0 I LOVE LANGUAGES"
		message = trim_left(message)

	if(!language)
		language = get_selected_language()

	// Detection of language needs to be before inherent channels, because
	// AIs use inherent channels for the holopad. Most inherent channels
	// ignore the language argument however.

	if(saymode && !saymode.handle_message(src, message, language))
		return

	if(!can_speak_vocal(message, language)) //язык ИМЕННО этого сообщения, а не язык по умолчанию
		to_chat(src, "<span class='warning'>Вы не можете говорить!</span>")
		return

	var/message_range = 7

	var/succumbed = FALSE

	// BLUEMOON EDIT START - правки last breath'а
	if(in_critical && !special_crit_modes[message_mode])
		message_range = 1
		message_mode = MODE_WHISPER
		src.log_talk(message, LOG_WHISPER)
		if(fullcrit)
			var/confirm = tgui_alert(src, "Вы при смерти и не можете говорить, но можете прошептать это последним вздохом и умереть. Продолжить?", "Последний вздох", list("Да", "Отмена"))
			if(confirm != "Да" || QDELETED(src))
				return
			var/health_diff = round(-HEALTH_THRESHOLD_DEAD + health)
			// If we cut our message short, abruptly end it with a-..
			var/message_len = length_char(message)
			message = copytext_char(message, 1, health_diff) + "[message_len > health_diff ? "-.." : "..."]"
			message = Ellipsis(message, 10, 1)
			message_mode = MODE_WHISPER_CRIT
			succumbed = TRUE
	// BLUEMOON EDIT END
	else if(message_mode == MODE_WHISPER)
		message_range = 1
		message_mode = MODE_WHISPER
		src.log_talk(message, LOG_WHISPER)
	else
		src.log_talk(message, LOG_SAY, forced_by=forced)

	// Манера - отыгрыш самого говорящего: принудительную речь и свой глагол-реплику с ! она не трогает.
	var/use_manner = speech_manner && !forced && length(message) && message[1] != "!"
	if(use_manner)
		message = apply_speech_manner(message, language)
	if(length(message) && message[1] != "!")
		message = treat_message(message, language) // unfortunately we still need this

	var/sigreturn = SEND_SIGNAL(src, COMSIG_MOB_SAY, args)
	if (sigreturn & COMPONENT_UPPERCASE_SPEECH)
		message = uppertext(message)
	if(!message)
		return

	last_words = message

	spans |= get_speech_spans(language, message_mode, use_manner)
	if(use_manner)
		speech_manner_spoken()

// Skyrat edits
	if(message_mode == MODE_SING)
	#if DM_VERSION < 513
		var/randomnote = "~"
	#else
		var/randomnote = pick("\u2669", "\u266A", "\u266B")
	#endif
		spans |= SPAN_SINGING
		message = "[randomnote] [message] [randomnote]"
// End of Skyrat edits
	if(src?.client?.prefs.auto_capitalize_enabled)
		message = auto_capitalize(message)

	// По рации жестами не поговорить, и передача всё равно отбивается ниже по цепочке. Но
	// гарнитура при этом возвращала ITALICS | REDUCE_RANGE, и сообщение молча ужималось до
	// одной клетки: игрок жал ";", жестикулировал в пустоту и не понимал, почему его не видят.
	var/is_visual_language = language && initial(language.visual_language)
	var/radio_return = is_visual_language ? NONE : radio(message, message_mode, spans, language)
	if(radio_return & ITALICS)
		spans |= SPAN_ITALICS
	if(radio_return & REDUCE_RANGE)
		message_range = 1
	if(radio_return & NOPASS)
		return TRUE

	//No screams in space, unless you're next to someone.
	var/pressure = get_speech_pressure()
	if(pressure < SOUND_MINIMUM_PRESSURE && !is_visual_language) //жесты в вакууме видно как обычно
		message_range = 1

	if(pressure < SPEECH_THIN_AIR_PRESSURE)
		spans |= SPAN_ITALICS
	send_speech(message, message_range, src, bubble_type, spans, language, message_mode)

	if(succumbed)
		succumb()
		to_chat(src, compose_message(src, language, message, null, spans, message_mode))

	return TRUE

/mob/living/compose_message(atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, message_mode, face_name = FALSE, atom/movable/source)
	. = ..()
	if(isliving(speaker))
		var/turf/sourceturf = get_turf(source)
		var/turf/T = get_turf(src)
		//дальше 5 тайлов view(5) невозможен - без этой отсечки и кэша каждый
		//слушатель платил бы за собственный view() (см. get_speech_visible_turfs)
		if(sourceturf && T && sourceturf != T && \
			(get_dist(sourceturf, T) > 5 || !get_speech_visible_turfs(sourceturf)[T]))
			. = "<span class='small'>[.]</span>"

/mob/living/Hear(message, atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, message_mode, atom/movable/source)
	SEND_SIGNAL(src, COMSIG_MOVABLE_HEAR, args) //parent calls can't overwrite the current proc args.
	if(!client && !audiovisual_redirect)
		return
	return show_heard_speech(speaker, message_language, raw_message, radio_freq, spans, message_mode, source)

/// Runechat и строка чата услышанной речи. Через него же идёт речь галлюцинаций, чтобы её нельзя было отличить.
/mob/living/proc/show_heard_speech(atom/movable/speaker, datum/language/message_language, raw_message, radio_freq, list/spans, message_mode, atom/movable/source)
	// BLUEMOON EDIT - sign language is visual, deaf people should understand it
	// message_language сюда приходит и пустым (телекомы шлют signal.language как есть), а
	// initial() по null-переменной рантаймит и роняет Hear() целиком - слушатель молча
	// теряет сообщение. Остальные шесть мест с visual_language проверку уже делают.
	var/is_sign_language = message_language && initial(message_language.visual_language)
	var/deaf_message
	var/deaf_type
	if(is_sign_language)
		deaf_message = null
		deaf_type = null
	else if(speaker != src)
		if(!radio_freq) //These checks have to be seperate, else people talking on the radio will make "You can't hear yourself!" appear when hearing people over the radio while deaf.
			deaf_message = "<span class='name'>[speaker]</span> [speaker.verb_say] something but you cannot hear [speaker.ru_na()]."
			deaf_type = 1
	else
		deaf_message = "<span class='notice'>You can't hear yourself!</span>"
		deaf_type = 2 // Since you should be able to hear yourself without looking

	// Recompose message for AI hrefs, language incomprehension.
	// Сборка до runechat: say_quote дописывает в spans крик, у настоящей речи это уже сделал send_speech().
	var/message = compose_message(speaker, message_language, raw_message, radio_freq, spans, message_mode, FALSE, source)

	// BLUEMOON EDIT - sign language uses vision instead of hearing for map text
	if (client?.prefs.chat_on_map && stat != UNCONSCIOUS && (client.prefs.see_chat_non_mob || ismob(speaker)) && (is_sign_language ? !eye_blind : can_hear()))
		create_chat_message(speaker, message_language, raw_message, spans, message_mode, source)

	message = apply_hearing_fx(message, speaker, message_language)
	show_message(message, is_sign_language ? MSG_VISUAL : MSG_AUDIBLE, deaf_message, deaf_type)
	return message

/// Спаны состояния говорящего для оформления чата. Жестам удушье и кляп не мешают, дрожь рук - видна.
/mob/living/proc/get_speech_fx_spans(datum/language/message_language)
	. = list()
	// Робота-заику уже помечает SPAN_GLITCH в get_speech_spans().
	if(!isrobotic(src) && (stuttering || jitteriness >= SPEECH_FX_JITTER_MIN))
		. += SPAN_TREMBLE
	if(message_language && initial(message_language.visual_language))
		return
	if(getOxyLoss() >= SPEECH_FX_OXY_MIN || losebreath)
		. += SPAN_GASP
	var/muzzle = get_muzzle_strength()
	if(muzzle > MUFFLE_NONE && muzzle < MUFFLE_MUTE)
		. += SPAN_MUFFLED

/// Оборачивает готовую строку по состоянию слушателя. Общий список spans не трогает.
/mob/living/proc/apply_hearing_fx(message, atom/movable/speaker, datum/language/message_language)
	if(speaker == src || speaker?.GetSource() == src)
		return message
	if(hallucination && prob(HEARING_FX_HALLUCINATION_CHANCE))
		message = "<span class='hear_hallucination'>[message]</span>"
	if(druggy)
		message = "<span class='hear_druggy'>[message]</span>"
	if(dizziness >= SPEECH_FX_DIZZY_MIN)
		message = "<span class='hear_dizzy'>[message]</span>"
	return message

/// Спаны, которые say() ставит речи по голосу, языку, режиму и состоянию говорящего.
/mob/living/proc/get_speech_spans(datum/language/message_language, message_mode, with_manner = TRUE)
	. = list(speech_span)
	if(message_language)
		var/datum/language/language_instance = GLOB.language_datum_instances[message_language]
		. |= language_instance.spans
	if(message_mode == MODE_WHISPER)
		. |= SPAN_WHISPER
	else if(message_mode == MODE_WHISPER_CRIT)
		. |= SPAN_LAST_BREATH
	if(isrobotic(src))
		if(slurring || stuttering || derpspeech)
			. |= SPAN_GLITCH
	else if(slurring)
		. |= SPAN_SLURRING
	. |= get_speech_fx_spans(message_language)
	if(with_manner && speech_manner && (speech_manner.shows_in_signs || !message_language || !initial(message_language.visual_language)))
		. |= speech_manner.spans

/mob/living/proc/get_speech_pressure()
	var/turf/speaker_turf = get_turf(src)
	var/datum/gas_mixture/environment = speaker_turf?.return_air()
	return environment ? environment.return_pressure() : 0

/mob/living/proc/show_speech_bubble(message, bubble_type, list/recipient_clients, atom/movable/source = src)
	var/image/bubble = image(SPEECH_BUBBLE_ICON, source, "[bubble_type][say_test(message)]", FLY_LAYER)
	bubble.appearance_flags = APPEARANCE_UI_IGNORE_ALPHA
	INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(flick_overlay), bubble, recipient_clients, 30)

/// Реплика, которую слышит только src (галлюцинация): текст, строка, runechat и пузырь те же, что у настоящей речи person рядом или по рации на radio_freq.
/mob/living/proc/hear_fake_speech(mob/living/person, datum/language/message_language, raw_message, radio_freq)
	if(length(raw_message) && raw_message[1] != "!")
		raw_message = person.treat_message(person.apply_speech_manner(raw_message, message_language), message_language)
	var/list/spans = person.get_speech_spans(message_language)
	var/atom/movable/speaker = person
	var/atom/movable/source = person
	if(radio_freq)
		speaker = new /atom/movable/virtualspeaker(null, person)
		source = null
	else if(person.get_speech_pressure() < SPEECH_THIN_AIR_PRESSURE)
		spans |= SPAN_ITALICS
	var/list/hearing_args = list(null, speaker, message_language, raw_message, radio_freq, spans, null, source)
	mark_heard_text(hearing_args)
	. = show_heard_speech(speaker, message_language, hearing_args[HEARING_RAW_MESSAGE], radio_freq, spans, null, source)
	if(radio_freq)
		qdel(speaker)
	else if(client && !client.prefs.chat_on_map)
		person.show_speech_bubble(raw_message, person.bubble_icon, list(client))

/// Правки текста от состояния слушателя, которые настоящая речь получает в обработчиках COMSIG_MOVABLE_HEAR. Сам сигнал фальшивке слать нельзя: у части обработчиков есть последствия в мире.
/mob/living/proc/mark_heard_text(list/hearing_args)
	var/datum/antagonist/traitor/traitor = mind?.has_antag_datum(/datum/antagonist/traitor)
	traitor?.handle_hearing(src, hearing_args)
	var/datum/status_effect/psychosis/psychosis = has_status_effect(/datum/status_effect/psychosis)
	if(psychosis?.hear_listener_active)
		psychosis.on_hear_distort(src, hearing_args)

/mob/living/carbon/mark_heard_text(list/hearing_args)
	..()
	for(var/datum/brain_trauma/trauma as anything in get_traumas())
		trauma.mark_heard_text(hearing_args)

/mob/living/send_speech(message, message_range = 6, atom/movable/source = src, bubble_type = bubble_icon, list/spans, datum/language/message_language=null, message_mode)
	SEND_SIGNAL(src, COMSIG_LIVING_SEND_SPEECH, message, message_range, source, bubble_type, spans, message_language, message_mode)
	var/atom/movable/speech_origin = message_mode == MODE_HOLOPAD ? source : src
	var/static/list/eavesdropping_modes = list(MODE_WHISPER = TRUE, MODE_WHISPER_CRIT = TRUE)
	// Визуальный язык не звучит: его не разносит крик сквозь стены, его не слышно лучше
	// острым ухом и он не порождает барков. Слушателей набирает get_hearers_in_view,
	// то есть прямая видимость - всё остальное ниже её обходит через слух.
	var/is_visual = message_language && initial(message_language.visual_language)
	var/eavesdrop_range = 0
	// Подслушивание - тоже слуховое правило: оно расширяет набор слушателей и шлёт дальним
	// звёздочную кашу "не расслышал". У жестов дальность одна, своя.
	if(eavesdropping_modes[message_mode] && !is_visual)
		eavesdrop_range = EAVESDROP_EXTRA_RANGE
	var/list/listening = get_hearers_in_view(message_range+eavesdrop_range, source)

	// ТЕШАРИ - улучшенный слух (слышат шёпот на +2 клетки дальше)
	if(eavesdropping_modes[message_mode] && !is_visual)
		for(var/mob/living/carbon/human/H in range(message_range + eavesdrop_range + 2, source))
			if(H in listening)
				continue
			if(!H.client)
				continue
			if(H.dna?.species?.id == SPECIES_TESHARI)
				listening += H

	var/list/the_dead = list()
	for(var/_M in GLOB.player_list)
		var/mob/M = _M
		if(!isobserver(M) && training_origin != M.training_origin && (training_origin || M.training_origin))
			continue
		if(M.stat != DEAD) //not dead, not important
			continue
		if(!M.client || !client) //client is so that ghosts don't have to listen to mice
			continue
		if(get_dist(M, source) > 7 || M.z != speech_origin.z) //they're out of range of normal hearing
			if(eavesdropping_modes[message_mode] && !(M.client.prefs && (M.client.prefs.chat_toggles & CHAT_GHOSTWHISPER))) //they're whispering and we have hearing whispers at any range off
				continue
			if(!(M.client.prefs && (M.client.prefs.chat_toggles & CHAT_GHOSTEARS))) //they're talking normally and we have hearing at any range off
				continue
		listening |= M
		the_dead[M] = TRUE

	var/eavesdropping
	var/eavesrendered
	if(eavesdrop_range)
		eavesdropping = stars(message, 50)
		eavesrendered = compose_message(src, message_language, eavesdropping, null, spans, message_mode, FALSE, source)

	var/rendered = compose_message(src, message_language, message, null, spans, message_mode, FALSE, source)
	play_fov_effect(speech_origin, 6, "talk", ignore_self = TRUE, override_list = listening)
	for(var/_AM in listening)
		var/atom/movable/AM = _AM

		// Если есть TRAIT_HEARING_DEPRIVED, скрамблим текст как для виспера
		// Так как это lewd trait, дальнейшая обрботка не нужна
		if(!is_visual && ishuman(AM) && HAS_TRAIT(AM, TRAIT_HEARING_DEPRIVED) && !(the_dead[AM]))
			var/hearing_deprived_message
			var/hearing_deprived_rendered
			var/mob/living/carbon/human/H = AM
			var/hearing_level = H.get_hearing_deprivation_strength()
			if(hearing_level > 0)
				hearing_deprived_message = stars(message, hearing_level)
				hearing_deprived_rendered = compose_message(src, message_language, hearing_deprived_message, null, spans, message_mode, FALSE, source)
				AM.Hear(hearing_deprived_rendered, src, message_language, hearing_deprived_message, null, spans, MODE_WHISPER, source)
				continue
				/*
					Для справки: в AM.Hear указан message_mode как MODE_WHISPER принудительно.
					По дефолту, если это обычный says, там будет null.
					По коду идет проверка:
					../code/modules/mob/say.dm#L171-L176 (/mob/say_mod)
					которая зачем-то делит текст по звездочкам, нежели по специальному magickword, которого нет.
					В итоге, так как мы скрамблим текст то все, что до первой звездочки, определяется как customsayverb.
					Сейчас если написать предложение и воткнуть звездочку, оно сломается, к счастью косметически.
				*/

		// ПАТЧ ТЕШАРИ - проверяем дистанцию для чёткого слуха
		var/is_teshari_listener = FALSE
		if(ishuman(AM))
			var/mob/living/carbon/human/H = AM
			if(H.dna?.species?.id == SPECIES_TESHARI)
				is_teshari_listener = TRUE

		var/actual_dist = get_dist(source, AM)
		var/should_hear_clearly = (actual_dist <= message_range)

		// Тешари слышат шёпот ЧЁТКО на дистанции до 3 клеток (1 + 2 бонус)
		if(is_teshari_listener && eavesdropping_modes[message_mode])
			if(actual_dist <= (message_range + 2)) // 1 + 2 = 3 клетки чёткого слуха
				should_hear_clearly = TRUE

		if(eavesdrop_range && !should_hear_clearly && !(the_dead[AM]))
			AM.Hear(eavesrendered, src, message_language, eavesdropping, null, spans, message_mode, source)
		else
			AM.Hear(rendered, src, message_language, message, null, spans, message_mode, source)
	SEND_GLOBAL_SIGNAL(COMSIG_GLOB_LIVING_SAY_SPECIAL, src, message)
// ====================================================================
// СТАРЫЙ КОД ДЛЯ СПРАВКИ
// ====================================================================
/*
	for(var/_AM in listening)
		var/atom/movable/AM = _AM
		if(eavesdrop_range && get_dist(source, AM) > message_range && !(the_dead[AM]))
			AM.Hear(eavesrendered, src, message_language, eavesdropping, null, spans, message_mode, source)
		else
			AM.Hear(rendered, src, message_language, message, null, spans, message_mode, source)
*/

	// say_test даёт "2" любому сообщению с "!" на конце, а process_yelling - это звуковой
	// флудфилл из кода взрывов: он огибает углы и проходит СКВОЗЬ стены. Жестовое "Привет!"
	// пробивало стену и ещё десяток тайлов коридора - отсюда "сквозь стены видно, что говорят".
	var/is_yell = !is_visual && (say_test(message) == "2")
	if(client && !eavesdrop_range && is_yell)	// Yell hook
		listening |= process_yelling(listening, rendered, src, message_language, message, spans, message_mode, source)

	// ИИ сам видит реплику, даже когда его ядро далеко от голограммы.
	if(message_mode == MODE_HOLOPAD && client?.prefs.chat_on_map && !(src in listening) && (is_visual ? !eye_blind : can_hear()))
		create_chat_message(src, message_language, message, spans, message_mode, source)

	//speech bubble
	var/list/speech_bubble_recipients = list()
	for(var/mob/M in listening)
		if(M.client && !M.client.prefs.chat_on_map)
			speech_bubble_recipients.Add(M.client)
	show_speech_bubble(message, bubble_type, speech_bubble_recipients, speech_origin)

	// Барк у всех есть по умолчанию (prefs.bark_id = "mutedc3"), поэтому без этой проверки
	// каждое жестовое сообщение звучало вслух.
	if(is_visual)
		return

	//Listening gets trimmed here if a vocal bark's present. If anyone ever makes this proc return listening, make sure to instead initialize a copy of listening in here to avoid wonkiness
	if(SEND_SIGNAL(src, COMSIG_MOVABLE_QUEUE_BARK, listening, args) || vocal_bark || vocal_bark_id)
		for(var/mob/M in listening)
			if(!M.client)
				continue
			if(!(M.client.prefs.toggles & SOUND_BARK))
				listening -= M
		var/barks = min(round((LAZYLEN(message) / vocal_speed)) + 1, BARK_MAX_BARKS)
		var/total_delay
		vocal_current_bark = world.time
		for(var/i in 1 to barks)
			if(total_delay > BARK_MAX_TIME)
				break
			addtimer(CALLBACK(src, TYPE_PROC_REF(/atom/movable, bark), listening, (message_range * (is_yell ? 4 : 1)), (vocal_volume * (is_yell ? 1.5 : 1)), BARK_DO_VARY(vocal_pitch, vocal_pitch_range), vocal_current_bark, speech_origin), total_delay)
			total_delay += rand(DS2TICKS(vocal_speed / BARK_SPEED_BASELINE), DS2TICKS(vocal_speed / BARK_SPEED_BASELINE) + DS2TICKS((vocal_speed / BARK_SPEED_BASELINE) * (is_yell ? 0.5 : 1))) TICKS


/atom/movable/proc/process_yelling(list/already_heard, rendered, atom/movable/speaker, datum/language/message_language, message, list/spans, message_mode, atom/movable/source)
	if(last_yell > (world.time - 10))
		to_chat(src, "<span class='warning'>Your voice doesn't project as far as you try to yell in such quick succession.")		// yeah no, no spamming an expensive floodfill.
		return
	last_yell = world.time
	var/list/overhearing = list()
	var/list/overhearing_text = list()
	overhearing = yelling_wavefill(message_mode == MODE_HOLOPAD ? source : src, yell_power)
	if(!overhearing.len)
		overhearing_text = "none"
	else
		for(var/mob/M as anything in overhearing)
			overhearing_text += key_name(M)
		overhearing_text = english_list(overhearing_text)
	//log_say("YELL: [ismob(src)? key_name(src) : src] yelled [message] with overhearing mobs [overhearing_text]")
	// overhearing = get_hearers_in_view(35, src) | get_hearers_in_range(5, src)
	overhearing -= already_heard
	if(!overhearing.len)
		return
	// to_chat(world, "DEBUG: overhearing [english_list(overhearing)]")
	for(var/_AM in overhearing)
		var/atom/movable/AM = _AM
		AM.Hear(rendered, speaker, message_language, message, null, spans, message_mode, source)

	return overhearing

/mob/proc/binarycheck()
	return FALSE

/mob/living/can_speak(message) //For use outside of Say()
	if(can_speak_basic(message) && can_speak_vocal(message))
		return TRUE

/mob/living/proc/can_speak_basic(message, ignore_spam = FALSE) //Check BEFORE handling of xeno and ling channels
	if(client)
		if(client.prefs.muted & MUTE_IC)
			to_chat(src, "<span class='danger'>You cannot speak in IC (muted).</span>")
			return FALSE
		if(!ignore_spam && client.handle_spam_prevention(message,MUTE_IC))
			return FALSE

	return TRUE

/**
 * Проверка голосовых возможностей, вызывается ПОСЛЕ разбора ксено- и лингоканалов.
 *
 * `speaking` - язык именно ЭТОГО сообщения. Без него проверка смотрела на язык по
 * умолчанию, и немой, который пишет с префиксом (",9 привет"), получал "Вы не можете
 * говорить!": язык сообщения жестовый, а язык по умолчанию - нет. Единственным
 * способом жестикулировать было переключить язык по умолчанию через меню.
 * Вызовы без языка (заклинания, руны, обелиски) ведут себя как раньше.
 */
/mob/living/proc/can_speak_vocal(message, datum/language/speaking = null) //Check AFTER handling of xeno and ling channels
	if(QDELETED(src))
		return FALSE
	var/obj/item/bodypart/leftarm = get_bodypart(BODY_ZONE_L_ARM)
	var/obj/item/bodypart/rightarm = get_bodypart(BODY_ZONE_R_ARM)
	var/datum/language/selected_lang = speaking || get_selected_language()
	var/is_visual = selected_lang && initial(selected_lang.visual_language)
	if(HAS_TRAIT(src, TRAIT_MUTE) && !is_visual)
		return FALSE

	if(is_visual)
		var/left_disabled = FALSE
		var/right_disabled = FALSE
		if (istype(leftarm)) // Need to check if the arms exist first before checking if they are disabled or else it will runtime
			if (leftarm.is_disabled())
				left_disabled = TRUE
		else
			left_disabled = TRUE
		if (istype(rightarm))
			if (rightarm.is_disabled())
				right_disabled = TRUE
		else
			right_disabled = TRUE
		if (left_disabled && right_disabled) // We want this to only return false if both arms are either missing or disabled since you could technically sign one-handed.
			return FALSE

	// Дальше идут чисто голосовые препятствия, к жестам они отношения не имеют: намордник
	// не связывает руки, а IsVocal() у человека - это наличие ЛЁГКИХ. Из-за них жестовый язык
	// отбивался у людей без лёгких, в наморднике и под мутагенным токсином.
	if(is_visual)
		return !mind?.miming //мим - единственная часть IsVocal(), которая должна работать и здесь

	if(is_muzzled())
		return FALSE

	if(!IsVocal())
		return FALSE

	return TRUE

/mob/living/proc/get_key(message)
	if(!length(message))
		return
	var/key = message[1]
	if((key in GLOB.department_radio_prefixes) && length(message) > length(key))
		return lowertext(message[1 + length(key)])

/mob/living/proc/get_message_language(message)
	if(!length(message))
		return null
	if(message[1] == ",")
		var/comma_len = length(message[1])
		if(length(message) <= comma_len)
			return null
		var/key = message[1 + comma_len]
		for(var/ld in GLOB.all_languages)
			var/datum/language/LD = ld
			if(initial(LD.key) == key)
				return LD
	return null

/mob/living/proc/treat_message(message, datum/language/speaking = null)
	var/custom_say_prefix = ""
	var/custom_say_delimiter = findtext_char(message, "*")
	if(custom_say_delimiter)
		custom_say_prefix = copytext_char(message, 1, custom_say_delimiter + 1)
		message = copytext_char(message, custom_say_delimiter + 1)

	if(HAS_TRAIT(src, TRAIT_UNINTELLIGIBLE_SPEECH))
		message = unintelligize(message)

	if(HAS_TRAIT(src, TRAIT_ASIAT))
		message = asiatish(message)

	if(HAS_TRAIT(src, TRAIT_UKRAINE))
		message = ukraine(message)

	if(HAS_TRAIT(src, TRAIT_KARTAVII))
		message = kartavo(message)

	var/skip_vocal_stutter = speaking && initial(speaking.visual_language)

	// BLUEMOON EDIT START - теперь синтетики заикаются более с%инт$тич!ески
	if(derpspeech)
		if (isrobotic(src))
			message = machine_slur(message, FALSE, stuttering)
		else
			message = derpspeech(message, stuttering)

	if(!skip_vocal_stutter && stuttering)
		if (isrobotic(src))
			message = machine_slur(message, FALSE, 30)
		else
			message = stutter(message)

	if(slurring)
		if (isrobotic(src))
			var/replace_characters = (slurring > 65)
			message = machine_slur(message, replace_characters, slurring * 1.5)
		else
			message = slur(message,slurring)

	// Обработка искажения речи от масок
	var/muzzle_strength = get_muzzle_strength()
	if(!skip_vocal_stutter && muzzle_strength > 0 && !src.is_muzzled())
		message = muffledspeech(message, muzzle_strength)

	// BLUEMOON EDIT END

	if(cultslurring)
		message = cultslur(message)

	if(clockcultslurring)
		message = CLOCK_CULT_SLUR(message)

	if(custom_say_prefix)
		message = "[custom_say_prefix][capitalize(message)]"
	else
		message = capitalize(message)

	return message

/mob/living/proc/radio(message, message_mode, list/spans, language)
	var/obj/item/implant/radio/imp = locate() in implants
	if(imp?.radio.on)
		if(message_mode == MODE_HEADSET)
			imp.radio.talk_into(src, message, , spans, language)
			return ITALICS | REDUCE_RANGE
		if(message_mode == MODE_DEPARTMENT || (message_mode in GLOB.radiochannels))
			if (imp.radio.channels[message_mode])
				imp.radio.talk_into(src, message, message_mode, spans, language)
				return ITALICS | REDUCE_RANGE

	switch(message_mode)
		if(MODE_WHISPER)
			return ITALICS
		if(MODE_R_HAND)
			for(var/obj/item/r_hand in get_held_items_for_side("r", all = TRUE))
				if (r_hand)
					return r_hand.talk_into(src, message, , spans, language)
				return ITALICS | REDUCE_RANGE
		if(MODE_L_HAND)
			for(var/obj/item/l_hand in get_held_items_for_side("l", all = TRUE))
				if (l_hand)
					return l_hand.talk_into(src, message, , spans, language)
				return ITALICS | REDUCE_RANGE

		if(MODE_INTERCOM)
			for (var/obj/item/radio/intercom/I in view(1, null))
				I.talk_into(src, message, , spans, language)
			return ITALICS | REDUCE_RANGE

		if(MODE_BINARY)
			return ITALICS | REDUCE_RANGE //Does not return FALSE since this is only reached by humans, not borgs or AIs.

	return FALSE

/mob/living/say_mod(input, message_mode)
	. = ..()
	if(message_mode == MODE_WHISPER_CRIT)
		. = "[verb_whisper] in [ru_ego()] last breath"
	else if(message_mode != MODE_CUSTOM_SAY)
		if(message_mode == MODE_WHISPER)
			. = verb_whisper
		else if(stuttering)
			. = "stammers"
		else if(derpspeech)
			. = "gibbers"
		else if(get_muzzle_strength() > 0 && get_muzzle_strength() != MUFFLE_MUTE)
			. = "mumbles"
		// Skyrat edits
		else if(message_mode == MODE_SING)
			. = verb_sing
		// End of Skyrat edits
/mob/living/whisper(message, bubble_type, list/spans = list(), sanitize = TRUE, datum/language/language = null, ignore_spam = FALSE, forced = null)
	say("#[message]", bubble_type, spans, sanitize, language, ignore_spam, forced)
