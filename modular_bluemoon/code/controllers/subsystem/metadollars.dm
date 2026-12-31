#define METASHOP_TRAITOR_TOKEN_ROUND_LIMIT 3
#define METASHOP_TRAITOR_TOKEN_REFUND_COST 250
#define METASHOP_ANTAG_TOKEN_TRAITOR_LIMIT_KEY "traitor_token"

SUBSYSTEM_DEF(metadollars)
	name = "Metadollars"
	flags = SS_NO_FIRE
	var/list/round_earnings = list()
	/// Активные минуты текущей смены по ckey для отдельного бонуса полных часов.
	var/list/round_shift_minutes = list()
	var/metadollar_burn_round_notice = null
	var/list/metadollar_amount_cache = list()
	var/list/metadollar_leaderboard = list()
	var/metadollar_leaderboard_positions_tracked = 5
	var/list/metashop_round_limited_purchases = list()
	var/leaderboard_refresh_running = FALSE
	var/legacy_balances_recovered = 0
	/// ckey -> /datum/relief_join: летджойн в пустой отдел, ждущий бонуса
	var/list/relief_joins = list()

/proc/bm_metadollar_json_path(target_ckey)
	return "data/player_saves/[target_ckey[1]]/[target_ckey]/metadollars.json"

/// Баланс из metadollars.json или null, если файла нет или он не читается: пустой, оборванный, без числа.
/proc/bm_read_metadollar_json(target_ckey)
	var/json_path = bm_metadollar_json_path(target_ckey)
	if(!fexists(json_path))
		return null
	var/raw = file2text(json_path)
	var/list/loaded = rustg_json_is_valid(raw) ? json_decode(raw) : null
	if(!islist(loaded) || !isnum(loaded["metadollar_count"]))
		log_world("Metadollars: [json_path] не читается, баланс считается нулевым")
		return null
	return max(0, round(loaded["metadollar_count"]))

/proc/bm_ckey_from_prefs_path(prefs_path)
	if(!prefs_path)
		return null
	var/list/parts = splittext(prefs_path, "/")
	if(parts.len < 2)
		return null
	return parts[parts.len - 1]

/datum/controller/subsystem/metadollars/Initialize()
	prep_metadollar_leaderboard()
	RegisterSignal(SSticker, COMSIG_TICKER_ROUND_STARTING, PROC_REF(round_begin_reset))
	return ..()

/datum/controller/subsystem/metadollars/proc/round_begin_reset()
	SIGNAL_HANDLER
	round_earnings = list()
	round_shift_minutes = list()
	metadollar_burn_round_notice = null
	metashop_round_limited_purchases = list()
	for(var/joined_ckey in relief_joins)
		var/datum/relief_join/join = relief_joins[joined_ckey]
		deltimer(join.check_timer)
	relief_joins = list()
	// Тестовые миры делят один data/player_saves и стартуют разом: обход сейвов - дело тестов лидерборда.
#ifndef UNIT_TESTS
	INVOKE_ASYNC(src, PROC_REF(refresh_metadollar_leaderboard_from_saves))
#endif

/datum/controller/subsystem/metadollars/proc/get_round_limited_purchase_count(limit_key)
	if(!limit_key)
		return 0
	return metashop_round_limited_purchases[limit_key] || 0

/datum/controller/subsystem/metadollars/proc/get_round_limited_purchase_remaining(limit_key, limit_amount)
	if(!limit_key || limit_amount <= 0)
		return 0
	return max(0, limit_amount - get_round_limited_purchase_count(limit_key))

/datum/controller/subsystem/metadollars/proc/can_purchase_round_limited_item(limit_key, limit_amount)
	if(!limit_key || limit_amount <= 0)
		return TRUE
	return get_round_limited_purchase_count(limit_key) < limit_amount

/datum/controller/subsystem/metadollars/proc/register_round_limited_purchase(limit_key)
	if(!limit_key)
		return
	metashop_round_limited_purchases[limit_key] = get_round_limited_purchase_count(limit_key) + 1

