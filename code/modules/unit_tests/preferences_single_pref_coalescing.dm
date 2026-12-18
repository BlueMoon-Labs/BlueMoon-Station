/**
 * Склейка одиночных записей в savefile префов.
 *
 * Запись savefile синхронная: она морозит весь процесс, а не только вызывающего.
 * Раунд 10137 дал 6230 таких заморозок на 32.8 секунды - 30-34% всего дрифта спайков;
 * после того как панель tgui и прогресс лоадаута перевели с полного save_preferences
 * (~124 WRITE_FILE) на запись одного ключа, раунд 10146 дал 3712 на 21.1 секунды, то
 * есть 23% дрифта. Записей стало вдвое меньше, а средняя цена ОДНОЙ выросла с 5.3 до
 * 5.7 мс: значит платим не за WRITE_FILE, а за ОТКРЫТИЕ файла, и резать надо число
 * открытий. Отсюда буфер склейки - поток правок копится в памяти и уходит на диск
 * одним открытием.
 *
 * Тесты гоняют чистые функции решения и ту половину save_single_pref, которая на диск
 * не ходит вовсе: буфер и таймер. Живой мир и savefile им не нужны.
 */

/**
 * Буфер обязан схлопывать повтор ключа и копить разные ключи.
 *
 * Швабра (mop.dm) дёргает прогресс лоадаута на КАЖДУЮ отмытую плитку, панель tgui шлёт
 * состояние чата раз в три секунды. Оба потока - это один и тот же ключ снова и снова:
 * на диск обязана уходить только последняя версия.
 */
/datum/unit_test/preferences_single_pref_absorb

/datum/unit_test/preferences_single_pref_absorb/Run()
	var/list/pending = list()

	TEST_ASSERT(!pref_pending_absorb(pending, "tgui_panel_state", "{\"v\":1}"), "первая запись ключа не может считаться склейкой")
	TEST_ASSERT_EQUAL(length(pending), 1, "первая запись не попала в буфер")

	TEST_ASSERT(pref_pending_absorb(pending, "tgui_panel_state", "{\"v\":2}"), "повтор ключа обязан отчитаться о склейке")
	TEST_ASSERT_EQUAL(length(pending), 1, "повтор ключа раздул буфер вместо склейки")
	TEST_ASSERT_EQUAL(pending["tgui_panel_state"], "{\"v\":2}", "склейка обязана оставить последнее значение, а не первое")

	TEST_ASSERT(!pref_pending_absorb(pending, "tgui_panel_theme", "dark"), "другой ключ не является склейкой")
	TEST_ASSERT_EQUAL(length(pending), 2, "разные ключи обязаны копиться в одном буфере: это одно открытие файла на оба")

	// Наличие проверяется по КЛЮЧУ, а не по значению: null в DM не равен нулю и не
	// отличим от отсутствующего ключа, если смотреть на pending[key].
	TEST_ASSERT(!pref_pending_absorb(pending, "ticket_nickname", null), "новый ключ со значением null принят за уже лежащий в буфере")
	TEST_ASSERT_EQUAL(length(pending), 3, "ключ со значением null не попал в буфер")
	TEST_ASSERT(pref_pending_absorb(pending, "ticket_nickname", null), "повтор ключа со значением null не опознан как склейка")
	TEST_ASSERT_EQUAL(length(pending), 3, "повтор ключа со значением null раздул буфер")

	// Мусор на входе не должен ронять запись префов.
	TEST_ASSERT(!pref_pending_absorb(null, "tgui_panel_state", "x"), "отсутствие буфера обязано вернуть FALSE, а не рантайм")
	TEST_ASSERT(!pref_pending_absorb(pending, null, "x"), "пустой ключ обязан вернуть FALSE")
	TEST_ASSERT_EQUAL(length(pending), 3, "пустой ключ попал в буфер")

/**
 * Решение о переносе отложенной записи.
 *
 * Перенос обязан быть ограниченным: без крайнего срока игрок, который правит настройки
 * чаще окна склейки, перевзводит таймер бесконечно и не сохраняется до самого логаута.
 * Незаряженный срок (0 или null) при этом НЕ считается истёкшим - иначе первая же
 * правка после зарядки таймера намертво прибивала бы сброс к старому таймеру.
 */
/datum/unit_test/preferences_single_pref_defer_decision

