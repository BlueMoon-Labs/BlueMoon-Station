#define SPEECH_MANNER_GROUP_STATE "Состояние"
#define SPEECH_MANNER_GROUP_MOOD "Настроение"
#define SPEECH_MANNER_GROUP_VOICE "Голос"
#define SPEECH_MANNER_EMOTE_CHANCE 25
#define SPEECH_MANNER_EMOTE_COOLDOWN (30 SECONDS)
/// Эмоут манеры идёт следом за репликой, а не перед ней.
#define SPEECH_MANNER_EMOTE_DELAY (1 SECONDS)
#define ALERT_SPEECH_MANNER "speech_manner"
#define SPEECH_MANNER_ALERT_BUBBLE_SHIFT -10

GLOBAL_LIST_INIT(speech_manners, init_speech_manners())

/// Манеры по id в том порядке, в каком их показывает окно.
/proc/init_speech_manners()
	. = list()
	for(var/manner_type in list(
		/datum/speech_manner/drunk,
		/datum/speech_manner/nervous,
		/datum/speech_manner/panting,
		/datum/speech_manner/gasping,
		/datum/speech_manner/shivering,
		/datum/speech_manner/sleepy,
		/datum/speech_manner/pained,
		/datum/speech_manner/sultry,
		/datum/speech_manner/angry,
		/datum/speech_manner/sad,
		/datum/speech_manner/cold,
		/datum/speech_manner/cheerful,
		/datum/speech_manner/eerie,
		/datum/speech_manner/muffled,
		/datum/speech_manner/hoarse,
		/datum/speech_manner/monotone,
		/datum/speech_manner/lisp,
	))
		var/datum/speech_manner/manner = new manner_type
		.[manner.id] = manner

/**
 * Манера речи для отыгрыша: оформление реплик в чате и, если есть, искажение слов -
 * то же, что даёт настоящее состояние, но без самого состояния. Синглтоны в GLOB.speech_manners.
 */
/datum/speech_manner
	var/id
	var/name
	var/desc
	var/group = SPEECH_MANNER_GROUP_MOOD
	var/list/spans = list()
	/// Искажает ли слова (distort_word переопределён).
	var/has_filter = FALSE
	/// Видна ли манера в жестах: дрожь рук видна, голос - нет.
	var/shows_in_signs = FALSE
	var/example = "Слушай, сейчас на станции всё спокойно, правда."
	/// Эмоут, который манера иногда добавляет после реплики (не чаще SPEECH_MANNER_EMOTE_COOLDOWN).
	var/emote_key

/// Искажённая реплика; html-сущности, теги, ссылки и знаки эмфазиса не трогаются.
/datum/speech_manner/proc/distort(message)
	if(!has_filter || !length(message))
		return message
	var/list/words = speech_manner_words(message)
	var/list/candidates = list()
	for(var/index in 1 to length(words))
		if(!speech_manner_word_is_fixed(words[index]))
			candidates += index
	if(!length(candidates))
		return message
	var/forced_index = pick(candidates)
	var/list/out = list()
	for(var/index in 1 to length(words))
		var/list/units = words[index]
		if(index in candidates)
			units = distort_word(units, index == forced_index, index == length(words))
		out += jointext(units, "")
	return jointext(out, " ")

/// Возвращает новый список единиц слова. forced - главный эффект манеры срабатывает наверняка, чтобы реплика не прошла чистой.
/datum/speech_manner/proc/distort_word(list/units, forced, last_word)
	return units

/datum/speech_manner/proc/chance(percent, forced)
	return forced || prob(percent)

/datum/speech_manner/drunk
	id = "drunk"
	name = "Пьяно"
	desc = "Язык заплетается: гласные тянутся, буквы путаются, иногда икаете."
	group = SPEECH_MANNER_GROUP_STATE
	spans = list(SPAN_DRUNK)
	has_filter = TRUE
	shows_in_signs = TRUE

