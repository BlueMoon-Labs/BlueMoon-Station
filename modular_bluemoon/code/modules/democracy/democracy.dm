/**
 * Democracy polls.
 *
 * Long-running polls that are shown to players once per round. Unlike the
 * round vote subsystem these polls can live for several rounds or for real
 * time, can be created in any number and keep their results in an admin panel.
 */

#define DEMOCRACY_DURATION_ROUNDS "rounds"
#define DEMOCRACY_DURATION_REALTIME "realtime"

#define DEMOCRACY_STATUS_ACTIVE "active"
#define DEMOCRACY_STATUS_CLOSED "closed"

#define DEMOCRACY_MIN_OPTIONS 2
#define DEMOCRACY_MAX_OPTIONS 12
#define DEMOCRACY_MAX_QUESTION_LENGTH 240
#define DEMOCRACY_MAX_OPTION_LENGTH 120
#define DEMOCRACY_MAX_ROUNDS 99
#define DEMOCRACY_MAX_REALTIME_HOURS (24 * 30)
#define DEMOCRACY_ARCHIVE_LIMIT 30

#define DEMOCRACY_SAVE_FILE "data/democracy_polls.json"
#define DEMOCRACY_SAVE_DELAY (5 SECONDS)
#define DEMOCRACY_LOGIN_DELAY (10 SECONDS)

/// world.realtime измеряется в децисекундах: 36000 = 1 час, 864000 = 1 сутки.

/datum/democracy_poll
	/// Stable identifier. It is also used by the TGUI frontend.
	var/id = 0
	var/question = ""
	/// Answer variants. The vote stores a one-based index into this list.
	var/list/options = list()
	/// Associative list: ckey -> one-based option index.
	var/list/votes = list()

	var/creator_ckey = ""
	var/creator_name = ""
	var/created_realtime = 0

	var/status = DEMOCRACY_STATUS_ACTIVE
	var/duration_type = DEMOCRACY_DURATION_REALTIME
	/// Original duration for real-time polls, in deciseconds (BYOND time units).
	var/duration_ds = 0
	/// Deadline for real-time polls, in world.realtime deciseconds.
	var/end_realtime = 0

	/// Round-based polls: how many rounds the poll should live for.
	var/rounds_total = 0
	/// How many round endings have already been counted.
	var/rounds_completed = 0

	var/closed_realtime = 0
	var/closed_by = ""
	var/close_reason = ""

/datum/democracy_poll/proc/is_expired()
	return status == DEMOCRACY_STATUS_ACTIVE \
		&& duration_type == DEMOCRACY_DURATION_REALTIME \
		&& end_realtime > 0 \
		&& world.realtime >= end_realtime

/datum/democracy_poll/proc/is_active()
	return status == DEMOCRACY_STATUS_ACTIVE && !is_expired()

/datum/democracy_poll/proc/round_word(count)
	if(count % 10 == 1 && count % 100 != 11)
		return "раунд"
	if(count % 10 >= 2 && count % 10 <= 4 && (count % 100 < 10 || count % 100 >= 20))
		return "раунда"
	return "раундов"

/datum/democracy_poll/proc/duration_text()
	if(duration_type == DEMOCRACY_DURATION_ROUNDS)
		return "[rounds_total] [round_word(rounds_total)]"
	if(duration_ds <= 0)
		return "без ограничения"
	return DisplayTimeText(duration_ds)

/datum/democracy_poll/proc/rounds_left()
	return max(0, rounds_total - rounds_completed)

/datum/democracy_poll/proc/time_left_text()
	if(status != DEMOCRACY_STATUS_ACTIVE)
		return "Завершено"
	if(duration_type == DEMOCRACY_DURATION_ROUNDS)
		var/left = rounds_left()
		return "[left] [round_word(left)]"
	return DisplayTimeText(max(0, end_realtime - world.realtime))

/datum/democracy_poll/proc/is_valid_option(option)
	return IS_FINITE(option) && ISINTEGER(option) && ISINRANGE(option, 1, length(options))

/datum/democracy_poll/proc/register_vote(ckey, option)
	if(!ckey || !is_active() || !is_valid_option(option))
		return FALSE
	votes[ckey] = option
	return TRUE