/datum/unit_test/preferences_single_pref_defer_decision/Run()
	TEST_ASSERT_EQUAL(pref_defer_decision(null, 0, 100), PREF_DEFER_ARM, "пустая очередь обязана заряжать таймер")
	TEST_ASSERT_EQUAL(pref_defer_decision("timer_id", 200, 100), PREF_DEFER_RESCHEDULE, "правка до крайнего срока обязана переносить сброс")
	TEST_ASSERT_EQUAL(pref_defer_decision("timer_id", 100, 100), PREF_DEFER_KEEP, "ровно на крайнем сроке перенос уже запрещён")
	TEST_ASSERT_EQUAL(pref_defer_decision("timer_id", 99, 100), PREF_DEFER_KEEP, "после крайнего срока перенос запрещён")
	TEST_ASSERT_EQUAL(pref_defer_decision("timer_id", 0, 100), PREF_DEFER_RESCHEDULE, "нулевой (незаряженный) срок нельзя считать истёкшим")
	TEST_ASSERT_EQUAL(pref_defer_decision("timer_id", null, 100), PREF_DEFER_RESCHEDULE, "null-срок нельзя считать истёкшим: null не равен нулю")

/**
 * Буферизация на живом датуме префов: склейка, перенос сброса и крайний срок.
 *
 * Гоняется buffer_single_pref - половина save_single_pref без единого похода на диск.
 * Путь до savefile проверять тут нечем и незачем: он отличается от старого только тем,
 * что открывает файл один раз на весь буфер.
 */
/datum/unit_test/preferences_single_pref_deferral

/datum/unit_test/preferences_single_pref_deferral/Run()
	var/datum/preferences/prefs = new

	prefs.buffer_single_pref("tgui_panel_state", "{\"v\":1}")
	TEST_ASSERT_NOTNULL(prefs.single_pref_queue, "первая одиночная запись не зарядила сброс буфера")
	TEST_ASSERT_EQUAL(length(prefs.pending_single_prefs), 1, "первая одиночная запись не попала в буфер")
	var/first_timer = prefs.single_pref_queue
	var/first_deadline = prefs.single_pref_queue_deadline
	TEST_ASSERT(first_deadline > world.time, "крайний срок сброса буфера не выставлен")

	prefs.buffer_single_pref("tgui_panel_state", "{\"v\":2}")
	TEST_ASSERT_EQUAL(length(prefs.pending_single_prefs), 1, "повтор того же ключа не схлопнулся в буфере")
	TEST_ASSERT_NOTEQUAL(prefs.single_pref_queue, first_timer, "правка до крайнего срока не перенесла сброс буфера")
	TEST_ASSERT_EQUAL(prefs.single_pref_queue_deadline, first_deadline, "перенос сдвинул крайний срок сброса буфера")

	prefs.buffer_single_pref("tgui_panel_theme", "dark")
	TEST_ASSERT_EQUAL(length(prefs.pending_single_prefs), 2, "разные ключи обязаны уехать на диск одним открытием файла")

	// Крайний срок наступил: заряженный таймер обязан доработать как есть.
	prefs.single_pref_queue_deadline = world.time - 1
	var/pinned_timer = prefs.single_pref_queue
	prefs.buffer_single_pref("tgui_panel_state", "{\"v\":3}")
	TEST_ASSERT_EQUAL(prefs.single_pref_queue, pinned_timer, "сброс буфера перенесли после крайнего срока")
	TEST_ASSERT_EQUAL(prefs.pending_single_prefs["tgui_panel_state"], "{\"v\":3}", "правка после крайнего срока не попала в буфер")

	// Тест не должен оставлять за собой запись на диск.
	deltimer(prefs.single_pref_queue)
	prefs.single_pref_queue = null
	prefs.pending_single_prefs = null
	qdel(prefs)

/**
 * Ленивый ключ своего сброса не заводит и уезжает с чужим.
 *
 * Остаток минут до М$ писался отдельным открытием savefile на каждое начисление
 * каждому живому игроку. Ленивый ключ ждёт ближайшего сброса этого игрока.
 */
/datum/unit_test/preferences_single_pref_lazy_waits_for_flush

