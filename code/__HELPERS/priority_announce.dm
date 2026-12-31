// Возвращает проверенную разметку объявления с вложениями или null для обычного текста.
/proc/sanitize_announcement_media(text)
	var/static/regex/media_tag = regex("<(?:img|video)(?:\\s|/?>)", "i")
	if(!media_tag.Find(text))
		return null

	var/static/allowed_tags = json_encode(list("b", "blockquote", "br", "center", "code", "div", "em", "i", "img", "p", "source", "strong", "u", "video"))
	var/static/allowed_attributes = json_encode(list("alt", "autoplay", "controls", "height", "loop", "muted", "playsinline", "poster", "preload", "src", "title", "type", "width"))
	return rustg_sanitize_html(text, allowed_attributes, allowed_tags)

/proc/priority_announcement_style(title = "", type, sender_override)
	var/list/data = list(
		"theme" = "centcom",
		"header" = command_name(),
		"subtitle" = title,
	)

	switch(type)
		if("Priority")
			data["theme"] = "priority"
			data["header"] = "Приоритетное объявление"
		if("Captain", "CommunicationsConsole")
			data["theme"] = "communications"
			data["header"] = "Консоль связи"
		if("RequestsConsole")
			data["theme"] = "requests"
			data["header"] = "Консоль запросов"
		if("Syndicate")
			data["theme"] = "syndicate"
			data["header"] = "Синдикат"
		if("AI", "Silicon")
			data["theme"] = "silicon"
			data["header"] = "Станционный ИИ"
		if("ionstorm")
			data["theme"] = "ionstorm"
			data["header"] = "Ионный шторм"
		if("aimalf")
			data["theme"] = "aimalf"
			data["header"] = "Тревога ИИ"
		if("doomsday") // Bluemoon ADD
			data["theme"] = "aimalf"
			data["header"] = "Угроза экстерминации"
		if("outbreak5", "outbreak7")
			data["theme"] = "biohazard"
			data["header"] = "Биологическая тревога"
		else
			if(sender_override)
				var/sender_lower = lowertext("[sender_override]")
				var/command_lower = lowertext(command_name())
				data["theme"] = "custom"
				data["header"] = sender_override

				if(findtext(sender_lower, "центральное командование") || findtext(sender_lower, "central command") || findtext(sender_lower, "centcom") || findtext(sender_lower, command_lower))
					data["theme"] = "centcom"

	return data

/proc/announcement_portrait(mob/speaker)
	if(!ishuman(speaker) || !camera_can_render_subject(speaker))
		return null
	// Снимаем видимый облик анфас, не поворачивая самого персонажа.
	var/image/snapshot = new()
	snapshot.appearance = speaker.appearance
	snapshot.dir = SOUTH
	var/list/offsets = list()
	var/icon/portrait = getFlatIcon(snapshot, no_anim = TRUE, icon_offsets = offsets)
	if(!portrait)
		return null
	// Верхние 20 пикселей стандартной ячейки с учётом выступающих оверлеев.
	var/const/size = 20
	var/left = offsets["x"] + (world.icon_size - size) / 2 + 1
	var/top = offsets["y"] + world.icon_size
	portrait.Crop(left, top - size + 1, left + size - 1, top)
	return icon2base64(portrait)

/proc/build_priority_announcement(text, title = "", type, sender_override, has_important_message, body_html, mob/speaker)
	var/list/style = priority_announcement_style(title, type, sender_override)
	var/theme = style["theme"]
	var/header_text = style["header"]
	var/subtitle_text = (speaker && theme == "communications") ? speaker.name : style["subtitle"]
	var/list/classes = list(
		"priority_announcement",
		"priority_announcement--[theme]",
	)

	if(has_important_message)
		classes += "priority_announcement--important"

	var/class_string = jointext(classes, " ")
	var/header = html_encode(header_text)
	var/subtitle = html_encode(subtitle_text)
	var/body

	if(isnull(body_html) && SSstation.announcer.custom_alert_message && !has_important_message)
		body = "<span class='priority_announcement__body priority_announcement__body--custom'>[SSstation.announcer.custom_alert_message]</span>"
	else
		body = "<span class='priority_announcement__body'>[isnull(body_html) ? html_encode(text) : body_html]</span>"

	var/announcement = "<span class='[class_string]'>"
	if(speaker && (theme == "communications" || theme == "requests"))
		var/portrait = announcement_portrait(speaker)
		if(portrait)
			announcement += "<img class='priority_announcement__portrait' src='data:image/png;base64,[portrait]' alt=''>"
	announcement += "<span class='priority_announcement__source'>[header]</span>"

	if(length(subtitle_text))
		announcement += "<span class='priority_announcement__title'>[subtitle]</span>"

	announcement += body
	announcement += "</span>"

	return announcement

