/// Человек с разумом, ключом и личным счётом.
/datum/unit_test/proc/econ_objective_traitor(key, balance = 0)
	var/mob/living/carbon/human/traitor = allocate(/mob/living/carbon/human)
	traitor.mind_initialize()
	traitor.mind.key = key
	var/datum/bank_account/account = allocate(/datum/bank_account, "Econ Test [key]")
	traitor.account_id = account.account_id
	if(balance)
		econ_test_set_balance(account, balance)
	return traitor

/datum/unit_test/proc/econ_objective_new(objective_type, datum/mind/owner)
	var/datum/objective/economy/objective = new objective_type
	allocated += objective
	objective.owner = owner
	return objective

/// Анонимная карта в руке; её счёт закрывается вместе с тестом.
/datum/unit_test/proc/econ_objective_anon_card(mob/living/carbon/human/holder)
	var/obj/item/anon_account_card/card = allocate(/obj/item/anon_account_card)
	allocated += card.account
	holder.put_in_hands(card)
	return card

/// Цель числится за предателем: так она действующая.
/datum/unit_test/proc/econ_objective_assign(mob/living/carbon/human/person, datum/objective/objective)
	var/datum/antagonist/traitor/antag = person.mind.has_antag_datum(/datum/antagonist/traitor)
	if(!antag)
		econ_test_traitor(person)
		antag = person.mind.has_antag_datum(/datum/antagonist/traitor)
	antag.objectives += objective

/// Экономические цели на настоящей экономике: дела аудита, наличные, шанс и режим раунда возвращаются.
/datum/unit_test/economy_objectives
	abstract_type = /datum/unit_test/economy_objectives
	var/list/saved_flags
	var/saved_cash
	var/saved_chance
	var/saved_round_type
	/// Счёт -> баланс до теста
	var/list/saved_balances = list()

/datum/unit_test/economy_objectives/New()
	. = ..()
	saved_flags = SSeconomy.audit_flags
	SSeconomy.audit_flags = list()
	saved_cash = SSeconomy.cash_account.account_balance
	saved_chance = SSeconomy.settings.traitor_econ_objective_chance
	saved_round_type = GLOB.round_type

/datum/unit_test/economy_objectives/Destroy()
	QDEL_LIST(SSeconomy.audit_flags)
	SSeconomy.audit_flags = saved_flags
	econ_test_set_balance(SSeconomy.cash_account, saved_cash)
	SSeconomy.settings.traitor_econ_objective_chance = saved_chance
	GLOB.round_type = saved_round_type
	for(var/datum/bank_account/account as anything in saved_balances)
		econ_test_set_balance(account, saved_balances[account])
	return ..()

/datum/unit_test/economy_objectives/proc/keep_balance(datum/bank_account/account)
	if(account && !(account in saved_balances))
		saved_balances[account] = account.account_balance

/// Растрата засчитывает только переводы из бюджета, проведённые владельцем цели; зарплата и премия другого главы не в счёт, возврат аудитом отнимает своё.
/datum/unit_test/economy_objectives/embezzle/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestembezzler")
	var/datum/bank_account/own = econ_account_of(traitor)
	own.department_id = ACCOUNT_ENG
	econ_test_badge(traitor, list(ACCESS_CE))
	var/mob/living/carbon/human/other_head = allocate(/mob/living/carbon/human)
	econ_test_badge(other_head, list(ACCESS_CE))
	var/mob/living/carbon/human/auditor = allocate(/mob/living/carbon/human)
	econ_test_badge(auditor, list(ACCESS_HOS))
	var/datum/economy_department/engineering = SSeconomy.get_department(ACCOUNT_ENG)
	for(var/datum/bank_account/budget_account as anything in list(engineering.account, SSeconomy.treasury(), SSeconomy.get_dep_account(ACCOUNT_SEC)))
		keep_balance(budget_account)
	econ_test_set_balance(engineering.account, 50000)

	var/datum/objective/economy/embezzle/objective = econ_objective_new(/datum/objective/economy/embezzle, traitor.mind)
	TEST_ASSERT(objective.forge(), "Растрата не выдана")
	var/budget = SSeconomy.settings.department_start_budget
	TEST_ASSERT(objective.target_amount >= budget * ECON_OBJECTIVE_EMBEZZLE_MIN / 100 && objective.target_amount <= budget * ECON_OBJECTIVE_EMBEZZLE_MAX / 100, "Сумма растраты [objective.target_amount] вне доли бюджета")
	objective.target_department = ACCOUNT_ENG
	var/amount = objective.target_amount

	TEST_ASSERT(SSeconomy.move(engineering.account, own, amount, ECON_WAGE), "Зарплата")
	TEST_ASSERT(engineering.pay_bonus(own, amount, other_head), "Премия от другого главы")
	TEST_ASSERT(!objective.check_completion(), "Зарплата и чужая премия засчитаны как растрата")
	TEST_ASSERT(engineering.pay_bonus(own, amount, traitor), "Премия себе")
	TEST_ASSERT(objective.check_completion(), "Премия себе из бюджета не засчитана")
	TEST_ASSERT(findtext(objective.explanation_text, "выведено [amount] из [amount] кр."), "Итог без прогресса: [objective.explanation_text]")

	var/datum/econ_audit_flag/case
	for(var/datum/econ_audit_flag/flag as anything in SSeconomy.flags_for(own))
		if(flag.kind == AUDIT_FLAG_SELF_BONUS)
			case = flag
	TEST_ASSERT_NOTNULL(case, "Премия себе не попала в аудит")
	TEST_ASSERT(SSeconomy.freeze_account(own, auditor, "растрата"), "Заморозка")
	TEST_ASSERT(SSeconomy.refund(own, engineering.account, amount, auditor, case.uid), "Возврат по делу")
	TEST_ASSERT(!objective.check_completion(), "Возвращённое аудитом засчитано")

/// Кража засчитывается за чужие деньги, которые владелец сам увёл скиммером, держится, пока украденное при нём, и уменьшается на возврат жертве по делу аудита.
/datum/unit_test/economy_objectives/hoard/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtesthoarder")
	var/datum/bank_account/own = econ_account_of(traitor)
	var/obj/item/anon_account_card/anon = econ_objective_anon_card(traitor)
	var/obj/item/card_skimmer/skimmer = allocate(/obj/item/card_skimmer)
	traitor.put_in_hands(skimmer)
	var/mob/living/carbon/human/friend = econ_objective_traitor("econtestfriend", 5000)
	var/datum/bank_account/sink = allocate(/datum/bank_account, "Econ Test Sink")

	var/datum/objective/economy/hoard/objective = econ_objective_new(/datum/objective/economy/hoard, traitor.mind)
	TEST_ASSERT(objective.forge(), "Кража не выдана")
	var/wage = SSeconomy.settings.wages[PAY_GRADE_MEDIUM]
	TEST_ASSERT(objective.target_amount >= wage * ECON_OBJECTIVE_HOARD_MIN && objective.target_amount <= wage * ECON_OBJECTIVE_HOARD_MAX, "Сумма кражи [objective.target_amount] вне диапазона")
	var/rate = SSeconomy.settings.skim_rate
	objective.target_amount = rate * 2

	own.credit(objective.target_amount * 3, ECON_WAGE)
	TEST_ASSERT_NULL(SSeconomy.send_transfer(econ_account_of(friend), own, 500, friend), "Подарок друга")
	TEST_ASSERT(!objective.check_completion(), "Честные деньги и подарок засчитаны как кража")
	TEST_ASSERT_NULL(SSeconomy.send_transfer(own, sink, own.account_balance, traitor), "Свои деньги потрачены")

	for(var/index in 1 to 2)
		var/datum/bank_account/victim = allocate(/datum/bank_account, "Econ Test Victim [index]")
		econ_test_set_balance(victim, 5000)
		var/obj/item/card/id/card = allocate(/obj/item/card/id)
		card.registered_account = victim
		TEST_ASSERT(skimmer.skim_card(card, traitor), "Скиммер не скопировал карту [index]")
		var/result = skimmer.siphon(index, anon.account.account_id, rate, traitor)
		TEST_ASSERT_NULL(result, "Скиммер не перевёл: [result]")
		if(index == 1)
			TEST_ASSERT(!objective.check_completion(), "Половина кражи засчитана")
	TEST_ASSERT(objective.check_completion(), "Украденное скиммером не засчитано")

	traitor.dropItemToGround(skimmer)
	var/obj/item/holochip/chip = anon.cash_out(anon.account.account_balance, traitor)
	TEST_ASSERT_NOTNULL(chip, "Наличные не сняты")
	traitor.put_in_hands(chip)
	TEST_ASSERT(objective.check_completion(), "Украденное наличными при себе не засчитано")
	chip.forceMove(get_step(traitor, EAST))
	var/obj/item/coin/gold/coin = allocate(/obj/item/coin/gold)
	coin.forceMove(traitor)
	TEST_ASSERT(!objective.check_completion(), "Засчитаны наличные, которых при себе нет")
	qdel(chip)

	var/mob/living/carbon/human/auditor = allocate(/mob/living/carbon/human)
	econ_test_badge(auditor, list(ACCESS_HOS))
	var/datum/bank_account/last_victim = allocate(/datum/bank_account, "Econ Test Victim 3")
	econ_test_set_balance(last_victim, 5000)
	var/obj/item/card/id/last_card = allocate(/obj/item/card/id)
	last_card.registered_account = last_victim
	TEST_ASSERT(skimmer.skim_card(last_card, traitor), "Скиммер не скопировал третью карту")
	TEST_ASSERT_NULL(skimmer.siphon(3, anon.account.account_id, rate, traitor), "Третья кража")
	var/datum/econ_audit_flag/case
	for(var/datum/econ_audit_flag/flag as anything in SSeconomy.flags_for(anon.account))
		if(flag.kind == AUDIT_FLAG_UNKNOWN_DEVICE && flag.account_number == last_victim.account_id)
			case = flag
	TEST_ASSERT_NOTNULL(case, "Кража не попала в аудит")
	TEST_ASSERT(SSeconomy.freeze_account(anon.account, auditor, "кража"), "Заморозка")
	anon.forceMove(get_step(traitor, WEST))
	TEST_ASSERT(SSeconomy.refund(anon.account, last_victim, rate, auditor, case.uid), "Возврат по делу")
	objective.check_completion()
	TEST_ASSERT(findtext(objective.explanation_text, "украдено [rate * 2] из [objective.target_amount] кр., у себя 0 кр."), "Возврат жертве со сбором СБ не вычтен с карты не на руках или монета посчитана: [objective.explanation_text]")