/datum/unit_test/preferences_single_pref_lazy_waits_for_flush/Run()
	var/datum/preferences/prefs = new

	prefs.buffer_single_pref("metadollar_minute_pool", 12, lazy = TRUE)
	TEST_ASSERT_EQUAL(LAZYACCESS(prefs.pending_single_prefs, "metadollar_minute_pool"), 12, "ленивый ключ не попал в буфер")
	TEST_ASSERT_NULL(prefs.single_pref_queue, "ленивый ключ завёл свой сброс - это лишнее открытие savefile")

	prefs.buffer_single_pref("metadollar_minute_pool", 30, lazy = TRUE)
	TEST_ASSERT_EQUAL(prefs.pending_single_prefs["metadollar_minute_pool"], 30, "повтор ленивого ключа не схлопнулся до последнего значения")
	TEST_ASSERT_NULL(prefs.single_pref_queue, "повтор ленивого ключа завёл сброс")

	prefs.buffer_single_pref("tgui_panel_theme", "dark")
	TEST_ASSERT_NOTNULL(prefs.single_pref_queue, "обычный ключ после ленивого не завёл сброс")
	TEST_ASSERT_EQUAL(length(prefs.pending_single_prefs), 2, "ленивый ключ не уедет вместе с обычным")

	deltimer(prefs.single_pref_queue)
	prefs.single_pref_queue = null
	prefs.pending_single_prefs = null
	qdel(prefs)

/**
 * Полная запись префов уже в очереди - второй таймер заводить нельзя.
 *
 * Полный save_preferences открывает тот же самый savefile и дописывает буфер в конце,
 * так что отдельный сброс был бы ВТОРЫМ открытием на того же игрока за те же секунды.
 */
/datum/unit_test/preferences_single_pref_reuses_full_save_queue

/datum/unit_test/preferences_single_pref_reuses_full_save_queue/Run()
	var/datum/preferences/prefs = new
	// Не настоящий таймер: buffer_single_pref обязан выйти раньше, чем дойдёт до
	// deltimer, а Destroy на мусорном id безопасен (deltimer не находит его и молчит).
	prefs.pref_queue = "фиктивный id полной записи"

	prefs.buffer_single_pref("tgui_panel_state", "{\"v\":1}")
	TEST_ASSERT_EQUAL(length(prefs.pending_single_prefs), 1, "правка не попала в буфер при заряженной полной записи")
	TEST_ASSERT_NULL(prefs.single_pref_queue, "при заряженной полной записи завели второй таймер - это второе открытие savefile")
	TEST_ASSERT_EQUAL(prefs.single_pref_queue_deadline, 0, "при заряженной полной записи выставили крайний срок сброса буфера")

	prefs.pref_queue = null
	prefs.pending_single_prefs = null
	qdel(prefs)

/**
 * Сброс буфера обязан донести до диска КАЖДЫЙ накопленный ключ.
 *
 * Тут проверяется ровно то, ради чего склейка и затевалась: два ключа, одно открытие
 * savefile, оба значения на месте. Ключ в WRITE_FILE(target[key], value) - переменная,
 * а не литерал; если бы индексирование savefile переменной работало иначе, состояние
 * панели чата тихо перестало бы сохраняться, и заметили бы это только игроки.
 *
 * Единственный тест здесь, который трогает диск. Файл создаётся и удаляется до
 * ассертов: TEST_ASSERT делает return, и уборка после упавшего ассерта не выполнится.
 */
/datum/unit_test/preferences_single_pref_flush

/datum/unit_test/preferences_single_pref_flush/Run()
	var/datum/preferences/prefs = new
	prefs.load_path("unit_test_single_pref_flush")

	// Файл нужен текущей версии, иначе сброс уходит полной записью.
	prefs.save_preferences(bypass_cooldown = TRUE, silent = TRUE)

	prefs.tgui_panel_theme = "dark"
	prefs.buffer_single_pref("tgui_panel_theme", "dark")
	prefs.tgui_panel_state = "{\"v\":7}"
	prefs.save_single_pref("tgui_panel_state", "{\"v\":7}", immediate = TRUE)

	var/leftover_keys = length(prefs.pending_single_prefs)
	var/leftover_timer = prefs.single_pref_queue

	var/savefile/readback = prefs.open_player_save()
	readback.cd = "/"
	var/written_theme
	var/written_state
	READ_FILE(readback["tgui_panel_theme"], written_theme)
	READ_FILE(readback["tgui_panel_state"], written_state)
	readback = null
	fdel("[prefs.path].json")
	fdel("[prefs.path].json.recovery")
	fdel(prefs.path)
	qdel(prefs)

	TEST_ASSERT_EQUAL(leftover_keys, 0, "сброс буфера не опустошил буфер: следующая запись ушла бы на диск повторно")
	TEST_ASSERT_NULL(leftover_timer, "сброс буфера не снял свой таймер")
	TEST_ASSERT_EQUAL(written_theme, "dark", "ключ, положенный в буфер первым, не доехал до диска")
	TEST_ASSERT_EQUAL(written_state, "{\"v\":7}", "ключ, положенный в буфер последним, не доехал до диска")