/datum/speech_manner/drunk/distort_word(list/units, forced, last_word)
	if(chance(30, forced))
		units = speech_manner_stretch(units)
	if(prob(10))
		units = speech_manner_swap_letters(units)
	if(!last_word && prob(8))
		units = units + (speech_manner_is_caps(units) ? " -ИК-" : " -ик-")
	return units

/datum/speech_manner/nervous
	id = "nervous"
	name = "Нервно, заикаясь"
	desc = "Голос дрожит, на первых буквах слов спотыкаетесь."
	group = SPEECH_MANNER_GROUP_STATE
	spans = list(SPAN_TREMBLE)
	has_filter = TRUE
	shows_in_signs = TRUE

/datum/speech_manner/nervous/distort_word(list/units, forced, last_word)
	if(chance(30, forced))
		units = speech_manner_stammer(units, prob(25) ? 2 : 1)
	return units

/datum/speech_manner/panting
	id = "panting"
	name = "Запыхавшись"
	desc = "Сбитое дыхание: слова рвутся многоточиями."
	group = SPEECH_MANNER_GROUP_STATE
	spans = list(SPAN_PANT)
	has_filter = TRUE

/datum/speech_manner/panting/distort_word(list/units, forced, last_word)
	if(prob(15))
		units = speech_manner_break_word(units)
	if(chance(35, forced))
		units = speech_manner_trail(units)
	return units

/datum/speech_manner/gasping
	id = "gasping"
	name = "Задыхаясь"
	desc = "Не хватает воздуха: короткие обрывки и кашель."
	group = SPEECH_MANNER_GROUP_STATE
	spans = list(SPAN_GASP)
	has_filter = TRUE

/datum/speech_manner/gasping/distort_word(list/units, forced, last_word)
	if(chance(30, forced))
		units = speech_manner_trail(units)
		if(!last_word && prob(35))
			units = units + " кх..."
	return units

/datum/speech_manner/shivering
	id = "shivering"
	name = "Дрожа от холода"
	desc = "Зуб на зуб не попадает: лёгкое заикание."
	group = SPEECH_MANNER_GROUP_STATE
	spans = list(SPAN_SHIVER)
	has_filter = TRUE
	shows_in_signs = TRUE

/datum/speech_manner/shivering/distort_word(list/units, forced, last_word)
	if(chance(15, forced))
		units = speech_manner_stammer(units)
	return units

/datum/speech_manner/sleepy
	id = "sleepy"
	name = "Сонно"
	desc = "Протяжно и медленно, с паузами, иногда зеваете."
	group = SPEECH_MANNER_GROUP_STATE
	spans = list(SPAN_SLEEPY)
	has_filter = TRUE
	shows_in_signs = TRUE
	emote_key = "yawn"

/datum/speech_manner/sleepy/distort_word(list/units, forced, last_word)
	if(chance(25, forced))
		units = speech_manner_stretch(units, pick_last = TRUE)
	if(prob(15))
		units = speech_manner_trail(units)
	return units

/datum/speech_manner/pained
	id = "pained"
	name = "Сквозь боль"
	desc = "Сквозь стиснутые зубы: обрывы и стоны."
	group = SPEECH_MANNER_GROUP_STATE
	spans = list(SPAN_PAINED)
	has_filter = TRUE
	shows_in_signs = TRUE

/datum/speech_manner/pained/distort_word(list/units, forced, last_word)
	if(chance(25, forced))
		units = speech_manner_trail(units)
		if(!last_word && prob(40))
			units = units + " [pick("ах...", "ох...", "м-м...")]"
	return units

/datum/speech_manner/sultry
	id = "sultry"
	name = "Томно"
	desc = "Медленно и с придыханием."
	spans = list(SPAN_SULTRY)
	shows_in_signs = TRUE

/datum/speech_manner/angry
	id = "angry"
	name = "Злобно"
	desc = "Сквозь зубы, с угрозой."
	spans = list(SPAN_ANGRY)
	shows_in_signs = TRUE

