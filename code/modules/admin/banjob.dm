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
			WHERE ckey = :ckey AND (bantype = 'JOB_PERMABAN' OR (bantype = 'JOB_TEMPBAN' AND expiration_time > Now())) AND isnull(unbanned) AND job = :rank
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

	var/client/player_client = M.client
	if(isnull(player_client.jobbancache))
		jobban_buildcache(player_client, refresh = FALSE)
		UNTIL(!player_client?.jobban_cache_loading || !isnull(player_client?.jobbancache))
		if(QDELETED(M) || !player_client || M.client != player_client)
			return FALSE

	if(rank in player_client.jobbancache)
		var/reason = player_client.jobbancache[rank]
		return (reason) ? reason : TRUE //see above for why we need to do this
	return FALSE


/proc/jobban_buildcache(client/player_client, refresh = TRUE)
	if(!player_client || (!refresh && (player_client.jobban_cache_loading || !isnull(player_client.jobbancache))))
		return

	var/request = ++player_client.jobban_cache_generation
	player_client.jobban_cache_loading = TRUE
	var/list/bans = query_jobban_cache(player_client.ckey)
	if(!player_client || request != player_client.jobban_cache_generation)
		return

	if(islist(bans))
		player_client.jobbancache = bans
	player_client.jobban_cache_loading = FALSE

/// Возвращает полный снимок, либо null при ошибке SQL.
/proc/query_jobban_cache(player_ckey)
	if(!SSdbcore.Connect())
		return
	var/datum/db_query/query_jobban_build_cache = SSdbcore.NewQuery({"
		SELECT job, reason FROM [format_table_name("ban")]
		WHERE ckey = :ckey AND (bantype = 'JOB_PERMABAN' OR (bantype = 'JOB_TEMPBAN' AND expiration_time > Now())) AND isnull(unbanned)
	"}, list("ckey" = player_ckey))
	if(!query_jobban_build_cache)
		return
	if(!query_jobban_build_cache.warn_execute())
		qdel(query_jobban_build_cache)
		return

	var/list/bans = list()
	while(query_jobban_build_cache.NextRow())
		bans[query_jobban_build_cache.item[1]] = query_jobban_build_cache.item[2]
	qdel(query_jobban_build_cache)
	return bans

/proc/ban_unban_log_save(var/formatted_log)
	text2file(formatted_log,"data/ban_unban_log.txt")
