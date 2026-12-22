//Blocks an attempt to connect before even creating our client datum thing.

//How many new ckey matches before we revert the stickyban to it's roundstart state
//These are exclusive, so once it goes over one of these numbers, it reverts the ban
#define STICKYBAN_MAX_MATCHES 20
#define STICKYBAN_MAX_EXISTING_USER_MATCHES 5 //ie, users who were connected before the ban triggered
#define STICKYBAN_MAX_ADMIN_MATCHES 2

/world/IsBanned(key, address, computer_id, type, real_bans_only=FALSE)
	var/static/list/key_cache = list()
	var/attempt_deadline
	if(!real_bans_only && key)
		var/pending_deadline = key_cache[key]
		if(!isnull(pending_deadline) && pending_deadline >= world.time)
			return list("reason"="concurrent connection attempts", "desc"="Вы пытаетесь подключиться слишком быстро. Попробуйте еще раз.")
		attempt_deadline = world.time + 1 SECONDS // allow a genuine retry if the previous attempt stalled
		key_cache[key] = attempt_deadline

	if (!key || !address || !computer_id)
		if(real_bans_only)
			return FALSE
		log_access("Failed Login (invalid data): [key] [address]-[computer_id]")
		finish_login_ban_check(key_cache, key, attempt_deadline)
		return list("reason"="invalid login data", "desc"="Ошибка: не удалось проверить статус бана. Повторите попытку. Сообщение об ошибке: Ваш компьютер предоставил серверу неверную или пустую информацию при подключении (кроме имени пользователя, IP-адреса и идентификатора компьютера). Предоставленная информация для справки: Имя пользователя: «[key]» IP: «[address]» Идентификатор компьютера: «[computer_id]». (Если вы продолжаете получать эту ошибку, перезапустите систему или обратитесь в службу поддержки Byon.)")

	if (text2num(computer_id) == 2147483647) //this cid causes stickybans to go haywire
		log_access("Failed Login (invalid cid): [key] [address]-[computer_id]")
		finish_login_ban_check(key_cache, key, attempt_deadline)
		return list("reason"="invalid login data", "desc"="Ошибка: не удалось проверить статус бана. Повторите попытку. Сообщение об ошибке: Ваш компьютер предоставил неверный идентификатор компьютера.)")

	if (type == "world")
		finish_login_ban_check(key_cache, key, attempt_deadline)
		return ..() //shunt world topic banchecks to purely to byond's internal ban system

	var/ckey = ckey(key)
	var/client/C = GLOB.directory[ckey]
	if (C && ckey == C.ckey && computer_id == C.computer_id && address == C.address)
		finish_login_ban_check(key_cache, key, attempt_deadline)
		return //don't recheck connected clients.

	var/admin = FALSE
	if(GLOB.admin_datums[ckey] || GLOB.deadmins[ckey])
		admin = 1

	//Whitelist
	if(CONFIG_GET(flag/usewhitelist))
		if(!check_whitelist(ckey))
			if (admin)
				log_admin("The admin [key] has been allowed to bypass the whitelist")
				message_admins("<span class='adminnotice'>The admin [key] has been allowed to bypass the whitelist</span>")
				addclientmessage(ckey,"<span class='adminnotice'>You have been allowed to bypass the whitelist</span>")
			else
				log_access("Failed Login: [key] - Not on whitelist")
				finish_login_ban_check(key_cache, key, attempt_deadline)
				return list("reason"="whitelist", "desc" = "\nПричина: Вас нет в белом списке для этого сервера.")

	//	Guest Checking
	if(!real_bans_only && IsGuestKey(key))
		if (CONFIG_GET(flag/guest_ban))
			log_access("Failed Login: [key] - Guests not allowed")
			finish_login_ban_check(key_cache, key, attempt_deadline)
			return list("reason"="guest", "desc"="\nПричина: гости не допускаются. Пожалуйста, войдите в систему, используя учетную запись byond.")
		if (CONFIG_GET(flag/panic_bunker) && SSdbcore.Connect())
			log_access("Failed Login: [key] - Guests not allowed during panic bunker")
			finish_login_ban_check(key_cache, key, attempt_deadline)
			return list("reason"="guest", "desc"="\nПричина: Извините, но сервер в настоящее время не принимает соединения от никогда ранее не замеченных игроков или гостей. Если вы раньше играли на этом сервере с учетной записью Byond, войдите в учетную запись Byond, с которой вы играли.")


	//Population Cap Checking
	var/extreme_popcap = CONFIG_GET(number/extreme_popcap)
	if(!real_bans_only && extreme_popcap && living_player_count() >= extreme_popcap && !admin)
		log_access("Failed Login: [key] - Population cap reached")
		finish_login_ban_check(key_cache, key, attempt_deadline)
		return list("reason"="popcap", "desc"= "\nПричина: [CONFIG_GET(string/extreme_popcap_message)]")

	if(CONFIG_GET(flag/ban_legacy_system))

		//Ban Checking
		. = CheckBan(ckey, computer_id, address )
		if(.)
			if (admin)
				log_admin("The admin [key] has been allowed to bypass a matching ban on [.["key"]]")
				message_admins("<span class='adminnotice'>The admin [key] has been allowed to bypass a matching ban on [.["key"]]</span>")
				addclientmessage(ckey,"<span class='adminnotice'>You have been allowed to bypass a matching ban on [.["key"]]</span>")
			else
				log_access("Failed Login: [key] [computer_id] [address] - Banned [.["reason"]]")
				finish_login_ban_check(key_cache, key, attempt_deadline)
				return .

	else
		if(!SSdbcore.Connect())
			var/msg = "Ban database connection failure. Key [ckey] not checked"
			log_world(msg)
			message_admins(msg)
			finish_login_ban_check(key_cache, key, attempt_deadline)
			return

		var/datum/db_query/query_ban_check = new_login_ban_query(ckey, address, computer_id)
		if(!query_ban_check.Execute(async = TRUE))
			qdel(query_ban_check)
			finish_login_ban_check(key_cache, key, attempt_deadline)
			return
		while(query_ban_check.NextRow())
			var/pkey = query_ban_check.item[1]
			var/akey = query_ban_check.item[2]
			var/reason = query_ban_check.item[3]
			var/expiration = query_ban_check.item[4]
			var/duration = query_ban_check.item[5]
			var/bantime = query_ban_check.item[6]
			var/bantype = query_ban_check.item[7]
			var/banid = query_ban_check.item[8]
			var/ban_round_id = query_ban_check.item[9]
			if (bantype == "ADMIN_PERMABAN" || bantype == "ADMIN_TEMPBAN")
				//admin bans MUST match on ckey to prevent cid-spoofing attacks
				//	as well as dynamic ip abuse
				if (ckey(pkey) != ckey)
					continue
			if (admin)
				if (bantype == "ADMIN_PERMABAN" || bantype == "ADMIN_TEMPBAN")
					log_admin("The admin [key] is admin banned (#[banid]), and has been disallowed access")
					message_admins("<span class='adminnotice'>The admin [key] is admin banned (#[banid]), and has been disallowed access</span>")
				else
					log_admin("The admin [key] has been allowed to bypass a matching ban on [pkey] (#[banid])")
					message_admins("<span class='adminnotice'>The admin [key] has been allowed to bypass a matching ban on [pkey] (#[banid])</span>")
					addclientmessage(ckey,"<span class='adminnotice'>You have been allowed to bypass a matching ban on [pkey] (#[banid])</span>")
					continue
			var/expires = ""
			if(text2num(duration) > 0)
				expires = " The ban is for [duration] minutes and expires on [expiration] (server time)."
			else
				expires = " The is a permanent ban."

			var/desc = "\nПричина: Вам или другому пользователю этого компьютера или соединения ([pkey]) запрещено играть здесь. Причина бана: \n[reason]\nЭтот бан (ID бана #[banid]) был применен [akey] к [bantime] во время раунда с идентификатором [ban_round_id], [expires]."

			. = list("reason"="[bantype]", "desc"="[desc]")


			log_access("Failed Login: [key] [computer_id] [address] - Banned (#[banid]) [.["reason"]]")
			qdel(query_ban_check)
			finish_login_ban_check(key_cache, key, attempt_deadline)
			return .
		qdel(query_ban_check)

	var/list/ban = ..()	//default pager ban stuff
	if (ban)
		var/bannedckey = "ERROR"
		if (ban["ckey"])
			bannedckey = ban["ckey"]

		var/newmatch = FALSE
		var/cachedban = SSstickyban.cache[bannedckey]

		//rogue ban in the process of being reverted.
		if (cachedban && cachedban["reverting"])
			finish_login_ban_check(key_cache, key, attempt_deadline)
			return null

		if (cachedban && ckey != bannedckey)
			newmatch = TRUE
			if (cachedban["keys"])
				if (cachedban["keys"][ckey])
					newmatch = FALSE
			if (cachedban["matches_this_round"][ckey])
				newmatch = FALSE

		if (newmatch && cachedban)
			var/list/newmatches = cachedban["matches_this_round"]
			var/list/newmatches_connected = cachedban["existing_user_matches_this_round"]
			var/list/newmatches_admin = cachedban["admin_matches_this_round"]

			newmatches[ckey] = ckey
			if (C)
				newmatches_connected[ckey] = ckey
			if (admin)
				newmatches_admin[ckey] = ckey

			if (\
				newmatches.len > STICKYBAN_MAX_MATCHES || \
				newmatches_connected.len > STICKYBAN_MAX_EXISTING_USER_MATCHES || \
				newmatches_admin.len > STICKYBAN_MAX_ADMIN_MATCHES \
				)
				if (cachedban["reverting"])
					finish_login_ban_check(key_cache, key, attempt_deadline)
					return null
				cachedban["reverting"] = TRUE

				world.SetConfig("ban", bannedckey, null)

				log_game("Stickyban on [bannedckey] detected as rogue, reverting to its roundstart state")
				message_admins("Stickyban on [bannedckey] detected as rogue, reverting to its roundstart state")
				//do not convert to timer.
				spawn (5)
					world.SetConfig("ban", bannedckey, null)
					sleep(1)
					world.SetConfig("ban", bannedckey, null)
					cachedban["matches_this_round"] = list()
					cachedban["existing_user_matches_this_round"] = list()
					cachedban["admin_matches_this_round"] = list()
					cachedban -= "reverting"
					world.SetConfig("ban", bannedckey, list2stickyban(cachedban))
				finish_login_ban_check(key_cache, key, attempt_deadline)
				return null

		//byond will not trigger isbanned() for "global" host bans,
		//ie, ones where the "apply to this game only" checkbox is not checked (defaults to not checked)
		//So it's safe to let admins walk thru host/sticky bans here
		if (admin)
			log_admin("The admin [key] has been allowed to bypass a matching host/sticky ban on [bannedckey]")
			message_admins("<span class='adminnotice'>The admin [key] has been allowed to bypass a matching host/sticky ban on [bannedckey]</span>")
			addclientmessage(ckey,"<span class='adminnotice'>You have been allowed to bypass a matching host/sticky ban on [bannedckey]</span>")
			finish_login_ban_check(key_cache, key, attempt_deadline)
			return null

		if (C) //user is already connected!.
			to_chat(C, "You are about to get disconnected for matching a sticky ban after you connected. If this turns out to be the ban evasion detection system going haywire, we will automatically detect this and revert the matches. if you feel that this is the case, please wait EXACTLY 6 seconds then reconnect using file -> reconnect to see if the match was reversed.")

		var/desc = "\nПричина:(StickyBan) Вам или другому пользователю этого компьютера или соединения ([bannedckey]) запрещено играть здесь. Причина бана: \n[ban["message"]]\nЭтот бан был применен [ban["admin"]]\nЭто бан системы обнаружения уклонения от бана. Если вы считаете, что этот бан является ошибкой, подождите РОВНО 6 секунд, а затем повторите попытку, прежде чем подавать апелляцию.\n"
		. = list("reason" = "Stickyban", "desc" = desc)
		log_access("Failed Login: [key] [computer_id] [address] - StickyBanned [ban["message"]] Target Username: [bannedckey] Placed by [ban["admin"]]")

	finish_login_ban_check(key_cache, key, attempt_deadline)
	return .