/datum/speech_manner/sad
	id = "sad"
	name = "Грустно"
	desc = "Тихо и устало, будто вот-вот сорвётся голос."
	spans = list(SPAN_SAD)
	shows_in_signs = TRUE

/datum/speech_manner/cold
	id = "cold"
	name = "Холодно"
	desc = "Ровно и надменно, без капли тепла."
	spans = list(SPAN_COLD)
	shows_in_signs = TRUE

/datum/speech_manner/cheerful
	id = "cheerful"
	name = "Весело"
	desc = "Бодро, с улыбкой в голосе."
	spans = list(SPAN_CHEERFUL)
	shows_in_signs = TRUE

/datum/speech_manner/eerie
	id = "eerie"
	name = "Зловеще"
	desc = "Тихо и жутко, так что мурашки по коже."
	spans = list(SPAN_EERIE)
	shows_in_signs = TRUE

/datum/speech_manner/muffled
	id = "muffled"
	name = "Приглушённо"
	desc = "Будто через ткань или ладонь."
	group = SPEECH_MANNER_GROUP_VOICE
	spans = list(SPAN_MUFFLED)

/datum/speech_manner/hoarse
	id = "hoarse"
	name = "Хрипло"
	desc = "Сорванный, сиплый голос."
	group = SPEECH_MANNER_GROUP_VOICE
	spans = list(SPAN_HOARSE)

/datum/speech_manner/monotone
	id = "monotone"
	name = "Монотонно"
	desc = "Без интонаций, будто читает машина."
	group = SPEECH_MANNER_GROUP_VOICE
	spans = list(SPAN_MONOTONE)

/datum/speech_manner/lisp
	id = "lisp"
	name = "Шепеляво"
	desc = "Свистящие звуки выходят шипящими: «шпашибо»."
	group = SPEECH_MANNER_GROUP_VOICE
	has_filter = TRUE
	/// Буква и её замена под тем же номером.
	var/lisped_letters = "сСзЗцЦшШsSzZ"
	var/static/list/lisp_replacements = list("ш", "Ш", "ж", "Ж", "ч", "Ч", "щ", "Щ", "th", "Th", "th", "Th")

/datum/speech_manner/lisp/distort_word(list/units, forced, last_word)
	var/list/result = units.Copy()
	var/caps = speech_manner_is_caps(units)
	for(var/index in 1 to length(result))
		if(length_char(result[index]) != 1)
			continue
		var/position = findtextEx_char(lisped_letters, result[index])
		if(position)
			result[index] = caps ? uppertext(lisp_replacements[position]) : lisp_replacements[position]
	return result

/mob/living
	var/datum/speech_manner/speech_manner
	/// Искажать ли слова манерой, у которой есть фильтр.
	var/speech_manner_distort = TRUE
	/// Манера снимается после первой сказанной реплики.
	var/speech_manner_once = FALSE
	/// Игрок, выбравший манеру: в теле у другого игрока она снимается.
	var/speech_manner_ckey
	COOLDOWN_DECLARE(speech_manner_emote_cooldown)

/mob/living/proc/set_speech_manner(datum/speech_manner/manner, silent = FALSE)
	speech_manner = manner
	speech_manner_ckey = manner ? ckey : null
	update_speech_manner_alert()
	if(!silent)
		if(!manner)
			to_chat(src, span_notice("Вы снова говорите как обычно."))
		else if(speech_manner_once)
			to_chat(src, span_notice("Следующую реплику вы скажете так: [speech_manner_lowercase_first(manner.name)]."))
		else
			to_chat(src, span_notice("Теперь вы говорите так: [speech_manner_lowercase_first(manner.name)]."))
	var/datum/tgui/ui = SStgui.get_open_ui(src, GLOB.speech_manner_panel)
	ui?.send_update()

