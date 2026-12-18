#define TETRIS_WEEKLY_REWARD_INTERVAL (7 * 24 HOURS)
#define TETRIS_WEEKLY_REWARD_CHECK_INTERVAL (5 MINUTES)
#define TETRIS_WEEKLY_REWARD_STATE_FILE "data/tetris_weekly_rewards.json"
#define TETRIS_WEEKLY_REWARD_PROGRESS_FILE "data/tetris_weekly_rewards_progress.json"

SUBSYSTEM_DEF(tetris_weekly_rewards)
	name = "Tetris Weekly Rewards"
	init_order = INIT_ORDER_ACHIEVEMENTS - 1
	wait = TETRIS_WEEKLY_REWARD_CHECK_INTERVAL
	flags = SS_BACKGROUND|SS_POST_FIRE_TIMING
	var/next_reset_day = 0
	var/processing_rewards = FALSE
	var/current_index = 1
	var/list/current_entries = list()
	var/list/paid_ckeys = list()
	var/list/granting_ckeys = list()
	var/current_cycle_started = 0
	var/leaderboard_reset_done = FALSE

/datum/controller/subsystem/tetris_weekly_rewards/Initialize()
	. = ..()
	load_state()
	load_progress()
	if(next_reset_day <= 0)
		next_reset_day = next_monday_day()
		save_state()
	if(length(current_entries))
		processing_rewards = TRUE

/datum/controller/subsystem/tetris_weekly_rewards/fire(resumed = FALSE)
	if(processing_rewards)
		continue_reward_cycle()
		return
	var/current_day = current_calendar_day()
	if(current_day > 0 && next_reset_day > 0 && current_day >= next_reset_day)
		begin_reward_cycle()

/datum/controller/subsystem/tetris_weekly_rewards/proc/load_state()
	var/json = file2text(TETRIS_WEEKLY_REWARD_STATE_FILE)
	if(!json)
		return
	var/list/data = json_decode(json)
	if(!islist(data))
		return
	next_reset_day = json_number(data["next_reset_day"]) || 0

/datum/controller/subsystem/tetris_weekly_rewards/proc/save_state()
	var/list/data = list()
	data["next_reset_day"] = next_reset_day
	fdel(TETRIS_WEEKLY_REWARD_STATE_FILE)
	WRITE_FILE(file(TETRIS_WEEKLY_REWARD_STATE_FILE), json_encode(data))

/datum/controller/subsystem/tetris_weekly_rewards/proc/load_progress()
	var/json = file2text(TETRIS_WEEKLY_REWARD_PROGRESS_FILE)
	if(!json)
		return
	var/list/data = json_decode(json)
	if(!islist(data))
		return
	current_cycle_started = json_number(data["cycle_started"]) || 0
	current_index = max(1, json_number(data["current_index"]) || 1)
	current_entries = islist(data["entries"]) ? data["entries"] : list()
	paid_ckeys = islist(data["paid_ckeys"]) ? data["paid_ckeys"] : list()
	granting_ckeys = islist(data["granting_ckeys"]) ? data["granting_ckeys"] : list()
	leaderboard_reset_done = data["leaderboard_reset_done"] ? TRUE : FALSE

/datum/controller/subsystem/tetris_weekly_rewards/proc/json_number(value)
	return isnum(value) ? value : text2num(value)

/datum/controller/subsystem/tetris_weekly_rewards/proc/save_progress()
	var/list/data = list()
	data["cycle_started"] = current_cycle_started
	data["current_index"] = current_index
	data["entries"] = current_entries
	data["paid_ckeys"] = paid_ckeys
	data["granting_ckeys"] = granting_ckeys
	data["leaderboard_reset_done"] = leaderboard_reset_done
	fdel(TETRIS_WEEKLY_REWARD_PROGRESS_FILE)
	WRITE_FILE(file(TETRIS_WEEKLY_REWARD_PROGRESS_FILE), json_encode(data))

/datum/controller/subsystem/tetris_weekly_rewards/proc/clear_progress()
	current_cycle_started = 0
	current_index = 1
	current_entries = list()
	paid_ckeys = list()
	granting_ckeys = list()
	processing_rewards = FALSE
	leaderboard_reset_done = FALSE
	fdel(TETRIS_WEEKLY_REWARD_PROGRESS_FILE)

/datum/controller/subsystem/tetris_weekly_rewards/proc/begin_reward_cycle()
	if(!SSachievements?.achievements_enabled || !SSdbcore.Connect())
		return
	var/list/entries = collect_tetris_entries()
	if(isnull(entries))
		return
	current_entries = entries
	paid_ckeys = list()
	granting_ckeys = list()
	current_index = 1
	current_cycle_started = world.realtime
	leaderboard_reset_done = FALSE
	processing_rewards = TRUE
	next_reset_day = next_monday_day()
	save_state()
	save_progress()
	continue_reward_cycle()

/datum/controller/subsystem/tetris_weekly_rewards/proc/collect_tetris_entries()
	var/list/entries = list()
	var/datum/db_query/Q = SSdbcore.NewQuery(
		"SELECT ckey,value FROM [format_table_name("achievements")] WHERE achievement_key = :achievement_key ORDER BY CAST(value AS SIGNED) DESC",
		list("achievement_key" = TETRIS_SCORE)
	)
	if(!Q.warn_execute())
		qdel(Q)
		return null
	var/rank = 0
	while(Q.NextRow())
		var/key = ckey(Q.item[1])
		var/score = json_number(Q.item[2]) || 0
		if(!key || score <= 0)
			continue
		rank++
		entries += list(list(
			"ckey" = key,
			"score" = score,
			"rank" = rank,
			"amount" = reward_amount_for_rank(rank)
		))
	qdel(Q)
	return entries

