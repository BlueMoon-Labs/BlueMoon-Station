/datum/component/jukebox
	dupe_mode = COMPONENT_DUPE_UNIQUE
	dupe_type = /datum/component/jukebox
	var/active = FALSE
	var/list/rangers = list()
	var/stop = 0
	var/volume = 70
	var/queuecost = PRICE_CHEAP // For obj/machinery only! Set to -1 to make this jukebox require access for queueing.
	var/datum/track/playing = null
	var/datum/track/selectedtrack = null
	var/list/queuedplaylist = list()
	var/repeat = FALSE // BLUEMOON ADD зацикливание плейлистов
	var/area/privatized_area = null // BLUEMOON ADD зона которая будет забрана для конкретного джукбокса
	var/static/list/emagged_ckey_allowed = list("SmiLeYcom") // BLUEMOON ADD Список сикеев, которым разерешено пользоваться взломанной, ручной колонкой
	var/need_anchored = FALSE // Обзательно ли прикручивать для работы
	var/datum/callback/on_music_toggle
	COOLDOWN_DECLARE(error_message_cooldown)
	var/const/error_message_cooldown_time = 5 SECONDS
	COOLDOWN_DECLARE(queuecooldown)
	var/const/queuecooldown_time = 1 SECONDS
	var/const/queuecooldown_time_max = 12 SECONDS
	/// equal-power кроссфейд
	var/use_crossfade = TRUE
	/// Запись текущего трека в SSjukeboxes.activejukeboxes
	var/list/current_jukeinfo = null
	/// Уходящий трек, который ещё доигрывает во время кроссфейда.
	var/list/crossfade_old_info = null
	/// world.time, когда уходящий трек должен закончиться.
	var/crossfade_old_stop = 0
	/// Поколение перехода
	var/crossfade_generation = 0
	/// Поколение текущего трека
	var/track_generation = 0
	var/crossfade_timing_active = FALSE
	/// Минимум/максимум перехода
	var/const/JUKEBOX_CROSSFADE_MIN = 1 SECONDS
	var/const/JUKEBOX_CROSSFADE_MAX = 12 SECONDS
	var/const/JUKEBOX_CROSSFADE_DEFAULT = 6 SECONDS
	/// Сколько битов следующего трека укладываем в переход.
	var/const/JUKEBOX_CROSSFADE_TARGET = 6 SECONDS
	var/const/JUKEBOX_CROSSFADE_MIN_BEATS = 4
	var/const/JUKEBOX_CROSSFADE_MAX_BEATS = 16
	/// Длительность текущего перехода
	var/crossfade_length = JUKEBOX_CROSSFADE_DEFAULT

/datum/component/jukebox/Initialize(_need_anchored, _queuecost, _volume, _on_music_toggle)
	. = ..()
	var/static/first_initial
	if(!first_initial)
		for(var/i = 1, i <= emagged_ckey_allowed.len, i++)
			emagged_ckey_allowed[i] = lowertext(emagged_ckey_allowed[i])
		first_initial = TRUE

	if(!isobj(parent))
		return COMPONENT_INCOMPATIBLE
	if(isnum(_need_anchored)) // False || True
		need_anchored = _need_anchored
	if(isnum(_queuecost) && _queuecost >= 0)
		queuecost = _queuecost
	if(isnum(_volume) && _volume >= 0)
		volume = _volume
	on_music_toggle = _on_music_toggle
	var/obj/box = parent
	if(box.obj_flags & EMAGGED)
		emag_act(silent = TRUE)
	RegisterSignal(parent, COMSIG_MOUSEDROP_ONTO, PROC_REF(on_mouse_dropped)) // Для удобства
	RegisterSignal(parent, COMSIG_ITEM_ATTACK_SELF, PROC_REF(interact)) // Для предметов
	RegisterSignal(parent, COMSIG_ATOM_ATTACK_GHOST, PROC_REF(interact)) // Для гостов
	RegisterSignal(parent, COMSIG_ATOM_ATTACK_HAND, PROC_REF(on_attack_hand)) // Для машинерии
	RegisterSignal(parent, COMSIG_ATOM_EMAG_ACT, PROC_REF(on_emag_act))

/datum/component/jukebox/UnregisterFromParent()
	UnregisterSignal(parent, list(COMSIG_MOUSEDROP_ONTO, COMSIG_ITEM_ATTACK_SELF, COMSIG_ATOM_ATTACK_GHOST, COMSIG_ATOM_ATTACK_HAND, COMSIG_ATOM_EMAG_ACT))
	QDEL_NULL(on_music_toggle)
	release_privatized_area()
	return ..()

/datum/component/jukebox/proc/on_emag_act(atom/source)
	SIGNAL_HANDLER

	var/obj/box = parent
	// Только стационарные можно емагнуть
	if(!need_anchored || box.obj_flags & EMAGGED)
		return

	emag_act(usr)

/datum/component/jukebox/proc/emag_act(mob/user, silent = FALSE)

	var/obj/box = parent
	queuecost = PRICE_FREE
	box.obj_flags |= EMAGGED
	box.req_one_access = null

	if(user)
		log_admin("[key_name(user)] emagged [box] at [AREACOORD(box)]")
		to_chat(user, span_warning("Вы обошли ограничитель громкости звука в [box] и включили бесплатное воспроизведение."))

/datum/component/jukebox/proc/on_mouse_dropped(atom/source, atom/dropping, mob/user)
	SIGNAL_HANDLER

	if(!user || dropping != user || !user.canUseTopic(parent, TRUE, no_tk = TRUE, check_resting = FALSE))
		return
	interact(source, user)