/datum/controller/subsystem/metadollars/proc/unregister_round_limited_purchase(limit_key)
	if(!limit_key)
		return
	var/current_count = get_round_limited_purchase_count(limit_key)
	if(current_count <= 0)
		return
	current_count--
	if(current_count)
		metashop_round_limited_purchases[limit_key] = current_count
	else
		metashop_round_limited_purchases -= limit_key

/datum/controller/subsystem/metadollars/proc/metadollar_save(target_ckey)
	if(!target_ckey || !(target_ckey in metadollar_amount_cache))
		return FALSE
	var/json_path = bm_metadollar_json_path(target_ckey)
	// Своё имя временного файла на каждую запись: общий .backup второй мир на тех же сейвах
	// удалял посреди чужой записи, и metadollars.json оставался пустым.
	var/temp_path = "[json_path].[world.port]-[rand(1, 999999)].tmp"
	fdel(temp_path)
	if(!text2file(json_encode(list("metadollar_count" = metadollar_amount_cache[target_ckey])), temp_path))
		return FALSE
	var/saved = fcopy(temp_path, json_path)
	fdel(temp_path)
	return saved

/// Charges the full amount or leaves the balance unchanged if it cannot be saved.
/datum/controller/subsystem/metadollars/proc/try_spend_metadollars(client/buyer, amount)
	var/buyer_ckey = buyer?.ckey
	if(!buyer_ckey || amount <= 0)
		return FALSE
	var/balance = get_metadollars(buyer_ckey)
	if(balance < amount)
		return FALSE
	metadollar_amount_cache[buyer_ckey] = balance - amount
	if(!metadollar_save(buyer_ckey))
		metadollar_amount_cache[buyer_ckey] = balance
		return FALSE
	adjust_leaderboard(buyer.key)
	return TRUE

/proc/bm_read_metadollars_from_savefile_path(prefs_path)
	if(!prefs_path)
		return 0
	var/datum/player_save_json/account/storage = new(prefs_path)
	if(!storage.exists())
		return 0
	var/amount
	if(storage.legacy_only())
		// Старый .sav читается без разбора анкет: нужен один ключ корня.
		var/savefile/view = storage.legacy_view("/")
		if(!view)
			return null
		view["metadollars"] >> amount
	else
		var/datum/player_save_document/document = storage.snapshot()
		if(!document)
			return null
		amount = document.read("metadollars")
	return isnum(amount) ? max(0, round(amount)) : 0

/proc/bm_read_legacy_metadollars_from_prefs_sav(target_ckey)
	if(!target_ckey)
		return 0
	var/base = "data/player_saves/[target_ckey[1]]/[target_ckey]"
	var/prefs_path = "[base]/preferences.sav"
	var/amount = bm_read_metadollars_from_savefile_path(prefs_path)
	// После перехода на JSON резервная копия SAV уже не отражает актуальный баланс.
	if(fexists("[prefs_path].json") || fexists("[prefs_path].json.recovery"))
		return amount
	var/backup_amount = bm_read_metadollars_from_savefile_path("[prefs_path].updatebac")
	if(isnull(amount) || isnull(backup_amount))
		return null
	return max(amount, backup_amount)

/datum/controller/subsystem/metadollars/proc/reconcile_legacy_balance(target_ckey, legacy_hint = null)
	if(!target_ckey)
		return FALSE
	// metadollars.json — единственный источник правды после миграции; TGS set/add/remove пишет сюда.
	// Иначе старый ключ metadollars в preferences.sav перезаписывает админские правки.
	if(fexists(bm_metadollar_json_path(target_ckey)))
		return FALSE
	var/legacy = legacy_hint
	if(!isnum(legacy) || legacy < 0)
		legacy = bm_read_legacy_metadollars_from_prefs_sav(target_ckey)
	if(isnull(legacy))
		return FALSE
	legacy = max(0, round(legacy))
	var/current = 0
	if(target_ckey in metadollar_amount_cache)
		current = metadollar_amount_cache[target_ckey]
	// Нулевой баланс тоже завершает перенос: лидерборд не импортирует SAV каждый раунд.
	metadollar_amount_cache[target_ckey] = max(current, legacy)
	metadollar_save(target_ckey)
	if(legacy <= current)
		return FALSE
	log_game("Metadollars: restored [legacy] M$ for [target_ckey] (was [current] M$).")
	return TRUE