/proc/priority_announce(text, title = "", sound, type, sender_override, has_important_message, sound_id = "announcements", body_html, silent = FALSE, mob/speaker)
	if(!text)
		return

	var/allow_announcement_media = !isnull(body_html)
	var/announcement
	if(!silent) // Bluemoon EDIT
		if(!sound)
			sound = SSstation.announcer.get_rand_alert_sound()
		else if(SSstation.announcer.event_sounds[sound])
			sound = pick(SSstation.announcer.event_sounds[sound])

	if(type == "Captain" || type == "CommunicationsConsole")
		var/announcement_title = title
		if(!length(announcement_title))
			announcement_title = "Станционное Объявление"
		GLOB.news_network.SubmitArticle(html_encode(text), announcement_title, "Станционные Объявления", null)
	else if(type == "Syndicate")
		GLOB.news_network.SubmitArticle(html_encode(text), "Синдикат Объявляет", "Станционные Объявления", null)
	else if(type != "Priority" && type != "RequestsConsole" && type != "AI" && type != "Silicon")
		if(!sender_override)
			var/article_body = allow_announcement_media ? body_html : text
			if(title == "")
				GLOB.news_network.SubmitArticle(article_body, "Центральное Командование Объявляет", "Станционные Объявления", null)
			else
				var/article_title = allow_announcement_media ? html_encode(title) : title
				GLOB.news_network.SubmitArticle(article_title + "<br><br>" + article_body, "Центральное Командование Объявляет", "Станционные Объявления", null)

	announcement = build_priority_announcement(text, title, type, sender_override, has_important_message, body_html, speaker)

	var/list/sound_listeners = list()
	for(var/mob/listener in GLOB.player_list)
		if(isnewplayer(listener) || !listener.can_hear()) //to_chat асинхронный (очередь SSchat), его не батчим
			continue
		to_chat(listener, announcement, allow_announcement_media = allow_announcement_media)
		if(!silent && listener.client) // Bluemoon EDIT
			sound_listeners += listener.client
	send_announcement_sound(sound, sound_id, sound_listeners)

/**
 * Рассылает звук объявления, уважая тумблер SOUND_ANNOUNCEMENTS и ползунок громкости.
 *
 * Слушатели группируются по итоговой громкости и получают звук одним нативным выводом
 * на группу: поштучный SEND_SOUND на ~100 клиентов держал тик на 400+мс на каждое
 * объявление.
 *
 * Arguments:
 * * announcement_sound - путь до звукового файла либо готовый /sound
 * * sound_id - ключ ползунка громкости, см. /datum/preferences/proc/get_sound_volume
 * * listeners - список /client, которым звук предназначен
 */
/proc/send_announcement_sound(announcement_sound, sound_id = "announcements", list/listeners)
	if(!announcement_sound || !length(listeners))
		return
	var/sound/played_sound = sound(announcement_sound)
	var/list/listeners_by_volume = list()
	for(var/client/listener as anything in listeners)
		if(!client_allows_sound_category(listener, sound_id))
			continue
		var/pref_vol = resolve_sound_volume(listener, sound_id, 100)
		if(pref_vol <= 0)
			continue
		listener.duck_ambience(2 SECONDS, 0.35)
		var/volume_key = "[pref_vol]"
		var/list/volume_bucket = listeners_by_volume[volume_key]
		if(!volume_bucket)
			volume_bucket = list()
			listeners_by_volume[volume_key] = volume_bucket
		volume_bucket += listener
	for(var/volume_key in listeners_by_volume)
		played_sound.volume = text2num(volume_key)
		// Список-адресат обязан лежать в локальной переменной: для LHS-индексации
		// "a[b] << x" компилятор эмитит стрим-опкод и это рантаймит "bad savefile or list".
		var/list/send_bucket = listeners_by_volume[volume_key]
		SEND_SOUND(send_bucket, played_sound)

/// Звук-сопровождение объявления всем игрокам вне лобби, с тумблером SOUND_ANNOUNCEMENTS.
/proc/announcement_sound_to_playing_players(announcement_sound)
	var/list/listeners = list()
	for(var/mob/player as anything in GLOB.player_list)
		if(player.client && !isnewplayer(player))
			listeners += player.client
	send_announcement_sound(announcement_sound, listeners = listeners)

/**
 * Summon the crew for an emergency meeting
 *
 * Teleports the crew to a specified area, and tells everyone (via an announcement) who called the meeting. Should only be used during april fools!
 * Arguments:
 * * user - Mob who called the meeting
 * * button_zone - Area where the meeting was called and where everyone will get teleported to
 */
