// BLUEMOON ADD - учёт срока отстранения от должности для системы увольнения экипажа.
//
// Срок измеряется в ЧАСАХ ИГРЫ: 10 часов нужно именно отыграть на сервере живым
// персонажем (не в АФК), а не переждать. Каждая минута такой игры списывает
// минуту срока.
//
// Состояние срока хранится в data/dismissal_terms.json, сама блокировка - обычная
// строка в таблице `ban`, поэтому администрация видит её в панели банов и может
// снять обычным Unban. Снятие через панель подхватывается хуком on_ban_lifted().

#define DISMISSAL_TERM_SAVE_FILE "data/dismissal_terms.json"
/// Сколько минут игры нужно отработать по умолчанию: 10 часов.
#define DISMISSAL_TERM_MINUTES 600
/// Как часто сбрасывать прогресс на диск (в минутах игры), чтобы не писать файл каждый тик.
#define DISMISSAL_TERM_SAVE_EVERY 5

/datum/dismissal_term
	var/ban_id = 0
	var/ckey = ""
	var/player_name = ""
	var/job = ""
	var/minutes_total = DISMISSAL_TERM_MINUTES
	var/minutes_left = DISMISSAL_TERM_MINUTES
	var/issued_by = ""
	var/issued_by_ckey = ""
	var/issued_at = ""
	var/reason = ""

/datum/dismissal_term/proc/to_list()
	return list(
		"ban_id" = ban_id,
		"ckey" = ckey,
		"player_name" = player_name,
		"job" = job,
		"minutes_total" = minutes_total,
		"minutes_left" = minutes_left,
		"issued_by" = issued_by,
		"issued_by_ckey" = issued_by_ckey,
		"issued_at" = issued_at,
		"reason" = reason,
	)

/datum/dismissal_term/proc/from_list(list/data)
	// json_decode отдаёт числа числами, а text2num ждёт текст - приводим через интерполяцию.
	ban_id = text2num("[data["ban_id"]]")
	ckey = data["ckey"] || ""
	player_name = data["player_name"] || ""
	job = data["job"] || ""
	minutes_total = text2num("[data["minutes_total"]]") || DISMISSAL_TERM_MINUTES
	minutes_left = text2num("[data["minutes_left"]]")
	if(isnull(minutes_left))
		minutes_left = minutes_total
	issued_by = data["issued_by"] || ""
	issued_by_ckey = data["issued_by_ckey"] || ""
	issued_at = data["issued_at"] || ""
	reason = data["reason"] || ""
	return ban_id

/// Часы срока одной строкой: "7.5 ч.".
/proc/dismissal_hours_text(minutes)
	return "[round(max(0, minutes) / 60, 0.1)] ч."

SUBSYSTEM_DEF(dismissal_terms)
	name = "Dismissal Terms"
	wait = 1 MINUTES
	flags = SS_BACKGROUND
	runlevels = RUNLEVEL_GAME | RUNLEVEL_POSTGAME

	/// ban_id (строкой) -> /datum/dismissal_term
	var/list/records = list()
	var/minutes_since_save = 0

/datum/controller/subsystem/dismissal_terms/Initialize()
	. = ..()
	load_records()
	SSticker.OnRoundstart(CALLBACK(src, PROC_REF(begin_round)))
	SSticker.OnRoundend(CALLBACK(src, PROC_REF(finish_round)))

/// Список активных сроков для конкретного ckey.
/datum/controller/subsystem/dismissal_terms/proc/records_for_ckey(target_ckey)
	. = list()
	if(!target_ckey)
		return
	for(var/ban_id as anything in records)
		var/datum/dismissal_term/term = records[ban_id]
		if(term.ckey == target_ckey)
			. += term

/// Сколько часов осталось по конкретной строке бана (для панели банов), или null.
/datum/controller/subsystem/dismissal_terms/proc/hours_left_for_ban(ban_id)
	var/datum/dismissal_term/term = records["[ban_id]"]
	return term ? round(term.minutes_left / 60, 0.1) : null

/// Загружает сроки из файла. Битые записи молча пропускаются.
/datum/controller/subsystem/dismissal_terms/proc/load_records()
	records = list()
	if(!fexists(DISMISSAL_TERM_SAVE_FILE))
		return
	var/raw = file2text(DISMISSAL_TERM_SAVE_FILE)
	if(!raw)
		return
	var/decoded = json_decode(raw)
	if(!islist(decoded))
		return
	for(var/list/entry in decoded)
		var/datum/dismissal_term/term = new
		if(!term.from_list(entry))
			continue
		records["[term.ban_id]"] = term