/datum/controller/subsystem/metadollars/proc/import_legacy_balance(target_ckey, amount)
	reconcile_legacy_balance(target_ckey, amount)

/datum/controller/subsystem/metadollars/proc/get_metadollars(target_ckey)
	if(!target_ckey)
		return 0
	if(target_ckey in metadollar_amount_cache)
		return metadollar_amount_cache[target_ckey]
	if(fexists(bm_metadollar_json_path(target_ckey)))
		var/json_amount = bm_read_metadollar_json(target_ckey) || 0
		metadollar_amount_cache[target_ckey] = json_amount
		return json_amount
	var/amount = bm_read_legacy_metadollars_from_prefs_sav(target_ckey)
	if(isnull(amount))
		return 0
	reconcile_legacy_balance(target_ckey, amount)
	if(target_ckey in metadollar_amount_cache)
		return metadollar_amount_cache[target_ckey]
	metadollar_amount_cache[target_ckey] = amount
	metadollar_save(target_ckey)
	return amount

/datum/controller/subsystem/metadollars/proc/set_metadollars(target_ckey, amount, client_key = null)
	if(!target_ckey)
		return
	get_metadollars(target_ckey)
	metadollar_amount_cache[target_ckey] = max(0, round(amount))
	metadollar_save(target_ckey)
	if(!client_key)
		var/client/C = GLOB.directory[target_ckey]
		client_key = C?.key
	if(client_key)
		adjust_leaderboard(client_key)

/datum/controller/subsystem/metadollars/proc/metadollar_adjust(amt, target_ckey, client_key = null)
	if(!target_ckey || !amt)
		return
	get_metadollars(target_ckey)
	if(!(target_ckey in metadollar_amount_cache))
		log_game("Metadollars: изменение на [amt] M$ для [target_ckey] пропущено, старый баланс не прочитан.")
		return
	metadollar_amount_cache[target_ckey] = max(0, round(metadollar_amount_cache[target_ckey] + amt))
	metadollar_save(target_ckey)
	var/display_key = client_key
	if(!display_key)
		var/client/C = GLOB.directory[target_ckey]
		display_key = C?.key
	if(display_key)
		adjust_leaderboard(display_key)

/datum/controller/subsystem/metadollars/proc/prep_metadollar_leaderboard()
	var/json_file = file("data/metadollar_leaderboard.json")
	if(!fexists(json_file))
		return
	metadollar_leaderboard = json_decode(file2text(json_file))
	sort_metadollar_leaderboard()

/datum/controller/subsystem/metadollars/proc/resolve_leaderboard_display_key(target_ckey, save_dir_name)
	if(!target_ckey)
		return null
	var/client/C = GLOB.directory[target_ckey]
	if(C?.key)
		return C.key
	for(var/display_key in metadollar_leaderboard)
		if(ckey(display_key) == target_ckey)
			return display_key
	return save_dir_name || target_ckey

/// С recover найденный в preferences.sav баланс сразу переносится в metadollars.json. Нечитаемый
/// metadollars.json даёт ноль и не заменяется балансом из .sav: перенос уже был.
/datum/controller/subsystem/metadollars/proc/read_metadollar_balance_from_save(target_ckey, recover = FALSE)
	if(!target_ckey)
		return 0
	if(target_ckey in metadollar_amount_cache)
		return metadollar_amount_cache[target_ckey]
	if(fexists(bm_metadollar_json_path(target_ckey)))
		return bm_read_metadollar_json(target_ckey) || 0
	var/legacy = bm_read_legacy_metadollars_from_prefs_sav(target_ckey)
	if(isnull(legacy))
		return 0
	if(recover && reconcile_legacy_balance(target_ckey, legacy))
		legacy_balances_recovered++
	return legacy

