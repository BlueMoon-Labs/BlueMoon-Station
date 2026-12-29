/// Реплика без клиента: образ есть, а New() с проверкой клиента пропущен.
/datum/chatmessage/fx_probe

/datum/chatmessage/fx_probe/New(list/classes)
	message = image(loc = null)
	read_speech_fx(classes)

// Alpha и цветовая матрица описывают одно преобразование. Считаем выходную alpha белого непрозрачного пикселя.
/datum/chatmessage/fx_probe/proc/white_pixel_alpha()
	var/list/tint = message.color
	if(!islist(tint))
		return message.alpha
	return 255 * clamp(tint[4] + tint[8] + tint[12] + tint[16] + tint[20], 0, 1)

/datum/unit_test/runechat_alpha_representation/Run()
	var/datum/chatmessage/fx_probe/probe = new(list(SPAN_WHISPER))
	allocated += probe
	probe.message.color = probe.fx_matrix(1, 1, 1)
	TEST_ASSERT(abs(probe.white_pixel_alpha() - 255 * CHAT_MESSAGE_WHISPER_ALPHA) <= 1, "Матрица шёпота изменила выходную прозрачность.")
	probe.message.alpha = 128
	TEST_ASSERT(abs(probe.white_pixel_alpha() - 128) <= 1, "Присваивание alpha не заменило прозрачность матрицы.")
	probe.message.alpha = 0
	TEST_ASSERT(probe.white_pixel_alpha() <= 1, "Нулевая alpha не погасила реплику с матрицей.")
	probe.message.color = null
	probe.message.alpha = 128
	TEST_ASSERT_EQUAL(probe.white_pixel_alpha(), 128, "Прозрачность без матрицы посчитана неверно.")

/// Каждый спан речи двигает реплику параллельно, конечной петлёй и не трогая раскладку по высоте.
/datum/unit_test/runechat_fx_follows_speech_span

/datum/unit_test/runechat_fx_follows_speech_span/Run()
	var/datum/preferences/prefs = new
	var/list/animated = list(SPAN_TREMBLE, SPAN_SHIVER, SPAN_DRUNK, SPAN_GASP, SPAN_PANT, SPAN_PAINED, SPAN_SLEEPY,
		SPAN_EERIE, SPAN_ANGRY, SPAN_SULTRY, SPAN_SAD, SPAN_CHEERFUL, SPAN_LAST_BREATH, SPAN_SLURRING, SPAN_RADIO_STATIC, SPAN_GLITCH)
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

/// Сдвиг вверх параллелен петле эффекта речи; угасание параллельно сдвигу, а петлю эффекта гасит само.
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
	TEST_ASSERT(isnum(eol_flags) && (eol_flags & ANIMATION_PARALLEL), "угасание без ANIMATION_PARALLEL обрывает сдвиг вверх")
	probe.leave_subsystem()

	// Появление без эффекта речи тоже ведёт alpha вверх: недоигранное подняло бы угасающую реплику.
	var/datum/chatmessage/fx_probe/plain = new(list())
	allocated += plain
	plain.run_animations(RUNECHAT_ANIM_RISE, prefs, 1 SECONDS, "текст")
	plain.scheduled_destruction = world.time
	plain.end_of_life()
	TEST_ASSERT(LAZYACCESS(plain.anim_trace, "eol_stop"), "угасание не остановило недоигранное появление реплики без эффекта")
	plain.leave_subsystem()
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
	var/small_whisper = probe.compose_text("Привет", "#ffffff", list(SPAN_WHISPER), RUNECHAT_SIZE_SMALL, RUNECHAT_FONT_DEFAULT)
	TEST_ASSERT(findtext(small_whisper, "font-size: 6px"), "мелкий шёпот стал нечитаемо мелким: [small_whisper]")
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

/// Каждый кадр печати несёт открывающий тег реплики целиком, каким бы длинным он ни был.
/datum/unit_test/runechat_typewriter_keeps_tag

