/// Личная музыкальная шкатулка из спонсорского лоадаута: игрок заливает свои .ogg и играет их рядом с собой.

/// Сколько треков игрок может залить за раунд. Это же размер его библиотеки.
#define PERSONAL_MUSIC_BOX_MAX_UPLOADS_PER_ROUND 10
/// Пауза между заливками одного игрока
#define PERSONAL_MUSIC_BOX_PLAYER_UPLOAD_COOLDOWN (1 MINUTES)
/// Пауза между заливками на весь сервер
#define PERSONAL_MUSIC_BOX_UPLOAD_COOLDOWN (30 SECONDS)
/// Пауза между запусками любых шкатулок на сервере
#define PERSONAL_MUSIC_BOX_PLAY_COOLDOWN (10 SECONDS)
/// Потолок длины трека на случай, если заголовок файла врёт
#define PERSONAL_MUSIC_BOX_MAX_TRACK_LENGTH (20 MINUTES)
#define PERSONAL_MUSIC_BOX_MAX_TRACK_NAME_LEN 64
#define PERSONAL_MUSIC_BOX_TRACK_BEAT 50
#define PERSONAL_MUSIC_BOX_DEFAULT_VOLUME 100
/// Страховка флага открытого диалога: рантайм или обрыв связи во время input() не дают снять его штатно
#define PERSONAL_MUSIC_BOX_UPLOAD_LOCK_TIMEOUT (5 MINUTES)
#define PERSONAL_MUSIC_BOX_MAX_LINES 300
#define PERSONAL_MUSIC_BOX_MAX_LINE_LENGTH 300
#define PERSONAL_MUSIC_BOX_MAX_JSON_SIZE (512 * 1024)
#define PERSONAL_MUSIC_BOX_DEFAULT_SPACING 2
#define PERSONAL_MUSIC_BOX_MAX_SPACING 120
#define PERSONAL_MUSIC_BOX_LYRIC_GRACE (2 SECONDS)
#define PERSONAL_MUSIC_BOX_SINGER_SIGNALS list(COMSIG_MOB_LOGOUT, COMSIG_MOB_STATCHANGE, COMSIG_PARENT_QDELETING)

GLOBAL_VAR_INIT(personal_music_boxes_last_upload, 0)
GLOBAL_VAR_INIT(personal_music_boxes_last_play, 0)
/// ckey -> world.time последней заливки. Кулдаун на игроке, а не на шкатулке, иначе его обходят второй шкатулкой.
GLOBAL_LIST_EMPTY(personal_music_boxes_last_player_upload)
/// ckey -> залитые за раунд треки, list("path", "name", "length", "duration", "lyrics", "spacing").
/// Файлы лежат в PERSONAL_MUSIC_BOX_UPLOAD_DIR до конца раунда: библиотека переживает шкатулку.
GLOBAL_LIST_EMPTY(personal_music_boxes_library)
/// ckey тех, у кого прямо сейчас открыт диалог выбора файла
GLOBAL_LIST_EMPTY(personal_music_boxes_uploading)

/datum/component/jukebox/personal_music_box
	dupe_type = /datum/component/jukebox/personal_music_box
	var/datum/track/custom_track

/datum/component/jukebox/personal_music_box/Initialize(_volume, _on_music_toggle)
	. = ..(FALSE, PRICE_FREE, _volume, _on_music_toggle)
	if(. == COMPONENT_INCOMPATIBLE)
		return
	repeat = TRUE
	UnregisterSignal(parent, COMSIG_ITEM_ATTACK_SELF)

/datum/component/jukebox/personal_music_box/Destroy()
	clear_custom_track()
	return ..()

/datum/component/jukebox/personal_music_box/ui_status(mob/user)
	return UI_CLOSE

/datum/component/jukebox/personal_music_box/proc/set_custom_track(track_path, track_name, track_length)
	clear_custom_track()
	if(!track_path)
		return
	if(!isnum(track_length) || track_length <= 0)
		track_length = PERSONAL_MUSIC_BOX_MAX_TRACK_LENGTH
	custom_track = new(track_name, file(track_path), track_length, PERSONAL_MUSIC_BOX_TRACK_BEAT, "personal_[REF(parent)]")