/datum/component/jukebox/proc/on_attack_hand(atom/source, mob/user)
	SIGNAL_HANDLER

	var/obj/box = parent
	if(!box.anchored)
		return
	interact(source, user)

/datum/component/jukebox/proc/interact(atom/source, mob/user)
	SIGNAL_HANDLER

	if(!user)
		return

	var/obj/box = parent
	// Ручная, емагнутая колонка. Сkey не в списке и не антаг
	if(isliving(user) && (box.obj_flags & EMAGGED) && !box.anchored && !((lowertext(user.ckey) in emagged_ckey_allowed) || user.mind?.antag_datums))
		var/mob/living/L = user
		var/static/list/messages = list(
			"Нельзя, запрещено.",
			"Только для Айко.",
			"Только для крутышей.",
			"Убейся.",
			"11010000 10111100 11010000 10110000 11010001 10000010 11010001 10001100 100000 11010000 10110101 11010000 10110001 11010000 10110000 11010000 10111011",
			"А я всё думал, когда же ты появишься.",
			"Хочу джамбургер.",
			"Сегодня нас атакуют танки, авиация и корабли. А знаете, где ещё есть танки, авиация и корабли? Конечно же, в Война Гром. Война Гром - это компьютерная многопользовательская онлайн-игра...",
			"Ты мне сейчас не поверишь, но там ебать сколько посуды, которая сама себя никак не вымоет.",
			"B чём сила, брат? В ОМах.",
			"В чём сопротивление, брат? В острых козырьках.",
			"В чём измеряют напряжение, брат? В Томасах Шелби.",
			"We can't expect god to do all the work.",
			"Заканчивай свой звонок и поцелуй меня в сладкие уста. Романтики хочется.",
			"Не надо делать мне как лучше, оставьте мне как хорошо.",
			"Я не хотела Вас обидеть, случайно просто повезло.",
			"Поскольку времени немного, я вкратце матом объясню.",
			"Башка сегодня отключилась, не вся, конечно, - есть могу.",
			"Следить стараюсь за фигурой, чуть отвлекусь - она жует.",
			"Шаман за скверную погоду недавно в бубен получил.",
			"Всё вроде с виду в шоколаде, но если внюхаться - то нет.",
			"Обидеть Таню может каждый, не каждый может убежать.",
			"Ищу приличную работу, но чтоб не связана с трудом.",
			"Мои намеренья прекрасны, пойдёмте, тут недалеко.",
			"Я за тебя переживаю - вдруг у тебя всё хорошо.",
			"Держи вот этот подорожник - щас врежу, сразу приложи.",
			"Я понимаю, что Вам нечем, но всё ж попробуйте понять.",
			"Мы были б идеальной парой, конечно, если бы не ты.",
			"Как говорится, всё проходит, но может кое-что застрять.",
			"Кого хочу я осчастливить, тому спасенья уже нет.",
			"А ты готовить-то умеешь? — Я вкусно режу колбасу.",
			"Звони почаще - мне приятно на твой «пропущенный» смотреть.",
			"Зачем учить нас, как работать, вы научитесь как платить.",
			"Характер у меня тяжёлый, всё потому, что золотой.",
			"Чтоб дело мастера боялось, он знает много страшных слов.",
			"Вы мне хотели жизнь испортить? Спасибо, справилась сама.",
			"Её сбил конь средь изб горящих, она нерусскою была…",
			"Когда все крысы убежали, корабль перестал тонуть.",
			"Дела идут пока отлично, поскольку к ним не приступал.",
			"Работаю довольно редко, а недовольно каждый день.",
			"Была такою страшной сказка, что дети вышли покурить.",
			"Когда на планы денег нету, они становятся мечтой.",
			"Женат два раза неудачно - одна ушла, вторая - нет.",
			"Есть всё же разум во Вселенной, раз не выходит на контакт.",
			"Уж вроде ноги на исходе, а юбка всё не началась.",
			"Я попросил бы Вас остаться, но вы ж останетесь, боюсь.",
			"Для женщин нет такой проблемы, которой им бы не создать.",
			"Олегу не везёт настолько, что даже лифт идет в депо.",
			"Мы называем это жизнью, а это просто список дел.",
			"И жили счастливо и долго… он долго, счастливо она.",
			"Не копай противнику яму, сам туда ляжешь.",
			"Кто глубоко скорбит - тот истово любил."
		)
		var/message = pick(messages)
		box.visible_message(span_big_warning(message))
		box.balloon_alert_to_viewers(message)
		playsound(box, 'sound/misc/compiler-failure.ogg', 25, TRUE)
		L.DefaultCombatKnockdown(100)
		L.adjustFireLoss(rand(25, 50))
		L.dropItemToGround(box, TRUE)
		return

	INVOKE_ASYNC(src, PROC_REF(ui_interact), user)

/datum/component/jukebox/ui_status(mob/user)
	var/obj/box = parent
	if(!box)
		return UI_CLOSE
	if(need_anchored && !box.anchored)
		to_chat(user, span_warning("Это устройство должно быть прикручено к полу!"))
		return UI_CLOSE
	if((queuecost < 0 && !box.allowed(user)) && !isobserver(user))
		to_chat(user,span_warning("Недостаточный уровень допуска."))
		user.playsound_local(box, 'sound/misc/compiler-failure.ogg', 25, TRUE)
		return UI_CLOSE
	if(!SSjukeboxes.songs.len && !isobserver(user))
		to_chat(user, span_warning("Для вашей станции нет одобренных музыкальных треков. Обратитесь к центральному командованию с запросом на одобрение."))
		playsound(box, 'sound/misc/compiler-failure.ogg', 25, TRUE)
		return UI_CLOSE
	return ..()