/datum/democracy_poll/proc/get_results()
	var/list/counts = new /list(length(options))
	for(var/i in 1 to length(options))
		counts[i] = 0

	var/total = 0
	var/max_count = 0
	for(var/voter in votes)
		var/index = votes[voter]
		if(!is_valid_option(index))
			continue
		counts[index]++
		total++
		max_count = max(max_count, counts[index])

	var/list/entries = list()
	for(var/i in 1 to length(options))
		var/count = counts[i]
		var/percent = total > 0 ? round(count / total * 100, 0.1) : 0
		entries += list(list(
			"index" = i,
			"text" = options[i],
			"votes" = count,
			"percent" = percent,
			"leader" = count > 0 && count == max_count,
		))

	return list(
		"entries" = entries,
		"total" = total,
		"max" = max_count,
	)

/datum/democracy_poll/proc/winner_text(list/results)
	if(!results)
		results = get_results()
	if(!results["total"])
		return "нет голосов"
	var/list/leaders = list()
	for(var/list/entry as anything in results["entries"])
		if(entry["leader"])
			leaders += entry["text"]

	if(length(leaders) == 1)
		return leaders[1]
	return "ничья: [jointext(leaders, ", ")]"

/datum/democracy_poll/proc/poll_ui_data(ckey, include_results = FALSE)
	var/list/options_data = list()
	var/my_vote = ckey ? votes[ckey] : null
	if(!is_valid_option(my_vote))
		my_vote = 0
	var/list/results = include_results ? get_results() : null

	for(var/i in 1 to length(options))
		var/list/option_data = list(
			"index" = i,
			"text" = html_decode(options[i]),
			"selected" = my_vote == i,
		)
		if(results)
			var/list/entry = results["entries"][i]
			option_data["votes"] = entry["votes"]
			option_data["percent"] = entry["percent"]
			option_data["leader"] = entry["leader"]
		options_data += list(option_data)

	var/list/data = list(
		"id" = id,
		"question" = html_decode(question),
		"creator" = creator_name,
		"created" = time2text(created_realtime, "DD.MM.YYYY hh:mm"),
		"duration" = duration_text(),
		"remaining" = time_left_text(),
		"status" = status,
		"voter_count" = results ? results["total"] : length(votes),
		"is_rounds" = duration_type == DEMOCRACY_DURATION_ROUNDS,
		"rounds_total" = rounds_total,
		"rounds_completed" = rounds_completed,
		"rounds_left" = rounds_left(),
		"voted" = !!my_vote,
		"voted_index" = my_vote,
		"voted_text" = my_vote ? html_decode(options[my_vote]) : null,
		"options" = options_data,
	)

	if(status != DEMOCRACY_STATUS_ACTIVE)
		data["closed_at"] = time2text(closed_realtime, "DD.MM.YYYY hh:mm")
		data["closed_by"] = closed_by
		data["close_reason"] = close_reason

	if(results)
		data["total_votes"] = results["total"]
		data["winner"] = html_decode(winner_text(results))

	return data

/datum/democracy_poll/proc/poll_save_data()
	return list(
		"id" = id,
		"question" = question,
		"options" = options.Copy(),
		"votes" = votes.Copy(),
		"creator_ckey" = creator_ckey,
		"creator_name" = creator_name,
		"created_realtime" = created_realtime,
		"status" = status,
		"duration_type" = duration_type,
		"duration_ds" = duration_ds,
		"end_realtime" = end_realtime,
		"rounds_total" = rounds_total,
		"rounds_completed" = rounds_completed,
		"closed_realtime" = closed_realtime,
		"closed_by" = closed_by,
		"close_reason" = close_reason,
	)

SUBSYSTEM_DEF(democracy)
	name = "Democracy"
	flags = SS_BACKGROUND
	wait = 10 SECONDS
	runlevels = RUNLEVEL_LOBBY | RUNLEVEL_SETUP | RUNLEVEL_GAME | RUNLEVEL_POSTGAME

	var/list/datum/democracy_poll/polls = list()
	var/next_poll_id = 1
	var/save_scheduled = FALSE

/datum/controller/subsystem/democracy/Initialize()
	load_polls()

	if(SSticker)
		RegisterSignal(SSticker, COMSIG_TICKER_ROUND_STARTING, PROC_REF(on_round_start))
		// A hot-loaded subsystem can wake up in the middle of a round.
		if(SSticker.current_state == GAME_STATE_PLAYING)
			SSticker.OnRoundend(CALLBACK(src, PROC_REF(on_round_end)))

	RegisterSignal(SSdcs, COMSIG_GLOB_CLIENT_CONNECT, PROC_REF(on_client_connect))
	for(var/client/connected in GLOB.clients)
		queue_player_panel(connected)
	return ..()

