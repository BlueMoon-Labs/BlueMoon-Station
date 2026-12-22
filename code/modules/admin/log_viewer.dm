/client/proc/log_viewer()
	set name = "Log Viewer"
	set desc = "Открывает средство просмотра журнала TGUI."
	set category = "Admin.Game"

	if(!check_rights(R_ADMIN))
		return

	var/datum/log_viewer/LV = new
	LV.ui_interact(mob)

GLOBAL_LIST_EMPTY(log_viewer_instances)

/datum/log_viewer
	var/mob/target_mob
	var/client/target_client
	var/target_ckey_stored
	var/filter_text = ""
	var/target_filter = ""
	var/zone_filter = ""
	var/log_page = 0
	var/source_type = LOGSRC_CLIENT
	var/viewing_type = INDIVIDUAL_SHOW_ALL_LOG
	var/list/cached_ckeys
	var/last_ckey_cache = 0
	var/const/log_page_size = 200

/datum/log_viewer/New(mob/target)
	GLOB.log_viewer_instances += src
	if(target)
		target_mob = target
		set_target_client(target.client)
		if(target_client)
			source_type = LOGSRC_CLIENT
		else
			source_type = LOGSRC_MOB

/// Цель, вышедшая из игры, пока админ листает её логи, не держится здесь (иначе BYOND искал бы её клиента обходом мира).
/datum/log_viewer/proc/set_target_client(client/new_client)
	if(target_client)
		UnregisterSignal(target_client, COMSIG_PARENT_QDELETING)
	target_client = new_client
	if(target_client)
		RegisterSignal(target_client, COMSIG_PARENT_QDELETING, PROC_REF(on_target_client_deleted))

/datum/log_viewer/proc/on_target_client_deleted(client/source)
	SIGNAL_HANDLER
	target_client = null

/datum/log_viewer/Destroy()
	target_mob = null
	target_client = null
	GLOB.log_viewer_instances -= src
	SStgui.close_uis(src)
	return ..()

/datum/log_viewer/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "LogViewer", "Log Viewer")
		ui.open()

/datum/log_viewer/ui_state(mob/user)
	return GLOB.admin_state

/datum/log_viewer/ui_close(mob/user)
	qdel(src)

/datum/log_viewer/ui_static_data(mob/user)
	. = list()
	.["log_types"] = list(
		list("name" = "Attack", "flag" = INDIVIDUAL_ATTACK_LOG, "color" = "#ff6b6b"),
		list("name" = "Say", "flag" = INDIVIDUAL_SAY_LOG, "color" = "#4dd0e1"),
		list("name" = "Emote", "flag" = INDIVIDUAL_EMOTE_LOG, "color" = "#64b5f6"),
		list("name" = "Comms", "flag" = INDIVIDUAL_COMMS_LOG, "color" = "#90a4ae"),
		list("name" = "OOC", "flag" = INDIVIDUAL_OOC_LOG, "color" = "#5b9bd5"),
		list("name" = "Показать все", "flag" = INDIVIDUAL_SHOW_ALL_LOG, "color" = "#aaaaaa"),
	)
	.["source_options"] = list(LOGSRC_CLIENT, LOGSRC_MOB)