/// Наличные, снятые с чужого счёта и внесённые обратно, не засчитываются кражей, растратой и выкачкой; анонимный и служебный счета - не кража, служебный скиммер не копирует.
/datum/unit_test/economy_objectives/put_back/Run()
	GLOB.round_type = ROUNDTYPE_DYNAMIC_HARD
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestcycler")
	var/datum/bank_account/victim = allocate(/datum/bank_account, "Econ Test Cycle Victim")
	econ_test_set_balance(victim, 1000)
	var/obj/item/card/id/victim_card = allocate(/obj/item/card/id)
	victim_card.registered_account = victim
	var/datum/objective/economy/hoard/hoard = econ_objective_new(/datum/objective/economy/hoard, traitor.mind)
	TEST_ASSERT(hoard.forge(), "Кража не выдана")
	for(var/cycle in 1 to 3)
		TEST_ASSERT(SSeconomy.move(victim, SSeconomy.cash_account, 300, ECON_CASH_OUT, traitor), "Снятие наличных с чужой карты")
		victim_card.insert_money(allocate(/obj/item/holochip, run_loc_floor_bottom_left, 300), traitor)
	TEST_ASSERT_EQUAL(victim.account_balance, 1000, "Наличные не вернулись на счёт")
	TEST_ASSERT_EQUAL(hoard.stolen, 0, "Снятое и внесённое обратно засчитано кражей")
	TEST_ASSERT(SSeconomy.move(victim, SSeconomy.cash_account, 300, ECON_CASH_OUT, traitor), "Снятие наличных с чужой карты")
	TEST_ASSERT_EQUAL(hoard.stolen, 300, "Снятое не засчитано кражей")

	var/obj/item/anon_account_card/stash = allocate(/obj/item/anon_account_card)
	allocated += stash.account
	econ_test_set_balance(stash.account, 1000)
	TEST_ASSERT(SSeconomy.move(stash.account, SSeconomy.cash_account, 500, ECON_CASH_OUT, traitor), "Снятие с анонимного счёта")
	var/datum/team/sol_inspection/inspection = new
	var/datum/bank_account/service = inspection.account
	allocated += service
	qdel(inspection)
	TEST_ASSERT(service.service_account, "Счёт инспекции не служебный")
	econ_test_set_balance(service, 1000)
	TEST_ASSERT(SSeconomy.move(service, SSeconomy.cash_account, 500, ECON_CASH_OUT, traitor), "Снятие со служебного счёта")
	TEST_ASSERT_EQUAL(hoard.stolen, 300, "Анонимный или служебный счёт засчитан кражей")
	var/obj/item/card/id/stash_card = allocate(/obj/item/card/id)
	stash_card.registered_account = stash.account
	TEST_ASSERT(SSeconomy.move(victim, SSeconomy.cash_account, 300, ECON_CASH_OUT, traitor), "Снятие наличных с чужой карты")
	stash_card.insert_money(allocate(/obj/item/holochip, run_loc_floor_bottom_left, 300), traitor)
	TEST_ASSERT_NULL(SSeconomy.send_transfer(stash.account, victim, 300, traitor), "Перевод с анонимного счёта жертве")
	TEST_ASSERT_EQUAL(hoard.stolen, 300, "Вернувшееся жертве через анонимный счёт в шкафу засчитано кражей")
	var/obj/item/card_skimmer/skimmer = allocate(/obj/item/card_skimmer)
	var/obj/item/card/id/service_card = allocate(/obj/item/card/id)
	service_card.registered_account = service
	TEST_ASSERT(!skimmer.skim_card(service_card, traitor), "Скиммер скопировал служебный счёт")
	qdel(hoard)

	var/datum/objective/economy/drain_head/drain = econ_objective_new(/datum/objective/economy/drain_head, traitor.mind)
	drain.target = traitor.mind
	drain.target_account_id = victim.account_id
	for(var/cycle in 1 to 2)
		TEST_ASSERT(SSeconomy.move(victim, SSeconomy.cash_account, 300, ECON_CASH_OUT, traitor), "Снятие наличных с карты главы")
		victim_card.insert_money(allocate(/obj/item/holochip, run_loc_floor_bottom_left, 300), traitor)
	TEST_ASSERT_EQUAL(drain.drained, 0, "Снятое и внесённое обратно засчитано выкачкой")
	TEST_ASSERT(SSeconomy.move(victim, SSeconomy.cash_account, 300, ECON_CASH_OUT, traitor), "Снятие наличных с карты главы")
	TEST_ASSERT_EQUAL(drain.drained, 300, "Снятое с карты главы не засчитано выкачкой")
	qdel(drain)

	var/datum/economy_department/engineering = SSeconomy.get_department(ACCOUNT_ENG)
	keep_balance(engineering.account)
	econ_test_set_balance(engineering.account, 50000)
	var/datum/objective/economy/embezzle/embezzle = econ_objective_new(/datum/objective/economy/embezzle, traitor.mind)
	TEST_ASSERT(embezzle.forge(), "Растрата не выдана")
	embezzle.target_department = ACCOUNT_ENG
	var/obj/item/card/id/budget_card = allocate(/obj/item/card/id)
	budget_card.registered_account = engineering.account
	for(var/cycle in 1 to 3)
		TEST_ASSERT(SSeconomy.move(engineering.account, SSeconomy.cash_account, 400, ECON_CASH_OUT, traitor), "Снятие с карты бюджета")
		budget_card.insert_money(allocate(/obj/item/holochip, run_loc_floor_bottom_left, 400), traitor)
	TEST_ASSERT_EQUAL(embezzle.moved, 0, "Снятое с бюджета и внесённое обратно засчитано растратой")
	TEST_ASSERT(SSeconomy.move(engineering.account, SSeconomy.cash_account, 400, ECON_CASH_OUT, traitor), "Снятие с карты бюджета")
	TEST_ASSERT_EQUAL(embezzle.moved, 400, "Снятое с бюджета не засчитано растратой")
	TEST_ASSERT(SSeconomy.record_work(ACCOUNT_ENG, WORK_ENG_POWER_EXPORT, 100, traitor), "Работа владельца не оплачена")
	TEST_ASSERT_EQUAL(embezzle.moved, 400, "Оплата работы владельца отделу отняла растрату")

/// В Лайте кража не засчитывает бюджеты отделов; в Харде засчитывает, кроме бюджета своей растраты; кража не выдаётся вместе с растратой.
/datum/unit_test/economy_objectives/hoard_budgets/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestbudgetthief")
	var/datum/bank_account/own = econ_account_of(traitor)
	own.department_id = ACCOUNT_ENG
	econ_test_badge(traitor, list(ACCESS_CE))
	var/datum/economy_department/engineering = SSeconomy.get_department(ACCOUNT_ENG)
	for(var/datum/bank_account/budget_account as anything in list(engineering.account, SSeconomy.treasury()))
		keep_balance(budget_account)
	econ_test_set_balance(engineering.account, 50000)

	GLOB.round_type = ROUNDTYPE_DYNAMIC_LIGHT
	var/datum/objective/economy/hoard/light = econ_objective_new(/datum/objective/economy/hoard, traitor.mind)
	TEST_ASSERT(light.forge(), "Кража в Лайте не выдана")
	TEST_ASSERT(!findtext(light.explanation_text, "бюджет"), "В Лайте текст зовёт красть бюджеты: [light.explanation_text]")
	GLOB.round_type = ROUNDTYPE_DYNAMIC_HARD
	var/datum/objective/economy/hoard/hard = econ_objective_new(/datum/objective/economy/hoard, traitor.mind)
	TEST_ASSERT(hard.forge(), "Кража в Харде не выдана")
	TEST_ASSERT(findtext(hard.explanation_text, "бюджетов отделов"), "В Харде текст без бюджетов: [hard.explanation_text]")

	TEST_ASSERT(engineering.pay_bonus(own, 500, traitor), "Премия себе")
	TEST_ASSERT_EQUAL(light.stolen, 0, "В Лайте бюджет засчитан кражей")
	TEST_ASSERT_EQUAL(hard.stolen, 500, "В Харде бюджет не засчитан кражей")

	var/datum/objective/economy/embezzle/embezzle = econ_objective_new(/datum/objective/economy/embezzle, traitor.mind)
	TEST_ASSERT(embezzle.forge(), "Растрата не выдана")
	embezzle.target_department = ACCOUNT_ENG
	TEST_ASSERT(engineering.pay_bonus(own, 500, traitor), "Вторая премия себе")
	TEST_ASSERT_EQUAL(embezzle.moved, 500, "Растрата не засчитала премию")
	TEST_ASSERT_EQUAL(hard.stolen, 500, "Одна премия закрыла и растрату, и кражу")

	qdel(light)
	qdel(hard)
	for(var/attempt in 1 to 30)
		var/datum/objective/economy/rolled = econ_random_objective(traitor.mind)
		TEST_ASSERT(!istype(rolled, /datum/objective/economy/hoard), "Кража выдана вместе с растратой")
		qdel(rolled)
	qdel(embezzle)
	var/datum/objective/economy/hoard/only_hoard = econ_objective_new(/datum/objective/economy/hoard, traitor.mind)
	TEST_ASSERT(only_hoard.forge(), "Кража не выдана")
	for(var/attempt in 1 to 30)
		var/datum/objective/economy/rolled = econ_random_objective(traitor.mind)
		TEST_ASSERT(!istype(rolled, /datum/objective/economy/embezzle) && !istype(rolled, /datum/objective/economy/drain_head), "Растрата или счёт главы выданы вместе с кражей")
		qdel(rolled)

