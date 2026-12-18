/// Active appearance restrictions by ckey and ban role. A deadline of -1 is permanent.
GLOBAL_LIST_EMPTY(appearance_paint_bans)

/proc/appearance_paint_ban_role(role)
	return role == ROLE_APPEARANCE_PAINT || role == "appearance"

/proc/appearance_paint_banned(player_ckey, role)
	if(!player_ckey || !GLOB.appearance_paint_bans[player_ckey])
		return FALSE
	var/list/bans = GLOB.appearance_paint_bans[player_ckey]
	if(role)
		var/deadline = bans[role]
		return deadline == -1 || deadline > world.time
	return appearance_paint_banned(player_ckey, ROLE_APPEARANCE_PAINT) || appearance_paint_banned(player_ckey, "appearance")

/proc/hair_paint_blocked_reason(client/player)
	if(!player || !IS_CKEY_DONATOR_GROUP(player.ckey, DONATOR_GROUP_TIER_1))
		return "Доступно с уровня «Подписчик»"
	if(appearance_paint_banned(player.ckey))
		return "Редактор раскраски заблокирован администрацией"
	if(CONFIG_GET(flag/sql_enabled) && (isnull(player.jobbancache) || player.appearance_paint_ban_cache_stale))
		return "Ограничения аккаунта ещё не проверены"
	return null

/proc/hair_paint_allowed(client/player)
	return isnull(hair_paint_blocked_reason(player))

/// A successful INSERT can block the player before the read of the full ban list completes.
/proc/record_appearance_paint_ban(player_ckey, role, duration, reason)
	var/list/current = GLOB.appearance_paint_bans[player_ckey]
	var/list/bans = current?.Copy() || list()
	var/deadline = duration == -1 ? -1 : world.time + duration MINUTES
	if(bans[role] != -1 && (deadline == -1 || deadline > bans[role]))
		bans[role] = deadline
	var/client/player = GLOB.directory[player_ckey]
	if(islist(player?.jobbancache))
		player.jobbancache[role] = reason
	set_appearance_paint_bans(player_ckey, bans)

/proc/set_appearance_paint_bans(player_ckey, list/bans, refresh_ui = FALSE)
	// An expired entry may still be waiting for its redraw timer.
	var/was_banned = !!GLOB.appearance_paint_bans[player_ckey]
	var/is_permanent = bans[ROLE_APPEARANCE_PAINT] == -1 || bans["appearance"] == -1
	var/time_left = max(bans[ROLE_APPEARANCE_PAINT], bans["appearance"]) - world.time
	var/is_banned = is_permanent || time_left > 0
	if(is_banned)
		GLOB.appearance_paint_bans[player_ckey] = bans
		if(!is_permanent)
			addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(expire_appearance_paint_bans), player_ckey), time_left, TIMER_UNIQUE | TIMER_OVERRIDE)
	else
		GLOB.appearance_paint_bans -= player_ckey
	var/changed = was_banned != is_banned
	if(changed || refresh_ui)
		INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(refresh_appearance_paint_access), player_ckey, changed)

/proc/expire_appearance_paint_bans(player_ckey)
	if(!GLOB.appearance_paint_bans[player_ckey] || appearance_paint_banned(player_ckey))
		return
	GLOB.appearance_paint_bans -= player_ckey
	refresh_appearance_paint_access(player_ckey, redraw = TRUE)

/proc/refresh_appearance_paint_access(player_ckey, redraw)
	if(redraw)
		for(var/mob/living/carbon/human/character as anything in GLOB.human_list.Copy())
			if(QDELETED(character) || resolve_mob_ban_ckey(character) != player_ckey || !character.dna?.species)
				continue
			var/list/features = character.dna.features
			if(features["hair_paint"] || features["facial_hair_paint"] || length(features["appearance_paint"]) || appearance_paint_marking_hashes(features["mam_body_markings"]))
				character.icon_render_key = null
				character.update_body(!!length(features["appearance_paint"]))
				character.update_hair()
	var/client/player = GLOB.directory[player_ckey]
	var/datum/character_setup/menu = player?.prefs?.character_setup_ui
	if(!QDELETED(menu))
		menu.preview_dirty = TRUE
		SStgui.update_uis(menu)
	if(player && !hair_paint_allowed(player))
		for(var/datum/tgui/ui as anything in player?.mob?.tgui_open_uis?.Copy())
			var/datum/hair_paint_editor/editor = ui.src_object
			if(istype(editor) && editor.ui_status(ui.user, ui.state) == UI_CLOSE)
				ui.close()