/// Запись персонажа открывает тот же файл и забирает буфер в корень; экспорт буфер не трогает.
/datum/unit_test/preferences_save_character_flushes_single_prefs

/datum/unit_test/preferences_save_character_flushes_single_prefs/Run()
	var/datum/preferences/prefs = new
	prefs.load_path("unit_test_save_character_single_prefs")
	prefs.save_preferences(bypass_cooldown = TRUE, silent = TRUE)

	prefs.buffer_single_pref("metadollar_minute_pool", 42, lazy = TRUE)
	prefs.save_character(bypass_cooldown = TRUE, silent = TRUE, export = TRUE, update_active_preset = FALSE)
	var/kept_on_export = LAZYACCESS(prefs.pending_single_prefs, "metadollar_minute_pool")
	prefs.save_character(bypass_cooldown = TRUE, silent = TRUE, update_active_preset = FALSE)
	var/leftover_keys = length(prefs.pending_single_prefs)

	var/datum/player_save_json/account/reader = new(prefs.path)
	var/datum/player_save_document/readback = reader.snapshot(null, FALSE)
	var/written_pool = readback?.read("metadollar_minute_pool")
	fdel(copytext(prefs.path, 1, findlasttext(prefs.path, "/") + 1))
	prefs.path = null
	qdel(prefs)

	TEST_ASSERT_EQUAL(kept_on_export, 42, "экспорт персонажа забрал буфер одиночных ключей")
	TEST_ASSERT_EQUAL(leftover_keys, 0, "запись персонажа не забрала буфер одиночных ключей")
	TEST_ASSERT_EQUAL(written_pool, 42, "ленивый ключ не доехал до диска с записью персонажа")

/// Настройка, положенная через буфер, обязана лечь в savefile так же, как её кладёт
/// полная запись, и пережить следующую полную запись.
/datum/unit_test/preferences_single_pref_var_matches_full_save

/datum/unit_test/preferences_single_pref_var_matches_full_save/Run()
	var/datum/preferences/prefs = new
	prefs.load_path("unit_test_single_pref_var")

	prefs.outline_color = "#ff0000"
	prefs.save_preferences(bypass_cooldown = TRUE, silent = TRUE)

	prefs.tgui_fancy = FALSE
	prefs.max_chat_length = 123
	prefs.windowflashing = FALSE
	prefs.outline_color = null

	prefs.save_pref_var("tgui_fancy")
	prefs.save_pref_var("max_chat_length")
	prefs.save_pref_var("outline_color")
	prefs.save_pref_var("windowflashing", "windowflash")

	var/buffered_keys = length(prefs.pending_single_prefs)
	prefs.flush_single_prefs()

	var/savefile/readback = prefs.open_player_save()
	readback.cd = "/"
	var/buffered_fancy
	var/buffered_length
	var/buffered_flash
	var/buffered_outline
	var/buffered_version
	READ_FILE(readback["tgui_fancy"], buffered_fancy)
	READ_FILE(readback["max_chat_length"], buffered_length)
	READ_FILE(readback["windowflash"], buffered_flash)
	READ_FILE(readback["outline_color"], buffered_outline)
	READ_FILE(readback["version"], buffered_version)
	readback = null

	prefs.save_preferences(bypass_cooldown = TRUE, silent = TRUE)

	var/savefile/after_full = prefs.open_player_save()
	after_full.cd = "/"
	var/full_fancy
	var/full_length
	var/full_flash
	var/full_outline
	var/full_version
	READ_FILE(after_full["tgui_fancy"], full_fancy)
	READ_FILE(after_full["max_chat_length"], full_length)
	READ_FILE(after_full["windowflash"], full_flash)
	READ_FILE(after_full["outline_color"], full_outline)
	READ_FILE(after_full["version"], full_version)
	after_full = null

	var/leftover_keys = length(prefs.pending_single_prefs)
	fdel("[prefs.path].json")
	fdel("[prefs.path].json.recovery")
	fdel(prefs.path)
	qdel(prefs)

	TEST_ASSERT_EQUAL(buffered_keys, 4, "одиночная запись по имени переменной не попала в буфер")
	TEST_ASSERT_EQUAL(leftover_keys, 0, "буфер не опустел после сброса и полной записи")

	TEST_ASSERT(buffered_version > 0, "затравочная полная запись не положила версию savefile")
	TEST_ASSERT_EQUAL(buffered_version, full_version, "сброс буфера изменил версию savefile")

	TEST_ASSERT_EQUAL(buffered_fancy, FALSE, "буфер не донёс tgui_fancy до savefile")
	TEST_ASSERT_EQUAL(buffered_length, 123, "буфер не донёс max_chat_length до savefile")
	TEST_ASSERT_EQUAL(buffered_flash, FALSE, "буфер не донёс windowflashing до ключа windowflash")
	TEST_ASSERT_NULL(buffered_outline, "буфер подменил легальный null в outline_color")

	TEST_ASSERT_EQUAL(full_fancy, buffered_fancy, "полная запись поверх изменила tgui_fancy")
	TEST_ASSERT_EQUAL(full_length, buffered_length, "полная запись поверх изменила max_chat_length")
	TEST_ASSERT_EQUAL(full_flash, buffered_flash, "полная запись поверх изменила windowflash")
	TEST_ASSERT_EQUAL(full_outline, buffered_outline, "полная запись поверх изменила outline_color")