/datum/component/jukebox/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		var/obj/box = parent
		ui = new(user, src, "Jukebox", box.name)
		ui.open()

/datum/component/jukebox/ui_static_data(mob/user)
	var/list/data = list()
	data["songs"] = SSjukeboxes.song_names
	var/list/song_groups = list()
	for(var/datum/track/track in SSjukeboxes.songs)
		song_groups[track.song_name] = track.song_group
	data["song_groups"] = song_groups
	return data

/datum/component/jukebox/ui_data(mob/user)
	var/obj/box = parent
	var/list/data = list()
	data["active"] = active
	data["queued_tracks"] = list()
	for (var/i = 1, i <= queuedplaylist.len, i++)
		var/datum/track/S = queuedplaylist[i]
		data["queued_tracks"] += list(
			list(
				index = i,
				name = S.song_name
			)
		)
	data["track_selected"] = null
	data["track_title"] = null
	data["track_artist"] = null
	data["track_cover"] = null
	data["track_length"] = null
	if(playing)
		data["track_selected"] = playing.song_name
		data["track_title"] = playing.song_title || playing.song_name
		data["track_artist"] = playing.song_artist
		data["track_cover"] = SSjukeboxes.get_track_cover_url(playing, user?.client)
		data["track_length"] = DisplayTimeText(max(1, playing.play_end_ds - playing.play_start_ds))
	data["volume"] = volume
	data["is_emagged"] = (box.obj_flags & EMAGGED)
	data["cost_for_play"] = queuecost
	data["has_access"] = box.allowed(user)
	data["repeat"] = repeat
	data["crossfade"] = use_crossfade
	data["favorite_tracks"] = user?.client?.prefs?.favorite_tracks
	data["playlists"] = user?.client?.prefs?.playlists

	return data

/datum/component/jukebox/ui_act(action, list/params)
	. = ..()
	if(.)
		return
	var/obj/box = parent
	var/static/list/access_actions = list("toggle", "repeat", "toggle_crossfade", "move_queue", "clear_queue", "remove_from_queue", "set_volume")
	if((action in access_actions) && !box.allowed(usr))
		return
	switch(action)
		if("toggle")
			if(QDELETED(src) || QDELETED(box))
				return
			if(!active && !playing)
				activate_music()
			else
				stop = 0
			return TRUE
		if("repeat")
			repeat = !repeat
			return TRUE
		if("toggle_crossfade")
			use_crossfade = !use_crossfade
			return TRUE
		if("move_queue")
			return move_queued_track(params["index"], params["up"])
		if("add_to_queue")
			return add_to_queue(params["track"], usr, params["up"])
		if("select_track")
			var/selected = params["track"]
			if(QDELETED(src) || QDELETED(box) || !selected || !istype(SSjukeboxes.songs_by_name[selected], /datum/track))
				return
			selectedtrack = SSjukeboxes.songs_by_name[selected]
			return TRUE
		if("set_volume")
			return set_volume(params["volume"])
		if("clear_queue")
			if(!LAZYLEN(queuedplaylist))
				return
			box.say("Очередь очищена, удалено треков: [queuedplaylist.len]")
			LAZYCLEARLIST(queuedplaylist)
			return TRUE
		if("remove_from_queue")
			var/index = params["index"]
			if(!index || !queuedplaylist.len || index < 1 || index > queuedplaylist.len)
				return
			var/datum/track/song_to_remove = queuedplaylist[index]
			queuedplaylist.Cut(index, index + 1)
			box.say("[song_to_remove.song_name] была удалена из очереди.")
			return TRUE
		if("new_playlist", "change_playlist", "to_playlist", "move_playlist", "set_playlist_index", "playlist_to_queue", "json", "toggle_favorite", "move_favorite", "set_favorite_index")
			var/mob/living/L = usr
			var/datum/preferences/prefs = L?.client?.prefs
			if(!prefs)
				return
			var/current_playlist_name = strip_control_chars(params["playlist"])
			var/track = params["track"]
			switch(action)
				if("new_playlist")
					return prefs.playlists_new()
				if("change_playlist")
					return prefs.playlists_change(current_playlist_name, params["delete"])
				if("to_playlist")
					return prefs.playlist_track_change(track, current_playlist_name, params["remove"])
				if("move_playlist")
					return prefs.playlist_tack_move(track, current_playlist_name, params["up"])
				if("set_playlist_index")
					return prefs.playlist_track_set_index(params["index"], track, current_playlist_name)
				if("json")
					return params["playlist_mode"] ? prefs.playlists_json() : prefs.favorite_tracks_json()
				if("playlist_to_queue")
					if(!(current_playlist_name in prefs.playlists))
						return
					var/list/current_playlist = prefs.playlists[current_playlist_name]
					if(!LAZYLEN(current_playlist))
						return
					return add_to_queue(reverseList(current_playlist), usr, FALSE)
				if("toggle_favorite")
					return prefs.favorite_tracks_toggle(track)
				if("move_favorite")
					return prefs.favorite_tracks_move(track, params["up"])
				if("set_favorite_index")
					return prefs.favorite_track_set_index(params["index"], track)