/datum/component/jukebox/personal_music_box/proc/clear_custom_track()
	var/datum/track/old_track = custom_track
	if(!old_track)
		return
	custom_track = null
	queuedplaylist -= old_track
	if(selectedtrack == old_track)
		selectedtrack = null
	if(playing == old_track)
		dance_over()
		active = FALSE
		playing = null
	qdel(old_track)

/// Трек доигрывает до ближайшего process() компонента, там же шкатулка гаснет через on_music_toggle
/datum/component/jukebox/personal_music_box/proc/stop_playback()
	if(!active && !playing)
		return
	stop = 0

/datum/component/jukebox/personal_music_box/activate_music(crossfade = FALSE)
	if(playing || !length(queuedplaylist))
		return FALSE
	if(!length(SSjukeboxes.freejukeboxchannels) || !check_area(TRUE))
		return FALSE
	playing = queuedplaylist[1]
	var/slot = SSjukeboxes.addjukebox(parent, playing, volume / JUKEBOX_VOLUME_TO_FALLOFF, personal = TRUE)
	if(!slot)
		playing = null
		return FALSE
	current_jukeinfo = SSjukeboxes.activejukeboxes[slot]
	active = TRUE
	START_PROCESSING(SSobj, src)
	stop = world.time + max(1, playing.play_end_ds - playing.play_start_ds)
	if(repeat)
		queuedplaylist += queuedplaylist[1]
	queuedplaylist.Cut(1, 2)
	on_music_toggle?.Invoke(TRUE)
	return TRUE

/obj/item/personal_music_box
	name = "personal music box"
	desc = "Портативная музыкальная шкатулка. Вы можете загрузить свои собственные треки в формате .ogg со своего компьютера и воспроизводить их поблизости."
	icon = 'modular_citadel/icons/obj/personal_music_box.dmi'
	righthand_file = 'modular_citadel/icons/obj/boombox_righthand.dmi'
	lefthand_file = 'modular_citadel/icons/obj/boombox_lefthand.dmi'
	icon_state = "mbox0"
	item_state = "mbox0"
	verb_say = "states"
	/// Файл текущего трека на диске сервера
	var/curfile_path
	var/song_name
	var/list/track_entry
	/// Редактор заменяет список целиком. Играющая шкатулка сохраняет свою версию до остановки.
	var/list/lyrics
	var/lyrics_revision = 0
	var/import_revision
	var/datum/weakref/singer_ref
	var/playback_started_at
	var/lyrics_timer
	var/next_lyric = 1
	COOLDOWN_DECLARE(lyrics_export_cooldown)

/obj/item/personal_music_box/Destroy()
	stop_singing()
	import_revision = null
	track_entry = null
	lyrics = null
	return ..()

/obj/item/personal_music_box/dropped(mob/user, silent = FALSE)
	stop_singing()
	if(!isnull(import_revision))
		sync_lyrics()
	return ..()

/obj/item/personal_music_box/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(slot != ITEM_SLOT_HANDS)
		stop_singing()

/obj/item/personal_music_box/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/jukebox/personal_music_box, PERSONAL_MUSIC_BOX_DEFAULT_VOLUME, CALLBACK(src, PROC_REF(on_music_toggle)))

/obj/item/personal_music_box/proc/get_jukebox_component()
	return GetComponent(/datum/component/jukebox/personal_music_box)

/obj/item/personal_music_box/proc/is_playing()
	var/datum/component/jukebox/personal_music_box/jukebox = get_jukebox_component()
	return jukebox?.active

/obj/item/personal_music_box/proc/on_music_toggle(active)
	playback_started_at = active ? REALTIMEOFDAY : null
	update_icon()
	if(!active)
		stop_singing()
		return
	// Компонент вызывает этот же обработчик в начале каждого повтора.
	if(singer_ref)
		start_lyrics()

/obj/item/personal_music_box/update_icon_state()
	. = ..()
	icon_state = is_playing() ? "mboxon" : (curfile_path ? "mbox1" : "mbox0")
	if(item_state == icon_state)
		return
	item_state = icon_state
	if(ismob(loc))
		var/mob/holder = loc
		holder.update_inv_hands()

/obj/item/personal_music_box/examine(mob/user)
	. = ..()
	. += span_notice("Нажмите на шкатулку, чтобы открыть меню.")
	if(curfile_path)
		. += span_notice("Загружен трек: [song_name].")

/obj/item/personal_music_box/attack_self(mob/user)
	. = ..()
	if(.)
		return
	if(!isliving(user))
		return
	user.DelayNextAction(CLICK_CD_MELEE)
	ui_interact(user)