/// Сброс буфера в файл старой версии уходит полной записью: поднимает версию и пишет все ключи.
/datum/unit_test/preferences_single_pref_flush_migrates_stale_file

/datum/unit_test/preferences_single_pref_flush_migrates_stale_file/Run()
	var/datum/preferences/prefs = new
	prefs.load_path("unit_test_single_pref_stale")
	var/savefile/seed = new /savefile(prefs.path)
	seed.cd = "/"
	WRITE_FILE(seed["version"], 79)
	seed = null

	prefs.clientfps = 77
	prefs.max_chat_length = 321
	prefs.save_pref_var("max_chat_length")
	prefs.flush_single_prefs()

	var/savefile/readback = prefs.open_player_save()
	readback.cd = "/"
	var/version_after
	var/unbuffered_after
	var/buffered_after
	READ_FILE(readback["version"], version_after)
	READ_FILE(readback["clientfps"], unbuffered_after)
	READ_FILE(readback["max_chat_length"], buffered_after)
	readback = null
	fdel("[prefs.path].json")
	fdel("[prefs.path].json.recovery")
	fdel(prefs.path)
	qdel(prefs)

	TEST_ASSERT(version_after > 0, "сброс буфера в файл поддерживаемой старой версии обязан уходить полной записью и поднимать версию")
	TEST_ASSERT_EQUAL(unbuffered_after, 77, "полная запись из сброса обязана положить и небуферизованные ключи")
	TEST_ASSERT_EQUAL(buffered_after, 321, "буферизованный ключ обязан дойти до файла и через полную запись")

/// Значение берётся из переменной, а не из аргумента, и берётся последнее.
/datum/unit_test/preferences_single_pref_var_reads_variable

/datum/unit_test/preferences_single_pref_var_reads_variable/Run()
	var/datum/preferences/prefs = new
	prefs.load_path("unit_test_single_pref_reads")

	prefs.tgui_panel_theme = "light"
	prefs.save_pref_var("tgui_panel_theme")
	TEST_ASSERT_EQUAL(prefs.pending_single_prefs["tgui_panel_theme"], "light", "в буфер попало не значение переменной")

	prefs.tgui_panel_theme = "dark"
	prefs.save_pref_var("tgui_panel_theme")
	TEST_ASSERT_EQUAL(length(prefs.pending_single_prefs), 1, "повтор ключа раздул буфер вместо склейки")
	TEST_ASSERT_EQUAL(prefs.pending_single_prefs["tgui_panel_theme"], "dark", "склейка оставила устаревшее значение переменной")

	prefs.windowflashing = FALSE
	prefs.save_pref_var("windowflashing", "windowflash")
	TEST_ASSERT_EQUAL(prefs.pending_single_prefs["windowflash"], FALSE, "ключ с переименованием взял значение не из своей переменной")
	TEST_ASSERT(!("windowflashing" in prefs.pending_single_prefs), "ключ записан под именем переменной, а полная запись пишет его в windowflash")

	deltimer(prefs.single_pref_queue)
	prefs.single_pref_queue = null
	prefs.pending_single_prefs = null
	qdel(prefs)

