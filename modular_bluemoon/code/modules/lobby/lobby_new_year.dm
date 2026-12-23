#define BM_NEW_YEAR_CONTENT "strings/new_year_2027.json"
#define BM_NEW_YEAR_PAGE 'modular_bluemoon/assets/html/bm_new_year.html'
#define BM_NEW_YEAR_TARGET 2027
#define BM_NEW_YEAR_TOP_JOBS 3

/datum/asset/simple/bm_new_year
	assets = list(
		"bm_new_year.js" = 'modular_bluemoon/assets/js/bm_new_year.js',
		"bm_new_year.css" = 'modular_bluemoon/assets/css/bm_new_year.css',
		"bm_new_year_tiny5.ttf" = 'interface/fonts/Tiny5-Regular.ttf',
	)

/datum/asset/simple/bm_new_year/register()
	// Браузер не читает состояния DMI: регистрируем точные кадры без изменения исходных файлов.
	assets["bm_ny_tree.png"] = icon('icons/obj/flora/pinetrees.dmi', "pine_c", SOUTH, 1)
	for(var/index in 1 to 5)
		assets["bm_ny_gift_[index].png"] = icon('icons/obj/storage.dmi', "giftdeliverypackage[index]", SOUTH, 1)
	var/icon/garland = icon('modular_citadel/code/modules/festive/festive_objects.dmi', "y_fairylights", SOUTH, 1)
	garland.Crop(1, 25, 32, 32)
	assets["bm_ny_garland.png"] = garland
	var/icon/ivy = icon('modular_citadel/code/modules/festive/festive_objects.dmi', "christmas_ivy_string", SOUTH, 1)
	ivy.Crop(1, 21, 32, 32)
	assets["bm_ny_ivy.png"] = ivy
	var/icon/holly = icon('modular_citadel/code/modules/festive/festive_objects.dmi', "holly", SOUTH, 1)
	holly.Crop(13, 7, 21, 15)
	assets["bm_ny_holly.png"] = holly
	var/icon/wreath = icon('modular_citadel/code/modules/festive/festive_objects.dmi', "christmas_reef", SOUTH, 1)
	wreath.Crop(12, 21, 22, 30)
	assets["bm_ny_wreath.png"] = wreath
	var/icon/stocking = icon('modular_citadel/code/modules/festive/festive_objects.dmi', "large_red_stocking", SOUTH, 1)
	stocking.Crop(10, 17, 20, 30)
	assets["bm_ny_stocking.png"] = stocking
	assets["bm_ny_toy.png"] = icon('icons/obj/plushes.dmi', "plushie_lizard", SOUTH, 1)
	var/icon/bulb = icon('icons/obj/lighting.dmi', "lbulb", SOUTH, 1)
	bulb.Crop(12, 9, 21, 23)
	assets["bm_ny_bulb.png"] = bulb
	var/icon/beam = icon('icons/effects/light_overlays/light_cone.dmi', "light", SOUTH, 1)
	beam.Crop(17, 1, 78, 59)
	assets["bm_ny_beam.png"] = beam
	var/icon/snow = icon('icons/effects/particles/generic.dmi', "cross", SOUTH, 1)
	snow.Crop(14, 14, 19, 19)
	assets["bm_ny_snow.png"] = snow
	return ..()

// timeofday сохраняет точность секунд и поддерживает текущую дату в time2text().
// Большие числа world.realtime здесь не складываем: DM теряет их точность.
/proc/bm_new_year_clock()
	return time2text(world.timeofday, "YYYY-MM-DDThh:mm:ss", MSK_UTC_OFFSET_HOURS)

/proc/bm_new_year_safe_json(list/data)
	return replacetext(json_encode(data), "<", "\\u003c")