/obj/item/personal_music_box/ui_interact(mob/user, datum/tgui/ui)
	// Другой экземпляр мог изменить ту же запись библиотеки.
	if(!is_playing() && lyrics != track_entry?["lyrics"])
		stop_singing()
		sync_lyrics()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PersonalMusicBox", name)
		ui.open()

/obj/item/personal_music_box/ui_static_data(mob/user)
	var/own_track = owns_track(user)
	return list(
		"lyrics_revision" = own_track ? lyrics_revision : null,
		"lyrics" = own_track && lyrics ? lyrics : list(),
		"spacing" = own_track && track_entry["spacing"] ? track_entry["spacing"] : PERSONAL_MUSIC_BOX_DEFAULT_SPACING,
		"lyrics_max" = PERSONAL_MUSIC_BOX_MAX_LINES,
		"lyric_max_length" = PERSONAL_MUSIC_BOX_MAX_LINE_LENGTH,
		"spacing_max" = PERSONAL_MUSIC_BOX_MAX_SPACING,
	)

/obj/item/personal_music_box/ui_data(mob/user)
	var/datum/component/jukebox/personal_music_box/jukebox = get_jukebox_component()
	var/upload_block_reason = get_upload_block_reason(user)
	var/play_block_reason = get_play_block_reason()
	var/list/data = list()
	data["playing"] = !!jukebox?.active
	data["repeat"] = !!jukebox?.repeat
	data["has_track"] = !!curfile_path
	data["track_name"] = song_name
	data["track_duration"] = jukebox?.custom_track ? DisplayTimeText(jukebox.custom_track.song_length) : null
	data["volume"] = jukebox ? jukebox.volume : PERSONAL_MUSIC_BOX_DEFAULT_VOLUME
	data["in_hand"] = !!user?.is_holding(src)
	data["track_seconds"] = jukebox?.custom_track?.song_length / (1 SECONDS)
	data["elapsed_seconds"] = jukebox?.active ? jukebox_catchup_seconds(playback_started_at) : 0
	data["singing"] = singer_ref?.resolve() == user
	data["importing_lyrics"] = !isnull(import_revision)
	data["upload_ready"] = isnull(upload_block_reason)
	data["upload_block_reason"] = upload_block_reason
	data["play_ready"] = isnull(play_block_reason)
	data["play_block_reason"] = play_block_reason

	var/list/library = user?.ckey ? GLOB.personal_music_boxes_library[user.ckey] : null
	var/list/library_data = list()
	for(var/index in 1 to length(library))
		var/list/entry = library[index]
		library_data += list(list(
			"index" = index,
			"name" = entry["name"],
			"duration" = entry["duration"],
			"current" = entry["path"] == curfile_path,
			"has_lyrics" = !!length(entry["lyrics"]),
		))
	data["library"] = library_data
	data["uploads_max"] = PERSONAL_MUSIC_BOX_MAX_UPLOADS_PER_ROUND
	return data

/obj/item/personal_music_box/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	if(!isliving(usr))
		return
	var/mob/living/living_user = usr
	switch(action)
		if("toggle_singing")
			return toggle_singing(living_user, params["revision"])
		if("save_lyrics")
			return save_lyrics(living_user, params["revision"], params["lines"], params["spacing"])
		if("import_lyrics")
			if(!isnull(import_revision) || is_playing() || !can_use_lyrics(living_user, params["revision"]))
				return FALSE
			INVOKE_ASYNC(src, PROC_REF(import_lyrics), living_user, lyrics_revision)
			return TRUE
		if("export_lyrics")
			return export_lyrics(living_user, params["revision"])
		if("toggle")
			toggle_playback(living_user)
			return TRUE
		if("repeat")
			return toggle_repeat()
		if("select_track")
			return select_library_track(living_user, params["index"])
		if("upload")
			var/block_reason = get_upload_block_reason(living_user)
			if(block_reason)
				to_chat(living_user, span_warning(block_reason))
				return
			playsound(loc, 'sound/machines/ping.ogg', 50, FALSE)
			INVOKE_ASYNC(src, PROC_REF(upload_file), living_user)
			return TRUE
		if("set_volume")
			var/datum/component/jukebox/personal_music_box/jukebox = get_jukebox_component()
			return jukebox?.set_volume(params["volume"])

