SUBSYSTEM_DEF(title_bm)
	name = "BlueMoon Title Screen"
	flags = SS_BACKGROUND
	init_order = INIT_ORDER_TITLE - 1
	runlevels = RUNLEVEL_LOBBY | RUNLEVELS_DEFAULT
	wait = BM_LOBBY_IMAGE_ROTATION_INTERVAL

	var/current_image
	var/list/sfw_images = list()
	var/list/nsfw_images = list()
	var/lobby_html = ""
	var/current_notice
	var/loading_image = BM_LOBBY_LOADING_GIF
	var/current_video_payload
	var/cached_static_html = ""
	var/cached_js_url = ""           // URL JS-библиотеки — вычисляется один раз в _build_static_html
	var/cached_notice_js = ""        // JS-вызов для текущего объявления — кешируется в set_notice
	var/cached_notice_escaped = ""
	var/current_sfw_image
	var/current_nsfw_image
	var/list/title_music_meta = list()
	var/title_music_meta_loaded = FALSE
	var/list/image_cache_names = list()
	var/list/lobby_bg_queue = list()
	var/list/lobby_bg_fast_queue = list()
	var/list/lobby_show_queue = list()
	var/list/lobby_music_queue = list()
	var/lobby_notice_pending = FALSE
	var/lobby_counts_pending = FALSE
	var/lobby_html_reload_pending = FALSE
	var/lobby_bg_queue_timer
	var/player_counts_timer

/datum/controller/subsystem/title_bm/proc/is_lobby_overloaded()
	if(!initialized)
		return FALSE
	if(!SSticker || !SSticker.initialized || SSticker.current_state <= GAME_STATE_SETTING_UP)
		return FALSE
	if(SSticker.current_state == GAME_STATE_PLAYING && SSticker.round_start_time \
		&& world.time - SSticker.round_start_time < BM_LOBBY_OVERLOAD_ROUND_START_GRACE)
		return FALSE
	if(!SStime_track || !SStime_track.initialized)
		return FALSE
	return SStime_track.time_dilation_current >= BM_LOBBY_OVERLOAD_TD_CURRENT \
		|| SStime_track.time_dilation_avg_fast >= BM_LOBBY_OVERLOAD_TD_AVG_FAST

/datum/controller/subsystem/title_bm/proc/_has_pending_lobby_work()
	return length(lobby_show_queue) || length(lobby_bg_queue) || length(lobby_bg_fast_queue) || length(lobby_music_queue) \
		|| lobby_notice_pending || lobby_counts_pending || lobby_html_reload_pending

/datum/controller/subsystem/title_bm/proc/_schedule_lobby_work()
	if(QDELETED(src) || lobby_bg_queue_timer || !_has_pending_lobby_work())
		return
	var/delay
	if(is_lobby_overloaded())
		delay = BM_LOBBY_OVERLOAD_RETRY_INTERVAL
	else if(length(lobby_bg_fast_queue))
		delay = BM_LOBBY_ADMIN_BG_QUEUE_INTERVAL
	else
		delay = BM_LOBBY_BG_QUEUE_INTERVAL
	lobby_bg_queue_timer = addtimer(CALLBACK(src, PROC_REF(_process_lobby_bg_queue)), delay, TIMER_STOPPABLE|TIMER_UNIQUE|TIMER_OVERRIDE)

/datum/controller/subsystem/title_bm/proc/queue_lobby_show(mob/dead/new_player/player)
	if(QDELETED(player) || !islist(lobby_show_queue) || (player in lobby_show_queue))
		return
	lobby_show_queue += player
	_schedule_lobby_work()

/datum/controller/subsystem/title_bm/proc/queue_lobby_bg_refresh(mob/dead/new_player/player, fast = FALSE)
	if(QDELETED(player))
		return
	if(fast)
		if(!islist(lobby_bg_fast_queue))
			return
		if(islist(lobby_bg_queue) && (player in lobby_bg_queue))
			lobby_bg_queue -= player
		if(player in lobby_bg_fast_queue)
			return
		lobby_bg_fast_queue += player
	else
		if(!islist(lobby_bg_queue) || (player in lobby_bg_queue))
			return
		if(islist(lobby_bg_fast_queue) && (player in lobby_bg_fast_queue))
			return
		lobby_bg_queue += player
	_schedule_lobby_work()