/// Сдвигает трек очереди на одну позицию; с края переносит на другой конец. Дубли в очереди - норма при повторе.
/datum/component/jukebox/proc/move_queued_track(track_index, up)
	var/queue_length = length(queuedplaylist)
	if(!isnum(track_index) || track_index != round(track_index) || track_index < 1 || track_index > queue_length)
		return FALSE
	var/datum/track/track = queuedplaylist[track_index]
	var/to_index = up ? track_index - 1 : track_index + 1
	if(to_index < 1)
		queuedplaylist.Cut(track_index, track_index + 1)
		queuedplaylist += track
	else if(to_index > queue_length)
		queuedplaylist.Cut(track_index, track_index + 1)
		queuedplaylist.Insert(1, track)
	else
		queuedplaylist.Swap(track_index, to_index)
	return TRUE

/// Принимает число или "reset"/"min"/"max" из интерфейса
/datum/component/jukebox/proc/set_volume(new_volume)
	var/obj/box = parent
	var/max_volume = (box.obj_flags & EMAGGED) ? JUKEBOX_MAX_VOLUME_EMAGGED : JUKEBOX_MAX_VOLUME
	switch(new_volume)
		if("reset")
			volume = initial(volume)
		if("min")
			volume = 0
		if("max")
			volume = max_volume
		else
			var/volume_number = isnum(new_volume) ? new_volume : text2num(new_volume)
			if(!isnum(volume_number))
				return FALSE
			volume = clamp(volume_number, 0, max_volume)
	var/jukefalloff = volume / JUKEBOX_VOLUME_TO_FALLOFF
	var/juke_index = current_jukeinfo ? SSjukeboxes.activejukeboxes.Find(current_jukeinfo) : SSjukeboxes.findjukeboxindex(box)
	if(juke_index)
		SSjukeboxes.updatejukebox(juke_index, jukefalloff = jukefalloff)
	if(crossfade_old_info)
		var/old_index = SSjukeboxes.activejukeboxes.Find(crossfade_old_info)
		if(old_index && old_index != juke_index)
			SSjukeboxes.updatejukebox(old_index, jukefalloff = jukefalloff)
	return TRUE

/datum/component/jukebox/proc/add_to_queue(list/tracks, mob/user, to_top = FALSE)
	var/obj/box = parent
	if(QDELETED(src) || QDELETED(box) || !tracks || !COOLDOWN_FINISHED(src, queuecooldown))
		return

	var/list/available = SSjukeboxes.songs_by_name
	if(!islist(tracks))
		tracks = list(tracks)

	var/list/tracks_to_queue = list()
	for(var/selected in tracks)
		var/datum/track/selectedtrack = available[selected]
		if(!istype(selectedtrack))
			continue
		tracks_to_queue += selectedtrack
	if(!tracks_to_queue.len)
		return

	var/need_pay = isliving(user) && !box.allowed(user) && queuecost && ismachinery(box)
	if(need_pay && tracks_to_queue.len > 1)
		var/confirm = tgui_alert(user, "Общая сумма за добавление в очередь составит: [tracks_to_queue.len * queuecost]cr. Продолжить?", "Предупреждение об оплате", list("Да","Нет"))
		if(confirm != "Да")
			return

	var/count_added = 0
	var/spend = 0
	var/datum/track/last_selectedtrack
	var/obj/item/card/id/id_card
	for(var/datum/track/selectedtrack in tracks_to_queue)
		if(need_pay)
			var/obj/machinery/box_machine = box
			var/mob/living/L = user
			if(!id_card)
				id_card = L.get_idcard(TRUE)
			if(!box_machine.can_transact(id_card))
				if(COOLDOWN_FINISHED(src, error_message_cooldown))
					playsound(box, 'sound/misc/compiler-failure.ogg', 25, TRUE)
					COOLDOWN_START(src, error_message_cooldown, error_message_cooldown_time)
				break
			if(!box_machine.attempt_transact(id_card, queuecost))
				if(COOLDOWN_FINISHED(src, error_message_cooldown))
					box.say("Недостаточно средств для оплаты[tracks_to_queue.len > 1 ? " всех треков" : ""].")
					playsound(box, 'sound/misc/compiler-failure.ogg', 25, TRUE)
					COOLDOWN_START(src, error_message_cooldown, error_message_cooldown_time)
					sleep(0.3 SECONDS)
				break
			spend += queuecost

		if(to_top)
			queuedplaylist.Insert(1, selectedtrack)
		else
			queuedplaylist += selectedtrack
		last_selectedtrack = selectedtrack
		++count_added
		. = TRUE

	if(!.)
		return
	if(spend)
		to_chat(user, span_notice("Вы потратили [spend]cr поставив в очередь [count_added > 1? "[count_added] треков" : last_selectedtrack.song_name]."))
		log_econ("[spend] credits were inserted into [box] by [key_name(user)] (ID: [id_card?.registered_account?.account_holder]) to queue [count_added > 1 ? "[count_added] tracks" : last_selectedtrack.song_name].")

	if(count_added > 1)
		box.say("[count_added] треков добавлено в очередь.")
	else if(active)
		box.say("[last_selectedtrack.song_name] добавлена в очередь.")

	if(!playing)
		activate_music()
	playsound(box, 'sound/machines/ping.ogg', 50, TRUE)
	COOLDOWN_START(src, queuecooldown, clamp(queuecooldown_time*count_added, 0, queuecooldown_time_max))
	return TRUE