/// only_letters - каталоги-буквы data/player_saves для обхода, по умолчанию все.
/datum/controller/subsystem/metadollars/proc/refresh_metadollar_leaderboard_from_saves(list/only_letters)
	if(leaderboard_refresh_running)
		return FALSE
	leaderboard_refresh_running = TRUE
	var/list/rebuilt = list()
	var/list/rebuilt_ckeys = list()
	if(fexists("data/player_saves"))
		for(var/letterdir in flist("data/player_saves/"))
			if(only_letters && !(copytext(letterdir, 1, 2) in only_letters))
				continue
			var/prefix = "data/player_saves/[letterdir]"
			if(!fexists(prefix))
				continue
			for(var/save_dir_entry in flist(prefix))
				var/save_dir_name = save_dir_entry
				if(copytext(save_dir_name, -1) == "/")
					save_dir_name = copytext(save_dir_name, 1, -1)
				var/target_ckey = ckey(save_dir_name)
				if(!target_ckey)
					continue
				var/amount = read_metadollar_balance_from_save(target_ckey, recover = TRUE)
				CHECK_TICK
				if(amount < 1)
					continue
				var/display_key = resolve_leaderboard_display_key(target_ckey, save_dir_name)
				if(!display_key)
					continue
				offer_leaderboard_entry(rebuilt, display_key, amount)
				rebuilt_ckeys[display_key] = target_ckey
	// Обход растянут по тикам, поэтому баланс, изменившийся за это время, берём из кэша.
	var/list/emptied = list()
	for(var/display_key in rebuilt)
		var/target_ckey = rebuilt_ckeys[display_key]
		if(!(target_ckey in metadollar_amount_cache))
			continue
		rebuilt[display_key] = metadollar_amount_cache[target_ckey]
		if(rebuilt[display_key] < 1)
			emptied += display_key
	rebuilt -= emptied
	metadollar_leaderboard = rebuilt
	sort_metadollar_leaderboard()
	while(metadollar_leaderboard.len > metadollar_leaderboard_positions_tracked)
		metadollar_leaderboard.Cut(metadollar_leaderboard.len)
	save_metadollar_leaderboard()
	if(legacy_balances_recovered)
		log_world("Metadollars: restored legacy balances for [legacy_balances_recovered] player(s) from preferences.sav backups.")
		legacy_balances_recovered = 0
	leaderboard_refresh_running = FALSE
	return TRUE

/// Держит в board не больше positions_tracked лучших записей, чтобы не сортировать тысячи ckey.
/datum/controller/subsystem/metadollars/proc/offer_leaderboard_entry(list/board, display_key, amount)
	if(board.len < metadollar_leaderboard_positions_tracked)
		board[display_key] = amount
		return
	var/weakest_key = board[1]
	for(var/key in board)
		if(board[key] < board[weakest_key])
			weakest_key = key
	if(board[weakest_key] >= amount)
		return
	board -= weakest_key
	board[display_key] = amount

/datum/controller/subsystem/metadollars/proc/save_metadollar_leaderboard()
	var/leaderboard_file = file("data/metadollar_leaderboard.json")
	if(fexists(leaderboard_file))
		fdel(leaderboard_file)
	WRITE_FILE(leaderboard_file, json_encode(metadollar_leaderboard))

/datum/controller/subsystem/metadollars/proc/adjust_leaderboard(client_key)
	if(!client_key)
		return
	var/target_ckey = ckey(client_key)
	var/metadollar_total = metadollar_amount_cache[target_ckey]
	if(!isnum(metadollar_total) || metadollar_total < 1)
		return
	if(metadollar_leaderboard_positions_tracked > metadollar_leaderboard.len)
		metadollar_leaderboard[client_key] = metadollar_total
	else
		if(metadollar_leaderboard[metadollar_leaderboard[metadollar_leaderboard.len]] > metadollar_total)
			return
		metadollar_leaderboard.Cut(metadollar_leaderboard.len)
		metadollar_leaderboard[client_key] = metadollar_total
	sort_metadollar_leaderboard()
	save_metadollar_leaderboard()

