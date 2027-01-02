/// How long the chat message's spawn-in animation will occur for
#define CHAT_MESSAGE_SPAWN_TIME		0.2 SECONDS
/// How long the chat message will exist prior to any exponential decay
#define CHAT_MESSAGE_LIFESPAN		5 SECONDS
/// How long the chat message's end of life fading animation will occur for
#define CHAT_MESSAGE_EOL_FADE		0.7 SECONDS
/// Factor of how much the message index (number of messages) will account to exponential decay
#define CHAT_MESSAGE_EXP_DECAY		0.7
/// Factor of how much height will account to exponential decay
#define CHAT_MESSAGE_HEIGHT_DECAY	0.9
/// Approximate height in pixels of an 'average' line, used for height decay
#define CHAT_MESSAGE_APPROX_LHEIGHT	11
/// Max width of chat message in pixels
#define CHAT_MESSAGE_WIDTH			96
#define CHAT_MESSAGE_WIDTH_NARROW	64
#define CHAT_MESSAGE_WIDTH_WIDE		128
/// Поля тёмной плашки вокруг текста, в пикселях
#define CHAT_MESSAGE_PLATE_PADDING	2
#define CHAT_MESSAGE_PLATE_ALPHA	150
#define CHAT_MESSAGE_EXIT_FLOAT_OFFSET	10
#define CHAT_MESSAGE_EXIT_SHRINK_SCALE	0.3
#define CHAT_MESSAGE_EXIT_DISPERSE_SCALE	1.5
/// Насыщенность приглушённого цвета реплики относительно обычного
#define CHAT_MESSAGE_MUTED_SAT		0.4
/// Яркость обводки «в тон» относительно цвета текста
#define CHAT_MESSAGE_TONE_OUTLINE_LUM	0.3
/// Max length of chat message in characters
#define CHAT_MESSAGE_MAX_LENGTH		110
/// The dimensions of the chat message icons
#define CHAT_MESSAGE_ICON_SIZE 9
/// Maximum precision of float before rounding errors occur (in this context)
#define CHAT_LAYER_Z_STEP			0.0001
/// The number of z-layer 'slices' usable by the chat message layering
#define CHAT_LAYER_MAX_Z			(CHAT_LAYER_MAX - CHAT_LAYER) / CHAT_LAYER_Z_STEP

#define CHAT_MESSAGE_RISE_OFFSET	8
#define CHAT_MESSAGE_RISE_TIME		0.4 SECONDS
#define CHAT_MESSAGE_TYPING_TIME	2 SECONDS
// Масштаб на maptext мылит промежуточные кадры, поэтому хлопок короткий
#define CHAT_MESSAGE_POP_START		0.6
#define CHAT_MESSAGE_POP_OVERSHOOT	1.15
/// Рывок крика мягче хлопка появления: крик повторяется, и сильный рывок раздражает
#define CHAT_MESSAGE_YELL_BUMP	1.07
#define CHAT_MESSAGE_POP_GROW_TIME	0.12 SECONDS
#define CHAT_MESSAGE_POP_SETTLE_TIME	0.1 SECONDS
#define CHAT_MESSAGE_SLIDE_OFFSET	12
#define CHAT_MESSAGE_SLIDE_TIME		0.3 SECONDS
#define CHAT_MESSAGE_DROP_OFFSET	10
#define CHAT_MESSAGE_DROP_TIME		0.5 SECONDS
#define CHAT_MESSAGE_FLASH_TIME		0.5 SECONDS
/// Доля белого во вспышке: целиком белый текст слился бы с обводкой
#define CHAT_MESSAGE_FLASH_WHITE	0.6
/// Эффект речи не отходит от исходного места дальше этого, в пикселях
#define CHAT_MESSAGE_FX_MAX_OFFSET	2
#define CHAT_MESSAGE_FX_ALPHA_ANCHOR	0.001
/// Прозрачность шёпота; под другим эффектом речи шёпот остаётся таким же
#define CHAT_MESSAGE_WHISPER_ALPHA	0.7

#ifdef UNIT_TESTS
#define CHAT_ANIM_TRACE(label, value) LAZYSET(anim_trace, label, value)
#else
#define CHAT_ANIM_TRACE(label, value)
#endif
/**
 * Сколько КАДРОВ печатной машинки рисуется за это время.
 *
 * Каждое присваивание maptext - отдельная растровая поверхность у клиента размером
 * maptext_width * maptext_height * 4 байта, и живёт она столько же, сколько appearance,
 * в который попала. Раньше шаг равнялся world.tick_lag, то есть одна реплика давала СОРОК
 * уникальных поверхностей вместо одной: текст-то на каждом кадре разный.
 *
 * Потолок в восемь кадров сохраняет и длительность анимации, и саму печатную машинку -
 * шаг просто становится крупнее, - но режет число поверхностей впятеро.
 */
#define CHAT_MESSAGE_TYPEWRITER_MAX_FRAMES	8

/**
  * # Chat Message Overlay
  *
  * Datum for generating a message overlay on the map
  */
/datum/chatmessage
	/// The visual element of the chat messsage
	var/image/message
	/// The location in which the message is appearing
	var/atom/message_loc
	/// The client who heard this message
	var/client/owned_by
	/// Contains the scheduled destruction time, used for scheduling EOL
	var/scheduled_destruction
	/// Contains the time that the EOL for the message will be complete, used for qdel scheduling
	var/eol_complete
	/// Contains the approximate amount of lines for height decay
	var/approx_lines
	/// Contains the reference to the next chatmessage in the bucket, used by runechat subsystem
	var/datum/chatmessage/next
	/// Contains the reference to the previous chatmessage in the bucket, used by runechat subsystem
	var/datum/chatmessage/prev
	/// TRUE while this message is registered in SSrunechat
	var/in_runechat_queue = FALSE
	/// TRUE if SSrunechat currently stores this message in second_queue instead of buckets
	var/in_runechat_second_queue = FALSE
	/// Индекс бакета SSrunechat, в который сообщение положили при вставке. BUCKET_POS_NONE, если оно не в колесе.
	/// Пересчитать по scheduled_destruction нельзя: head_offset прыгает вперёд на целое колесо,
	/// а сообщение остаётся лежать в своём слоте. См. тот же var/bucket_pos у /datum/timedevent.
	var/runechat_bucket_pos = BUCKET_POS_NONE
	/// TRUE once we have inserted into owned_by.seen_messages
	var/in_seen_messages = FALSE
	/// TRUE once we have inserted the image into owned_by.images
	var/in_client_images = FALSE
	/// The current index used for adjusting the layer of each sequential chat message such that recent messages will overlay older ones
	var/static/current_z_idx = 0
	/// Current logical integer pixel_y of the message, kept whole to avoid subpixel text rendering
	var/current_y = 0
	/// Спан речи, которым реплика движется над головой (дрожь, опьянение...), или null
	var/speech_fx
	/// Крик: один толчок масштабом поверх эффекта речи
	var/speech_yell = FALSE
	/// Шёпот: полупрозрачен и под чужим эффектом речи
	var/speech_whisper = FALSE
	/// Флаги анимаций по меткам, пишутся только в тестах: так видно, что анимации не обрывают друг друга
	var/list/anim_trace
	/// Непрозрачность по настройке игрока, доля от единицы. Входит и в alpha, и в прозрачность матриц оттенка
	var/opacity_mult = 1
	var/msg_width = CHAT_MESSAGE_WIDTH
	var/exit_mode = RUNECHAT_EXIT_FADE
	var/backdrop = RUNECHAT_BACKDROP_NONE
	/// Ширина текста по замеру клиента, под неё подгоняется плашка
	var/measured_width = 0