/// Цель выбирает только главу, согласного быть целью без убийства; траты самого главы не в счёт, выкачанное владельцем - в счёт.
/datum/unit_test/economy_objectives/drain_head/Run()
	var/datum/antag_opt_in_test_world/world_state = allocate(/datum/antag_opt_in_test_world)
	world_state.set_hard_round(src)
	CONFIG_SET(number/antag_opt_in_command_min, ANTAG_OPT_IN_NOT_TARGET)
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestdrainer")
	var/datum/bank_account/own = econ_account_of(traitor)
	var/datum/mind/refusing = antag_opt_in_crew(ANTAG_OPT_IN_NOT_TARGET, "Chief Engineer")
	var/datum/mind/assistant = antag_opt_in_crew(ANTAG_OPT_IN_ROUND_REMOVE)
	var/datum/mind/head = antag_opt_in_crew(ANTAG_OPT_IN_TEMPORARY, "Captain")
	var/list/head_accounts = list()
	for(var/datum/mind/crew_mind as anything in list(refusing, assistant, head))
		var/datum/bank_account/account = allocate(/datum/bank_account, "Econ Test [crew_mind.assigned_role]")
		var/mob/living/carbon/human/body = crew_mind.current
		body.account_id = account.account_id
		head_accounts[crew_mind] = account
	var/datum/bank_account/head_account = head_accounts[head]
	var/datum/bank_account/sink = allocate(/datum/bank_account, "Econ Test Shop")
	world_state.set_crew(list(traitor.mind, refusing, assistant, head))

	for(var/attempt in 1 to 10)
		var/datum/objective/economy/drain_head/rolled = econ_objective_new(/datum/objective/economy/drain_head, traitor.mind)
		TEST_ASSERT(rolled.forge(), "Опустошение счёта не выдано")
		TEST_ASSERT(rolled.target == head, "Цель - не согласный глава: [rolled.target?.name]")
		qdel(rolled)
	var/datum/objective/economy/drain_head/objective = econ_objective_new(/datum/objective/economy/drain_head, traitor.mind)
	TEST_ASSERT(objective.forge(), "Опустошение счёта не выдано")
	TEST_ASSERT_EQUAL(objective.target_amount, SSeconomy.settings.wages[PAY_GRADE_COMMAND] * SSeconomy.settings.starting_paychecks, "Сколько выкачать")

	econ_test_set_balance(head_account, 2000)
	TEST_ASSERT(SSeconomy.move(head_account, sink, 2000 - ECON_OBJECTIVE_DRAIN_LEFT / 2, ECON_PURCHASE, head.current), "Глава потратил свои деньги")
	TEST_ASSERT(!objective.check_completion(), "Траты самого главы засчитаны")
	head_account.credit(2000, ECON_WAGE)
	TEST_ASSERT_NULL(SSeconomy.send_transfer(head_account, own, objective.target_amount, traitor), "Перевод с украденной карты")
	TEST_ASSERT(!objective.check_completion(), "Засчитано, хотя на счёте главы остались деньги")
	var/left = head_account.account_balance - ECON_OBJECTIVE_DRAIN_LEFT / 2
	TEST_ASSERT(SSeconomy.move(head_account, SSeconomy.cash_account, left, ECON_CASH_OUT, traitor), "Снятие наличных с украденной карты")
	TEST_ASSERT(objective.check_completion(), "Выкачанный счёт главы не засчитан")
	TEST_ASSERT(findtext(objective.explanation_text, "выкачано [objective.target_amount + left] из [objective.target_amount] кр., на счёте [ECON_OBJECTIVE_DRAIN_LEFT / 2] кр."), "Итог без прогресса: [objective.explanation_text]")
	TEST_ASSERT(findtext(objective.how_to_text(), "Зарплата пополняет счёт"), "Подсказка не предупреждает о зарплате")

	head_account.credit(2000, ECON_WAGE)
	var/datum/objective/economy/drain_head/turned = econ_objective_new(/datum/objective/economy/drain_head, traitor.mind)
	TEST_ASSERT(turned.forge(), "Опустошение счёта не выдано")
	TEST_ASSERT(SSeconomy.move(head_account, sink, head_account.account_balance - ECON_OBJECTIVE_DRAIN_LEFT / 2, ECON_PURCHASE, head.current), "Глава потратил свои деньги")
	var/datum/antagonist/custom/role = new
	role.silent = TRUE
	head.add_antag_datum(role)
	var/turned_done = turned.check_completion()
	var/turned_text = turned.explanation_text
	head.remove_antag_datum(/datum/antagonist/custom)
	TEST_ASSERT(!turned_done, "Глава стал антагонистом, и задание засчитано без перекачки")
	TEST_ASSERT(!findtext(turned_text, "антагонист"), "Прогресс выдаёт антагониста: [turned_text]")

	world_state.set_crew(list(traitor.mind, refusing, assistant))
	TEST_ASSERT_NULL(turned.find_target(), "Без глав цель нашлась")
	var/listeners = SSeconomy.comp_lookup[COMSIG_ECONOMY_MOVED]
	TEST_ASSERT(listeners != turned && !(islist(listeners) && (turned in listeners)), "Цель без главы осталась подписана на переводы")
	world_state.set_crew(list(traitor.mind, head))
	TEST_ASSERT(turned.find_target() == head, "Глава не нашёлся при перевыборе")
	head_account.credit(1000, ECON_WAGE)
	TEST_ASSERT(SSeconomy.move(head_account, SSeconomy.cash_account, 1000, ECON_CASH_OUT, traitor), "Снятие наличных с украденной карты")
	TEST_ASSERT_EQUAL(turned.drained, 1000, "После перевыбора цель не слышит перекачку")

/// Ставка на аукционе с украденной карты главы засчитывается, а перебитая и вернувшаяся на его счёт - перестаёт; перебитая ставка самого главы выкачанное антагонистом не трогает.
/datum/unit_test/economy_objectives/drain_head_auction_refund/Run()
	var/datum/antag_opt_in_test_world/world_state = allocate(/datum/antag_opt_in_test_world)
	world_state.set_hard_round(src)
	CONFIG_SET(number/antag_opt_in_command_min, ANTAG_OPT_IN_NOT_TARGET)
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestbidder")
	var/datum/mind/head = antag_opt_in_crew(ANTAG_OPT_IN_TEMPORARY, "Captain")
	var/datum/bank_account/head_account = allocate(/datum/bank_account, "Econ Test Captain")
	var/mob/living/carbon/human/head_body = head.current
	head_body.account_id = head_account.account_id
	world_state.set_crew(list(traitor.mind, head))
	var/datum/objective/economy/drain_head/objective = econ_objective_new(/datum/objective/economy/drain_head, traitor.mind)
	TEST_ASSERT(objective.forge() && objective.target == head, "Опустошение счёта главы не выдано")
	econ_test_set_balance(head_account, 2000)
	var/datum/auction_lot/lot = allocate(/datum/auction_lot)
	lot.name = "тестовый лот"
	TEST_ASSERT_NULL(SSmarket.take_auction_bid(lot, head_account, 500, traitor, "Аукцион: ставка"), "Ставка с украденной карты не прошла")
	TEST_ASSERT_EQUAL(objective.drained, 500, "Ставка с карты главы не засчитана")
	SSmarket.refund_auction_bid(lot)
	TEST_ASSERT_EQUAL(head_account.account_balance, 2000, "Перебитая ставка не вернулась главе")
	TEST_ASSERT_EQUAL(objective.drained, 0, "Вернувшаяся на счёт главы ставка осталась выкачанной")

	TEST_ASSERT(SSeconomy.move(head_account, econ_account_of(traitor), 800, ECON_TRANSFER, traitor, "Перевод"), "Перевод с украденной карты")
	TEST_ASSERT_EQUAL(objective.drained, 800, "Перевод с карты главы не засчитан")
	TEST_ASSERT_NULL(SSmarket.take_auction_bid(lot, head_account, 300, head_body, "Аукцион: ставка"), "Ставка главы не прошла")
	SSmarket.refund_auction_bid(lot)
	TEST_ASSERT_EQUAL(objective.drained, 800, "Перебитая ставка самого главы сняла выкачанное антагонистом")