/proc/call_emergency_meeting(mob/living/user, area/button_zone)
	var/announcement
	announcement += "<h1 class='alert'>ТРЕВОГА!!!</h1>"
	announcement += "<br>[span_alert("[user] устраивает экстренный сбор!")]<br><br>"

	for(var/mob/mob_to_teleport in GLOB.player_list) //gotta make sure the whole crew's here!
		if(isnewplayer(mob_to_teleport) || iscameramob(mob_to_teleport))
			continue

		to_chat(mob_to_teleport, announcement)
		// Раньше этот звук шёл мимо настроек с комментарием «так надо». Теперь
		// он обычное оповещение: игрок сам решает, слышать его или нет.
		mob_to_teleport.playsound_local(mob_to_teleport, 'sound/misc/emergency_meeting.ogg', 100, FALSE, sound_id = "announcements")
		mob_to_teleport.overlay_fullscreen("emergency_meeting", /atom/movable/screen/fullscreen/scaled/emergency_meeting, 1)
		addtimer(CALLBACK(mob_to_teleport, TYPE_PROC_REF(/mob, clear_fullscreen), "emergency_meeting"), 3 SECONDS)

		if (is_station_level(mob_to_teleport.z)) //teleport the mob to the crew meeting
			var/turf/target
			var/list/turf_list = get_area_turfs(button_zone)
			while (!target && turf_list.len)
				target = pick_n_take(turf_list)
				if (isclosedturf(target))
					target = null
					continue
				mob_to_teleport.forceMove(target)

/proc/print_command_report(text = "", title = null, announce=TRUE)
	if(!title)
		title = "Секретно: [command_name()]"

	if(announce)
		priority_announce("Отчет был загружен и распечатан на всех коммуникационных консолях.", "Входящее Секретное Сообщение", 'modular_bluemoon/kovac_shitcode/sound/ambience/enc/morse.ogg', has_important_message = TRUE)

	var/datum/comm_message/M  = new
	M.title = title
	M.content =  text

	SScommunications.send_message(M)

/proc/minor_announce(message, title = "Внимание!", alert, html_encode = TRUE, silent = FALSE) // Bluemoon EDIT
	if(!message)
		return

	if (html_encode)
		title = html_encode(title)
		message = html_encode(message)

	var/notice = build_minor_announcement(title, message)
	for(var/mob/M in GLOB.player_list)
		if(!isnewplayer(M) && M.can_hear())
			to_chat(M, notice)
			if(!silent && (M.client?.prefs?.toggles & SOUND_ANNOUNCEMENTS)) // Bluemoon EDIT
				var/pref_vol = M.client?.prefs?.get_sound_volume("announcements")
				if(isnull(pref_vol))
					pref_vol = 100
				if(alert)
					SEND_SOUND(M, sound('sound/misc/notice1.ogg', volume = pref_vol))
				else
					SEND_SOUND(M, sound('sound/misc/notice2.ogg', volume = pref_vol))

// minor_announce уже обработал разметку согласно своему параметру html_encode.
/proc/build_minor_announcement(title, message)
	return span_minorannounce("<span class='system_notice__label'>Система</span><span class='system_notice__title'>[title]</span><span class='system_notice__body'>[message]</span>")

/proc/build_system_notice(title, body, theme = "notice", label = null, focus = null)
	var/list/classes = list(
		"system_notice",
		"system_notice--[theme]",
	)
	var/class_string = jointext(classes, " ")
	var/announcement = "<span class='[class_string]'>"

	if(label)
		announcement += "<span class='system_notice__label'>[html_encode(label)]</span>"

	announcement += "<span class='system_notice__title'>[html_encode(title)]</span>"

	if(focus)
		announcement += "<span class='system_notice__focus'>[html_encode(focus)]</span>"

	announcement += "<span class='system_notice__body'>[html_encode(body)]</span>"
	announcement += "</span>"

	return announcement

/proc/announce_security_level_change(level, message, raised = TRUE)
	var/state_text = raised ? "Уровень тревоги повышен" : "Уровень тревоги изменён"
	var/focus = get_security_level_notice_name(level)
	var/theme = get_security_level_notice_theme(level)
	var/html = build_system_notice(state_text, message, theme, "Система", focus)

	for(var/mob/M in GLOB.player_list)
		if(!isnewplayer(M) && M.can_hear())
			to_chat(M, html)
			M.playsound_local(M, raised ? 'sound/misc/notice1.ogg' : 'sound/misc/notice2.ogg', 100, FALSE, sound_id = "announcements")

/proc/announce_captain_arrival(displayed_rank, captain_name)
	if(!displayed_rank)
		displayed_rank = "Капитан"

	var/focus = captain_name ? "[displayed_rank] [captain_name]" : displayed_rank
	var/html = build_system_notice("Прибытие командования", "Прибытие на '[station_name()]' подтверждено. Мостик ожидает принятия командования.", "captain-arrival", "Система", focus)

	for(var/mob/M in GLOB.player_list)
		if(!isnewplayer(M) && M.can_hear())
			to_chat(M, html)
			M.playsound_local(M, 'sound/misc/notice2.ogg', 100, FALSE, sound_id = "announcements")

/proc/build_ai_upload_notice(remote_access_restored = FALSE)
	if(remote_access_restored)
		return build_system_notice("Аплоуд подключён", "Вы загружены в стационарный терминал. Связь с удалёнными устройствами восстановлена.", "ai-upload", "Система", "Доступ восстановлен")

	return build_system_notice("Аплоуд подключён", "Вы загружены в стационарный терминал. Удалённый доступ к устройствам с этого терминала недоступен.", "ai-upload", "Система", "Локальный режим")