/**
 * Причина отказа в заливке трека, либо null, если заливать можно.
 *
 * ignore_own_lock нужен повторной сверке в do_upload_file(): флаг открытого диалога там стоит свой собственный.
 */
/obj/item/personal_music_box/proc/get_upload_block_reason(mob/user, ignore_own_lock = FALSE)
	if(is_playing())
		return "Сначала выключите шкатулку."
	if(!user?.is_holding(src))
		return "Шкатулка должна быть в руках."
	if(!user?.ckey)
		return "Некому загружать трек."
	if(!ignore_own_lock && GLOB.personal_music_boxes_uploading[user.ckey])
		return "У вас уже открыт диалог выбора файла."
	if(length(GLOB.personal_music_boxes_library[user.ckey]) >= PERSONAL_MUSIC_BOX_MAX_UPLOADS_PER_ROUND)
		return "Вы исчерпали лимит загрузок на раунд (максимум [PERSONAL_MUSIC_BOX_MAX_UPLOADS_PER_ROUND]). Загруженные треки можно выбрать в библиотеке."
	var/last_player_upload = GLOB.personal_music_boxes_last_player_upload[user.ckey]
	var/player_remaining = last_player_upload ? last_player_upload + PERSONAL_MUSIC_BOX_PLAYER_UPLOAD_COOLDOWN - world.time : 0
	if(player_remaining > 0)
		return "Новый трек можно загрузить через [DisplayTimeText(player_remaining)]."
	var/global_remaining = GLOB.personal_music_boxes_last_upload + PERSONAL_MUSIC_BOX_UPLOAD_COOLDOWN - world.time
	if(global_remaining > 0)
		return "Кто-то недавно загружал трек. Подождите [DisplayTimeText(global_remaining)]."
	return null

/// Причина, по которой трек сейчас нельзя включить, либо null
/obj/item/personal_music_box/proc/get_play_block_reason()
	var/datum/component/jukebox/personal_music_box/jukebox = get_jukebox_component()
	if(!curfile_path || !jukebox?.custom_track)
		return "Сначала загрузите трек."
	if(jukebox.active)
		return "Шкатулка уже играет."
	if(!length(SSjukeboxes.freejukeboxchannels))
		return "Слишком много музыкальных автоматов играют одновременно."
	var/play_remaining = GLOB.personal_music_boxes_last_play + PERSONAL_MUSIC_BOX_PLAY_COOLDOWN - world.time
	if(play_remaining > 0)
		return "Включить можно через [DisplayTimeText(play_remaining)]."
	return null

/// Длительность аудиофайла в децисекундах, либо 0, если это не аудио.
/// rust-g читает заголовок потоком; file2text() в запасной ветке грузит в память весь файл и нужен только без soundlen.
/obj/item/personal_music_box/proc/get_audio_track_length(file_path)
	var/reported_length
	try
		reported_length = rustg_sound_length(file_path)
	catch(var/exception/error)
		stack_trace("personal music box: rustg_sound_length недоступен ([error]), проверяем заголовок вручную")
		return copytext(file2text(file_path), 1, 5) == "OggS" ? PERSONAL_MUSIC_BOX_MAX_TRACK_LENGTH : 0
	if(!isnum(reported_length) || reported_length <= 0)
		return 0
	return min(reported_length, PERSONAL_MUSIC_BOX_MAX_TRACK_LENGTH)

/// Диалог выбора файла усыпляет прок, так что флаг не даёт двум диалогам разом обойти лимиты.
/obj/item/personal_music_box/proc/upload_file(mob/living/user)
	var/user_ckey = user.ckey
	if(!user_ckey || GLOB.personal_music_boxes_uploading[user_ckey])
		return
	GLOB.personal_music_boxes_uploading[user_ckey] = TRUE
	var/lock_timer = addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(clear_personal_music_box_upload_lock), user_ckey), PERSONAL_MUSIC_BOX_UPLOAD_LOCK_TIMEOUT, TIMER_STOPPABLE)
	do_upload_file(user)
	deltimer(lock_timer)
	GLOB.personal_music_boxes_uploading -= user_ckey

/// Глобальный прок: страховочный таймер должен сработать, даже если шкатулку или моба уже удалили.
/proc/clear_personal_music_box_upload_lock(user_ckey)
	if(!user_ckey)
		return
	GLOB.personal_music_boxes_uploading -= user_ckey

