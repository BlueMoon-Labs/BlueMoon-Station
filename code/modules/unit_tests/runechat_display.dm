/// Новые настройки рунчата из испорченного или старого сейва сбрасываются к нынешнему поведению, правильные остаются.
/datum/unit_test/runechat_display_prefs_sanitize

/datum/unit_test/runechat_display_prefs_sanitize/Run()
	var/datum/preferences/prefs = new
	prefs.runechat_backdrop = 7
	prefs.runechat_outline = -3
	prefs.runechat_outline_color = "белая"
	prefs.runechat_opacity = 5
	prefs.runechat_color_mode = null
	prefs.runechat_custom_color = "не цвет"
	prefs.runechat_width = 42
	prefs.runechat_exit = 99
	prefs.runechat_stack_limit = 50
	prefs.runechat_show_whisper = "да"
	prefs.runechat_show_self = null
	prefs.runechat_show_icons = 3
	prefs.sanitize_runechat_prefs()
	TEST_ASSERT_EQUAL(prefs.runechat_backdrop, RUNECHAT_BACKDROP_NONE, "подложка не сброшена")
	TEST_ASSERT_EQUAL(prefs.runechat_outline, 1, "отрицательная обводка не сброшена к обычной")
	TEST_ASSERT_EQUAL(prefs.runechat_outline_color, RUNECHAT_OUTLINE_BLACK, "цвет обводки не сброшен")
	TEST_ASSERT_EQUAL(prefs.runechat_opacity, RUNECHAT_OPACITY_MAX, "непрозрачность ниже минимума не сброшена")
	TEST_ASSERT_EQUAL(prefs.runechat_color_mode, RUNECHAT_COLOR_NAME, "старый сейв без режима цвета не получил цвет по имени")
	TEST_ASSERT_EQUAL(prefs.runechat_custom_color, "#ffffff", "испорченный свой цвет не сброшен")
	TEST_ASSERT_EQUAL(prefs.runechat_width, RUNECHAT_WIDTH_NORMAL, "ширина за потолком не сброшена")
	TEST_ASSERT_EQUAL(prefs.runechat_exit, RUNECHAT_EXIT_FADE, "уход из будущего сейва не сброшен")
	TEST_ASSERT_EQUAL(prefs.runechat_stack_limit, RUNECHAT_STACK_UNLIMITED, "лимит стопки за потолком не сброшен")
	TEST_ASSERT_EQUAL(prefs.runechat_show_whisper, TRUE, "испорченный выключатель шёпота не сброшен")
	TEST_ASSERT_EQUAL(prefs.runechat_show_self, TRUE, "старый сейв без своих реплик их скрыл")
	TEST_ASSERT_EQUAL(prefs.runechat_show_icons, TRUE, "значки за пределами выключателя не сброшены")

	prefs.runechat_backdrop = RUNECHAT_BACKDROP_PLATE
	prefs.runechat_outline = 2
	prefs.runechat_outline_color = RUNECHAT_OUTLINE_TONE
	prefs.runechat_opacity = 70
	prefs.runechat_color_mode = RUNECHAT_COLOR_CUSTOM
	prefs.runechat_custom_color = "#a0c0e0"
	prefs.runechat_width = RUNECHAT_WIDTH_NARROW
	prefs.runechat_exit = RUNECHAT_EXIT_DISPERSE
	prefs.runechat_stack_limit = 2
	prefs.runechat_show_whisper = FALSE
	prefs.runechat_show_self = FALSE
	prefs.runechat_show_icons = FALSE
	prefs.sanitize_runechat_prefs()
	TEST_ASSERT_EQUAL(prefs.runechat_backdrop, RUNECHAT_BACKDROP_PLATE, "плашка потерялась при загрузке")
	TEST_ASSERT_EQUAL(prefs.runechat_outline, 2, "толщина обводки потерялась")
	TEST_ASSERT_EQUAL(prefs.runechat_outline_color, RUNECHAT_OUTLINE_TONE, "цвет обводки потерялся")
	TEST_ASSERT_EQUAL(prefs.runechat_opacity, 70, "непрозрачность потерялась")
	TEST_ASSERT_EQUAL(prefs.runechat_color_mode, RUNECHAT_COLOR_CUSTOM, "режим цвета потерялся")
	TEST_ASSERT_EQUAL(prefs.runechat_custom_color, "#a0c0e0", "свой цвет потерялся")
	TEST_ASSERT_EQUAL(prefs.runechat_width, RUNECHAT_WIDTH_NARROW, "ширина потерялась")
	TEST_ASSERT_EQUAL(prefs.runechat_exit, RUNECHAT_EXIT_DISPERSE, "уход потерялся")
	TEST_ASSERT_EQUAL(prefs.runechat_stack_limit, 2, "лимит стопки потерялся")
	TEST_ASSERT_EQUAL(prefs.runechat_show_whisper, FALSE, "скрытый шёпот вернулся")
	TEST_ASSERT_EQUAL(prefs.runechat_show_self, FALSE, "скрытые свои реплики вернулись")
	TEST_ASSERT_EQUAL(prefs.runechat_show_icons, FALSE, "скрытые значки вернулись")
	qdel(prefs)

