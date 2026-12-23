/client
	/// rsc фона лобби, уже уехавший ЭТОМУ подключению, и имя файла, под которым он лежит
	/// в кэше скина. Фон - это 1.2-2.6 МБ отдельной копией на клиента, а bm_show_lobby()
	/// зовётся не только на входе: его дёргают ротация фона для незагрузившихся игроков,
	/// админские верхи и show_to_all() на смену уведомления. Одна и та же картинка уезжала
	/// заново на каждый такой вызов. Отслеживаем на клиенте, а не на мобе: кэш скина живёт
	/// ровно столько же, сколько подключение, и на реконнекте честно начинается с нуля.
	var/bm_lobby_bg_rsc
	var/bm_lobby_bg_file
	var/list/bm_lobby_sent_bg = list()
	var/bm_lobby_music_sent_rsc
	var/bm_lobby_music_cover_rsc
	var/bm_lobby_music_cover_file
	var/bm_lobby_music_cover_seq = 0
	var/bm_new_year_vibe = TRUE

/mob/dead/new_player
	var/bm_lobby_ready = FALSE
	var/bm_lobby_visible = FALSE
	var/bm_bg_slot = 0
	var/bm_assets_sent = FALSE  // asset cache уже отправлен этому клиенту
	COOLDOWN_DECLARE(bm_ready_cd)
	var/bm_lobby_music_path = ""
	var/bm_lobby_music_rsc
	var/bm_lobby_music_rsc_path = ""
	var/bm_lobby_track_name = ""
	/// Личный слайд: не меняет фон остальных игроков и имеет приоритет над админским медиа.
	var/bm_lobby_image
	COOLDOWN_DECLARE(bm_slide_cd)

/mob/dead/new_player/proc/bm_is_lobby_viewer()
	return !QDELETED(src) && client && client.mob == src && bm_lobby_visible && !spawning && !new_character

/mob/dead/new_player/proc/bm_can_receive_lobby_updates()
	return bm_is_lobby_viewer() && bm_lobby_ready && !SStitle_bm?.is_lobby_overloaded()

/mob/dead/new_player/Login()
	. = ..()
	bm_show_lobby()
	SStitle_bm?.update_player_counts_all()

/mob/dead/new_player/Destroy()
	// Must run BEFORE parent Destroy: we override base new_player/Destroy, so we must remove ourselves.
	// on_player_ready_change must run before ..() - otherwise we invoke SStitle_bm during/after
	// destruction when we're invalid, causing "illegal operation" crash in GC (REF/Queue chain).
	GLOB.new_player_list -= src
	GLOB.player_list -= src
	var/was_ready = ready
	if(was_ready && SStitle_bm)
		SStitle_bm.on_player_ready_change(-1)
	else
		SStitle_bm?.update_player_counts_all()
	return ..()

/mob/dead/new_player/proc/bm_show_lobby()
	if(!client || client.mob != src)
		return
	if(spawning || new_character)
		bm_lobby_visible = FALSE
		return
	if(SStitle_bm?.is_lobby_overloaded())
		SStitle_bm.queue_lobby_show(src)
		return

	winset(client, null, "map.is-visible=false;status_bar.is-visible=false;bm_lobby_browser.is-disabled=false;bm_lobby_browser.is-visible=false")
	// asset cache: отправляем только один раз за сессию клиента
	if(!bm_assets_sent)
		bm_assets_sent = TRUE
		var/datum/asset/simple/bm_lobby/lobby_asset = get_asset_datum(/datum/asset/simple/bm_lobby)
		lobby_asset.send(src)

	if(!SSticker || SSticker.current_state <= GAME_STATE_STARTUP)
		var/loading_rsc = SStitle_bm?.get_loading_image_rsc()
		if(loading_rsc)
			_bm_send_background(loading_rsc, "bm_stub_bg.gif")
		src << browse(_bm_build_loading_stub(loading_rsc), "window=bm_lobby_browser")
		winset(client, "bm_lobby_browser", "is-visible=true")
		bm_lobby_visible = TRUE
		return

	bm_update_lobby_html()
	winset(client, "bm_lobby_browser", "is-visible=true")
	bm_lobby_visible = TRUE