/obj/item/personal_music_box/proc/do_upload_file(mob/living/user)
	var/infile = input(user, "Выберите файл .ogg:", name) as null|file
	if(!infile || QDELETED(src) || QDELETED(user))
		return
	store_upload(user, infile, "[infile]")

/// Проверяет залитый файл, копирует его в каталог загрузок раунда и ставит в шкатулку
/obj/item/personal_music_box/proc/store_upload(mob/living/user, infile, filename)
	var/block_reason = get_upload_block_reason(user, ignore_own_lock = TRUE)
	if(block_reason)
		to_chat(user, span_warning(block_reason))
		return FALSE
	if(!findtext(lowertext(filename), ".ogg", -4))
		to_chat(user, span_warning("Трек должен быть в формате .ogg."))
		return FALSE
	var/file_size = length(infile)
	if(file_size > PERSONAL_MUSIC_BOX_MAX_FILE_SIZE)
		to_chat(user, span_warning("Файл слишком большой. Максимум 6 МБ."))
		return FALSE

	var/stored_path = "[PERSONAL_MUSIC_BOX_UPLOAD_DIR][user.ckey]_[num2text(world.time, 12)].ogg"
	fdel(stored_path)
	if(!fcopy(infile, stored_path) || length(file(stored_path)) != file_size)
		fdel(stored_path)
		to_chat(user, span_warning("Не удалось загрузить трек."))
		return FALSE
	var/track_length = get_audio_track_length(stored_path)
	if(!track_length)
		fdel(stored_path)
		to_chat(user, span_warning("Файл не распознан как аудио."))
		return FALSE

	GLOB.personal_music_boxes_last_player_upload[user.ckey] = world.time
	GLOB.personal_music_boxes_last_upload = world.time
	var/track_name = get_personal_music_box_track_name(filename)
	user.log_message("uploaded personal music box track \"[track_name]\" ([file_size] bytes): [stored_path]", LOG_GAME)

	var/list/entry = list(
		"path" = stored_path,
		"name" = track_name,
		"length" = track_length,
		"duration" = DisplayTimeText(track_length),
	)
	var/list/library = GLOB.personal_music_boxes_library[user.ckey]
	if(!library)
		library = list()
		GLOB.personal_music_boxes_library[user.ckey] = library
	library += list(entry)
	load_track(entry)
	to_chat(user, span_notice("Трек «[song_name]» загружен."))
	return TRUE

/obj/item/personal_music_box/proc/load_track(list/entry)
	stop_singing()
	track_entry = entry
	curfile_path = entry["path"]
	song_name = entry["name"]
	var/datum/component/jukebox/personal_music_box/jukebox = get_jukebox_component()
	jukebox?.set_custom_track(curfile_path, song_name, entry["length"])
	update_icon()
	sync_lyrics()

/// Ставит в шкатулку трек, уже залитый этим игроком за раунд. Лимит загрузок и кулдауны не тратит.
/obj/item/personal_music_box/proc/select_library_track(mob/living/user, index)
	if(!user?.ckey || is_playing() || !user.is_holding(src))
		return FALSE
	var/list/library = GLOB.personal_music_boxes_library[user.ckey]
	if(!isnum(index) || index != round(index) || index < 1 || index > length(library))
		return FALSE
	var/list/entry = library[index]
	if(entry["path"] == curfile_path)
		return FALSE
	if(!fexists(entry["path"]))
		to_chat(user, span_warning("Файл трека больше не найден на сервере."))
		return FALSE
	load_track(entry)
	user.log_message("selected personal music box track: [curfile_path]", LOG_GAME)
	return TRUE

/obj/item/personal_music_box/proc/toggle_playback(mob/living/user)
	playsound(loc, 'sound/machines/ping.ogg', 50, FALSE)
	if(is_playing())
		halt_playback(user)
		return
	var/block_reason = get_play_block_reason()
	if(block_reason)
		to_chat(user, span_warning(block_reason))
		return
	if(singer_ref && singer_ref.resolve() != user)
		return
	var/datum/component/jukebox/personal_music_box/jukebox = get_jukebox_component()
	GLOB.personal_music_boxes_last_play = world.time
	jukebox.queuedplaylist = list(jukebox.custom_track)
	if(!jukebox.activate_music())
		to_chat(user, span_warning("Не удалось начать воспроизведение."))
		return
	visible_message(span_notice("[user] включает [src]."), span_notice("Вы включаете [src]."), vision_distance = COMBAT_MESSAGE_RANGE)
	user.log_message("played personal music box track: [curfile_path]", LOG_GAME)