/datum/unit_test/economy_objectives/forge
	var/list/saved_traitor_class_weights
	var/saved_antag_opt_in_command_min
	var/datum/mind/forged_traitor_mind
	var/datum/antagonist/traitor/forged_antag

/datum/unit_test/economy_objectives/forge/Destroy()
	if(!QDELETED(forged_traitor_mind) && forged_antag && forged_antag in forged_traitor_mind.antag_datums)
		forged_traitor_mind.remove_antag_datum(/datum/antagonist/traitor)
	restore_traitor_class_weights()
	if(!isnull(saved_antag_opt_in_command_min))
		CONFIG_SET(number/antag_opt_in_command_min, saved_antag_opt_in_command_min)
	return ..()

/datum/unit_test/economy_objectives/forge/proc/restore_traitor_class_weights()
	for(var/kind in saved_traitor_class_weights)
		var/datum/traitor_class/class = GLOB.traitor_classes[kind]
		if(class)
			class.weight = saved_traitor_class_weights[kind]

/// Обычные цели предателя заменены заданиями InteQ; генератор экономических целей отдельно проверяется ниже.
/datum/unit_test/economy_objectives/forge/Run()
	saved_antag_opt_in_command_min = CONFIG_GET(number/antag_opt_in_command_min)
	var/datum/antag_opt_in_test_world/world_state = allocate(/datum/antag_opt_in_test_world)
	world_state.set_hard_round(src)
	CONFIG_SET(number/antag_opt_in_command_min, ANTAG_OPT_IN_NOT_TARGET)
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestforger")
	var/datum/mind/head = antag_opt_in_crew(ANTAG_OPT_IN_TEMPORARY, "Captain")
	var/datum/bank_account/head_account = allocate(/datum/bank_account, "Econ Test Captain")
	var/mob/living/carbon/human/head_body = head.current
	head_body.account_id = head_account.account_id
	world_state.set_crew(list(traitor.mind, head))
	traitor.mind.assigned_role = "Cargo Technician"
	var/list/inteq_objective_types = list(
		/datum/objective/inteq/recruit_agent,
		/datum/objective/inteq/complete_contracts,
		/datum/objective/inteq/item_deliveries,
		/datum/objective/inteq/theft_contract,
		/datum/objective/inteq/action_contracts,
		/datum/objective/inteq/pvp_contract,
		/datum/objective/inteq/reputation,
		/datum/objective/inteq/quality,
	)
	var/list/light_types = list(/datum/objective/economy/hoard, /datum/objective/economy/stock_profit)
	SSeconomy.settings.traitor_econ_objective_chance = 100
	GLOB.round_type = ROUNDTYPE_DYNAMIC_LIGHT
	forged_antag = new
	saved_traitor_class_weights = list()
	for(var/kind in GLOB.traitor_classes)
		var/datum/traitor_class/class = GLOB.traitor_classes[kind]
		saved_traitor_class_weights[kind] = class.weight
	var/datum/antagonist/traitor/antag = forged_antag
	forged_traitor_mind = traitor.mind
	var/datum/traitor_class/human/subterfuge = GLOB.traitor_classes[/datum/traitor_class/human/subterfuge]
	var/datum/traitor_class/human/human_class = GLOB.traitor_classes[/datum/traitor_class/human]
	antag.should_equip = FALSE
	antag.silent = TRUE
	traitor.mind.add_antag_datum(antag)
	antag.set_traitor_kind(/datum/traitor_class/human/subterfuge)
	var/list/forged = list()
	for(var/datum/objective/objective as anything in antag.objectives)
		if(istype(objective, /datum/objective/escape))
			continue
		TEST_ASSERT(objective.type in inteq_objective_types, "В Лайте выдано стандартное задание [objective.type]")
		TEST_ASSERT(!(objective.type in forged), "Повтор цели [objective.type]")
		TEST_ASSERT(length(objective.explanation_text), "Цель без текста")
		forged += objective.type
	TEST_ASSERT(!(/datum/objective/inteq/pvp_contract in forged), "В Лайте выдана цель на PVP-досье")
	TEST_ASSERT(locate(/datum/objective/escape) in antag.objectives, "Стандартная цель выхода не выдана")
	var/datum/objective/inteq/complete_contracts/contracts_objective = locate(/datum/objective/inteq/complete_contracts) in antag.objectives
	var/datum/objective/inteq/recruit_agent/recruit_objective = locate(/datum/objective/inteq/recruit_agent) in antag.objectives
	TEST_ASSERT(contracts_objective, "Основная цель на выполнение контрактов не выдана")
	TEST_ASSERT(recruit_objective, "Основная цель на вербовку не выдана")
	if(contracts_objective)
		TEST_ASSERT(contracts_objective.target_amount >= 10 && contracts_objective.target_amount <= 20, "Случайная цель вышла за диапазон 10-20")
		TEST_ASSERT(!contracts_objective.check_completion(), "Задание засчитано заранее")
		antag.reputation_system.completed_goals = contracts_objective.target_amount - 1
		TEST_ASSERT(!contracts_objective.check_completion(), "Задание засчитано раньше заданного числа контрактов")
		antag.reputation_system.completed_goals = contracts_objective.target_amount
		TEST_ASSERT(contracts_objective.check_completion(), "Задание не засчитано после нужного числа контрактов")
		antag.reputation_system.completed_goals = 0
	if(recruit_objective)
		TEST_ASSERT(!recruit_objective.check_completion(), "Задание на привлечение агента засчитано заранее")
		antag.reputation_system.recruited_agents = 1
		TEST_ASSERT(recruit_objective.check_completion(), "Задание не засчитано после привлечения агента")
		antag.reputation_system.recruited_agents = 0
	var/datum/objective/inteq/item_deliveries/item_objective = allocate(/datum/objective/inteq/item_deliveries)
	var/datum/objective/inteq/theft_contract/theft_objective = allocate(/datum/objective/inteq/theft_contract)
	var/datum/objective/inteq/action_contracts/action_objective = allocate(/datum/objective/inteq/action_contracts)
	var/datum/objective/inteq/pvp_contract/pvp_objective = allocate(/datum/objective/inteq/pvp_contract)
	var/datum/objective/inteq/reputation/reputation_objective = allocate(/datum/objective/inteq/reputation)
	var/datum/objective/inteq/quality/quality_objective = allocate(/datum/objective/inteq/quality)
	var/list/optional_objectives = list(item_objective, theft_objective, action_objective, pvp_objective, reputation_objective, quality_objective)
	for(var/datum/objective/inteq/optional_objective as anything in optional_objectives)
		optional_objective.owner = traitor.mind
	antag.reputation_system.completed_item_contracts = 2
	TEST_ASSERT(!item_objective.check_completion(), "Передача предметов засчитана раньше срока")
	antag.reputation_system.completed_item_contracts = 3
	TEST_ASSERT(item_objective.check_completion(), "Передача трёх предметов не засчитана")
	antag.reputation_system.completed_theft_contracts = 1
	TEST_ASSERT(theft_objective.check_completion(), "Завершённое изъятие не засчитано")
	antag.reputation_system.completed_action_contracts = 3
	TEST_ASSERT(action_objective.check_completion(), "Силовые поручения не засчитаны")
	antag.reputation_system.completed_pvp_contracts = 1
	TEST_ASSERT(pvp_objective.check_completion(), "Выполненный заказ на устранение не засчитан")
	antag.reputation_system.reputation = 599
	TEST_ASSERT(!reputation_objective.check_completion(), "Репутация засчитана до порога")
	antag.reputation_system.reputation = 600
	TEST_ASSERT(reputation_objective.check_completion(), "Достигнутый порог репутации не засчитан")
	antag.reputation_system.quality_contracts = 3
	antag.reputation_system.quality_score = 84 * 3
	TEST_ASSERT(!quality_objective.check_completion(), "Недостаточная оценка засчитана")
	antag.reputation_system.quality_score = 85 * 3
	TEST_ASSERT(quality_objective.check_completion(), "Достаточная оценка не засчитана")
	antag.reputation_system.reputation = 0
	antag.reputation_system.quality_contracts = 0
	antag.reputation_system.quality_score = 0
	antag.reputation_system.completed_item_contracts = 0
	antag.reputation_system.completed_theft_contracts = 0
	antag.reputation_system.completed_action_contracts = 0
	antag.reputation_system.completed_pvp_contracts = 0
	var/available_objective_types = length(inteq_objective_types)
	if(!(GLOB.round_type in list(ROUNDTYPE_DYNAMIC_MEDIUM, ROUNDTYPE_DYNAMIC_HARD, ROUNDTYPE_DYNAMIC_TEAMBASED)))
		available_objective_types--
	TEST_ASSERT_EQUAL(length(forged), min(max(CONFIG_GET(number/traitor_objectives_amount), 4), available_objective_types), "Не выдано нужное число заданий InteQ")
	QDEL_LIST(antag.objectives)
	traitor.mind.remove_antag_datum(/datum/antagonist/traitor)
	restore_traitor_class_weights()

	var/datum/antagonist/traitor/holder = new
	allocated += holder
	holder.owner = traitor.mind
	for(var/attempt in 1 to 30)
		TEST_ASSERT(human_class.forge_single_objective(holder), "Задание не выдано")
		var/datum/objective/objective = holder.objectives[1]
		TEST_ASSERT(objective.type in light_types, "В Лайте выдано [objective.type]")
		QDEL_LIST(holder.objectives)

	GLOB.round_type = ROUNDTYPE_DYNAMIC_HARD
	var/list/seen = list()
	for(var/attempt in 1 to 60)
		TEST_ASSERT(subterfuge.forge_single_objective(holder), "Задание не выдано")
		var/datum/objective/objective = holder.objectives[1]
		TEST_ASSERT(istype(objective, /datum/objective/economy), "При шансе 100 выдано [objective.type]")
		seen[objective.type] = TRUE
		QDEL_LIST(holder.objectives)
	for(var/objective_type in subtypesof(/datum/objective/economy) - /datum/objective/economy/smuggle)
		TEST_ASSERT(seen[objective_type], "В Харде ни разу не выдано [objective_type]")
	TEST_ASSERT(!seen[/datum/objective/economy/smuggle], "Случайно выдана контрабанда: она заставляет продавать своё снаряжение из аплинка")

	SSeconomy.settings.traitor_econ_objective_chance = 0
	for(var/attempt in 1 to 30)
		if(!subterfuge.forge_single_objective(holder))
			continue
		for(var/datum/objective/objective as anything in holder.objectives)
			TEST_ASSERT(!istype(objective, /datum/objective/economy), "При шансе 0 выдано [objective.type]")
		QDEL_LIST(holder.objectives)

