/// Реплика без клиента: образ есть, а New() с проверкой клиента пропущен.
/datum/chatmessage/fx_probe

/datum/chatmessage/fx_probe/New(list/classes)
	message = image(loc = null)
	speech_fx = pick_speech_fx(classes)
	speech_yell = (SPAN_YELL in classes)

/// Каждый спан речи двигает реплику параллельно, конечной петлёй и не трогая раскладку по высоте.
/datum/unit_test/runechat_fx_follows_speech_span

/datum/unit_test/runechat_fx_follows_speech_span/Run()
	var/datum/preferences/prefs = new
	var/list/animated = list(SPAN_TREMBLE, SPAN_SHIVER, SPAN_DRUNK, SPAN_GASP, SPAN_PANT, SPAN_PAINED, SPAN_SLEEPY,
		SPAN_EERIE, SPAN_ANGRY, SPAN_SULTRY, SPAN_SAD, SPAN_CHEERFUL)
	for(var/fx in animated)
		var/datum/chatmessage/fx_probe/probe = new(list("italics", fx))
		allocated += probe
		TEST_ASSERT_EQUAL(probe.speech_fx, fx, "спан [fx] не выбран эффектом реплики")
		probe.run_animations(RUNECHAT_ANIM_RISE, prefs, 5 SECONDS, "текст")
		var/fx_flags = LAZYACCESS(probe.anim_trace, "fx")
		TEST_ASSERT(isnum(fx_flags) && (fx_flags & ANIMATION_PARALLEL), "эффект [fx] запущен без ANIMATION_PARALLEL и оборвёт появление")
		var/loops = LAZYACCESS(probe.anim_trace, "fx_loops")
		TEST_ASSERT(isnum(loops) && loops >= 1 && loops < 1000, "эффект [fx] крутит петлю [loops] раз вместо конечного числа")
		TEST_ASSERT_EQUAL(probe.message.pixel_y, 0, "эффект [fx] двигает pixel_y, а им сдвигаются старые реплики")
		TEST_ASSERT(abs(probe.message.pixel_w) <= CHAT_MESSAGE_FX_MAX_OFFSET && abs(probe.message.pixel_z) <= CHAT_MESSAGE_FX_MAX_OFFSET,
			"эффект [fx] уводит текст от головы: [probe.message.pixel_w], [probe.message.pixel_z]")

	var/datum/chatmessage/fx_probe/cold = new(list(SPAN_COLD))
	allocated += cold
	cold.run_animations(RUNECHAT_ANIM_NONE, prefs, 5 SECONDS, "текст")
	TEST_ASSERT(!isnull(cold.message.color), "холодная манера не дала реплике оттенка")

	var/datum/chatmessage/fx_probe/both = new(list(SPAN_WHISPER, SPAN_TREMBLE))
	allocated += both
	TEST_ASSERT_EQUAL(both.speech_fx, SPAN_TREMBLE, "дрожь в шёпоте не взяла верх над шёпотом")

	var/datum/chatmessage/fx_probe/yell = new(list(SPAN_YELL))
	allocated += yell
	yell.run_animations(RUNECHAT_ANIM_RISE, prefs, 5 SECONDS, "текст")
	var/yell_flags = LAZYACCESS(yell.anim_trace, "yell")
	TEST_ASSERT(isnum(yell_flags) && (yell_flags & ANIMATION_PARALLEL), "крик не толкнул реплику параллельной анимацией")
	qdel(prefs)

/// Выключенная настройка и реплика без спана не получают ни движения, ни оттенка.
/datum/unit_test/runechat_fx_respects_pref

