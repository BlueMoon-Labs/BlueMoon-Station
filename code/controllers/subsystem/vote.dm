#define VOTE_COOLDOWN 10

/// Keep sanitized custom text as plain data; encode only when rendering HTML.
/proc/normalize_custom_vote_text(text)
	return html_decode(sanitize(text || ""))

SUBSYSTEM_DEF(vote)
	name = "Vote"
	wait = 10

	flags = SS_KEEP_TIMING|SS_NO_INIT

	runlevels = RUNLEVEL_LOBBY | RUNLEVELS_DEFAULT

	var/initiator = null
	var/started_time = null
	var/end_time = 0
	var/mode = null
	var/vote_system = PLURALITY_VOTING
	var/question = null
	var/list/choices = list()
	/// List of choice = object for statclick objects for statpanel voting
	/// statclick rework? 2: list("name"="id")
	var/list/choice_statclicks = list()
	var/list/scores = list()
	var/list/choice_descs = list() // optional descriptions
	var/list/voted = list()
	var/list/voting = list()
	var/list/saved = list()
	var/list/generated_actions = list()
	var/roundtype_prime_runoff_ballot = FALSE
	var/roundtype_hard_team_runoff_ballot = FALSE
	// Флаг для второго тура Хард/Тим-База: переживает reset() внутри initiate_vote().
	var/roundtype_hard_team_runoff_pending = FALSE
	// BLUEMOON MAP VOTE RUNOFF ADD
	var/map_runoff_active = FALSE
	var/map_runoff_initiated = FALSE

	var/setting_up_custom = FALSE
	var/custom_question = ""
	var/custom_vote_type = PLURALITY_VOTING
	var/list/custom_options = list()
	var/custom_display_flags = SHOW_RESULTS|SHOW_VOTES|SHOW_WINNER|SHOW_ABSTENTION

	var/display_votes = SHOW_RESULTS|SHOW_VOTES|SHOW_WINNER|SHOW_ABSTENTION //CIT CHANGE - adds obfuscated/admin-only votes

	var/list/stored_gamemode_votes = list() //Basically the last voted gamemode is stored here for end-of-round use.

	var/list/stored_modetier_results = list() // The aggregated tier list of the modes available in secret.

	// BLUEMOON ADD START - перевод режимов
	var/static/list/ru_votemodes = list(
	"restart" = "за рестарт сервера",
	"map" = "за выбор карты",
	"gamemode" = "за выбор режима игры",
	"transfer" = "за окончание раунда",
	"roundtype" = "за выбор режима игры",
	"custom" = "" // за упокой
	)
	// BLUEMOON ADD END

	// BLUEMOON ADD START - палитра цветов для столбиков результатов
	var/static/list/vote_bar_colors = list(
		list(255, 95, 95),
		list(95, 196, 255),
		list(95, 255, 138),
		list(255, 196, 95),
		list(196, 95, 255),
		list(95, 255, 240),
		list(255, 95, 196),
		list(232, 255, 95)
	)
	// BLUEMOON ADD END
	var/ballot_id = 0

/datum/controller/subsystem/vote/fire()	//called by master_controller
	if(mode)
//BLUEMOON ADD START
		// Prime-time Extended → Dynamic (Light) runoff must not hit this branch: while timeLeft is in the
		// penalty window, result() would run every SS tick, often with no winner, then reset() wipes the
		// runoff and players get a fresh Dynamic (Random) vs Extended vote (looks like recursion).
		if(mode == "roundtype" && !roundtype_prime_runoff_ballot && !roundtype_hard_team_runoff_ballot && SSticker.timeLeft - ROUNDTYPE_VOTE_END_PENALTY <= 0)
			result()
			if(!mode)
				reset()
//BLUEMOON ADD END
		else if(end_time < world.time) //BLUEMOON CHANGES
			result()
			SSpersistence.SaveSavedVotes()
			if(end_time < world.time) // result() can change this
				reset()

/datum/controller/subsystem/vote/proc/reset()
	initiator = null
	end_time = 0
	mode = null
	question = null
	choices.Cut()
	choice_descs.Cut()
	voted.Cut()
	voting.Cut()
	scores.Cut()
	choice_statclicks = list()
	display_votes = initial(display_votes) //CIT CHANGE - obfuscated votes
	_clear_custom_setup()
	remove_action_buttons()
	roundtype_prime_runoff_ballot = FALSE
	roundtype_hard_team_runoff_ballot = FALSE
	map_runoff_active = FALSE
	map_runoff_initiated = FALSE

/datum/controller/subsystem/vote/proc/_clear_custom_setup()
	setting_up_custom = FALSE
	custom_question = ""
	custom_vote_type = PLURALITY_VOTING
	custom_options = list()
	custom_display_flags = SHOW_RESULTS|SHOW_VOTES|SHOW_WINNER|SHOW_ABSTENTION

/datum/controller/subsystem/vote/proc/get_result()
	//get the highest number of votes
	var/greatest_votes = 0
	var/total_votes = 0
//BLUEMOON ADD START - голоса за некоторые режимы (лёгкий динамик и экста vs средний/хард динамик) должны считаться вместе.
	var/light_roundtype_votes = 0
	var/heavy_roundtype_votes = 0
	var/group_roundtype_choices = should_group_roundtype_choices()
//BLUEMOON ADD END
	for(var/option in choices)
		var/votes = get_effective_votes(option)
		total_votes += votes
//BLUEMOON ADD START - голоса за некоторые режимы (лёгкий динамик и экста vs средний/хард динамик) должны считаться вместе.
		if(group_roundtype_choices)
			if(option == ROUNDTYPE_EXTENDED || option == ROUNDTYPE_DYNAMIC_LIGHT)
				light_roundtype_votes += votes
			if(option == ROUNDTYPE_DYNAMIC_MEDIUM || option == ROUNDTYPE_DYNAMIC_HARD || option == ROUNDTYPE_DYNAMIC_TEAMBASED || option == ROUNDTYPE_DYNAMIC)
				heavy_roundtype_votes += votes
//BLUEMOON ADD END
		if(votes > greatest_votes)
			greatest_votes = votes
//BLUEMOON ADD START - пропуск лёгких вариантов, если у них голосов меньше, чем у тяжёлых (и наоборот)
//Повторный ролл вариантов нужен, чтобы голоса за вариации успели сформироваться
	if(group_roundtype_choices)
		var/second_round_votes = 0 //голоса между вариациями
		for(var/option in choices)
			var/votes = get_effective_votes(option)
			if(light_roundtype_votes <= heavy_roundtype_votes)
				if(option == ROUNDTYPE_EXTENDED || option == ROUNDTYPE_DYNAMIC_LIGHT)
					continue
				if(votes > second_round_votes)
					greatest_votes = votes
				second_round_votes += votes
			else
				if(option == ROUNDTYPE_DYNAMIC || option == ROUNDTYPE_DYNAMIC_MEDIUM || option == ROUNDTYPE_DYNAMIC_HARD || option == ROUNDTYPE_DYNAMIC_TEAMBASED)
					continue
				if(votes > second_round_votes)
					greatest_votes = votes
				second_round_votes += votes
//BLUEMOON ADD END
	//default-vote for everyone who didn't vote
	if(!CONFIG_GET(flag/default_no_vote) && choices.len)
		var/list/non_voters = GLOB.directory.Copy()
		non_voters -= voted
		var/require_ready = mode == "gamemode" && CONFIG_GET(flag/must_be_readied_to_vote_gamemode)
		for (var/non_voter_ckey in non_voters)
			var/client/C = non_voters[non_voter_ckey]
			var/mob/dead/new_player/lobby_player = C?.mob
			if (!C || C.is_afk() || (require_ready && istype(lobby_player) && lobby_player.ready != PLAYER_READY_TO_PLAY))
				non_voters -= non_voter_ckey
		if(non_voters.len > 0)
			if(mode == "restart")
				choices["Continue Playing"] += non_voters.len
				if(choices["Continue Playing"] >= greatest_votes)
					greatest_votes = choices["Continue Playing"]
			else if(mode == "gamemode")
				if(GLOB.master_mode in choices)
					choices[GLOB.master_mode] += non_voters.len
					if(choices[GLOB.master_mode] >= greatest_votes)
						greatest_votes = choices[GLOB.master_mode]
	//get all options with that many votes and return them in a list
	. = list()
	if(greatest_votes)
		for(var/option in choices)
//BLUEMOON ADD START - костыль, чтобы лёгкие варианты не побеждали при меньшем суммарном пуле (и наоборот)
			if(group_roundtype_choices)
				if(light_roundtype_votes <= heavy_roundtype_votes)
					if(option == ROUNDTYPE_EXTENDED || option == ROUNDTYPE_DYNAMIC_LIGHT)
						continue
				else
					if(option == ROUNDTYPE_DYNAMIC || option == ROUNDTYPE_DYNAMIC_MEDIUM || option == ROUNDTYPE_DYNAMIC_HARD || option == ROUNDTYPE_DYNAMIC_TEAMBASED)
						continue