/// Сохраняет сроки на диск.
/datum/controller/subsystem/dismissal_terms/proc/save_records()
	var/list/encoded = list()
	for(var/ban_id as anything in records)
		var/datum/dismissal_term/term = records[ban_id]
		encoded += list(term.to_list())
	var/text = json_encode(encoded)
	var/f = file(DISMISSAL_TERM_SAVE_FILE)
	fdel(f)
	WRITE_FILE(f, text)
	minutes_since_save = 0

/datum/controller/subsystem/dismissal_terms/proc/begin_round()
	minutes_since_save = 0
	// Бланки живут один раунд: при старте нового старые серийники недействительны.
	GLOB.crew_dismissal_records = list()
	GLOB.crew_dismissal_serial = 0
	for(var/ban_id as anything in records)
		var/datum/dismissal_term/term = records[ban_id]
		var/client/C = GLOB.directory[term.ckey]
		if(!C)
			continue
		to_chat(C, span_notice("<b>Отстранение от должности:</b> [term.job]. Осталось отбыть: [dismissal_hours_text(term.minutes_left)]. Срок идёт только за активную игру на станции."))

/// Каждую минуту списывает минуту срока у тех, кто реально играет.
/datum/controller/subsystem/dismissal_terms/fire(resumed)
	if(!SSticker.IsRoundInProgress())
		return
	if(!length(records))
		return
	var/changed = FALSE
	for(var/ban_id as anything in records.Copy())
		var/datum/dismissal_term/term = records[ban_id]
		if(!term)
			continue
		if(term.minutes_left <= 0)
			complete_term(term)
			continue
		var/client/C = GLOB.directory[term.ckey]
		if(!C || C.is_afk())
			continue
		var/mob/M = C.mob
		if(!M || !isliving(M) || M.stat == DEAD || isobserver(M) || isnewplayer(M))
			continue
		term.minutes_left = max(0, term.minutes_left - 1)
		changed = TRUE
		if(term.minutes_left <= 0)
			complete_term(term)
	if(!changed)
		return
	minutes_since_save++
	if(minutes_since_save >= DISMISSAL_TERM_SAVE_EVERY)
		save_records()

/// Проверяет, что строка бана, к которой привязан срок, ещё активна.
/datum/controller/subsystem/dismissal_terms/proc/ban_row_active(datum/dismissal_term/term)
	if(!SSdbcore.Connect())
		return TRUE // без БД ничего не доказать, срок не трогаем
	var/datum/db_query/query = SSdbcore.NewQuery(
		"SELECT unbanned, bantype, (expiration_time > Now()) AS not_expired FROM [format_table_name("ban")] WHERE id = :id",
		list("id" = term.ban_id))
	if(!query.warn_execute())
		qdel(query)
		return TRUE
	var/active = FALSE
	if(query.NextRow())
		var/unbanned = text2num(query.item[1])
		var/bantype = query.item[2]
		var/not_expired = text2num(query.item[3])
		active = !unbanned && (bantype == "JOB_PERMABAN" || not_expired)
	qdel(query)
	return active

/datum/controller/subsystem/dismissal_terms/proc/finish_round()
	for(var/ban_id as anything in records.Copy())
		var/datum/dismissal_term/term = records[ban_id]
		if(!term)
			continue
		if(!ban_row_active(term))
			records.Remove("[term.ban_id]")
	save_records()

/// Завершает срок: снимает блокировку и уведомляет игрока.
/datum/controller/subsystem/dismissal_terms/proc/complete_term(datum/dismissal_term/term)
	if(!lift_ban(term, "CrewDismissalAutolift"))
		return
	message_admins("Срок отстранения от должности для [term.ckey] ([term.job]) отбыт полностью и снят автоматически.")
	var/client/C = GLOB.directory[term.ckey]
	if(C)
		to_chat(C, span_notice("<b>Отстранение от должности снято:</b> вы отбыли весь срок."))