/datum/controller/subsystem/title_bm/proc/queue_lobby_music(client/C)
	if(QDELETED(C) || !islist(lobby_music_queue) || (C in lobby_music_queue))
		return
	lobby_music_queue += C
	_schedule_lobby_work()

/datum/controller/subsystem/title_bm/proc/_broadcast_current_notice()
	if(!current_notice)
		return
	for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
		if(!player.bm_can_receive_lobby_updates())
			continue
		player.client << output("'[cached_notice_escaped]','error'", "bm_lobby_browser:bm_show_notice")

/// Перечитывает BM_LOBBY_HTML_FILE с диска и пересылает свежий HTML всем игрокам в лобби.
/// Возвращает количество обновлённых клиентов.
/datum/controller/subsystem/title_bm/proc/reload_lobby_html()
	if(fexists(BM_LOBBY_HTML_FILE))
		lobby_html = _parse_lobby_html(file2text(BM_LOBBY_HTML_FILE))
	else
		lobby_html = ""
		log_game("[name]: файл лобби [BM_LOBBY_HTML_FILE] не найден — используется запасная преамбула из кода.")
	var/refreshed = 0
	if(is_lobby_overloaded())
		lobby_html_reload_pending = TRUE
		_schedule_lobby_work()
		return refreshed
	for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
		if(!player.bm_is_lobby_viewer())
			continue
		INVOKE_ASYNC(player, TYPE_PROC_REF(/mob/dead/new_player, bm_update_lobby_html))
		refreshed++
	return refreshed

/datum/controller/subsystem/title_bm/proc/_parse_lobby_html(full_html)
	var/head_end = findtext(full_html, "</head>")
	var/search_from = head_end ? head_end : 1
	var/body_pos = findtext(full_html, "<body", search_from)
	if(body_pos)
		var/tag_end = findtext(full_html, ">", body_pos)
		return tag_end ? copytext(full_html, 1, tag_end + 1) : full_html
	return full_html

/datum/controller/subsystem/title_bm/Initialize()
	if(fexists(BM_LOBBY_HTML_FILE))
		lobby_html = _parse_lobby_html(file2text(BM_LOBBY_HTML_FILE))
	else
		lobby_html = ""
		log_game("[name]: файл лобби [BM_LOBBY_HTML_FILE] не найден — используется запасная преамбула из кода.")

	_load_title_images()

	var/loading_size = fexists(loading_image) ? length(file(loading_image)) : 0
	if(loading_size > BM_LOBBY_IMAGE_MAX_BYTES)
		log_world("## MEMORY: загрузочный фон [loading_image] весит [round(loading_size / (1024 * 1024), 0.1)] МБ и отключён (потолок [round(BM_LOBBY_IMAGE_MAX_BYTES / (1024 * 1024), 0.1)] МБ) - он уходит каждому входящему по игровому соединению")
		loading_image = null
	else if(loading_size)
		loading_image = fcopy_rsc(loading_image)
		if(loading_image in nsfw_images)
			loading_image = null
	else
		log_game("[name]: Файл загрузочного GIF '[loading_image]' не найден. Фон лобби будет пустым до подбора картинки.")
		loading_image = null
	current_image = loading_image || BM_LOBBY_DEFAULT_IMAGE

	RegisterSignal(SSticker, COMSIG_TICKER_ENTER_PREGAME, PROC_REF(_on_enter_pregame))
	RegisterSignal(SSticker, COMSIG_TICKER_ENTER_SETTING_UP, PROC_REF(_on_enter_setting_up))

	_build_static_html()

	return ..()