/// Непрозрачность из настроек умножается на прозрачность оттенков и доживает до конца любого появления.
/datum/unit_test/runechat_opacity_stacks

/datum/unit_test/runechat_opacity_stacks/Run()
	var/datum/preferences/prefs = new
	for(var/mode in RUNECHAT_ANIM_NONE to RUNECHAT_ANIM_FLASH)
		var/datum/chatmessage/fx_probe/plain = new(list())
		allocated += plain
		plain.opacity_mult = 0.5
		plain.message.alpha = 0
		plain.run_animations(mode, prefs, 5 SECONDS, "<span class='center maptext'>текст</span>")
		var/plain_alpha = plain.white_pixel_alpha()
		TEST_ASSERT(abs(plain_alpha - 127) <= 1, "обычная реплика при появлении [mode] проявилась до [plain_alpha] вместо половины")

		var/datum/chatmessage/fx_probe/whisper = new(list(SPAN_WHISPER))
		allocated += whisper
		whisper.opacity_mult = 0.5
		whisper.message.alpha = 0
		whisper.run_animations(mode, prefs, 5 SECONDS, "<span class='center maptext'>текст</span>")
		var/list/settled = whisper.message.color
		var/effective_alpha = whisper.white_pixel_alpha()
		TEST_ASSERT(abs(effective_alpha - round(255 * 0.35)) <= 1, "шёпот при появлении [mode] проявился до [effective_alpha], прозрачности не сложились")
		TEST_ASSERT(islist(settled) && abs(settled[16] - 0.35) < 0.01, "шёпот при появлении [mode] пришёл к цвету [json_encode(settled)]")

	var/datum/chatmessage/fx_probe/probe = new(list())
	allocated += probe
	probe.opacity_mult = 0.6
	var/list/gasp = probe.fx_matrix(1, 1, 1, 0.5)
	TEST_ASSERT(abs(gasp[16] - 0.3) < 0.001, "петля эффекта речи не учла непрозрачность: [gasp[16]]")
	var/list/monotone = probe.speech_fx_tint(SPAN_MONOTONE)
	TEST_ASSERT(abs(monotone[16] - 0.6) < 0.001, "серая монотонная речь не учла непрозрачность: [monotone[16]]")

	prefs.runechat_opacity = 60
	prefs.runechat_width = RUNECHAT_WIDTH_WIDE
	prefs.runechat_exit = RUNECHAT_EXIT_SHRINK
	prefs.runechat_backdrop = RUNECHAT_BACKDROP_PLATE
	var/datum/chatmessage/fx_probe/read = new(list())
	allocated += read
	read.read_display_prefs(prefs)
	TEST_ASSERT(abs(read.opacity_mult - 0.6) < 0.001, "непрозрачность не дошла до реплики")
	TEST_ASSERT_EQUAL(read.msg_width, CHAT_MESSAGE_WIDTH_WIDE, "ширина не дошла до реплики")
	TEST_ASSERT_EQUAL(read.exit_mode, RUNECHAT_EXIT_SHRINK, "уход не дошёл до реплики")
	TEST_ASSERT_EQUAL(read.backdrop, RUNECHAT_BACKDROP_PLATE, "подложка не дошла до реплики")
	qdel(prefs)