/**
  * Constructs a chat message overlay
  *
  * Arguments:
  * * text - The text content of the overlay
  * * target - The target atom to display the overlay at
  * * owner - The mob that owns this overlay, only this mob will be able to view it
  * * language - The language this message was spoken in
  * * extra_classes - Extra classes to apply to the span that holds the text
  * * lifespan - The lifespan of the message in deciseconds
  */
/datum/chatmessage/New(text, atom/target, mob/owner, datum/language/language, list/extra_classes = list(), lifespan = CHAT_MESSAGE_LIFESPAN)
	. = ..()
	if (!istype(target))
		CRASH("Invalid target given for chatmessage")
	if(QDELETED(owner) || !istype(owner) || !owner.client)
		stack_trace("/datum/chatmessage created with [isnull(owner) ? "null" : "invalid"] mob owner")
		qdel(src)
		return
	if(QDELETED(target))
		qdel(src)
		return
	owned_by = owner.client
	RegisterSignal(owned_by, COMSIG_PARENT_QDELETING, PROC_REF(on_parent_qdel))
	read_display_prefs(owned_by.prefs)
	var/complete_text = build_complete_text(text, target, owner, language, extra_classes, owned_by.prefs)
	if(isnull(complete_text))
		qdel(src)
		return
	read_speech_fx(extra_classes)
	lifespan =scale_lifespan(lifespan, owned_by.prefs?.runechat_lifespan_percent)
	generate_image(complete_text, WEAKREF(target), owner.bound_width, owner.bound_height, lifespan)

/datum/chatmessage/Destroy()
	if (owned_by)
		UnregisterSignal(owned_by, COMSIG_PARENT_QDELETING)
		if (in_seen_messages && owned_by.seen_messages)
			LAZYREMOVEASSOC(owned_by.seen_messages, message_loc, src)
			in_seen_messages = FALSE
		if (in_client_images && message)
			owned_by.images.Remove(message)
			in_client_images = FALSE
	owned_by = null
	if(in_runechat_queue)
		leave_subsystem()
	else
		prev = next = null
	message_loc = null
	message = null
	return ..()

/**
  * Calls qdel on the chatmessage when its parent is deleted, used to register qdel signal
  */
/datum/chatmessage/proc/on_parent_qdel()
	qdel(src)

/// Текст реплики со всей разметкой: цвет говорящего, иконки языка и рации, обрезка.
/datum/chatmessage/proc/build_complete_text(text, atom/target, mob/owner, datum/language/language, list/extra_classes, datum/preferences/prefs)
	/// Cached icons to show what language the user is speaking
	var/static/list/language_icons

	// Clip message
	var/maxlen = prefs ? prefs.max_chat_length : CHAT_MESSAGE_MAX_LENGTH
	if (length_char(text) > maxlen)
		text = copytext_char(text, 1, maxlen + 1) + "..." // BYOND index moment

	//SKYRAT CHANGES BEGIND
	// Цвет по умолчанию выводится из имени и лежит в общем кэше: одинаковые имена дают
	// одинаковый цвет, и держать его копию на каждом атоме мира незачем. Личный цвет,
	// назначенный вручную (режимы модульной лазерной винтовки), перебивает кэш и живёт
	// на самом атоме - но только на движимом, турфы своим цветом не говорят.
	var/target_color
	var/manual_color = FALSE
	if(ismovable(target))
		var/atom/movable/movable_target = target
		target_color = movable_target.chat_color
		// Именно непустота, а не !isnull: chat_color = "" - легальный вареедит, и цвет для
		// такого атома всё равно берётся из общего кэша. Считать его ручным значило бы
		// платить color_shift() на каждое курсивное сообщение и никогда не наполнять кэш.
		manual_color = !!target_color
	if(!target_color)
		target_color = GLOB.runechat_color_names[target.name]
	if(!target_color)
		var/mob/speaker = target
		if (ismob(target) && speaker.client?.prefs?.enable_personal_chat_color && speaker.name == speaker.real_name && speaker.name == speaker.client.prefs.real_name)
			target_color = speaker.client.prefs.personal_chat_color
			GLOB.runechat_color_names[target.name] = target_color
		else
			target_color = colorize_string(target.name)
	//SKYRAT CHANGES END
	var/color_mode = prefs?.runechat_color_mode
	if(color_mode == RUNECHAT_COLOR_CUSTOM || color_mode == RUNECHAT_COLOR_MUTED)
		target_color = mode_color(target_color, color_mode, prefs.runechat_custom_color)
		manual_color = TRUE
	var/show_icons = !prefs || prefs.runechat_show_icons

	// Get rid of any URL schemes that might cause BYOND to automatically wrap something in an anchor tag
	var/static/regex/url_scheme = new(@"[A-Za-z][A-Za-z0-9+-\.]*:\/\/", "g")
	text = replacetext(text, url_scheme, "")

	// Reject whitespace
	var/static/regex/whitespace = new(@"^\s*$")
	if (whitespace.Find(text))
		return null

	// Non mobs speakers can be small
	if (!ismob(target))
		extra_classes |= "small"

	var/list/prefixes

	// Append radio icon if from a virtual speaker
	/// Cached chat prefix icons (radio, emote) — use icon() + Scale() for consistent maptext rendering
	var/static/list/chat_prefix_icons
	if (extra_classes.Find("virtual-speaker"))
		if(show_icons)
			var/icon/r_icon = LAZYACCESS(chat_prefix_icons, "radio")
			if (isnull(r_icon))
				r_icon = icon('icons/ui_icons/chat/chat_icons.dmi', icon_state = "radio")
				r_icon.Scale(CHAT_MESSAGE_ICON_SIZE, CHAT_MESSAGE_ICON_SIZE)
				LAZYSET(chat_prefix_icons, "radio", r_icon)
			LAZYADD(prefixes, "\icon[r_icon]")
	else if (extra_classes.Find("emote"))
		var/icon/r_icon = LAZYACCESS(chat_prefix_icons, "emote")
		if (isnull(r_icon))
			r_icon = icon('icons/ui_icons/chat/chat_icons.dmi', icon_state = "emote")
			r_icon.Scale(CHAT_MESSAGE_ICON_SIZE, CHAT_MESSAGE_ICON_SIZE)
			LAZYSET(chat_prefix_icons, "emote", r_icon)
		LAZYADD(prefixes, "\icon[r_icon]")

	// Append language icon if the language uses one
	var/datum/language/language_instance = GLOB.language_datum_instances[language]
	if (show_icons && language_instance?.display_icon(owner))
		var/icon/language_icon = LAZYACCESS(language_icons, language)
		if (isnull(language_icon))
			language_icon = icon(language_instance.icon, icon_state = language_instance.icon_state)
			language_icon.Scale(CHAT_MESSAGE_ICON_SIZE, CHAT_MESSAGE_ICON_SIZE)
			LAZYSET(language_icons, language, language_icon)
		LAZYADD(prefixes, "\icon[language_icon]")

	text = "[prefixes?.Join("&nbsp;")][text]"

	// We dim italicized text to make it more distinguishable from regular text.
	// Затемнение кэшируется тем же ключом - именем; вручную назначенный цвет в общий кэш
	// не пишется, иначе он утёк бы на всех однофамильцев.
	var/tgt_color = target_color
	if(extra_classes.Find("italics"))
		// Ключ кэша разный, а кэш один. Выведенный из имени цвет кэшируется по ИМЕНИ:
		// одинаковые имена дают одинаковый цвет по построению. Назначенный вручную - по
		// самому ЦВЕТУ: по имени он утёк бы на однофамильцев, а по цвету не утекает никуда
		// и при этом перестаёт считать rgb2hsl на каждое курсивное сообщение.
		var/darkened_key = manual_color ? target_color : target.name
		tgt_color = GLOB.runechat_color_names_darkened[darkened_key]
		if(!tgt_color)
			tgt_color = color_shift(target_color, 0.85, 0.85)
			GLOB.runechat_color_names_darkened[darkened_key] = tgt_color

	return compose_text(owner.say_emphasis(text), tgt_color, extra_classes, prefs?.runechat_text_size, prefs?.runechat_font, prefs)