//BLUEMOON ADD END
			if(get_effective_votes(option) == greatest_votes)
				. += option
	return .

/datum/controller/subsystem/vote/proc/get_effective_votes(option)
	var/votes = choices[option]
	if(mode == "roundtype" && option == ROUNDTYPE_DYNAMIC_LIGHT)
		votes *= CONFIG_GET(number/dynamic_light_vote_multiplier)
	if(mode == "map")
		var/datum/map_config/MC = config.maplist[option]
		if(MC && MC.voteweight > 0)
			votes *= MC.voteweight
	return votes

/datum/controller/subsystem/vote/proc/calculate_condorcet_votes(var/blackbox_text)
	var/list/d[][] = new/list(choices.len,choices.len) // the basic vote matrix, how many times a beats b
	for(var/ckey in voted)
		var/list/this_vote = voted[ckey]
		if(islist(this_vote))
			for(var/a in 1 to choices.len)
				for(var/b in a+1 to choices.len)
					var/a_rank = this_vote.Find(a)
					var/b_rank = this_vote.Find(b)
					a_rank = a_rank ? a_rank : choices.len+1
					b_rank = b_rank ? b_rank : choices.len+1
					if(a_rank<b_rank)
						d[a][b]++
					else if(b_rank<a_rank)
						d[b][a]++
					//if equal, do nothing
	var/list/p[][] = new/list(choices.len,choices.len) //matrix of shortest path from a to b
	for(var/i in 1 to choices.len)
		for(var/j in 1 to choices.len)
			if(i != j)
				var/pref_number = d[i][j]
				var/opposite_pref = d[j][i]
				if(pref_number>opposite_pref)
					p[i][j] = d[i][j]
				else
					p[i][j] = 0
	for(var/i in 1 to choices.len)
		for(var/j in 1 to choices.len)
			if(i != j)
				for(var/k in 1 to choices.len) // YEAH O(n^3) !!
					if(i != k && j != k)
						p[j][k] = max(p[j][k],min(p[j][i], p[i][k]))
	//one last pass, now that we've done the math
	for(var/i in 1 to choices.len)
		for(var/j in 1 to choices.len)
			if(i != j)
				SSblackbox.record_feedback("nested tally","voting",p[i][j],list(blackbox_text,"Shortest Paths",choices[i],choices[j]))
				if(p[i][j] >= p[j][i])
					choices[choices[i]]++ // higher shortest path = better candidate, so we add to choices here
					// choices[choices[i]] is the schulze ranking, here, rather than raw vote numbers

/datum/controller/subsystem/vote/proc/calculate_highest_median(var/blackbox_text)
	// https://en.wikipedia.org/wiki/Highest_median_voting_rules
	var/list/scores_by_choice = list()
	for(var/choice in choices)
		scores_by_choice += "[choice]"
		scores_by_choice["[choice]"] = list()
	for(var/ckey in voted)
		var/list/this_vote = voted[ckey]
		var/list/pretty_vote = list()
		for(var/choice in choices)
			if(("[choice]" in this_vote) && ("[choice]" in scores_by_choice))
				sorted_insert(scores_by_choice["[choice]"],this_vote["[choice]"],GLOBAL_PROC_REF(cmp_numeric_asc))
				// START BALLOT GATHERING
				pretty_vote += "[choice]"
				if(this_vote["[choice]"] in GLOB.vote_score_options)
					pretty_vote["[choice]"] = GLOB.vote_score_options[this_vote["[choice]"]]
		SSblackbox.record_feedback("associative","voting_ballots",1,pretty_vote)
		// END BALLOT GATHERING
	for(var/score_name in scores_by_choice)
		var/list/score = scores_by_choice[score_name]
		if(!score.len)
			choices[score_name] = 0
		else
			var/median = score[max(1,round(score.len/2))]
			var/p = 0 // proponents (those with higher than median)
			var/q = 0 // opponents (lower than median)
			var/list/this_score_list = scores_by_choice[score_name]
			for(var/indiv_score in score)
				SSblackbox.record_feedback("nested tally","voting",1,list(blackbox_text,"Scores",score_name,GLOB.vote_score_options[indiv_score]))
				if(indiv_score < median) // this is possible to do in O(logn) but n is never more than 200 so this is fine
					q += 1
				else if(indiv_score > median)
					p += 1
			p /= this_score_list.len
			q /= this_score_list.len
			choices[score_name] = median + (((p - q) / (1 - p - q)) * 0.5) // usual judgement
			// choices[score_name] = median + p - q // typical judgement
			// choices[score_name] = median + (((p - q) / (p + q)) * 0.5) // central judgement

/datum/controller/subsystem/vote/proc/calculate_scores(var/blackbox_text)
	for(var/choice in choices)
		scores += "[choice]"
		scores["[choice]"] = 0
	for(var/ckey in voted)
		var/list/this_vote = voted[ckey]
		for(var/choice in this_vote)
			scores["[choice]"] += this_vote["[choice]"]
	var/min_score = 100
	var/max_score = -100
	for(var/score_name in scores) // normalize the scores from 0-1
		max_score=max(max_score,scores[score_name])
		min_score=min(min_score,scores[score_name])
	for(var/score_name in scores)
		if(max_score == min_score)
			scores[score_name] = 1
		else
			scores[score_name] = (scores[score_name]-min_score)/(max_score-min_score)
		SSblackbox.record_feedback("nested tally","voting",scores[score_name],list(blackbox_text,"Total scores",score_name))

/datum/controller/subsystem/vote/proc/get_runoff_results()
	var/list/eliminated = list()
	var/list/totals = choices.Copy()
	for(var/runoff_round in 1 to choices.len)
		for(var/option in totals)
			totals[option] = 0
		var/active_ballots = 0
		for(var/ckey in voted)
			for(var/rank in voted[ckey])
				if(rank in eliminated)
					continue
				totals[choices[rank]]++
				active_ballots++
				break
		if(!active_ballots)
			break
		if(runoff_round == 1)
			for(var/option in choices)
				choices[option] = totals[option]
		var/least_votes = INFINITY
		var/least_rank
		for(var/rank in 1 to choices.len)
			if(rank in eliminated)
				continue
			var/option = choices[rank]
			if(totals[option] > active_ballots / 2)
				return list(option)
			if(totals[option] < least_votes)
				least_votes = totals[option]
				least_rank = rank
		eliminated += least_rank
	return list()