/datum/unit_test/runechat_typewriter_keeps_tag/Run()
	var/datum/chatmessage/fx_probe/probe = new(list())
	allocated += probe
	var/list/classes = list(SPAN_MONOTONE, SPAN_WHISPER, SPAN_PAINED, SPAN_CHEERFUL, "virtual-speaker", "emote", "italics")
	var/text = probe.compose_text("Привет", "#ffffff", classes, RUNECHAT_SIZE_LARGE, RUNECHAT_FONT_TINY5)
	var/open_tag = copytext(text, 1, findtext(text, ">") + 1)
	var/list/steps = probe.typewriter_build_steps(text)
	TEST_ASSERT_EQUAL(length(steps), length_char("Привет"), "печать разбила текст не по буквам: [steps.Join(" | ")]")
	TEST_ASSERT_EQUAL(steps[1], "[open_tag]П</span>", "первый кадр печати потерял разметку реплики")
	TEST_ASSERT_EQUAL(steps[length(steps)], text, "последний кадр печати не совпал с репликой")
	for(var/step in steps)
		TEST_ASSERT(findtext(step, open_tag) == 1, "кадр печати без открывающего тега: [step]")

/// При короткой жизни реплики печать сжимается: полный текст висит не меньше, чем печатался, а эффект речи стартует до угасания.
/datum/unit_test/runechat_typewriter_short_lifespan

/datum/unit_test/runechat_typewriter_short_lifespan/Run()
	var/datum/preferences/prefs = new
	var/datum/chatmessage/fx_probe/probe = new(list(SPAN_TREMBLE))
	allocated += probe
	TEST_ASSERT_EQUAL(probe.typewriter_time(CHAT_MESSAGE_LIFESPAN), CHAT_MESSAGE_TYPING_TIME, "при обычной длительности печать стала короче")
	for(var/percent in list(RUNECHAT_LIFESPAN_PERCENT_MIN, 75, 100, RUNECHAT_LIFESPAN_PERCENT_MAX))
		var/lifespan = probe.scale_lifespan(CHAT_MESSAGE_LIFESPAN, percent)
		var/typing = probe.typewriter_time(lifespan)
		var/full_visible = lifespan - CHAT_MESSAGE_EOL_FADE - typing
		TEST_ASSERT(full_visible >= typing, "при длительности [percent]% полный текст виден [full_visible] дс после [typing] дс печати")

	var/short_lifespan = probe.scale_lifespan(CHAT_MESSAGE_LIFESPAN, RUNECHAT_LIFESPAN_PERCENT_MIN)
	probe.run_animations(RUNECHAT_ANIM_TYPEWRITER, prefs, short_lifespan, "<span class='center maptext'>Привет</span>")
	var/fx_delay = LAZYACCESS(probe.anim_trace, "fx_delay")
	TEST_ASSERT(isnum(fx_delay) && fx_delay < short_lifespan - CHAT_MESSAGE_EOL_FADE, "эффект речи стартует через [fx_delay] дс, уже в угасании")
	qdel(prefs)

/// LOOC и эмоуты над головой идут без эффектов речи, оттенка шёпота и толчка крика.
/datum/unit_test/runechat_fx_skips_emotes

/datum/unit_test/runechat_fx_skips_emotes/Run()
	var/datum/preferences/prefs = new
	var/list/cases = list(list("emote", SPAN_WHISPER), list("emote", "italics", SPAN_TREMBLE), list("emote", SPAN_YELL))
	for(var/list/classes as anything in cases)
		var/datum/chatmessage/fx_probe/probe = new(classes)
		allocated += probe
		TEST_ASSERT(isnull(probe.speech_fx) && !probe.speech_yell, "эмоут [classes.Join(", ")] взял эффект речи [probe.speech_fx]")
		probe.run_animations(RUNECHAT_ANIM_RISE, prefs, 5 SECONDS, "текст")
		TEST_ASSERT_NULL(probe.message.color, "эмоут [classes.Join(", ")] получил оттенок")
		TEST_ASSERT(!LAZYACCESS(probe.anim_trace, "fx") && !LAZYACCESS(probe.anim_trace, "yell"), "эмоут [classes.Join(", ")] получил движение")
	var/datum/chatmessage/fx_probe/whisper = new(list(SPAN_WHISPER))
	allocated += whisper
	whisper.run_animations(RUNECHAT_ANIM_RISE, prefs, 5 SECONDS, "текст")
	TEST_ASSERT(!isnull(whisper.message.color), "обычный шёпот потерял прозрачность")
	qdel(prefs)