/// Итоговая разметка реплики. MeasureText получает её же, поэтому высота считается по тому же шрифту, размеру и обводке.
/datum/chatmessage/proc/compose_text(text, text_color, list/classes, size_pref, font_pref, datum/preferences/prefs)
	return "<span class='center maptext [classes.Join(" ")]' style='color: [text_color][text_style(classes, size_pref, font_pref)][readability_style(text_color, prefs)]'>[text]</span>"

/// Обводка и тень из настроек. Пусто при обычных: тогда обводку задаёт skin.dmf.
/datum/chatmessage/proc/readability_style(text_color, datum/preferences/prefs)
	. = ""
	if(!prefs)
		return
	var/outline = prefs.runechat_outline
	var/outline_pref = prefs.runechat_outline_color
	if(outline <= 0)
		. += "; -dm-text-outline: 0px"
	else if(outline != 1 || outline_pref != RUNECHAT_OUTLINE_BLACK)
		. += "; -dm-text-outline: [outline]px [outline_color(text_color, outline_pref)]"
	if(prefs.runechat_backdrop == RUNECHAT_BACKDROP_SHADOW)
		. += "; text-shadow: 2px 2px 2px #000000"

/datum/chatmessage/proc/outline_color(text_color, outline_pref)
	switch(outline_pref)
		if(RUNECHAT_OUTLINE_WHITE)
			return "#ffffff"
		if(RUNECHAT_OUTLINE_TONE)
			var/static/list/tone_cache = list()
			. = tone_cache[text_color]
			if(!.)
				. = color_shift(text_color, 1, CHAT_MESSAGE_TONE_OUTLINE_LUM)
				tone_cache[text_color] = .
			return
	return "#000000"

/// Цвет текста по режиму из настроек: свой для всех или приглушённый цвет говорящего.
/datum/chatmessage/proc/mode_color(name_color, color_mode, custom_color)
	switch(color_mode)
		if(RUNECHAT_COLOR_CUSTOM)
			return custom_color
		if(RUNECHAT_COLOR_MUTED)
			var/static/list/muted_cache = list()
			. = muted_cache[name_color]
			if(!.)
				. = color_shift(name_color, CHAT_MESSAGE_MUTED_SAT, 1)
				muted_cache[name_color] = .
			return
	return name_color

/datum/chatmessage/proc/read_display_prefs(datum/preferences/prefs)
	if(!prefs)
		return
	opacity_mult = clamp(prefs.runechat_opacity, RUNECHAT_OPACITY_MIN, RUNECHAT_OPACITY_MAX) / 100
	msg_width = width_px(prefs.runechat_width)
	exit_mode = prefs.runechat_exit
	backdrop = prefs.runechat_backdrop

/datum/chatmessage/proc/width_px(width_pref)
	switch(width_pref)
		if(RUNECHAT_WIDTH_NARROW)
			return CHAT_MESSAGE_WIDTH_NARROW
		if(RUNECHAT_WIDTH_WIDE)
			return CHAT_MESSAGE_WIDTH_WIDE
	return CHAT_MESSAGE_WIDTH

/// Размер и шрифт из настроек. Пусто при обычных настройках: тогда размер задают классы из skin.dmf.
/datum/chatmessage/proc/text_style(list/classes, size_pref, font_pref)
	if(font_pref == RUNECHAT_FONT_TINY5)
		// Пиксельный шрифт чёткий только на своей сетке 6pt, размер у него не меняется
		return "; font-family: \"Tiny5\"; font-size: 6pt; line-height: 1"
	if(size_pref != RUNECHAT_SIZE_SMALL && size_pref != RUNECHAT_SIZE_LARGE)
		return ""
	// Те же размеры, что у классов .maptext, .small, .whisper, .big в skin.dmf
	var/base_px = 7
	if(("small" in classes) || (SPAN_WHISPER in classes))
		base_px = 6
	else if(("big" in classes) || (SPAN_REALLYBIG in classes) || ("extremelybig" in classes) || (SPAN_COMMAND in classes))
		base_px = 8
	// Small Fonts мельче 6px нечитаем на кириллице
	var/size_px = size_pref == RUNECHAT_SIZE_LARGE ? base_px + 2 : max(6, base_px - 1)
	return "; font-size: [size_px]px"

/**
  * Generates a chat message image representation
  *
  * Говорящий и слушатель сюда не передаются: MeasureText спит до ответа клиента, у
  * подвисшего - минутами, и удалённый за это время моб держался бы кадром прока.
  *
  * Arguments:
  * * complete_text - The text content of the overlay, with markup
  * * target_ref - Weakref to the atom to display the overlay at
  * * owner_bound_width - bound_width of the mob that owns this overlay
  * * owner_bound_height - bound_height of the mob that owns this overlay
  * * lifespan - The lifespan of the message in deciseconds
  */