/// Режим цвета, обводка, тень и значки доходят до разметки реплики; при обычных настройках разметка прежняя.
/datum/unit_test/runechat_color_and_outline

/datum/unit_test/runechat_color_and_outline/Run()
	var/datum/preferences/prefs = new
	var/datum/chatmessage/fx_probe/probe = new(list())
	allocated += probe
	TEST_ASSERT_EQUAL(probe.mode_color("#e05050", RUNECHAT_COLOR_NAME, "#00ff00"), "#e05050", "цвет по имени изменился")
	TEST_ASSERT_EQUAL(probe.mode_color("#e05050", RUNECHAT_COLOR_CUSTOM, "#00ff00"), "#00ff00", "свой цвет не лёг")
	var/muted = probe.mode_color("#e05050", RUNECHAT_COLOR_MUTED, "#00ff00")
	var/list/name_hsl = rgb2hsl(0xe0, 0x50, 0x50)
	var/list/muted_hsl = rgb2hsl(hex2num(copytext(muted, 2, 4)), hex2num(copytext(muted, 4, 6)), hex2num(copytext(muted, 6, 8)))
	TEST_ASSERT(muted_hsl[2] < name_hsl[2] * 0.6, "приглушённый цвет [muted] не бледнее исходного")

	TEST_ASSERT_EQUAL(probe.readability_style("#e05050", prefs), "", "обычные настройки поменяли разметку реплики")
	prefs.runechat_outline = 0
	TEST_ASSERT(findtext(probe.readability_style("#e05050", prefs), "-dm-text-outline: 0px"), "выключенная обводка осталась")
	prefs.runechat_outline = 2
	prefs.runechat_outline_color = RUNECHAT_OUTLINE_WHITE
	TEST_ASSERT(findtext(probe.readability_style("#e05050", prefs), "-dm-text-outline: 2px #ffffff"), "белая обводка в 2 px не попала в разметку")
	prefs.runechat_outline_color = RUNECHAT_OUTLINE_TONE
	var/tone = probe.outline_color("#e05050", RUNECHAT_OUTLINE_TONE)
	var/list/tone_hsl = rgb2hsl(hex2num(copytext(tone, 2, 4)), hex2num(copytext(tone, 4, 6)), hex2num(copytext(tone, 6, 8)))
	TEST_ASSERT(tone_hsl[3] < name_hsl[3] * 0.5, "обводка в тон [tone] не темнее текста")
	TEST_ASSERT(findtext(probe.readability_style("#e05050", prefs), "-dm-text-outline: 2px [tone]"), "обводка в тон не попала в разметку")
	prefs.runechat_backdrop = RUNECHAT_BACKDROP_SHADOW
	TEST_ASSERT(findtext(probe.readability_style("#e05050", prefs), "text-shadow"), "тень не попала в разметку")

	var/mob/living/carbon/human/speaker = allocate(/mob/living/carbon/human)
	prefs.runechat_color_mode = RUNECHAT_COLOR_CUSTOM
	prefs.runechat_custom_color = "#123456"
	var/with_icon = probe.build_complete_text("Привет", speaker, speaker, null, list("virtual-speaker"), prefs)
	TEST_ASSERT(findtext(with_icon, "color: #123456"), "свой цвет не дошёл до разметки: [with_icon]")
	TEST_ASSERT(findtext(with_icon, "<img"), "значок рации пропал при включённых значках: [with_icon]")
	prefs.runechat_show_icons = FALSE
	var/without_icon = probe.build_complete_text("Привет", speaker, speaker, null, list("virtual-speaker"), prefs)
	TEST_ASSERT(!findtext(without_icon, "<img"), "значок рации остался при выключенных значках: [without_icon]")
	qdel(prefs)

/// Коробка maptext и центровка идут по выбранной ширине, плашка ложится под текст по замеру.
/datum/unit_test/runechat_width_layout