/datum/controller/subsystem/title_bm/fire(resumed)
	if(!SSticker || SSticker.current_state < GAME_STATE_PREGAME || !length(GLOB.new_player_list))
		return
	if(is_lobby_overloaded())
		return
	var/old_sfw_image = current_sfw_image
	var/old_nsfw_image = current_nsfw_image
	_rotate_current_images()
	if(current_sfw_image == old_sfw_image && current_nsfw_image == old_nsfw_image)
		return
	var/list/push_players = list()
	for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
		if(!player.bm_can_receive_lobby_updates())
			continue
		// Админское медиа остаётся на экране; игроки с отключённым медиа видят ротацию.
		var/show_nsfw = player.client.prefs?.bm_lobby_show_nsfw || FALSE
		var/show_admin_bg = !player.client.prefs || player.client.prefs.bm_lobby_show_admin_bg
		if(show_admin_bg && (current_video_payload || current_image))
			continue
		if(player.bm_lobby_image)
			player.bm_lobby_image = get_next_image_for_player(show_nsfw, player.bm_lobby_image)
		push_players += player
	_queue_lobby_bg_pushes(push_players)

/datum/controller/subsystem/title_bm/proc/_queue_lobby_bg_pushes(list/players, fast = FALSE)
	if(!LAZYLEN(players) || !islist(lobby_bg_queue))
		return
	for(var/mob/dead/new_player/player as anything in players)
		queue_lobby_bg_refresh(player, fast)

/datum/controller/subsystem/title_bm/proc/_prune_lobby_queues()
	if(islist(lobby_show_queue))
		for(var/i = length(lobby_show_queue), i >= 1, i--)
			var/mob/dead/new_player/player = lobby_show_queue[i]
			if(QDELETED(player) || !player.client || player.client.mob != player || player.spawning || player.new_character)
				lobby_show_queue.Cut(i, i + 1)
	if(islist(lobby_bg_queue))
		for(var/i = length(lobby_bg_queue), i >= 1, i--)
			var/mob/dead/new_player/player = lobby_bg_queue[i]
			if(QDELETED(player) || !player.client || player.client.mob != player)
				lobby_bg_queue.Cut(i, i + 1)
	if(islist(lobby_bg_fast_queue))
		for(var/i = length(lobby_bg_fast_queue), i >= 1, i--)
			var/mob/dead/new_player/player = lobby_bg_fast_queue[i]
			if(QDELETED(player) || !player.client || player.client.mob != player)
				lobby_bg_fast_queue.Cut(i, i + 1)
	if(islist(lobby_music_queue))
		for(var/i = length(lobby_music_queue), i >= 1, i--)
			var/client/C = lobby_music_queue[i]
			if(QDELETED(C) || !C.mob || !istype(C.mob, /mob/dead/new_player))
				lobby_music_queue.Cut(i, i + 1)

/datum/controller/subsystem/title_bm/proc/_process_lobby_bg_queue()
	lobby_bg_queue_timer = null
	if(QDELETED(src))
		return
	_prune_lobby_queues()
	if(is_lobby_overloaded())
		_schedule_lobby_work()
		return
	var/did_work = FALSE
	if(length(lobby_bg_fast_queue))
		var/fast_sent = 0
		while(length(lobby_bg_fast_queue) && fast_sent < BM_LOBBY_ADMIN_BG_QUEUE_BATCH)
			var/mob/dead/new_player/player = lobby_bg_fast_queue[1]
			lobby_bg_fast_queue.Cut(1, 2)
			fast_sent++
			if(QDELETED(player) || !player.bm_can_receive_lobby_updates())
				continue
			player.bm_push_background()
			did_work = TRUE
	if(!did_work)
		while(length(lobby_show_queue))
			var/mob/dead/new_player/player = lobby_show_queue[1]
			lobby_show_queue.Cut(1, 2)
			if(QDELETED(player) || !player.client || player.client.mob != player)
				continue
			player.bm_show_lobby()
			did_work = TRUE
			break
	if(!did_work)
		while(length(lobby_bg_queue))
			var/mob/dead/new_player/player = lobby_bg_queue[1]
			lobby_bg_queue.Cut(1, 2)
			if(QDELETED(player) || !player.bm_can_receive_lobby_updates())
				continue
			player.bm_push_background()
			did_work = TRUE
			break
	if(!did_work)
		while(length(lobby_music_queue))
			var/client/C = lobby_music_queue[1]
			lobby_music_queue.Cut(1, 2)
			if(QDELETED(C) || !C.mob)
				continue
			var/mob/dead/new_player/player = C.mob
			if(!istype(player) || !player.bm_is_lobby_viewer())
				continue
			C.bm_push_lobby_music()
			did_work = TRUE
			break
	if(lobby_notice_pending)
		lobby_notice_pending = FALSE
		_broadcast_current_notice()
	if(lobby_counts_pending)
		lobby_counts_pending = FALSE
		update_player_counts_all()
	if(lobby_html_reload_pending)
		lobby_html_reload_pending = FALSE
		reload_lobby_html()
	if(_has_pending_lobby_work())
		_schedule_lobby_work()

