GLOBAL_VAR_INIT(econ_contract_uid, 0)

/datum/econ_contract
	var/uid
	var/department_id
	var/title = "Контракт"
	var/desc = ""
	var/reward = 1000
	var/urgent = FALSE
	var/deadline = 0
	var/created = 0
	var/datum/bank_account/taker
	var/taken_at = 0
	var/completed = FALSE
	/// Работа всего отдела без исполнителя: контракт не берут, долю награды делят участники
	var/takeable = TRUE
	/// Бюджет уже получил оплату самой работы: награду целиком делят люди, отделу ничего
	var/people_only = FALSE
	/// Особый заказ ЦК: не сменяется ротацией и не занимает место на доске отдела
	var/pinned = FALSE
	/// Личный заказ: виден и доступен только этому счёту
	var/datum/bank_account/owner
	/// Номер счёта -> вклад в контракт, пока у него нет исполнителя
	var/list/contributions
	/// Эстафета отделов, этапом которой выставлен контракт
	var/datum/econ_relay/relay
	/// Почему контракт снимают: её называет эстафета, если это её этап
	var/removal_reason

/datum/econ_contract/New(department_id)
	uid = ++GLOB.econ_contract_uid
	src.department_id = department_id
	created = world.time

/datum/econ_contract/Destroy()
	if(relay)
		var/datum/econ_relay/lost = relay
		relay = null
		lost.stage_lost(src, removal_reason)
	release_taker()
	set_owner(null)
	SSeconomy.loose_contracts -= src
	var/datum/economy_department/department = SSeconomy.get_department(department_id)
	department?.contracts -= src
	return ..()

/// Снимает контракт по правилам доски: reason - "late", "expired", "rotation" или "reset".
/datum/econ_contract/proc/withdraw(reason)
	removal_reason = reason
	qdel(src)

/datum/econ_contract/proc/payout()
	return round(reward * (urgent ? SSeconomy.settings.contract_urgent_mult : 1))

/// Что контракт заплатит при выполнении: этап эстафеты - с её премией и в пределах потолка.
/datum/econ_contract/proc/final_payout()
	return relay ? relay.stage_payout(src) : payout()

/// "department", "personal", "chain", "relay", "incident" или "crew": как контракт показан на доске.
/datum/econ_contract/proc/kind()
	if(relay)
		return "relay"
	return owner ? "personal" : "department"

/// Занимает ли контракт одно из мест доски отдела: особые заказы ЦК и аварии - сверх них.
/datum/econ_contract/proc/occupies_slot()
	return !pinned

/// Ключ лимита повторов: один и тот же заказ одному человеку за смену. null - без лимита.
/datum/econ_contract/proc/repeat_key()
	return type

/// Счёт уже выполнил этот заказ столько раз за смену, сколько позволяет contract_repeat_per_person. Работу всего отдела лимит не трогает.
/datum/econ_contract/proc/repeats_exhausted(datum/bank_account/account)
	var/limit = SSeconomy.settings.contract_repeat_per_person
	var/key = repeat_key()
	return !!(takeable && limit && key && account?.contract_repeats?[key] >= limit)

/// Заказ выполнен: повтор пишется взявшему, а без него - каждому участнику.
/datum/econ_contract/proc/note_repeats()
	var/key = repeat_key()
	if(!takeable || !key)
		return
	if(taker)
		taker.note_contract_repeat(key)
		return
	for(var/number in contributions)
		var/datum/bank_account/account = SSeconomy.find_account(text2num(number))
		account?.note_contract_repeat(key)

/// Вклад этого счёта в контракт без исполнителя не засчитывается: заказ он уже выполнил до лимита.
/datum/econ_contract/proc/refuses_contribution(datum/bank_account/account)
	return !taker && repeats_exhausted(account)

/// Контракт начат: у него есть прогресс или он - не первый этап эстафеты. Начатый живёт дольше и не снимается сбросом доски.
/datum/econ_contract/proc/started()
	return has_progress() || (relay && relay.stage > 1)