/datum/chatmessage/proc/generate_image(complete_text, datum/weakref/target_ref, owner_bound_width, owner_bound_height, lifespan)
	set waitfor = FALSE
	usr = null

	// Approximate text height
	var/mheight = measure_height(complete_text)
	approx_lines = max(1, mheight / CHAT_MESSAGE_APPROX_LHEIGHT)

	// Translate any existing messages upwards, apply exponential decay factors to timers
	var/atom/target = target_ref.resolve()
	if(isnull(target) || QDELETED(target))
		qdel(src)
		return
	if(isturf(target))
		message_loc = target
	else if(ismovable(target))
		message_loc = get_atom_on_turf(target)
	else
		qdel(src)
		return
	// BLUEMOON EDIT START - sanity check
	// Я БЕЗ ПОНЯТИЯ, как owned_by исчезает в процессе вызова прока и проходит проверку на строке 104
	if(isnull(owned_by) || QDELETED(owned_by))
		return
	// BLUEMOON EDIT END
	if (owned_by.seen_messages)
		make_room(owned_by.seen_messages[message_loc], mheight, owned_by.prefs?.runechat_stack_limit)

	// Reset z index if relevant
	if (current_z_idx >= CHAT_LAYER_MAX_Z)
		current_z_idx = 0

	// Build message image
	var/datum/preferences/prefs = owned_by.prefs
	var/anim_mode = prefs ? prefs.runechat_anim : RUNECHAT_ANIM_NONE
	if(anim_mode == RUNECHAT_ANIM_RANDOM)
		anim_mode = pick(RUNECHAT_ANIM_RISE, RUNECHAT_ANIM_POP, RUNECHAT_ANIM_SLIDE, RUNECHAT_ANIM_DROP, RUNECHAT_ANIM_FLASH)
	var/final_pixel_y = round(owner_bound_height * 0.95)

	message = image(loc = message_loc, layer = CHAT_LAYER + CHAT_LAYER_Z_STEP * current_z_idx++)
	SET_PLANE_EXPLICIT(message, CHAT_PLANE, message_loc)
	message.appearance_flags = APPEARANCE_UI_IGNORE_ALPHA | KEEP_APART
	message.alpha = 0
	message.pixel_y = final_pixel_y
	current_y = final_pixel_y
	apply_layout(mheight, owner_bound_width)
	message.maptext = MAPTEXT(anim_mode == RUNECHAT_ANIM_TYPEWRITER ? "" : complete_text)

	// View the message
	LAZYADDASSOC(owned_by.seen_messages, message_loc, src)
	in_seen_messages = TRUE
	owned_by.images |= message
	in_client_images = TRUE
	run_animations(anim_mode, prefs, lifespan, complete_text)

	// Register with the runechat SS to handle EOL and destruction
	scheduled_destruction = world.time + (lifespan - CHAT_MESSAGE_EOL_FADE)
	enter_subsystem()


/**
 * Поднимает старые реплики над той же головой под новую и ускоряет им угасание.
 * Список идёт от старых к новым: сверх лимита стопки старые уходят сразу, обычным end_of_life.
 */
/datum/chatmessage/proc/make_room(list/old_messages, mheight, stack_limit)
	var/idx = 1
	var/combined_height = approx_lines
	var/to_expire = stack_excess(old_messages, stack_limit)
	for(var/datum/chatmessage/m as anything in old_messages)
		m.shift_up(round(mheight))
		combined_height += m.approx_lines
		if (!m.eol_complete && to_expire > 0)
			to_expire--
			m.expire_now()
			continue

		// When choosing to update the remaining time we have to be careful not to update the
		// scheduled time once the EOL completion time has been set.
		var/sched_remaining = m.scheduled_destruction - world.time
		if (!m.eol_complete)
			var/remaining_time = (sched_remaining) * (CHAT_MESSAGE_EXP_DECAY ** idx++) * (CHAT_MESSAGE_HEIGHT_DECAY ** combined_height)
			m.enter_subsystem(world.time + remaining_time) // push updated time to runechat SS

/// Коробка maptext по выбранной ширине, центровка над говорящим и плашка.
/datum/chatmessage/proc/apply_layout(mheight, owner_bound_width)
	message.maptext_width = msg_width
	// Высота по сетке строки, а не сырой замер: клиент платит за ОБЪЯВЛЕННУЮ коробку
	// (width*height*4) и держит поверхность до конца сессии, а MeasureText отдаёт
	// пиксельную высоту, у которой на одинаковом тексте бывают соседние значения.
	message.maptext_height = CEILING(mheight, CHAT_MESSAGE_APPROX_LHEIGHT)
	message.maptext_x = round((msg_width - owner_bound_width) * -0.5)
	if(backdrop == RUNECHAT_BACKDROP_PLATE)
		message.underlays += make_plate(mheight)

/// Высота текста у клиента при выбранной ширине; ширину запоминает для плашки. MeasureText спит до ответа клиента.
/datum/chatmessage/proc/measure_height(complete_text)
	var/measurement = owned_by.MeasureText(complete_text, null, msg_width)
	measured_width = text2num(copytext(measurement, 1, findtext(measurement, "x")))
	var/height
	WXH_TO_HEIGHT(measurement, height)
	return height

/// Тёмная плашка: растянутый квадрат подложкой, без второй поверхности maptext.
/datum/chatmessage/proc/make_plate(text_height)
	var/text_width = clamp(measured_width, 1, msg_width)
	var/plate_width = text_width + CHAT_MESSAGE_PLATE_PADDING * 2
	var/plate_height = text_height + CHAT_MESSAGE_PLATE_PADDING * 2
	var/left = message.maptext_x + round((msg_width - text_width) / 2) - CHAT_MESSAGE_PLATE_PADDING
	// maptext прижат к верху своей коробки
	var/bottom = message.maptext_height - text_height - CHAT_MESSAGE_PLATE_PADDING
	var/mutable_appearance/plate = mutable_appearance('icons/effects/alphacolors.dmi', "", alpha = CHAT_MESSAGE_PLATE_ALPHA, color = "#000000")
	var/matrix/stretch = matrix()
	stretch.Scale(plate_width / world.icon_size, plate_height / world.icon_size)
	stretch.Translate(left + (plate_width - world.icon_size) / 2, bottom + (plate_height - world.icon_size) / 2)
	plate.transform = stretch
	return plate

/// Сколько старых реплик над головой убрать, чтобы с новой их было не больше лимита. Угасающие не в счёт.
/datum/chatmessage/proc/stack_excess(list/old_messages, limit)
	if(!limit || !length(old_messages))
		return 0
	var/alive = 0
	for(var/datum/chatmessage/old as anything in old_messages)
		if(!old.eol_complete)
			alive++
	return max(0, alive + 1 - limit)

/// Уход раньше срока: то же end_of_life, что по таймеру, и та же уборка через подсистему.
/datum/chatmessage/proc/expire_now()
	scheduled_destruction = world.time
	end_of_life()

/**
  * Applies final animations to overlay CHAT_MESSAGE_EOL_FADE deciseconds prior to message deletion
  * Arguments:
  * * fadetime - The amount of time to animate the message's fadeout for
  */
/datum/chatmessage/proc/end_of_life(fadetime = CHAT_MESSAGE_EOL_FADE)
	eol_complete = scheduled_destruction + fadetime
	// Недоигранное появление и петля эффекта по color подняли бы угасающую реплику обратно: alpha у них общая.
	animate(message)
	CHAT_ANIM_TRACE("eol_stop", TRUE)
	var/anim_flags = ANIMATION_PARALLEL
	play_exit(fadetime, anim_flags)
	CHAT_ANIM_TRACE("eol", anim_flags)
	enter_subsystem(eol_complete) // re-enter the runechat SS with the EOL completion time to QDEL self

/// Анимация ухода по настройке игрока. Любая заканчивается нулевой alpha за то же время.
/datum/chatmessage/proc/play_exit(fadetime, anim_flags)
	CHAT_ANIM_TRACE("exit", exit_mode)
	switch(exit_mode)
		if(RUNECHAT_EXIT_FLOAT)
			animate(message, alpha = 0, pixel_z = message.pixel_z + CHAT_MESSAGE_EXIT_FLOAT_OFFSET, time = fadetime, easing = SINE_EASING | EASE_IN, flags = anim_flags)
			return
		if(RUNECHAT_EXIT_SHRINK, RUNECHAT_EXIT_DISPERSE)
			var/matrix/scaled = matrix()
			scaled.Scale(exit_mode == RUNECHAT_EXIT_SHRINK ? CHAT_MESSAGE_EXIT_SHRINK_SCALE : CHAT_MESSAGE_EXIT_DISPERSE_SCALE)
			animate(message, alpha = 0, transform = scaled, time = fadetime, easing = QUAD_EASING | EASE_IN, flags = anim_flags)
			return
	animate(message, alpha = 0, time = fadetime, flags = anim_flags)