/obj/item/personal_music_box/proc/halt_playback(mob/living/user)
	stop_singing()
	var/datum/component/jukebox/personal_music_box/jukebox = get_jukebox_component()
	if(!jukebox || (!jukebox.active && !jukebox.playing))
		return
	jukebox.stop_playback()
	if(user && curfile_path)
		user.log_message("stopped personal music box track: [curfile_path]", LOG_GAME)

/// Очередь играющего трека меняется сразу, а не со следующего запуска.
/obj/item/personal_music_box/proc/toggle_repeat()
	var/datum/component/jukebox/personal_music_box/jukebox = get_jukebox_component()
	if(!jukebox)
		return FALSE
	jukebox.repeat = !jukebox.repeat
	if(jukebox.active && jukebox.custom_track)
		if(jukebox.repeat)
			if(!(jukebox.custom_track in jukebox.queuedplaylist))
				jukebox.queuedplaylist += jukebox.custom_track
		else
			jukebox.queuedplaylist -= jukebox.custom_track
	return TRUE

/// Текст принадлежит записи в личной библиотеке. Имя файла содержит ckey и в интерфейс не передаётся.
/obj/item/personal_music_box/proc/owns_track(mob/user)
	if(!track_entry || !user?.ckey)
		return FALSE
	var/list/library = GLOB.personal_music_boxes_library[user.ckey]
	return !!LAZYFIND(library, track_entry)

/obj/item/personal_music_box/proc/can_use_lyrics(mob/living/user, revision)
	if(QDELETED(user) || !user.is_holding(src) || !owns_track(user) || revision != lyrics_revision)
		return FALSE
	if(!is_playing() && lyrics != track_entry["lyrics"])
		return FALSE
	return user.canUseTopic(src, BE_CLOSE, no_tk = TRUE, check_resting = FALSE)

/obj/item/personal_music_box/proc/sync_lyrics()
	import_revision = null
	lyrics = track_entry["lyrics"]
	lyrics_revision++
	update_static_data_for_all_viewers(ignore_cooldown = TRUE)

/// Одна проверка для редактора и файлов. Считаем интервалы в целых децисекундах.
/proc/validate_personal_music_box_lyrics(list/lines, track_length)
	if(!islist(lines) || length(lines) > PERSONAL_MUSIC_BOX_MAX_LINES || !IS_FINITE(track_length) || track_length <= 0)
		return null
	var/static/regex/control_chars = regex(@"[\x00-\x1f\x7f]")
	var/list/validated = list()
	var/previous = -(1 SECONDS)
	for(var/entry in lines)
		if(!islist(entry))
			return null
		var/time = entry["time"]
		var/text = entry["text"]
		if(!IS_FINITE(time) || time < 0 || time >= track_length / (1 SECONDS))
			return null
		var/due = round(time * (1 SECONDS), 1)
		if(due >= track_length || due - previous < 1 SECONDS)
			return null
		if(!istext(text) || length_char(text) > PERSONAL_MUSIC_BOX_MAX_LINE_LENGTH || control_chars.Find(text))
			return null
		text = trimtext(text)
		// В старых файлах игроки добавляли префикс пения вручную.
		if(findtextEx(text, MODE_SING) == 1)
			text = trimtext(copytext(text, 2))
		if(!length(text))
			return null
		validated += list(list("time" = due / (1 SECONDS), "text" = text))
		previous = due
	return validated

/obj/item/personal_music_box/proc/save_lyrics(mob/living/user, revision, list/lines, spacing)
	if(is_playing() || !can_use_lyrics(user, revision))
		return FALSE
	if(!IS_FINITE(spacing) || spacing < 1 || spacing > PERSONAL_MUSIC_BOX_MAX_SPACING)
		return FALSE
	var/list/validated = validate_personal_music_box_lyrics(lines, track_entry["length"])
	if(isnull(validated))
		to_chat(user, span_warning("Проверьте текст песни и время строк. Интервал должен быть не меньше секунды, а все строки должны помещаться в трек."))
		return FALSE
	stop_singing()
	track_entry["lyrics"] = validated
	track_entry["spacing"] = round(spacing, 0.1)
	sync_lyrics()
	return TRUE