/// Гарантированно сбрасываем голоса на диск при любом рестарте мира.
/datum/controller/subsystem/democracy/Shutdown()
	save_polls()

/datum/controller/subsystem/democracy/fire()
	for(var/i = length(polls), i >= 1, i--)
		var/datum/democracy_poll/poll = polls[i]
		if(poll?.is_expired())
			close_poll(poll, "Система", "истекло время голосования")

/**
 * Round-based polls count full round endings. The callback is re-registered on
 * every round start because SSticker clears round_end_events after firing.
 */
/datum/controller/subsystem/democracy/proc/on_round_start(datum/source)
	SIGNAL_HANDLER
	if(!SSticker)
		return
	SSticker.OnRoundend(CALLBACK(src, PROC_REF(on_round_end)))

/datum/controller/subsystem/democracy/proc/on_round_end()
	for(var/datum/democracy_poll/poll as anything in polls)
		if(poll.status != DEMOCRACY_STATUS_ACTIVE || poll.duration_type != DEMOCRACY_DURATION_ROUNDS)
			continue
		poll.rounds_completed++
		if(poll.rounds_completed >= poll.rounds_total)
			close_poll(poll, "Система", "завершились все раунды")
	save_polls()

/datum/controller/subsystem/democracy/proc/on_client_connect(datum/source, client/connected)
	SIGNAL_HANDLER
	queue_player_panel(connected)

/datum/controller/subsystem/democracy/proc/queue_player_panel(client/connected)
	if(!connected?.player_details || connected.player_details.democracy_panel_shown)
		return
	addtimer(CALLBACK(src, PROC_REF(try_show_player_panel), WEAKREF(connected)), DEMOCRACY_LOGIN_DELAY, TIMER_UNIQUE)

/datum/controller/subsystem/democracy/proc/try_show_player_panel(datum/weakref/client_ref)
	set waitfor = FALSE
	var/client/viewer = client_ref?.resolve()
	if(!viewer?.mob || viewer.player_details?.democracy_panel_shown || !length(get_active_polls()))
		return
	var/datum/democracy_panel/panel = viewer.get_democracy_panel()
	panel.ui_interact(viewer.mob)

/datum/controller/subsystem/democracy/proc/get_active_polls()
	var/list/result = list()
	for(var/i = length(polls), i >= 1, i--)
		var/datum/democracy_poll/poll = polls[i]
		if(poll?.is_active())
			result += poll
	return result

/datum/controller/subsystem/democracy/proc/get_closed_polls()
	var/list/result = list()
	for(var/i = length(polls), i >= 1, i--)
		var/datum/democracy_poll/poll = polls[i]
		if(poll && poll.status == DEMOCRACY_STATUS_CLOSED)
			result += poll
	return result

/datum/controller/subsystem/democracy/proc/find_poll(poll_id)
	for(var/datum/democracy_poll/poll as anything in polls)
		if(poll.id == poll_id)
			return poll
	return null

/// Одинаковый вопрос и набор ответов не должны одновременно собирать голоса в двух опросах.
/datum/controller/subsystem/democracy/proc/find_active_duplicate(question, list/option_keys)
	var/question_key = lowertext(question)
	for(var/datum/democracy_poll/poll as anything in polls)
		if(!poll.is_active() || lowertext(poll.question) != question_key || length(poll.options) != length(option_keys))
			continue
		var/matches = TRUE
		for(var/option in poll.options)
			if(!option_keys[lowertext(option)])
				matches = FALSE
				break
		if(matches)
			return poll
	return null

/**
 * Creates a poll. Returns list("ok" = TRUE/FALSE, "message" = "...", "poll" = datum).
 * Titles and options are sanitized here so both TGUI and future callers are safe.
 */