/// Экономическое задание кнопкой окна один раз меняется на обычное на том же месте; чужой, выполненное, общее задание, побег и мёртвый агент замены не получают.
/datum/unit_test/economy_objectives/swap/Run()
	GLOB.round_type = ROUNDTYPE_DYNAMIC_LIGHT
	SSeconomy.settings.traitor_econ_objective_chance = 100
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestswapper")
	econ_test_traitor(traitor)
	var/datum/antagonist/traitor/antag = traitor.mind.has_antag_datum(/datum/antagonist/traitor)
	var/datum/traitor_class/human/human_class = GLOB.traitor_classes[/datum/traitor_class/human]
	antag.traitor_kind = human_class
	var/datum/objective/economy/hoard/hoard = econ_objective_new(/datum/objective/economy/hoard, traitor.mind)
	TEST_ASSERT(hoard.forge(), "Кража не выдана")
	var/datum/objective/escape/escape = new
	escape.owner = traitor.mind
	antag.add_objective(hoard)
	antag.add_objective(escape)
	TEST_ASSERT(findtext(antag.economy_objectives_note(), "«Заменить»"), "Агент не узнаёт о замене: [antag.economy_objectives_note()]")
	TEST_ASSERT(!findtext(antag.economy_objectives_note(), "растрат"), "В Лайте агенту обещают растрату: [antag.economy_objectives_note()]")
	var/obj/item/anon_account_card/tool = hoard.give_tool()
	TEST_ASSERT(istype(tool), "К краже не выдана анонимная карта")
	var/list/entries = antag.get_objectives()
	TEST_ASSERT(entries[1]["swappable"] && length(entries[1]["hint"]), "Окно не даёт экономическому заданию замену и подсказку")
	TEST_ASSERT(!entries[2]["swappable"], "Окно предлагает заменить побег")

	var/hoard_ref = REF(hoard)
	var/mob/living/carbon/human/stranger = allocate(/mob/living/carbon/human)
	econ_ui_press(stranger, antag, "AntagInfoInteQ", "swap_economy_objective", list("ref" = hoard_ref))
	TEST_ASSERT(antag.objectives[1] == hoard && !antag.economy_swap_used, "Чужой заменил задание агента")
	econ_ui_press(traitor, antag, "AntagInfoInteQ", "swap_economy_objective", list("ref" = REF(escape)))
	TEST_ASSERT(antag.objectives[2] == escape && !antag.economy_swap_used, "Заменён побег")
	var/target = hoard.target_amount
	hoard.target_amount = 0
	econ_ui_press(traitor, antag, "AntagInfoInteQ", "swap_economy_objective", list("ref" = hoard_ref))
	TEST_ASSERT(antag.objectives[1] == hoard && !antag.economy_swap_used, "Выполненное задание заменено")
	hoard.target_amount = target
	var/datum/team/crew = new
	allocated += crew
	hoard.team = crew
	econ_ui_press(traitor, antag, "AntagInfoInteQ", "swap_economy_objective", list("ref" = hoard_ref))
	TEST_ASSERT(antag.objectives[1] == hoard && !antag.economy_swap_used, "Общее задание заменено")
	hoard.team = null
	traitor.death()
	econ_ui_press(traitor, antag, "AntagInfoInteQ", "swap_economy_objective", list("ref" = hoard_ref))
	TEST_ASSERT(antag.objectives[1] == hoard && !antag.economy_swap_used, "Мёртвый агент заменил задание")
	traitor.revive(TRUE, TRUE)
	var/obj/docking_port/mobile/emergency/shuttle = SSshuttle.emergency
	TEST_ASSERT_NOTNULL(shuttle, "Нет эвакуационного шаттла")
	var/saved_mode = shuttle.mode
	shuttle.mode = SHUTTLE_CALL
	econ_ui_press(traitor, antag, "AntagInfoInteQ", "swap_economy_objective", list("ref" = hoard_ref))
	var/list/locked = antag.get_objectives()
	shuttle.mode = saved_mode
	TEST_ASSERT(antag.objectives[1] == hoard && !antag.economy_swap_used, "Задание заменено после вызова шаттла")
	TEST_ASSERT(!locked[1]["swappable"] && locked[1]["swap_locked"] == ECON_OBJECTIVE_SWAP_EVAC_REFUSAL, "Окно не объясняет, почему замены нет: [locked[1]["swap_locked"]]")

	econ_ui_press(traitor, antag, "AntagInfoInteQ", "swap_economy_objective", list("ref" = hoard_ref))
	TEST_ASSERT(QDELETED(hoard), "Экономическое задание не снято")
	TEST_ASSERT(QDELETED(tool), "Неиспользованная карта осталась после замены задания")
	TEST_ASSERT(length(antag.objectives) == 2 && antag.objectives[2] == escape, "Замена сдвинула задания: [length(antag.objectives)]")
	var/datum/objective/replacement = antag.objectives[1]
	TEST_ASSERT(istype(replacement) && !istype(replacement, /datum/objective/economy), "Заменено на [replacement?.type]")

	var/datum/objective/economy/stock_profit/second = econ_objective_new(/datum/objective/economy/stock_profit, traitor.mind)
	TEST_ASSERT(second.forge(), "Прибыль на бирже не выдана")
	antag.add_objective(second)
	TEST_ASSERT(!findtext(antag.economy_objectives_note(), "«Заменить»"), "После замены снова предлагают замену")
	entries = antag.get_objectives()
	TEST_ASSERT(!entries[3]["swappable"], "Окно предлагает вторую замену")
	econ_ui_press(traitor, antag, "AntagInfoInteQ", "swap_economy_objective", list("ref" = REF(second)))
	TEST_ASSERT(antag.objectives[3] == second, "Вторая замена прошла")
	TEST_ASSERT(!human_class.try_forge_economy_objective(antag), "После замены выдано новое экономическое задание")
	QDEL_LIST(antag.objectives)

/// Вольная цель без проверки в итогах смены печатается без вердикта и не делает агента проигравшим.
/datum/unit_test/economy_objectives/roundend_flavor/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestflavor")
	econ_test_traitor(traitor)
	var/datum/antagonist/traitor/antag = traitor.mind.has_antag_datum(/datum/antagonist/traitor)
	var/datum/objective/flavor/traitor/flavor = new
	allocated += flavor
	flavor.owner = traitor.mind
	flavor.explanation_text = "Тестовая вольная цель."
	var/datum/objective/economy/hoard/done = econ_objective_new(/datum/objective/economy/hoard, traitor.mind)
	done.target_amount = 0
	antag.objectives += flavor
	antag.objectives += done
	var/report = antag.roundend_report()
	TEST_ASSERT(findtext(report, "Тестовая вольная цель."), "Вольной цели нет в итогах: [report]")
	TEST_ASSERT(!findtext(report, "Fail."), "Вольная цель записана в провал: [report]")
	TEST_ASSERT(findtext(report, "was successful"), "Агент с выполненной целью и вольной проиграл: [report]")
	var/printed = printobjectives(list(flavor, done))
	TEST_ASSERT(!findtext(printed, "Провал"), "Общий итог пишет вольной цели провал: [printed]")
	antag.objectives.Cut()

/// Админ выбирает экономические цели в панели; цель без подходящей жертвы не выдаётся, повторная правка не даёт второй инструмент.
/datum/unit_test/economy_objectives/admin_pick/Run()
	var/datum/antag_opt_in_test_world/world_state = allocate(/datum/antag_opt_in_test_world)
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestadminpick")
	var/mob/living/carbon/human/admin = allocate(/mob/living/carbon/human)
	world_state.set_crew(list(traitor.mind))
	populate_objective_choices()
	var/list/offered = list()
	for(var/choice in GLOB.objective_choices)
		offered += GLOB.objective_choices[choice]
	for(var/objective_type in subtypesof(/datum/objective/economy))
		TEST_ASSERT(objective_type in offered, "Админ не может выдать [objective_type]")

	var/datum/objective/economy/drain_head/drain = econ_objective_new(/datum/objective/economy/drain_head, traitor.mind)
	drain.admin_edit(admin)
	TEST_ASSERT(QDELETED(drain), "Выкачка без главы выдана")
	var/datum/objective/economy/hoard/hoard = econ_objective_new(/datum/objective/economy/hoard, traitor.mind)
	hoard.admin_edit(admin)
	TEST_ASSERT(!QDELETED(hoard) && hoard.target_amount > 0, "Кража из панели не настроена")
	hoard.admin_edit(admin)
	var/cards = 0
	for(var/obj/item/anon_account_card/card in traitor.GetAllContents())
		cards++
	TEST_ASSERT_EQUAL(cards, 1, "Правка цели админом выдала инструмент заново")
	qdel(hoard)