/datum/controller/subsystem/metadollars/proc/sort_metadollar_leaderboard()
	if(metadollar_leaderboard.len <= 1)
		return
	var/list/sorted_list = list()
	for(var/cache_key in metadollar_leaderboard)
		if(!sorted_list.len)
			sorted_list[cache_key] = metadollar_leaderboard[cache_key]
			continue
		var/inserted = FALSE
		for(var/sorted_key in sorted_list)
			if(sorted_list[sorted_key] < metadollar_leaderboard[cache_key])
				sorted_list.Insert(sorted_list.Find(sorted_key), cache_key)
				sorted_list[cache_key] = metadollar_leaderboard[cache_key]
				inserted = TRUE
				break
		if(!inserted)
			sorted_list[cache_key] = metadollar_leaderboard[cache_key]
	metadollar_leaderboard = sorted_list

/datum/controller/subsystem/metadollars/proc/get_leaderboard_ui_data(max_entries = 5)
	var/list/out = list()
	var/position = 0
	for(var/key in metadollar_leaderboard)
		position++
		out += list(list("name" = key, "amount" = metadollar_leaderboard[key]))
		if(position >= max_entries)
			break
	return out

/datum/controller/subsystem/metadollars/proc/wipe_all_metadollars()
	metadollar_amount_cache = list()
	metadollar_leaderboard = list()
	save_metadollar_leaderboard()
	if(!fexists("data/player_saves"))
		return
	for(var/letterdir in flist("data/player_saves/"))
		var/prefix = "data/player_saves/[letterdir]"
		if(!fexists(prefix))
			continue
		for(var/sub in flist(prefix))
			var/json_path = "[prefix]/[sub]/metadollars.json"
			if(fexists(json_path))
				fdel(json_path)

/proc/metadollar_living_multiplier(mob/living/L)
	if(!L?.mind)
		return 1
	var/datum/mind/M = L.mind
	if(M.assigned_role && (M.assigned_role in GLOB.command_positions))
		return 2
	return 1

/datum/controller/subsystem/metadollars/proc/on_living_tick(client/C, minutes)
	if(!C?.ckey || !C.prefs || minutes <= 0)
		return
	if(!isliving(C.mob) || C.mob.stat == DEAD)
		return
	if(C.mob.key != C.ckey)
		return
	round_shift_minutes[C.ckey] = (round_shift_minutes[C.ckey] || 0) + minutes
	var/mult = metadollar_living_multiplier(C.mob)
	// Приоритетная роль
	if(C.mob?.mind?.job_priority_boost)
		mult *= 2
	var/old_living = 0
	if(C.prefs.exp)
		old_living = text2num(C.prefs.exp[EXP_TYPE_LIVING])
	var/newbie_mult = (old_living < 6000) ? 2 : 1
	C.prefs.metadollar_minute_pool += minutes * mult * newbie_mult
	var/granted = 0
	while(C.prefs.metadollar_minute_pool >= 60)
		C.prefs.metadollar_minute_pool -= 60
		granted++
	if(!granted)
		return
	add_amount(C, granted, "living")

/datum/controller/subsystem/metadollars/proc/add_amount(client/C, amount, category)
	if(!istype(C, /client) || !C.ckey || !C.prefs || amount <= 0)
		return
	metadollar_adjust(amount, C.ckey, C.key)
	var/ck = C.ckey
	LAZYINITLIST(round_earnings[ck])
	if(!round_earnings[ck][category])
		round_earnings[ck][category] = 0
	round_earnings[ck][category] += amount
	round_earnings[ck]["total"] = (round_earnings[ck]["total"] || 0) + amount
	if(category == "living")
		// Остаток минут до М$ (баланс уже в metadollars.json) уезжает с ближайшей записью префов.
		C.prefs.save_single_pref("metadollar_minute_pool", C.prefs.metadollar_minute_pool, lazy = TRUE)
	if(category == "living" && isliving(C.mob))
		to_chat(C.mob, span_purple("Вы получили [amount] М$ за работу."))
		SEND_SOUND(C.mob, sound('sound/machines/terminal_success.ogg', volume = 35))

/datum/controller/subsystem/metadollars/proc/count_completed_station_goals()
	. = 0
	if(!SSticker?.mode?.station_goals?.len)
		return
	for(var/datum/station_goal/G in SSticker.mode.station_goals)
		if(G.check_completion())
			.++

/datum/controller/subsystem/metadollars/proc/cc_station_goals_metadollars(completed_goals)
	if(completed_goals > 0)
		return 2 * completed_goals
	return 0