/// Каждый ключ одиночной записи обязан писаться и полным путём.
/datum/unit_test/preferences_single_pref_keys_match_full_save

/datum/unit_test/preferences_single_pref_keys_match_full_save/Run()
	var/list/buffered_keys = list(
		"toggles", "mentor_toggles", "chat_toggles", "cit_toggles", "deadmin", "hotkeys",
		"ambientocclusion", "ash_storm_particles", "widescreenpref", "fullscreen", "auto_fit_viewport", "outline_enabled",
		"screentip_pref", "screentip_images", "tgui_fancy", "tgui_lock", "chat_on_map", "chat_on_map_looc",
		"see_chat_non_mob", "see_chat_emotes", "hud_toggle_flash", "mood_vignette", "view_pixelshift",
		"parallax", "clientfps", "runechat_anim", "runechat_speech_fx", "runechat_lifespan_percent", "runechat_text_size", "runechat_font", "runechat_backdrop", "runechat_outline", "runechat_outline_color", "runechat_opacity", "runechat_color_mode", "runechat_custom_color", "runechat_width", "runechat_exit", "runechat_stack_limit", "runechat_show_whisper", "runechat_show_self", "runechat_show_icons", "windowflash", "windownoise", "examine_headshots", "auto_capitalize_enabled",
		"action_buttons_hide_on_spawn", "autostand", "long_strip_menu", "shift_invites", "disable_combat_cursor",
		"disable_combat_mouse_lock", "ticket_nickname", "adminhelp_windowflash",
		"screenshake", "damagescreenshake", "recoil_screenshake",
		"outline_color", "screentip_color", "hud_toggle_color", "max_chat_length", "lighting_blur", "visibility_fade", "visibility_transition",
		"preferred_chaos_level", "tgui_input_mode", "tgui_input_verbs", "UI_style",
		"ghost_form", "ghost_orbit", "ghost_accs", "ghost_others", "ooccolor", "aooccolor", "custom_colors",
		"arousable", "sexknotting",
		"sound_reverb", "sound_volume_master", "sound_volume_buttons", "sound_volume_midi", "sound_volume_ambience", "sound_volume_ship_ambience", "sound_volume_announcements",
		"sound_volume_bark", "sound_volume_prayers", "sound_volume_adminhelp", "sound_volume_instruments",
		"sound_volume_jukeboxes", "sound_volume_personal_jukeboxes", "sound_volume_emote", "sound_volume_heretic_dance", "sound_volume_heretic_sky",
		"sound_volume_mentorhelp", "sound_volume_fax",
		"modern_button_shape", "modern_ui_language", "ui_decoration_level", "collapse_empty_character_slots",
		"enable_tips", "tip_delay", "lastchangelog", "lastchangelog_date", "menuoptions", "inquisitive_ghost",
		"chem_dispenser_classic_view", "chem_dispenser_use_reagent_color", "chem_dispenser_show_icons",
		"chem_dispenser_alphabetical_sort",
		"tgui_panel_state", "tgui_panel_theme",
		"bm_lobby_show_nsfw", "bm_lobby_show_admin_bg", "bm_disclaimer_accepted", "antag_opt_in_notice_seen", "antag_objective_style",
		"use_arousal_multiplier", "arousal_multiplier", "use_moaning_multiplier", "moaning_multiplier",
		"custom_verb_consent", "show_heart_over_self", "interaction_effect", "block_partner_pixel_shift",
	)

	var/datum/preferences/prefs = new
	prefs.load_path("unit_test_single_pref_keys")
	prefs.save_preferences(bypass_cooldown = TRUE, silent = TRUE)

	var/savefile/written = prefs.open_player_save()
	written.cd = "/"
	var/list/root_keys = written.dir.Copy()
	written = null
	fdel("[prefs.path].json")
	fdel("[prefs.path].json.recovery")
	fdel(prefs.path)
	qdel(prefs)

	TEST_ASSERT(length(root_keys) > 0, "полная запись не оставила в savefile ни одного ключа")
	var/list/orphans = list()
	for(var/key in buffered_keys)
		if(!(key in root_keys))
			orphans += key
	TEST_ASSERT(!length(orphans), "ключи одиночной записи, которых полный путь не пишет (настройка потеряется при переподключении): [jointext(orphans, ", ")]")

