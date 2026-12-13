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
#define PERSONAL_MUSIC_BOX_MAX_LYRICS 300
#define PERSONAL_MUSIC_BOX_MAX_LYRIC_LENGTH 300
#define PERSONAL_MUSIC_BOX_MAX_LYRICS_FILE_SIZE (512 * 1024)
#define PERSONAL_MUSIC_BOX_LYRICS_INTERVAL (0.2 SECONDS)
#define PERSONAL_MUSIC_BOX_LYRICS_GRACE (2 SECONDS)
#define PERSONAL_MUSIC_BOX_MIN_LYRIC_SPACING 1

GLOBAL_VAR_INIT(personal_music_boxes_last_upload, 0)
GLOBAL_VAR_INIT(personal_music_boxes_last_play, 0)
/// ckey -> world.time последней заливки. Кулдаун на игроке, а не на шкатулке, иначе его обходят второй шкатулкой.
GLOBAL_LIST_EMPTY(personal_music_boxes_last_player_upload)
/// ckey -> залитые за раунд треки, list("path", "name", "length", "duration").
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
	desc = "A portable music box. You can load your own .ogg tracks from your computer and play them nearby."
	icon = 'modular_citadel/icons/obj/personal_music_box.dmi'
	righthand_file = 'modular_citadel/icons/obj/boombox_righthand.dmi'
	lefthand_file = 'modular_citadel/icons/obj/boombox_lefthand.dmi'
	icon_state = "mbox0"
	item_state = "mbox0"
	verb_say = "states"
	/// Файл текущего трека на диске сервера
	var/curfile_path
	var/song_name
	/// Запись библиотеки хранит текст вместе с треком до конца раунда.
	var/list/track_entry
	var/datum/weakref/singer_ref
	var/singer_ckey
	var/lyrics_timer
	var/lyrics_started_at
	/// Снимок строк на запуск: другая шкатулка может редактировать ту же запись библиотеки.
	var/list/playback_lyrics
	var/next_lyric = 1
	var/importing_lyrics = FALSE

/obj/item/personal_music_box/Destroy()
	stop_singing()
	track_entry = null
	playback_lyrics = null
	return ..()

