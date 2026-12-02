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

/// Фильтр манеры стоит там же, где настоящие искажения речи: слова, жесты и выключатель «Искажать слова».
/datum/unit_test/speech_manner_treat_message

/datum/unit_test/speech_manner_treat_message/Run()
	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human, run_loc_floor_bottom_left)
	var/plain = speaker.treat_message("сыр и колбаса", /datum/language/common)
	speaker.set_speech_manner(GLOB.speech_manners["lisp"], silent = TRUE)
	TEST_ASSERT_EQUAL(speaker.treat_message("сыр и колбаса", /datum/language/common), capitalize("шыр и колбаша"), "Манера искажает реплику.")
	TEST_ASSERT_EQUAL(speaker.treat_message("сыр и колбаса", /datum/language/signlanguage), plain, "Жесты не шепелявят.")
	speaker.speech_manner_distort = FALSE
	TEST_ASSERT_EQUAL(speaker.treat_message("сыр и колбаса", /datum/language/common), plain, "Без искажения слова не меняются.")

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
	var/list/data = panel.ui_data(speaker)
	TEST_ASSERT_EQUAL(data["selected"], "sleepy", "Окно не видит выбранную манеру.")
	panel.ui_act("toggle_distort", list(), ui, ui.state)
	TEST_ASSERT(!speaker.speech_manner_distort, "Искажение не выключается.")
	panel.ui_act("toggle_once", list(), ui, ui.state)
	TEST_ASSERT(speaker.speech_manner_once, "Режим одной реплики не включается.")
	panel.ui_act("clear", list(), ui, ui.state)
	TEST_ASSERT_NULL(speaker.speech_manner, "Обычная речь не возвращается.")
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
	speaker.setStaminaLoss(0)

	speaker.apply_damage(SPEECH_FX_PAIN_MIN - 1, BRUTE, BODY_ZONE_CHEST)
	TEST_ASSERT(!(SPAN_PAINED in speaker.get_speech_fx_spans()), "Лёгкие раны не мешают говорить.")
	speaker.apply_damage(1, BRUTE, BODY_ZONE_CHEST)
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