/datum/component/jukebox/proc/activate_music(crossfade = FALSE)
	var/obj/box = parent
	if((playing && !crossfade) || !queuedplaylist.len)
		return FALSE
	// BLUEMOON ADD - Making sure not to play track if all jukebox channels are busy. That shouldn't happen.
	if(!SSjukeboxes.freejukeboxchannels.len)
		if(COOLDOWN_FINISHED(src, error_message_cooldown))
			box.say("Не удается воспроизвести песню: превышен лимит воспроизводимых в данный момент треков.")
			COOLDOWN_START(src, error_message_cooldown, error_message_cooldown_time)
		return FALSE
	if(!check_area())
		return FALSE
	// BLUEMOON ADD END
	var/list/old_info = current_jukeinfo
	var/old_stop = stop
	playing = queuedplaylist[1]
	var/jukeboxslottotake = SSjukeboxes.addjukebox(box, playing, volume / JUKEBOX_VOLUME_TO_FALLOFF)
	if(jukeboxslottotake)
		var/list/new_info = SSjukeboxes.activejukeboxes[jukeboxslottotake]
		current_jukeinfo = new_info
		if(crossfade && old_info)
			SSjukeboxes.setjukeboxgain(new_info, 0.01)
			SSjukeboxes.setjukeboxgain(old_info, 1)
			crossfade_old_info = old_info
			crossfade_old_stop = old_stop
			crossfade_generation++
			var/generation = crossfade_generation
			if(!crossfade_timing_active)
				crossfade_timing_active = TRUE
				SSjukeboxes.begin_crossfade_timing()
			if(crossfade_length <= 0)
				crossfade_length = JUKEBOX_CROSSFADE_DEFAULT
			var/steps = max(1, round(crossfade_length))
			for(var/step in 1 to steps)
				addtimer(CALLBACK(src, PROC_REF(crossfade_step), generation, step, steps), step * (crossfade_length / steps))
		else
			SSjukeboxes.setjukeboxgain(new_info, 1)
		active = TRUE
		START_PROCESSING(SSobj, src)
		stop = world.time + max(1, playing.play_end_ds - playing.play_start_ds)
		track_generation++
		addtimer(CALLBACK(src, PROC_REF(crossfade_timer), track_generation), max(stop - world.time - JUKEBOX_CROSSFADE_MAX, 0))
		//BLUEMOON ADD повтор плейлиста (трек добавляется в конец плейлиста)
		if(repeat)
			queuedplaylist += queuedplaylist[1]
		// BLUEMOON ADD стационарные джукбоксы забирают приоритет зоны себе и если сидеть в этой зоне играет только их музыка
		if(need_anchored)
			release_privatized_area()
			var/area/juke_area = get_area(parent)
			if(juke_area)
				juke_area.jukebox_privatized_by = box
				privatized_area = juke_area

		//BLUEMOON ADD END
		queuedplaylist.Cut(1, 2)
		box.say("Сейчас играет: [playing.song_name]")
		playsound(box, 'sound/machines/terminal_insert_disc.ogg', 50, TRUE)
		on_music_toggle?.Invoke(TRUE)
		return TRUE
	else
		return FALSE

/// Точный старт перехода
/datum/component/jukebox/proc/crossfade_timer(generation)
	if(QDELETED(src) || generation != track_generation || !active || !use_crossfade || !stop)
		return
	if(!queuedplaylist.len)
		addtimer(CALLBACK(src, PROC_REF(crossfade_timer), generation), 2 SECONDS)
		return
	var/length = crossfade_length_for(playing, queuedplaylist[1])
	var/desired = stop - length
	if(world.time < desired - 1)
		addtimer(CALLBACK(src, PROC_REF(crossfade_timer), generation), desired - world.time)
		return
	begin_crossfade()

/// Длина перехода
/datum/component/jukebox/proc/crossfade_length_for(datum/track/old_track, datum/track/new_track)
	var/old_playable = old_track ? max(1, old_track.play_end_ds - old_track.play_start_ds) : JUKEBOX_CROSSFADE_DEFAULT
	var/new_playable = new_track ? max(1, new_track.play_end_ds - new_track.play_start_ds) : JUKEBOX_CROSSFADE_DEFAULT
	var/length = JUKEBOX_CROSSFADE_DEFAULT

	if(old_track?.bpm > 0 && old_track.bpm_confidence >= 0.1)
		var/beat_ds = 600 / old_track.bpm
		var/beats = clamp(
			round(JUKEBOX_CROSSFADE_TARGET / beat_ds),
			JUKEBOX_CROSSFADE_MIN_BEATS,
			JUKEBOX_CROSSFADE_MAX_BEATS
		)
		length = beats * beat_ds

		var/desired_start = old_track.play_end_ds - length
		var/beat_index = round((desired_start - old_track.beat_offset_ds) / beat_ds)
		var/aligned_start = old_track.beat_offset_ds + beat_index * beat_ds
		var/aligned_length = old_track.play_end_ds - aligned_start
		if(aligned_length >= JUKEBOX_CROSSFADE_MIN && aligned_length <= JUKEBOX_CROSSFADE_MAX)
			length = aligned_length

	length = clamp(length, JUKEBOX_CROSSFADE_MIN, JUKEBOX_CROSSFADE_MAX)
	length = min(length, old_playable, new_playable)
	return max(round(length), 1)

/// Запускает следующий трек за вычисленную длину до конца текущего.
/datum/component/jukebox/proc/begin_crossfade()
	if(!use_crossfade || crossfade_old_info || !active || !queuedplaylist.len)
		return
	// Один и тот же трек поверх самого себя даёт фазирование
	// для повторения делаем конкретную паузу.
	if(queuedplaylist[1] == playing)
		return
	crossfade_length = crossfade_length_for(playing, queuedplaylist[1])
	// Если трек поставили в очередь поздно, переход не должен вылезти за конец.
	crossfade_length = min(crossfade_length, max(stop - world.time, 1))
	activate_music(TRUE)

/// Equal-power кривая кроссфейда
/proc/jukebox_crossfade_gains(progress)
	progress = clamp(progress, 0, 1)
	return list(cos(progress * 90), max(sin(progress * 90), 0.01))