/datum/controller/subsystem/vote/proc/announce_result()
	if((mode == "gamemode" || mode == "dynamic" || mode == "roundtype") && CONFIG_GET(flag/must_be_readied_to_vote_gamemode))
		for(var/mob/dead/new_player/player in GLOB.player_list)
			if(player.ckey && player.ready != PLAYER_READY_TO_PLAY)
				remove_vote(player.ckey)
	var/vote_title_text
	var/text
	if(question)
		vote_title_text = "[question]"
	else
		vote_title_text = "[capitalize(mode)] Vote"
	if(vote_system == SCHULZE_VOTING)
		calculate_condorcet_votes(vote_title_text)
	if(vote_system == SCORE_VOTING)
		calculate_scores(vote_title_text)
	if(vote_system == HIGHEST_MEDIAN_VOTING)
		calculate_highest_median(vote_title_text) // nothing uses this at the moment
	var/list/winners = vote_system == INSTANT_RUNOFF_VOTING ? get_runoff_results() : get_result()
	var/was_roundtype_vote = mode == "roundtype" || mode == "dynamic"
	text += "Результаты [mode == "custom" ? "кастомного " : ""]голосования[mode != "custom" ? " [ru_votemodes[mode]]" : ""]: \n" // BLUEMOON EDIT
	if(question)
		text += "\n<b>[html_encode(question)]</b>\n"
	if(winners.len > 0)
		if(was_roundtype_vote)
			stored_gamemode_votes = list()
		if(display_votes & SHOW_RESULTS)
			if(vote_system == SCHULZE_VOTING)
				text += "\nIt should be noted that this is not a raw tally of votes (impossible in ranked choice) but the score determined by the schulze method of voting, so the numbers will look weird!"
			if(vote_system == HIGHEST_MEDIAN_VOTING)
				text += "\nThis is the highest median score plus the tiebreaker!"
		// BLUEMOON EDIT START - отрисовка результатов голосования
		var/total_votes = 0
		for(var/i = 1, i <= choices.len, i++)
			var/votes_amount = get_effective_votes(choices[i])
			if(!votes_amount)
				votes_amount = 0
			if(was_roundtype_vote)
				stored_gamemode_votes[choices[i]] = votes_amount
			total_votes += votes_amount
		if(display_votes & SHOW_RESULTS)
			text += "<div class='vote-results-header'><span class='vote-results-title'>Итоги голосования</span><span class='vote-total'>всего: <b>[total_votes]</b></span></div>"
		for(var/i = 1, i <= choices.len, i++)
			var/is_winner = winners.Find(choices[i]) > 0
			text += "<div class='vote-row[is_winner ? " is-winner" : ""]'>"
			if(display_votes & SHOW_RESULTS)
				var/list/bar_color = vote_bar_colors[((i - 1) % vote_bar_colors.len) + 1]
				var/hex_color = rgb(bar_color[1], bar_color[2], bar_color[3])
				var/votes_amount = get_effective_votes(choices[i])
				var/percent = total_votes > 0 ? round((votes_amount / total_votes) * 100, 1) : 0
				text += "<span class='vote-dot' style='background: [hex_color]; box-shadow: 0 0 3px 1px rgba([bar_color[1]], [bar_color[2]], [bar_color[3]], 0.3);'></span>"
				text += "<span class='vote-name'>[html_encode(choices[i])]</span>"
				text += "<div class='vote-bar-track'><div class='vote-bar' style='width: [percent]%; animation-delay: [max(0, i - 1) * 0.12]s; background: linear-gradient(90deg, rgba([bar_color[1]], [bar_color[2]], [bar_color[3]], 0.6), [hex_color] 70%); box-shadow: 0 0 2px 1px rgba([bar_color[1]], [bar_color[2]], [bar_color[3]], 0.2);'></div></div>"
				text += "<span class='vote-percent'>[percent]%</span>"
				text += "<span class='vote-count'>[votes_amount]</span>"
			else
				text += "<span class='vote-name'>[html_encode(choices[i])]</span>"
				text += "<span class='vote-count'>???</span>"
			text += "</div>"
		// BLUEMOON EDIT END
		if(mode != "custom")
			if(winners.len > 1 && display_votes & SHOW_WINNER) //CIT CHANGE - adds obfuscated votes
				text = "\n<b>ничья между...</b>"
				for(var/option in winners)
					text += "\n\t[html_encode(option)]"
			. = pick(winners)
			text += "Победитель голосования: <b>[display_votes & SHOW_WINNER ? html_encode(.) : "???"]</b>\n" //CIT CHANGE - adds obfuscated votes
		if(display_votes & SHOW_ABSTENTION)
			text += "\nВоздержались: <b>[GLOB.clients.len-voted.len]</b>"
	else if(vote_system == SCORE_VOTING)
		for(var/score_name in scores)
			var/score = scores[score_name]
			if(!score)
				score = 0
			if(was_roundtype_vote)
				stored_gamemode_votes[score_name] = score
			text = "\n<b>[html_encode(score_name)]:</b> [display_votes & SHOW_RESULTS ? score : "???"]"
			. = 1
	else
		text += "<b>\nГолосование не удалось – голосов не было!</b>"
	log_vote(text)
	remove_action_buttons()
	SEND_SOUND(world, sound('sound/misc/notice2.ogg'))
	to_chat(world, vote_block(text))
	switch(vote_system)
		if(APPROVAL_VOTING,PLURALITY_VOTING)
			for(var/i=1,i<=choices.len,i++)
				SSblackbox.record_feedback("nested tally","voting",choices[choices[i]],list(vote_title_text,choices[i]))
		if(SCHULZE_VOTING,INSTANT_RUNOFF_VOTING)
			for(var/i=1,i<=voted.len,i++)
				var/list/myvote = voted[voted[i]]
				if(islist(myvote))
					for(var/j=1,j<=myvote.len,j++)
						SSblackbox.record_feedback("nested tally","voting",1,list(vote_title_text,"[j]\th",choices[myvote[j]]))
	if(!(display_votes & SHOW_RESULTS)) //CIT CHANGE - adds obfuscated votes. this messages admins with the vote's true results
		var/admintext = "Obfuscated results"
		if(vote_system != SCORE_VOTING)
			if(vote_system == SCHULZE_VOTING)
				admintext += "\nIt should be noted that this is not a raw tally of votes (impossible in ranked choice) but the score determined by the schulze method of voting, so the numbers will look weird!"
			else if(vote_system == HIGHEST_MEDIAN_VOTING)
				admintext += "\nIt should be noted that this is not a raw tally of votes but the number of runoffs done by majority judgement!"
			for(var/i=1,i<=choices.len,i++)
				var/votes = get_effective_votes(choices[i])
				admintext += "\n<b>[html_encode(choices[i])]:</b> [votes ? votes : "0"]" //This is raw data, but the raw data is null by default. If ya don't compensate for it, then it'll look weird!
		else
			for(var/i=1,i<=scores.len,i++)
				var/score = scores[scores[i]]
				admintext += "\n<b>[html_encode(scores[i])]:</b> [score ? score : "0"]"
		message_admins(admintext)
	return .

/datum/controller/subsystem/vote/proc/result()
	. = announce_result()
	var/restart = 0
	if(.)
		switch(mode)
			if("roundtype")
				if(SSticker.current_state > GAME_STATE_PREGAME)
					return message_admins("A vote has tried to change the gamemode, but the game has already started. Aborting.")

				if(roundtype_prime_runoff_ballot)
					var/winner_pick = .
					roundtype_prime_runoff_ballot = FALSE
					if(winner_pick != ROUNDTYPE_EXTENDED && winner_pick != ROUNDTYPE_DYNAMIC_LIGHT)
						winner_pick = pick_dynamic_type_by_chaos(GLOB.player_list, allow_light = TRUE)
						SSpersistence.RecordDynamicType(winner_pick)
						GLOB.round_type = winner_pick
						GLOB.master_mode = winner_pick
					else
						SSpersistence.RecordDynamicType(winner_pick)
						GLOB.round_type = winner_pick
						GLOB.master_mode = winner_pick
					reset()
					return .

				if(roundtype_hard_team_runoff_ballot)
					var/runoff_winner = .
					roundtype_hard_team_runoff_ballot = FALSE
					var/winner_pick = resolve_hard_team_runoff_winner(runoff_winner)
					log_vote("Roundtype runoff (Hard vs TeamBased) завершён: победил [runoff_winner], следующий режим [winner_pick].")
					SSpersistence.RecordDynamicType(winner_pick)
					GLOB.round_type = winner_pick
					GLOB.master_mode = winner_pick
					reset()
					return .

				if(use_dynamic_light_roundtype_vote_window() && . == ROUNDTYPE_EXTENDED)
					var/runoff_vote_ds = prepare_prime_roundtype_runoff_lobby_time()
					var/prior_initiator = initiator
					log_vote("Prime-time roundtype runoff: второй тур Extended vs Dynamic (Light). До конца — [DisplayTimeText(runoff_vote_ds)].")
					if(initiate_vote("roundtype", prior_initiator ? prior_initiator : "server", \
							display = SHOW_RESULTS|SHOW_WINNER, votesystem = PLURALITY_VOTING, forced = TRUE, \
							vote_time = runoff_vote_ds, roundtype_runoff_second_ballot = TRUE, replacing_active_vote = TRUE))
						return .
					message_admins("Roundtype runoff (Extended vs Dynamic Light) failed to start (cooldown or guard); finalizing Extended for this round.")
					. = ROUNDTYPE_EXTENDED
					SSpersistence.RecordDynamicType(.)
					GLOB.round_type = .
					GLOB.master_mode = .
					reset()
					return .

