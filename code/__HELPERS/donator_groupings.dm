/*
Current specifications:

Donator groups in __DEFINES/donator_groupings.dm, config entries in controllers/configuration/entries/donator.dm

3 groups, Tier 1/2/3
Each tier includes the one before it (ascending)
For fast lookups, this is generated using regenerate_donator_grouping_list()

*/

/// Display keys, normalized ckeys and enc1 IDs may coexist. An empty whitelist allows everyone.
/proc/is_key_in_whitelist(key, list/whitelist)
	if(!length(whitelist))
		return TRUE
	var/normalized_key = ckey(key)
	if(!length_char(normalized_key))
		return FALSE
	for(var/entry in whitelist)
		if(!istext(entry))
			continue
		// Encoded entries must decrypt successfully; unknown versions cannot become plaintext keys.
		if(findtext(entry, ":"))
			entry = gear_ckey_from_id(entry)
		if(length_char(entry) && ckey(entry) == normalized_key)
			return TRUE
	return FALSE

/proc/is_donator_group(ckey, group)
	ckey = ckey(ckey)		//make sure it's ckey'd.
	var/list/L = GLOB.donators_by_group[group]
	return L && L.Find(ckey)

/proc/regenerate_donator_grouping_list()
	GLOB.donators_by_group = list()			//reinit everything
	var/list/donator_list = GLOB.donators_by_group		//cache
	var/list/tier_3 = TIER_3_DONATORS
	donator_list[DONATOR_GROUP_TIER_3] = tier_3.Copy()		//The .Copy() is to "decouple"/make a new list, rather than letting the global list impact the config list.
	var/list/tier_2 = tier_3 + TIER_2_DONATORS
	var/list/db_subscribers = list()
	if(CONFIG_GET(flag/sql_donators))
		for(var/key in GLOB.donator_db_roles)
			switch(GLOB.donator_db_roles[key])
				if("sponsor")
					tier_2[key] = TRUE
				if("sub")
					db_subscribers[key] = TRUE
	donator_list[DONATOR_GROUP_TIER_2] = tier_2
	var/list/tier_1 = tier_2 + TIER_1_DONATORS + db_subscribers
	donator_list[DONATOR_GROUP_TIER_1] = tier_1

/// Replace the DB snapshot only after a successful read; never mutate the file-based grants.
/proc/load_donators_from_db()
	if(IsAdminAdvancedProcCall() || !CONFIG_GET(flag/sql_donators) || GLOB.donator_db_busy)
		return FALSE
	GLOB.donator_db_busy = TRUE
	if(!SSdbcore.Connect())
		GLOB.donator_db_busy = FALSE
		log_sql("Donator database unavailable; keeping the previous DB snapshot and config grants.")
		return FALSE
	var/datum/db_query/query = SSdbcore.NewQuery("SELECT ckey, `role` FROM [format_table_name("donator")]")
	if(!query.Execute())
		log_sql("Failed to load donators from the database: [query.ErrorMsg()]")
		qdel(query)
		GLOB.donator_db_busy = FALSE
		return FALSE
	var/list/roles = list()
	while(query.NextRow())
		var/key = ckey(query.item[1])
		var/role = query.item[2]
		if(length(key) && (role == "sub" || role == "sponsor"))
			roles[key] = role
	qdel(query)
	GLOB.donator_db_roles = roles
	GLOB.donator_db_busy = FALSE
	regenerate_donator_grouping_list()
	return TRUE
