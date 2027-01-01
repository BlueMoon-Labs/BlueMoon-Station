#define LATEJOIN_RENDER_DEFER_TRAIT "latejoin_render_defer"

/mob/dead/new_player
	var/ready = 0
	var/ready_reward_pending = FALSE
	///Referenced when you want to delete the new_player later on in the code.
	var/spawning = 0
	var/latejoin_pending = FALSE

	flags_1 = NONE

	invisibility = INVISIBILITY_ABSTRACT

	density = FALSE
	stat = DEAD
	hud_type = /datum/hud/new_player
	hud_possible = list()

	///For instant transfer once the round is set up
	var/mob/living/new_character

	///Used to make sure someone doesn't get spammed with messages if they're ineligible for roles
	var/ineligible_for_roles = FALSE

	///Is there a result we want to read from the age gate
	var/age_gate_result

/mob/dead/new_player/Initialize(mapload)
	if(length(GLOB.newplayer_start))
		forceMove(pick(GLOB.newplayer_start))
	else
		forceMove(locate(1,1,1))

	ComponentInitialize()

	. = ..()

	GLOB.new_player_list += src

/mob/dead/new_player/Destroy()
	// Меню выбора професий привязано к мобу лобби, при переходе в раунд оно дестроится
	QDEL_NULL(job_menu)
	GLOB.new_player_list -= src
	//очередь распределения ролей сбрасывается только в ResetOccupations, которого
	//в нормальном раунде не бывает: ушедший из лобби игрок оставался в ней до конца
	if(SSjob)
		SSjob.unassigned -= src
	//очередь ожидания на вход при переполнении - тот же случай
	if(SSticker)
		SSticker.queued_players -= src
	new_character = null

	return ..()

/mob/dead/new_player/prepare_huds()
	return

/mob/dead/new_player/proc/age_gate()
	if(QDELETED(src) || !client)
		return
	var/list/dat = list("<center>")
	dat += "Enter your date of birth here, to confirm that you are over 18.<BR>"
	dat += "<b>Your date of birth is not saved, only the fact that you are over/under 18 is.</b><BR>"
	dat += "</center>"

	dat += "<form action='?src=[REF(src)]'>"
	dat += "<input type='hidden' name='src' value='[REF(src)]'>"
	dat += HrefTokenFormField()
	dat += "<select name = 'Month'>"
	var/monthList = list("January" = 1, "February" = 2, "March" = 3, "April" = 4, "May" = 5, "June" = 6, "July" = 7, "August" = 8, "September" = 9, "October" = 10, "November" = 11, "December" = 12)
	for(var/month in monthList)
		dat += "<option value = [monthList[month]]>[month]</option>"
	dat += "</select>"
	dat += "<select name = 'Year' style = 'float:right'>"
	var/current_year = text2num(time2text(world.realtime, "YYYY"))
	var/start_year = 1920
	for(var/year in start_year to current_year)
		var/reverse_year = 1920 + (current_year - year)
		dat += "<option value = [reverse_year]>[reverse_year]</option>"
	dat += "</select>"
	dat += "<center><input type='submit' value='Submit information'></center>"
	dat += "</form>"

	winshow(src, "age_gate", TRUE)
	var/datum/browser/popup = new(src, "age_gate", "Age Gate", 400, 250)
	popup.center_title = TRUE
	popup.set_content(dat.Join())
	popup.open(FALSE)
	onclose(src, "age_gate")

	while(isnull(age_gate_result) && !QDELETED(src) && client)
		stoplag(1)

	if(!QDELETED(src) && client)
		popup.close()
	qdel(popup)
	if(QDELETED(src) || !client)
		return

	return age_gate_result