// BLUEMOON ADD: второй тур Хард-Динамик vs Тим-База
				if(should_run_hard_team_runoff(.))
					var/runoff_vote_ds = prepare_prime_roundtype_runoff_lobby_time()
					log_vote("Roundtype runoff: второй тур Хард-Динамик vs Тим-База. Онлайн: [get_total_player_count()]. До конца — [DisplayTimeText(runoff_vote_ds)].")
					roundtype_hard_team_runoff_pending = TRUE
					// Инициатор — сервер: кулдаун первого голосования не должен блокировать автоматический второй тур.
					if(initiate_vote("roundtype", "server", display = SHOW_RESULTS|SHOW_WINNER, votesystem = PLURALITY_VOTING, forced = TRUE, vote_time = runoff_vote_ds, replacing_active_vote = TRUE))
						return .
					roundtype_hard_team_runoff_pending = FALSE
					// Второй тур не запустился — не даём pick_dynamic_type_by_chaos() выбрать Тим-Базу/Хард в обход правила.
					message_admins("Roundtype runoff (Hard vs TeamBased) failed to start; forcing [ROUNDTYPE_DYNAMIC_MEDIUM] for this round.")
					roundtype_hard_team_runoff_ballot = FALSE
					SSpersistence.RecordDynamicType(ROUNDTYPE_DYNAMIC_MEDIUM)
					GLOB.round_type = ROUNDTYPE_DYNAMIC_MEDIUM
					GLOB.master_mode = ROUNDTYPE_DYNAMIC_MEDIUM
					reset()
					return .

				. = normalize_roundtype_vote_result(.)
				if(. != ROUNDTYPE_EXTENDED && . != ROUNDTYPE_DYNAMIC_LIGHT)
					. = pick_dynamic_type_by_chaos(GLOB.player_list, allow_light = !use_dynamic_light_roundtype_vote_window())
					SSpersistence.RecordDynamicType(.)
					GLOB.round_type = .
					GLOB.master_mode = .
				else
					SSpersistence.RecordDynamicType(.)
					GLOB.round_type = .
					GLOB.master_mode = .
				reset()

			if("restart")
				if(. == "Restart Round")
					restart = 1

			if("map")
				// BLUEMOON ADD START - перезагрузка сервера с ротацией карты в случае краша прошлого раунда
				if(. == "Не менять карту") // Вариант доступен только если воут выскочил в результате краша
					message_admins("Смена карты была отменена игроками.")
					log_admin("Смена карты была отменена игроками.")
					if(SSticker.mapvote_restarter_in_progress)
						to_chat(world, span_boldannounce("Смена карты была отменена игроками."))
						SSticker.mapvote_restarter_in_progress = FALSE
						SSpersistence.RecordGracefulEnding()
						SSticker.start_immediately = FALSE
						SSticker.SetTimeLeft(2400)
					return .

				// Map runoff logic: if first vote picked boxstation_variants_rand and players > 100, do second vote including syndicatestation
				var/syn_players_req = 100
				var/datum/map_config/syn_check = config.maplist["syndicatestation"] || config.maplist["Syndicate Station"]
				if(syn_check && syn_check.config_min_users > 0)
					syn_players_req = syn_check.config_min_users
				if(!map_runoff_initiated && ( . == "boxstation_variants_rand" || . == "Box Stations" ) && GLOB.clients.len >= syn_players_req)
					map_runoff_active = TRUE
					map_runoff_initiated = TRUE
					message_admins("Map vote runoff triggered: boxstation variants won first round with >= [syn_players_req] players, starting second round including syndicatestation.")
					log_admin("Map vote runoff triggered for boxstation variants with syndicatestation option.")
					SSvote.initiate_vote("map", "server", display = SHOW_RESULTS|SHOW_WINNER, votesystem = vote_system, forced = TRUE)
					return .

				var/datum/map_config/VM = config.maplist[.]
				message_admins("The map has been voted for and will change to: [VM.map_name]")
				log_admin("The map has been voted for and will change to: [VM.map_name]")
				var/map_changed = SSmapping.changemap(config.maplist[.])
				if(map_changed)
					to_chat(world, span_boldannounce("Голосование за карту избрало [SSmapping.next_map_config.map_name] на следующий раунд!"))
					if(SSticker.mapvote_restarter_in_progress)
						SSticker.Reboot("Была запрошена ротация карт ввиду неблагополучного окончания предыдущего раунда.", null, 10)
				else
					// Если changemap выдаст null/FALSE, при этом не перекинув нас на default карту, то продолжаем текущий раунд после раундэнда.
					// Зачем? Чтобы не уйти в цикл повторов попыток загрузки некорректной карты + попытки загрузки некорректной default мапы.
					// Вместо этого дадим игрокам голосование за новую карту. Это гарантирует, что без админов они не застрянут в лимбо.
					message_admins("Map change failed; automatic restart canceled.")
					log_admin("Map change failed; automatic restart canceled.")
					if(SSticker.mapvote_restarter_in_progress)
						SSticker.mapvote_restarter_in_progress = FALSE
						SSpersistence.RecordGracefulEnding()
						SSticker.start_immediately = FALSE
						SSticker.SetTimeLeft(240 SECONDS)
						// Вообще, по-хорошему, исключать бы из воута карту, которая дала нам FALSE в чейнджмап, но это слишком утяжелит код. Этого будет достаточно
						SSvote.initiate_vote("map", "server", display = SHOW_RESULTS|SHOW_WINNER, votesystem = APPROVAL_VOTING, forced = TRUE)
				// BLUEMOON ADD END
			if("transfer") // austation begin -- Crew autotransfer vote
				if(. == VOTE_TRANSFER)
					SSshuttle.autoEnd()
					var/obj/machinery/computer/communications/C = locate() in GLOB.machines
					if(C)
						C.post_status("shuttle") // austation end
	// BLUEMOON ADD START - воут на карту без голосов; roundtype без голосов (иначе SSvote/fire зацикливает result)
	else if (mode == "map")
		message_admins("Голосование за карту провалилось из-за отсутствия голосов.")
		log_admin("Голосование за карту провалилось из-за отсутствия голосов.")
		if(SSticker.mapvote_restarter_in_progress)
			to_chat(world, span_boldannounce("Перезагрузка отменена в связи с отсутствием голосов. Очередное поражение демократии..."))
			SSticker.mapvote_restarter_in_progress = FALSE
			SSpersistence.RecordGracefulEnding()
			SSticker.start_immediately = FALSE
			SSticker.SetTimeLeft(2400)
	else if(mode == "roundtype")
		// SSvote/fire repeatedly calls result() while timeLeft <= ROUNDTYPE_VOTE_END_PENALTY; without a winner, we never reset and spam announce_result().
		if(SSticker.current_state > GAME_STATE_PREGAME)
			reset()
			return .
		// Второй тур Хард/Тим-База без голосов всё равно должен дать Медиум-Динамик.
		if(roundtype_hard_team_runoff_ballot)
			roundtype_hard_team_runoff_ballot = FALSE
			SSpersistence.RecordDynamicType(ROUNDTYPE_DYNAMIC_MEDIUM)
			GLOB.round_type = ROUNDTYPE_DYNAMIC_MEDIUM
			GLOB.master_mode = ROUNDTYPE_DYNAMIC_MEDIUM
			log_vote("Roundtype runoff (Hard vs TeamBased) без голосов: принудительно [ROUNDTYPE_DYNAMIC_MEDIUM].")
			message_admins("Roundtype runoff (Hard vs TeamBased) had no valid votes; forcing [ROUNDTYPE_DYNAMIC_MEDIUM].")
			reset()
			return .
		var/fallback = pick_roundtype_without_votes()
		SSpersistence.RecordDynamicType(fallback)
		GLOB.round_type = fallback
		GLOB.master_mode = fallback
		log_vote("Голосование за режим игры без голосов: назначен запасной режим [fallback].")
		message_admins("Roundtype vote had no valid votes; fallback mode: [fallback]")
		reset()
	// BLUEMOON ADD END
	if(restart)
		var/active_admins = 0
		for(var/client/C in GLOB.admins)
			if(!C.is_afk() && check_rights_for(C, R_SERVER))
				active_admins = 1
				break
		if(!active_admins)
			SSticker.Reboot("Restart vote successful.", "restart vote")
		else
			to_chat(world, span_boldannounce("Notice: голосование за рестарт не перезапустит сервер автоматически ввиду активных администраторов на сервере."))
			message_admins("A restart vote has passed, but there are active admins on with +server, so it has been canceled. If you wish, you may restart the server.")

	return .

/datum/controller/subsystem/vote/proc/can_edit_ballot(client/voter, expected_ballot_id)
	return voter?.ckey && voter.mob && ballot_id == expected_ballot_id && get_time_remaining() > 0

/datum/controller/subsystem/vote/proc/submit_vote(client/voter, expected_ballot_id, vote, score)
	if(!can_edit_ballot(voter, expected_ballot_id))
		return FALSE
	if(CONFIG_GET(flag/no_dead_vote) && voter.mob.stat == DEAD && !voter.holder)
		return FALSE
	if(!IS_FINITE(vote) || !ISINTEGER(vote) || !ISINRANGE(vote, 1, choices.len))
		return FALSE

	var/ckey = voter.ckey
	var/option = choices[vote]
	var/power = 1
	if(use_vote_power && (vote_system == PLURALITY_VOTING || vote_system == APPROVAL_VOTING))
		if(isnull(users_vote_power[ckey]))
			users_vote_power[ckey] = get_vote_power_by_role(voter)
		power = users_vote_power[ckey]

	switch(vote_system)
		if(PLURALITY_VOTING)
			var/old_vote = voted[ckey]
			if(old_vote == vote)
				return FALSE
			if(old_vote)
				choices[choices[old_vote]] -= power
			voted[ckey] = vote
			choices[option] += power
		if(APPROVAL_VOTING)
			var/list/approved = voted[ckey]
			if(!approved)
				approved = list()
				voted[ckey] = approved
			if(vote in approved)
				approved -= vote
				choices[option] -= power
				if(!length(approved))
					voted -= ckey
			else
				approved += vote
				choices[option] += power
		if(SCHULZE_VOTING, INSTANT_RUNOFF_VOTING)
			var/list/ranked = voted[ckey]
			if(!ranked)
				ranked = list()
				voted[ckey] = ranked
			if(vote in ranked)
				ranked -= vote
				if(!length(ranked))
					voted -= ckey
			else
				ranked += vote
			saved -= ckey
		if(SCORE_VOTING, HIGHEST_MEDIAN_VOTING)
			if(!IS_FINITE(score) || !ISINTEGER(score) || !ISINRANGE(score, 1, length(GLOB.vote_score_options)))
				return FALSE
			var/list/ratings = voted[ckey]
			if(!ratings)
				ratings = list()
				voted[ckey] = ratings
			ratings[option] = score
			saved -= ckey
		else
			return FALSE
	return TRUE