/// Сдвиг вверх под новую реплику. Без ANIMATION_PARALLEL animate() оборвал бы появление и эффект речи.
/datum/chatmessage/proc/shift_up(offset)
	current_y += offset
	var/anim_flags = ANIMATION_PARALLEL
	animate(message, pixel_y = current_y, time = CHAT_MESSAGE_SPAWN_TIME, flags = anim_flags)
	CHAT_ANIM_TRACE("shift", anim_flags)

/// Длительность реплики с учётом настройки игрока, в процентах от обычной.
/datum/chatmessage/proc/scale_lifespan(lifespan, percent)
	if(!isnum(percent))
		return lifespan
	return lifespan * clamp(percent, RUNECHAT_LIFESPAN_PERCENT_MIN, RUNECHAT_LIFESPAN_PERCENT_MAX) / 100

/**
 * Появление, затем эффект речи.
 *
 * pixel_y занят раскладкой (shift_up), alpha - появлением и угасанием. Эффекты двигают
 * pixel_w, pixel_z, transform и color и стартуют после появления, поэтому друг другу не мешают.
 * Появление - единственная анимация без ANIMATION_PARALLEL, оно обязано идти первым.
 */
/datum/chatmessage/proc/run_animations(anim_mode, datum/preferences/prefs, lifespan, complete_text)
	var/fx_on = speech_fx_allowed(prefs)
	var/list/tint = fx_on ? base_tint() : null
	if(tint)
		// Полная матрица сохраняет внешнюю alpha. Нулевой множитель сделал бы реплику невидимой после появления.
		message.color = null
		message.alpha = 255
		message.color = tint
		// Теперь alpha меняет прозрачность внутри матрицы, оставляя внешний множитель единичным.
		message.alpha = 0
	var/appear_time = play_appear(anim_mode, complete_text, lifespan, tint)
	if(fx_on)
		apply_speech_fx(lifespan, appear_time)

/datum/chatmessage/proc/speech_fx_allowed(datum/preferences/prefs)
	if(!speech_fx && !speech_yell)
		return FALSE
	return !prefs || prefs.runechat_speech_fx

/// Эффект речи и толчок крика; LOOC и эмоуты над головой идут без них.
/datum/chatmessage/proc/read_speech_fx(list/classes)
	if("emote" in classes)
		speech_fx = null
		speech_yell = FALSE
		speech_whisper = FALSE
		return
	speech_fx = pick_speech_fx(classes)
	speech_yell = (SPAN_YELL in classes)
	speech_whisper = (SPAN_WHISPER in classes)

/// Время печати: полный текст висит не меньше, чем печатался, и до угасания.
/datum/chatmessage/proc/typewriter_time(lifespan)
	return clamp((lifespan - CHAT_MESSAGE_EOL_FADE) / 2, 0, CHAT_MESSAGE_TYPING_TIME)

/**
 * Запускает анимацию появления и возвращает её длительность.
 *
 * animate(alpha) меняет прозрачность полной матрицы, поэтому проявление идёт до
 * прозрачности оттенка. Внешний множитель alpha перед её установкой должен быть единичным.
 */
/datum/chatmessage/proc/play_appear(anim_mode, complete_text, lifespan = CHAT_MESSAGE_LIFESPAN, list/tint)
	var/rest_alpha = round(255 * (tint ? tint[16] : opacity_mult))
	switch(anim_mode)
		if(RUNECHAT_ANIM_RISE)
			message.pixel_z = -CHAT_MESSAGE_RISE_OFFSET
			animate(message, alpha = rest_alpha, pixel_z = 0, time = CHAT_MESSAGE_RISE_TIME, easing = SINE_EASING | EASE_OUT)
			return CHAT_MESSAGE_RISE_TIME
		if(RUNECHAT_ANIM_TYPEWRITER)
			animate(message, alpha = rest_alpha, time = CHAT_MESSAGE_SPAWN_TIME)
			var/typing_time = typewriter_time(lifespan)
			var/list/steps = typewriter_build_steps(complete_text)
			if(length(steps) < 2 || typing_time < CHAT_MESSAGE_SPAWN_TIME)
				message.maptext = MAPTEXT(complete_text)
				return CHAT_MESSAGE_SPAWN_TIME
			INVOKE_ASYNC(src, PROC_REF(typewriter_reveal), steps, typing_time)
			return typing_time
		if(RUNECHAT_ANIM_POP)
			var/matrix/start = matrix()
			start.Scale(CHAT_MESSAGE_POP_START)
			var/matrix/overshoot = matrix()
			overshoot.Scale(CHAT_MESSAGE_POP_OVERSHOOT)
			message.transform = start
			animate(message, alpha = rest_alpha, transform = overshoot, time = CHAT_MESSAGE_POP_GROW_TIME, easing = QUAD_EASING | EASE_OUT)
			animate(transform = matrix(), time = CHAT_MESSAGE_POP_SETTLE_TIME, easing = SINE_EASING | EASE_IN | EASE_OUT)
			return CHAT_MESSAGE_POP_GROW_TIME + CHAT_MESSAGE_POP_SETTLE_TIME
		if(RUNECHAT_ANIM_SLIDE)
			message.pixel_w = -CHAT_MESSAGE_SLIDE_OFFSET
			animate(message, alpha = rest_alpha, pixel_w = 0, time = CHAT_MESSAGE_SLIDE_TIME, easing = CUBIC_EASING | EASE_OUT)
			return CHAT_MESSAGE_SLIDE_TIME
		if(RUNECHAT_ANIM_DROP)
			message.pixel_z = CHAT_MESSAGE_DROP_OFFSET
			animate(message, pixel_z = 0, time = CHAT_MESSAGE_DROP_TIME, easing = BOUNCE_EASING | EASE_OUT)
			animate(message, alpha = rest_alpha, time = CHAT_MESSAGE_SPAWN_TIME, flags = ANIMATION_PARALLEL)
			return CHAT_MESSAGE_DROP_TIME
		if(RUNECHAT_ANIM_FLASH)
			var/rest_color = tint || (opacity_mult < 1 ? fx_matrix(1, 1, 1) : color_matrix_identity())
			var/white = CHAT_MESSAGE_FLASH_WHITE
			var/keep = 1 - white
			message.color = null
			message.alpha = 255
			// Перекрёстный член сохраняет полную матрицу: иначе её alpha повторно умножилась бы на прозрачность оттенка.
			message.color = list(keep,0,0,CHAT_MESSAGE_FX_ALPHA_ANCHOR, 0,keep,0,0, 0,0,keep,0, 0,0,0,0, white,white,white,0)
			animate(message, color = rest_color, time = CHAT_MESSAGE_FLASH_TIME, easing = QUAD_EASING | EASE_OUT)
			animate(message, alpha = rest_alpha, time = CHAT_MESSAGE_SPAWN_TIME, flags = ANIMATION_PARALLEL)
			return CHAT_MESSAGE_FLASH_TIME
	animate(message, alpha = rest_alpha, time = CHAT_MESSAGE_SPAWN_TIME)
	return CHAT_MESSAGE_SPAWN_TIME