/datum/controller/subsystem/title_bm/Destroy()
	UnregisterSignal(SSticker, list(COMSIG_TICKER_ENTER_PREGAME, COMSIG_TICKER_ENTER_SETTING_UP))
	if(lobby_bg_queue_timer)
		deltimer(lobby_bg_queue_timer)
		lobby_bg_queue_timer = null
	if(player_counts_timer)
		deltimer(player_counts_timer)
		player_counts_timer = null
	sfw_images = null
	nsfw_images = null
	image_cache_names = null
	lobby_bg_queue = null
	lobby_bg_fast_queue = null
	lobby_show_queue = null
	lobby_music_queue = null
	lobby_notice_pending = FALSE
	lobby_counts_pending = FALSE
	lobby_html_reload_pending = FALSE
	current_sfw_image = null
	current_nsfw_image = null
	cached_static_html = ""
	cached_js_url = ""
	cached_notice_js = ""
	cached_notice_escaped = ""
	return ..();

/datum/controller/subsystem/title_bm/Recover()
	current_image         = SStitle_bm.current_image
	loading_image         = SStitle_bm.loading_image
	current_notice        = SStitle_bm.current_notice
	if(fexists(BM_LOBBY_HTML_FILE))
		lobby_html = _parse_lobby_html(file2text(BM_LOBBY_HTML_FILE))
	else
		lobby_html = SStitle_bm.lobby_html
	cached_static_html      = SStitle_bm.cached_static_html
	cached_js_url           = SStitle_bm.cached_js_url
	cached_notice_js        = SStitle_bm.cached_notice_js
	title_music_meta_loaded = FALSE
	_load_title_images()
	// Если закреплённый NSFW-файл исчез, он больше не опознаётся по новому списку.
	if((current_image in SStitle_bm.nsfw_images) && !(current_image in nsfw_images))
		current_image = null
	_rotate_current_images()

/datum/controller/subsystem/title_bm/proc/_build_static_html()
	var/list/parts = list()
	parts += {"<div id=\"bm-overlay\"></div>"}
	parts += {"<div id=\"bm-toasts\"></div>"}
	parts += {"<div id=\"bm-toggle-btn\" onclick=\"bmToggleSidebar()\" title=\"Свернуть/развернуть меню\">&#9654;</div>"}
	parts += {"<div id=\"bm-disclaimer-btn\" onclick=\"bmShowDisclaimer()\" title=\"Правила сервера\">&#9888;</div>"}
	cached_static_html = parts.Join("")