/datum/unit_test/runechat_width_layout/Run()
	var/list/widths = list(CHAT_MESSAGE_WIDTH_NARROW, CHAT_MESSAGE_WIDTH, CHAT_MESSAGE_WIDTH_WIDE)
	for(var/pref in RUNECHAT_WIDTH_NARROW to RUNECHAT_WIDTH_WIDE)
		var/datum/chatmessage/fx_probe/probe = new(list())
		allocated += probe
		probe.msg_width = probe.width_px(pref)
		probe.apply_layout(9, world.icon_size)
		var/expected = widths[pref + 1]
		TEST_ASSERT_EQUAL(probe.message.maptext_width, expected, "ширина [pref] дала коробку [probe.message.maptext_width]")
		TEST_ASSERT_EQUAL(probe.message.maptext_x, -(expected - world.icon_size) / 2, "ширина [pref] сбила центровку над говорящим")
		TEST_ASSERT_EQUAL(probe.message.maptext_height, CHAT_MESSAGE_APPROX_LHEIGHT, "высота коробки ушла с сетки строки")
		TEST_ASSERT_EQUAL(length(probe.message.underlays), 0, "плашка легла без настройки")
	TEST_ASSERT_EQUAL(CHAT_MESSAGE_WIDTH, 96, "обычная ширина перестала совпадать с прежней")

	var/datum/chatmessage/fx_probe/plated = new(list())
	allocated += plated
	plated.msg_width = CHAT_MESSAGE_WIDTH_WIDE
	plated.backdrop = RUNECHAT_BACKDROP_PLATE
	plated.measured_width = 40
	plated.apply_layout(9, world.icon_size)
	TEST_ASSERT_EQUAL(length(plated.message.underlays), 1, "плашка не легла под реплику")
	var/mutable_appearance/plate = plated.make_plate(9)
	var/matrix/stretch = plate.transform
	TEST_ASSERT(abs(stretch.a * world.icon_size - (40 + CHAT_MESSAGE_PLATE_PADDING * 2)) < 0.01, "плашка не по ширине текста: [stretch.a * world.icon_size]")
	var/plate_center = stretch.c + world.icon_size / 2
	var/text_center = plated.message.maptext_x + plated.msg_width / 2
	TEST_ASSERT(abs(plate_center - text_center) <= 1, "плашка сдвинута от текста: центр [plate_center] против [text_center]")
	var/plate_top = stretch.f + world.icon_size / 2 + stretch.e * world.icon_size / 2
	TEST_ASSERT(abs(plate_top - (plated.message.maptext_height + CHAT_MESSAGE_PLATE_PADDING)) <= 1, "верх плашки [plate_top] не у верха текста")

/// Лимит стопки: лишние старые реплики уходят обычным end_of_life через подсистему, угасающие не в счёт.
/datum/unit_test/runechat_stack_limit

/datum/unit_test/runechat_stack_limit/Run()
	var/list/old_messages = list()
	for(var/i in 1 to 3)
		var/datum/chatmessage/fx_probe/old = new(list())
		allocated += old
		old.scheduled_destruction = world.time + 5 SECONDS
		old.enter_subsystem()
		old_messages += old
	var/datum/chatmessage/fx_probe/newest = new(list())
	allocated += newest
	newest.approx_lines = 1
	TEST_ASSERT_EQUAL(newest.stack_excess(old_messages, RUNECHAT_STACK_UNLIMITED), 0, "без лимита старые реплики уходят")
	TEST_ASSERT_EQUAL(newest.stack_excess(old_messages, 2), 2, "лимит 2 при трёх старых убирает не две")

	newest.make_room(old_messages, 11, 2)
	var/datum/chatmessage/fx_probe/oldest = old_messages[1]
	var/datum/chatmessage/fx_probe/middle = old_messages[2]
	var/datum/chatmessage/fx_probe/kept = old_messages[3]
	TEST_ASSERT(oldest.eol_complete && middle.eol_complete, "лишние старые реплики не ушли")
	TEST_ASSERT(!kept.eol_complete, "ушла реплика, которая влезает в лимит")
	TEST_ASSERT(LAZYACCESS(oldest.anim_trace, "eol_stop") && LAZYACCESS(oldest.anim_trace, "eol"), "лишняя реплика исчезла не через угасание")
	TEST_ASSERT(oldest.in_runechat_queue, "ушедшая реплика выпала из подсистемы и не удалится из client.images")
	TEST_ASSERT(oldest.eol_complete <= world.time + CHAT_MESSAGE_EOL_FADE, "лишняя реплика висит до своего срока")
	for(var/datum/chatmessage/fx_probe/old as anything in old_messages)
		TEST_ASSERT_EQUAL(old.current_y, 11, "старая реплика не поднялась над новой")
	TEST_ASSERT_EQUAL(newest.stack_excess(old_messages, 2), 0, "угасающие реплики считаются в лимит")

	for(var/datum/chatmessage/fx_probe/old as anything in old_messages)
		old.leave_subsystem()