/proc/bm_new_year_lobby_html(client/viewer)
	var/datum/asset/simple/bm_new_year/assets = get_asset_datum(/datum/asset/simple/bm_new_year)
	assets.send(viewer)
	var/list/urls = assets.get_url_mappings()
	var/list/data = list("enabled" = viewer.bm_new_year_vibe, "server_time" = bm_new_year_clock(), "sprites" = urls, "suspended" = !!viewer.bm_new_year_screen)
	var/static/lobby_styles = file2text('modular_bluemoon/assets/css/bm_new_year.css')
	return {"<style>[lobby_styles]</style>
<style>@font-face{font-family:BMNewYearPixel;src:url('[urls["bm_new_year_tiny5.ttf"]]') format('truetype');font-weight:400;font-display:swap;}</style>
<script type="application/json" id="bm-new-year-lobby-data">[bm_new_year_safe_json(data)]</script>
<div id="bm-ny-lobby"[viewer.bm_new_year_vibe ? "" : " class='bm-ny-disabled'"] aria-hidden="[viewer.bm_new_year_vibe ? "false" : "true"]">
<section class="bm-ny-clock-frame" aria-label="Отсчёт до Нового года по московскому времени" style="--ny-ivy:url('[urls["bm_ny_ivy.png"]]')">
<i class="bm-ny-frame-edge bm-ny-frame-top" aria-hidden="true"></i><i class="bm-ny-frame-edge bm-ny-frame-right" aria-hidden="true"></i><i class="bm-ny-frame-edge bm-ny-frame-bottom" aria-hidden="true"></i><i class="bm-ny-frame-edge bm-ny-frame-left" aria-hidden="true"></i>
<img class="bm-ny-frame-corner bm-ny-corner-0" src="[urls["bm_ny_holly.png"]]" alt=""><img class="bm-ny-frame-corner bm-ny-corner-1" src="[urls["bm_ny_holly.png"]]" alt=""><img class="bm-ny-frame-corner bm-ny-corner-2" src="[urls["bm_ny_holly.png"]]" alt=""><img class="bm-ny-frame-corner bm-ny-corner-3" src="[urls["bm_ny_holly.png"]]" alt="">
<img class="bm-ny-clock-crest" src="[urls["bm_ny_wreath.png"]]" alt="">
<div id="bm-ny-countdown-title">ОСТАЛОСЬ</div><div id="bm-ny-countdown" role="timer" aria-live="off">—</div><div id="bm-ny-countdown-unit">часов до Нового года · МСК</div>
</section></div>"}

/datum/controller/subsystem/title_bm
	var/new_year_timer
	var/new_year_armed = FALSE
	var/new_year_started = FALSE
	var/list/new_year_content
	var/new_year_round_count
	var/new_year_round_query_running = FALSE
	var/new_year_round_retry_at = 0

/datum/controller/subsystem/title_bm/proc/load_new_year_round_count()
	if(!isnull(new_year_round_count) || new_year_round_query_running || world.time < new_year_round_retry_at)
		return
	new_year_round_query_running = TRUE
	new_year_round_retry_at = world.time + 1 MINUTES
	if(!SSdbcore.Connect())
		new_year_round_query_running = FALSE
		return
	// Считаем реально запущенные смены: ID может содержать пропуски и не является счётчиком.
	var/datum/db_query/query = SSdbcore.NewQuery("SELECT COUNT(*) FROM [format_table_name("round")] WHERE start_datetime IS NOT NULL")
	var/count
	if(query.Execute(async = TRUE) && query.NextRow())
		count = text2num(query.item[1])
	qdel(query)
	if(QDELETED(src))
		return
	new_year_round_query_running = FALSE
	if(!isnum(count) || count < 0)
		return
	new_year_round_count = count
	for(var/client/viewer as anything in GLOB.clients)
		viewer.bm_new_year_screen?.push_round_count()

/proc/bm_new_year_minutes(value)
	var/minutes = isnum(value) ? value : text2num("[value]")
	return isnum(minutes) ? max(0, round(minutes)) : 0

/proc/bm_new_year_player_stats(client/viewer)
	var/list/records = viewer.prefs?.exp
	if(!CONFIG_GET(flag/use_exp_tracking) || !LAZYLEN(records))
		return list("available" = FALSE)
	var/living = bm_new_year_minutes(records[EXP_TYPE_LIVING])
	var/ghost = bm_new_year_minutes(records[EXP_TYPE_GHOST])
	var/list/top_jobs = list()
	// Только обычные должности, без антагонистических ролей и админского времени поверх игрового.
	for(var/job_title in SSjob.name_occupations)
		var/minutes = bm_new_year_minutes(records[job_title])
		if(!minutes)
			continue
		var/list/entry = list("title" = job_title, "minutes" = minutes)
		var/insert_at = length(top_jobs) + 1
		for(var/index in 1 to length(top_jobs))
			var/list/current = top_jobs[index]
			if(minutes > current["minutes"])
				insert_at = index
				break
		top_jobs.Insert(insert_at, list(entry))
		if(length(top_jobs) > BM_NEW_YEAR_TOP_JOBS)
			top_jobs.Cut(BM_NEW_YEAR_TOP_JOBS + 1)
	return list("available" = TRUE, "living_minutes" = living, "ghost_minutes" = ghost, "total_minutes" = living + ghost, "jobs" = top_jobs)

/datum/controller/subsystem/title_bm/proc/start_new_year_watch()
	if(new_year_timer)
		deltimer(new_year_timer)
		new_year_timer = null
	var/year = text2num(copytext(bm_new_year_clock(), 1, 5))
	// Перезапуск сервера после праздника не должен неожиданно перекрывать игру.
	if(!new_year_armed)
		new_year_armed = year == BM_NEW_YEAR_TARGET - 1
	check_new_year()

/datum/controller/subsystem/title_bm/proc/check_new_year()
	new_year_timer = null
	var/clock = bm_new_year_clock()
	var/year = text2num(copytext(clock, 1, 5))
	if(year == BM_NEW_YEAR_TARGET && new_year_armed && !new_year_started)
		new_year_started = TRUE
		new_year_armed = FALSE
		INVOKE_ASYNC(src, PROC_REF(broadcast_new_year))
	if(year >= BM_NEW_YEAR_TARGET)
		return
	new_year_armed = year == BM_NEW_YEAR_TARGET - 1
	// Проверяем переход в 2027 год по МСК для всех клиентов, независимо от настроек лобби.
	// Часы синхронизируются раз в минуту; посекундная проверка нужна лишь перед полуночью.
	for(var/mob/dead/new_player/player as anything in GLOB.new_player_list)
		if(player.bm_can_receive_lobby_updates())
			player.client << output(clock, "bm_lobby_browser:bm_sync_new_year_clock")
	var/near_midnight = new_year_armed && copytext(clock, 6, 17) == "12-31T23:59"
	var/seconds = text2num(copytext(clock, 18, 20))
	// Привязываемся к границе реальной секунды, а не ко времени предыдущего вызова.
	var/delay = (near_midnight ? 1 SECONDS : (60 - seconds) SECONDS) - (world.timeofday % (1 SECONDS))
	new_year_timer = addtimer(CALLBACK(src, PROC_REF(check_new_year)), delay, TIMER_STOPPABLE | TIMER_CLIENT_TIME)

/datum/controller/subsystem/title_bm/proc/broadcast_new_year()
	log_game("Новогодняя заставка: наступил 2027 год по московскому времени.")
	for(var/client/viewer as anything in GLOB.clients.Copy())
		if(!QDELETED(viewer))
			INVOKE_ASYNC(viewer, TYPE_PROC_REF(/client, bm_show_new_year), FALSE)
		CHECK_TICK

/datum/controller/subsystem/title_bm/proc/load_new_year_content()
	if(new_year_content)
		return new_year_content
	var/list/content = safe_json_decode(file2text(BM_NEW_YEAR_CONTENT), null)
	if(!islist(content) || !islist(content["intro"]) || length(content["intro"]) != 3 || !islist(content["greetings"]) || !islist(content["closing"]))
		stack_trace("Некорректный файл новогодних поздравлений: [BM_NEW_YEAR_CONTENT]")
		return null
	var/list/all_greetings = content["greetings"]
	all_greetings = all_greetings.Copy()
	if(islist(content["preview_greetings"]))
		all_greetings += content["preview_greetings"]
	for(var/list/greeting as anything in all_greetings)
		// Извлекаем спрайт предмета, питомца или объекта, не создавая их в игровом мире.
		var/atom/movable/speaker_type = text2path(greeting["item"])
		if(!ispath(speaker_type, /atom/movable) || !istext(greeting["admin"]) || !istext(greeting["text"]))
			stack_trace("Некорректный предмет или текст новогоднего поздравления в [BM_NEW_YEAR_CONTENT]")
			return null
		var/speaker_icon = initial(speaker_type.icon)
		var/speaker_state = initial(speaker_type.icon_state)
		if(!isnull(greeting["icon_state"]))
			if(!istext(greeting["icon_state"]))
				stack_trace("Некорректное состояние спрайта новогоднего поздравления в [BM_NEW_YEAR_CONTENT]")
				return null
			speaker_state = greeting["icon_state"]
		if(!speaker_icon || !(speaker_state in icon_states(speaker_icon)))
			stack_trace("Отсутствует спрайт новогоднего поздравления в [BM_NEW_YEAR_CONTENT]: [speaker_type], [speaker_state]")
			return null
		var/icon/item_icon = icon(speaker_icon, speaker_state, SOUTH, 1)
		greeting["image"] = "data:image/png;base64,[icon2base64(item_icon)]"
	new_year_content = content
	return new_year_content

/client
	var/datum/bm_new_year_screen/bm_new_year_screen

/client/proc/bm_show_new_year(preview = FALSE)
	if(!mob || QDELETED(src) || bm_new_year_screen)
		return
	if(preview && !check_rights_for(src, R_FUN))
		return
	if(!preview && !SStitle_bm?.new_year_started)
		return
	bm_new_year_screen = new(src)
	bm_new_year_screen.open(preview)

/client/verb/bm_close_new_year_screen()
	set name = "Закрыть новогоднюю заставку"
	set category = "OOC"
	set desc = "Вернуться в игру, даже если новогодняя заставка не загрузилась."
	QDEL_NULL(bm_new_year_screen)

/datum/bm_new_year_screen
	var/client/owner
	var/closing = FALSE
	var/list/window_state
	var/split_visible
	var/window_changed = FALSE
	var/page_ready = FALSE

/datum/bm_new_year_screen/New(client/viewer)
	owner = viewer
	RegisterSignal(owner, COMSIG_PARENT_QDELETING, PROC_REF(on_disconnect))
	return ..()

/datum/bm_new_year_screen/proc/open(preview)
	var/list/content = SStitle_bm?.load_new_year_content()
	if(!content)
		qdel(src)
		return
	// Примерочные тексты не попадают в настоящее поздравление и не меняют общий кэш.
	if(!preview)
		content = content.Copy()
		content -= "preview_greetings"
	var/datum/asset/simple/bm_new_year/assets = get_asset_datum(/datum/asset/simple/bm_new_year)
	assets.send(owner)
	if(QDELETED(src) || QDELETED(owner))
		return
	window_state = params2list(winget(owner, "mainwindow", "is-maximized;titlebar;can-resize;menu;size;pos"))
	if(QDELETED(src) || QDELETED(owner))
		return
	split_visible = winget(owner, "mainwindow.split", "is-visible")
	if(QDELETED(src) || QDELETED(owner))
		return
	if(!length(window_state) || !length(split_visible))
		to_chat(owner, span_warning("Не удалось сохранить параметры окна для новогодней заставки. Попробуйте открыть её ещё раз."))
		qdel(src)
		return
	if(preview && !check_rights_for(owner, R_FUN))
		qdel(src)
		return
	var/list/urls = assets.get_url_mappings()
	var/list/data = list("src" = REF(src), "preview" = preview, "content" = content, "sprites" = urls, "stats" = bm_new_year_player_stats(owner), "round_count" = SStitle_bm.new_year_round_count, "music_allowed" = !!(owner.prefs?.toggles & (isnewplayer(owner.mob) ? SOUND_LOBBY : SOUND_MIDI)))
	var/page = file2text(BM_NEW_YEAR_PAGE)
	page = replacetext(page, "__BM_CSS__", urls["bm_new_year.css"])
	page = replacetext(page, "__BM_JS__", urls["bm_new_year.js"])
	page = replacetext(page, "__BM_FONT__", urls["bm_new_year_tiny5.ttf"])
	page = replacetext(page, "__BM_DATA__", bm_new_year_safe_json(data))
	page = replacetext(page, "__BM_CLOSE__", "?src=[REF(src)];close=1")
	// Повторяем штатный способ полноэкранного режима, не меняя prefs.fullscreen.
	if(isnewplayer(owner.mob))
		owner << output("1", "bm_lobby_browser:bm_suspend_new_year_music")
	window_changed = TRUE
	winset(owner, "mainwindow", "is-maximized=false;can-resize=false;titlebar=false;menu=\"\"")
	winset(owner, "mainwindow", "is-maximized=true")
	winset(owner, "mainwindow.split", "is-visible=false")
	owner << browse(page, "window=bm_new_year_browser")
	winset(owner, "bm_new_year_browser", "is-disabled=false;is-visible=true;focus=true")

/datum/bm_new_year_screen/Topic(href, list/href_list)
	if(usr?.client != owner || QDELETED(owner) || closing)
		return
	if(href_list["ready"] && !page_ready)
		page_ready = TRUE
		INVOKE_ASYNC(SStitle_bm, TYPE_PROC_REF(/datum/controller/subsystem/title_bm, load_new_year_round_count))
		INVOKE_ASYNC(src, PROC_REF(load_player_stats))
		push_round_count()
	if(href_list["close"])
		closing = TRUE
		qdel(src)

/datum/bm_new_year_screen/proc/load_player_stats()
	if(!owner || QDELETED(src))
		return
	if(!LAZYLEN(owner.prefs?.exp))
		owner.set_exp_from_db()
	if(QDELETED(src) || QDELETED(owner))
		return
	// Личные данные отправляются только клиенту-владельцу этой заставки.
	owner << output(url_encode(json_encode(bm_new_year_player_stats(owner))), "bm_new_year_browser:bm_set_new_year_stats")

/datum/bm_new_year_screen/proc/push_round_count()
	if(!page_ready || QDELETED(owner) || QDELETED(src))
		return
	owner << output(isnull(SStitle_bm.new_year_round_count) ? "" : "[SStitle_bm.new_year_round_count]", "bm_new_year_browser:bm_set_new_year_rounds")

/datum/bm_new_year_screen/proc/on_disconnect()
	SIGNAL_HANDLER
	owner.bm_new_year_screen = null
	owner = null
	qdel(src)

/datum/bm_new_year_screen/Destroy()
	if(owner)
		UnregisterSignal(owner, COMSIG_PARENT_QDELETING)
		owner.bm_new_year_screen = null
		winset(owner, "bm_new_year_browser", "is-visible=false;is-disabled=true")
		owner << browse(null, "window=bm_new_year_browser")
		if(window_changed)
			winset(owner, "mainwindow", "is-maximized=false")
			var/was_maximized = window_state["is-maximized"]
			window_state -= "is-maximized"
			winset(owner, "mainwindow", list2params(window_state))
			winset(owner, "mainwindow", "is-maximized=[was_maximized]")
			winset(owner, "mainwindow.split", "is-visible=[split_visible]")
			owner.queue_fit_viewport()
		if(isnewplayer(owner.mob))
			owner << output("0", "bm_lobby_browser:bm_suspend_new_year_music")
		else
			winset(owner, "map", "focus=true")
	owner = null
	window_state = null
	return ..()

#undef BM_NEW_YEAR_CONTENT
#undef BM_NEW_YEAR_PAGE
#undef BM_NEW_YEAR_TARGET
#undef BM_NEW_YEAR_TOP_JOBS