/datum/controller/subsystem/tetris_weekly_rewards/proc/reward_amount_for_rank(rank)
	switch(rank)
		if(1)
			return 250
		if(2)
			return 200
		if(3)
			return 100
		if(4 to 10)
			return 50
	return 0

/datum/controller/subsystem/tetris_weekly_rewards/proc/continue_reward_cycle()
	if(!leaderboard_reset_done)
		if(!reset_tetris_leaderboard())
			save_progress()
			return
		leaderboard_reset_done = TRUE
		save_progress()
	while(current_index <= length(current_entries))
		var/list/entry = current_entries[current_index]
		var/key = ckey(entry["ckey"])
		if(!key || paid_ckeys[key])
			current_index++
			continue
		if(!grant_tetris_reward(entry))
			save_progress()
			return
		paid_ckeys[key] = TRUE
		granting_ckeys -= key
		current_index++
		save_progress()
		if(MC_TICK_CHECK)
			return
	var/completed_records = length(current_entries)
	clear_progress()
	advance_next_reset()
	log_admin("Tetris weekly rewards: completed weekly payout/reset for [completed_records] records.")
	message_admins("Tetris weekly rewards: рейтинг тетриса сброшен, недельные награды выданы.")

/datum/controller/subsystem/tetris_weekly_rewards/proc/grant_tetris_reward(list/entry)
	var/key = ckey(entry["ckey"])
	var/amount = round(json_number(entry["amount"]) || 0)
	if(!key || amount <= 0)
		return TRUE
	if(!SSmetadollars)
		log_admin("Tetris weekly rewards: SSmetadollars unavailable, reward [amount] M$ for [key] skipped until retry.")
		return FALSE
	if(!granting_ckeys[key])
		granting_ckeys[key] = list("old_balance" = SSmetadollars.get_metadollars(key), "amount" = amount, "reward_saved" = FALSE)
		save_progress()
	else if(granting_ckeys[key]["reward_saved"])
		return TRUE
	SSmetadollars.metadollar_adjust(amount, key)
	granting_ckeys[key]["reward_saved"] = TRUE
	var/client/C = GLOB.directory[key]
	if(C?.mob)
		to_chat(C.mob, span_purple("Вы получили [amount] М$ за недельный рейтинг тетриса."))
	var/rank = json_number(entry["rank"]) || 0
	var/score = json_number(entry["score"]) || 0
	log_admin("Tetris weekly rewards: granted [amount] M$ to [key] for rank #[rank], score [score].")
	return TRUE

/datum/controller/subsystem/tetris_weekly_rewards/proc/reset_tetris_leaderboard()
	if(!SSdbcore.Connect())
		return FALSE
	var/datum/db_query/Q = SSdbcore.NewQuery(
		"DELETE FROM [format_table_name("achievements")] WHERE achievement_key = :achievement_key",
		list("achievement_key" = TETRIS_SCORE)
	)
	if(!Q.warn_execute())
		qdel(Q)
		return FALSE
	qdel(Q)
	var/datum/award/score/highscore/tetris/S = SSachievements.scores[/datum/award/score/highscore/tetris]
	if(S)
		S.high_scores = list()
	for(var/key in GLOB.player_details)
		var/datum/player_details/PD = GLOB.player_details[key]
		if(!PD?.achievements)
			continue
		PD.achievements.data[/datum/award/score/highscore/tetris] = 0
		PD.achievements.original_cached_data[/datum/award/score/highscore/tetris] = 0
	return TRUE

/datum/controller/subsystem/tetris_weekly_rewards/proc/advance_next_reset()
	next_reset_day = next_monday_day()
	save_state()

/datum/controller/subsystem/tetris_weekly_rewards/proc/current_calendar_day()
	var/list/parts = splittext(time2text(world.timeofday, "YYYY-MM-DD"), "-")
	if(length(parts) != 3)
		return 0
	var/year = text2num(parts[1])
	var/month = text2num(parts[2])
	var/day = text2num(parts[3])
	if(!year || !month || !day)
		return 0
	year -= (month <= 2)
	var/era = floor(year / 400)
	var/yoe = year - era * 400
	var/doy = floor((153 * (month + (month > 2 ? -3 : 9)) + 2) / 5) + day - 1
	var/doe = yoe * 365 + floor(yoe / 4) - floor(yoe / 100) + doy
	return era * 146097 + doe - 719468

/datum/controller/subsystem/tetris_weekly_rewards/proc/next_monday_day()
	var/current_day = current_calendar_day()
	if(!current_day)
		return 0
	var/weekday
	switch(time2text(world.timeofday, "DDD"))
		if("Mon")
			weekday = 1
		if("Tue")
			weekday = 2
		if("Wed")
			weekday = 3
		if("Thu")
			weekday = 4
		if("Fri")
			weekday = 5
		if("Sat")
			weekday = 6
		if("Sun")
			weekday = 7
		else
			weekday = 1
	var/days_until_monday = (8 - weekday) % 7
	if(!days_until_monday)
		days_until_monday = 7
	return current_day + days_until_monday

#undef TETRIS_WEEKLY_REWARD_INTERVAL
#undef TETRIS_WEEKLY_REWARD_CHECK_INTERVAL
#undef TETRIS_WEEKLY_REWARD_STATE_FILE
#undef TETRIS_WEEKLY_REWARD_PROGRESS_FILE