/// Инструмент к заданию: один на задание, пропадает с заданием, пока им не пользовались и никому не отдали.
/datum/unit_test/economy_objectives/tools/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtesttools")
	var/mob/living/carbon/human/stranger = allocate(/mob/living/carbon/human)
	var/datum/objective/economy/hoard/hoard = econ_objective_new(/datum/objective/economy/hoard, traitor.mind)
	var/obj/item/anon_account_card/card = hoard.give_tool()
	TEST_ASSERT(istype(card) && get(card, /mob) == traitor, "Анонимная карта не у агента")
	TEST_ASSERT_NULL(hoard.give_tool(), "Второй инструмент к тому же заданию")
	TEST_ASSERT(findtext(hoard.full_hint(), card.name), "Подсказка молчит о выданной карте: [hoard.full_hint()]")
	var/datum/bank_account/card_account = card.account
	qdel(hoard)
	TEST_ASSERT(QDELETED(card) && QDELETED(card_account), "Неиспользованная карта осталась без задания")

	var/datum/objective/economy/hoard/linked_hoard = econ_objective_new(/datum/objective/economy/hoard, traitor.mind)
	var/obj/item/anon_account_card/linked = linked_hoard.give_tool()
	allocated += linked
	allocated += linked.account
	var/obj/item/card/id/linked_id = allocate(/obj/item/card/id)
	linked_id.registered_account = linked.account
	linked.account.bank_cards += linked_id
	qdel(linked_hoard)
	TEST_ASSERT(!QDELETED(linked) && !QDELETED(linked.account), "Карта, к счёту которой привязали ID, удалена вместе с заданием")
	TEST_ASSERT(linked_id.registered_account == linked.account, "ID-карта потеряла привязанный счёт")

	var/datum/objective/economy/stock_profit/stocks = econ_objective_new(/datum/objective/economy/stock_profit, traitor.mind)
	var/obj/item/anon_account_card/used = stocks.give_tool()
	TEST_ASSERT(istype(used), "К бирже не выдана анонимная карта")
	allocated += used
	allocated += used.account
	econ_test_set_balance(used.account, 100)
	qdel(stocks)
	TEST_ASSERT(!QDELETED(used), "Карта с деньгами удалена вместе с заданием")

	var/datum/objective/economy/drain_head/drain = econ_objective_new(/datum/objective/economy/drain_head, traitor.mind)
	var/obj/item/card_skimmer/skimmer = drain.give_tool()
	TEST_ASSERT(istype(skimmer), "К выкачке не выдан скиммер")
	allocated += skimmer
	stranger.put_in_hands(skimmer)
	qdel(drain)
	TEST_ASSERT(!QDELETED(skimmer), "Отданный скиммер удалён вместе с заданием")

/// О набранной краже агент узнаёт один раз и только живым у экрана; возврат аудитом сообщение не повторяет.
/datum/unit_test/economy_objectives/threshold_note/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestthreshold")
	var/datum/bank_account/own = econ_account_of(traitor)
	var/datum/bank_account/victim = allocate(/datum/bank_account, "Econ Test Threshold Victim")
	econ_test_set_balance(victim, 5000)
	var/datum/objective/economy/hoard/hoard = econ_objective_new(/datum/objective/economy/hoard, traitor.mind)
	TEST_ASSERT(hoard.forge(), "Кража не выдана")
	econ_objective_assign(traitor, hoard)
	hoard.target_amount = 300
	var/datum/client_interface/mock = new

	traitor.death()
	traitor.mock_client = mock
	TEST_ASSERT(SSeconomy.move(victim, own, 300, ECON_TRANSFER, traitor, "Перевод"), "Перевод")
	var/noted_dead = hoard.threshold_noted
	traitor.mock_client = null
	traitor.revive(TRUE, TRUE)
	TEST_ASSERT(SSeconomy.move(victim, own, 10, ECON_TRANSFER, traitor, "Перевод"), "Перевод")
	var/noted_away = hoard.threshold_noted
	traitor.mock_client = mock
	TEST_ASSERT(SSeconomy.move(victim, own, 10, ECON_TRANSFER, traitor, "Перевод"), "Перевод")
	var/noted = hoard.threshold_noted
	hoard.lose_progress(hoard.stolen)
	TEST_ASSERT(SSeconomy.move(victim, own, 300, ECON_TRANSFER, traitor, "Перевод"), "Перевод")
	var/noted_again = hoard.note_threshold()
	traitor.mock_client = null
	TEST_ASSERT(!noted_dead, "Сообщение о набранной краже ушло трупу")
	TEST_ASSERT(!noted_away, "Сообщение о набранной краже ушло игроку не у экрана")
	TEST_ASSERT(noted, "Живой агент у экрана не узнал о набранной краже")
	TEST_ASSERT(!noted_again, "После возврата сообщение о краже пришло снова")

/// Оплата на кассе - продажа: ни кражей, ни выкачкой счёта главы она не засчитывается.
/datum/unit_test/economy_objectives/register_not_theft/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestcashier")
	var/datum/bank_account/own = econ_account_of(traitor)
	var/datum/bank_account/victim = allocate(/datum/bank_account, "Econ Test Register Customer")
	econ_test_set_balance(victim, 5000)
	var/datum/objective/economy/hoard/hoard = econ_objective_new(/datum/objective/economy/hoard, traitor.mind)
	TEST_ASSERT(hoard.forge(), "Кража не выдана")
	TEST_ASSERT(SSeconomy.move(victim, own, 500, ECON_REGISTER, traitor, "Касса"), "Оплата на кассе")
	TEST_ASSERT_EQUAL(hoard.stolen, 0, "Оплата на кассе засчитана кражей")
	TEST_ASSERT(SSeconomy.move(victim, own, 100, ECON_TRANSFER, traitor, "Перевод"), "Перевод")
	TEST_ASSERT_EQUAL(hoard.stolen, 100, "Перевод с чужого счёта не засчитан кражей")
	qdel(hoard)

	var/datum/objective/economy/drain_head/drain = econ_objective_new(/datum/objective/economy/drain_head, traitor.mind)
	drain.target = traitor.mind
	drain.target_account_id = victim.account_id
	TEST_ASSERT(SSeconomy.move(victim, own, 500, ECON_REGISTER, traitor, "Касса"), "Оплата на кассе")
	TEST_ASSERT_EQUAL(drain.drained, 0, "Оплата на кассе засчитана выкачкой")
	TEST_ASSERT(SSeconomy.move(victim, own, 100, ECON_TRANSFER, traitor, "Перевод"), "Перевод")
	TEST_ASSERT_EQUAL(drain.drained, 100, "Перевод со счёта главы не засчитан выкачкой")

/// Снабжению, сервису и командованию экономическое задание выпадает вдвое чаще настройки, остальным - вдвое реже.
/datum/unit_test/economy_objectives/chance_by_job/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestchance")
	SSeconomy.settings.traitor_econ_objective_chance = 20
	var/list/expected = list("Cargo Technician" = 40, "Captain" = 40, "Bartender" = 40, "Scientist" = 10, "Assistant" = 10)
	for(var/role in expected)
		traitor.mind.assigned_role = role
		TEST_ASSERT_EQUAL(econ_objective_chance(traitor.mind), expected[role], "Шанс для [role]")
	SSeconomy.settings.traitor_econ_objective_chance = 60
	traitor.mind.assigned_role = "Quartermaster"
	TEST_ASSERT_EQUAL(econ_objective_chance(traitor.mind), 100, "Шанс выше 100")

/// Саботаж без доступной цели предатель не получает: пустая цель роняла итоги смены.
/datum/unit_test/economy_objectives/sabotage_needs_target
	var/list/saved_sabotages

/datum/unit_test/economy_objectives/sabotage_needs_target/Destroy()
	if(saved_sabotages)
		GLOB.possible_sabotages = saved_sabotages
	return ..()

/datum/unit_test/economy_objectives/sabotage_needs_target/Run()
	GLOB.round_type = ROUNDTYPE_DYNAMIC_HARD
	SSeconomy.settings.traitor_econ_objective_chance = 0
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestsaboteur")
	var/datum/antagonist/traitor/holder = new
	allocated += holder
	holder.owner = traitor.mind
	var/datum/traitor_class/human/human_class = GLOB.traitor_classes[/datum/traitor_class/human]
	saved_sabotages = GLOB.possible_sabotages
	GLOB.possible_sabotages = list("нет саботажа")
	for(var/attempt in 1 to 80)
		human_class.forge_single_objective(holder)
		for(var/datum/objective/sabotage/sabotage in holder.objectives)
			TEST_ASSERT_NOTNULL(sabotage.targetinfo, "Выдан саботаж без цели")
		QDEL_LIST(holder.objectives)