// Повторное нажатие на панели эмоций или горячей клавиши возвращает обычную речь.
/mob/living/proc/toggle_speech_manner(datum/speech_manner/manner)
	set_speech_manner(speech_manner == manner ? null : manner)

/mob/living/proc/drop_speech_manner()
	if(speech_manner)
		set_speech_manner(null, silent = TRUE)

/mob/living/proc/update_speech_manner_alert()
	if(!speech_manner)
		clear_alert(ALERT_SPEECH_MANNER)
		return
	var/atom/movable/screen/alert/speech_manner/alert = throw_alert(ALERT_SPEECH_MANNER, /atom/movable/screen/alert/speech_manner)
	alert?.show_manner(speech_manner, speech_manner_once)

/// Манера - отыгрыш игрока, а не свойство тела: другой игрок в теле говорит как обычно. Возврат хозяина из призрака её не снимает.
/mob/living/proc/check_speech_manner_owner(player_ckey = ckey)
	if(!speech_manner || player_ckey == speech_manner_ckey)
		return FALSE
	to_chat(src, span_notice("У этого тела была манера речи «[speech_manner.name]» - она снята, вы говорите как обычно."))
	drop_speech_manner()
	return TRUE

/**
 * Искажение слов манерой для реплики из say(). Глагол перед первой * (`глагол*текст`) не трогается.
 * Если искажение само собрало слово из IC-фильтра, реплика остаётся как была.
 */
/mob/living/proc/apply_speech_manner(message, datum/language/speaking)
	if(!speech_manner?.has_filter || !speech_manner_distort || !length(message) || message[1] == "!")
		return message
	if(speaking && initial(speaking.visual_language))
		return message
	var/verb_end = findtext(message, "*")
	var/said = verb_end ? copytext(message, verb_end + 1) : message
	var/distorted = speech_manner.distort(said)
	if(CHAT_FILTER_CHECK(distorted) && !CHAT_FILTER_CHECK(said))
		return message
	return verb_end ? copytext(message, 1, verb_end + 1) + distorted : distorted

/// Вызывается say() после реплики в манере: эмоут манеры следом и снятие «одной реплики».
/mob/living/proc/speech_manner_spoken()
	var/datum/speech_manner/manner = speech_manner
	if(!manner)
		return
	if(manner.emote_key && COOLDOWN_FINISHED(src, speech_manner_emote_cooldown) && prob(SPEECH_MANNER_EMOTE_CHANCE))
		COOLDOWN_START(src, speech_manner_emote_cooldown, SPEECH_MANNER_EMOTE_COOLDOWN)
		addtimer(CALLBACK(src, PROC_REF(speech_manner_emote), manner.emote_key), SPEECH_MANNER_EMOTE_DELAY)
	if(speech_manner_once)
		set_speech_manner(null, silent = TRUE)

/mob/living/proc/speech_manner_emote(emote_key)
	if(stat != CONSCIOUS || IsUnconscious() || IsSleeping() || is_muzzled())
		return FALSE
	return emote(emote_key)

/atom/movable/screen/alert/speech_manner
	name = "Манера речи"
	desc = "Нажмите, чтобы сменить манеру речи."
	icon_state = "template"
	clickable_glow = TRUE
	low_priority = TRUE

/atom/movable/screen/alert/speech_manner/Initialize(mapload, datum/hud/hud_owner)
	. = ..()
	update_appearance(UPDATE_OVERLAYS)

/atom/movable/screen/alert/speech_manner/update_overlays()
	. = ..()
	// Пузырь с многоточием из talk.dmi 64x64 - в середину рамки 32x32.
	var/mutable_appearance/bubble = mutable_appearance(SPEECH_BUBBLE_ICON, "hR0")
	bubble.pixel_x = SPEECH_MANNER_ALERT_BUBBLE_SHIFT
	bubble.pixel_y = SPEECH_MANNER_ALERT_BUBBLE_SHIFT
	. += bubble