/datum/controller/subsystem/title_bm/proc/_load_images_from_dir(dir_path)
	var/list/images = list()
	if(!fexists(dir_path))
		return images
	var/list/files = flist(dir_path)
	if(!islist(files))
		return images
	for(var/filename in files)
		if(filename == "exclude" || filename == "blank.png")
			continue
		// Только файлы непосредственно в этом каталоге, без вложенных путей.
		if(findtext(filename, "/") || findtext(filename, "\\"))
			continue
		var/lower = lowertext(filename)
		var/len = length(lower)
		var/is_image = (copytext(lower, len - 3) == ".png") \
			|| (copytext(lower, len - 3) == ".jpg") \
			|| (copytext(lower, len - 3) == ".gif") \
			|| (copytext(lower, len - 3) == ".dmi") \
			|| (copytext(lower, len - 4) == ".jpeg")
		if(!is_image)
			continue
		var/full_path = "[dir_path][filename]"
		var/image_size = fexists(full_path) ? length(file(full_path)) : 0
		if(image_size > BM_LOBBY_IMAGE_MAX_BYTES)
			log_world("## MEMORY: картинка лобби [full_path] весит [round(image_size / (1024 * 1024), 0.1)] МБ и пропущена (потолок [round(BM_LOBBY_IMAGE_MAX_BYTES / (1024 * 1024), 0.1)] МБ: она уходит отдельной копией каждому клиенту)")
			continue
		var/image_resource = fcopy_rsc(full_path)
		if(!image_resource)
			log_game("[name]: не удалось загрузить картинку [full_path].")
			continue
		image_cache_names[image_resource] = copytext(rustg_hash_file(RUSTG_HASH_MD5, full_path), 1, 17)
		images |= image_resource
		log_game("[name]: загружена картинка из [dir_path]: [full_path].")
	return images

/datum/controller/subsystem/title_bm/proc/get_image_cache_filename(img_rsc)
	var/prefix = (img_rsc in nsfw_images) ? "bm_nsfw" : "bm_sfw"
	var/hash = image_cache_names[img_rsc]
	if(!hash)
		hash = md5("[img_rsc]")
	return "[prefix]_[hash].gif"

/datum/controller/subsystem/title_bm/proc/_load_title_images(sfw_dir = BM_LOBBY_IMAGES_SFW, nsfw_dir = BM_LOBBY_IMAGES_NSFW)
	// Собираем новые независимые списки: повторная загрузка не сохраняет старые файлы.
	image_cache_names = list()
	sfw_images = _load_images_from_dir(sfw_dir)
	nsfw_images = _load_images_from_dir(nsfw_dir)
	// При совпадении содержимого в обоих каталогах приоритет у NSFW.
	sfw_images -= nsfw_images
	current_sfw_image = null
	current_nsfw_image = null
	log_game("[name]: SFW-пул ([sfw_dir]): [length(sfw_images)]; NSFW-пул ([nsfw_dir]): [length(nsfw_images)].")

/// Ранний вход может прийти до Initialize(): loading_image ещё строка пути, а browse() ждёт ресурс.
/datum/controller/subsystem/title_bm/proc/get_loading_image_rsc()
	if(initialized)
		return loading_image
	var/path = loading_image
	if(!istext(path) || !fexists(path))
		return null
	var/image_size = length(file(path))
	if(image_size <= 0 || image_size > BM_LOBBY_IMAGE_MAX_BYTES)
		return null
	return fcopy_rsc(path)

/datum/controller/subsystem/title_bm/proc/get_title_music_metadata(music_path)
	if(!music_path)
		return null
	if(!title_music_meta_loaded)
		title_music_meta_loaded = TRUE
		if(fexists(BM_TITLE_MUSIC_METADATA))
			var/raw = file2text(BM_TITLE_MUSIC_METADATA)
			var/list/parsed = raw ? safe_json_decode(raw, null) : null
			var/list/tracks = islist(parsed) ? parsed["tracks"] : null
			if(islist(tracks))
				title_music_meta = tracks
			else
				log_game("[name]: не удалось разобрать [BM_TITLE_MUSIC_METADATA].")
	var/track_file = "[music_path]"
	var/last_slash = findlasttext(track_file, "/")
	if(last_slash)
		track_file = copytext(track_file, last_slash + 1)
	var/list/entry = title_music_meta[track_file]
	return islist(entry) ? entry : null

/datum/controller/subsystem/title_bm/proc/can_show_admin_image(show_nsfw)
	return current_image && (show_nsfw || !(current_image in nsfw_images))