/obj/item/personal_music_box/dropped(mob/user, silent = FALSE)
	stop_singing()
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
	update_icon()
	if(!active)
		stop_singing()
		playback_lyrics = null
		return
	if(lyrics_timer)
		deltimer(lyrics_timer)
		lyrics_timer = null
	lyrics_started_at = REALTIMEOFDAY
	playback_lyrics = track_entry?["lyrics"]
	next_lyric = 1
	if(singer_ref)
		lyrics_timer = addtimer(CALLBACK(src, PROC_REF(sing_next_lyric)), PERSONAL_MUSIC_BOX_LYRICS_INTERVAL, TIMER_STOPPABLE | TIMER_CLIENT_TIME)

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
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "PersonalMusicBox", name)
		ui.open()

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
	data["upload_ready"] = isnull(upload_block_reason)
	data["upload_block_reason"] = upload_block_reason
	data["play_ready"] = isnull(play_block_reason)
	data["play_block_reason"] = play_block_reason
	data["track_id"] = curfile_path
	data["track_seconds"] = jukebox?.custom_track?.song_length / (1 SECONDS)
	data["lyrics"] = track_entry?["lyrics"] || list()
	data["lyrics_max"] = PERSONAL_MUSIC_BOX_MAX_LYRICS
	data["lyric_max_length"] = PERSONAL_MUSIC_BOX_MAX_LYRIC_LENGTH
	data["singing"] = !!singer_ref
	data["singing_self"] = singer_ref?.resolve() == user
	data["importing_lyrics"] = importing_lyrics

	var/list/library = user?.ckey ? GLOB.personal_music_boxes_library[user.ckey] : null
	var/list/library_data = list()
	for(var/index in 1 to length(library))
		var/list/entry = library[index]
		library_data += list(list(
			"index" = index,
			"name" = entry["name"],
			"duration" = entry["duration"],
			"current" = entry["path"] == curfile_path,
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
			return toggle_singing(living_user)
		if("save_lyric", "remove_lyric")
			return change_lyric(living_user, params["track_id"], params["index"], params["time"], params["text"], action == "remove_lyric")
		if("import_lyrics")
			if(!can_edit_lyrics(living_user, params["track_id"]) || importing_lyrics)
				return FALSE
			INVOKE_ASYNC(src, PROC_REF(import_lyrics), living_user)
			return TRUE
		if("export_lyrics")
			return export_lyrics(living_user)
		if("toggle")
			toggle_playback(living_user)
			return TRUE
		if("repeat")
			return toggle_repeat()
		if("select_track")
			return select_library_track(living_user, text2num(params["index"]))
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
	if(loc != user)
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
	playback_lyrics = null
	track_entry = entry
	curfile_path = entry["path"]
	song_name = entry["name"]
	var/datum/component/jukebox/personal_music_box/jukebox = get_jukebox_component()
	jukebox?.set_custom_track(curfile_path, song_name, entry["length"])
	update_icon()

/// Ставит в шкатулку трек, уже залитый этим игроком за раунд. Лимит загрузок и кулдауны не тратит.
/obj/item/personal_music_box/proc/select_library_track(mob/living/user, index)
	if(!user?.ckey || is_playing() || loc != user)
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

/obj/item/personal_music_box/proc/can_edit_lyrics(mob/living/user, track_id)
	return !QDELETED(user) && user.is_holding(src) && user.canUseTopic(src, BE_CLOSE, no_tk = TRUE) && !is_playing() && track_entry && track_id == curfile_path

/// При ошибке возвращает null; пустой массив является допустимым текстом песни.
/proc/validate_personal_music_box_lyrics(candidate, track_length)
	if(!islist(candidate) || !IS_FINITE(track_length) || track_length <= 0)
		return null
	var/list/lines = candidate
	if(length(lines) > PERSONAL_MUSIC_BOX_MAX_LYRICS)
		return null
	var/list/validated = list()
	var/previous_time = -PERSONAL_MUSIC_BOX_MIN_LYRIC_SPACING
	for(var/line in lines)
		if(!islist(line))
			return null
		var/list/entry = line
		var/time = entry["time"]
		var/text = entry["text"]
		if(!IS_FINITE(time) || time < 0 || time >= track_length / (1 SECONDS) || time < previous_time + PERSONAL_MUSIC_BOX_MIN_LYRIC_SPACING)
			return null
		if(!istext(text) || !length(trimtext(text)) || length_char(text) > PERSONAL_MUSIC_BOX_MAX_LYRIC_LENGTH || strip_control_chars(text) != text)
			return null
		if(trimtext(text) == MODE_SING)
			return null
		validated += list(list("time" = time, "text" = text))
		previous_time = time
	return validated

/obj/item/personal_music_box/proc/change_lyric(mob/living/user, track_id, index, time, text, remove = FALSE)
	if(!can_edit_lyrics(user, track_id))
		return FALSE
	var/list/lines = track_entry["lyrics"] || list()
	if(!IS_FINITE(index) || index != round(index) || index < 0 || index > length(lines) || (remove && !index))
		return FALSE
	var/list/updated = lines.Copy()
	if(index)
		updated.Cut(index, index + 1)
	if(!remove)
		var/list/new_line = list("time" = time, "text" = text)
		var/position = 1
		for(var/list/line as anything in updated)
			if(!IS_FINITE(time) || time < line["time"])
				break
			position++
		updated.Insert(position, list(new_line))
	var/list/validated = validate_personal_music_box_lyrics(updated, track_entry["length"])
	if(isnull(validated))
		to_chat(user, span_warning("Проверьте текст и время: не более [PERSONAL_MUSIC_BOX_MAX_LYRICS] строк по [PERSONAL_MUSIC_BOX_MAX_LYRIC_LENGTH] символов, интервал от секунды, время в пределах трека."))
		return FALSE
	track_entry["lyrics"] = validated
	return TRUE

/obj/item/personal_music_box/proc/import_lyrics(mob/living/user)
	var/track_id = curfile_path
	var/user_ckey = user.ckey
	importing_lyrics = TRUE
	var/upload = input(user, "Выберите JSON текста песни (до 512 КиБ). Текущие строки будут заменены.", "Импорт текста песни") as null|file
	if(QDELETED(src))
		return
	importing_lyrics = FALSE
	if(!upload || !can_edit_lyrics(user, track_id) || user.ckey != user_ckey)
		return
	if(length(upload) > PERSONAL_MUSIC_BOX_MAX_LYRICS_FILE_SIZE)
		to_chat(user, span_warning("Размер JSON превышает 512 КиБ."))
		return
	if(!import_lyrics_json(user, track_id, file2text(upload)))
		to_chat(user, span_warning("Не удалось импортировать текст: проверьте формат JSON, длительность трека и интервал между строками."))

/obj/item/personal_music_box/proc/import_lyrics_json(mob/living/user, track_id, text)
	if(!can_edit_lyrics(user, track_id) || !istext(text) || length(text) > PERSONAL_MUSIC_BOX_MAX_LYRICS_FILE_SIZE)
		return FALSE
	var/list/document
	try
		document = json_decode(text)
	catch
		return FALSE
	if(!islist(document) || document["format"] != "personal-music-box-lyrics" || document["version"] != 1)
		return FALSE
	var/list/validated = validate_personal_music_box_lyrics(document["lines"], track_entry["length"])
	if(isnull(validated))
		return FALSE
	track_entry["lyrics"] = validated
	return TRUE

/obj/item/personal_music_box/proc/export_lyrics(mob/living/user)
	if(QDELETED(user) || !user.is_holding(src) || !user.canUseTopic(src, BE_CLOSE, no_tk = TRUE) || !track_entry)
		return FALSE
	var/document = json_encode(list("format" = "personal-music-box-lyrics", "version" = 1, "track" = song_name, "lines" = track_entry["lyrics"] || list()))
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

/obj/item/personal_music_box/proc/toggle_singing(mob/living/user)
	if(QDELETED(user) || !user.is_holding(src) || !user.canUseTopic(src, BE_CLOSE, no_tk = TRUE) || !user.ckey)
		return FALSE
	if(singer_ref)
		stop_singing()
		return TRUE
	if(!length(is_playing() ? playback_lyrics : track_entry?["lyrics"]))
		return FALSE
	singer_ref = WEAKREF(user)
	singer_ckey = user.ckey
	if(is_playing())
		// Включение посреди композиции пропускает уже прошедшие строки.
		var/elapsed = (REALTIMEOFDAY - lyrics_started_at) / (1 SECONDS)
		var/list/lines = playback_lyrics
		next_lyric = 1
		while(next_lyric <= length(lines))
			var/list/line = lines[next_lyric]
			if(line["time"] >= elapsed)
				break
			next_lyric++
		lyrics_timer = addtimer(CALLBACK(src, PROC_REF(sing_next_lyric)), PERSONAL_MUSIC_BOX_LYRICS_INTERVAL, TIMER_STOPPABLE | TIMER_CLIENT_TIME)
	return TRUE

/obj/item/personal_music_box/proc/stop_singing()
	if(lyrics_timer)
		deltimer(lyrics_timer)
		lyrics_timer = null
	singer_ref = null
	singer_ckey = null

/obj/item/personal_music_box/proc/sing_next_lyric()
	lyrics_timer = null
	var/mob/living/singer = singer_ref?.resolve()
	var/datum/component/jukebox/personal_music_box/jukebox = get_jukebox_component()
	if(QDELETED(singer) || !singer.client || singer.ckey != singer_ckey || !singer.is_holding(src) || singer.stat != CONSCIOUS || singer.InCritical() || !jukebox?.active || !jukebox.stop)
		stop_singing()
		return
	var/list/lines = playback_lyrics
	var/elapsed = REALTIMEOFDAY - lyrics_started_at
	if(elapsed >= jukebox.custom_track.song_length)
		return
	while(next_lyric <= length(lines))
		var/list/line = lines[next_lyric]
		var/due = line["time"] * (1 SECONDS)
		if(due > elapsed)
			break
		next_lyric++
		// После задержки сервера не отправляем весь пропущенный куплет разом.
		if(elapsed - due > PERSONAL_MUSIC_BOX_LYRICS_GRACE)
			continue
		singer.say(line["text"])
		break
	if(next_lyric <= length(lines))
		lyrics_timer = addtimer(CALLBACK(src, PROC_REF(sing_next_lyric)), PERSONAL_MUSIC_BOX_LYRICS_INTERVAL, TIMER_STOPPABLE | TIMER_CLIENT_TIME)

#undef PERSONAL_MUSIC_BOX_MAX_UPLOADS_PER_ROUND
#undef PERSONAL_MUSIC_BOX_PLAYER_UPLOAD_COOLDOWN
#undef PERSONAL_MUSIC_BOX_UPLOAD_COOLDOWN
#undef PERSONAL_MUSIC_BOX_PLAY_COOLDOWN
#undef PERSONAL_MUSIC_BOX_MAX_TRACK_LENGTH
#undef PERSONAL_MUSIC_BOX_MAX_TRACK_NAME_LEN
#undef PERSONAL_MUSIC_BOX_TRACK_BEAT
#undef PERSONAL_MUSIC_BOX_DEFAULT_VOLUME
#undef PERSONAL_MUSIC_BOX_UPLOAD_LOCK_TIMEOUT
#undef PERSONAL_MUSIC_BOX_MAX_LYRICS
#undef PERSONAL_MUSIC_BOX_MAX_LYRIC_LENGTH
#undef PERSONAL_MUSIC_BOX_MAX_LYRICS_FILE_SIZE
#undef PERSONAL_MUSIC_BOX_LYRICS_INTERVAL
#undef PERSONAL_MUSIC_BOX_LYRICS_GRACE
#undef PERSONAL_MUSIC_BOX_MIN_LYRIC_SPACING