/obj/item/personal_music_box/proc/import_lyrics(mob/living/user, revision)
	import_revision = revision
	var/upload = input(user, "Выберите JSON до 512 КиБ. При успешной загрузке он заменит текст песни и разметку.", "Импорт текста песни") as null|file
	if(QDELETED(src) || import_revision != revision)
		return
	import_revision = null
	if(!upload || is_playing() || !can_use_lyrics(user, revision))
		return
	if(length(upload) > PERSONAL_MUSIC_BOX_MAX_JSON_SIZE)
		to_chat(user, span_warning("Размер JSON превышает 512 КиБ."))
		return
	if(!import_lyrics_json(user, revision, file2text(upload)))
		to_chat(user, span_warning("Не удалось импортировать текст песни. Проверьте формат JSON и разметку."))

/obj/item/personal_music_box/proc/import_lyrics_json(mob/living/user, revision, text)
	if(!istext(text) || !length(text) || length(text) > PERSONAL_MUSIC_BOX_MAX_JSON_SIZE)
		return FALSE
	var/list/document
	try
		document = json_decode(text)
	catch
		return FALSE
	if(!islist(document))
		return FALSE
	var/list/lines
	if(document["format"] == "personal-music-box-lyrics" && document["version"] == 1)
		lines = document["lines"]
	else if(isnull(document["format"]) && islist(document["phrases"]))
		// Экспорт Bard Music Library (Twilight Axis). Аудиофайл всегда выбирается в своей библиотеке.
		lines = document["phrases"]
	else
		return FALSE
	var/spacing = document["spacing_seconds"]
	return save_lyrics(user, revision, lines, isnull(spacing) ? PERSONAL_MUSIC_BOX_DEFAULT_SPACING : spacing)

/obj/item/personal_music_box/proc/export_lyrics(mob/living/user, revision)
	if(!can_use_lyrics(user, revision) || !length(lyrics) || !COOLDOWN_FINISHED(src, lyrics_export_cooldown))
		return FALSE
	COOLDOWN_START(src, lyrics_export_cooldown, 2 SECONDS)
	var/document = json_encode(list(
		"format" = "personal-music-box-lyrics",
		"version" = 1,
		"track" = song_name,
		"lines" = lyrics,
		"spacing_seconds" = track_entry["spacing"],
	))
	var/static/sequence = 0
	var/path = "[PERSONAL_MUSIC_BOX_UPLOAD_DIR]lyrics_[++sequence].json"
	fdel(path)
	if(!text2file(document, path))
		to_chat(user, span_warning("Не удалось создать файл экспорта."))
		return FALSE
	var/resource = fcopy_rsc(path)
	fdel(path)
	user << ftp(resource, "music-box-lyrics.json")
	return TRUE

/obj/item/personal_music_box/proc/toggle_singing(mob/living/user, revision)
	if(!can_use_lyrics(user, revision))
		return FALSE
	if(singer_ref)
		stop_singing()
		return TRUE
	if(!length(lyrics) || user.stat != CONSCIOUS || user.InCritical())
		return FALSE
	for(var/obj/item/personal_music_box/other in user.held_items)
		if(other != src)
			other.stop_singing()
	singer_ref = WEAKREF(user)
	RegisterSignal(user, PERSONAL_MUSIC_BOX_SINGER_SIGNALS, PROC_REF(on_singer_lost))
	if(is_playing())
		start_lyrics(REALTIMEOFDAY - playback_started_at)
	return TRUE

/obj/item/personal_music_box/proc/on_singer_lost(mob/living/source)
	SIGNAL_HANDLER
	stop_singing()

/obj/item/personal_music_box/proc/stop_singing()
	if(lyrics_timer)
		deltimer(lyrics_timer)
		lyrics_timer = null
	var/mob/living/singer = singer_ref?.resolve()
	if(singer)
		UnregisterSignal(singer, PERSONAL_MUSIC_BOX_SINGER_SIGNALS)
	singer_ref = null

/obj/item/personal_music_box/proc/start_lyrics(elapsed = 0)
	if(lyrics_timer)
		deltimer(lyrics_timer)
		lyrics_timer = null
	next_lyric = 1
	while(next_lyric <= length(lyrics))
		var/list/line = lyrics[next_lyric]
		if(round(line["time"] * (1 SECONDS), 1) >= elapsed)
			break
		next_lyric++
	schedule_lyric()