/datum/controller/subsystem/title_bm/proc/get_image_for_player(show_nsfw = FALSE, show_admin_bg = TRUE, preferred_image)
	if(loading_image && current_image == loading_image)
		return loading_image
	if(preferred_image && (preferred_image == BM_LOBBY_DEFAULT_IMAGE || (preferred_image in sfw_images) || (show_nsfw && (preferred_image in nsfw_images))))
		return preferred_image
	if(show_admin_bg && can_show_admin_image(show_nsfw))
		return current_image
	if(show_nsfw && current_nsfw_image)
		return current_nsfw_image
	if(current_sfw_image)
		return current_sfw_image
	// fallback: если кеш ещё не заполнен — выбрать случайно
	var/list/pool = show_nsfw && LAZYLEN(nsfw_images) ? nsfw_images : sfw_images
	if(!LAZYLEN(pool))
		return BM_LOBBY_DEFAULT_IMAGE
	return pick(pool)

/datum/controller/subsystem/title_bm/proc/get_next_image_for_player(show_nsfw = FALSE, previous_image)
	var/list/pool = show_nsfw && LAZYLEN(nsfw_images) ? nsfw_images : sfw_images
	return _pick_next_image(pool, previous_image) || BM_LOBBY_DEFAULT_IMAGE

/datum/controller/subsystem/title_bm/proc/_rotate_current_images()
	current_sfw_image = _pick_next_image(sfw_images, current_sfw_image)
	current_nsfw_image = _pick_next_image(nsfw_images, current_nsfw_image) || current_sfw_image

/datum/controller/subsystem/title_bm/proc/_pick_next_image(list/images, previous_image)
	if(!LAZYLEN(images))
		return null
	if(length(images) == 1)
		return images[1]
	var/list/candidates = images - previous_image
	return length(candidates) ? pick(candidates) : images[1]

/datum/controller/subsystem/title_bm/proc/_clear_admin_media_on_clients()
	for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
		if(!player.bm_can_receive_lobby_updates())
			continue
		player.client << output("1", "bm_lobby_browser:bm_clear_admin_media")

/datum/controller/subsystem/title_bm/proc/set_video(payload)
	current_video_payload = payload
	current_image = null
	var/overloaded = is_lobby_overloaded()
	var/list/pending_players = list()
	for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
		if(!player.bm_is_lobby_viewer() || !player.bm_lobby_ready)
			continue
		if(player.client.prefs && !player.client.prefs.bm_lobby_show_admin_bg)
			continue
		if(overloaded)
			pending_players += player
		else
			player.client << output(payload, "bm_lobby_browser:bm_set_background")
	_queue_lobby_bg_pushes(pending_players, TRUE)

/datum/controller/subsystem/title_bm/proc/change_image(file_or_icon)
	var/had_video = !!current_video_payload
	current_video_payload = null
	if(file_or_icon)
		current_image = file_or_icon
	else
		current_image = null
	if(had_video)
		_clear_admin_media_on_clients()

	// Готовым — только меняем картинку через JS (без перезагрузки HTML → музыка не прерывается)
	// Не готовым — полный показ лобби с нуля
	var/list/push_players = list()
	for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
		if(!player.bm_is_lobby_viewer())
			continue
		if(player.bm_lobby_ready)
			push_players += player
		else
			INVOKE_ASYNC(player, TYPE_PROC_REF(/mob/dead/new_player, bm_show_lobby))
	_queue_lobby_bg_pushes(push_players, TRUE)

/datum/controller/subsystem/title_bm/proc/show_to_all()
	for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
		if(!player.bm_is_lobby_viewer())
			continue
		INVOKE_ASYNC(player, TYPE_PROC_REF(/mob/dead/new_player, bm_show_lobby))

/datum/controller/subsystem/title_bm/proc/set_notice(notice_text)
	current_notice = notice_text ? sanitize_text(notice_text) : null
	// Кешируем escaped-версию для подстановки в _bm_build_html новых игроков
	var/escaped = ""
	if(current_notice)
		escaped = replacetext(current_notice, "\\", "\\\\")
		escaped = replacetext(escaped, "'", "\\'")
		escaped = replacetext(escaped, "\n", "\\n")
		cached_notice_js = "bm_show_notice('[escaped]');"
	else
		cached_notice_js = ""
	cached_notice_escaped = escaped
	if(is_lobby_overloaded())
		lobby_notice_pending = !!current_notice
		_schedule_lobby_work()
		return
	_broadcast_current_notice()