/datum/controller/subsystem/metadollars/proc/cc_total_payout_for_mob(mob/M, completed_goals)
	var/goals_part = cc_station_goals_metadollars(completed_goals)
	var/role_part = isliving(M) ? metadollar_living_multiplier(M) : 1
	return goals_part + role_part

/datum/controller/subsystem/metadollars/proc/potential_antag_metadollars(datum/mind/M)
	. = 0
	if(!M)
		return
	for(var/datum/antagonist/A in GLOB.antagonists)
		if(A.owner != M)
			continue
		if(!A.objectives.len)
			continue
		for(var/datum/objective/O in A.objectives)
			if(O.check_completion())
				. += 2

/datum/controller/subsystem/metadollars/proc/apply_round_end_rewards()
	for(var/ckey in round_shift_minutes)
		var/full_shift_hours = floor(round_shift_minutes[ckey] / (1 HOURS))
		if(full_shift_hours <= 0)
			continue
		var/client/C = GLOB.directory[ckey]
		if(C?.prefs)
			add_amount(C, full_shift_hours, "shift_hours")
		else
			metadollar_adjust(full_shift_hours, ckey)

	var/completed_station_goals = count_completed_station_goals()

	for(var/ckey in GLOB.joined_player_list)
		var/client/C = GLOB.directory[ckey]
		if(!C?.prefs)
			continue
		var/mob/M = C.mob
		if(!M?.mind)
			continue
		if(EMERGENCY_ESCAPED_OR_ENDGAMED && M.stat != DEAD && !isbrain(M) && M.onCentCom())
			add_amount(C, cc_total_payout_for_mob(M, completed_station_goals), "cc")

	for(var/datum/antagonist/A in GLOB.antagonists)
		if(!A.owner)
			continue
		var/client/C = GLOB.directory[ckey(A.owner.key)]
		if(!C?.prefs)
			continue
		if(!A.objectives.len)
			continue
		for(var/datum/objective/O in A.objectives)
			if(O.check_completion())
				add_amount(C, 2, "antag")

	for(var/joined_ckey in collect_relief_bonuses(EMERGENCY_ESCAPED_OR_ENDGAMED))
		log_game("METADOLLARS RELIEF: [joined_ckey] получает [METADOLLARS_RELIEF_BONUS] М$ за вход в пустой отдел")
		var/client/C = GLOB.directory[joined_ckey]
		if(C?.prefs)
			add_amount(C, METADOLLARS_RELIEF_BONUS, "relief")
		else
			metadollar_adjust(METADOLLARS_RELIEF_BONUS, joined_ckey)

/// Летджойн в пустой отдел: бонус заработан, если через 30 минут игрок жив и в этом теле или дожил так до эвакуации.
/datum/relief_join
	var/ckey
	var/datum/weakref/body_ref
	var/earned = FALSE
	var/paid = FALSE
	var/check_timer

/datum/relief_join/proc/body_alive_and_played()
	var/mob/living/body = body_ref?.resolve()
	return !QDELETED(body) && body.stat != DEAD && body.ckey == ckey

/datum/controller/subsystem/metadollars/proc/note_relief_join(mob/living/body)
	var/joined_ckey = body?.ckey
	if(!joined_ckey)
		return
	var/datum/relief_join/join = relief_joins[joined_ckey]
	if(join)
		if(join.earned || join.paid)
			return
		deltimer(join.check_timer)
	join = new
	join.ckey = joined_ckey
	join.body_ref = WEAKREF(body)
	join.check_timer = addtimer(CALLBACK(src, PROC_REF(check_relief_join), joined_ckey), METADOLLARS_RELIEF_MIN_TIME, TIMER_STOPPABLE)
	relief_joins[joined_ckey] = join
	to_chat(body, span_boldnotice("Вы вошли в пустой отдел. Продержитесь в смене [METADOLLARS_RELIEF_MIN_TIME / (1 MINUTES)] минут или до эвакуации, и в конце раунда получите [METADOLLARS_RELIEF_BONUS] М$."))