/// Текст экономического задания - короткое «что сделать» с числом, правила и оговорки - в подсказке «Как выполнить».
/datum/unit_test/economy_objectives/texts/Run()
	var/datum/antag_opt_in_test_world/world_state = allocate(/datum/antag_opt_in_test_world)
	world_state.set_hard_round(src)
	CONFIG_SET(number/antag_opt_in_command_min, ANTAG_OPT_IN_NOT_TARGET)
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestwriter")
	var/datum/mind/head = antag_opt_in_crew(ANTAG_OPT_IN_TEMPORARY, "Captain")
	var/datum/bank_account/head_account = allocate(/datum/bank_account, "Econ Test Captain")
	var/mob/living/carbon/human/head_body = head.current
	head_body.account_id = head_account.account_id
	world_state.set_crew(list(traitor.mind, head))
	for(var/objective_type in subtypesof(/datum/objective/economy))
		var/datum/objective/economy/objective = econ_objective_new(objective_type, traitor.mind)
		TEST_ASSERT(objective.forge(), "[objective_type] не выдано")
		var/goal = objective.goal_text()
		var/datum/objective/economy/crash_stock/crash = objective
		var/number = istype(crash) ? "[crash.percent]%" : "[objective.target_amount] кр."
		TEST_ASSERT(findtext(goal, number), "[objective_type]: в тексте нет [number]: [goal]")
		TEST_ASSERT(length_char(goal) <= 160, "[objective_type]: текст задания длиннее 160 знаков: [goal]")
		TEST_ASSERT(!findtext(goal, "аудит") && !findtext(goal, "засчитыва"), "[objective_type]: оговорки в тексте задания: [goal]")
		TEST_ASSERT(length(objective.how_to_text()), "[objective_type]: нет подсказки «Как выполнить»")

/// Цели снимают подписки на экономику и биржу при удалении.
/datum/unit_test/economy_objectives/create_and_destroy/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestdestroyer")
	for(var/objective_type in subtypesof(/datum/objective/economy))
		var/datum/objective/economy/objective = new objective_type
		objective.owner = traitor.mind
		objective.forge()
		qdel(objective)
		for(var/datum/subsystem as anything in list(SSeconomy, SSmarket))
			for(var/signal in subsystem.comp_lookup)
				var/listeners = subsystem.comp_lookup[signal]
				TEST_ASSERT(listeners != objective && !(islist(listeners) && (objective in listeners)), "[objective_type] остался подписан на [signal]")

/// Прибыль на бирже считается с выдачи цели по всем счетам, с которых владелец торговал: убыток выброшенной карты остаётся, продажа в конце смены не в счёт.
/datum/unit_test/economy_trading/insider/econ_objective_profit/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtesttrader", 50000)
	var/datum/bank_account/own = econ_account_of(traitor)
	var/ticker = company.ticker
	var/count = round((SSeconomy.settings.stock_position_cap - 1) / max(company.price, company.base_price))
	TEST_ASSERT_NULL(SSmarket.try_buy_shares(own, ticker, count), "Покупка до задания")
	company.apply_shock(0.25)
	expire_cooldown(own, ticker)
	TEST_ASSERT_NULL(SSmarket.try_sell_shares(own, ticker, count), "Продажа до задания")
	TEST_ASSERT(own.realized_stock_profit > 0, "Прибыли до задания нет")

	var/datum/objective/economy/stock_profit/objective = econ_objective_new(/datum/objective/economy/stock_profit, traitor.mind)
	TEST_ASSERT(objective.forge(), "Прибыль на бирже не выдана")
	var/threshold = SSeconomy.settings.audit_insider_threshold
	TEST_ASSERT(objective.target_amount >= threshold * ECON_OBJECTIVE_STOCK_MIN / 100 && objective.target_amount <= threshold * ECON_OBJECTIVE_STOCK_MAX / 100, "Сумма прибыли [objective.target_amount] вне диапазона")
	TEST_ASSERT(!objective.check_completion(), "Прибыль до задания засчитана")

	var/obj/item/anon_account_card/losing = econ_objective_anon_card(traitor)
	econ_test_set_balance(losing.account, 50000)
	TEST_ASSERT_NULL(SSmarket.try_buy_shares(losing.account, ticker, 10), "Покупка с убыточной карты")
	company.apply_shock(-0.25)
	expire_cooldown(losing.account, ticker)
	TEST_ASSERT_NULL(SSmarket.try_sell_shares(losing.account, ticker, 10), "Продажа с убыточной карты")
	var/loss = losing.account.realized_stock_profit
	TEST_ASSERT(loss < 0, "Убытка нет: [loss]")
	losing.forceMove(get_step(traitor, EAST))

	var/obj/item/anon_account_card/anon = econ_objective_anon_card(traitor)
	econ_test_set_balance(anon.account, 50000)
	count = round((SSeconomy.settings.stock_position_cap - 1) / max(company.price, company.base_price))
	TEST_ASSERT_NULL(SSmarket.try_buy_shares(anon.account, ticker, count), "Покупка с анонимной карты")
	company.apply_shock(0.25)
	expire_cooldown(anon.account, ticker)
	TEST_ASSERT_NULL(SSmarket.try_sell_shares(anon.account, ticker, count), "Продажа с анонимной карты")
	var/gain = anon.account.realized_stock_profit
	TEST_ASSERT(gain + loss > 0, "Сделка не окупила убыток: [gain] и [loss]")
	objective.target_amount = gain
	TEST_ASSERT(!objective.check_completion(), "Убыток выброшенной карты не учтён")
	TEST_ASSERT(findtext(objective.explanation_text, "прибыль [gain + loss] из [gain] кр."), "Итог без прогресса: [objective.explanation_text]")
	objective.target_amount = gain + loss
	TEST_ASSERT(objective.check_completion(), "Прибыль с анонимной карты не засчитана")

	expire_cooldown(own, ticker)
	TEST_ASSERT_NULL(SSmarket.try_buy_shares(own, ticker, 10), "Покупка перед концом смены")
	company.apply_shock(0.25)
	var/realized_before = own.realized_stock_profit
	SSmarket.sell_off_shares()
	TEST_ASSERT(!own.shares[ticker] && own.realized_stock_profit != realized_before, "Акции не проданы в конце смены")
	TEST_ASSERT(findtext(objective.progress_text(), "прибыль [gain + loss] из"), "Продажа в конце смены засчитана в цель: [objective.progress_text()]")

/// Продажа акций главы в конце смены пополняет его счёт, но выкачку не срывает: зачисленное автопродажей в остаток не идёт.
/datum/unit_test/economy_trading/insider/econ_objective_drain_autosold/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestautodrain")
	var/mob/living/carbon/human/head = econ_objective_traitor("econtestautohead")
	var/datum/bank_account/head_account = econ_account_of(head)
	var/datum/objective/economy/drain_head/objective = econ_objective_new(/datum/objective/economy/drain_head, traitor.mind)
	objective.target = head.mind
	objective.target_account_id = head_account.account_id
	objective.target_amount = 1000
	objective.drained = 1000
	econ_test_set_balance(head_account, ECON_OBJECTIVE_DRAIN_LEFT / 2)
	TEST_ASSERT(objective.check_completion(), "test premise: выкачка засчитана до конца смены")
	company.price = 50
	head_account.shares = list("AGRO" = 40)
	head_account.cost_basis = list("AGRO" = 2000)
	SSmarket.sell_off_shares()
	TEST_ASSERT(head_account.account_balance > ECON_OBJECTIVE_DRAIN_LEFT, "test premise: автопродажа пополнила счёт главы: [head_account.account_balance]")
	TEST_ASSERT(objective.check_completion(), "Продажа акций главы в конце смены сорвала выкачку")
	TEST_ASSERT(findtext(objective.progress_text(), "на счёте [ECON_OBJECTIVE_DRAIN_LEFT / 2] кр."), "Прогресс считает деньги автопродажи: [objective.progress_text()]")