/datum/controller/subsystem/vote/proc/remove_vote(ckey)
	if(!(ckey in voted))
		return FALSE
	var/power = use_vote_power ? users_vote_power[ckey] : 1
	if(isnull(power))
		power = 1
	switch(vote_system)
		if(PLURALITY_VOTING)
			choices[choices[voted[ckey]]] -= power
		if(APPROVAL_VOTING)
			for(var/choice in voted[ckey])
				choices[choices[choice]] -= power
	voted -= ckey
	saved -= ckey
	return TRUE

/datum/controller/subsystem/vote/proc/initiate_vote(vote_type, initiator_key, display = display_votes, votesystem = PLURALITY_VOTING, forced = FALSE,vote_time = -1, roundtype_runoff_second_ballot = FALSE, replacing_active_vote = FALSE)//CIT CHANGE - adds display argument to votes to allow for obfuscated votes
	if(mode && !replacing_active_vote)
		return FALSE
	if(!mode || replacing_active_vote)
		var/cooldown_left = vote_cooldown_left(initiator_key)
		if(cooldown_left)
			to_chat(usr, span_warning("Голосование недавно уже было, новое можно начать через [DisplayTimeText(cooldown_left)]."))
			return FALSE

		var/saved_custom = (vote_type == "custom") && setting_up_custom
		var/saved_custom_question = custom_question
		var/saved_custom_vote_type = custom_vote_type
		var/list/saved_custom_options = custom_options.Copy()
		var/saved_custom_display_flags = custom_display_flags
		if(vote_type == "custom")
			if(!saved_custom || !saved_custom_question || length(saved_custom_options) < 2)
				return FALSE
		if(vote_type == "roundtype" && !replacing_active_vote)
			var/roundtype_block = roundtype_vote_block_reason()
			if(roundtype_block)
				to_chat(usr, span_warning(roundtype_block))
				return FALSE
		// Не раньше проверок: отказ не должен подменять систему подсчёта идущему голосованию
		vote_system = votesystem
		SEND_SOUND(world, sound('sound/misc/notice2.ogg'))
		reset()
		display_votes = display
		roundtype_prime_runoff_ballot = roundtype_runoff_second_ballot
		roundtype_hard_team_runoff_ballot = roundtype_hard_team_runoff_pending
		roundtype_hard_team_runoff_pending = FALSE
		switch(vote_type)
			if("restart")
				choices.Add("Restart Round","Continue Playing")
			if("gamemode")
				choices.Add(config.votable_modes)
			if("map")
				var/players = GLOB.clients.len
				var/list/lastmaps = SSpersistence.saved_maps?.len ? list("[SSmapping.config.map_name]") | SSpersistence.saved_maps : list("[SSmapping.config.map_name]")
				if(SSticker.mapvote_restarter_in_progress)
					choices |= "Не менять карту"
				for(var/M in config.maplist) //This is a typeless loop due to the finnicky nature of keyed lists in this kind of context
					var/datum/map_config/targetmap = config.maplist[M]
					if(!istype(targetmap))
						continue
					/* SPLURT change */
					if(CONFIG_GET(flag/no_repeats) && targetmap.map_name == SSmapping.config.map_name)	// Second now because I did a stupid with types
						continue
					/* END SPLURT change */
					if(!targetmap.voteweight)
						continue
					if((targetmap.config_min_users && players < targetmap.config_min_users) || (targetmap.config_max_users && players > targetmap.config_max_users))
						continue
					if(targetmap.max_round_search_span && count_occurences_of_value(lastmaps, M, targetmap.max_round_search_span) >= targetmap.max_rounds_played)
						continue
					// BLUEMOON MAP RUNOFF: if this is a second round of voting for boxstation_variants_rand context,
					// allow syndicatestation to appear when players > 100
					var/syn_players_req2 = 100
					var/datum/map_config/syn_check2 = config.maplist["syndicatestation"] || config.maplist["Syndicate Station"]
					if(syn_check2 && syn_check2.config_min_users > 0)
						syn_players_req2 = syn_check2.config_min_users
					if(M == "syndicatestation" || M == "Syndicate Station")
						if(map_runoff_active && players >= syn_players_req2)
							choices |= M
						continue  // never add syndicatestation as a separate option outside of runoff
					choices |= M
				// If it's a map runoff and syndicatestation wasn't added normally but should be, ensure it's added
				var/syn_players_req3 = 100
				var/datum/map_config/syn_check3 = config.maplist["syndicatestation"] || config.maplist["Syndicate Station"]
				if(syn_check3 && syn_check3.config_min_users > 0)
					syn_players_req3 = syn_check3.config_min_users
				if(map_runoff_active && players >= syn_players_req3 && !("syndicatestation" in choices) && !("Syndicate Station" in choices))
					// check if it's valid - try both keys
					var/datum/map_config/syn = config.maplist["syndicatestation"] || config.maplist["Syndicate Station"]
					var/syn_key = config.maplist["syndicatestation"] ? "syndicatestation" : (config.maplist["Syndicate Station"] ? "Syndicate Station" : null)
					if(syn && syn_key && istype(syn) && syn.voteweight && !(syn.config_max_users && players > syn.config_max_users) && !(syn.config_min_users && players < syn.config_min_users))
						if(!(syn.max_round_search_span && count_occurences_of_value(lastmaps, syn_key, syn.max_round_search_span) >= syn.max_rounds_played))
							choices |= syn_key
				shuffle_inplace(choices)
			if("transfer") // austation begin -- Crew autotranfer vote
				choices.Add(VOTE_TRANSFER,VOTE_CONTINUE) // austation end
			if("roundtype")
				if(roundtype_hard_team_runoff_ballot)
					choices |= list(ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_DYNAMIC_TEAMBASED)
				else if(roundtype_prime_runoff_ballot)
					choices |= list(ROUNDTYPE_DYNAMIC_LIGHT, ROUNDTYPE_EXTENDED)
				else
					var/rotation_applies = update_round_rotation_eligibility()
					choices |= roundtype_ballot_choices(check_combo(), rotation_applies)
				sanitize_roundtype_vote_choices()
			if("custom")
				question = saved_custom_question
				vote_system = saved_custom_vote_type
				display_votes = saved_custom_display_flags
				for(var/opt in saved_custom_options)
					choices.Add(opt)
			else  // switch default: неизвестный тип голосования
				return FALSE
		mode = vote_type
		ballot_id++
		initiator = initiator_key ? initiator_key : "the Server" // austation -- Crew autotransfer vote
		started_time = world.time
		// BLUEMOON EDIT START - реструктурирование
		var/vp = vote_time
		if(vp == -1)
			vp = CONFIG_GET(number/vote_period)
		var/mode_text = mode == "custom" ? "кастомное голосование" : "голосование [ru_votemodes[mode]]"
		var/text = ""
		text += "<div class='vote-results-header'><span class='vote-results-title'>Голосование начато</span><span class='vote-total'>время: [DisplayTimeText(vp)]</span></div>"
		text += "<div class='vote-meta'>[capitalize(mode_text)] · инициатор: <b>[initiator == "server" ? "автоматически" : html_encode(initiator)]</b></div>"
		if(mode == "custom")
			text += "<div class='vote-question'>[html_encode(question)]</div>"
		for(var/i = 1, i <= choices.len, i++)
			var/list/bar_color = vote_bar_colors[((i - 1) % vote_bar_colors.len) + 1]
			var/hex_color = rgb(bar_color[1], bar_color[2], bar_color[3])
			text += "<div class='vote-choice'><span class='vote-dot' style='background: [hex_color]; box-shadow: 0 0 3px 1px rgba([bar_color[1]], [bar_color[2]], [bar_color[3]], 0.3);'></span>[html_encode(choices[i])]</div>"
		text += "<div class='vote-hint'>Нажмите <a href='?src=[REF(src)]'>сюда</a> чтобы проголосовать</div>"
		log_vote(text)
		to_chat(world, vote_block(text))
		// BLUEMOON EDIT END
		end_time = started_time+vp
		// generate statclick list
		choice_statclicks = list()
		for(var/i in 1 to choices.len)
			var/choice = choices[i]
			choice_statclicks[choice] = "[i]"
		//
		for(var/c in GLOB.clients)
			SEND_SOUND(c, sound('sound/misc/bloop.ogg'))
			var/client/C = c
			if(!C || !C.player_details)
				continue
			var/datum/action/vote/V = new
			if(question)
				V.name = "Vote: [question]"
			C.player_details.player_actions += V
			V.Grant(C.mob)
			generated_actions += V
			if(forced && C.mob)
				// Только асинхронно: открытие tgui делает winexists/browse_queue_flush - блокирующие
				// round-trip'ы к клиенту. Синхронный вызов из fire() тикера (роундстарт-воут) усыплял
				// SSticker навсегда, если клиент завис или дисконнектится - таймер лобби замирал
				// до рестарта МК.
				INVOKE_ASYNC(src, PROC_REF(ui_interact), C.mob) // Мяяяу
		return TRUE
	return FALSE