/datum/log_viewer/ui_data(mob/user)
	. = list()
	var/pname = target_mob?.real_name
	if(!pname && target_client?.mob?.real_name)
		pname = target_client.mob.real_name
	if(!pname)
		pname = "None"
	.["target_name"] = pname

	var/pckey = target_mob?.ckey
	if(!pckey)
		pckey = target_client?.ckey
	if(!pckey)
		pckey = target_ckey_stored
	.["target_ckey"] = pckey
	.["source_type"] = source_type
	.["filter_text"] = filter_text
	.["target_filter"] = target_filter
	.["zone_filter"] = zone_filter
	.["viewing_type"] = viewing_type
	.["ckeys_list"] = get_all_logged_ckeys()

	var/list/log_source
	if(target_mob)
		log_source = target_mob.logging
		if(source_type == LOGSRC_CLIENT && target_mob.client)
			log_source = target_mob.client.player_details.logging
	else if(target_ckey_stored && source_type == LOGSRC_CLIENT)
		var/datum/player_details/PD = GLOB.player_details[target_ckey_stored]
		if(PD)
			log_source = PD.logging

	if(!log_source)
		.["logs"] = list()
		.["log_count"] = 0
		.["log_count_total"] = 0
		.["log_page"] = 0
		.["log_page_count"] = 1
		return

	var/list/log_entries = list()
	var/find_lower = lowertext(filter_text)
	var/target_lower = lowertext(target_filter)
	var/zone_lower = lowertext(zone_filter)
	for(var/log_type_key in log_source)
		var/nlog_type = text2num(log_type_key)
		if(!(nlog_type & viewing_type))
			continue

		var/list/entries = log_source[log_type_key]
		if(!length(entries))
			continue

		for(var/list/entry_assoc in entries)
			if(!islist(entry_assoc))
				continue
			if(find_lower && entry_assoc["time"])
				var/what_text = strip_html_tags(entry_assoc["what"])
				var/who_text = entry_assoc["who"] ? entry_assoc["who"] : ""
				var/where_text = entry_assoc["where"] ? entry_assoc["where"] : ""
				var/found = findtext(lowertext(what_text), find_lower) || findtext(lowertext(who_text), find_lower) || findtext(lowertext(where_text), find_lower)
				if(!found)
					continue
			if(target_lower)
				var/entry_who = entry_assoc["who"] ? entry_assoc["who"] : ""
				var/entry_target_name = entry_assoc["target_name"] ? entry_assoc["target_name"] : ""
				var/entry_target_key = entry_assoc["target_key"] ? entry_assoc["target_key"] : ""
				if(!findtext(lowertext(entry_who), target_lower) && !findtext(lowertext(entry_target_name), target_lower) && !findtext(lowertext(entry_target_key), target_lower))
					continue
			if(zone_lower)
				var/entry_where = entry_assoc["where"] ? entry_assoc["where"] : ""
				var/paren_pos = findtext(entry_where, " (")
				if(paren_pos)
					entry_where = copytext(entry_where, 1, paren_pos)
				if(!findtext(lowertext(entry_where), zone_lower))
					continue
			log_entries += list(entry_assoc)

	log_entries = sort_list(log_entries, GLOBAL_PROC_REF(cmp_log_entry_time))

	var/log_total = length(log_entries)
	var/page_count = max(1, ceil(log_total / log_page_size))
	log_page = clamp(log_page, 0, page_count - 1)
	var/page_end = log_total - (log_page * log_page_size)
	var/page_start = max(1, page_end - log_page_size + 1)
	var/list/page_entries = list()
	if(log_total)
		for(var/entry_index in page_start to page_end)
			page_entries += list(log_entries[entry_index])
	.["logs"] = page_entries
	.["log_count"] = log_total
	.["log_count_total"] = log_total
	.["log_page"] = log_page
	.["log_page_count"] = page_count

/datum/log_viewer/ui_act(action, params, datum/tgui/ui)
	if(..())
		return

	switch(action)
		if("select_ckey")
			var/ckey = params["ckey"]
			if(ckey)
				log_page = 0
				target_ckey_stored = ckey
				var/mob/M = get_mob_by_ckey(ckey)
				if(M)
					target_mob = M
					set_target_client(M.client)
				else
					target_mob = null
					set_target_client(null)
			return TRUE

		if("set_source")
			source_type = params["source"]
			log_page = 0
			return TRUE

		if("set_viewing_type")
			viewing_type = text2num(params["type"])
			log_page = 0
			return TRUE

		if("set_filter")
			var/raw = params["text"]
			filter_text = raw ? raw : ""
			log_page = 0
			return TRUE

		if("set_target_filter")
			var/raw = params["text"]
			target_filter = raw ? raw : ""
			log_page = 0
			return TRUE

		if("set_zone_filter")
			var/raw = params["text"]
			zone_filter = raw ? raw : ""
			log_page = 0
			return TRUE

		if("set_page")
			log_page = clamp(text2num(params["page"]), 0, 1000000)
			return TRUE

		if("refresh")
			cached_ckeys = null
			return TRUE

		if("open_pp")
			if(target_mob)
				usr.client?.holder?.show_player_panel2(target_mob)
			return TRUE

/datum/log_viewer/proc/get_all_logged_ckeys()
	if(cached_ckeys && last_ckey_cache + 50 > world.time)
		return cached_ckeys
	var/list/ckeys = list()
	for(var/ckey in GLOB.player_details)
		var/datum/player_details/PD = GLOB.player_details[ckey]
		if(length(PD.logging))
			ckeys.Add(ckey)
	cached_ckeys = ckeys
	last_ckey_cache = world.time
	return ckeys

/proc/cmp_log_entry_time(list/a, list/b)
	return a["timestamp"] - b["timestamp"]