/// A telemetry lookup or an expired attempt cannot release a different login's reservation.
/proc/finish_login_ban_check(list/pending, key, attempt_deadline)
	if(!isnull(attempt_deadline) && pending[key] == attempt_deadline)
		pending -= key

/// Builds the same parameterized query for login checks and client telemetry.
/proc/new_login_ban_query(ban_ckey, address, computer_id)
	return SSdbcore.NewQuery({"
		SELECT IFNULL((SELECT byond_key
		FROM [format_table_name("player")]
		WHERE [format_table_name("player")].ckey = [format_table_name("ban")].ckey), ckey),
			IFNULL((SELECT byond_key FROM [format_table_name("player")]
			WHERE [format_table_name("player")].ckey = [format_table_name("ban")].a_ckey), a_ckey), reason, expiration_time, duration, bantime, bantype, id, round_id FROM [format_table_name("ban")]
			WHERE (ckey = :ckey OR ip = INET_ATON(:address) OR computerid = :computer_id)
				AND (bantype = 'PERMABAN' OR bantype = 'ADMIN_PERMABAN' OR ((bantype = 'TEMPBAN' OR bantype = 'ADMIN_TEMPBAN')
				AND expiration_time > Now())) AND isnull(unbanned)
		"}, list(
			"ckey" = ban_ckey,
			"address" = address,
			"computer_id" = "[computer_id]",
		))

/proc/restore_stickybans()
	for (var/banned_ckey in GLOB.stickybanadmintexts)
		world.SetConfig("ban", banned_ckey, GLOB.stickybanadmintexts[banned_ckey])
	GLOB.stickybanadminexemptions = list()
	GLOB.stickybanadmintexts = list()
	if (GLOB.stickbanadminexemptiontimerid)
		deltimer(GLOB.stickbanadminexemptiontimerid)
	GLOB.stickbanadminexemptiontimerid = null

#undef STICKYBAN_MAX_MATCHES
#undef STICKYBAN_MAX_EXISTING_USER_MATCHES
#undef STICKYBAN_MAX_ADMIN_MATCHES