/datum/controller/subsystem/title_bm/proc/update_character_name(mob/dead/new_player/user, name)
	if(!(istype(user) && user.bm_can_receive_lobby_updates()))
		return
	user.client << output(name, "bm_lobby_browser:bm_update_character")

/datum/controller/subsystem/title_bm/proc/_get_player_counts()
	var/ready = 0
	var/lobby = 0
	for(var/mob/dead/new_player/np as anything in GLOB.new_player_list)
		if(QDELETED(np) || !np.client || np.client.mob != np)
			continue
		lobby++
		if(np.ready)
			ready++
	return list(length(GLOB.clients), lobby, ready)

/// Вызывается при изменении ready-статуса игрока. Пересчитывает счётчик и рассылает payload.
/datum/controller/subsystem/title_bm/proc/on_player_ready_change(delta)
	update_player_counts_all()

/datum/controller/subsystem/title_bm/proc/_build_counts_payload()
	var/list/counts = _get_player_counts()
	var/timer_s = (SSticker?.timeLeft > 0) ? round(SSticker.timeLeft / 10) : -1
	var/is_pregame = (!SSticker || SSticker.current_state <= GAME_STATE_PREGAME) ? 1 : 0
	return "[counts[1]],[counts[2]],[counts[3]],[timer_s],[is_pregame]"

/datum/controller/subsystem/title_bm/proc/push_player_count_to(mob/dead/new_player/player)
	if(!(istype(player) && player.bm_is_lobby_viewer() && player.bm_lobby_ready))
		return
	if(is_lobby_overloaded())
		lobby_counts_pending = TRUE
		_schedule_lobby_work()
		return
	player.client << output(_build_counts_payload(), "bm_lobby_browser:bm_update_counts")

/datum/controller/subsystem/title_bm/proc/update_player_counts_all()
	if(player_counts_timer)
		return
	if(is_lobby_overloaded())
		lobby_counts_pending = TRUE
		_schedule_lobby_work()
		return
	player_counts_timer = addtimer(CALLBACK(src, PROC_REF(_flush_player_counts_update)), 0.5 SECONDS, TIMER_STOPPABLE|TIMER_UNIQUE|TIMER_OVERRIDE)

/datum/controller/subsystem/title_bm/proc/_flush_player_counts_update()
	player_counts_timer = null
	if(QDELETED(src))
		return
	if(is_lobby_overloaded())
		lobby_counts_pending = TRUE
		_schedule_lobby_work()
		return
	var/payload = _build_counts_payload()
	for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
		if(!player.bm_can_receive_lobby_updates())
			continue
		player.client << output(payload, "bm_lobby_browser:bm_update_counts")

/datum/controller/subsystem/title_bm/proc/_on_enter_pregame()
	SIGNAL_HANDLER
	_rotate_current_images()
	change_image(null)
	update_nextfire(TRUE)
	if(SSticker?.login_music)
		for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
			if(!player.bm_can_receive_lobby_updates() || player.bm_lobby_music_path)
				continue
			INVOKE_ASYNC(player.client, TYPE_PROC_REF(/client, bm_push_lobby_music))

/datum/controller/subsystem/title_bm/proc/_on_enter_setting_up()
	SIGNAL_HANDLER
	for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
		if(!player.bm_is_lobby_viewer())
			continue
		if(player.bm_lobby_ready)
			INVOKE_ASYNC(player, TYPE_PROC_REF(/mob/dead/new_player, bm_push_menu_update), TRUE)
		else
			INVOKE_ASYNC(player, TYPE_PROC_REF(/mob/dead/new_player, bm_update_lobby_html))
	INVOKE_ASYNC(src, PROC_REF(update_player_counts_all))
