// Состояние хранится на сервере отдельно от редактируемых игроком предпочтений.
/datum/player_rank_controller/mentor
	rank_title = "mentor"
	var/list/blocked = list()
	var/list/totals = list()
	var/list/counts = list()
	var/savefile/archive

/datum/player_rank_controller/mentor/New()
	. = ..()
	archive = new("data/mentor_ratings.sav")
	for(var/player_key in archive.dir)
		var/list/profile
		archive[player_key] >> profile
		if(!islist(profile))
			blocked[player_key] = TRUE
			continue
		if(profile["blocked"])
			blocked[player_key] = TRUE
		totals[player_key] = profile["total"]
		counts[player_key] = profile["count"]

/datum/player_rank_controller/mentor/proc/save_profile(player_key)
	if(IsAdminAdvancedProcCall() || !player_key || player_key != ckey(player_key))
		return
	archive[player_key] << list("blocked" = !!blocked[player_key], "total" = totals[player_key], "count" = counts[player_key])
	archive.Flush()

/datum/player_rank_controller/mentor/proc/rating_text(player_key)
	var/votes = counts[player_key]
	if(!votes)
		return "Нет оценок"
	return "[round(totals[player_key] / votes, 0.01)] из [MENTOR_MAX_SCORE] · оценок: [votes]"

/datum/player_rank_controller/mentor/proc/set_blocked(client/admin, player_key, value)
	if(IsAdminAdvancedProcCall() || !admin || !check_rights_for(admin, R_ADMIN))
		return
	player_key = ckey(player_key)
	if(!player_key || !!blocked[player_key] == value)
		return
	var/client/target = GLOB.directory[player_key]
	if(value)
		if(target?.can_answer_mentor_tickets())
			target.cmd_mentor_dementor()
		if(target)
			remove_verb(target, /client/proc/cmd_mentor_rementor)
		blocked[player_key] = TRUE
	else
		blocked -= player_key
	save_profile(player_key)
	var/action = value ? "запретил" : "разрешил"
	log_admin_private("[key_name(admin)] [action] [player_key] принимать обращения менторов.")
	message_admins("[key_name_admin(admin)] [action] [player_key] принимать обращения менторов.")
	if(target)
		to_chat(target, span_notice("Администратор [action] вам принимать обращения менторов."))