/datum/component/jukebox/proc/crossfade_step(generation, step, steps)
	if(QDELETED(src) || generation != crossfade_generation)
		return
	var/progress = step / steps
	var/list/gains = jukebox_crossfade_gains(progress)
	var/gain_out = gains[1]
	var/gain_in = gains[2]
	if(crossfade_old_info)
		SSjukeboxes.setjukeboxgain(crossfade_old_info, gain_out)
	if(current_jukeinfo)
		SSjukeboxes.setjukeboxgain(current_jukeinfo, gain_in)
	if(step >= steps)
		if(crossfade_old_info)
			SSjukeboxes.setjukeboxgain(crossfade_old_info, 0)
		if(current_jukeinfo)
			SSjukeboxes.setjukeboxgain(current_jukeinfo, 1)
		finish_crossfade_timing()

/// Возвращает SSjukeboxes обычный интервал, когда переход закончился
/datum/component/jukebox/proc/finish_crossfade_timing()
	if(!crossfade_timing_active)
		return
	crossfade_timing_active = FALSE
	SSjukeboxes.end_crossfade_timing()

/// Убирает уходящий трек, когда его время действительно вышло.
/datum/component/jukebox/proc/finish_crossfade_old()
	if(!crossfade_old_info)
		return
	if(crossfade_old_info == current_jukeinfo)
		crossfade_old_info = null
		crossfade_old_stop = 0
		return
	SSjukeboxes.removejukebox_info(crossfade_old_info)
	crossfade_old_info = null
	crossfade_old_stop = 0

/datum/component/jukebox/proc/check_area(silent = FALSE)
	. = TRUE
	var/obj/box = parent
	if(box.obj_flags & EMAGGED) // Без проверки для взломанных колонок
		return
	var/area/juke_area = get_area(box)
	if(juke_area?.jukebox_privatized_by && juke_area.jukebox_privatized_by != box)
		if(!silent && COOLDOWN_FINISHED(src, error_message_cooldown))
			box.say("Ошибка датчика вибрации. Необходимо сократить количество музыкальных автоматов в этом районе.")
			COOLDOWN_START(src, error_message_cooldown, error_message_cooldown_time)
		return FALSE

/// Зону мог перехватить взломанный джукбокс: снимаем только собственную приватизацию
/datum/component/jukebox/proc/release_privatized_area()
	if(privatized_area?.jukebox_privatized_by == parent)
		privatized_area.jukebox_privatized_by = null
	privatized_area = null

/datum/component/jukebox/proc/dance_over()
	release_privatized_area()
	crossfade_generation++
	track_generation++
	if(crossfade_old_info)
		SSjukeboxes.removejukebox_info(crossfade_old_info)
		crossfade_old_info = null
		crossfade_old_stop = 0
	if(current_jukeinfo)
		SSjukeboxes.removejukebox_info(current_jukeinfo)
		current_jukeinfo = null
	finish_crossfade_timing()
	STOP_PROCESSING(SSobj, src)
	playing = null
	rangers = list()

/datum/component/jukebox/process(delta_time)
	// Уходящий трек доиграл - снимаем его запись, не трогая новый.
	if(crossfade_old_info && world.time >= crossfade_old_stop)
		finish_crossfade_old()

	if(active && world.time < stop)
		if(use_crossfade && !crossfade_old_info && queuedplaylist.len)
			var/length = crossfade_length_for(playing, queuedplaylist[1])
			if(stop - world.time <= length)
				crossfade_length = length
				begin_crossfade()
		if(!check_area())
			stop = 0
		else
			return

	var/obj/box = parent
	active = FALSE
	dance_over()
	if(stop && queuedplaylist.len)
		activate_music()
	else
		playsound(box,'sound/machines/terminal_off.ogg',50,1)
		playing = null
		stop = 0
		on_music_toggle?.Invoke(FALSE)

/datum/component/jukebox/Destroy()
	dance_over()
	. = ..()



//////////////////// DISCO ////////////////////
/datum/component/jukebox/disco
	var/list/spotlights = list()
	var/list/sparkles = list()
	/// Номер живой корутины подсветки: каждый запуск lights_spin забирает себе
	/// новый, и все прежние обязаны выйти на ближайшем guard'е.
	var/lights_generation = 0

/datum/component/jukebox/disco/activate_music(crossfade = FALSE)
	. = ..(crossfade)
	if(!.)
		return
	if(crossfade)
		return
	dance_setup()
	INVOKE_ASYNC(src, PROC_REF(lights_spin))