/datum/econ_contract/proc/visible_to(datum/bank_account/account)
	return !owner || owner == account

/// Процент награды, который получает взявший контракт.
/datum/econ_contract/proc/performer_share()
	return owner ? SSeconomy.settings.contract_personal_share : SSeconomy.settings.contract_performer_share

/datum/econ_contract/proc/set_owner(datum/bank_account/account)
	if(owner)
		UnregisterSignal(owner, COMSIG_PARENT_QDELETING)
	owner = account
	if(owner)
		RegisterSignal(owner, COMSIG_PARENT_QDELETING, PROC_REF(on_owner_deleted))

/datum/econ_contract/proc/on_owner_deleted(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/// Почему счёт не может взять контракт, или null.
/datum/econ_contract/proc/take_refusal(datum/bank_account/account)
	if(!account)
		return "Нет банковского счёта."
	if(account.offstation)
		return "Контракты NT берут только счета экипажа станции."
	if(completed || QDELETED(src))
		return "Контракт уже закрыт."
	if(!takeable)
		return "Этот контракт выполняет весь отдел, его не берут."
	if(owner && owner != account)
		return "Это чужой личный заказ."
	if(taker)
		return "Контракт уже взят."
	if(repeats_exhausted(account))
		return "Этот заказ вы за смену уже выполнили столько раз, сколько можно одному человеку ([SSeconomy.settings.contract_repeat_per_person]). Возьмите другой."
	var/slots = account.contract_slots()
	if(length(SSeconomy.contracts_taken_by(account)) >= slots)
		return "У вас уже взято контрактов: [slots] из [slots]. Больше одновременно позволяет репутация подрядчика."
	if(!COOLDOWN_FINISHED(account, contract_drop_cooldown))
		return "После отказа от контракта новый можно взять через [DisplayTimeText(COOLDOWN_TIMELEFT(account, contract_drop_cooldown), 1)]."

/datum/econ_contract/proc/take(datum/bank_account/account)
	if(take_refusal(account))
		return FALSE
	taker = account
	taken_at = world.time
	contributions = null
	// Личный заказ и так уходит вместе со счётом владельца
	if(taker != owner)
		RegisterSignal(taker, COMSIG_PARENT_QDELETING, PROC_REF(on_taker_deleted))
	if(!deadline)
		set_deadline(world.time + ECON_CONTRACT_TAKEN_TIME)
	log_econ("[account.account_holder] ([account.account_id]) взял контракт #[uid] \"[title]\"[department_id ? " отдела [department_id]" : ""]")
	return TRUE

/// Исполнитель отказывается: неначатый контракт уходит с доски, начатый и этап эстафеты снова свободны. Срок от взятия снимается, у срочного остаётся свой.
/datum/econ_contract/proc/drop(datum/bank_account/account)
	if(completed || !account || taker != account)
		return FALSE
	log_econ("[account.account_holder] ([account.account_id]) отказался от контракта #[uid] \"[title]\"[department_id ? " отдела [department_id]" : ""]")
	release_taker()
	COOLDOWN_START(account, contract_drop_cooldown, ECON_CONTRACT_DROP_COOLDOWN)
	account.adjust_contract_rep(-ECON_CONTRACT_REP_DROP)
	after_drop()
	return TRUE

/datum/econ_contract/proc/after_drop()
	if(relay)
		relay.stage_released(src)
		return
	if(!urgent)
		deadline = 0
	if(!started())
		qdel(src)

/datum/econ_contract/proc/release_taker()
	if(!taker)
		return
	if(taker != owner)
		UnregisterSignal(taker, COMSIG_PARENT_QDELETING)
	taker = null
	taken_at = 0

/datum/econ_contract/proc/on_taker_deleted(datum/source)
	SIGNAL_HANDLER
	release_taker()
	relay?.stage_released(src)

/datum/econ_contract/proc/has_progress()
	return FALSE

/// Когда ротация снимет контракт: ничей и не особый, начатый - через ECON_CONTRACT_STALE_ROTATIONS возрастов, этап эстафеты - в срок этапа. null - не снимет.
/datum/econ_contract/proc/rotation_due_at()
	if(taker || pinned)
		return null
	if(relay)
		return relay.stage_due_at()
	return created + SSeconomy.contract_rotation_age() * (started() ? ECON_CONTRACT_STALE_ROTATIONS : 1)

/datum/econ_contract/proc/is_expired()
	return deadline && world.time > deadline

/// Срок снимает контракт сразу, а не на ближайшем тике экономики раз в несколько минут.
/datum/econ_contract/proc/set_deadline(time)
	deadline = time
	addtimer(CALLBACK(src, PROC_REF(expire)), max(time - world.time, 0) + 1, TIMER_STOPPABLE)

/datum/econ_contract/proc/expire()
	if(completed || QDELETED(src) || !is_expired())
		return
	if(taker)
		taker.bank_card_talk("Срок контракта \"[title]\" истёк, контракт снят.")
		taker.adjust_contract_rep(-ECON_CONTRACT_REP_EXPIRED)
	withdraw(taker ? "late" : "expired")

/// Вклад в контракт без исполнителя: по нему участники делят свою долю награды.
/datum/econ_contract/proc/note_contribution(mob/performer, units = 1)
	if(taker || units <= 0)
		return
	var/datum/bank_account/account = econ_account_of(performer)
	if(!account || account.offstation || !(account in SSeconomy.bank_accounts))
		return
	LAZYINITLIST(contributions)
	contributions["[account.account_id]"] += units

/// Кому из людей и сколько причитается из награды total: исполнителю его доля, без исполнителя - участникам по вкладу, а у работы всего отдела без записанных участников - поровну отделу на смене.
/datum/econ_contract/proc/reward_shares(total)
	. = list()
	if(taker)
		.[taker] = round(total * performer_share() / 100)
		return
	var/weight = 0
	var/list/accounts = list()
	for(var/number in contributions)
		var/datum/bank_account/account = SSeconomy.find_account(text2num(number))
		if(!account)
			continue
		accounts[account] = contributions[number]
		weight += contributions[number]
	if(!weight && !takeable)
		var/datum/economy_department/department = SSeconomy.get_department(department_id)
		for(var/datum/bank_account/member as anything in department?.staff_accounts())
			if(member.state == ACCOUNT_ACTIVE)
				accounts[member] = 1
				weight++
	if(!weight)
		return
	var/pool = people_only ? total : round(total * SSeconomy.settings.contract_team_share / 100)
	for(var/datum/bank_account/account as anything in accounts)
		var/share = round(pool * accounts[account] / weight)
		if(share > 0)
			.[account] = share

/// Выплачивает награду total: людям их доли с налогом, остальное отделу. Исполнителю сверху - надбавка NT за репутацию.
/datum/econ_contract/proc/pay_reward(total, mob/performer)
	var/list/shares = reward_shares(total)
	var/to_people = 0
	for(var/datum/bank_account/account as anything in shares)
		to_people += shares[account]
	var/paid = people_only ? to_people : total
	if(!people_only)
		var/datum/economy_department/department = SSeconomy.get_department(department_id)
		department?.account.credit(total - to_people, ECON_CONTRACT, performer, "Контракт: [title]")
	for(var/datum/bank_account/account as anything in shares)
		var/share = shares[account]
		var/bonus = account == taker ? round(share * account.contract_rank_bonus() / 100) : 0
		paid += bonus
		var/net = SSeconomy.pay_personal(null, account, share + bonus, ECON_CONTRACT, performer, "Контракт: [title]")
		account.bank_card_talk("Контракт \"[title]\": [share] кр.[bonus ? " и [bonus] кр. надбавки за репутацию" : ""] до налога, на руки [net] кр.", balloon = net ? "контракт +[net] кр" : null)
	SSmarket?.apply_work(STOCK_WORK_CONTRACTS, paid)
	return to_people

/// Сколько репутации подрядчика даёт закрытие контракта.
/datum/econ_contract/proc/rep_value()
	return urgent ? 2 : 1

/datum/econ_contract/proc/complete(mob/performer)
	if(completed)
		return
	completed = TRUE
	var/total = final_payout()
	var/to_people = pay_reward(total, performer)
	taker?.contract_done(rep_value())
	note_repeats()
	log_econ("Контракт #[uid] \"[title]\" отдела [department_id] выполнен[performer ? " ([key_name(performer)])" : ""]: [total] кр., [taker ? "исполнителю" : "людям"] [to_people][people_only ? ", бюджету ничего: работа уже оплачена" : ""]")
	relay?.stage_done(src, total)
	qdel(src)

/datum/econ_contract/proc/progress_text()
	return ""

/datum/econ_contract/proc/ui_entry()
	var/datum/economy_department/department = SSeconomy.get_department(department_id)
	var/due = rotation_due_at()
	. = list(
		"uid" = uid,
		"kind" = kind(),
		"department" = department_id,
		"department_name" = department?.name || department_id,
		"title" = title,
		"desc" = desc,
		"reward" = final_payout(),
		"share" = performer_share(),
		"urgent" = urgent,
		"time_left" = deadline ? max(round((deadline - world.time) / (1 SECONDS)), 0) : null,
		"taken_by" = taker?.account_holder,
		"taker_id" = taker?.account_id,
		"takeable" = takeable,
		"people_only" = people_only,
		"special" = pinned,
		"rotates_in" = isnull(due) ? null : max(round((due - world.time) / (1 SECONDS)), 0),
		"started" = started(),
		"progress" = progress_text(),
		"contributors" = taker ? 0 : length(contributions),
	)
	if(relay)
		.["stage"] = relay.stage
		.["stages"] = length(relay.stages)
		.["relay_title"] = relay.title
		.["relay_label"] = relay.stage_label(relay.stage)
		.["relay_next"] = relay.next_labels()
		.["relay_minutes"] = relay.stage_minutes_left()
		.["chain_bonus"] = SSeconomy.settings.contract_chain_bonus
		.["chain_cap"] = SSeconomy.settings.contract_chain_reward_cap

/// Контракты, которые видит счёт: доски отделов, объявления экипажа и свои личные заказы. Свободный заказ, который счёт уже выполнил до лимита, помечен.
/proc/econ_contract_entries(datum/bank_account/account)
	. = list()
	for(var/datum/econ_contract/contract as anything in SSeconomy.all_contracts())
		if(!contract.visible_to(account))
			continue
		var/list/entry = contract.ui_entry()
		if(!contract.taker && contract.repeats_exhausted(account))
			entry["repeat_capped"] = TRUE
		. += list(entry)

/proc/econ_contracts_ui_data(mob/user, datum/bank_account/account)
	if(!account)
		account = econ_account_of(user)
	var/datum/economy_settings/settings = SSeconomy.settings
	SSeconomy.ensure_personal_offers(account)
	return list(
		"contracts" = econ_contract_entries(account),
		"partner_offers" = econ_pad_offers_ui(),
		"my_account" = account?.account_id,
		"my_name" = account?.account_holder,
		"performer_share" = settings.contract_performer_share,
		"team_share" = settings.contract_team_share,
		"repeat_limit" = settings.contract_repeat_per_person,
		"drop_cooldown" = round(ECON_CONTRACT_DROP_COOLDOWN / (1 MINUTES)),
		"rank" = account?.contract_rank_data(),
		"reroll_left" = account ? CEILING(COOLDOWN_TIMELEFT(account, contract_reroll_cooldown) / (1 SECONDS), 1) : 0,
		"board_resets" = econ_contract_resets_ui(user),
		"crew_request" = list(
			"min" = settings.crew_request_min,
			"max" = settings.crew_request_max,
			"title_max" = ECON_CREW_REQUEST_TITLE_MAX,
			"desc_max" = ECON_CREW_REQUEST_DESC_MAX,
			"minutes" = round(ECON_CREW_REQUEST_TIME / (1 MINUTES)),
			"accept_minutes" = round(ECON_CREW_REQUEST_ACCEPT_TIME / (1 MINUTES)),
		),
	)

/proc/econ_contract_uid(uid)
	if(istext(uid))
		uid = text2num(uid)
	return isnum(uid) ? SSeconomy.contract_by_uid(uid) : null

/// Берёт контракт uid на account, по умолчанию на счёт пользователя. Возвращает list(взят ли, ответ игроку).
/proc/econ_try_take_contract(mob/user, uid, datum/bank_account/account)
	var/datum/econ_contract/contract = econ_contract_uid(uid)
	if(!account)
		account = econ_account_of(user)
	var/refusal = contract ? contract.take_refusal(account) : "Контракт уже снят с доски."
	if(refusal || !contract.take(account))
		return list(FALSE, refusal || "Контракт не взят.")
	return list(TRUE, contract.taken_text())

/datum/econ_contract/proc/taken_text()
	return "Контракт \"[title]\" закреплён за вами. Ваша доля - [performer_share()]% награды."

/// Отказ от своего контракта uid. Возвращает list(снят ли, ответ игроку).
/proc/econ_try_drop_contract(mob/user, uid, datum/bank_account/account)
	var/datum/econ_contract/contract = econ_contract_uid(uid)
	if(!account)
		account = econ_account_of(user)
	if(!contract)
		return list(FALSE, "Контракт уже снят с доски.")
	var/title = contract.title
	if(!contract.drop(account))
		return list(FALSE, "Это не ваш контракт.")
	return list(TRUE, "Вы отказались от контракта \"[title]\". Новый контракт можно взять через [DisplayTimeText(ECON_CONTRACT_DROP_COOLDOWN)], репутация подрядчика снижена.")

/// Любое действие доски контрактов от счёта account (по умолчанию - счёт пользователя). null, если действие не про контракты, иначе list(удалось ли, ответ игроку).
/proc/econ_contract_act(mob/user, action, list/params, datum/bank_account/account)
	if(!account)
		account = econ_account_of(user)
	switch(action)
		if("take")
			return econ_try_take_contract(user, params["uid"], account)
		if("drop")
			return econ_try_drop_contract(user, params["uid"], account)
		if("reroll")
			return SSeconomy.reroll_personal_offers(account)
		if("board_reset")
			return econ_contract_reset_act(user, params["department"])
		if("crew_post")
			return econ_post_crew_request(user, account, params["title"], params["desc"], params["reward"])
		if("crew_report", "crew_accept", "crew_reject", "crew_cancel")
			return econ_crew_request_act(account, action, params["uid"])
	return null

/// Действие доски с консоли: ответ - в чат пользователю, со звуком машины. TRUE, если действие было про контракты.
/proc/econ_contract_console_act(mob/user, action, list/params, obj/machinery/machine)
	var/list/result = econ_contract_act(user, action, params)
	if(!result)
		return FALSE
	econ_contract_answer(user, result, machine)
	return TRUE

/proc/econ_contract_answer(mob/user, list/result, obj/machinery/machine)
	var/answer = result[2]
	if(!result[1])
		to_chat(user, span_warning(answer))
		playsound(machine, 'sound/machines/synth_no.ogg', 30, TRUE)
		return FALSE
	to_chat(user, span_notice(answer))
	playsound(machine, 'sound/machines/synth_yes.ogg', 30, TRUE)
	return TRUE

/// Строка осмотра пульта и пада: подробности - в справке окна, а не стеной в чат.
/proc/econ_contracts_examine_note()
	return "Контракты, их награды, объявления экипажа и спецзаказы партнёров - в окне; там же можно попросить экипаж о помощи. Как всё устроено - кнопка \"?\" у раздела \"Контракты NT\"."

/// Справка контрактов по темам: list(title, icon, lines), по одной мысли в пункте.
/proc/econ_contracts_help_topics()
	var/datum/economy_settings/settings = SSeconomy.settings
	var/rotation_minutes = round(settings.contract_rotation_ticks * SSeconomy.wait / (1 MINUTES))
	. = list()
	. += list(list("title" = "Как выполнить", "icon" = "clipboard-check", "lines" = list(
		"Поставка: положите нужное на пад подработки на станции и отправьте с пульта или отгрузите шаттлом снабжения.",
		"Деятельность: наберите работу отдела до срока. Награда - сверх обычной оплаты этой работы, [settings.contract_work_mult * 100]% её цены по прайсу.",
		"Авария: после пробоя, пожара, метеоров или обесточки инженерии выставляется контракт. Брать его не нужно - он закроется сам, когда отсеки снова будут в порядке. Выключенный вручную щиток и временный сбой сети аварией не считаются.",
		"Массовые пострадавшие: когда на станции в крите сразу [ECON_CASUALTIES_MIN] и больше человек, медицине выставляется контракт. Брать его не нужно - он закроется, когда медики выпишут пострадавших.",
		"Обход: сотрудник СБ берёт его и проходит по названным общим отсекам до срока.",
		"Купленное в автоматах и через снабжение не засчитывается. Исключения: помповые дробовики для соответствующего баунти, наполненные вами презервативы из любого источника и пустая тара из автомата с вашим содержимым - стакан со своим коктейлем, шприц со своей кровью.",
	)))
	var/cap = settings.contract_chain_reward_cap
	var/cap_text = cap ? ", а вся она - не больше [cap] кр." : "."
	. += list(list("title" = "Кто сколько получает", "icon" = "coins", "lines" = list(
		"Взявшему - [settings.contract_performer_share]% награды (с налогом), остальное - отделу.",
		"Контракт без исполнителя: [settings.contract_team_share]% награды делят участники по вкладу. Поставка энергии и норма переработки - общая работа отдела, бюджету она уже оплачена: награда за них считается с [settings.contract_team_share]% цены работы, и её поровну делят все в отделе на смене, бюджету ничего. Авария платит [settings.contract_incident_unit_reward] кр. за каждую поломку или пострадавшего, без надбавки срочности: [settings.contract_team_share]% - инженерам на смене поровну или выписавшим медикам по вкладу, остальное - бюджету.",
		"Личный заказ видите только вы: награда меньше, зато вам [settings.contract_personal_share]%. Подборку можно обновить раз в [DisplayTimeText(ECON_CONTRACT_REROLL_COOLDOWN)].",
		"Серия - [ECON_CONTRACT_CHAIN_STAGES] поставки подряд. Каждый этап оплачивается сразу, за последний - премия [settings.contract_chain_bonus]% от суммы этапов[cap_text]",
		"Эстафета - этапы для разных отделов по очереди: ботаника, кухня и бар, химия и медицина, шахта и наука. Каждый этап оплачивается сразу своему отделу, за последний - премия [settings.contract_chain_bonus]% от суммы этапов[cap_text]",
		"Этап эстафеты ждёт свой отдел [rotation_minutes * max(settings.contract_relay_stage_rotations, 1)] мин. Если его не выполнят, эстафета оборвётся, и отдел услышит это по своему каналу[settings.contract_relay_stage_rotations > 1 ? ", а за [rotation_minutes] мин. до этого - предупреждение" : ""]. Взятый этап держит срок взявшего, сорвёт его - эстафета тоже оборвётся. Отказ от этапа эстафету не обрывает: этап снова свободен до своего срока.",
		"Гражданские поделки - ящики, самокаты, наручники и прочее - стоят [round(settings.contract_civilian_mult * 100)]% обычной награды.",
		"Срочный контракт платит [econ_times_text(settings.contract_urgent_mult)] больше, но снимается через [settings.contract_urgent_minutes] мин.",
	)))
	var/list/demand_lines = list("Каждая сдача одного и того же заказа снижает его награду на [settings.contract_repeat_step]%, но не ниже [settings.contract_repeat_floor]%. За [rotation_minutes] мин. спрос возвращается на шаг.")
	if(settings.contract_repeat_per_person)
		demand_lines += "Лимит на человека: один и тот же заказ - [settings.contract_repeat_per_person] за смену, дальше его берут другие."
	. += list(list("title" = "Спрос и смена доски", "icon" = "sync", "lines" = demand_lines + list(
		"Невзятые контракты сменяются через [rotation_minutes] мин., начатые - через [rotation_minutes * ECON_CONTRACT_STALE_ROTATIONS] мин. Отгруженное по снятому контракту не возвращается.",
		"Глава отдела (у снабжения - квартирмейстер), ГП или капитан раз в [DisplayTimeText(ECON_CONTRACT_BOARD_RESET_COOLDOWN)] может сбросить доску отдела: неначатые контракты сменятся новыми. Взятые тоже снимаются, взявшим ничего не будет - репутация цела, новый контракт можно взять сразу.",
		"Сброс не трогает начатые контракты, этапы эстафет со второго, заказы ЦК, свой контракт сбрасывающего и взятые меньше [DisplayTimeText(ECON_CONTRACT_BOARD_RESET_GRACE)] назад. Если взявший не в игре или мёртв, его контракт снимется всё равно. Свободный первый этап эстафеты сброс снимает, и эстафета обрывается.",
	)))
	var/list/reputation_lines = list("Репутация подрядчика растёт за закрытые контракты и падает за отказы и сорванные сроки.")
	reputation_lines += econ_contract_rank_lines()
	reputation_lines += "От взятого контракта можно отказаться: неначатый уйдёт с доски, начатый и этап эстафеты снова станут свободными. Новый контракт отказавшийся возьмёт через [DisplayTimeText(ECON_CONTRACT_DROP_COOLDOWN)]."
	. += list(list("title" = "Репутация и отказ", "icon" = "star", "lines" = reputation_lines))
	. += list(list("title" = "Спецзаказы партнёров", "icon" = "truck-loading", "lines" = list(
		"Сдаются на паде подработки, первая сдача берёт спецзаказ. Контрабандные - только шаттлом снабжения.",
		"Купленное не засчитывается, как и у контрактов: пустую тару из автомата спецзаказ примет, если нужный реагент в неё налили вы.",
		"Оплата за штуки - отделу сдавшего, снабжению сбор [settings.cargo_handling_fee]%, сдавшему лично [settings.contract_team_share]% с налогом. Маржа при выполнении - тому же отделу.",
	)))
	. += list(list("title" = "Объявления экипажа", "icon" = "bullhorn", "lines" = list(
		"Любой может заказать работу у других: награда от [settings.crew_request_min] до [settings.crew_request_max] кр. сразу уходит в депозит.",
		"Исполнитель получает её целиком, когда заказчик примет работу. Сданную работу заказчик принимает или отклоняет за [DisplayTimeText(ECON_CREW_REQUEST_ACCEPT_TIME)], иначе она принята.",
		"Налога и доли отдела с объявлений нет.",
		"Если за [DisplayTimeText(ECON_CREW_REQUEST_ANNOUNCE_DELAY)] объявление никто не взял и заказчик его не снял, о нём коротко сообщает общий радиоканал, без имени заказчика: на всю станцию не чаще раза в [settings.crew_request_announce_minutes] мин., объявления одного заказчика - раз в [settings.crew_request_personal_announce_minutes] мин. С мутом IC объявления не даются. Дать объявление и взять чужое можно в Кошельке на КПК, вкладка «Подработка».",
	)))