// Проверяем настоящий переход версии, включая повторный вход и перезапись слотов персонажей.
/datum/unit_test/preferences_version_migration_preserves_modular_settings/Run()
	var/test_path = "[GLOB.log_directory]/preferences_version_migration.sav"
	var/list/populated = list(
		"favorite_tracks" = list("Проверочный трек", "Второй трек"),
		"favorite_paintings_md5" = list("0123456789abcdef0123456789abcdef"),
		"favorite_interactions" = list("/datum/interaction/handshake", "custom:проверка"),
		"playlists" = list("Проверка" = list("Проверочный трек")),
		"use_arousal_multiplier" = TRUE,
		"arousal_multiplier" = 237,
		"use_moaning_multiplier" = TRUE,
		"moaning_multiplier" = 17,
		"bm_lobby_show_nsfw" = TRUE,
		"bm_lobby_show_admin_bg" = FALSE,
		"bm_disclaimer_accepted" = TRUE,
		"shift_invites" = FALSE,
		"antag_objective_style" = ANTAG_OBJECTIVE_STYLE_QUIET,
	)
	var/list/empty = list(
		"favorite_tracks" = list(),
		"favorite_paintings_md5" = list(),
		"favorite_interactions" = list(),
		"playlists" = list(),
		"use_arousal_multiplier" = TRUE,
		"arousal_multiplier" = 0,
		"use_moaning_multiplier" = TRUE,
		"moaning_multiplier" = 0,
	)
	for(var/list/expected as anything in list(populated, empty))
		for(var/version_delta in list(0, 1, 13))
			var/datum/preferences/writer = new
			writer.path = test_path
			for(var/key in expected)
				writer.vars[key] = deepCopyList(expected[key])
			writer.save_preferences(bypass_cooldown = TRUE, silent = TRUE)
			for(var/slot in 1 to 2)
				writer.default_slot = slot
				writer.save_character(bypass_cooldown = TRUE, silent = TRUE, update_active_preset = FALSE)
			// Новые сейвы пишутся в JSON; старый .sav для миграции собираем из того же дерева.
			var/savefile/written = writer.open_player_save()
			TEST_ASSERT(written, "Не прочитан записанный JSON")
			var/legacy_text = written.ExportText("/")
			written = null
			writer.path = null
			qdel(writer)
			writer = null
			for(var/suffix in list("", ".json", ".json.recovery", ".json.d/"))
				fdel("[test_path][suffix]")

			var/savefile/seed = new /savefile(test_path)
			seed.ImportText("/", legacy_text)
			seed.cd = "/"
			var/current_version
			seed["version"] >> current_version
			var/old_version = current_version - version_delta
			WRITE_FILE(seed["version"], old_version)
			for(var/slot in 1 to 2)
				seed.cd = "/character[slot]"
				WRITE_FILE(seed["version"], old_version)
			seed = null

			for(var/login in 1 to 2)
				var/datum/preferences/reader = new
				reader.path = test_path
				var/loaded = reader.load_preferences(bypass_cooldown = TRUE)
				if(!loaded)
					TEST_FAIL("Не загрузились преференсы версии [old_version], вход [login].")
				var/savefile/readback = reader.open_player_save()
				readback.cd = "/"
				for(var/key in expected)
					var/expected_json = json_encode(expected[key])
					if(json_encode(reader.vars[key]) != expected_json)
						TEST_FAIL("Версия [old_version], вход [login]: настройка [key] изменилась в памяти.")
					var/on_disk
					READ_FILE(readback[key], on_disk)
					if(json_encode(on_disk) != expected_json)
						TEST_FAIL("Версия [old_version], вход [login]: настройка [key] перезаписана на диске.")
				var/version_after
				READ_FILE(readback["version"], version_after)
				if(version_after != current_version)
					TEST_FAIL("Версия [old_version] не обновилась до [current_version].")
				readback = null
				loaded = null
				reader.path = null
				qdel(reader)
				reader = null
			for(var/suffix in list("", ".json", ".json.recovery", ".json.d/", ".updatebac"))
				fdel("[test_path][suffix]")
