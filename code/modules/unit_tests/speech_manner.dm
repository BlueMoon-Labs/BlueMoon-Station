/// Каждая манера зарегистрирована под своим id и что-то делает с речью.
/datum/unit_test/speech_manner_registry

/datum/unit_test/speech_manner_registry/Run()
	var/list/registered_types = list()
	for(var/id in GLOB.speech_manners)
		var/datum/speech_manner/manner = GLOB.speech_manners[id]
		TEST_ASSERT_EQUAL(manner.id, id, "Манера [manner.type] лежит под чужим id.")
		TEST_ASSERT(length(manner.name) && length(manner.desc), "У манеры [id] нет названия или описания.")
		TEST_ASSERT(length(manner.spans) || manner.has_filter, "Манера [id] ничего не меняет.")
		registered_types += manner.type
	for(var/manner_type in subtypesof(/datum/speech_manner))
		TEST_ASSERT(manner_type in registered_types, "[manner_type] нет в окне манер.")

/// Спаны манеры доходят до речи рядом и до рации, без дублей с настоящим состоянием; одна реплика снимает манеру.
/datum/unit_test/speech_manner_say_spans
	var/list/last_spans

/datum/unit_test/speech_manner_say_spans/Run()
	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	RegisterSignal(speaker, COMSIG_LIVING_SEND_SPEECH, PROC_REF(record_speech))

	speaker.set_speech_manner(GLOB.speech_manners["angry"], silent = TRUE)
	speaker.say("Пошли вон.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT(SPAN_ANGRY in last_spans, "Злобная манера в речи: [json_encode(last_spans)]")

	var/obj/item/radio/headset/speech_manner_probe/headset = allocate(/obj/item/radio/headset/speech_manner_probe)
	TEST_ASSERT(speaker.equip_to_slot_if_possible(headset, ITEM_SLOT_EARS_LEFT), "Гарнитура надевается.")
	speaker.say(";Пошли вон.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT(SPAN_ANGRY in headset.sent_spans, "Злобная манера по рации: [json_encode(headset.sent_spans)]")

	speaker.set_speech_manner(GLOB.speech_manners["drunk"], silent = TRUE)
	speaker.drunkenness = SPEECH_FX_DRUNK_MIN
	speaker.say("Ещё по одной.", language = /datum/language/common, ignore_spam = TRUE)
	var/drunk_count = 0
	for(var/span in last_spans)
		if(span == SPAN_DRUNK)
			drunk_count++
	TEST_ASSERT_EQUAL(drunk_count, 1, "Манера и настоящее опьянение дают один спан: [json_encode(last_spans)]")
	speaker.drunkenness = 0

	speaker.speech_manner_once = TRUE
	speaker.set_speech_manner(GLOB.speech_manners["sad"], silent = TRUE)
	speaker.say("Всё пропало.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT(SPAN_SAD in last_spans, "Манера на одну реплику работает: [json_encode(last_spans)]")
	TEST_ASSERT_NULL(speaker.speech_manner, "После реплики манера на одну реплику снята.")
	speaker.say("Всё пропало.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT(!(SPAN_SAD in last_spans), "Вторая реплика обычная: [json_encode(last_spans)]")
	speaker.speech_manner_once = FALSE

	speaker.set_speech_manner(GLOB.speech_manners["hoarse"], silent = TRUE)
	speaker.say("Тихо.", language = /datum/language/signlanguage, ignore_spam = TRUE)
	TEST_ASSERT_NOTNULL(last_spans, "Жесты показываются.")
	TEST_ASSERT(!(SPAN_HOARSE in last_spans), "Хрипа в жестах нет: [json_encode(last_spans)]")
	speaker.set_speech_manner(GLOB.speech_manners["nervous"], silent = TRUE)
	speaker.say("Тихо.", language = /datum/language/signlanguage, ignore_spam = TRUE)
	TEST_ASSERT(SPAN_TREMBLE in last_spans, "Дрожь рук в жестах видна: [json_encode(last_spans)]")
	for(var/id in list("drunk", "sleepy", "pained"))
		var/datum/speech_manner/manner = GLOB.speech_manners[id]
		speaker.set_speech_manner(manner, silent = TRUE)
		speaker.say("Тихо.", language = /datum/language/signlanguage, ignore_spam = TRUE)
		TEST_ASSERT(manner.spans[1] in last_spans, "Манера [id] не видна в жестах, хотя настоящее состояние видно: [json_encode(last_spans)]")
	UnregisterSignal(speaker, COMSIG_LIVING_SEND_SPEECH)

/datum/unit_test/speech_manner_say_spans/proc/record_speech(datum/source, message, message_range, obj/source_obj, bubble_type, list/spans, datum/language/message_language, message_mode)
	SIGNAL_HANDLER
	last_spans = spans?.Copy()

/obj/item/radio/headset/speech_manner_probe
	var/list/sent_spans

/obj/item/radio/headset/speech_manner_probe/talk_into_impl(atom/movable/M, message, channel, list/spans, datum/language/language)
	sent_spans = spans?.Copy()

/// Фильтры манер искажают кириллицу и латиницу, но не трогают сущности, эмфазис, ссылки и служебные символы речи.
/datum/unit_test/speech_manner_filters

/datum/unit_test/speech_manner_filters/Run()
	var/link = "https://example.com/sas"
	var/message = "Слушай, &#39;сейчас&#39; +станция+ _всё_ |спокойно| [link] &quot;правда&quot;"
	for(var/id in GLOB.speech_manners)
		var/datum/speech_manner/manner = GLOB.speech_manners[id]
		if(!manner.has_filter)
			TEST_ASSERT_EQUAL(manner.distort(message), message, "Манера [id] без фильтра меняет текст.")
			continue
		for(var/attempt in 1 to 20)
			var/result = manner.distort(message)
			TEST_ASSERT(result != message, "[id]: реплика прошла без искажения.")
			for(var/kept in list("&#39;", "&quot;", "+", "_", "|"))
				TEST_ASSERT_EQUAL(count_text(result, kept), count_text(message, kept), "[id]: сломано '[kept]' в [result]")
			TEST_ASSERT(findtext(result, link), "[id]: сломана ссылка в [result]")
			TEST_ASSERT(!findtext(result, "*") && copytext(result, 1, 2) != "!", "[id]: служебный символ речи в [result]")

	var/datum/speech_manner/lisp = GLOB.speech_manners["lisp"]
	TEST_ASSERT_EQUAL(lisp.distort("Спасибо, сэр"), "Шпашибо, шэр", "Шепелявость на кириллице.")
	TEST_ASSERT_EQUAL(lisp.distort("Yes, sir"), "Yeth, thir", "Шепелявость на латинице.")
	var/datum/speech_manner/nervous = GLOB.speech_manners["nervous"]
	var/stammered = nervous.distort("Привет")
	TEST_ASSERT(stammered == "П-привет" || stammered == "П-п-привет", "Заикание на кириллице: [stammered]")
	stammered = nervous.distort("hello")
	TEST_ASSERT(stammered == "h-hello" || stammered == "h-h-hello", "Заикание на латинице: [stammered]")
	var/datum/speech_manner/drunk = GLOB.speech_manners["drunk"]
	TEST_ASSERT(length_char(drunk.distort("да")) > length_char("да"), "Пьяная речь тянет кириллические гласные.")

/datum/unit_test/speech_manner_filters/proc/count_text(text, needle)
	. = 0
	var/position = findtext(text, needle)
	while(position)
		.++
		position = findtext(text, needle, position + length(needle))

/// Манера искажает только реплику из say(): treat_message (объявления, консоли, квирки) её не знает; жесты, выключатель и глагол перед *.
/datum/unit_test/speech_manner_treat_message

/datum/unit_test/speech_manner_treat_message/Run()
	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/plain = speaker.treat_message("сыр и колбаса", /datum/language/common)
	speaker.set_speech_manner(GLOB.speech_manners["lisp"], silent = TRUE)
	TEST_ASSERT_EQUAL(speaker.treat_message("сыр и колбаса", /datum/language/common), plain, "Объявление с консоли шепелявит.")
	TEST_ASSERT_EQUAL(speaker.apply_speech_manner("сыр и колбаса", /datum/language/common), "шыр и колбаша", "Манера искажает реплику.")
	TEST_ASSERT_EQUAL(speaker.apply_speech_manner("сыр и колбаса", /datum/language/signlanguage), "сыр и колбаса", "Жесты не шепелявят.")
	TEST_ASSERT_EQUAL(speaker.apply_speech_manner("сказал*сыр и колбаса", /datum/language/common), "сказал*шыр и колбаша", "Свой глагол перед * искажён.")
	speaker.speech_manner_distort = FALSE
	TEST_ASSERT_EQUAL(speaker.apply_speech_manner("сыр и колбаса", /datum/language/common), "сыр и колбаса", "Без искажения слова не меняются.")

/// Искажение не собирает из разрешённых слов слово из IC-фильтра.
/datum/unit_test/speech_manner_ic_filter
	var/list/previous_filter

/datum/unit_test/speech_manner_ic_filter/Run()
	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	speaker.set_speech_manner(GLOB.speech_manners["lisp"], silent = TRUE)
	previous_filter = config.ic_filter_regex
	config.ic_filter_regex = list("шыр")
	var/result = speaker.apply_speech_manner("сыр и колбаса", /datum/language/common)
	config.ic_filter_regex = previous_filter
	previous_filter = null
	TEST_ASSERT_EQUAL(result, "сыр и колбаса", "Искажение собрало слово из IC-фильтра.")

/datum/unit_test/speech_manner_ic_filter/Destroy()
	if(previous_filter)
		config.ic_filter_regex = previous_filter
	return ..()

/// Принудительная речь манеру не получает и «одну реплику» не тратит.
/datum/unit_test/speech_manner_forced_speech
	var/last_message
	var/list/last_spans

/datum/unit_test/speech_manner_forced_speech/Run()
	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	RegisterSignal(speaker, COMSIG_LIVING_SEND_SPEECH, PROC_REF(record_speech))

	speaker.set_speech_manner(GLOB.speech_manners["lisp"], silent = TRUE)
	speaker.say("сыр", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT(findtext(last_message, "Шыр"), "Обычная реплика шепелявит: [last_message]")
	speaker.say("сыр", language = /datum/language/common, ignore_spam = TRUE, forced = "test")
	TEST_ASSERT(findtext(last_message, "Сыр"), "Принудительная речь шепелявит: [last_message]")

	speaker.speech_manner_once = TRUE
	speaker.set_speech_manner(GLOB.speech_manners["sad"], silent = TRUE)
	speaker.say("Всё пропало.", language = /datum/language/common, ignore_spam = TRUE, forced = "test")
	TEST_ASSERT(!(SPAN_SAD in last_spans), "Принудительная речь получила манеру: [json_encode(last_spans)]")
	TEST_ASSERT(speaker.speech_manner == GLOB.speech_manners["sad"], "Принудительная речь потратила одну реплику.")
	TEST_ASSERT_NOTNULL(speech_manner_alert_of(speaker), "Нет значка активной манеры.")
	speaker.say("Всё пропало.", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT(SPAN_SAD in last_spans, "Своя реплика без манеры: [json_encode(last_spans)]")
	TEST_ASSERT_NULL(speaker.speech_manner, "Одна реплика не снялась.")
	TEST_ASSERT_NULL(speech_manner_alert_of(speaker), "Значок манеры остался после одной реплики.")
	UnregisterSignal(speaker, COMSIG_LIVING_SEND_SPEECH)

/datum/unit_test/speech_manner_forced_speech/proc/record_speech(datum/source, message, message_range, obj/source_obj, bubble_type, list/spans, datum/language/message_language, message_mode)
	SIGNAL_HANDLER
	last_message = message
	last_spans = spans?.Copy()

/// Реплика-глагол с ! манеру не тратит.
/datum/unit_test/speech_manner_custom_say

/datum/unit_test/speech_manner_custom_say/Run()
	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	speaker.speech_manner_once = TRUE
	speaker.set_speech_manner(GLOB.speech_manners["sad"], silent = TRUE)
	speaker.say("!вздыхает", language = /datum/language/common, ignore_spam = TRUE)
	TEST_ASSERT(speaker.speech_manner == GLOB.speech_manners["sad"], "Реплика с ! потратила одну реплику.")

/// Манера - отыгрыш игрока: при переносе разума её нет ни на новом теле, ни на покинутом.
/datum/unit_test/speech_manner_mind_transfer

/datum/unit_test/speech_manner_mind_transfer/Run()
	var/mob/living/carbon/human/old_body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/mob/living/carbon/human/new_body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	old_body.mind_initialize()
	old_body.set_speech_manner(GLOB.speech_manners["angry"], silent = TRUE)
	new_body.ckey = "unit_test_manner_previous"
	new_body.set_speech_manner(GLOB.speech_manners["drunk"], silent = TRUE)
	new_body.key = null
	old_body.mind.transfer_to(new_body)
	TEST_ASSERT(new_body.mind && !old_body.mind, "Разум не перенёсся.")
	TEST_ASSERT_NULL(new_body.speech_manner, "Новый хозяин тела получил чужую манеру.")
	TEST_ASSERT_NULL(old_body.speech_manner, "Манера осталась на покинутом теле.")
	TEST_ASSERT_NULL(speech_manner_alert_of(new_body), "Значок чужой манеры остался.")

/// Многоточие не конец предложения; капс и эмоуты манер.
/datum/unit_test/speech_manner_text_details

/datum/unit_test/speech_manner_text_details/Run()
	TEST_ASSERT_EQUAL(auto_capitalize("пере...дать"), "Пере...дать", "Многоточие внутри слова.")
	TEST_ASSERT_EQUAL(auto_capitalize("слушай... сейчас..."), "Слушай... сейчас...", "Многоточие между словами.")
	TEST_ASSERT_EQUAL(auto_capitalize("да. нет"), "Да. Нет", "После точки заглавная.")
	var/datum/speech_manner/lisp_link = GLOB.speech_manners["lisp"]
	TEST_ASSERT_EQUAL(lisp_link.distort("(www.station.com) сэр"), "(www.station.com) шэр", "Адрес в скобках не искажается.")
	TEST_ASSERT_EQUAL(lisp_link.distort("&quot;www.station.com&quot; сэр"), "&quot;www.station.com&quot; шэр", "Адрес в кавычках не искажается.")

	var/datum/speech_manner/lisp = GLOB.speech_manners["lisp"]
	TEST_ASSERT_EQUAL(lisp.distort("YES SIR"), "YETH THIR", "Шепелявость капсом.")
	for(var/attempt in 1 to 10)
		var/list/stretched = speech_manner_stretch(speech_manner_words("ТРЕВОГА")[1])
		TEST_ASSERT(speech_manner_is_caps(stretched), "Растянутое слово капсом: [jointext(stretched, "")]")
	var/datum/speech_manner/sleepy = GLOB.speech_manners["sleepy"]
	for(var/attempt in 1 to 50)
		TEST_ASSERT(!findtext(sleepy.distort("ну и что теперь делать будем все вместе"), "("), "Зевок попал в текст реплики.")

	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	TEST_ASSERT(speaker.speech_manner_emote(sleepy.emote_key), "Сонная манера не зевает.")
	speaker.Unconscious(10 SECONDS)
	TEST_ASSERT(!speaker.speech_manner_emote(sleepy.emote_key), "Зевок без сознания.")

	TEST_ASSERT(uppertext("ёж") == "ЁЖ" && lowertext("ЁЖ") == "ёж", "Регистр кириллицы, на который опираются фильтры манер.")

/proc/speech_manner_alert_of(mob/living/speaker)
	for(var/category in speaker.alerts)
		if(istype(speaker.alerts[category], /atom/movable/screen/alert/speech_manner))
			return speaker.alerts[category]

/// Окно манер принимает только существующие манеры и переключает настройки.
/datum/unit_test/speech_manner_panel

/datum/unit_test/speech_manner_panel/Run()
	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/datum/speech_manner_panel/panel = GLOB.speech_manner_panel
	var/datum/tgui/ui = new(speaker, panel, "SpeechManner")
	ui.process_status()

	TEST_ASSERT(!panel.ui_act("select", list("id" = "nonexistent"), ui, ui.state), "Несуществующая манера принята.")
	TEST_ASSERT(!panel.ui_act("select", list("id" = 5), ui, ui.state), "Числовой id принят.")
	TEST_ASSERT_NULL(speaker.speech_manner, "Манера выбралась по плохому id.")
	TEST_ASSERT(panel.ui_act("select", list("id" = "sleepy"), ui, ui.state), "Манера не выбирается.")
	TEST_ASSERT(speaker.speech_manner == GLOB.speech_manners["sleepy"], "Выбрана не та манера.")
	var/atom/movable/screen/alert/speech_manner/alert = speech_manner_alert_of(speaker)
	TEST_ASSERT(alert && findtext(alert.name, "сонно"), "Значок не называет манеру: [alert?.name]")
	var/list/data = panel.ui_data(speaker)
	TEST_ASSERT_EQUAL(data["selected"], "sleepy", "Окно не видит выбранную манеру.")
	panel.ui_act("toggle_distort", list(), ui, ui.state)
	TEST_ASSERT(!speaker.speech_manner_distort, "Искажение не выключается.")
	panel.ui_act("toggle_once", list(), ui, ui.state)
	TEST_ASSERT(speaker.speech_manner_once, "Режим одной реплики не включается.")
	panel.ui_act("clear", list(), ui, ui.state)
	TEST_ASSERT_NULL(speaker.speech_manner, "Обычная речь не возвращается.")
	TEST_ASSERT_NULL(speech_manner_alert_of(speaker), "Значок манеры не снялся.")
	var/list/static_data = panel.ui_static_data(speaker)
	var/list/shown = static_data["manners"]
	TEST_ASSERT_EQUAL(length(shown), length(GLOB.speech_manners), "Окно показывает не все манеры.")
	qdel(ui)

/// Усталость, боль и сонливость видны в речи с порогов и не раньше.
/datum/unit_test/speech_fx_new_states

/datum/unit_test/speech_fx_new_states/Run()
	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)

	speaker.setStaminaLoss(SPEECH_FX_STAMINA_MIN - 5)
	TEST_ASSERT(!(SPAN_PANT in speaker.get_speech_fx_spans()), "Лёгкая усталость не сбивает речь.")
	speaker.setStaminaLoss(SPEECH_FX_STAMINA_MIN + 5)
	TEST_ASSERT(SPAN_PANT in speaker.get_speech_fx_spans(), "Сильная усталость сбивает речь.")
	TEST_ASSERT(!(SPAN_PANT in speaker.get_speech_fx_spans(/datum/language/signlanguage)), "Одышка не мешает жестам.")
	ADD_TRAIT(speaker, TRAIT_NOBREATH, TRAIT_GENERIC)
	TEST_ASSERT(!(SPAN_PANT in speaker.get_speech_fx_spans()), "Одышка у того, кто не дышит.")
	REMOVE_TRAIT(speaker, TRAIT_NOBREATH, TRAIT_GENERIC)
	speaker.setStaminaLoss(0)

	speaker.apply_damage(SPEECH_FX_PAIN_MIN - 1, BRUTE, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
	TEST_ASSERT(!(SPAN_PAINED in speaker.get_speech_fx_spans()), "Лёгкие раны не мешают говорить.")
	speaker.apply_damage(1, BRUTE, BODY_ZONE_CHEST, wound_bonus = CANT_WOUND)
	TEST_ASSERT_EQUAL(round(speaker.getBruteLoss()), SPEECH_FX_PAIN_MIN, "Урон дошёл целиком.")
	TEST_ASSERT(SPAN_PAINED in speaker.get_speech_fx_spans(), "Тяжёлые раны слышны в речи.")
	ADD_TRAIT(speaker, TRAIT_PAINKILLER, TRAIT_GENERIC)
	TEST_ASSERT(!(SPAN_PAINED in speaker.get_speech_fx_spans()), "Под обезболивающим боли в речи нет.")
	REMOVE_TRAIT(speaker, TRAIT_PAINKILLER, TRAIT_GENERIC)
	ADD_TRAIT(speaker, TRAIT_ROBOTIC_ORGANISM, TRAIT_GENERIC)
	TEST_ASSERT(!(SPAN_PAINED in speaker.get_speech_fx_spans()), "Синтетику не больно.")
	REMOVE_TRAIT(speaker, TRAIT_ROBOTIC_ORGANISM, TRAIT_GENERIC)
	speaker.fully_heal()

	speaker.drowsyness = SPEECH_FX_DROWSY_MIN - 1
	TEST_ASSERT(!(SPAN_SLEEPY in speaker.get_speech_fx_spans()), "Лёгкая сонливость не слышна.")
	speaker.drowsyness = SPEECH_FX_DROWSY_MIN
	TEST_ASSERT(SPAN_SLEEPY in speaker.get_speech_fx_spans(), "Сонливость слышна в речи.")
	speaker.drowsyness = 0

/// Манера - отыгрыш игрока: призрак и возврат в тело её не снимают.
/datum/unit_test/speech_manner_owner

/datum/unit_test/speech_manner_owner/Run()
	var/mob/living/carbon/human/body = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	body.ckey = "unit_test_manner_owner"
	var/datum/speech_manner/sad = GLOB.speech_manners["sad"]
	body.set_speech_manner(sad, silent = TRUE)
	var/mob/dead/observer/ghost = body.ghostize(TRUE)
	TEST_ASSERT_NOTNULL(ghost, "Тело с ключом уходит в призрака.")
	ghost.transfer_ckey(body, FALSE)
	qdel(ghost)
	TEST_ASSERT(!body.check_speech_manner_owner() && body.speech_manner == sad, "Возврат из призрака снял манеру.")
	body.ckey = "unit_test_manner_stranger"
	TEST_ASSERT(body.check_speech_manner_owner() && !body.speech_manner, "Чужой игрок в теле говорит в манере хозяина.")
	body.key = null

/// Значок манеры встаёт после настоящих предупреждений и не занимает их слот.
/datum/unit_test/speech_manner_alert_order

/datum/unit_test/speech_manner_alert_order/Run()
	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	speaker.set_speech_manner(GLOB.speech_manners["sad"], silent = TRUE)
	var/atom/movable/screen/alert/oxygen = speaker.throw_alert("unit_test_oxygen", /atom/movable/screen/alert/not_enough_oxy)
	var/list/ordered = speaker.get_alerts_in_order()
	var/manner_slot = 0
	for(var/index in 1 to length(ordered))
		if(istype(ordered[index], /atom/movable/screen/alert/speech_manner))
			manner_slot = index
	TEST_ASSERT(manner_slot && ordered.Find(oxygen) < manner_slot, "Значок манеры встал раньше настоящего предупреждения.")
	TEST_ASSERT_EQUAL(manner_slot, length(ordered), "Значок манеры не последний.")
	speaker.clear_alert("unit_test_oxygen")
	ordered = null
	oxygen = null

/// Реплика с ! - свой глагол без речи: манера её не искажает.
/datum/unit_test/speech_manner_custom_say_text

/datum/unit_test/speech_manner_custom_say_text/Run()
	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	speaker.set_speech_manner(GLOB.speech_manners["lisp"], silent = TRUE)
	TEST_ASSERT_EQUAL(speaker.apply_speech_manner("!сыр и колбаса", /datum/language/common), "!сыр и колбаса", "Манера исказила реплику с !.")