/datum/component/jukebox/disco/proc/dance_setup()
	var/turf/cen = get_turf(parent)
	FOR_DVIEW(var/turf/t, 3, cen, INVISIBILITY_LIGHTING)
		if(t.x == cen.x && t.y > cen.y)
			var/obj/item/flashlight/spotlight/L = new /obj/item/flashlight/spotlight(t)
			L.light_color = LIGHT_COLOR_RED
			L.light_power = 30-(get_dist(parent,L)*8)
			L.range = 1+get_dist(parent, L)
			spotlights+=L
			continue
		if(t.x == cen.x && t.y < cen.y)
			var/obj/item/flashlight/spotlight/L = new /obj/item/flashlight/spotlight(t)
			L.light_color = LIGHT_COLOR_PURPLE
			L.light_power = 30-(get_dist(parent,L)*8)
			L.range = 1+get_dist(parent, L)
			spotlights+=L
			continue
		if(t.x > cen.x && t.y == cen.y)
			var/obj/item/flashlight/spotlight/L = new /obj/item/flashlight/spotlight(t)
			L.light_color = LIGHT_COLOR_YELLOW
			L.light_power = 30-(get_dist(parent,L)*8)
			L.range = 1+get_dist(parent, L)
			spotlights+=L
			continue
		if(t.x < cen.x && t.y == cen.y)
			var/obj/item/flashlight/spotlight/L = new /obj/item/flashlight/spotlight(t)
			L.light_color = LIGHT_COLOR_GREEN
			L.light_power = 30-(get_dist(parent,L)*8)
			L.range = 1+get_dist(parent, L)
			spotlights+=L
			continue
		if((t.x+1 == cen.x && t.y+1 == cen.y) || (t.x+2==cen.x && t.y+2 == cen.y))
			var/obj/item/flashlight/spotlight/L = new /obj/item/flashlight/spotlight(t)
			L.light_color = LIGHT_COLOR_ORANGE
			L.light_power = 30-(get_dist(parent,L)*8)
			L.range = 1.4+get_dist(parent, L)
			spotlights+=L
			continue
		if((t.x-1 == cen.x && t.y-1 == cen.y) || (t.x-2==cen.x && t.y-2 == cen.y))
			var/obj/item/flashlight/spotlight/L = new /obj/item/flashlight/spotlight(t)
			L.light_color = LIGHT_COLOR_CYAN
			L.light_power = 30-(get_dist(parent,L)*8)
			L.range = 1.4+get_dist(parent, L)
			spotlights+=L
			continue
		if((t.x-1 == cen.x && t.y+1 == cen.y) || (t.x-2==cen.x && t.y+2 == cen.y))
			var/obj/item/flashlight/spotlight/L = new /obj/item/flashlight/spotlight(t)
			L.light_color = LIGHT_COLOR_BLUEGREEN
			L.light_power = 30-(get_dist(parent,L)*8)
			L.range = 1.4+get_dist(parent, L)
			spotlights+=L
			continue
		if((t.x+1 == cen.x && t.y-1 == cen.y) || (t.x+2==cen.x && t.y-2 == cen.y))
			var/obj/item/flashlight/spotlight/L = new /obj/item/flashlight/spotlight(t)
			L.light_color = LIGHT_COLOR_BLUE
			L.light_power = 30-(get_dist(parent,L)*8)
			L.range = 1.4+get_dist(parent, L)
			spotlights+=L
			continue
		continue
	FOR_DVIEW_END

#define DISCO_INFENO_RANGE (rand(85, 115)*0.01)

/// Смена трека делает active = FALSE, зовёт dance_over (QDEL_LIST по спаркам и
/// прожекторам) и тут же activate_music, который ставит active = TRUE - и всё это
/// без единого sleep. Старая корутина просыпалась уже при active = TRUE, её guard
/// не срабатывал, while(active) не заканчивался никогда, а кадр стека держал
/// последний созданный спарк, уже уничтоженный QDEL_LIST'ом. Поколение отсекает
/// такую корутину явно, а локальные ссылки на спарки и прожекторы обнуляются
/// перед каждым выходом и перед каждым sleep.
/datum/component/jukebox/disco/proc/lights_spin()
	set waitfor = FALSE
	var/generation = ++lights_generation
	var/obj/effect/overlay/sparkles/spark
	var/obj/reveal
	var/obj/item/flashlight/spotlight/glow
	for(var/i in 1 to 25)
		if(QDELETED(src) || QDELETED(parent) || !active || generation != lights_generation)
			spark = null
			return
		spark = new /obj/effect/overlay/sparkles(parent)
		spark.alpha = 0
		sparkles += spark
		switch(i)
			if(1 to 8)
				spark.orbit(parent, 30, TRUE, 60, 36, TRUE)
			if(9 to 16)
				spark.orbit(parent, 62, TRUE, 60, 36, TRUE)
			if(17 to 24)
				spark.orbit(parent, 95, TRUE, 60, 36, TRUE)
			if(25)
				spark.pixel_y = 7
				spark.forceMove(get_turf(parent))
		sleep(7)
	spark = null
	if(playing?.song_name == "Engineering's Ultimate High-Energy Hustle")
		sleep(280)
	if(QDELETED(src) || QDELETED(parent) || !active || generation != lights_generation)
		return
	for(reveal in sparkles)
		reveal.alpha = 255
	reveal = null
	while(active)
		// guard обязан жить в теле while, а не внутри вложенного for: при пустом
		// списке прожекторов тот не выполнялся ни разу и цикл крутился вечно
		if(QDELETED(src) || QDELETED(parent) || generation != lights_generation || isnull(playing))
			glow = null
			return
		for(glow in spotlights) // The multiples reflects custom adjustments to each colors after dozens of tests
			if(QDELETED(glow))
				glow = null
				return
			if(glow.light_color == LIGHT_COLOR_RED)
				glow.light_color = LIGHT_COLOR_BLUE
				glow.light_power = glow.light_power * 1.48
				glow.light_range = 0
				glow.update_light()
				continue
			if(glow.light_color == LIGHT_COLOR_BLUE)
				glow.light_color = LIGHT_COLOR_GREEN
				glow.light_range = glow.range * DISCO_INFENO_RANGE
				glow.light_power = glow.light_power * 2 // Any changes to power must come in pairs to neutralize it for other colors
				glow.update_light()
				continue
			if(glow.light_color == LIGHT_COLOR_GREEN)
				glow.light_color = LIGHT_COLOR_ORANGE
				glow.light_power = glow.light_power * 0.5
				glow.light_range = 0
				glow.update_light()
				continue
			if(glow.light_color == LIGHT_COLOR_ORANGE)
				glow.light_color = LIGHT_COLOR_PURPLE
				glow.light_power = glow.light_power * 2.27
				glow.light_range = glow.range * DISCO_INFENO_RANGE
				glow.update_light()
				continue
			if(glow.light_color == LIGHT_COLOR_PURPLE)
				glow.light_color = LIGHT_COLOR_BLUEGREEN
				glow.light_power = glow.light_power * 0.44
				glow.light_range = 0
				glow.update_light()
				continue
			if(glow.light_color == LIGHT_COLOR_BLUEGREEN)
				glow.light_color = LIGHT_COLOR_YELLOW
				glow.light_range = glow.range * DISCO_INFENO_RANGE
				glow.update_light()
				continue
			if(glow.light_color == LIGHT_COLOR_YELLOW)
				glow.light_color = LIGHT_COLOR_CYAN
				glow.light_range = 0
				glow.update_light()
				continue
			if(glow.light_color == LIGHT_COLOR_CYAN)
				glow.light_color = LIGHT_COLOR_RED
				glow.light_power = glow.light_power * 0.68
				glow.light_range = glow.range * DISCO_INFENO_RANGE
				glow.update_light()
				continue
		glow = null
		if(prob(2))  // Unique effects for the dance floor that show up randomly to mix things up
			INVOKE_ASYNC(src, PROC_REF(hierofunk))
		sleep(max(playing.song_beat, world.tick_lag))