/datum/controller/subsystem/metadollars/proc/check_relief_join(joined_ckey)
	var/datum/relief_join/join = relief_joins[joined_ckey]
	if(!join || join.earned)
		return
	join.check_timer = null
	if(join.body_alive_and_played())
		join.earned = TRUE
	else
		relief_joins -= joined_ckey

/// ckey тех, кому положен бонус за вход в пустой отдел; каждый попадает сюда один раз за раунд.
/datum/controller/subsystem/metadollars/proc/collect_relief_bonuses(evacuated)
	. = list()
	for(var/joined_ckey in relief_joins)
		var/datum/relief_join/join = relief_joins[joined_ckey]
		if(join.paid || !(join.earned || (evacuated && join.body_alive_and_played())))
			continue
		join.paid = TRUE
		. += joined_ckey

/datum/controller/subsystem/metadollars/proc/metadollar_roundend_missed_html(client/C, mob/M, list/E)
	if(!C?.prefs || !M?.mind || isnewplayer(M))
		return ""
	var/list/missed = list()
	var/completed_goals = count_completed_station_goals()
	var/cc_pay = cc_total_payout_for_mob(M, completed_goals)
	var/goals_part = cc_station_goals_metadollars(completed_goals)
	var/got_cc = E["cc"] || 0
	var/esc_ok = EMERGENCY_ESCAPED_OR_ENDGAMED

	if(esc_ok)
		var/missed_cc = max(0, cc_pay - got_cc)
		if(missed_cc > 0)
			var/list/reasons = list()
			if(!(C.ckey in GLOB.joined_player_list))
				reasons += "вы не входили в список экипажа этого раунда"
			if(M.stat == DEAD || isbrain(M))
				reasons += "персонаж не жив или остался только мозг"
			else if(!M.onCentCom())
				reasons += "персонаж не на площадке Центрального Командования в конце раунда"
			if(length(reasons))
				missed += "Недополучено <b>[missed_cc] М$</b> за эвакуацию на ЦК (из <b>[cc_pay] М$</b> для вашей роли: цели смены + надбавка по роли 1–2 М$). Причина: [reasons.Join("; ")]."
			else
				missed += "Недополучено <b>[missed_cc] М$</b> за эвакуацию на ЦК при том, что условия, казалось бы, выполнены — если это ошибка, сообщите администрации."
	else if(!esc_ok)
		if(completed_goals > 0)
			var/cc_min = goals_part + 1
			var/cc_max = goals_part + 2
			missed += "Бонус за ЦК (цели смены + 1–2 М$ по роли: командование — 2; остальные — 1), всего от <b>[cc_min]</b> до <b>[cc_max] М$</b>, <b>не начислялся</b>: эвакуация не в режиме успешного побега (шаттл не ушёл как «побег» / не конец игры по эвакуации)."
		else if(M.stat != DEAD && !isbrain(M) && M.onCentCom())
			var/role_only = isliving(M) ? metadollar_living_multiplier(M) : 1
			missed += "Бонус <b>[role_only] М$</b> за прибытие живым на ЦК (по роли: командование — 2; остальные — 1) <b>не начислён</b>: эвакуация не в режиме успешного побега, поэтому выплата не производилась."

	var/potential_antag = potential_antag_metadollars(M.mind)
	var/got_antag = E["antag"] || 0
	var/missed_antag = max(0, potential_antag - got_antag)
	if(missed_antag > 0)
		missed += "Недополучено <b>[missed_antag] М$</b> за выполненные цели антагониста (ожидалось до <b>[potential_antag] М$</b>; начислено <b>[got_antag] М$</b>)."

	if(!length(missed))
		return ""
	return "<div class='panel clockborder'><span class='header'>Метадоллары: недополучено</span><br><small>[missed.Join("<br>")]</small></div>"