/datum/unit_test/runechat_fx_respects_pref/Run()
	var/datum/preferences/prefs = new
	prefs.runechat_speech_fx = FALSE
	var/datum/chatmessage/fx_probe/off = new(list(SPAN_SHIVER))
	allocated += off
	off.run_animations(RUNECHAT_ANIM_RISE, prefs, 5 SECONDS, "текст")
	TEST_ASSERT(!LAZYACCESS(off.anim_trace, "fx"), "эффект речи запустился при выключенной настройке")
	TEST_ASSERT_NULL(off.message.color, "оттенок эффекта лёг при выключенной настройке")

	prefs.runechat_speech_fx = TRUE
	var/datum/chatmessage/fx_probe/plain = new(list("italics"))
	allocated += plain
	plain.run_animations(RUNECHAT_ANIM_RISE, prefs, 5 SECONDS, "текст")
	TEST_ASSERT(!LAZYACCESS(plain.anim_trace, "fx"), "реплика без эффекта речи получила движение")
	TEST_ASSERT_NULL(plain.message.color, "реплика без эффекта речи получила оттенок")
	qdel(prefs)

/// Сдвиг вверх и угасание параллельны: обычный animate() оборвал бы петлю эффекта речи.
/datum/unit_test/runechat_shift_keeps_fx

/datum/unit_test/runechat_shift_keeps_fx/Run()
	var/datum/preferences/prefs = new
	var/datum/chatmessage/fx_probe/probe = new(list(SPAN_DRUNK))
	allocated += probe
	probe.current_y = 30
	probe.message.pixel_y = 30
	probe.run_animations(RUNECHAT_ANIM_POP, prefs, 5 SECONDS, "текст")
	probe.shift_up(11)
	TEST_ASSERT_EQUAL(probe.current_y, 41, "сдвиг не поднял логическую высоту")
	TEST_ASSERT_EQUAL(probe.message.pixel_y, 41, "сдвиг не поднял образ")
	var/shift_flags = LAZYACCESS(probe.anim_trace, "shift")
	TEST_ASSERT(isnum(shift_flags) && (shift_flags & ANIMATION_PARALLEL), "сдвиг вверх без ANIMATION_PARALLEL обрывает петлю эффекта")

	probe.scheduled_destruction = world.time + 1 SECONDS
	probe.end_of_life()
	var/eol_flags = LAZYACCESS(probe.anim_trace, "eol")
	TEST_ASSERT(isnum(eol_flags) && (eol_flags & ANIMATION_PARALLEL), "угасание без ANIMATION_PARALLEL обрывает петлю эффекта")
	probe.leave_subsystem()
	qdel(prefs)

/// Каждая анимация появления приходит в покой там же, где реплика без анимации.
/datum/unit_test/runechat_appear_settles

/datum/unit_test/runechat_appear_settles/Run()
	for(var/mode in RUNECHAT_ANIM_NONE to RUNECHAT_ANIM_FLASH)
		if(mode == RUNECHAT_ANIM_TYPEWRITER)
			continue
		var/datum/chatmessage/fx_probe/probe = new(list())
		allocated += probe
		probe.message.pixel_y = 30
		var/duration = probe.play_appear(mode, "текст")
		TEST_ASSERT(isnum(duration) && duration > 0 && duration <= 1 SECONDS, "появление [mode] длится [duration]")
		TEST_ASSERT_EQUAL(probe.message.pixel_y, 30, "появление [mode] трогает pixel_y раскладки")
		TEST_ASSERT_EQUAL(probe.message.pixel_w, 0, "появление [mode] не вернуло pixel_w")
		TEST_ASSERT_EQUAL(probe.message.pixel_z, 0, "появление [mode] не вернуло pixel_z")
		TEST_ASSERT_EQUAL(probe.message.alpha, 255, "появление [mode] не проявило текст")
		var/matrix/settled = probe.message.transform
		TEST_ASSERT(settled.a == 1 && settled.e == 1, "появление [mode] оставило масштаб [settled.a]")

/// Длительность и размер текста из настроек доходят до реплики.
/datum/unit_test/runechat_text_settings