/mob/dead/new_player/proc/bm_update_lobby_html()
	if(!client || client.mob != src)
		return
	if(SStitle_bm?.is_lobby_overloaded())
		SStitle_bm.queue_lobby_show(src)
		return
	bm_lobby_ready = FALSE
	src << browse(_bm_build_html(_bm_prepare_background()), "window=bm_lobby_browser")

/mob/dead/new_player/proc/bm_push_menu_update(ingame = FALSE)
	if(!client || !bm_can_receive_lobby_updates())
		return
	client << output("[ingame ? 1 : 0]", "bm_lobby_browser:bm_rebuild_menu")

/// Возвращает текущий rsc фона для этого игрока. Вызывается только после STARTUP (SStitle_bm гарантированно initialized).
/mob/dead/new_player/proc/_bm_get_current_image()
	var/show_nsfw = client?.prefs?.bm_lobby_show_nsfw || FALSE
	var/show_admin_bg = !client?.prefs || client.prefs.bm_lobby_show_admin_bg
	return SStitle_bm?.get_image_for_player(show_nsfw, show_admin_bg, bm_lobby_image)

/mob/dead/new_player/proc/bm_hide_lobby()
	if(!client)
		return
	bm_lobby_visible = FALSE
	bm_lobby_ready = FALSE
	winset(client, null, "bm_lobby_browser.is-disabled=true;bm_lobby_browser.is-visible=false;map.is-visible=true;status_bar.is-visible=true")
	client << browse(null, "window=bm_lobby_browser")

/**
 * Отправляет фон лобби в кэш скина под заданным именем - но только если этот же rsc
 * ещё не уехал туда под этим же именем.
 *
 * Возвращает имя файла, на которое можно нацеливать браузер. Сравнение идёт по самому
 * ресурсу: get_image_for_player() отдаёт результат fcopy_rsc(), то есть стабильную
 * ссылку, у одинаковой картинки одинаковую.
 */
/mob/dead/new_player/proc/_bm_send_background(img_rsc, filename)
	if(!client || !img_rsc)
		return filename
	if(SStitle_bm?.is_lobby_overloaded())
		if(bm_is_lobby_viewer() && bm_lobby_ready)
			SStitle_bm.queue_lobby_bg_refresh(src)
		return filename
	if(client.bm_lobby_sent_bg[img_rsc] != filename)
		src << browse(img_rsc, "file=[filename];display=0")
		client.bm_lobby_sent_bg[img_rsc] = filename
	client.bm_lobby_bg_rsc = img_rsc
	client.bm_lobby_bg_file = filename
	return filename

/// И при сборке HTML, и при смене слайда выбираем фон с настройками игрока.
/mob/dead/new_player/proc/_bm_prepare_background()
	var/img_to_send = _bm_get_current_image()
	if(!img_to_send)
		return
	var/filename = SStitle_bm?.get_image_cache_filename(img_to_send) || "bm_lobby_bg.gif"
	if(client.bm_lobby_bg_rsc == img_to_send && client.bm_lobby_bg_file == filename)
		return filename
	return _bm_send_background(img_to_send, filename)

/mob/dead/new_player/proc/bm_push_background(skip_video = FALSE)
	if(!bm_can_receive_lobby_updates())
		if(bm_is_lobby_viewer() && bm_lobby_ready && SStitle_bm?.is_lobby_overloaded())
			SStitle_bm.queue_lobby_bg_refresh(src)
		return
	var/show_admin_bg = !client.prefs || client.prefs.bm_lobby_show_admin_bg
	if(!skip_video && !bm_lobby_image && SStitle_bm?.current_video_payload && show_admin_bg)
		client << output(SStitle_bm.current_video_payload, "bm_lobby_browser:bm_set_background")
		return
	var/filename = _bm_prepare_background()
	if(filename)
		client << output(filename, "bm_lobby_browser:bm_set_background")