/datum/controller/subsystem/metadollars/proc/personal_roundend_html(client/C)
	if(!C?.ckey)
		return ""
	var/list/chunks = list()
	if(metadollar_burn_round_notice)
		chunks += "<div class='panel redborder'><span class='header'>Сжигание метадолларов</span><br>[html_encode(metadollar_burn_round_notice)]</div>"
	var/list/E = round_earnings[C.ckey]
	if(!E)
		E = list()
	var/total = E["total"] || 0
	var/balance = get_metadollars(C.ckey)
	if(total > 0)
		var/list/lines = list()
		if(E["living"])
			lines += "За время на станции: <b>[E["living"]]</b> М$"
		if(E["shift_hours"])
			lines += "За полные часы активной смены: <b>[E["shift_hours"]]</b> М$"
		if(E["cc"])
			lines += "Эвакуация на ЦК (цели смены + роль): <b>[E["cc"]]</b> М$"
		if(E["antag"])
			lines += "Цели антагониста: <b>[E["antag"]]</b> М$"
		if(E["voucher"])
			lines += "Получено обменом: <b>[E["voucher"]]</b> М$"
		if(E["relief"])
			lines += "Вход в пустой отдел: <b>[E["relief"]]</b> М$"
		if(E["ruin_vip"])
			lines += "VIP-эвакуация (возвращение на ЦК): <b>[E["ruin_vip"]]</b> М$"
		if(E["ruin_headhunt"])
			lines += "Охота за головами (выживание): <b>[E["ruin_headhunt"]]</b> М$"
		if(E["mesa_boss"])
			lines += "Боссы ИhateGordon: <b>[E["mesa_boss"]]</b> М$"
		if(C.mob?.mind?.job_priority_boost)
			lines += "Роль была приоритетной на момент входа: ставка М$ за время на станции <b>×2</b>"
		chunks += "<div class='panel stationborder'><span class='header'>Метадоллары за раунд</span><br>Всего начислено: <b>[total] М$</b>.<br><small>[lines.Join("<br>")]</small><br>Текущий баланс: <b>[balance] М$</b>.</div>"
	var/missed_block = metadollar_roundend_missed_html(C, C.mob, E)
	if(missed_block)
		if(total <= 0)
			missed_block += "<br><small>Текущий баланс: <b>[balance] М$</b>.</small>"
		chunks += missed_block
	if(!length(chunks))
		return ""
	return chunks.Join("")

/proc/bm_metadollar_global_burn(mob/initiator)
	if(SSmetadollars)
		SSmetadollars.wipe_all_metadollars()
		SSmetadollars.round_earnings = list()
	var/notice = "В этом раунде активирован протокол «Пепелище»: обнулены все метадолларовые балансы."
	if(initiator)
		notice += " Инициатор: [initiator.real_name] ([initiator.ckey])."
	if(SSmetadollars)
		SSmetadollars.metadollar_burn_round_notice = notice

/proc/bm_deliver_metadollar_purchases(mob/living/carbon/human/H, client/C)
	if(!H || !C?.prefs)
		return
	if(!LAZYLEN(C.prefs.metadollar_pending_items))
		return
	var/obj/item/storage/backpack = H.get_item_by_slot(ITEM_SLOT_BACK)
	var/did_any = FALSE
	for(var/path_text in C.prefs.metadollar_pending_items)
		var/path = text2path(path_text)
		if(!ispath(path, /obj/item))
			continue
		var/turf/T = get_turf(H)
		var/list/before_on_turf = list()
		for(var/obj/item/pre_existing in T)
			before_on_turf[pre_existing] = TRUE
		var/obj/item/I = new path(T)
		if(QDELETED(I))
			for(var/obj/item/candidate in T)
				if(before_on_turf[candidate] || QDELETED(candidate))
					continue
				I = candidate
				break
		if(QDELETED(I) || !istype(I, /obj/item))
			continue
		if(istype(I, /obj/item/coin/antagtoken/metashop))
			var/obj/item/coin/antagtoken/metashop/MS = I
			MS.metashop_purchaser_ckey = C.ckey
		did_any = TRUE
		if(istype(backpack))
			if(!SEND_SIGNAL(backpack, COMSIG_TRY_STORAGE_INSERT, I, null, TRUE, TRUE))
				if(!H.put_in_hands(I))
					I.forceMove(get_turf(H))
		else if(!H.put_in_hands(I))
			I.forceMove(get_turf(H))
	if(did_any)
		C.prefs.metadollar_pending_items.Cut()
		C.prefs.save_preferences()
		to_chat(H, span_notice("В рюкзаке оказались предметы, заказанные в метамагазине."))