#undef DISCO_INFENO_RANGE

/datum/component/jukebox/disco/proc/hierofunk()
	for(var/i in 1 to 10)
		spawn_atom_to_turf(/obj/effect/temp_visual/hierophant/telegraph/edge, parent, 1, FALSE)
		sleep(5)
		if(QDELETED(src) || QDELETED(parent))
			return

/datum/component/jukebox/disco/proc/dance(var/mob/living/M) //Show your moves
	set waitfor = FALSE
	// switch(rand(0,9))
	// 	if(0 to 1)
	dance2(M) // остался только эмоут, не ломающий спрайты
		// if(2 to 3)
		// 	dance3(M)
		// if(4 to 6)
		// 	dance4(M)
		// if(7 to 9)
		// 	dance5(M)

/datum/component/jukebox/disco/proc/dance2(var/mob/living/M)
	for(var/i = 1, i < 10, i++)
		for(var/d in list(NORTH,SOUTH,EAST,WEST,EAST,SOUTH,NORTH,SOUTH,EAST,WEST,EAST,SOUTH))
			M.setDir(d)
			if(i == WEST)
				M.emote("flip")
			sleep(1)
		sleep(20)

/*
/datum/component/jukebox/disco/proc/dance3(var/mob/living/M)
	var/matrix/initial_matrix = matrix(M.transform)
	for (var/i in 1 to 75)
		if (!M)
			return
		switch(i)
			if (1 to 15)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(0,1)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
			if (16 to 30)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(1,-1)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
			if (31 to 45)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(-1,-1)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
			if (46 to 60)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(-1,1)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
			if (61 to 75)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(1,0)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
		M.setDir(turn(M.dir, 90))
		switch (M.dir)
			if (NORTH)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(0,3)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
			if (SOUTH)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(0,-3)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
			if (EAST)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(3,0)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
			if (WEST)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(-3,0)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
		sleep(1)
	M.lying_fix()

/datum/component/jukebox/disco/proc/dance4(var/mob/living/M)
	var/speed = rand(1,3)
	set waitfor = 0
	var/time = 30
	while(time)
		sleep(speed)
		for(var/i in 1 to speed)
			M.setDir(pick(GLOB.cardinals))
			// update resting manually to avoid chat spam CITADEL EDIT - NO MORE RESTSPAM
			//for(var/mob/living/carbon/NS in rangers)
			//	NS.resting = !NS.resting
			//	NS.update_canmove()
		time--

/datum/component/jukebox/disco/proc/dance5(var/mob/living/M)
	animate(M, transform = matrix(180, MATRIX_ROTATE), time = 1, loop = 0)
	var/matrix/initial_matrix = matrix(M.transform)
	for (var/i in 1 to 60)
		if (!M)
			return
		if (i<31)
			initial_matrix = matrix(M.transform)
			initial_matrix.Translate(0,1)
			animate(M, transform = initial_matrix, time = 1, loop = 0)
		if (i>30)
			initial_matrix = matrix(M.transform)
			initial_matrix.Translate(0,-1)
			animate(M, transform = initial_matrix, time = 1, loop = 0)
		M.setDir(turn(M.dir, 90))
		switch (M.dir)
			if (NORTH)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(0,3)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
			if (SOUTH)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(0,-3)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
			if (EAST)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(3,0)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
			if (WEST)
				initial_matrix = matrix(M.transform)
				initial_matrix.Translate(-3,0)
				animate(M, transform = initial_matrix, time = 1, loop = 0)
		sleep(1)
	M.lying_fix()

/mob/living/proc/lying_fix()
	animate(src, transform = null, time = 1, loop = 0)
	lying_prev = 0
*/

/datum/component/jukebox/disco/dance_over()
	. = ..()
	QDEL_LIST(spotlights)
	QDEL_LIST(sparkles)

/datum/component/jukebox/disco/process()
	. = ..()
	if(active)
		for(var/mob/living/M in hearers(2, parent))
			var/obj/box = parent
			if(prob(5+(box.allowed(M)*4)) && CHECK_MOBILITY(M, MOBILITY_MOVE) && (!M.client || !(M.client.prefs.cit_toggles & NO_DISCO_DANCE)))
				dance(M)