/datum/controller/subsystem/vote/proc/get_roundtype_rotation_group(roundtype)
	switch(roundtype)
		if(ROUNDTYPE_EXTENDED, ROUNDTYPE_DYNAMIC_LIGHT)
			return ROUNDTYPE_ROTATION_LIGHT
		if(ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_DYNAMIC_TEAMBASED)
			return ROUNDTYPE_ROTATION_HEAVY
	return null

/datum/controller/subsystem/vote/proc/check_combo()
	var/list/group_counts = list()
	var/much_to_check = ROUNDTYPE_MAX_COMBO
	for(var/roundtype in SSpersistence.saved_round_types)
		if(!istext(roundtype) || !length(roundtype))
			continue
		if(!much_to_check)
			break
		much_to_check--
		var/group = get_roundtype_rotation_group(roundtype)
		if(!group)
			continue
		group_counts[group] = (group_counts[group] || 0) + 1
		if(group_counts[group] >= ROUNDTYPE_MAX_COMBO)
			return group
	return FALSE

/// Полноценный раунд: онлайн не ниже порога и час вне ночного окна. Онлайн и час передаются явно ради тестов.
/datum/controller/subsystem/vote/proc/roundtype_rotation_applies(player_count, current_hour)
	if(player_count < CONFIG_GET(number/roundtype_rotation_min_players))
		return FALSE
	return !is_roundtype_vote_hour_in_window(
		current_hour,
		CONFIG_GET(number/roundtype_rotation_night_start_hour),
		CONFIG_GET(number/roundtype_rotation_night_end_hour)
	)

/// Засчитывается ли будущий раунд в ротацию, по онлайну и часу на момент выбора режима: голосованием или админом.
/datum/controller/subsystem/vote/proc/update_round_rotation_eligibility()
	var/player_count = get_total_player_count()
	var/current_hour = text2num(time2text(world.timeofday, "hh"))
	. = roundtype_rotation_applies(player_count, current_hour)
	if(!SSticker.HasRoundStarted())
		GLOB.round_counts_for_rotation = .
		GLOB.round_rotation_hour_ok = !is_roundtype_vote_hour_in_window(
			current_hour,
			CONFIG_GET(number/roundtype_rotation_night_start_hour),
			CONFIG_GET(number/roundtype_rotation_night_end_hour)
		)
	log_vote("Ротация режимов [. ? "применяется" : "не применяется"]: онлайн [player_count], час [current_hour], серия [check_combo() || "нет"].")

/// Идёт ли раунд в историю ротации: час проверен при выборе режима, а онлайн берётся конечный, на конец раунда.
/// player_count передаётся явно ради тестов; без него считается текущий онлайн.
/datum/controller/subsystem/vote/proc/round_counts_for_rotation_at_round_end(player_count)
	if(!GLOB.round_rotation_hour_ok)
		return FALSE
	if(isnull(player_count))
		player_count = get_total_player_count()
	return player_count >= CONFIG_GET(number/roundtype_rotation_min_players)

/datum/controller/subsystem/vote/proc/roundtype_ballot_choices(combo, rotation_applies)
	var/secondary_roundtype = use_dynamic_light_roundtype_vote_window() ? ROUNDTYPE_EXTENDED : get_roundtype_vote_secondary_choice()
	if(rotation_applies)
		if(combo == ROUNDTYPE_ROTATION_HEAVY)
			return list(secondary_roundtype)
		if(combo == ROUNDTYPE_ROTATION_LIGHT)
			return list(ROUNDTYPE_DYNAMIC)
	return list(ROUNDTYPE_DYNAMIC, secondary_roundtype)

/datum/controller/subsystem/vote/proc/pick_roundtype_without_votes()
	if(GLOB.round_counts_for_rotation)
		switch(check_combo())
			if(ROUNDTYPE_ROTATION_HEAVY)
				return get_roundtype_vote_secondary_choice()
			if(ROUNDTYPE_ROTATION_LIGHT)
				return pick_dynamic_type_by_chaos(GLOB.player_list, allow_light = FALSE)
	return pick_dynamic_type_by_chaos(GLOB.player_list, allow_light = !use_dynamic_light_roundtype_vote_window())

/datum/controller/subsystem/vote/proc/is_roundtype_vote_hour_in_window(current_hour, start_hour, end_hour)
	if(start_hour == end_hour)
		return TRUE
	if(start_hour < end_hour)
		return current_hour >= start_hour && current_hour < end_hour
	return current_hour >= start_hour || current_hour < end_hour

/datum/controller/subsystem/vote/proc/use_dynamic_light_roundtype_vote_window()
	var/current_hour = text2num(time2text(world.timeofday, "hh"))
	return is_roundtype_vote_hour_in_window(
		current_hour,
		CONFIG_GET(number/dynamic_light_roundtype_vote_start_hour),
		CONFIG_GET(number/dynamic_light_roundtype_vote_end_hour)
	)

/datum/controller/subsystem/vote/proc/get_roundtype_vote_secondary_choice()
	return use_dynamic_light_roundtype_vote_window() ? ROUNDTYPE_DYNAMIC_LIGHT : ROUNDTYPE_EXTENDED

/// Нужен ли второй тур Хард/Тим-База после выбора «Динамика».
/datum/controller/subsystem/vote/proc/should_run_hard_team_runoff(roundtype)
	if(roundtype != ROUNDTYPE_DYNAMIC && roundtype != ROUNDTYPE_DYNAMIC_HARD && roundtype != ROUNDTYPE_DYNAMIC_TEAMBASED)
		return FALSE

	if(get_total_player_count() < 30)
		return FALSE

	var/total_chaos = get_total_preferred_chaos(GLOB.player_list)
	return total_chaos >= CONFIG_GET(number/chaos_for_a_hard_dynamic)

/// Итог второго тура Хард/Тим-База: в раунд идёт именно победитель голосования.
/// Medium — только аварийный запас, если бюллетень вернул что-то неожиданное.
/datum/controller/subsystem/vote/proc/resolve_hard_team_runoff_winner(runoff_winner)
	if(runoff_winner == ROUNDTYPE_DYNAMIC_HARD || runoff_winner == ROUNDTYPE_DYNAMIC_TEAMBASED)
		return runoff_winner
	message_admins("Roundtype runoff (Hard vs TeamBased) вернул неожиданный результат [runoff_winner]; назначен [ROUNDTYPE_DYNAMIC_MEDIUM].")
	return ROUNDTYPE_DYNAMIC_MEDIUM

/datum/controller/subsystem/vote/proc/prepare_prime_roundtype_runoff_lobby_time()
	var/remaining = SSticker.GetTimeLeft() - ROUNDTYPE_VOTE_END_PENALTY
	var/min_runoff = CONFIG_GET(number/vote_period)
	var/runoff_ds = max(remaining, min_runoff)
	var/min_timeleft = runoff_ds + ROUNDTYPE_VOTE_END_PENALTY
	if(SSticker.timeLeft < min_timeleft)
		SSticker.SetTimeLeft(min_timeleft)
	return runoff_ds

/// Почему голосование за режим сейчас закрылось бы сразу после старта; null, если начать можно.
/datum/controller/subsystem/vote/proc/roundtype_vote_block_reason()
	if(SSticker.current_state != GAME_STATE_PREGAME)
		return "Голосование за режим игры можно начать только в лобби, до начала раунда."
	if(SSticker.timeLeft < 0)
		return "Начало раунда отложено, голосование за режим игры сейчас недоступно."
	if(isnull(SSticker.timeLeft) || SSticker.timeLeft - ROUNDTYPE_VOTE_END_PENALTY <= 0)
		return "До начала раунда слишком мало времени, голосование за режим игры уже не успеет пройти."
	return null

/// Сколько децисекунд этому инициатору ждать нового голосования; админам и серверу 0.
/datum/controller/subsystem/vote/proc/vote_cooldown_left(initiator_key)
	if(!started_time || initiator_key == "server" || GLOB.admin_datums[ckey(initiator_key)])
		return 0
	return max(0, started_time + CONFIG_GET(number/vote_delay) - world.time)