/datum/unit_test/runechat_text_settings/Run()
	var/datum/chatmessage/fx_probe/probe = new(list())
	allocated += probe
	TEST_ASSERT_EQUAL(probe.scale_lifespan(5 SECONDS, 200), 10 SECONDS, "двойная длительность не удвоила реплику")
	TEST_ASSERT_EQUAL(probe.scale_lifespan(5 SECONDS, 50), 2.5 SECONDS, "половинная длительность не сократила реплику")
	TEST_ASSERT_EQUAL(probe.scale_lifespan(5 SECONDS, 1000), 15 SECONDS, "длительность вышла за потолок настройки")
	TEST_ASSERT_EQUAL(probe.scale_lifespan(5 SECONDS, null), 5 SECONDS, "без настройки длительность изменилась")

	var/large = probe.compose_text("Привет", "#ffffff", list(), RUNECHAT_SIZE_LARGE, RUNECHAT_FONT_DEFAULT)
	TEST_ASSERT(findtext(large, "font-size: 9px"), "крупный текст не попал в разметку: [large]")
	var/large_whisper = probe.compose_text("Привет", "#ffffff", list(SPAN_WHISPER), RUNECHAT_SIZE_LARGE, RUNECHAT_FONT_DEFAULT)
	TEST_ASSERT(findtext(large_whisper, "font-size: 8px"), "крупный шёпот не остался мельче речи: [large_whisper]")
	var/small = probe.compose_text("Привет", "#ffffff", list(), RUNECHAT_SIZE_SMALL, RUNECHAT_FONT_DEFAULT)
	TEST_ASSERT(findtext(small, "font-size: 6px"), "мелкий текст не попал в разметку: [small]")
	var/normal = probe.compose_text("Привет", "#ffffff", list(SPAN_WHISPER), RUNECHAT_SIZE_NORMAL, RUNECHAT_FONT_DEFAULT)
	TEST_ASSERT(!findtext(normal, "font-size"), "обычный размер перебил размеры классов skin.dmf: [normal]")
	var/pixel = probe.compose_text("Привет", "#ffffff", list(), RUNECHAT_SIZE_LARGE, RUNECHAT_FONT_TINY5)
	TEST_ASSERT(findtext(pixel, "Tiny5"), "пиксельный шрифт не попал в разметку: [pixel]")

/// Старые и испорченные сейвы получают значения по умолчанию, правильные значения остаются.
/datum/unit_test/runechat_prefs_sanitize

/datum/unit_test/runechat_prefs_sanitize/Run()
	var/datum/preferences/prefs = new
	prefs.runechat_anim = 99
	prefs.runechat_speech_fx = "да"
	prefs.runechat_lifespan_percent = 1000
	prefs.runechat_text_size = -1
	prefs.runechat_font = null
	prefs.sanitize_runechat_prefs()
	TEST_ASSERT_EQUAL(prefs.runechat_anim, RUNECHAT_ANIM_RISE, "анимация из будущего сейва не сброшена")
	TEST_ASSERT_EQUAL(prefs.runechat_speech_fx, TRUE, "испорченный выключатель эффектов не сброшен")
	TEST_ASSERT_EQUAL(prefs.runechat_lifespan_percent, 100, "длительность за потолком не сброшена")
	TEST_ASSERT_EQUAL(prefs.runechat_text_size, RUNECHAT_SIZE_NORMAL, "размер текста не сброшен")
	TEST_ASSERT_EQUAL(prefs.runechat_font, RUNECHAT_FONT_DEFAULT, "старый сейв без шрифта не получил шрифт по умолчанию")

	prefs.runechat_anim = RUNECHAT_ANIM_FLASH
	prefs.runechat_speech_fx = FALSE
	prefs.runechat_lifespan_percent = 150
	prefs.runechat_text_size = RUNECHAT_SIZE_LARGE
	prefs.runechat_font = RUNECHAT_FONT_TINY5
	prefs.sanitize_runechat_prefs()
	TEST_ASSERT_EQUAL(prefs.runechat_anim, RUNECHAT_ANIM_FLASH, "новая анимация потерялась при загрузке")
	TEST_ASSERT_EQUAL(prefs.runechat_speech_fx, FALSE, "выключенные эффекты включились при загрузке")
	TEST_ASSERT_EQUAL(prefs.runechat_lifespan_percent, 150, "длительность потерялась при загрузке")
	TEST_ASSERT_EQUAL(prefs.runechat_text_size, RUNECHAT_SIZE_LARGE, "размер потерялся при загрузке")
	TEST_ASSERT_EQUAL(prefs.runechat_font, RUNECHAT_FONT_TINY5, "шрифт потерялся при загрузке")
	qdel(prefs)