/// Обвал засчитывается только пока действует своя плохая фальшивка: падение без неё, от чужой фальшивки и после опровержения не в счёт; чужую фальшивку о компании задания не пропускают, пока жив владелец.
/datum/unit_test/economy_trading/insider/econ_objective_crash/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestcrasher")
	var/mob/living/carbon/human/stranger = econ_objective_traitor("econteststranger")
	econ_test_traitor(stranger)

	var/datum/objective/economy/crash_stock/rolled = econ_objective_new(/datum/objective/economy/crash_stock, traitor.mind)
	SSmarket.press_released = SSmarket.companies - company.ticker
	TEST_ASSERT(rolled.forge(), "Обвал не выдан")
	econ_objective_assign(traitor, rolled)
	TEST_ASSERT_EQUAL(rolled.company_ticker, company.ticker, "Выбрана компания, о которой фальшивка уже была")
	TEST_ASSERT(rolled.percent >= ECON_OBJECTIVE_CRASH_MIN && rolled.percent <= ECON_OBJECTIVE_CRASH_MAX, "Процент обвала [rolled.percent]")
	var/datum/objective/economy/crash_stock/second = econ_objective_new(/datum/objective/economy/crash_stock, stranger.mind)
	TEST_ASSERT(!second.forge(), "Вторая цель на ту же компанию")
	SSmarket.press_released = list()
	qdel(rolled)
	qdel(second)

	var/datum/objective/economy/crash_stock/objective = econ_objective_new(/datum/objective/economy/crash_stock, traitor.mind)
	TEST_ASSERT(objective.setup(company.ticker, 25), "Обвал не настроен")
	econ_objective_assign(traitor, objective)
	company.apply_shock(-0.15)
	market_tick()
	TEST_ASSERT(!objective.check_completion(), "Падение без фальшивки засчитано")
	var/obj/item/press_release_kit/stranger_kit = allocate(/obj/item/press_release_kit)
	stranger.put_in_hands(stranger_kit)
	var/ready_at = SSmarket.press_release_ready_at
	TEST_ASSERT(!stranger_kit.use_kit(stranger, company, FALSE), "Чужая фальшивка о компании задания принята")
	TEST_ASSERT(!QDELETED(stranger_kit) && SSmarket.press_release_ready_at == ready_at && !(company.ticker in SSmarket.press_released), "Отказ потратил черновик или кулдаун")
	TEST_ASSERT(findtext(objective.how_to_text(), "не чаще раза в [SSmarket.press_release_cooldown()] мин."), "Подсказка без кулдауна сектора")

	var/mob/living/carbon/human/late_owner = econ_objective_traitor("econtestcrashowner")
	var/datum/objective/economy/crash_stock/dead_owner = econ_objective_new(/datum/objective/economy/crash_stock, late_owner.mind)
	var/datum/stock_company/abandoned = SSmarket.get_company("SOLX")
	TEST_ASSERT(dead_owner.setup(abandoned.ticker, 25), "Обвал не настроен")
	econ_objective_assign(late_owner, dead_owner)
	late_owner.death()
	abandoned.apply_shock(-0.15)
	TEST_ASSERT(stranger_kit.use_kit(stranger, abandoned, FALSE), "Компания мёртвого владельца задания осталась закрыта")
	market_tick()
	TEST_ASSERT(abandoned.price <= dead_owner.start_price * 0.75, "Чужая фальшивка не уронила цену: [abandoned.price]")
	TEST_ASSERT(!dead_owner.check_completion(), "Чужая фальшивка засчитана")

	SSmarket.press_release_ready_at = 0
	var/datum/stock_company/weak = SSmarket.get_company("PRSP")
	var/datum/objective/economy/crash_stock/weak_objective = econ_objective_new(/datum/objective/economy/crash_stock, traitor.mind)
	TEST_ASSERT(weak_objective.setup(weak.ticker, 25), "Обвал не настроен")
	weak.apply_shock(-0.15)
	market_tick()
	var/obj/item/press_release_kit/kit = allocate(/obj/item/press_release_kit)
	traitor.put_in_hands(kit)
	TEST_ASSERT(kit.use_kit(traitor, weak, FALSE), "Своя фальшивка не принята")
	TEST_ASSERT(!weak_objective.check_completion(), "Засчитано до выхода фальшивки")
	market_tick()
	TEST_ASSERT(weak_objective.check_completion(), "Своя фальшивка на слабых акциях не засчитана")

	SSmarket.press_release_ready_at = 0
	var/datum/stock_company/strong = SSmarket.get_company("EINS")
	var/datum/objective/economy/crash_stock/during = econ_objective_new(/datum/objective/economy/crash_stock, traitor.mind)
	TEST_ASSERT(during.setup(strong.ticker, 25), "Обвал не настроен")
	var/datum/objective/economy/crash_stock/after = econ_objective_new(/datum/objective/economy/crash_stock, traitor.mind)
	TEST_ASSERT(after.setup(strong.ticker, 60), "Обвал не настроен")
	var/obj/item/press_release_kit/second_kit = allocate(/obj/item/press_release_kit)
	traitor.put_in_hands(second_kit)
	TEST_ASSERT(second_kit.use_kit(traitor, strong, FALSE), "Своя фальшивка не принята")
	market_tick()
	TEST_ASSERT(!during.check_completion(), "Одной фальшивки на сильных акциях хватило: [strong.price]")
	strong.apply_shock(-0.2)
	market_tick()
	TEST_ASSERT(during.check_completion(), "Падение, пока действует своя фальшивка, не засчитано")
	release_on_tick(queued_refutation(strong))
	strong.apply_shock(-0.6)
	market_tick()
	TEST_ASSERT(strong.price <= after.start_price * 0.4, "Цена не упала после опровержения: [strong.price]")
	TEST_ASSERT(!after.check_completion(), "Падение после опровержения засчитано")
	TEST_ASSERT(findtext(after.explanation_text, "самая низкая цена при вашей фальшивке"), "Итог без прогресса: [after.explanation_text]")

/// Обвал считается по цене без сдвига от работы отделов: рост от работы при выдаче не завышает планку, а падение от работы СБ не засчитывается.
/datum/unit_test/economy_trading/insider/econ_objective_crash_work/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestcrashwork")
	var/datum/stock_company/cybersun = SSmarket.get_company("CYBS")
	cybersun.add_work(0.1, SSmarket.work_stock_cap)
	var/clean_price = cybersun.price / 1.1
	var/datum/objective/economy/crash_stock/objective = econ_objective_new(/datum/objective/economy/crash_stock, traitor.mind)
	TEST_ASSERT(objective.setup(cybersun.ticker, 25), "Обвал не настроен")
	econ_objective_assign(traitor, objective)
	if(abs(objective.start_price - clean_price) >= 0.01)
		TEST_FAIL("Планка обвала от цены с ростом от работы: [objective.start_price] вместо [clean_price]")
	objective.fake_until = world.time + 10 MINUTES
	cybersun.add_work(-0.3, SSmarket.work_stock_cap)
	cybersun.apply_shock(-0.1)
	market_tick()
	TEST_ASSERT(!objective.check_completion(), "Падение от работы станции засчитано в обвал: цена [cybersun.price], без работы [cybersun.price / (1 + cybersun.work_boost)]")
	cybersun.apply_shock(-0.2)
	market_tick()
	TEST_ASSERT(objective.check_completion(), "Обвал без учёта работы не засчитан: [objective.explanation_text]")

/// Снятый антагонист не держит компанию своим заданием на обвал.
/datum/unit_test/economy_trading/insider/econ_objective_crash_removed/Run()
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestcrashremoved")
	var/datum/objective/economy/crash_stock/objective = econ_objective_new(/datum/objective/economy/crash_stock, traitor.mind)
	TEST_ASSERT(objective.setup(company.ticker, 25), "Обвал не настроен")
	var/datum/antagonist/custom/role = new
	role.silent = TRUE
	traitor.mind.add_antag_datum(role)
	role.objectives += objective
	TEST_ASSERT(econ_press_release_reserved(company), "Задание действующего антагониста не держит компанию")
	traitor.mind.remove_antag_datum(/datum/antagonist/custom)
	TEST_ASSERT(!econ_press_release_reserved(company), "Снятый антагонист держит компанию")

/// Контрабанда засчитывается с выдачи цели по продажам Вольным торговцам, где владелец касался товара последним.
/datum/unit_test/economy_contraband/econ_objective_smuggle/Run()
	econ_test_contraband_ready()
	SSeconomy.settings.customs_chance = 0
	var/mob/living/carbon/human/traitor = econ_objective_traitor("econtestsmuggler")
	var/key = ckey(traitor.mind.key)
	var/obj/machinery/computer/cargo/console = allocate(/obj/machinery/computer/cargo)
	var/obj/item/card/emag/emag = allocate(/obj/item/card/emag)
	traitor.put_in_active_hand(emag)
	emag.melee_attack_chain(traitor, console)
	TEST_ASSERT(SSmarket.contraband_buyer(), "Вольные торговцы не открылись")
	SSshuttle.supply.export_categories = console.get_export_categories()

	var/obj/item/card/id/syndicate/early = new(shuttle_crate())
	early.fingerprintslast = key
	SSshuttle.supply.sell()
	TEST_ASSERT(QDELETED(early) && SSmarket.contraband_exported_by[key] > 0, "Контрабанда до задания не продана")

	var/datum/objective/economy/smuggle/objective = econ_objective_new(/datum/objective/economy/smuggle, traitor.mind)
	TEST_ASSERT(objective.forge(), "Контрабанда не выдана")
	var/per_tc = SSeconomy.settings.contraband_value_per_tc
	TEST_ASSERT(objective.target_amount >= per_tc * ECON_OBJECTIVE_SMUGGLE_MIN && objective.target_amount <= per_tc * ECON_OBJECTIVE_SMUGGLE_MAX, "Сумма контрабанды [objective.target_amount] вне диапазона")
	TEST_ASSERT(!objective.check_completion(), "Продажа до задания засчитана")

	var/obj/item/card/id/syndicate/foreign = new(shuttle_crate())
	foreign.fingerprintslast = "econtestbystander"
	SSshuttle.supply.sell()
	TEST_ASSERT(QDELETED(foreign), "Чужая контрабанда не продана")
	TEST_ASSERT(!objective.check_completion(), "Чужая продажа засчитана")
	TEST_ASSERT(findtext(objective.explanation_text, "продано 0 из [objective.target_amount] кр."), "Чужая продажа в прогрессе: [objective.explanation_text]")
	var/obj/item/card/id/syndicate/smuggled = new(shuttle_crate())
	smuggled.fingerprintslast = key
	var/expected = econ_export_report_value(export_item_and_contents(smuggled, SSshuttle.supply.export_categories, delete_unsold = FALSE, dry_run = TRUE))
	TEST_ASSERT(expected > 0, "Вольные торговцы не оценили карту")
	objective.target_amount = expected
	SSshuttle.supply.sell()
	TEST_ASSERT(QDELETED(smuggled), "Карта не продана")
	TEST_ASSERT(objective.check_completion(), "Своя контрабанда не засчитана")
	TEST_ASSERT(findtext(objective.explanation_text, "продано [expected] из [expected] кр."), "Итог без прогресса: [objective.explanation_text]")