/datum/controller/subsystem/democracy/proc/create_poll(mob/user, question, option_texts, duration_type, duration_amount, duration_unit)
	var/list/result = list("ok" = FALSE, "message" = "Не удалось создать голосование.")
	var/client/C = user?.client
	if(!C)
		result["message"] = "Нет активного клиента."
		return result

	question = istext(question) ? trim(question) : ""
	if(!length(question))
		result["message"] = "Вопрос не может быть пустым."
		return result
	if(length_char(question) > DEMOCRACY_MAX_QUESTION_LENGTH)
		result["message"] = "Вопрос длиннее [DEMOCRACY_MAX_QUESTION_LENGTH] символов."
		return result
	question = sanitize(question)

	if(!islist(option_texts))
		result["message"] = "Не переданы варианты ответа."
		return result

	var/list/clean_options = list()
	var/list/seen_options = list()
	for(var/raw_option in option_texts)
		if(!istext(raw_option))
			continue
		var/option = trim(raw_option)
		if(!length(option))
			continue
		if(length_char(option) > DEMOCRACY_MAX_OPTION_LENGTH)
			result["message"] = "Вариант длиннее [DEMOCRACY_MAX_OPTION_LENGTH] символов."
			return result
		option = sanitize(option)
		var/key = lowertext(option)
		if(seen_options[key])
			result["message"] = "Вариант «[option]» повторяется."
			return result
		seen_options[key] = TRUE
		clean_options += option

	if(length(clean_options) < DEMOCRACY_MIN_OPTIONS)
		result["message"] = "Нужно минимум [DEMOCRACY_MIN_OPTIONS] варианта ответа."
		return result
	if(length(clean_options) > DEMOCRACY_MAX_OPTIONS)
		result["message"] = "Можно указать не больше [DEMOCRACY_MAX_OPTIONS] вариантов."
		return result

	var/datum/democracy_poll/duplicate = find_active_duplicate(question, seen_options)
	if(duplicate)
		result["message"] = "Такое голосование уже активно (№[duplicate.id])."
		return result

	if(!(duration_type in list(DEMOCRACY_DURATION_ROUNDS, DEMOCRACY_DURATION_REALTIME)))
		result["message"] = "Неизвестный тип длительности."
		return result

	duration_amount = text2num("[duration_amount]")
	if(isnull(duration_amount) || duration_amount <= 0)
		result["message"] = "Длительность должна быть положительным числом."
		return result
	duration_amount = round(duration_amount)

	var/duration_ds = 0
	if(duration_type == DEMOCRACY_DURATION_ROUNDS)
		if(duration_amount > DEMOCRACY_MAX_ROUNDS)
			result["message"] = "Максимум [DEMOCRACY_MAX_ROUNDS] раундов."
			return result
	else
		if(!(duration_unit in list("hours", "days")))
			result["message"] = "Выберите часы или дни."
			return result
		var/max_amount = duration_unit == "days" ? DEMOCRACY_MAX_REALTIME_HOURS / 24 : DEMOCRACY_MAX_REALTIME_HOURS
		if(duration_amount > max_amount)
			result["message"] = "Максимум [max_amount] [duration_unit == "days" ? "дней" : "часов"]."
			return result
		duration_ds = duration_amount * (duration_unit == "days" ? 864000 : 36000)

	var/datum/democracy_poll/poll = new
	poll.id = next_poll_id++
	poll.question = question
	poll.options = clean_options
	poll.creator_ckey = C.ckey
	poll.creator_name = C.key
	poll.created_realtime = world.realtime
	poll.duration_type = duration_type
	poll.duration_ds = duration_ds
	poll.end_realtime = duration_ds ? world.realtime + duration_ds : 0
	poll.rounds_total = duration_type == DEMOCRACY_DURATION_ROUNDS ? duration_amount : 0
	poll.status = DEMOCRACY_STATUS_ACTIVE
	polls += poll

	message_admins(span_adminnotice("[key_name_admin(user)] запустил демократическое голосование «[question]» на [poll.duration_text()]. Вариантов: [length(clean_options)]."))
	log_admin("[key_name(user)] created democracy poll #[poll.id]: [question] | [poll.duration_text()] | [length(clean_options)] options")
	to_chat(world, span_boldnotice("Демократия: началось голосование «[question]». Открыть его можно во вкладке OOC → Democracy."))

	save_polls()
	result["ok"] = TRUE
	result["poll"] = poll
	result["message"] = "Голосование запущено."
	return result

/datum/controller/subsystem/democracy/proc/submit_vote(mob/user, poll_id, option)
	var/client/C = user?.client
	if(!C?.ckey)
		return FALSE

	var/datum/democracy_poll/poll = find_poll(poll_id)
	if(!poll || !poll.is_active())
		to_chat(user, span_warning("Это голосование уже недоступно."))
		return FALSE
	if(!poll.register_vote(C.ckey, option))
		to_chat(user, span_warning("Не удалось учесть голос."))
		return FALSE

	to_chat(user, span_notice("Ваш голос в голосовании «[poll.question]» учтён."))
	log_game("Democracy poll #[poll.id]: [C.ckey] voted for option [option] ([poll.options[option]])")
	schedule_save()
	return TRUE