/// Каждый уход гасит реплику до нуля за время угасания и делает своё движение.
/datum/unit_test/runechat_exit_modes

/datum/unit_test/runechat_exit_modes/Run()
	for(var/mode in RUNECHAT_EXIT_FADE to RUNECHAT_EXIT_LAST)
		var/datum/chatmessage/fx_probe/probe = new(list(SPAN_DRUNK))
		allocated += probe
		probe.exit_mode = mode
		probe.message.alpha = 255
		probe.scheduled_destruction = world.time
		probe.end_of_life()
		TEST_ASSERT_EQUAL(probe.message.alpha, 0, "уход [mode] не погасил реплику")
		TEST_ASSERT_EQUAL(LAZYACCESS(probe.anim_trace, "exit"), mode, "сыграл не тот уход")
		var/matrix/settled = probe.message.transform
		switch(mode)
			if(RUNECHAT_EXIT_FLOAT)
				TEST_ASSERT_EQUAL(probe.message.pixel_z, CHAT_MESSAGE_EXIT_FLOAT_OFFSET, "уплывающая реплика не поднялась")
			if(RUNECHAT_EXIT_SHRINK)
				TEST_ASSERT(abs(settled.a - CHAT_MESSAGE_EXIT_SHRINK_SCALE) < 0.01, "сжатие пришло к масштабу [settled.a]")
			if(RUNECHAT_EXIT_DISPERSE)
				TEST_ASSERT(abs(settled.a - CHAT_MESSAGE_EXIT_DISPERSE_SCALE) < 0.01, "рассеивание пришло к масштабу [settled.a]")
			else
				TEST_ASSERT_EQUAL(probe.message.pixel_z, 0, "угасание сдвинуло реплику")
		probe.leave_subsystem()

/// Фильтры «что показывать»: LOOC, эмоуты, шёпот и свои реплики выключаются по отдельности.
/datum/unit_test/runechat_show_filters

/datum/unit_test/runechat_show_filters/Run()
	var/datum/preferences/prefs = new
	var/mob/living/carbon/human/listener = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/human/other = allocate(/mob/living/carbon/human)
	var/list/looc = list("emote", SPAN_WHISPER, "looc")
	TEST_ASSERT(prefs.runechat_allows(listener, other, list()), "обычная реплика скрыта при обычных настройках")
	TEST_ASSERT(prefs.runechat_allows(listener, listener, list()), "своя реплика скрыта при обычных настройках")

	prefs.see_chat_emotes = FALSE
	prefs.runechat_show_whisper = FALSE
	TEST_ASSERT(!prefs.runechat_allows(listener, other, list("emote", "italics")), "эмоут показан при выключенных эмоутах")
	TEST_ASSERT(!prefs.runechat_allows(listener, other, list(SPAN_WHISPER)), "шёпот показан при выключенном шёпоте")
	TEST_ASSERT(prefs.runechat_allows(listener, other, looc), "LOOC пропал вместе с эмоутами и шёпотом, хотя у него свой выключатель")
	prefs.chat_on_map_looc = FALSE
	TEST_ASSERT(!prefs.runechat_allows(listener, other, looc), "LOOC показан при выключенном LOOC")

	prefs.runechat_show_self = FALSE
	TEST_ASSERT(!prefs.runechat_allows(listener, listener, list()), "своя реплика показана при выключенных своих")
	TEST_ASSERT(prefs.runechat_allows(listener, other, list()), "чужая реплика скрыта вместе со своими")
	qdel(prefs)