/// Снимает блокировку в БД и удаляет срок. Для автоматического снятия by_ckey - служебный.
/datum/controller/subsystem/dismissal_terms/proc/lift_ban(datum/dismissal_term/term, by_ckey = "CrewDismissal")
	if(!term)
		return FALSE
	if(!SSdbcore.Connect())
		return FALSE
	var/datum/db_query/query = SSdbcore.NewQuery({"
		UPDATE [format_table_name("ban")]
		SET unbanned = 1, unbanned_datetime = Now(), unbanned_ckey = :by_ckey,
			unbanned_computerid = '0', unbanned_ip = INET_ATON('0.0.0.0')
		WHERE id = :id AND (unbanned IS NULL OR unbanned = 0)
	"}, list("by_ckey" = by_ckey, "id" = term.ban_id))
	if(!query.warn_execute())
		qdel(query)
		return FALSE
	qdel(query)
	records.Remove("[term.ban_id]")
	save_records()
	jobban_buildcache_for_ckey(term.ckey)
	log_game("Dismissal term for [term.ckey] ([term.job]) lifted by [by_ckey].")
	return TRUE

/// Хук из DB_ban_unban_by_id(): администратор снял бан через панель.
/datum/controller/subsystem/dismissal_terms/proc/on_ban_lifted(ban_id)
	var/key = "[ban_id]"
	var/datum/dismissal_term/term = records[key]
	if(!term)
		return
	records.Remove(key)
	save_records()
	jobban_buildcache_for_ckey(term.ckey)

/// Создаёт обычный JOB_PERMABAN и привязывает к нему срок отработки в минутах.
/datum/controller/subsystem/dismissal_terms/proc/issue(ckey, player_name, job, reason, issuer_ckey, issuer_key, issuer_computerid, issuer_ip, minutes = DISMISSAL_TERM_MINUTES)
	if(!ckey || !job || !SSdbcore.Connect())
		return null
	var/client/target = GLOB.directory[ckey]
	var/target_cid = target?.computer_id || "0"
	var/target_ip = target?.address || "0.0.0.0"
	var/datum/db_query/query = SSdbcore.NewQuery({"
		INSERT INTO [format_table_name("ban")]
			(`bantime`,`server_ip`,`server_port`,`round_id`,`bantype`,`reason`,`job`,`duration`,`expiration_time`,
			`ckey`,`computerid`,`ip`,`a_ckey`,`a_computerid`,`a_ip`,`who`,`adminwho`)
		VALUES (Now(), INET_ATON(:server_ip), :server_port, :round_id, 'JOB_PERMABAN', :reason, :job, -1, Now(),
			:ckey, :cid, INET_ATON(:ip), :a_ckey, :a_cid, INET_ATON(:a_ip), :who, :adminwho)
	"}, list(
		"server_ip" = world.internet_address ? world.internet_address : 0,
		"server_port" = world.port,
		"round_id" = text2num("[GLOB.round_id]") || 0,
		"reason" = reason,
		"job" = job,
		"ckey" = ckey,
		"cid" = target_cid,
		"ip" = target_ip,
		"a_ckey" = issuer_ckey || "CrewDismissal",
		"a_cid" = issuer_computerid || "0",
		"a_ip" = issuer_ip || "0.0.0.0",
		"who" = "[issuer_key || "Crew Dismissal"] (Crew Dismissal)",
		"adminwho" = "[issuer_key || "Crew Dismissal"] (Crew Dismissal)",
	))
	if(!query.warn_execute())
		qdel(query)
		return null
	var/ban_id = query.last_insert_id
	qdel(query)
	var/datum/dismissal_term/term = new
	term.ban_id = ban_id
	term.ckey = ckey
	term.player_name = player_name || ckey
	term.job = job
	term.minutes_total = minutes
	term.minutes_left = minutes
	term.issued_by = issuer_key || "Crew Dismissal"
	term.issued_by_ckey = issuer_ckey || ""
	term.issued_at = SQLtime()
	term.reason = reason
	records["[ban_id]"] = term
	save_records()
	jobban_buildcache_for_ckey(ckey)
	ban_unban_log_save("[issuer_key || "Crew Dismissal"] issued a [dismissal_hours_text(minutes)] dismissal term for [ckey] ([job]). Reason: [reason]")
	return term

#undef DISMISSAL_TERM_SAVE_FILE
#undef DISMISSAL_TERM_MINUTES
#undef DISMISSAL_TERM_SAVE_EVERY
