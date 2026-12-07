// Personal music box uploads .ogg tracks larger than the default 512 KiB client limit.
/client/AllowUpload(filename, filelength)
	if(findtext(lowertext(filename), ".ogg", -4))
		if(filelength > PERSONAL_MUSIC_BOX_MAX_FILE_SIZE)
			to_chat(src, "<font color='red'>Error: AllowUpload(): File Upload too large. Upload Limit: [PERSONAL_MUSIC_BOX_MAX_FILE_SIZE / 1024]KiB.</font>")
			return FALSE
		return TRUE
	return ..()

/client/New()
	. = ..()
	mentor_datum_set()

/proc/mentor_href_action(list/href_list, datum/mentors/mentor)
	for(var/action in list("mentor_msg", "mentor_follow", "mentor_unfollow"))
		if(href_list[action])
			return check_mentor_href_token("", href_list, mentor?.href_token) ? action : null
	return null

/client/proc/citadel_client_procs(href_list)
	var/action = mentor_href_action(href_list, mentor_datum)
	if(!action)
		// Consume rejected mentor links so they cannot fall through to another Topic.
		return !!(href_list["mentor_msg"] || href_list["mentor_follow"] || href_list["mentor_unfollow"])
	if(action == "mentor_msg")
		if(CONFIG_GET(flag/mentors_mobname_only))
			var/mob/M = locate(href_list["mentor_msg"])
			cmd_mentor_pm(M,null)
		else
			cmd_mentor_pm(href_list["mentor_msg"],null)
		return TRUE

	//Mentor Follow
	if(action == "mentor_follow")
		var/mob/living/M = locate(href_list["mentor_follow"])

		if(istype(M))
			mentor_follow(M)
		return TRUE

	if(action == "mentor_unfollow")
		var/mob/living/M = locate(href_list["mentor_unfollow"])
		if(M && mentor_datum.following == M)
			mentor_unfollow()
		return TRUE

/client/proc/mentor_datum_set(admin) //BLUEMOON EDIT: PLAYER RANKS
	mentor_datum = GLOB.mentor_datums[ckey]
	if(!mentor_datum && is_admin(src)) // admin with no mentor datum? let's fix that //BLUEMOON EDIT: PLAYER RANKS
		mentor_datum = new /datum/mentors(ckey)

	if(mentor_datum)
		if(!check_rights_for(src, R_ADMIN,0) && !admin)
			GLOB.mentors |= src // don't add admins to this list too.
		mentor_datum.owner = src
		add_mentor_verbs()
		mentor_memo_output("Show")
		// Дементор логин
		if(prefs?.mentor_toggles & DEMENTOR_ON_LOGIN)
			auto_dementor_on_login()

/client/proc/auto_dementor_on_login()
	dementored = TRUE
	remove_mentor_verbs()
	if (/client/proc/mentor_unfollow in verbs)
		mentor_unfollow()
	GLOB.mentors -= src
	add_verb(src, /client/proc/cmd_mentor_rementor)

/client/proc/is_mentor() // admins are mentors too.
	if(mentor_datum || check_rights_for(src, R_ADMIN)) //BLUEMOON EDIT: PLAYER RANKS
		return TRUE