// Прозрачность речи и полутонов переживает появление в обоих представлениях цвета.
/datum/unit_test/runechat_fx_alpha_kept

/datum/unit_test/runechat_fx_alpha_kept/Run()
	var/datum/preferences/prefs = new
	var/list/expected = list(SPAN_WHISPER = 0.7, SPAN_SAD = 0.85, SPAN_MUFFLED = 0.85, SPAN_MONOTONE = 1)
	for(var/fx in expected)
		for(var/mode in RUNECHAT_ANIM_NONE to RUNECHAT_ANIM_FLASH)
			var/datum/chatmessage/fx_probe/probe = new(list(fx))
			allocated += probe
			probe.message.alpha = 0
			probe.run_animations(mode, prefs, 5 SECONDS, "<span class='center maptext'>текст</span>")
			var/want = round(255 * expected[fx])
			var/list/settled = probe.message.color
			var/effective_alpha = probe.white_pixel_alpha()
			TEST_ASSERT(abs(effective_alpha - want) <= 1, "[fx] при появлении [mode] проявился до [effective_alpha] вместо [want]")
			var/list/tint = probe.speech_fx_tint(fx)
			TEST_ASSERT(islist(settled) && abs(settled[1] - tint[1]) < 0.01 && abs(settled[16] - expected[fx]) < 0.01,
				"[fx] при появлении [mode] пришёл к цвету [json_encode(settled)]")

	var/datum/chatmessage/fx_probe/plain = new(list(SPAN_TREMBLE))
	allocated += plain
	plain.message.alpha = 0
	plain.run_animations(RUNECHAT_ANIM_RISE, prefs, 5 SECONDS, "текст")
	TEST_ASSERT_EQUAL(plain.message.alpha, 255, "эффект без прозрачности проявился не полностью")

	// Шёпот запыхавшегося или дрожащего не ярче обычного шёпота: эффект берёт верх, прозрачность остаётся.
	var/whisper_alpha = round(255 * CHAT_MESSAGE_WHISPER_ALPHA)
	for(var/fx in list(SPAN_PANT, SPAN_TREMBLE, SPAN_GASP))
		var/datum/chatmessage/fx_probe/whispered = new(list(SPAN_WHISPER, fx))
		allocated += whispered
		whispered.message.alpha = 0
		whispered.run_animations(RUNECHAT_ANIM_RISE, prefs, 5 SECONDS, "текст")
		TEST_ASSERT_EQUAL(whispered.speech_fx, fx, "в шёпоте не выбран эффект [fx]")
		var/effective_alpha = whispered.white_pixel_alpha()
		TEST_ASSERT(abs(effective_alpha - whisper_alpha) <= 1, "шёпот с [fx] проявился до [effective_alpha] вместо [whisper_alpha]")
		var/rest = LAZYACCESS(whispered.anim_trace, "fx_rest_alpha")
		TEST_ASSERT(isnum(rest) && abs(rest - CHAT_MESSAGE_WHISPER_ALPHA) < 0.01, "петля [fx] в шёпоте возвращается к прозрачности [rest]")
	qdel(prefs)

/// Пример реплики доступен с карты и недоступен из лобби.
/datum/unit_test/runechat_preview_availability

/datum/unit_test/runechat_preview_availability/Run()
	var/datum/preferences/prefs = new
	var/mob/living/carbon/human/on_map = allocate(/mob/living/carbon/human)
	var/mob/dead/new_player/lobby = allocate(/mob/dead/new_player)
	TEST_ASSERT(prefs.runechat_preview_available(on_map), "пример недоступен мобу на карте")
	TEST_ASSERT(!prefs.runechat_preview_available(lobby), "пример доступен из лобби")
	on_map.moveToNullspace()
	TEST_ASSERT(!prefs.runechat_preview_available(on_map), "пример доступен мобу вне карты")
	TEST_ASSERT(!prefs.show_runechat_preview(lobby), "пример показан из лобби")
	qdel(prefs)