/mob/dead/new_player/proc/_bm_build_loading_stub(loading_rsc)
	// Фон — bm_stub_bg.gif, отправленный через browse() до этого вызова.
	// Прогресс-бар в том же стиле, но с процентностью (width 0%→100% + цифра справа)
	var/pct = Master?.loading_progress || 0
	return {"<!DOCTYPE html><html><head><meta charset='UTF-8'>
<style>
*{box-sizing:border-box;margin:0;padding:0;}
body,html{width:100%;height:100%;overflow:hidden;background:#000;font-family:'Courier New',monospace;color:#4af;}
.bg{position:fixed;top:0;left:0;width:100%;height:100%;object-fit:cover;z-index:0;}
.overlay{position:fixed;top:0;left:0;width:100%;height:100%;background:rgba(0,0,10,0.25);z-index:1;}
.wrap{position:fixed;top:0;left:0;width:100%;height:100%;z-index:2;display:flex;flex-direction:column;align-items:center;}
.top{flex:1;display:flex;flex-direction:column;align-items:center;justify-content:center;padding-bottom:6vmin;}
.title{font-size:clamp(18px,4.5vmin,42px);letter-spacing:6px;text-shadow:0 0 18px rgba(80,180,255,0.9);margin-bottom:1.2vmin;}
.sub{font-size:clamp(9px,1.6vmin,15px);letter-spacing:3px;color:rgba(80,140,220,0.7);}
.bottom{width:100%;padding:0 8vmin 4vmin;}
.bar-label{font-size:clamp(8px,1.2vmin,12px);letter-spacing:2px;color:rgba(80,140,220,0.55);margin-bottom:1.2vmin;display:flex;justify-content:space-between;align-items:center;}
.bar-label-left{flex:1;}
.bar-pct{min-width:36px;text-align:right;color:#4af;font-weight:700;text-shadow:0 0 6px rgba(80,180,255,0.6);}
.bar-track{width:100%;height:4px;background:rgba(40,100,255,0.12);border-radius:2px;overflow:hidden;box-shadow:0 0 6px rgba(40,100,255,0.15);}
.bar-fill{height:100%;width:[pct]%;position:relative;background:linear-gradient(90deg,#3777ff 0%,#4af 55%,#adf 100%);overflow:hidden;transition:width 0.35s ease;box-shadow:0 0 8px rgba(80,180,255,0.5);}
.bar-fill::before{content:'';position:absolute;top:0;bottom:0;width:40%;left:0;background:linear-gradient(90deg,transparent,rgba(255,255,255,0.55),transparent);animation:bm-ray 1.6s ease-in-out infinite;}
.bar-fill::after{content:'';position:absolute;top:0;bottom:0;width:20%;left:0;background:linear-gradient(90deg,transparent,rgba(255,255,255,0.35),transparent);animation:bm-ray 1.6s ease-in-out 0.5s infinite;}
@keyframes bm-ray{from{transform:translateX(-100%)}to{transform:translateX(350%)}}
</style></head>
<body>
[loading_rsc ? "<img class='bg' src='bm_stub_bg.gif' alt=''>" : ""]
<div class='overlay'></div>
<div class='wrap'>
  <div class='top'>
    <div class='title'>BLUEMOON STATION</div>
    <div class='sub'>SPACE STATION 13</div>
  </div>
  <div class='bottom'>
    <div class='bar-label'><span class='bar-label-left'>LOADING<span id='d'></span></span><span class='bar-pct' id='pct'>[pct]%</span></div>
    <div class='bar-track'><div class='bar-fill' id='bar'></div></div>
  </div>
</div>
<script>
var _i=0;setInterval(function(){var e=document.getElementById('d');if(e){var s=_i%4;e.textContent=s===1?' .':s===2?' ..':s===3?' ...':'';_i++;}},400);
function bm_set_loading_progress(p){p=Math.max(0,Math.min(100,parseInt(p)||0));var b=document.getElementById('bar');var t=document.getElementById('pct');if(b) b.style.width=p+'%';if(t) t.textContent=p+'%';}
</script>
</body></html>"}

/mob/dead/new_player/proc/_bm_build_html(background_file)
	var/R = REF(src)
	var/list/parts = list()
	var/show_nsfw = client?.prefs?.bm_lobby_show_nsfw || FALSE

	parts += SStitle_bm?.lobby_html || BM_DEFAULT_LOBBY_HTML_PREAMBLE
	parts += bm_new_year_lobby_html(client)

	parts += {"<img id="bm-bg" class="bg" src="[background_file]" alt="">"}
	// статические части (overlay, toasts, toggle-btn) из кеша подсистемы
	if(SStitle_bm?.cached_static_html != "")
		parts += SStitle_bm.cached_static_html
	else
		parts += {"<div id=\"bm-overlay\"></div>"}
		parts += {"<div id=\"bm-toasts\"></div>"}
		parts += {"<div id=\"bm-toggle-btn\" onclick=\"bmToggleSidebar()\" title=\"Свернуть/развернуть меню\">&#9664;</div>"}

	// динамическая часть
	parts += {"<div id=\"bm-sidebar\">"}
	parts += {"<div id=\"bm-logo\">
  <div class=\"bm-title-text\">BLUEMOON<br>STATION</div>
  <div class=\"bm-subtitle-text\">SPACE STATION 13</div>
  <button id=\"bm-settings-btn\" onclick=\"bmToggleSettings()\">&#9881; НАСТРОЙКИ</button>
  <div id=\"bm-settings-panel\">
    <div class=\"bm-settings-title\">НАСТРОЙКИ ЛОББИ</div>
    <a class="bm-settings-row" href='?src=[R];bm_lobby_action=toggle_nsfw' style="cursor:pointer">
      <span class="bm-s-label">СКРЫТЬ NSFW</span>
      <span class="bm-s-value" id="bm-s-nsfw">[show_nsfw ? "☐" : "☑"]</span>
    </a>
    <a class="bm-settings-row" href='?src=[R];bm_lobby_action=toggle_admin_bg' style="cursor:pointer">
      <span class="bm-s-label">МЕДИА ОТ АДМИНОВ</span>
      <span class="bm-s-value" id="bm-s-adminbg">ВКЛ</span>
    </a>
    <a class="bm-settings-row" href='?src=[R];bm_lobby_action=next_slide' title="Сменить фон только у себя">
      <span class="bm-s-label">СЛАЙД</span>
      <span class="bm-s-value">&#9654;</span>
    </a>
  </div>
  <div id=\"bm-player-count\">&#183; &#183; &#183;</div>
</div>"}
	parts += {"<div id=\"bm-menu\">"}
	parts += _bm_build_menu()
	parts += "</div>"

	var/char_name = html_encode(uppertext(client?.prefs?.real_name || ""))
	parts += {"<div id=\"bm-footer\">
  <div id=\"bm-char-name\">[char_name ? char_name : "\u2014 \u2014 \u2014"]</div>
  <div id=\"bm-count-row\">
    <span class=\"bm-count-lbl\">В ЛОББИ&nbsp;<span class=\"bm-count-val\" id=\"bm-count-online\">&#8212;</span></span>
    <span id=\"bm-count-ready-wrap\" class=\"bm-count-lbl\">ГОТОВЫ&nbsp;<span class=\"bm-count-val\" id=\"bm-count-ready\">&#8212;</span></span>
  </div>
</div>"}
	parts += {"<div id=\"bm-countdown-row\" style=\"display:none\">
  <span class=\"bm-countdown-label\">ДО СТАРТА</span>&nbsp;<span id=\"bm-countdown-val\">—</span>
</div>"}
	parts += {"<div id=\"bm-audio-bar\">
  <div id=\"bm-audio-player\">
  <div id=\"bm-album-stage\">
  <div id=\"bm-vinyl\" onclick=\"bmAudioPlay()\" title=\"Нажмите на обложку или пластинку, чтобы поставить паузу\">
  <div id=\"bm-vinyl-disc\"></div>
  </div>
  <div id=\"bm-album-sleeve\" onclick=\"bmAudioPlay()\" title=\"Нажмите на обложку или пластинку, чтобы поставить паузу\">
  <img id=\"bm-album-cover\" alt=\"\">
  <div id=\"bm-album-placeholder\">&#9835;</div>
  </div>
  </div>
  <div id=\"bm-audio-info\">
  <div id=\"bm-audio-track\">нет трека</div>
  <div id=\"bm-audio-artist\"></div>
  <div id=\"bm-audio-controls\">
  <button class=\"bm-audio-btn\" id=\"bm-btn-mute\" onclick=\"bmAudioMute()\">&#128264;</button>
  <input type=\"range\" id=\"bm-audio-vol\" min=\"0\" max=\"100\" value=\"35\" oninput=\"bmAudioVolume(this.value)\" onchange=\"bmAudioVolume(this.value)\" title=\"Громкость\">
  </div>
  </div>
  </div>
  <div id=\"bm-video-row\" style=\"display:none\">
    <button class=\"bm-audio-btn\" id=\"bm-btn-video-mute\" onclick=\"bmVideoMute()\">&#128263;</button>
    <div id=\"bm-video-label\">ВИДЕО</div>
    <input type=\"range\" id=\"bm-video-vol\" min=\"0\" max=\"100\" value=\"0\" oninput=\"bmVideoVolume(this.value)\" onchange=\"bmVideoVolume(this.value)\" title=\"Громкость видео\">
  </div>
</div>
<audio id=\"bm-audio\" loop></audio></div>"}

	var/show_admin_bg = !client?.prefs || client.prefs.bm_lobby_show_admin_bg
	var/notice_js = SStitle_bm?.cached_notice_js || ""
	var/admin_js = "bm_set_admin([check_rights_for(client, R_SERVER) ? 1 : 0]);"
	var/registered_js = "bm_set_registered([(!is_guest_key(src.key) && client?.prefs) ? 1 : 0]);"
	var/antag_js = "_bm_antag_state=[!(client?.prefs?.toggles & NO_ANTAG) ? 1 : 0];"

	var/js_url = SStitle_bm?.cached_js_url
	if(!js_url)
		var/datum/asset/simple/bm_lobby/lobby_asset = get_asset_datum(/datum/asset/simple/bm_lobby)
		js_url = lobby_asset.get_url_mappings()["bm_lobby.js"]
		if(SStitle_bm)
			SStitle_bm.cached_js_url = js_url // кешируем, чтобы не пересчитывать каждый раз
	// async — не блокирует парсинг HTML; page_ready отправляется только после загрузки скрипта
	// при кеш-хите (typeof bm_set_admin==='function') init срабатывает сразу синхронно
	parts += {"<script src=\"[js_url]\" async id=\"bm-js\"></script>"}
	parts += {"<script>
(function(){
  var _src='[R]';
  function __bm_init(){
    window._BM_SRC=_src;
    bm_init_new_year_lobby();
    bm_update_admin_bg_indicator([show_admin_bg ? 1 : 0]);
    [admin_js]
    [registered_js]
    [antag_js]
    [notice_js]
    if(!window.__bm_page_ready_sent){window.__bm_page_ready_sent=true;location.href='?src='+_src+';bm_lobby_action=page_ready';}
  }
  if(typeof bm_set_admin==='function'){__bm_init();}
  else{document.getElementById('bm-js').addEventListener('load',__bm_init);}
})();
</script>"}

	parts += "</body></html>"
	return parts.Join("")

/mob/dead/new_player/proc/_bm_build_menu()
	var/list/parts = list()
	var/R = REF(src)

	// Не <= GAME_STATE_PREGAME: SETTING_UP лежит МЕЖДУ пригеймом и игрой, и на этой фазе
	// меню показывало "ВОЙТИ В ИГРУ", тогда как ядро вход ещё отбивало (IsRoundInProgress).
	if(!SSticker || SSticker.current_state < GAME_STATE_PLAYING)
		parts += {"<a id='bm-btn-ready' class='bm-btn' href='?src=[R];bm_lobby_action=toggle_ready'>"}
		parts += ready ? {"<span class='bm-checked'>☑</span> ГОТОВНОСТЬ"} : {"<span class='bm-unchecked'>☒</span> ГОТОВНОСТЬ"}
		parts += "</a>"
	else
		parts += {"<a class='bm-btn' href='?src=[R];bm_lobby_action=late_join'>ВОЙТИ В ИГРУ</a>"}
		parts += {"<a class='bm-btn' href='?src=[R];bm_lobby_action=view_manifest'>СПИСОК ЭКИПАЖА</a>"}
		parts += {"<a class='bm-btn' href='?src=[R];bm_lobby_action=character_directory'>БИБЛИОТЕКА ПЕРСОНАЖЕЙ</a>"}

	parts += {"<a class='bm-btn' href='?src=[R];bm_lobby_action=observe'>БЫТЬ НАБЛЮДАТЕЛЕМ</a>"}
	parts += {"<div class='bm-metashop-slot'>"}
	parts += {"<div class='bm-metashop-nullspace' aria-hidden='true'></div>"}
	var/metashop_rainbow = (BM_METASHOP_RAINBOW_P >= 100) ? TRUE : prob(BM_METASHOP_RAINBOW_P)
	var/metashop_ms = metashop_rainbow ? " bm-ms-rainbow" : ""
	parts += {"<a class='bm-btn bm-metashop[metashop_ms]' href='?src=[R];bm_lobby_action=metashop'>МАГАЗИН</a>"}
	parts += {"<div class='bm-metashop-nullspace' aria-hidden='true'></div>"}
	parts += {"</div>"}

	parts += "<div class='bm-divider'></div>"

	parts += {"<a class='bm-btn' href='?src=[R];bm_lobby_action=character_setup'>НАСТРОЙКА ПЕРСОНАЖА</a>"}
	parts += {"<a class='bm-btn' href='?src=[R];bm_lobby_action=game_options'>ПАРАМЕТРЫ ИГРЫ</a>"}
	parts += {"<a id='bm-btn-new-year' class='bm-btn' href='?src=[R];bm_lobby_action=toggle_new_year' role='switch' aria-checked='[client.bm_new_year_vibe ? "true" : "false"]'>[client.bm_new_year_vibe ? "☑" : "☒"] Новгодний Вайб</a>"}

	var/is_antag_opted = !(client?.prefs?.toggles & NO_ANTAG)
	parts += {"<a id='bm-btn-antag' class='bm-btn' href='?src=[R];bm_lobby_action=toggle_antag'>"}
	parts += is_antag_opted ? {"<span class='bm-checked'>☑</span> РОЛЬ АНТАГОНИСТА"} : {"<span class='bm-unchecked'>☒</span> РОЛЬ АНТАГОНИСТА"}
	parts += "</a>"

	if(!is_guest_key(src.key) && client?.prefs)
		parts += {"<a class='bm-btn' href='?src=[R];bm_lobby_action=changelog'>ПОСЛЕДНИЕ ОБНОВЛЕНИЯ</a>"}
		parts += {"<a class='bm-btn' href='?src=[R];bm_lobby_action=polls_menu'>ОПРОСЫ СЕРВЕРА</a>"}

	if((!SSticker || SSticker.current_state <= GAME_STATE_PREGAME) && check_rights_for(client, R_SERVER))
		parts += {"<div class='bm-start-game-wrap'><a class='bm-btn bm-btn-admin' href='?src=[R];bm_lobby_action=start_game'>&#9889; СТАРТ ИГРЫ</a></div>"}

	return parts.Join("")

// ===========================
// ОБРАБОТКА HREF-ЗАПРОСОВ
// ===========================

/mob/dead/new_player/Topic(href, href_list[])
	if(src != usr)
		return FALSE
	if(!client)
		return FALSE

	if(!href_list["bm_lobby_action"])
		return ..()

	// Собственные действия лобби перехватываются до ..(), а возрастной гейт живёт там -
	// без этого вызова всё меню (вход, наблюдение, магазин, готовность) обходило проверку.
	// Сейчас AGE_VERIFICATION в конфиге выключен, поэтому дыра латентная, но чинить её надо
	// здесь, а не когда её включат.
	if(!age_verify())
		return FALSE

	var/action = href_list["bm_lobby_action"]

	switch(action)
		if("toggle_new_year")
			client.bm_new_year_vibe = !client.bm_new_year_vibe
			client << output(client.bm_new_year_vibe, "bm_lobby_browser:bm_set_new_year_enabled")
			return

		if("show_disclaimer")
			client.show_disclaimer()
			return

		if("page_ready")
			if(client.mob != src)
				return
			bm_lobby_ready = TRUE
			client << output(client.bm_new_year_vibe, "bm_lobby_browser:bm_set_new_year_enabled")
			client << output(client.bm_new_year_screen ? "1" : "0", "bm_lobby_browser:bm_suspend_new_year_music")
			bm_push_background()
			SStitle_bm?.push_player_count_to(src)
			if(bm_lobby_music_path != "" || SSticker?.login_music)
				client.bm_push_lobby_music()
			return

		if("toggle_ready")
			_bm_play_click_sound()
			if(!COOLDOWN_FINISHED(src, bm_ready_cd))
				return FALSE
			COOLDOWN_START(src, bm_ready_cd, 0.6 SECONDS)
			if(!ready && !check_preferences())
				// check_preferences уже выставил ready = PLAYER_NOT_READY и ineligible_for_roles
				client << output("Выберите хотя бы одну профессию в настройках персонажа, иначе вы не сможете войти в раунд.", "bm_lobby_browser:bm_show_notice")
				client << output(FALSE, "bm_lobby_browser:bm_toggle_ready")
				return FALSE
			if(!ready && client.prefs && !(client.prefs.toggles & NO_ANTAG))
				if(tgui_alert(src, "У вас включена возможность стать антагонистом. Вы уверены, что не хотите выключить её?", "...Клянусь, что не сдам роль...", list("Я готов", "Прошу временно отключить")) == "Прошу временно отключить")
					if(QDELETED(src) || !client)
						return
					client.prefs.toggles ^= NO_ANTAG
					to_chat(src, "<span class='redtext'>На этот раунд, у вас отключена возможность стать антагонистом (её можно включить через кнопку роли антагониста).</span>")
					client << output(!(client.prefs.toggles & NO_ANTAG), "bm_lobby_browser:bm_toggle_antag")
			if(QDELETED(src) || !client)
				return
			ready = !ready
			if(ready == PLAYER_READY_TO_PLAY)
				ready_reward_pending = TRUE
			else
				ready_reward_pending = FALSE
			SStitle_bm?.on_player_ready_change(ready ? 1 : -1)
			client << output(ready, "bm_lobby_browser:bm_toggle_ready")
			return

		if("toggle_antag")
			_bm_play_click_sound()
			var/datum/preferences/prefs = client.prefs
			if(prefs)
				prefs.toggles ^= NO_ANTAG
				var/antag_on = !(prefs.toggles & NO_ANTAG)
				if(antag_on)
					prefs.toggles |= MIDROUND_ANTAG
				else
					prefs.toggles &= ~MIDROUND_ANTAG
				prefs.save_pref_var("toggles")
				client << output(antag_on, "bm_lobby_browser:bm_toggle_antag")
			return

		if("next_slide")
			if(!bm_lobby_ready || spawning || new_character || !SStitle_bm || !SSticker || SSticker.current_state <= GAME_STATE_STARTUP)
				return
			if(!COOLDOWN_FINISHED(src, bm_slide_cd))
				return
			COOLDOWN_START(src, bm_slide_cd, 2 SECONDS)
			bm_lobby_image = SStitle_bm.get_next_image_for_player(client.prefs?.bm_lobby_show_nsfw || FALSE, client.bm_lobby_bg_rsc)
			bm_push_background()
			return

		if("toggle_nsfw")
			if(client?.prefs)
				bm_lobby_image = null
				client.prefs.bm_lobby_show_nsfw = !client.prefs.bm_lobby_show_nsfw
				client.prefs.save_pref_var("bm_lobby_show_nsfw")
				client << output(client.prefs.bm_lobby_show_nsfw, "bm_lobby_browser:bm_update_nsfw_indicator")
				bm_push_background()
			return

		if("toggle_admin_bg")
			if(client?.prefs)
				bm_lobby_image = null
				client.prefs.bm_lobby_show_admin_bg = !client.prefs.bm_lobby_show_admin_bg
				client.prefs.save_pref_var("bm_lobby_show_admin_bg")
				client << output(client.prefs.bm_lobby_show_admin_bg, "bm_lobby_browser:bm_update_admin_bg_indicator")
				if(!client.prefs.bm_lobby_show_admin_bg)
					client << output("1", "bm_lobby_browser:bm_clear_admin_media")
				bm_push_background()
			return

		if("metashop")
			_bm_play_click_sound()
			if(!client?.prefs)
				client << output("Нужна сохранённая учётная запись (не гость).", "bm_lobby_browser:bm_show_notice")
				return
			var/datum/metadollar_shop/shop = new /datum/metadollar_shop(client)
			shop.ui_interact(src)
			return

		if("observe")
			_bm_play_click_sound()
			var/prev_ready = ready
			make_me_an_observer()
			if(!QDELETED(src) && client && !spawning && ready != prev_ready)
				if(prev_ready && !ready)
					SStitle_bm?.on_player_ready_change(-1)
				client << output(ready, "bm_lobby_browser:bm_toggle_ready")
			return

		if("late_join")
			_bm_play_click_sound()
			// Кнопка могла остаться на экране с предыдущей отрисовки меню - сверяемся с
			// тикером сами, иначе игрок получает пустой список работ и отказ по href.
			if(!SSticker?.IsRoundInProgress())
				to_chat(src, "<span class='warning'>Раунд ещё не начался.</span>")
				return
			LateChoices()
			return

		if("view_manifest")
			_bm_play_click_sound()
			ViewManifest()
			return

		if("character_directory")
			_bm_play_click_sound()
			client.show_character_directory()
			return

		if("character_setup")
			_bm_play_click_sound()
			client.prefs.ShowChoices(src)
			return

		if("game_options")
			_bm_play_click_sound()
			client.prefs.ui_interact(src)
			return

		if("polls_menu")
			if(is_guest_key(src.key))
				return
			_bm_play_click_sound()
			if(SSvote?.mode)
				SSvote.ui_interact(src)
			else
				client << output("Активных голосований нет.", "bm_lobby_browser:bm_show_notice")
			return

		if("changelog")
			_bm_play_click_sound()
			client?.changelog()
			return

		if("start_game")
			if(!check_rights_for(client, R_SERVER))
				return
			if(!SSticker || SSticker.current_state != GAME_STATE_PREGAME)
				return
			_bm_play_click_sound()
			if(tgui_alert(src, "Вы действительно хотите начать игру?", "Старт раунда", list("Да", "Нет")) != "Да")
				return
			if(QDELETED(src) || !client)
				return
			if(!SSticker || SSticker.current_state != GAME_STATE_PREGAME)
				return
			SSticker.start_immediately = TRUE
			log_admin("[key_name(src)] запустил раунд через HTML-лобби.")
			message_admins("[key_name_admin(src)] запустил раунд через HTML-лобби.")
			return

		if("video_unavailable")
			if(SStitle_bm?.current_video_payload)
				bm_push_background(skip_video = TRUE)
			return

		if("video_reject")
			if(!check_rights_for(client, R_FUN))
				return
			if(!SStitle_bm?.current_video_payload)
				return
			log_admin("[key_name(src)] убрал видео с лобби (подтверждение не прошло).")
			message_admins("[key_name_admin(src)] убрал видео с лобби (видео работало некорректно).")
			SStitle_bm.change_image(null)
			return

	return ..()

/mob/dead/new_player/proc/_bm_play_click_sound()
	SEND_SOUND(src, sound('sound/misc/menu/ui_select1.ogg'))

/datum/asset/simple/bm_lobby
	assets = list(
		"bm_lobby.js" = 'modular_bluemoon/assets/js/bm_lobby.js'
	)