/atom/movable/screen/alert/speech_manner/proc/show_manner(datum/speech_manner/manner, once)
	name = "Манера речи: [speech_manner_lowercase_first(manner.name)]"
	desc = "[manner.desc][once ? " Снимется после следующей реплики." : ""] Нажмите, чтобы сменить манеру."

/atom/movable/screen/alert/speech_manner/Click(location, control, params)
	. = ..()
	if(!.)
		return
	GLOB.speech_manner_panel.ui_interact(owner)

/mob/living/verb/speech_manner_menu()
	set name = "Манера речи"
	set category = "IC"
	set desc = "Говорить пьяно, сонно, злобно и не только - для отыгрыша, без игрового состояния."
	GLOB.speech_manner_panel.ui_interact(src)

GLOBAL_DATUM_INIT(speech_manner_panel, /datum/speech_manner_panel, new)

/// Окно выбора манеры речи; одно на всех, данные берутся из моба, открывшего окно.
/datum/speech_manner_panel

/datum/speech_manner_panel/ui_state(mob/user)
	return GLOB.always_state

/datum/speech_manner_panel/ui_interact(mob/user, datum/tgui/ui)
	if(!isliving(user))
		return
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "SpeechManner")
		ui.open()

/datum/speech_manner_panel/ui_static_data(mob/user)
	var/list/manners = list()
	for(var/id in GLOB.speech_manners)
		var/datum/speech_manner/manner = GLOB.speech_manners[id]
		manners += list(list(
			"id" = manner.id,
			"name" = manner.name,
			"desc" = manner.desc,
			"group" = manner.group,
			"has_filter" = manner.has_filter,
			"has_spans" = length(manner.spans) > 0,
			"shows_in_signs" = manner.shows_in_signs,
			"example" = manner.example,
			"example_distorted" = manner.distort(manner.example),
		))
	return list(
		"manners" = manners,
		"groups" = list(SPEECH_MANNER_GROUP_STATE, SPEECH_MANNER_GROUP_MOOD, SPEECH_MANNER_GROUP_VOICE),
	)

/datum/speech_manner_panel/ui_data(mob/user)
	var/mob/living/speaker = user
	if(!istype(speaker))
		return list()
	return list(
		"selected" = speaker.speech_manner?.id,
		"distort" = speaker.speech_manner_distort,
		"once" = speaker.speech_manner_once,
	)

/datum/speech_manner_panel/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/living/speaker = ui.user
	if(!istype(speaker))
		return
	switch(action)
		if("select")
			var/id = params["id"]
			if(!istext(id))
				return
			var/datum/speech_manner/manner = GLOB.speech_manners[id]
			if(!manner)
				return
			speaker.set_speech_manner(manner)
			return TRUE
		if("clear")
			speaker.set_speech_manner(null)
			return TRUE
		if("toggle_distort")
			speaker.speech_manner_distort = !speaker.speech_manner_distort
			to_chat(speaker, span_notice((speaker.speech_manner_distort ? "Манера снова искажает слова." : "Манера больше не искажает слова - только оформление.")))
			return TRUE
		if("toggle_once")
			speaker.speech_manner_once = !speaker.speech_manner_once
			speaker.update_speech_manner_alert()
			to_chat(speaker, span_notice((speaker.speech_manner_once ? "Манера снимется после следующей реплики." : "Манера останется, пока не смените её.")))
			return TRUE

#undef SPEECH_MANNER_GROUP_STATE
#undef SPEECH_MANNER_GROUP_MOOD
#undef SPEECH_MANNER_GROUP_VOICE
#undef SPEECH_MANNER_EMOTE_CHANCE
#undef SPEECH_MANNER_EMOTE_COOLDOWN
#undef SPEECH_MANNER_EMOTE_DELAY
#undef ALERT_SPEECH_MANNER
#undef SPEECH_MANNER_ALERT_BUBBLE_SHIFT