/datum/controller/subsystem/democracy/proc/close_poll(datum/democracy_poll/poll, closed_by = "Система", reason = "")
	if(!poll || poll.status != DEMOCRACY_STATUS_ACTIVE)
		return FALSE

	poll.status = DEMOCRACY_STATUS_CLOSED
	poll.closed_realtime = world.realtime
	poll.closed_by = closed_by
	poll.close_reason = reason

	var/list/results = poll.get_results()
	var/winner = poll.winner_text(results)
	message_admins(span_adminnotice("Демократическое голосование «[poll.question]» завершено ([reason]). Победитель: [winner]. Всего голосов: [results["total"]]."))
	log_admin("Democracy poll #[poll.id] closed by [closed_by]: [reason]. Winner: [winner]. Votes: [results["total"]]")
	save_polls()
	return TRUE

/datum/controller/subsystem/democracy/proc/delete_poll(datum/democracy_poll/poll, mob/user)
	if(!poll)
		return FALSE
	polls -= poll
	log_admin("[key_name(user)] deleted democracy poll #[poll.id]: [poll.question]")
	qdel(poll)
	save_polls()
	return TRUE

/datum/controller/subsystem/democracy/proc/player_ui_data(mob/user)
	var/ckey = user?.client?.ckey
	var/list/active = list()
	var/list/archive = list()

	for(var/datum/democracy_poll/poll as anything in get_active_polls())
		active += list(poll.poll_ui_data(ckey, FALSE))

	var/archive_count = 0
	for(var/datum/democracy_poll/poll as anything in get_closed_polls())
		if(archive_count >= DEMOCRACY_ARCHIVE_LIMIT)
			break
		archive += list(poll.poll_ui_data(ckey, TRUE))
		archive_count++

	return list(
		"active" = active,
		"archive" = archive,
	)

/datum/controller/subsystem/democracy/proc/admin_ui_data(mob/user)
	var/ckey = user?.client?.ckey
	var/list/active = list()
	var/list/archive = list()

	for(var/datum/democracy_poll/poll as anything in get_active_polls())
		active += list(poll.poll_ui_data(ckey, TRUE))

	var/archive_count = 0
	for(var/datum/democracy_poll/poll as anything in get_closed_polls())
		if(archive_count >= DEMOCRACY_ARCHIVE_LIMIT)
			break
		archive += list(poll.poll_ui_data(ckey, TRUE))
		archive_count++

	return list(
		"active" = active,
		"archive" = archive,
		"limits" = list(
			"min_options" = DEMOCRACY_MIN_OPTIONS,
			"max_options" = DEMOCRACY_MAX_OPTIONS,
			"max_question_length" = DEMOCRACY_MAX_QUESTION_LENGTH,
			"max_option_length" = DEMOCRACY_MAX_OPTION_LENGTH,
			"max_rounds" = DEMOCRACY_MAX_ROUNDS,
			"max_realtime_hours" = DEMOCRACY_MAX_REALTIME_HOURS,
		),
	)

/datum/controller/subsystem/democracy/proc/schedule_save()
	if(save_scheduled)
		return
	save_scheduled = TRUE
	addtimer(CALLBACK(src, PROC_REF(save_polls)), DEMOCRACY_SAVE_DELAY, TIMER_UNIQUE)

/datum/controller/subsystem/democracy/proc/save_polls()
	save_scheduled = FALSE
	var/list/data = list(
		"next_id" = next_poll_id,
		"saved_at" = world.realtime,
		"polls" = list(),
	)
	for(var/datum/democracy_poll/poll as anything in polls)
		data["polls"] += list(poll.poll_save_data())

	// WRITE_FILE пишет через `<<`, который ДОПИСЫВАЕТ в файл. Без fdel каждый
	// следующий сохраняемый снимок приклеивается к предыдущему и ломает JSON.
	fdel(DEMOCRACY_SAVE_FILE)
	WRITE_FILE(file(DEMOCRACY_SAVE_FILE), json_encode(data))