/mob/dead/new_player/proc/age_verify()
	if(!client)
		message_admins("Blocked [src] from new player panel because their client was called as null during the age_verify proc.")
		return FALSE
	if(CONFIG_GET(flag/age_verification) && !check_rights_for(client, R_ADMIN) && !(client.ckey in GLOB.bunker_passthrough)) //make sure they are verified
		if(!client.set_db_player_flags())
			message_admins("Blocked [src] from new player panel because age gate could not access player database flags.")
			return FALSE

		if(!client)
			return FALSE

		if(client.prefs.db_flags & DB_FLAG_AGE_CONFIRMATION_COMPLETE) //completed? Skip
			return TRUE

		var/age_verification = age_gate()
		if(QDELETED(src) || !client)
			return FALSE
		//ban them and kick them
		if(age_verification != 1)
			// this isn't code, this is paragraphs.
			var/player_ckey = ckey(client.ckey)
			// record all admins and non-admins online at the time
			var/list/clients_online = GLOB.clients.Copy()
			var/list/admins_online = GLOB.admins.Copy() //list() // remove the GLOB.admins.Copy() and the comments if you want the pure admins_online check
			// for(var/client/C in clients_online)
			// 	if(C.holder) //deadmins aren't included since they wouldn't show up on adminwho
			// 		admins_online += C
			var/who = clients_online.Join(", ")
			var/adminwho = admins_online.Join(", ")

			var/datum/db_query/query_add_ban = SSdbcore.NewQuery({"
				INSERT INTO [format_table_name("ban")]
				(bantime, server_ip, server_port , round_id, bantype, reason, job, duration, expiration_time, ckey, computerid, ip, a_ckey, a_computerid, a_ip, who, adminwho)
				VALUES (Now(), INET_ATON(:server_ip), :server_port, :round_id, :bantype_str, :reason, :role, :duration, Now() + INTERVAL :duration MINUTE, :ckey, :computerid, INET_ATON(:ip), :a_ckey, :a_computerid, INET_ATON(:a_ip), :who, :adminwho)"},
				list(
					// Server info
					"server_ip" = world.internet_address || 0,
					"server_port" = world.port,
					"round_id" = GLOB.round_id,
					// Client ban info
					"bantype_str" = "ADMIN_PERMABAN",
					"reason" = "SYSTEM BAN - Inputted date during join verification was under 18 years of age. Contact administration on discord for verification.",
					"role" = null,
					"duration" = -1,
					"ckey" = player_ckey,
					"ip" = client.address || null,
					"computerid" = client.computer_id || null,
					// Admin banning info
					"a_ckey" = "SYSTEM (Automated-Age-Gate)", // the server
					"a_ip" = null, //key_name
					"a_computerid" = "0",
					"who" = who,
					"adminwho" = adminwho
				))

			client.add_system_note("Automated-Age-Gate", "Failed automatic age gate process.")
			if(!query_add_ban.Execute())
				// this is the part where you should panic.
				qdel(query_add_ban)
				message_admins("WARNING! Failed to ban [ckey] for failing the automatic age gate.")
				send2tgs_adminless_only("WARNING! Failed to ban [ckey] for failing the automatic age gate.")
				qdel(client)
				return FALSE
			qdel(query_add_ban)

			create_message("note", player_ckey, "SYSTEM (Automated-Age-Gate)", "SYSTEM BAN - Inputted date during join verification was under 18 years of age. Contact administration on discord for verification.", null, null, 0, 0, null, 0, "high")

			// announce this
			message_admins("[ckey] has been banned for failing the automatic age gate.")
			send2tgs_adminless_only("[ckey] has been banned for failing the automatic age gate.")

			// removing the client disconnects them
			qdel(client)

			return FALSE

		//they claim to be of age, so allow them to continue and update their flags
		client.update_flag_db(DB_FLAG_AGE_CONFIRMATION_COMPLETE, TRUE)
		client.update_flag_db(DB_FLAG_AGE_CONFIRMATION_INCOMPLETE, FALSE)
		//log this
		message_admins("[ckey] has joined through the automated age gate process.")

	return TRUE

/mob/dead/new_player/Topic(href, href_list[])
	if(src != usr)
		return FALSE

	if(!client)
		return FALSE

	//don't let people get to this unless they are specifically not verified
	if(href_list["Month"] && (CONFIG_GET(flag/age_verification) && !check_rights_for(client, R_ADMIN) && !(client.ckey in GLOB.bunker_passthrough)))
		var/player_month = text2num(href_list["Month"])
		var/player_year = text2num(href_list["Year"])

		var/current_time = world.realtime
		var/current_month = text2num(time2text(current_time, "MM"))
		var/current_year = text2num(time2text(current_time, "YYYY"))

		var/player_total_months = (player_year * 12) + player_month

		var/current_total_months = (current_year * 12) + current_month

		var/months_in_eighteen_years = 18 * 12

		var/month_difference = current_total_months - player_total_months
		if(month_difference > months_in_eighteen_years)
			age_gate_result = TRUE // they're fine
		else
			if(month_difference < months_in_eighteen_years)
				age_gate_result = FALSE
			else
				//they could be 17 or 18 depending on the /day/ they were born in
				var/current_day = text2num(time2text(current_time, "DD"))
				var/days_in_months = list(31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31)
				if((player_year % 4) == 0) // leap year so february actually has 29 days
					days_in_months[2] = 29
				var/total_days_in_player_month = days_in_months[player_month]
				var/list/days = list()
				for(var/number in 1 to total_days_in_player_month)
					days += number
				var/player_day = tgui_input_list(src, "Какого числа вы родились?", "Дата рождения", days)
				if(isnull(player_day))
					return
				if(player_day <= current_day)
					//their birthday has passed
					age_gate_result = TRUE
				else
					//it has NOT been their 18th birthday yet
					age_gate_result = FALSE

	if(!age_verify())
		return

	if(href_list["late_join"])
		if(!SSticker || !SSticker.IsRoundInProgress())
			to_chat(usr, "<span class='danger'>The round is either not ready, or has already finished...</span>")
			return
		LateChoices()
		return

	if(href_list["pollid"])
		var/pollid = href_list["pollid"]
		if(istext(pollid))
			pollid = text2num(pollid)
		if(isnum(pollid) && ISINTEGER(pollid))
			src.poll_player(pollid)
		return

	if(href_list["votepollid"] && href_list["votetype"])
		var/pollid = text2num(href_list["votepollid"])
		var/votetype = href_list["votetype"]
		//lets take data from the user to decide what kind of poll this is, without validating it
		//what could go wrong
		switch(votetype)
			if(POLLTYPE_OPTION)
				var/optionid = text2num(href_list["voteoptionid"])
				if(vote_on_poll(pollid, optionid))
					to_chat(usr, "<span class='notice'>Vote successful.</span>")
				else
					to_chat(usr, "<span class='danger'>Vote failed, please try again or contact an administrator.</span>")
			if(POLLTYPE_TEXT)
				var/replytext = href_list["replytext"]
				if(log_text_poll_reply(pollid, replytext))
					to_chat(usr, "<span class='notice'>Feedback logging successful.</span>")
				else
					to_chat(usr, "<span class='danger'>Feedback logging failed, please try again or contact an administrator.</span>")
			if(POLLTYPE_RATING)
				var/id_min = text2num(href_list["minid"])
				var/id_max = text2num(href_list["maxid"])

				if( (id_max - id_min) > 100 )	//Basic exploit prevention
												//(protip, this stops no exploits)
					to_chat(usr, "The option ID difference is too big. Please contact administration or the database admin.")
					return

				for(var/optionid = id_min; optionid <= id_max; optionid++)
					if(!isnull(href_list["o[optionid]"]))	//Test if this optionid was replied to
						var/rating
						if(href_list["o[optionid]"] == "abstain")
							rating = null
						else
							rating = text2num(href_list["o[optionid]"])
							if(!isnum(rating) || !ISINTEGER(rating))
								return

						if(!vote_on_numval_poll(pollid, optionid, rating))
							to_chat(usr, "<span class='danger'>Vote failed, please try again or contact an administrator.</span>")
							return
				to_chat(usr, "<span class='notice'>Vote successful.</span>")
			if(POLLTYPE_MULTI)
				var/id_min = text2num(href_list["minoptionid"])
				var/id_max = text2num(href_list["maxoptionid"])

				if( (id_max - id_min) > 100 )	//Basic exploit prevention
					to_chat(usr, "The option ID difference is too big. Please contact administration or the database admin.")
					return

				for(var/optionid = id_min; optionid <= id_max; optionid++)
					if(!isnull(href_list["option_[optionid]"]))	//Test if this optionid was selected
						var/i = vote_on_multi_poll(pollid, optionid)
						switch(i)
							if(0)
								continue
							if(1)
								to_chat(usr, "<span class='danger'>Vote failed, please try again or contact an administrator.</span>")
								return
							if(2)
								to_chat(usr, "<span class='danger'>Maximum replies reached.</span>")
								break
				to_chat(usr, "<span class='notice'>Vote successful.</span>")
			if(POLLTYPE_IRV)
				if (!href_list["IRVdata"])
					to_chat(src, "<span class='danger'>No ordering data found. Please try again or contact an administrator.</span>")
					return
				var/list/votelist = splittext(href_list["IRVdata"], ",")
				if (!vote_on_irv_poll(pollid, votelist))
					to_chat(src, "<span class='danger'>Vote failed, please try again or contact an administrator.</span>")
					return
				to_chat(src, "<span class='notice'>Vote successful.</span>")

/mob/dead/new_player/get_status_tab_items()
	. = ..()
	if(!SSticker.HasRoundStarted()) //only show this when the round hasn't started yet
		. += "Readiness status: [ready ? "" : "Not "]Readied Up!"

//When you cop out of the round (NB: this HAS A SLEEP FOR PLAYER INPUT IN IT)
/mob/dead/new_player/proc/make_me_an_observer()
	if(QDELETED(src) || !src.client)
		ready = PLAYER_NOT_READY
		ready_reward_pending = FALSE
		return FALSE

	var/mintime = max(CONFIG_GET(number/respawn_delay) * 600, (SSticker.round_start_time + (CONFIG_GET(number/respawn_minimum_delay_roundstart) * 600)) - world.time, 0)

	var/this_is_like_playing_right = tgui_alert(src, "Точно уйти в наблюдатели? Зайти в раунд персонажем можно будет только через [round(mintime / 600, 0.1)] мин.", "Наблюдение", list("Да", "Нет"))

	if(QDELETED(src) || !src.client || this_is_like_playing_right != "Да")
		ready = PLAYER_NOT_READY
		ready_reward_pending = FALSE
		src << browse(null, "window=playersetup") //closes the player setup window
		new_player_panel()
		return FALSE
	return become_observer()

/// Переход в наблюдатели после подтверждения: гост с худом строится в одном тике, клиент переезжает в него в следующем
/mob/dead/new_player/proc/become_observer()
	var/mob/dead/observer/observer = new()
	spawning = TRUE

	observer.started_as_observer = TRUE
	close_spawn_windows()
	var/obj/effect/landmark/observer_start/O = locate(/obj/effect/landmark/observer_start) in GLOB.landmarks_list
	to_chat(src, "<span class='notice'>Переносим вас к станции...</span>")
	if (O)
		observer.forceMove(O.loc)
	else
		to_chat(src, "<span class='notice'>Не вышло перенести вас к станции. Напишите администрации через ахелп.</span>")
		stack_trace("There's no freaking observer landmark available on this map or you're making observers before the map is initialised")
	observer.prebuild_hud()
	stoplag()
	if(QDELETED(src) || !client)
		qdel(observer)
		if(!QDELETED(src))
			spawning = FALSE
			ready = PLAYER_NOT_READY
			ready_reward_pending = FALSE
			key = null
			qdel(src)
		return FALSE
	transfer_ckey(observer, FALSE)
	observer.client = client
	observer.client.prefs?.respawn_time_of_death = world.time
	observer.set_ghost_appearance()
	if(observer.client && observer.client.prefs)
		observer.real_name = observer.client.prefs.real_name
		observer.name = observer.real_name
	observer.update_icon()
	observer.stop_sound_channel(CHANNEL_LOBBYMUSIC)
	QDEL_NULL(mind)
	qdel(src)
	return TRUE

/// Причина, по которой профессия недоступна. Тексты для окна выбора профессии.
/proc/get_job_unavailable_error_message(retval, jobtitle)
	switch(retval)
		if(JOB_AVAILABLE)
			return "[jobtitle] доступна."
		if(JOB_UNAVAILABLE_GENERIC)
			return "[jobtitle] сейчас недоступна."
		if(JOB_UNAVAILABLE_BANNED)
			return "У вас есть бан на профессию [jobtitle]."
		if(JOB_UNAVAILABLE_PLAYTIME)
			return "Недостаточно наиграно для профессии [jobtitle]."
		if(JOB_UNAVAILABLE_ACCOUNTAGE)
			return "Аккаунт слишком новый для профессии [jobtitle]."
		if(JOB_UNAVAILABLE_SLOTFULL)
			return "Все места на профессии [jobtitle] заняты."
		if(JOB_UNAVAILABLE_SPECIESLOCK)
			return "Ваша раса не может играть за [jobtitle]."
	return "Ошибка: неизвестный статус профессии."

/mob/dead/new_player/proc/IsJobUnavailable(rank, latejoin = FALSE)
	var/datum/job/job = SSjob.GetJob(rank)
	if(!job || !client)
		return JOB_UNAVAILABLE_GENERIC
	if(!SSjob.has_latejoin_slot(job, client))
		return JOB_UNAVAILABLE_SLOTFULL
	if(jobban_isbanned(src,rank))
		return JOB_UNAVAILABLE_BANNED
	if(QDELETED(src) || !client)
		return JOB_UNAVAILABLE_GENERIC
	if(!job.player_old_enough(client))
		return JOB_UNAVAILABLE_ACCOUNTAGE
	if(job.is_species_blacklisted(client)) //BLUE MOON ADDITION - XENO SUPREMACY
		return JOB_UNAVAILABLE_GENERIC //BLUE MOON ADDITION - XENO SUPREMACY
	if(job.required_playtime_remaining(client))
		return JOB_UNAVAILABLE_PLAYTIME
	if(latejoin && !job.special_check_latejoin(client))
		return JOB_UNAVAILABLE_GENERIC
	if(!client.prefs.species_qualifies_for_rank(rank))
		return JOB_UNAVAILABLE_SPECIESLOCK
	return JOB_AVAILABLE

/mob/dead/new_player/proc/AttemptLateSpawn(rank)
	if(!client || spawning || latejoin_pending)
		return FALSE
	var/datum/weakref/client_ref = WEAKREF(client)
	latejoin_pending = TRUE
	try
		. = perform_late_spawn(rank, client_ref)
	catch(var/exception/failure)
		latejoin_pending = FALSE
		throw failure
	latejoin_pending = FALSE

/mob/dead/new_player/proc/perform_late_spawn(rank, datum/weakref/client_ref)
	var/error = IsJobUnavailable(rank, latejoin = TRUE)
	if(error != JOB_AVAILABLE)
		tgui_alert(src, get_job_unavailable_error_message(error, rank), null, list("Ok"))
		return FALSE

	if(SSticker.late_join_disabled)
		tgui_alert(src, "Администратор отключил поздний вход в раунд.", null, list("Ok"))
		return FALSE

	if(!respawn_latejoin_check(notify = TRUE))
		return FALSE

	if(!check_quirk_balance())
		return FALSE

	var/arrivals_docked = TRUE
	if(SSshuttle.arrivals)
		close_spawn_windows()	//In case we get held up
		if(SSshuttle.arrivals.damaged && CONFIG_GET(flag/arrivals_shuttle_require_safe_latejoin))
			tgui_alert(src, "Шаттл прибытия неисправен! Вход в раунд невозможен.", null, list("ОК"))
			return FALSE

		if(CONFIG_GET(flag/arrivals_shuttle_require_undocked))
			SSshuttle.arrivals.RequireUndocked(src)
			if(QDELETED(src) || !client || client != client_ref.resolve() || SSticker.late_join_disabled)
				return FALSE
			error = IsJobUnavailable(rank, latejoin = TRUE)
			if(error != JOB_AVAILABLE)
				tgui_alert(src, get_job_unavailable_error_message(error, rank), null, list("Ok"))
				return FALSE
		arrivals_docked = SSshuttle.arrivals?.mode != SHUTTLE_CALL

	if(QDELETED(src) || !client || client != client_ref.resolve())
		return FALSE
	var/datum/job/job = SSjob.GetJob(rank)
	var/datum/mind/joining_mind = mind
	var/previous_role = joining_mind?.assigned_role
	var/was_unassigned = (src in SSjob.unassigned)
	if(!SSjob.AssignRole(src, rank, latejoin = TRUE))
		if(SSshuttle.arrivals?.damaged && CONFIG_GET(flag/arrivals_shuttle_require_safe_latejoin))
			to_chat(src, span_warning("Шаттл прибытия повреждён. Поздний вход отменён; выберите профессию после восстановления шаттла."))
		else
			to_chat(src, span_warning("Не удалось назначить выбранную профессию. Попробуйте выбрать другую."))
		LateChoices()
		return FALSE

	var/mob/living/character = create_character(TRUE, defer_render = TRUE)
	if(!character)
		if(!QDELETED(job))
			job.current_positions--
		if(!QDELETED(joining_mind) && joining_mind.assigned_role == rank)
			joining_mind.assigned_role = previous_role
		if(was_unassigned && !QDELETED(src))
			SSjob.unassigned |= src
		return FALSE

	//Remove the player from the join queue if he was in one and reset the timer
	SSticker.queued_players -= src
	SSticker.queue_delay = 4

	var/mob/living/carbon/human/spawned_body = character

	var/equip = SSjob.EquipRank(character, rank, TRUE)
	job.after_latejoin_spawn(character)
	// Одно полное построение внешности вместо пересборки на каждый надетый предмет.
	if(!QDELETED(spawned_body))
		REMOVE_TRAIT(spawned_body, TRAIT_HUMAN_NO_RENDER, LATEJOIN_RENDER_DEFER_TRAIT)

	if(isliving(equip))	//Borgs get borged in the equip, so we need to make sure we handle the new mob.
		character = equip

	if(job && !job.override_latejoin_spawn(character))
		SSjob.SendToLateJoin(character)
		if(!arrivals_docked)
			var/atom/movable/screen/splash/Spl = new(null, character, character.client, TRUE)
			Spl.Fade(TRUE)
			character.playsound_local(get_turf(character), 'sound/voice/ApproachingTG.ogg', 25)

	job.standard_assign_skills(character.mind)

	SSticker.minds += character.mind
	character.client.init_verbs() // init verbs for the late join
	var/mob/living/carbon/human/humanc
	if(ishuman(character))
		humanc = character	//Let's retypecast the var to be human,

	if(humanc)	//These procs all expect humans
		GLOB.data_core.manifest_inject(humanc, humanc.client, humanc.client.prefs)
		if(SSshuttle.arrivals)
			SSshuttle.arrivals.QueueAnnounce(humanc, rank)
		else
			announce_arrival(humanc, rank)
		AddEmploymentContract(humanc)
		if(GLOB.highlander)
			to_chat(humanc, "<span class='userdanger'><i>THERE CAN BE ONLY ONE!!!</i></span>")
			humanc.make_scottish()

		if(GLOB.summon_guns_triggered)
			give_guns(humanc)
		if(GLOB.summon_magic_triggered)
			give_magic(humanc)
		if(GLOB.curse_of_madness_triggered)
			give_madness(humanc, GLOB.curse_of_madness_triggered)
		if(humanc.client)
			humanc.client.prefs.post_copy_to(humanc)

	GLOB.joined_player_list += character.ckey
	GLOB.latejoiners += character
	LAZYOR(character.client.prefs.characters_joined_as, character.real_name)

	if(CONFIG_GET(flag/allow_latejoin_antagonists) && humanc)	//Borgs aren't allowed to be antags. Will need to be tweaked if we get true latejoin ais.
		if(SSshuttle.emergency)
			switch(SSshuttle.emergency.mode)
				if(SHUTTLE_RECALL, SHUTTLE_IDLE)
					SSticker.mode.make_antag_chance(humanc)
				if(SHUTTLE_CALL)
					if(SSshuttle.emergency.timeLeft(1) > initial(SSshuttle.emergencyCallTime)*0.5)
						SSticker.mode.make_antag_chance(humanc)

	if(humanc && CONFIG_GET(flag/roundstart_traits))
		SSquirks.AssignQuirks(humanc, humanc.client, TRUE, FALSE, job, FALSE, creating_character = TRUE)
		GLOB.data_core.notes_traits_modify(humanc)
	//sandstorm change
	if(humanc)
		SSlanguage.AssignLanguage(humanc, humanc.client, TRUE, FALSE, job, FALSE)
		// Снапшот в манифест снят до квирков и post_copy_to - догоняем его здесь.
		GLOB.data_core.refresh_manifest_photo_source(humanc)

	log_manifest(character.mind.key,character.mind,character,latejoin = TRUE)

/mob/dead/new_player/proc/AddEmploymentContract(mob/living/carbon/human/employee)
	//TODO:  figure out a way to exclude wizards/nukeops/demons from this.
	for(var/C in GLOB.employmentCabinets)
		var/obj/structure/filingcabinet/employment/employmentCabinet = C
		if(!employmentCabinet.virgin)
			employmentCabinet.addFile(employee)


/mob/dead/new_player/proc/LateChoices()
	// BLUEMOON ADD START - предупреждение, если у игрока включены роли
	if((client.prefs.toggles & MIDROUND_ANTAG) && !(client.prefs.toggles & NO_ANTAG))
		if(tgui_alert(src, "У вас включена возможность стать антагонистом посреди раунда. Вы уверены, что не хотите выключить её?", "...клянусь, что не сдам роль...", list("Я готов", "Прошу временно отключить")) == "Прошу временно отключить")
			if(QDELETED(src) || !client)
				return
			client.prefs.toggles &= ~MIDROUND_ANTAG
			SStgui.update_uis(client.prefs)
			to_chat(src, span_warning("На этот раунд у вас отключена возможность стать антагонистом посреди раунда (её можно настроить в Параметрах Игры > Антагонисты)."))
	// BLUEMOON ADD END

	open_job_menu()

/mob/dead/new_player/proc/create_character(transfer_after, defer_render = FALSE)
	if(!client || !client.prefs || spawning)
		return
	// После отказанного Login повторяем передачу уже подготовленного тела.
	if(!QDELETED(new_character))
		return transfer_after ? transfer_character(TRUE) : new_character
	var/datum/weakref/client_ref = WEAKREF(client)
	var/datum/preferences/prefs = client.prefs
	var/source_ckey = ckey
	spawning = TRUE
	close_spawn_windows()

	var/mob/living/carbon/human/H = new(loc)
	if(defer_render)
		ADD_TRAIT(H, TRAIT_HUMAN_NO_RENDER, LATEJOIN_RENDER_DEFER_TRAIT)

	var/frn = CONFIG_GET(flag/force_random_names)
	if(!frn)
		frn = jobban_isbanned(src, "appearance")
	if(!can_create_character(client_ref, prefs))
		cancel_character_creation(H)
		return
	if(frn)
		prefs.random_character(preserve_height = FALSE)
	var/datum/callback/validate = CALLBACK(src, PROC_REF(can_create_character), client_ref, prefs)
	if(!prepare_character_body(H, prefs, frn, validate) || !prepare_character_mind(H, prefs, validate))
		cancel_character_creation(H)
		return
	var/datum/mind/player_mind = H.mind
	player_mind.set_syndimatic_character(prefs, source_ckey, H)
	if(transfer_after)
		player_mind.late_joiner = TRUE
	. = H
	new_character = H
	if(transfer_after && !transfer_character(TRUE))
		return null

// Смена сессии или повторный вход в создание не должны завершить старую операцию.
/mob/dead/new_player/proc/can_create_character(datum/weakref/client_ref, datum/preferences/prefs)
	return !QDELETED(src) && client && client == client_ref?.resolve() && client.prefs == prefs && spawning && !new_character

/mob/dead/new_player/proc/prepare_character_body(mob/living/carbon/human/body, datum/preferences/prefs, force_random_name = FALSE, datum/callback/validate)
	if(QDELETED(body) || QDELETED(prefs) || (validate && !validate.Invoke()))
		return FALSE
	prefs.apply_persistent_scars(body)
	if(!prefs.copy_to(body, initial_spawn = TRUE, force_random_name = force_random_name) || QDELETED(body) || (validate && !validate.Invoke()))
		return FALSE
	prefs.apply_persistent_nif(body)
	if(QDELETED(body) || (validate && !validate.Invoke()))
		return FALSE
	// Татуировки загружаются после copy_to, поскольку тот может пересоздать конечности.
	prefs.apply_tattoos_to_human(body)
	if(QDELETED(body) || !body.dna || (validate && !validate.Invoke()))
		return FALSE
	body.dna.update_dna_identity()
	return TRUE

// Состояние входа публикуется только после подтверждённого переноса разума.
/mob/dead/new_player/proc/prepare_character_mind(mob/living/carbon/human/body, datum/preferences/prefs, datum/callback/validate)
	var/datum/mind/player_mind = mind
	if(QDELETED(player_mind) || QDELETED(prefs) || QDELETED(body) || (validate && !validate.Invoke()))
		return FALSE
	var/previous_active = player_mind.active
	player_mind.active = FALSE
	if(!player_mind.try_transfer_from(src, body, validate = validate))
		if(!QDELETED(player_mind) && player_mind.current == src)
			player_mind.active = previous_active
		return FALSE
	// После фиксации переноса сохраняем связь даже при изменении сессии завершающим сигналом.
	new_character = body
	// Навык движения задаётся до входа клиента, чтобы хвост не считался непривычным.
	player_mind.set_original_character(body)
	if(QDELETED(body) || body.mind != player_mind || player_mind.current != body)
		return FALSE
	LAZYSET(prefs.slots_joined_as, "[prefs.default_slot]", list("mind" = WEAKREF(player_mind), "scars_index" = prefs.scars_index))
	return TRUE

/mob/dead/new_player/proc/cancel_character_creation(mob/living/carbon/human/body)
	// Расширяемый обработчик мог занять тело: чужую личность вместе с оболочкой не удаляем.
	if(!QDELETED(body) && !body.mind && !body.key && !body.client)
		qdel(body)
	if(QDELETED(src))
		return
	if(new_character == body && (QDELETED(body) || !body.mind))
		new_character = null
	spawning = FALSE
	ready = PLAYER_NOT_READY
	if(client)
		to_chat(src, span_warning("Не удалось создать персонажа. Проверьте модификации и повторите вход. Настройки сохранены."))
		new_player_panel()

/mob/dead/new_player/proc/transfer_character(late_transfer = FALSE)
	var/mob/living/character = new_character
	if(QDELETED(character) || !client || !key)
		spawning = FALSE
		ready = PLAYER_NOT_READY
		if(QDELETED(character))
			new_character = null
		return null
	var/datum/mind/player_mind = character.mind
	if(QDELETED(player_mind) || player_mind.current != character || ckey(player_mind.key) != ckey)
		spawning = FALSE
		ready = PLAYER_NOT_READY
		return null
	var/source_key = key
	var/source_ckey = ckey
	var/client/source_client = client
	spawning = TRUE
	character.key = source_key
	// Login может удалить тело или перенаправить клиента. Лобби и награда ждут подтверждения.
	if(QDELETED(character) || character.client != source_client || character.key != source_key || character.mind != player_mind)
		if(!QDELETED(src))
			spawning = FALSE
			ready = PLAYER_NOT_READY
			if(QDELETED(character))
				new_character = null
		return null
	. = character
	if(.)
		var/award_ready_metadollar = ready_reward_pending
		if(award_ready_metadollar)
			ready_reward_pending = FALSE
			SSmetadollars.metadollar_adjust(1, source_ckey, source_key)
		//splurt change
		if(jobban_isbanned(character, "pacifist"))
			to_chat(character, span_cult("Вам запрещена игра без пацифизма. Пацифизм применён принудительно."))
			ADD_TRAIT(character, TRAIT_PACIFISM, "pacification ban")
		//
		character.stop_sound_channel(CHANNEL_LOBBYMUSIC)
		SEND_SIGNAL(character, COMSIG_MOB_CLIENT_JOINED_FROM_LOBBY, character.client, late_transfer)
		if(award_ready_metadollar)
			to_chat(character, span_notice("Вы получили 1 метадоллар за готовность к раунду!"))
		new_character = null
		qdel(src)

/mob/dead/new_player/proc/ViewManifest()
	if(!client)
		return
	if(world.time < client.crew_manifest_delay)
		return
	client.crew_manifest_delay = world.time + (1 SECONDS)

	if(!GLOB.crew_manifest_tgui)
		GLOB.crew_manifest_tgui = new /datum/crew_manifest(src)

	GLOB.crew_manifest_tgui.ui_interact(src)

/mob/dead/new_player/Move()
	return FALSE


/mob/dead/new_player/proc/close_spawn_windows()
	if(job_menu)
		SStgui.close_uis(job_menu)
	src << browse(null, "window=latechoices") //closes late choices window
	src << browse(null, "window=playersetup") //closes the player setup window
	src << browse(null, "window=preferences") //closes job selection
	src << browse(null, "window=mob_occupation")
	src << browse(null, "window=latechoices") //closes late job selection

/*	Used to make sure that a player has a valid job preference setup, used to knock players out of eligibility for anything if their prefs don't make sense.
	A "valid job preference setup" in this situation means at least having one job set to low, or not having "return to lobby" enabled
	Prevents "antag rolling" by setting antag prefs on, all jobs to never, and "return to lobby if preferences not availible"
	Doing so would previously allow you to roll for antag, then send you back to lobby if you didn't get an antag role
	This also does some admin notification and logging as well, as well as some extra logic to make sure things don't go wrong
*/

/mob/dead/new_player/proc/check_preferences()
	if(!client)
		return FALSE //Not sure how this would get run without the mob having a client, but let's just be safe.
	if(!check_quirk_balance())
		ready = PLAYER_NOT_READY
		return FALSE
	if(client.prefs.joblessrole != RETURNTOLOBBY)
		return TRUE
	// If they have antags enabled, they're potentially doing this on purpose instead of by accident. Notify admins if so.
	var/has_antags = FALSE
	if(client.prefs.be_special.len > 0)
		has_antags = TRUE
	if(client.prefs.job_preferences.len == 0)
		if(!ineligible_for_roles)
			to_chat(src, "<span class='danger'>You have no jobs enabled, along with return to lobby if job is unavailable. This makes you ineligible for any round start role, please update your job preferences.</span>")
		ineligible_for_roles = TRUE
		ready = PLAYER_NOT_READY
		if(has_antags)
			log_admin("[src.ckey] just got booted back to lobby with no jobs, but antags enabled.")
			message_admins("[src.ckey] just got booted back to lobby with no jobs enabled, but antag rolling enabled. Likely antag rolling abuse.")

		return FALSE //This is the only case someone should actually be completely blocked from antag rolling as well
	return TRUE

// Пресет с удалённой отрицательной особенностью можно исправить в меню без сброса остальных настроек.
/mob/dead/new_player/proc/check_quirk_balance()
	if(!client)
		return FALSE
	if(client.prefs.organ_modification_balance() < 0)
		to_chat(src, span_warning("Превышен бюджет органов. Скорректируйте органы и кибернетические модули во вкладке «Модификации» перед входом в раунд."))
		return FALSE
	for(var/feature_id in client.prefs.innate_features)
		var/datum/innate_feature/feature = GLOB.innate_features[feature_id]
		if(!feature?.available(client.prefs))
			to_chat(src, span_warning("Не выполнены условия врождённой особенности. Проверьте вкладку «Врожденное» перед входом в раунд."))
			return FALSE
	if(CONFIG_GET(flag/roundstart_traits) && client.prefs.quirk_balance() < 0)
		to_chat(src, span_warning("Не хватает очков особенностей. Скорректируйте особенности или модификации персонажа перед входом в раунд."))
		return FALSE
	return TRUE

#undef LATEJOIN_RENDER_DEFER_TRAIT