/// Почему user сейчас не может начать голосование; null, если можно.
/datum/controller/subsystem/vote/proc/vote_start_block_reason(mob/user)
	if(mode)
		return "Уже идёт голосование, дождитесь его окончания."
	var/cooldown_left = vote_cooldown_left(user?.ckey)
	if(cooldown_left)
		return "Голосование недавно уже было, новое можно начать через [DisplayTimeText(cooldown_left)]."
	return null

/// Сколько децисекунд осталось активному голосованию.
/datum/controller/subsystem/vote/proc/get_time_remaining()
	if(!mode)
		return 0
	var/remaining = end_time - world.time
	if(mode == "roundtype" && !roundtype_prime_runoff_ballot && !roundtype_hard_team_runoff_ballot)
		remaining = min(remaining, SSticker.timeLeft - ROUNDTYPE_VOTE_END_PENALTY)
	return max(0, remaining)

/datum/controller/subsystem/vote/proc/sanitize_roundtype_vote_choices()
	if(roundtype_prime_runoff_ballot || roundtype_hard_team_runoff_ballot)
		return
	if(use_dynamic_light_roundtype_vote_window())
		return
	var/allowed_secondary_roundtype = get_roundtype_vote_secondary_choice()
	var/list/sanitized_choices = list()
	for(var/choice in choices)
		if(choice == ROUNDTYPE_EXTENDED && allowed_secondary_roundtype != ROUNDTYPE_EXTENDED)
			continue
		if(choice == ROUNDTYPE_DYNAMIC_LIGHT && allowed_secondary_roundtype != ROUNDTYPE_DYNAMIC_LIGHT)
			continue
		sanitized_choices += choice
		sanitized_choices[choice] = choices[choice]
	choices = sanitized_choices

/datum/controller/subsystem/vote/proc/normalize_roundtype_vote_result(roundtype)
	if(roundtype == ROUNDTYPE_EXTENDED && use_dynamic_light_roundtype_vote_window() && !roundtype_prime_runoff_ballot)
		return ROUNDTYPE_DYNAMIC_LIGHT
	if(roundtype == ROUNDTYPE_DYNAMIC_LIGHT && !use_dynamic_light_roundtype_vote_window())
		return ROUNDTYPE_EXTENDED
	return roundtype

/datum/controller/subsystem/vote/proc/should_group_roundtype_choices()
	return mode == "dynamic" || (mode == "roundtype" && !use_dynamic_light_roundtype_vote_window())

/datum/controller/subsystem/vote/proc/should_show_votes_to(mob/user)
	if(display_votes & SHOW_VOTES)
		return TRUE
	if(user?.client?.holder && (mode == "roundtype" || mode == "gamemode" || mode == "dynamic"))
		return TRUE
	return FALSE

// TGUI
/datum/controller/subsystem/vote/Topic(href,href_list[],hsrc)
	if(!usr || !usr.client)
		return
	if(!href_list["vote"])
		SSvote.ui_interact(usr)
		return
	// Голосование через statpanel
	if(href_list["statpannel"])
		submit_vote(usr.client, text2num(href_list["ballot_id"]), text2num(href_list["vote"]), text2num(href_list["score"]))

/datum/controller/subsystem/vote/proc/remove_action_buttons()
	for(var/v in generated_actions)
		var/datum/action/vote/V = v
		if(!QDELETED(V))
			V.remove_from_client()
			V.Remove(V.owner)
	generated_actions = list()

// ===========================
// TGUI head (голова)
// ===========================

/datum/controller/subsystem/vote/ui_host(mob/user)
	return src

/datum/controller/subsystem/vote/ui_interact(mob/user, datum/tgui/ui)
	if(!user?.client)
		return
	voting |= user.client
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Vote")
		ui.set_autoupdate(TRUE)
		ui.open()

/datum/controller/subsystem/vote/ui_state(mob/user)
	return GLOB.always_state

/datum/controller/subsystem/vote/ui_close(mob/user, datum/tgui/ui)
	// В Logout при смене моба user.client уже пуст, а клиент жив: его знает окно.
	voting -= user?.client || ui?.window?.client

/datum/controller/subsystem/vote/ui_static_data(mob/user)
	var/list/data = list()
	// Типы голосований (статика)
	var/list/vote_type_list = list()
	for(var/type_name in GLOB.vote_type_names)
		vote_type_list += list(list("label" = type_name, "value" = GLOB.vote_type_names[type_name]))
	data["vote_type_options"] = vote_type_list
	// Варианты оценки для score-голосований (статика)
	var/list/score_opts = list()
	for(var/r in 1 to GLOB.vote_score_options.len)
		score_opts += list(list("value" = r, "label" = GLOB.vote_score_options[r]))
	data["score_options"] = score_opts
	// Настройки отображения (статика)
	var/list/disp = list()
	for(var/flag_name in GLOB.display_vote_settings)
		disp += list(list("name" = flag_name, "flag" = GLOB.display_vote_settings[flag_name]))
	data["all_display_settings"] = disp
	return data

/datum/controller/subsystem/vote/ui_data(mob/user)
	var/list/data = list()
	data["mode"] = mode
	data["ballot_id"] = ballot_id
	data["question"] = question
	// Оставшееся время в секундах
	data["time_remaining"] = round(get_time_remaining() / 10)
	data["time_total"] = mode ? round(max(end_time - started_time, get_time_remaining()) / 10) : 0
	data["initiator"] = mode ? ((initiator == "server" || initiator == "the Server") ? "автоматически" : initiator) : null
	data["voters_count"] = length(voted)
	data["roundtype_vote_block"] = roundtype_vote_block_reason()
	data["vote_start_block"] = vote_start_block_reason(user)
	data["vote_system"] = vote_system
	// Список вариантов с полным состоянием для всех систем голосования
	var/list/choices_list = list()
	if(mode && choices.len)
		var/show_votes_count = should_show_votes_to(user)
		for(var/i in 1 to choices.len)
			var/choice_name = choices[i]
			var/vote_count = max(0, get_effective_votes(choice_name) || 0)
			var/user_selected = FALSE  // plurality
			var/user_approved = FALSE  // approval
			var/user_rank = 0          // schulze/IRV
			var/user_score = null      // score
			if(user.ckey in voted)
				var/uv = voted[user.ckey]
				switch(vote_system)
					if(PLURALITY_VOTING)
						if(isnum(uv))
							user_selected = (uv == i)
					if(APPROVAL_VOTING)
						if(islist(uv))
							user_approved = !!(i in uv)
					if(SCHULZE_VOTING, INSTANT_RUNOFF_VOTING)
						if(islist(uv))
							var/list/uv_list = uv
							var/rank_pos = uv_list.Find(i)
							user_rank = rank_pos ? rank_pos : 0
					if(SCORE_VOTING, HIGHEST_MEDIAN_VOTING)
						if(islist(uv))
							user_score = uv[choice_name]
			choices_list += list(list(
				"id" = i,
				"name" = choice_name,
				"votes" = show_votes_count ? vote_count : -1,
				"user_selected" = user_selected,
				"user_approved" = user_approved,
				"user_rank" = user_rank,
				"user_score" = user_score
			))
	data["choices"] = choices_list
	// Права
	var/is_admin = !!(user.client?.holder)
	data["lower_admin"] = is_admin
	data["upper_admin"] = is_admin && check_rights_for(user.client, R_ADMIN)
	// Конфиг
	data["allow_vote_restart"] = CONFIG_GET(flag/allow_vote_restart)
	data["allow_vote_mode"] = CONFIG_GET(flag/allow_vote_mode)
	// Данные для режима roundtype
	if(mode == "roundtype")
		data["last_modes"] = length(SSpersistence.saved_round_types) ? jointext(SSpersistence.saved_round_types, ", ") : (length(SSpersistence.saved_modes) ? jointext(SSpersistence.saved_modes, ", ") : null)
		data["combo_threshold"] = ROUNDTYPE_MAX_COMBO
		data["rotation_min_players"] = CONFIG_GET(number/roundtype_rotation_min_players)
		data["rotation_night_start"] = server_hour_to_msk(CONFIG_GET(number/roundtype_rotation_night_start_hour))
		data["rotation_night_end"] = server_hour_to_msk(CONFIG_GET(number/roundtype_rotation_night_end_hour))
		data["rotation_applies"] = GLOB.round_counts_for_rotation
		data["rotation_hour_ok"] = GLOB.round_rotation_hour_ok
		// Пояснения о вариантах динамика
		var/list/roundtype_descs = list()
		roundtype_descs += list(list("name" = ROUNDTYPE_DYNAMIC, "desc" = "Одна из вариаций динамика выбирается автоматически."))
		roundtype_descs += list(list("name" = ROUNDTYPE_DYNAMIC_TEAMBASED, "desc" = "90–100 угрозы, кровавые братья и почасовые командные волны. Нужен хаос > [CONFIG_GET(number/chaos_for_a_hard_dynamic)]."))
		roundtype_descs += list(list("name" = ROUNDTYPE_DYNAMIC_HARD, "desc" = "90–100 угрозы. Нужен хаос > [CONFIG_GET(number/chaos_for_a_hard_dynamic)]."))
		roundtype_descs += list(list("name" = ROUNDTYPE_DYNAMIC_MEDIUM, "desc" = "50–100 угрозы. Нужен хаос < [CONFIG_GET(number/chaos_for_a_hard_dynamic)]."))
		roundtype_descs += list(list("name" = ROUNDTYPE_DYNAMIC_LIGHT, "desc" = "30–70 угрозы, без командных антагонистов, < 20 игроков."))
		if(ROUNDTYPE_EXTENDED in choices)
			roundtype_descs += list(list("name" = ROUNDTYPE_EXTENDED, "desc" = "Угрозы не спавнятся сами — только администрация."))
		data["roundtype_descs"] = roundtype_descs
	// Состояние настройки кастомного голосования
	if(setting_up_custom)
		var/list/cs = list()
		cs["active"] = TRUE
		cs["question"] = custom_question
		cs["vote_type"] = custom_vote_type
		cs["options"] = custom_options.Copy()
		cs["display_flags"] = custom_display_flags
		data["custom_setup"] = cs
	else
		data["custom_setup"] = null
	return data