/datum/controller/subsystem/democracy/proc/load_polls()
	if(!fexists(DEMOCRACY_SAVE_FILE))
		return

	var/raw = file2text(DEMOCRACY_SAVE_FILE)
	if(!raw)
		return

	// Ранние версии дописывали JSON в конец файла. Берём последний полный
	// снимок, чтобы старые повреждённые файлы всё равно загружались.
	var/list/chunks = splittext(raw, "{\"next_id\"")
	if(chunks.len > 1)
		raw = "{\"next_id\"" + chunks[chunks.len]

	var/list/data = json_decode(raw)
	if(!islist(data))
		log_game("Democracy: failed to parse [DEMOCRACY_SAVE_FILE]")
		return

	next_poll_id = max(1, text2num("[data["next_id"]]") || 1)
	var/list/raw_polls = data["polls"]
	if(!islist(raw_polls))
		return

	for(var/list/poll_data as anything in raw_polls)
		if(!islist(poll_data))
			continue

		var/datum/democracy_poll/poll = new
		poll.id = text2num("[poll_data["id"]]") || next_poll_id++
		poll.question = "[poll_data["question"] || ""]"
		poll.creator_ckey = "[poll_data["creator_ckey"] || ""]"
		poll.creator_name = "[poll_data["creator_name"] || ""]"
		poll.created_realtime = text2num("[poll_data["created_realtime"]]") || 0
		poll.status = "[poll_data["status"] || DEMOCRACY_STATUS_CLOSED]"
		if(!(poll.status in list(DEMOCRACY_STATUS_ACTIVE, DEMOCRACY_STATUS_CLOSED)))
			poll.status = DEMOCRACY_STATUS_CLOSED
		poll.duration_type = "[poll_data["duration_type"] || DEMOCRACY_DURATION_REALTIME]"
		if(!(poll.duration_type in list(DEMOCRACY_DURATION_ROUNDS, DEMOCRACY_DURATION_REALTIME)))
			poll.duration_type = DEMOCRACY_DURATION_REALTIME
		// Старые файлы хранили длительность в секундах: переводим в децисекунды.
		poll.duration_ds = text2num("[poll_data["duration_ds"]]") || text2num("[poll_data["duration_seconds"]]") * 10 || 0
		poll.end_realtime = text2num("[poll_data["end_realtime"]]") || 0
		poll.rounds_total = text2num("[poll_data["rounds_total"]]") || 0
		poll.rounds_completed = text2num("[poll_data["rounds_completed"]]") || 0
		poll.closed_realtime = text2num("[poll_data["closed_realtime"]]") || 0
		poll.closed_by = "[poll_data["closed_by"] || ""]"
		poll.close_reason = "[poll_data["close_reason"] || ""]"

		var/list/raw_options = poll_data["options"]
		if(islist(raw_options))
			for(var/raw_option in raw_options)
				poll.options += "[raw_option]"

		var/list/raw_votes = poll_data["votes"]
		if(islist(raw_votes))
			for(var/voter in raw_votes)
				var/voter_key = istext(voter) ? ckey(voter) : null
				if(!voter_key)
					continue
				var/index = text2num("[raw_votes[voter]]")
				if(poll.is_valid_option(index))
					poll.votes[voter_key] = index

		if(!length(poll.options) || poll.status != DEMOCRACY_STATUS_ACTIVE)
			if(poll.status == DEMOCRACY_STATUS_ACTIVE)
				poll.status = DEMOCRACY_STATUS_CLOSED
				poll.closed_realtime = world.realtime
				poll.closed_by = "Система"
				poll.close_reason = "повреждённые данные голосования"
			polls += poll
			continue

		if(poll.duration_type == DEMOCRACY_DURATION_ROUNDS)
			if(poll.rounds_total <= 0)
				poll.rounds_total = 1
			if(poll.rounds_completed >= poll.rounds_total)
				poll.status = DEMOCRACY_STATUS_CLOSED
				poll.closed_realtime = world.realtime
				poll.closed_by = "Система"
				poll.close_reason = "завершились все раунды"
		else if(poll.end_realtime <= 0)
			poll.status = DEMOCRACY_STATUS_CLOSED
			poll.closed_realtime = world.realtime
			poll.closed_by = "Система"
			poll.close_reason = "повреждённые данные голосования"
		else if(poll.is_expired())
			poll.status = DEMOCRACY_STATUS_CLOSED
			poll.closed_realtime = poll.end_realtime
			poll.closed_by = "Система"
			poll.close_reason = "истекло время голосования"

		polls += poll

	next_poll_id = max(next_poll_id, get_max_poll_id() + 1)

/datum/controller/subsystem/democracy/proc/get_max_poll_id()
	var/max_id = 0
	for(var/datum/democracy_poll/poll as anything in polls)
		if(poll.id > max_id)
			max_id = poll.id
	return max_id