/// Спан речи, который реплика передаёт движением; при нескольких берётся самый заметный.
/datum/chatmessage/proc/pick_speech_fx(list/classes)
	var/static/list/priority = list(
		SPAN_LAST_BREATH, SPAN_PAINED, SPAN_GASP, SPAN_PANT, SPAN_TREMBLE, SPAN_SHIVER, SPAN_GLITCH,
		SPAN_DRUNK, SPAN_SLURRING, SPAN_SLEEPY,
		SPAN_EERIE, SPAN_ANGRY, SPAN_SULTRY, SPAN_SAD, SPAN_COLD, SPAN_CHEERFUL, SPAN_HOARSE, SPAN_MONOTONE,
		SPAN_RADIO_STATIC, SPAN_MUFFLED, SPAN_WHISPER,
	)
	for(var/fx in priority)
		if(fx in classes)
			return fx
	return null

/// Цветовая матрица: множители каналов и прозрачности. Прозрачность уже с учётом настройки игрока и шёпота.
/datum/chatmessage/proc/fx_matrix(r, g, b, a = 1)
	a *= fx_alpha_mult()
	// Диагональную матрицу BYOND сводит к простому цвету с прозрачностью в alpha; неощутимый перекрёстный член держит её матрицей
	var/keep_alpha = a < 1 ? CHAT_MESSAGE_FX_ALPHA_ANCHOR : 0
	return list(r,0,0,keep_alpha, 0,g,0,0, 0,0,b,0, 0,0,0,a, 0,0,0,0)

/datum/chatmessage/proc/fx_alpha_mult()
	return speech_whisper ? opacity_mult * CHAT_MESSAGE_WHISPER_ALPHA : opacity_mult

/// Оттенок, к которому реплика приходит после появления и возвращается в петле эффекта. Шёпот полупрозрачен под любым эффектом.
/datum/chatmessage/proc/base_tint()
	. = speech_fx_tint(speech_fx)
	if(!. && speech_whisper)
		. = fx_matrix(1, 1, 1)

/// Постоянный оттенок реплики с эффектом, null - без оттенка.
/datum/chatmessage/proc/speech_fx_tint(fx)
	switch(fx)
		if(SPAN_SHIVER, SPAN_COLD)
			return fx_matrix(0.8, 0.92, 1)
		if(SPAN_ANGRY)
			return fx_matrix(1, 0.72, 0.68)
		if(SPAN_SAD)
			return fx_matrix(0.78, 0.84, 1, 0.85)
		if(SPAN_EERIE)
			return fx_matrix(0.7, 0.6, 0.85)
		if(SPAN_HOARSE)
			return fx_matrix(0.92, 0.85, 0.75)
		if(SPAN_MUFFLED)
			return fx_matrix(0.75, 0.75, 0.75, 0.85)
		if(SPAN_WHISPER)
			return fx_matrix(1, 1, 1)
		if(SPAN_MONOTONE)
			return list(0.3,0.3,0.3,0, 0.59,0.59,0.59,0, 0.11,0.11,0.11,0, 0,0,0,fx_alpha_mult(), 0,0,0,0)
	return null

/// Сколько повторов петли влезает в остаток жизни реплики. Петли конечные: образ не крутит их после смерти.
/datum/chatmessage/proc/fx_loops(lifespan, delay, period)
	return max(1, round((lifespan - delay) / period))