/datum/controller/subsystem/vote/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	. = ..()
	if(.)
		return
	var/mob/user = ui.user
	var/client/C = user?.client
	if(!C)
		return
	switch(action)
		if("vote")
			return submit_vote(C, params["ballot_id"], params["index"], params["score"])
		if("vote_reset")
			return can_edit_ballot(C, params["ballot_id"]) && remove_vote(C.ckey)
		// === УПРАВЛЕНИЕ ===
		if("cancel")
			if(!C.holder || !mode)
				return
			message_admins("Голосование отменено [ADMIN_LOOKUP(user)]")
			log_admin("Голосование отменено [C.key]")
			if(SSticker.mapvote_restarter_in_progress)
				SSticker.mapvote_restarter_in_progress = FALSE
				SSpersistence.RecordGracefulEnding()
				SSticker.start_immediately = FALSE
				SSticker.SetTimeLeft(2400)
				to_chat(world, span_boldwarning("Автоматическая ротация карты была отменена администрацией"))
			reset()
			return TRUE
		if("toggle_restart")
			if(!check_rights_for(C, R_ADMIN))
				return
			CONFIG_SET(flag/allow_vote_restart, !CONFIG_GET(flag/allow_vote_restart))
			message_admins("[ADMIN_LOOKUP(user)] [CONFIG_GET(flag/allow_vote_restart) ? "разрешил" : "запретил"] игрокам голосование за рестарт")
			log_admin("[C.key] [CONFIG_GET(flag/allow_vote_restart) ? "разрешил" : "запретил"] игрокам голосование за рестарт")
			return TRUE
		if("toggle_gamemode")
			if(!check_rights_for(C, R_ADMIN))
				return
			CONFIG_SET(flag/allow_vote_mode, !CONFIG_GET(flag/allow_vote_mode))
			message_admins("[ADMIN_LOOKUP(user)] [CONFIG_GET(flag/allow_vote_mode) ? "разрешил" : "запретил"] игрокам голосование за режим игры")
			log_admin("[C.key] [CONFIG_GET(flag/allow_vote_mode) ? "разрешил" : "запретил"] игрокам голосование за режим игры")
			return TRUE
		if("restart")
			if(CONFIG_GET(flag/allow_vote_restart) || C.holder)
				if(initiate_vote("restart", C.key))
					message_admins("[ADMIN_LOOKUP(user)] Начал голосование за рестарт")
					log_admin("[C.key] Начал голосование за рестарт")
			return TRUE
		if("gamemode")
			if(CONFIG_GET(flag/allow_vote_mode) || C.holder)
				if(initiate_vote("roundtype", C.key))
					message_admins("[ADMIN_LOOKUP(user)] Начал голосование за изменение режима")
					log_admin("[C.key] Начал голосование за изменение режима")
			return TRUE
		if("map")
			if(C.holder)
				if(initiate_vote("map", C.key, display = SHOW_RESULTS|SHOW_WINNER, forced = FALSE))
					message_admins("[ADMIN_LOOKUP(user)] Начал голосование за смену карты")
					log_admin("[C.key] Начал голосование за смену карты")
			return TRUE
		// === КАСТОМНОЕ - ФОРМА ===
		if("custom")
			if(!C.holder)
				return
			setting_up_custom = TRUE
			custom_question = ""
			custom_vote_type = PLURALITY_VOTING
			custom_options = list()
			custom_display_flags = SHOW_RESULTS|SHOW_VOTES|SHOW_WINNER|SHOW_ABSTENTION
			return TRUE
		if("custom_abort")
			if(!C.holder)
				return
			_clear_custom_setup()
			return TRUE
		if("custom_set_question")
			if(!C.holder || !setting_up_custom)
				return
			custom_question = normalize_custom_vote_text(params["question"])
			return TRUE
		if("custom_add_option")
			if(!C.holder || !setting_up_custom || length(custom_options) >= 10)
				return
			var/opt = capitalize(normalize_custom_vote_text(params["option"]))
			if(opt && !(opt in custom_options))
				custom_options += opt
			return TRUE
		if("custom_remove_option")
			if(!C.holder || !setting_up_custom)
				return
			var/idx = text2num(params["index"])
			if(idx && ISINRANGE(idx, 1, length(custom_options)))
				custom_options.Cut(idx, idx + 1)
			return TRUE
		if("custom_set_type")
			if(!C.holder || !setting_up_custom)
				return
			var/t = params["type"]
			if(t in list(PLURALITY_VOTING, APPROVAL_VOTING, SCHULZE_VOTING, INSTANT_RUNOFF_VOTING, SCORE_VOTING, HIGHEST_MEDIAN_VOTING))
				custom_vote_type = t
			return TRUE
		if("custom_toggle_display")
			if(!C.holder || !setting_up_custom)
				return
			var/flag = text2num(params["flag"])
			if(flag)
				custom_display_flags ^= flag
			return TRUE
		if("custom_confirm")
			if(!C.holder || !setting_up_custom || !custom_question || length(custom_options) < 2)
				return
			message_admins("[ADMIN_LOOKUP(user)] Начал кастомное голосование")
			log_admin("[C.key] Начал кастомное голосование")
			initiate_vote("custom", C.key)
			return TRUE

/mob/verb/vote()
	set category = "OOC"
	set name = "Vote"

	SSvote.ui_interact(src)

/datum/action/vote
	name = "Vote!"
	button_icon_state = "vote"

/datum/action/vote/Trigger()
	if(owner)
		SSvote.ui_interact(owner)
		remove_from_client()
		Remove(owner)

/datum/action/vote/IsAvailable(silent = FALSE)
	return TRUE

/datum/action/vote/proc/remove_from_client()
	if(!owner)
		return
	if(owner.client)
		owner.client.player_details.player_actions -= src
	else if(owner.ckey)
		var/datum/player_details/P = GLOB.player_details[owner.ckey]
		if(P)
			P.player_actions -= src

/proc/get_total_preferred_chaos(list/players)
	var/total_chaos = 0

	for(var/mob/player in players)
		if(!player?.client?.prefs)
			continue

		var/chaos = player.client.prefs.preferred_chaos_level
		if(isnum(chaos))
			total_chaos += chaos

	return total_chaos

/proc/pick_dynamic_type_by_chaos(list/players, last_dynamic_type = null, allow_light = TRUE)
	var/total_chaos = get_total_preferred_chaos(players)

	var/list/available_hard = list(ROUNDTYPE_DYNAMIC_TEAMBASED)
	var/list/available_medium = list(ROUNDTYPE_DYNAMIC_MEDIUM)
	// var/list/available_medium = list(ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_LIGHT) - last_dynamic_type

	var/dynamic_type
	if(get_total_player_count() >= 30 || !allow_light)
		if(total_chaos >= CONFIG_GET(number/chaos_for_a_hard_dynamic) && length(available_hard))
			dynamic_type = pick(available_hard)
		else
			dynamic_type = pick(available_medium)
	else
		dynamic_type = ROUNDTYPE_EXTENDED

	// Логируем детали выбора
	message_admins("Выбранный режим: [dynamic_type]. Количество игроков - [players.len]. \
	Уровень хаоса от игроков - [total_chaos]. [CONFIG_GET(number/chaos_for_a_hard_dynamic)] было нужно для Хард-Динамика.")
	log_admin("Выбранный режим: [dynamic_type]. Количество игроков - [players.len]. \
	Уровень хаоса от игроков - [total_chaos]. [CONFIG_GET(number/chaos_for_a_hard_dynamic)] было нужно для Хард-Динамика.")

	return dynamic_type
