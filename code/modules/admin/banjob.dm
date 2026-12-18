/// Resolves ckey for bans/jobbans when there is no active client (uses mind.key).
/proc/resolve_mob_ban_ckey(mob/M)
	if(!M)
		return null
	if(M.client)
		return M.client.ckey
	if(M.ckey)
		return M.ckey
	if(M.mind?.key)
		return ckey(M.mind.key)
	return null

//returns a reason if M is banned from rank, returns FALSE otherwise
/proc/jobban_isbanned(mob/M, rank)
	if(!M || !istype(M) || !rank)
		return FALSE
	var/player_ckey = resolve_mob_ban_ckey(M)
	if(!player_ckey)
		return FALSE

	if(!M.client) //no cache. fallback to a datum/db_query
		var/datum/db_query/query_jobban_check_ban = SSdbcore.NewQuery({"
			SELECT reason FROM [format_table_name("ban")]
			WHERE ckey = :ckey AND (bantype = 'JOB_PERMABAN' OR (bantype = 'JOB_TEMPBAN' AND expiration_time > Now())) AND (unbanned IS NULL OR unbanned = 0) AND job = :rank
			"}, list("ckey" = player_ckey, "rank" = rank))
		if(!query_jobban_check_ban) //BLUEMOON ADD лишние проверки не помешают
			return
		if(!query_jobban_check_ban.warn_execute())
			qdel(query_jobban_check_ban)
			return
		if(query_jobban_check_ban.NextRow())
			var/reason = query_jobban_check_ban.item[1]
			qdel(query_jobban_check_ban)
			return reason ? reason : TRUE //we don't want to return "" if there is no ban reason, as that would evaluate to false
		qdel(query_jobban_check_ban)
		return FALSE

	if(!M.client.jobbancache)
		jobban_buildcache(M.client)

	if(appearance_paint_ban_role(rank) && !appearance_paint_banned(player_ckey, rank))
		return FALSE
	var/list/cache = M.client?.jobbancache
	if(cache && (rank in cache))
		var/reason = cache[rank]
		return (reason) ? reason : TRUE //see above for why we need to do this
	return FALSE

GLOBAL_LIST_EMPTY(jobban_cache_refreshes)

/proc/jobban_buildcache(client/player)
	if(player)
		jobban_buildcache_for_ckey(player.ckey)

/proc/jobban_buildcache_for_ckey(player_ckey)
	if(!player_ckey || !SSdbcore.Connect())
		return FALSE
	var/datum/db_query/query = SSdbcore.NewQuery({"
		SELECT job, reason, IF(bantype = 'JOB_PERMABAN', -1, TIMESTAMPDIFF(SECOND, NOW(), expiration_time))
		FROM [format_table_name("ban")]
		WHERE ckey = :ckey
		AND (bantype = 'JOB_PERMABAN' OR (bantype = 'JOB_TEMPBAN' AND expiration_time > NOW()))
		AND (unbanned IS NULL OR unbanned = 0)
	"}, list("ckey" = player_ckey))
	if(!query)
		return FALSE
	GLOB.jobban_cache_refreshes[player_ckey] = query
	var/succeeded = query.warn_execute()
	if(GLOB.jobban_cache_refreshes[player_ckey] != query)
		qdel(query)
		return TRUE // A newer read will publish the cache.
	if(!succeeded)
		GLOB.jobban_cache_refreshes -= player_ckey
		qdel(query)
		return FALSE
	var/check_time = world.time
	var/list/cache = list()
	var/list/paint_bans = list()
	while(query.NextRow())
		var/role = query.item[1]
		cache[role] = query.item[2]
		if(!appearance_paint_ban_role(role))
			continue
		var/seconds_left = text2num(query.item[3])
		var/expires = seconds_left == -1 ? -1 : check_time + max(1, seconds_left + 1) SECONDS
		if(paint_bans[role] != -1 && (expires == -1 || expires > paint_bans[role]))
			paint_bans[role] = expires
	if(GLOB.jobban_cache_refreshes[player_ckey] != query)
		qdel(query)
		return TRUE
	GLOB.jobban_cache_refreshes -= player_ckey
	qdel(query)

	var/client/player = GLOB.directory[player_ckey]
	var/refresh_ui = player && (isnull(player.jobbancache) || player.appearance_paint_ban_cache_stale) && IS_CKEY_DONATOR_GROUP(player_ckey, DONATOR_GROUP_TIER_1)
	if(player)
		player.jobbancache = cache
		player.appearance_paint_ban_cache_stale = FALSE
	set_appearance_paint_bans(player_ckey, paint_bans, refresh_ui)
	return TRUE

/// An older read may have started before this moderation change reached the database.
/proc/refresh_appearance_paint_bans(player_ckey, new_role, duration, reason)
	GLOB.jobban_cache_refreshes -= player_ckey
	if(new_role)
		record_appearance_paint_ban(player_ckey, new_role, duration, reason)
	if(jobban_buildcache_for_ckey(player_ckey))
		return
	var/client/player = GLOB.directory[player_ckey]
	if(player)
		// A stale cache must not allow editing after a committed change we couldn't read back.
		player.appearance_paint_ban_cache_stale = TRUE
		INVOKE_ASYNC(GLOBAL_PROC, GLOBAL_PROC_REF(refresh_appearance_paint_access), player_ckey)
	addtimer(CALLBACK(GLOBAL_PROC, GLOBAL_PROC_REF(jobban_buildcache_for_ckey), player_ckey), 10 SECONDS, TIMER_UNIQUE)

/proc/ban_unban_log_save(var/formatted_log)
	text2file(formatted_log,"data/ban_unban_log.txt")