/// Одна отметка отсчёта на весь трек. Во время пауз между строками таймер не опрашивает шкатулку.
/obj/item/personal_music_box/proc/schedule_lyric()
	if(next_lyric > length(lyrics))
		return
	var/list/line = lyrics[next_lyric]
	var/delay = round(line["time"] * (1 SECONDS), 1) - (REALTIMEOFDAY - playback_started_at)
	lyrics_timer = addtimer(CALLBACK(src, PROC_REF(sing_next_lyric)), max(0, delay), TIMER_STOPPABLE | TIMER_CLIENT_TIME)

/obj/item/personal_music_box/proc/sing_next_lyric()
	lyrics_timer = null
	var/mob/living/singer = singer_ref?.resolve()
	var/datum/component/jukebox/personal_music_box/jukebox = get_jukebox_component()
	if(!singer?.client || !singer.is_holding(src) || !owns_track(singer) || !jukebox?.active || !jukebox.stop)
		stop_singing()
		return
	if(singer.stat != CONSCIOUS || singer.InCritical() || (singer.client.prefs?.muted & MUTE_IC) || !singer.can_speak_vocal())
		stop_singing()
		return
	var/elapsed = REALTIMEOFDAY - playback_started_at
	if(elapsed >= track_entry["length"])
		return
	var/message = take_due_lyric(elapsed)
	// Зацикленная песня с одной фразой не должна доводить игрока до автомьюта.
	if(message && singer.client.last_message_count >= SPAM_TRIGGER_WARNING && singer.client.last_message == sanitize(message))
		to_chat(singer, span_warning("Пение остановлено из-за повторения одной и той же строки."))
		stop_singing()
		return
	schedule_lyric()
	if(message)
		singer.say(message)

/// После задержки сервера поём только последнюю актуальную строку. Режим речи всегда задаёт шкатулка.
/obj/item/personal_music_box/proc/take_due_lyric(elapsed)
	while(next_lyric <= length(lyrics))
		var/list/line = lyrics[next_lyric]
		var/due = round(line["time"] * (1 SECONDS), 1)
		if(due > elapsed)
			break
		next_lyric++
		if(elapsed - due <= PERSONAL_MUSIC_BOX_LYRIC_GRACE)
			. = "[MODE_SING][line["text"]]"

/// Название трека из имени файла: без пути и расширения, без < > и не длиннее PERSONAL_MUSIC_BOX_MAX_TRACK_NAME_LEN символов
/proc/get_personal_music_box_track_name(filename)
	var/track_label = filename
	var/path_separator = max(findlasttext(track_label, "/"), findlasttext(track_label, "\\"))
	if(path_separator)
		track_label = copytext(track_label, path_separator + 1)
	var/dot_position = findlasttext(track_label, ".")
	if(dot_position)
		track_label = copytext(track_label, 1, dot_position)
	track_label = trim(strip_html_simple(track_label), PERSONAL_MUSIC_BOX_MAX_TRACK_NAME_LEN + 1)
	return length(track_label) ? track_label : "Свой трек"

#undef PERSONAL_MUSIC_BOX_MAX_UPLOADS_PER_ROUND
#undef PERSONAL_MUSIC_BOX_PLAYER_UPLOAD_COOLDOWN
#undef PERSONAL_MUSIC_BOX_UPLOAD_COOLDOWN
#undef PERSONAL_MUSIC_BOX_PLAY_COOLDOWN
#undef PERSONAL_MUSIC_BOX_MAX_TRACK_LENGTH
#undef PERSONAL_MUSIC_BOX_MAX_TRACK_NAME_LEN
#undef PERSONAL_MUSIC_BOX_TRACK_BEAT
#undef PERSONAL_MUSIC_BOX_DEFAULT_VOLUME
#undef PERSONAL_MUSIC_BOX_UPLOAD_LOCK_TIMEOUT
#undef PERSONAL_MUSIC_BOX_MAX_LINES
#undef PERSONAL_MUSIC_BOX_MAX_LINE_LENGTH
#undef PERSONAL_MUSIC_BOX_MAX_JSON_SIZE
#undef PERSONAL_MUSIC_BOX_DEFAULT_SPACING
#undef PERSONAL_MUSIC_BOX_MAX_SPACING
#undef PERSONAL_MUSIC_BOX_LYRIC_GRACE
#undef PERSONAL_MUSIC_BOX_SINGER_SIGNALS