/// Движение реплики по эффекту речи. Все шаги параллельны появлению, сдвигу и угасанию.
/datum/chatmessage/proc/apply_speech_fx(lifespan, delay)
	var/anim_flags = ANIMATION_PARALLEL
	if(speech_yell)
		var/matrix/bump = matrix()
		bump.Scale(CHAT_MESSAGE_YELL_BUMP)
		animate(message, transform = bump, time = 0.1 SECONDS, delay = delay, easing = QUAD_EASING | EASE_OUT, flags = anim_flags)
		animate(transform = matrix(), time = 0.15 SECONDS, easing = SINE_EASING | EASE_IN)
		CHAT_ANIM_TRACE("yell", anim_flags)
	var/loops
	var/list/tint = base_tint() || fx_matrix(1, 1, 1)
	switch(speech_fx)
		if(SPAN_TREMBLE)
			loops = fx_loops(lifespan, delay, 0.18 SECONDS)
			animate(message, pixel_w = 1, time = 0.06 SECONDS, loop = loops, delay = delay, easing = JUMP_EASING, flags = anim_flags)
			animate(pixel_w = -1, pixel_z = 1, time = 0.06 SECONDS, easing = JUMP_EASING)
			animate(pixel_w = 0, pixel_z = 0, time = 0.06 SECONDS, easing = JUMP_EASING)
		if(SPAN_SHIVER)
			loops = fx_loops(lifespan, delay, 0.8 SECONDS)
			animate(message, pixel_w = 1, time = 0.05 SECONDS, loop = loops, delay = delay, easing = JUMP_EASING, flags = anim_flags)
			animate(pixel_w = -1, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(pixel_w = 1, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(pixel_w = 0, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(pixel_w = 0, time = 0.6 SECONDS)
		if(SPAN_DRUNK)
			loops = fx_loops(lifespan, delay, 3.2 SECONDS)
			// На пиксель: шире игроки читают как "буквы бегают"
			animate(message, pixel_w = 1, pixel_z = 1, time = 0.8 SECONDS, loop = loops, delay = delay, easing = SINE_EASING | EASE_IN | EASE_OUT, flags = anim_flags)
			animate(pixel_w = -1, pixel_z = -1, time = 1.6 SECONDS, easing = SINE_EASING | EASE_IN | EASE_OUT)
			animate(pixel_w = 0, pixel_z = 0, time = 0.8 SECONDS, easing = SINE_EASING | EASE_IN | EASE_OUT)
		if(SPAN_GASP)
			loops = fx_loops(lifespan, delay, 1.2 SECONDS)
			animate(message, color = fx_matrix(1, 1, 1, 0.55), time = 0.35 SECONDS, loop = loops, delay = delay, easing = SINE_EASING, flags = anim_flags)
			animate(color = tint, time = 0.35 SECONDS, easing = SINE_EASING)
			animate(color = tint, time = 0.5 SECONDS)
		if(SPAN_PANT)
			// Два коротких неглубоких вдоха и пауза, как в чате. Ровное качание alpha читается миганием.
			loops = fx_loops(lifespan, delay, 1.3 SECONDS)
			animate(message, color = fx_matrix(1, 1, 1, 0.75), time = 0.12 SECONDS, loop = loops, delay = delay, easing = SINE_EASING, flags = anim_flags)
			animate(color = tint, time = 0.13 SECONDS, easing = SINE_EASING)
			animate(color = fx_matrix(1, 1, 1, 0.75), time = 0.12 SECONDS, easing = SINE_EASING)
			animate(color = tint, time = 0.13 SECONDS, easing = SINE_EASING)
			animate(color = tint, time = 0.8 SECONDS)
		if(SPAN_PAINED)
			loops = fx_loops(lifespan, delay, 2.3 SECONDS)
			animate(message, color = fx_matrix(1, 0.55, 0.55), time = 0.08 SECONDS, loop = loops, delay = delay, easing = QUAD_EASING | EASE_OUT, flags = anim_flags)
			animate(color = tint, time = 0.4 SECONDS, easing = SINE_EASING)
			animate(color = tint, time = 1.8 SECONDS)
		if(SPAN_SLEEPY)
			loops = 1
			animate(message, color = fx_matrix(1, 1, 1, 0.5), pixel_z = -CHAT_MESSAGE_FX_MAX_OFFSET, time = max(1 SECONDS, lifespan - delay), delay = delay, easing = SINE_EASING | EASE_IN, flags = anim_flags)
		if(SPAN_EERIE)
			loops = fx_loops(lifespan, delay, 2.2 SECONDS)
			animate(message, color = fx_matrix(0.7, 0.6, 0.85, 0.35), time = 0.05 SECONDS, loop = loops, delay = delay, easing = JUMP_EASING, flags = anim_flags)
			animate(color = tint, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(color = fx_matrix(0.7, 0.6, 0.85, 0.6), time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(color = tint, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(color = tint, time = 2 SECONDS)
		if(SPAN_ANGRY)
			loops = fx_loops(lifespan, delay, 2.2 SECONDS)
			animate(message, pixel_w = 1, time = 0.05 SECONDS, loop = loops, delay = delay, easing = JUMP_EASING, flags = anim_flags)
			animate(pixel_w = -1, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(pixel_w = 1, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(pixel_w = 0, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(pixel_w = 0, time = 2 SECONDS)
		if(SPAN_SULTRY)
			loops = fx_loops(lifespan, delay, 1.6 SECONDS)
			animate(message, color = fx_matrix(1, 0.8, 0.92), time = 0.8 SECONDS, loop = loops, delay = delay, easing = SINE_EASING | EASE_IN | EASE_OUT, flags = anim_flags)
			animate(color = tint, time = 0.8 SECONDS, easing = SINE_EASING | EASE_IN | EASE_OUT)
		if(SPAN_SAD)
			loops = 1
			animate(message, pixel_z = -1, time = 1.5 SECONDS, delay = delay, easing = SINE_EASING | EASE_IN | EASE_OUT, flags = anim_flags)
		if(SPAN_CHEERFUL)
			loops = fx_loops(lifespan, delay, 1.24 SECONDS)
			animate(message, pixel_z = CHAT_MESSAGE_FX_MAX_OFFSET, time = 0.12 SECONDS, loop = loops, delay = delay, easing = QUAD_EASING | EASE_OUT, flags = anim_flags)
			animate(pixel_z = 0, time = 0.12 SECONDS, easing = QUAD_EASING | EASE_IN)
			animate(pixel_z = 0, time = 1 SECONDS)
		if(SPAN_LAST_BREATH)
			loops = 1
			animate(message, color = fx_matrix(1, 1, 1, 0.3), pixel_z = -CHAT_MESSAGE_FX_MAX_OFFSET, time = max(1 SECONDS, lifespan - delay), delay = delay, easing = QUAD_EASING | EASE_OUT, flags = anim_flags)
		if(SPAN_SLURRING)
			loops = fx_loops(lifespan, delay, 4 SECONDS)
			animate(message, pixel_w = 1, time = 1 SECONDS, loop = loops, delay = delay, easing = SINE_EASING | EASE_IN | EASE_OUT, flags = anim_flags)
			animate(pixel_w = -1, time = 2 SECONDS, easing = SINE_EASING | EASE_IN | EASE_OUT)
			animate(pixel_w = 0, time = 1 SECONDS, easing = SINE_EASING | EASE_IN | EASE_OUT)
		if(SPAN_RADIO_STATIC)
			loops = fx_loops(lifespan, delay, 1.5 SECONDS)
			animate(message, color = fx_matrix(1, 1, 1, 0.45), time = 0.05 SECONDS, loop = loops, delay = delay, easing = JUMP_EASING, flags = anim_flags)
			animate(color = tint, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(color = fx_matrix(1, 1, 1, 0.7), time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(color = tint, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(color = tint, time = 1.3 SECONDS)
		if(SPAN_GLITCH)
			loops = fx_loops(lifespan, delay, 1.8 SECONDS)
			animate(message, color = fx_matrix(1, 1, 1, 0.5), pixel_w = 1, time = 0.05 SECONDS, loop = loops, delay = delay, easing = JUMP_EASING, flags = anim_flags)
			animate(color = tint, pixel_w = -1, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(color = fx_matrix(1, 1, 1, 0.6), pixel_w = 0, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(color = tint, time = 0.05 SECONDS, easing = JUMP_EASING)
			animate(color = tint, time = 1.6 SECONDS)
#ifdef UNIT_TESTS
	if(loops)
		CHAT_ANIM_TRACE("fx", anim_flags)
		CHAT_ANIM_TRACE("fx_loops", loops)
		CHAT_ANIM_TRACE("fx_delay", delay)
		CHAT_ANIM_TRACE("fx_rest_alpha", tint[16])
#endif

/datum/chatmessage/proc/typewriter_reveal(list/steps, typing_time)
	// Число кадров под потолком, а шаг по времени - производный от него, чтобы анимация
	// заняла всё время печати. Считать кадры по world.tick_lag значило платить клиенту
	// поверхностью за каждый: см. CHAT_MESSAGE_TYPEWRITER_MAX_FRAMES.
	var/total_ticks = clamp(CEILING(typing_time / world.tick_lag, 1), 1, CHAT_MESSAGE_TYPEWRITER_MAX_FRAMES)
	var/frame_time = max(world.tick_lag, typing_time / total_ticks)
	var/per_tick = max(1, CEILING(length(steps) / total_ticks, 1))
	var/index = 1
	while(index < length(steps))
		if(!owned_by || QDELETED(src) || !message || eol_complete)
			return
		index = min(index + per_tick, length(steps))
		message.maptext = MAPTEXT(steps[index])
		sleep(frame_time)

/// Кадры печати. Внешний span из compose_text целиком оборачивает каждый кадр: в нём стиль и классы реплики.
/datum/chatmessage/proc/typewriter_build_steps(complete_text)
	var/close_tag = "</span>"
	var/open_tag = ""
	var/inner = complete_text
	var/open_end = findtext(complete_text, ">")
	var/close_start = length(complete_text) - length(close_tag) + 1
	if(findtext(complete_text, "<span", 1, 6) && open_end && open_end < close_start && copytext(complete_text, close_start) == close_tag)
		open_tag = copytext(complete_text, 1, open_end + 1)
		inner = copytext(complete_text, open_end + 1, close_start)
	else
		close_tag = ""

	var/list/tokens = list()
	var/total_chars = length_char(inner)
	var/i = 1
	while(i <= total_chars)
		var/char = copytext_char(inner, i, i + 1)
		var/token_end = i
		if(char == "<")
			token_end = typewriter_scan_until(inner, i, ">", total_chars)
		else if(char == "&")
			token_end = typewriter_scan_until(inner, i, ";")
		else if(char == "\\")
			token_end = typewriter_scan_until(inner, i, "]")
		tokens += copytext_char(inner, i, token_end + 1)
		i = token_end + 1

	var/list/steps = list()
	var/built = ""
	for(var/token in tokens)
		built += token
		steps += "[open_tag][built][close_tag]"
	return steps

/datum/chatmessage/proc/typewriter_scan_until(text, start, stop, max_chars = 64)
	var/limit = min(start + max_chars, length_char(text))
	for(var/j in start + 1 to limit)
		if(copytext_char(text, j, j + 1) == stop)
			return j
	return start

/**
  * Creates a message overlay at a defined location for a given speaker
  *
  * Arguments:
  * * speaker - The atom who is saying this message
  * * message_language - The language that the message is said in
  * * raw_message - The text content of the message
  * * spans - Additional classes to be added to the message
  * * message_mode - Bitflags relating to the mode of the message
  */
/mob/proc/create_chat_message(atom/movable/speaker, datum/language/message_language, raw_message, list/spans, message_mode)
	// Ensure the list we are using, if present, is a copy so we don't modify the list provided to us
	spans = spans ? spans.Copy() : list()

	// Add whisper class for reduced text size in runchat
	if(message_mode == MODE_WHISPER || message_mode == MODE_WHISPER_CRIT)
		spans |= "whisper"

	// Check for virtual speakers (aka hearing a message through a radio)
	var/atom/movable/originalSpeaker = speaker
	if (istype(speaker, /atom/movable/virtualspeaker))
		var/atom/movable/virtualspeaker/v = speaker
		speaker = v.source
		spans |= "virtual-speaker"
	if(isnull(speaker) || QDELETED(speaker))
		return

	// Ignore virtual speaker (most often radio messages) from ourself
	if (originalSpeaker != src && speaker == src)
		return

	// Lag switch: runechat is pure cosmetics and every viewer generates its own
	// message image, so it is the first thing to go when the server is dying
	if(SSlag_switch.measures[DISABLE_RUNECHAT] && !HAS_TRAIT(speaker, TRAIT_BYPASS_MEASURES))
		return
	if(SSlag_switch.measures[DISABLE_DEAD_RUNECHAT] && stat == DEAD && !client?.holder)
		return
	if(client?.prefs && !client.prefs.runechat_allows(src, speaker, spans))
		return
	//Skyrat changes
	// Дедчат не использует игровые языки: его реплики не заменяются неразборчивым звуком.
	if(!message_language && !("deadsay" in spans) && (lang_treat(speaker, message_language, raw_message, spans, null, TRUE) == "makes a strange sound.") && !("emote" in spans))
		var/nospeak = "makes a strange sound."
		new /datum/chatmessage(nospeak, speaker, src, message_language, list("emote", "italics"))
	else if(message_language)
		new /datum/chatmessage(lang_treat(speaker, message_language, raw_message, spans, null, TRUE), speaker, src, message_language, spans)
	else
		new /datum/chatmessage(raw_message, speaker, src, message_language, spans)
	//End of skyrat changes

/// Фильтры «что показывать» из настроек рунчата. Шёпот здесь уже помечен спаном по режиму речи.
/datum/preferences/proc/runechat_allows(mob/listener, atom/speaker, list/spans)
	if("looc" in spans)
		return chat_on_map_looc
	if(("emote" in spans) && !see_chat_emotes)
		return FALSE
	if(!runechat_show_whisper && (SPAN_WHISPER in spans))
		return FALSE
	if(!runechat_show_self && speaker == listener)
		return FALSE
	return TRUE

/// Пример реплики виден только на карте: в лобби показывать её негде.
/datum/preferences/proc/runechat_preview_available(mob/user)
	return !isnull(user) && !isnewplayer(user) && !isnull(get_turf(user))

/// Реплика с текущими настройками рунчата над своим мобом, только своему клиенту.
/datum/preferences/proc/show_runechat_preview(mob/user)
	if(!user?.client || !runechat_preview_available(user) || !COOLDOWN_FINISHED(src, runechat_preview_cooldown))
		return FALSE
	COOLDOWN_START(src, runechat_preview_cooldown, RUNECHAT_PREVIEW_COOLDOWN)
	new /datum/chatmessage(RUNECHAT_PREVIEW_TEXT, user, user, null, list(SPAN_TREMBLE))
	return TRUE

// Tweak these defines to change the available color ranges
#define CM_COLOR_SAT_MIN	0.6
#define CM_COLOR_SAT_MAX	0.7
#define CM_COLOR_LUM_MIN	0.65
#define CM_COLOR_LUM_MAX	0.75

/**
  * Gets a color for a name, will return the same color for a given string consistently within a round.atom
  *
  * Note that this proc aims to produce pastel-ish colors using the HSL colorspace. These seem to be favorable for displaying on the map.
  *
  * Arguments:
  * * name - The name to generate a color for
  * * sat_shift - A value between 0 and 1 that will be multiplied against the saturation
  * * lum_shift - A value between 0 and 1 that will be multiplied against the luminescence
  */
/datum/chatmessage/proc/colorize_string(name, sat_shift = 1, lum_shift = 1)
	// seed to help randomness
	var/static/rseed = rand(1,26)

	// get hsl using the selected 6 characters of the md5 hash
	var/hash = copytext(md5(name + GLOB.round_id), rseed, rseed + 6)
	var/h = hex2num(copytext(hash, 1, 3)) * (360 / 255)
	var/s = (hex2num(copytext(hash, 3, 5)) >> 2) * ((CM_COLOR_SAT_MAX - CM_COLOR_SAT_MIN) / 63) + CM_COLOR_SAT_MIN
	var/l = (hex2num(copytext(hash, 5, 7)) >> 2) * ((CM_COLOR_LUM_MAX - CM_COLOR_LUM_MIN) / 63) + CM_COLOR_LUM_MIN

	// adjust for shifts
	s *= clamp(sat_shift, 0, 1)
	l *= clamp(lum_shift, 0, 1)

	// convert to rgb
	var/h_int = round(h/60) // mapping each section of H to 60 degree sections
	var/c = (1 - abs(2 * l - 1)) * s
	var/x = c * (1 - abs((h / 60) % 2 - 1))
	var/m = l - c * 0.5
	x = (x + m) * 255
	c = (c + m) * 255
	m *= 255
	//Skyrat changes begin
	var/final_val
	switch(h_int)
		if(0)
			final_val = "#[num2hex(c, 2)][num2hex(x, 2)][num2hex(m, 2)]"
		if(1)
			final_val = "#[num2hex(x, 2)][num2hex(c, 2)][num2hex(m, 2)]"
		if(2)
			final_val = "#[num2hex(m, 2)][num2hex(c, 2)][num2hex(x, 2)]"
		if(3)
			final_val = "#[num2hex(m, 2)][num2hex(x, 2)][num2hex(c, 2)]"
		if(4)
			final_val = "#[num2hex(x, 2)][num2hex(m, 2)][num2hex(c, 2)]"
		if(5)
			final_val = "#[num2hex(c, 2)][num2hex(m, 2)][num2hex(x, 2)]"

	GLOB.runechat_color_names[name] = final_val
	return final_val
	//End of skyrat changes

//Skyrat changes begin
/datum/chatmessage/proc/color_shift(color, sat_shift = 1, lum_shift = 1)
	var/list/HSL = rgb2hsl(hex2num(copytext(color, 2, 4)), hex2num(copytext(color, 4, 6)), hex2num(copytext(color, 6, 8)))
	HSL[2] = HSL[2] * sat_shift
	HSL[3] = HSL[3] * lum_shift
	var/list/RGB = hsl2rgb(arglist(HSL))
	return "#[num2hex(RGB[1],2)][num2hex(RGB[2],2)][num2hex(RGB[3],2)]"

//End of skyrat changes

#undef CHAT_ANIM_TRACE
