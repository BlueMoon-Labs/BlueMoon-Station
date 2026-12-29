/datum/unit_test/economy_ui_treasury
	abstract_type = /datum/unit_test/economy_ui_treasury
	var/list/saved_balances = list()
	var/list/saved_treasury_requests
	var/saved_tax_rate
	var/saved_tax_band
	var/list/saved_tax_band_held
	var/saved_tax_band_checked
	var/saved_tax_mood
	var/list/accounts_before
	/// Списки аудита казны: тесты открывают счета из неё
	var/list/saved_treasury_audit

/datum/unit_test/economy_ui_treasury/New()
	. = ..()
	for(var/id in SSeconomy.departments)
		var/datum/economy_department/department = SSeconomy.departments[id]
		saved_balances[id] = department.account.account_balance
	saved_treasury_requests = SSeconomy.treasury_requests
	SSeconomy.treasury_requests = list()
	saved_tax_rate = SSeconomy.tax_rate
	saved_tax_band = SSeconomy.tax_band
	saved_tax_band_held = SSeconomy.tax_band_held.Copy()
	saved_tax_band_checked = SSeconomy.tax_band_checked
	saved_tax_mood = SSeconomy.tax_mood
	accounts_before = SSeconomy.bank_accounts.Copy()
	var/datum/bank_account/treasury = SSeconomy.treasury()
	saved_treasury_audit = list(treasury.audit_outflows, treasury.audit_watch, treasury.audit_pool)
	treasury.audit_outflows = null
	treasury.audit_watch = null
	treasury.audit_pool = null

/datum/unit_test/economy_ui_treasury/Destroy()
	for(var/datum/bank_account/opened as anything in SSeconomy.bank_accounts - accounts_before)
		qdel(opened)
	for(var/id in saved_balances)
		var/datum/economy_department/department = SSeconomy.departments[id]
		econ_test_set_balance(department.account, saved_balances[id])
	QDEL_LIST(SSeconomy.treasury_requests)
	SSeconomy.treasury_requests = saved_treasury_requests
	SSeconomy.tax_rate = saved_tax_rate
	deltimer(SSeconomy.tax_mood_timer)
	SSeconomy.tax_mood_timer = null
	SSeconomy.tax_band = saved_tax_band
	SSeconomy.tax_band_held = saved_tax_band_held
	SSeconomy.tax_band_checked = saved_tax_band_checked
	SSeconomy.tax_mood = saved_tax_mood
	var/datum/bank_account/treasury = SSeconomy.treasury()
	treasury.audit_outflows = saved_treasury_audit[1]
	treasury.audit_watch = saved_treasury_audit[2]
	treasury.audit_pool = saved_treasury_audit[3]
	return ..()

/// Человек со своим счётом отдела; с job_type - по должности и её доступу, иначе с заданными доступами на ID.
/datum/unit_test/economy_ui_treasury/proc/make_person(department_id, list/access, job_type)
	var/mob/living/carbon/human/person = allocate(/mob/living/carbon/human)
	var/datum/bank_account/account = new("econ_test_treasury_[department_id]")
	account.department_id = department_id
	account.pay_grade = PAY_GRADE_EASY
	account.bind_owner(person)
	person.account_id = account.account_id
	if(job_type)
		var/datum/job/job = SSjob.GetJobType(job_type)
		access = job.access.Copy()
		person.mind_initialize()
		person.mind.assigned_role = job.title
	if(access)
		econ_test_badge(person, access)
	return person

/datum/unit_test/economy_ui_treasury/proc/press(mob/living/user, datum/host, action, list/params = list())
	var/datum/tgui/window = allocate(/datum/tgui, user, host, "NtosTreasury")
	window.status = UI_INTERACTIVE
	usr = user
	host.ui_act(action, params, window)
	usr = null
	var/datum/computer_file/program/treasury/program = host
	var/obj/machinery/computer/account_database/console = host
	if(istype(console))
		program = console.program
	return program.messages[REF(user)]

/// Клерк и мостовой офицер с доступом ГП казной не управляют; ГП по должности и капитан по ID - управляют, налог не выше потолка.
/datum/unit_test/economy_ui_treasury/rights/Run()
	var/obj/machinery/computer/account_database/console = allocate(/obj/machinery/computer/account_database)
	var/mob/living/carbon/human/clerk = make_person(ACCOUNT_CIV)
	var/mob/living/carbon/human/bridge_officer = make_person(ACCOUNT_SEC, list(ACCESS_HOP, ACCESS_HEADS))
	var/mob/living/carbon/human/hop = make_person(ACCOUNT_SRV, job_type = /datum/job/hop)
	var/mob/living/carbon/human/captain = make_person(ACCOUNT_SEC, list(ACCESS_CAPTAIN))
	SSeconomy.tax_rate = 5
	var/refusal = press(clerk, console, "set_tax", list("rate" = "25"))
	TEST_ASSERT_EQUAL(SSeconomy.tax_rate, 5, "Клерк налог не меняет")
	TEST_ASSERT_EQUAL(refusal, "Казной управляют только капитан и глава персонала.", "Отказ объяснён")
	press(bridge_officer, console, "set_tax", list("rate" = "25"))
	TEST_ASSERT_EQUAL(SSeconomy.tax_rate, 5, "Доступ ГП на ID без должности не даёт прав")
	press(hop, console, "set_tax", list("rate" = "25"))
	TEST_ASSERT_EQUAL(SSeconomy.tax_rate, min(25, SSeconomy.settings.tax_max), "ГП меняет налог")
	press(captain, console, "set_tax", list("rate" = "1000"))
	TEST_ASSERT_EQUAL(SSeconomy.tax_rate, SSeconomy.settings.tax_max, "Налог не выше потолка")
	var/garbage = press(captain, console, "set_tax", list("rate" = "много"))
	TEST_ASSERT_EQUAL(garbage, "Неверная ставка.", "Строка вместо числа")
	TEST_ASSERT_EQUAL(SSeconomy.tax_rate, SSeconomy.settings.tax_max, "Мусор налог не меняет")
	var/list/clerk_data = console.program.treasury_data(clerk)
	TEST_ASSERT(!clerk_data["can_manage"], "Клерк видит казну только для чтения")
	TEST_ASSERT(!("accounts" in clerk_data), "Клерку не видны счета экипажа")
	var/list/hop_data = console.program.treasury_data(hop)
	TEST_ASSERT(hop_data["can_manage"], "ГП управляет")
	TEST_ASSERT_EQUAL(length(hop_data["accounts"]), length(SSeconomy.bank_accounts), "ГП видит все личные счета")

/// Налог выше порога дольше tax_mood_minutes - недовольство: оплата работы отделам и премия ниже, NT забирает большую долю налога, об этом объявляют; до порога довольства - премия выше. Время в полосе копится: сброс налога на минуту отсчёт не обнуляет. Вернули налог в обычные пределы - настроение проходит сразу. Без прибавки к премии довольства нет.
/datum/unit_test/economy_ui_treasury/tax_mood/Run()
	var/datum/economy_settings/settings = SSeconomy.settings
	var/obj/machinery/computer/account_database/console = allocate(/obj/machinery/computer/account_database)
	var/mob/living/carbon/human/captain = make_person(ACCOUNT_SEC, list(ACCESS_CAPTAIN))
	var/mob/living/carbon/human/doctor = make_person(ACCOUNT_MED)
	var/datum/bank_account/doctor_account = econ_account_of(doctor)
	var/datum/economy_department/medical = SSeconomy.get_department(ACCOUNT_MED)
	var/price = settings.work_prices[WORK_MED_REVIVE]
	var/above = settings.tax_unrest_above
	var/minutes = settings.tax_mood_minutes
	SSeconomy.set_tax_rate(above)
	SSeconomy.tax_band_held = list(TAX_MOOD_UNREST = 0, TAX_MOOD_GOODWILL = 0)
	SSeconomy.update_tax_mood()

	var/answer = press(captain, console, "set_tax", list("rate" = "[above + 1]"))
	TEST_ASSERT_EQUAL(answer, "Налог: [above + 1]%.", "Ответ на установку налога - не только ставка")
	var/hint = SSeconomy.tax_mood_hint()
	TEST_ASSERT(findtext(hint, "Если налог продержится выше [above]% ещё [minutes] мин., экипаж станет недоволен"), "Капитана не предупредили о недовольстве: [hint]")
	TEST_ASSERT_EQUAL(console.program.treasury_data(captain)["tax_mood_hint"], hint, "Окно казны не показывает предупреждение")
	TEST_ASSERT_EQUAL(SSeconomy.tax_mood, TAX_MOOD_NONE, "Недовольство сразу после установки налога")
	TEST_ASSERT_NOTNULL(SSeconomy.tax_mood_timer, "Нет таймера проверки настроения")

	SSeconomy.tax_band_checked -= (minutes - 1) MINUTES
	press(captain, console, "set_tax", list("rate" = "[above]"))
	press(captain, console, "set_tax", list("rate" = "[above + 1]"))
	TEST_ASSERT_EQUAL(SSeconomy.tax_mood, TAX_MOOD_NONE, "Недовольство раньше срока")
	var/progress = SSeconomy.tax_mood_progress()
	TEST_ASSERT(findtext(progress, "держится [minutes - 1] из [minutes] мин."), "Сброс налога на минуту обнулил отсчёт: [progress]")
	SSeconomy.tax_band_checked -= 1 MINUTES
	var/announced = SSeconomy.update_tax_mood()
	TEST_ASSERT_EQUAL(SSeconomy.tax_mood, TAX_MOOD_UNREST, "Налог выше порога набрал срок, а недовольства нет")
	TEST_ASSERT(findtext(announced, "Налог выше [above]% держится уже [minutes] мин. (сейчас [above + 1]%)"), "Объявление не называет порог и ставку: [announced]")
	TEST_ASSERT(findtext(announced, "на [settings.tax_unrest_work_cut]% меньше"), "Объявление не называет цену недовольства: [announced]")
	TEST_ASSERT(findtext(console.program.treasury_data(captain)["tax_mood_note"], "недоволен"), "Окно казны не показывает недовольство")
	TEST_ASSERT_EQUAL(SSeconomy.tax_mood_progress(), "", "При действующем недовольстве отсчёт ещё идёт")

	var/before = medical.account.account_balance
	var/personal_before = doctor_account.account_balance
	var/paid = SSeconomy.record_work(ACCOUNT_MED, WORK_MED_REVIVE, 1, doctor)
	TEST_ASSERT_EQUAL(paid, round(price * (100 - settings.tax_unrest_work_cut) / 100), "Оплата работы при недовольстве не снижена")
	TEST_ASSERT_EQUAL(medical.account.account_balance - before, paid, "Бюджет получил не столько")
	var/premium = round(paid * settings.work_personal_share / 100)
	TEST_ASSERT_EQUAL(doctor_account.account_balance - personal_before, premium - round(premium * SSeconomy.tax_rate / 100), "Премия при недовольстве не от сниженной оплаты")
	var/datum/bank_account/treasury = SSeconomy.treasury()
	var/treasury_before = treasury.account_balance
	doctor_account.credit(1000, ECON_WORK_PREMIUM)
	SSeconomy.collect_tax(doctor_account, 1000, ECON_WORK_PREMIUM)
	var/tax = round(1000 * SSeconomy.tax_rate / 100)
	TEST_ASSERT_EQUAL(treasury.account_balance - treasury_before, tax - round(tax * settings.tax_unrest_nt_share / 100), "При недовольстве NT забирает не tax_unrest_nt_share налога")

	press(captain, console, "set_tax", list("rate" = "[above + 2]"))
	TEST_ASSERT_EQUAL(SSeconomy.tax_mood, TAX_MOOD_UNREST, "Смена налога выше порога сняла недовольство")
	press(captain, console, "set_tax", list("rate" = "[above]"))
	TEST_ASSERT_EQUAL(SSeconomy.tax_mood, TAX_MOOD_NONE, "Возврат налога в обычные пределы не снял недовольство")
	TEST_ASSERT_NULL(SSeconomy.tax_mood_timer, "Таймер настроения остался в обычной полосе")
	TEST_ASSERT_EQUAL(console.program.treasury_data(captain)["tax_mood_note"], "", "Окно казны всё ещё показывает недовольство")
	TEST_ASSERT_EQUAL(SSeconomy.record_work(ACCOUNT_MED, WORK_MED_REVIVE, 1, doctor), price, "Оплата работы не вернулась")

	press(captain, console, "set_tax", list("rate" = "[settings.tax_goodwill_upto]"))
	hint = SSeconomy.tax_mood_hint()
	TEST_ASSERT(findtext(hint, "премия за работу вырастет до [settings.work_personal_share + settings.tax_goodwill_premium_bonus]%"), "Капитана не предупредили о довольстве: [hint]")
	SSeconomy.tax_band_checked -= minutes MINUTES
	announced = SSeconomy.update_tax_mood()
	TEST_ASSERT_EQUAL(SSeconomy.tax_mood, TAX_MOOD_GOODWILL, "Низкий налог держится, а довольства нет")
	TEST_ASSERT(findtext(announced, "Налог не выше [settings.tax_goodwill_upto]% держится уже [minutes] мин. (сейчас [settings.tax_goodwill_upto]%)"), "Нет объявления о довольстве: [announced]")
	personal_before = doctor_account.account_balance
	TEST_ASSERT_EQUAL(SSeconomy.record_work(ACCOUNT_MED, WORK_MED_REVIVE, 1, doctor), price, "Довольство меняет оплату отделу")
	premium = round(price * (settings.work_personal_share + settings.tax_goodwill_premium_bonus) / 100)
	TEST_ASSERT_EQUAL(doctor_account.account_balance - personal_before, premium - round(premium * SSeconomy.tax_rate / 100), "Премия при довольстве не выросла")
	press(captain, console, "set_tax", list("rate" = "[settings.tax_goodwill_upto + 1]"))
	TEST_ASSERT_EQUAL(SSeconomy.tax_mood, TAX_MOOD_NONE, "Повышение налога не сняло довольство")
	TEST_ASSERT_EQUAL(SSeconomy.work_premium_share(), settings.work_personal_share, "Премия не вернулась к обычной")

	var/saved_bonus = settings.tax_goodwill_premium_bonus
	settings.tax_goodwill_premium_bonus = 0
	press(captain, console, "set_tax", list("rate" = "[settings.tax_goodwill_upto]"))
	var/silent_hint = SSeconomy.tax_mood_hint()
	SSeconomy.tax_band_checked -= minutes MINUTES
	announced = SSeconomy.update_tax_mood()
	var/silent_note = SSeconomy.tax_mood_note()
	settings.tax_goodwill_premium_bonus = saved_bonus
	TEST_ASSERT_EQUAL(silent_hint, "", "Без прибавки к премии капитану обещают довольство")
	TEST_ASSERT_NULL(announced, "Без прибавки к премии объявили довольство")
	TEST_ASSERT_EQUAL(silent_note, "", "Без прибавки к премии окна показывают довольство")

/// Перевод из казны в бюджет и между бюджетами: только отделам, сумма из строки, без новых денег, без казны как отдела.
/datum/unit_test/economy_ui_treasury/budgets/Run()
	var/obj/machinery/computer/account_database/console = allocate(/obj/machinery/computer/account_database)
	var/mob/living/carbon/human/captain = make_person(ACCOUNT_SEC, list(ACCESS_CAPTAIN))
	var/mob/living/carbon/human/clerk = make_person(ACCOUNT_CIV)
	var/datum/bank_account/treasury = SSeconomy.treasury()
	var/datum/economy_department/medical = SSeconomy.get_department(ACCOUNT_MED)
	var/datum/economy_department/science = SSeconomy.get_department(ACCOUNT_SCI)
	econ_test_set_balance(treasury, 1000)
	econ_test_set_balance(medical.account, 0)
	econ_test_set_balance(science.account, 0)
	var/minted = SSeconomy.ledger.minted
	var/burned = SSeconomy.ledger.burned
	press(clerk, console, "fund", list("department" = ACCOUNT_MED, "amount" = "400"))
	TEST_ASSERT_EQUAL(medical.account.account_balance, 0, "Клерк не переводит из казны")
	press(captain, console, "fund", list("department" = ACCOUNT_MED, "amount" = "400"))
	TEST_ASSERT_EQUAL(medical.account.account_balance, 400, "Медицина получила из казны")
	TEST_ASSERT_EQUAL(treasury.account_balance, 600, "Казна списана")
	var/short = press(captain, console, "fund", list("department" = ACCOUNT_MED, "amount" = 5000))
	TEST_ASSERT_EQUAL(short, "В казне не хватает денег.", "Больше казны не переводится")
	for(var/bad_amount in list(-100, 0, "abc", null))
		press(captain, console, "fund", list("department" = ACCOUNT_SCI, "amount" = bad_amount))
	press(captain, console, "fund", list("department" = ACCOUNT_CMD, "amount" = 100))
	press(captain, console, "fund", list("department" = "NOPE", "amount" = 100))
	TEST_ASSERT_EQUAL(treasury.account_balance, 600, "Неверные переводы казну не трогают")
	press(captain, console, "move_budget", list("from" = ACCOUNT_MED, "to" = ACCOUNT_SCI, "amount" = "150"))
	TEST_ASSERT_EQUAL(medical.account.account_balance, 250, "Списано с медицины")
	TEST_ASSERT_EQUAL(science.account.account_balance, 150, "Зачислено науке")
	press(captain, console, "move_budget", list("from" = ACCOUNT_MED, "to" = ACCOUNT_MED, "amount" = "50"))
	press(captain, console, "move_budget", list("from" = ACCOUNT_CMD, "to" = ACCOUNT_SCI, "amount" = "50"))
	press(captain, console, "move_budget", list("from" = ACCOUNT_MED, "to" = ACCOUNT_SCI, "amount" = "9999"))
	TEST_ASSERT_EQUAL(medical.account.account_balance, 250, "Неверные переводы бюджеты не трогают")
	TEST_ASSERT_EQUAL(treasury.account_balance, 600, "Казна как отдел не выбирается")
	TEST_ASSERT_EQUAL(SSeconomy.ledger.minted, minted, "Переводы не печатают деньги")
	TEST_ASSERT_EQUAL(SSeconomy.ledger.burned, burned, "Переводы не сжигают деньги")

/// Запрос главы в казну: одобрение переводит сумму, uid и решение приходят строками, без денег в казне запрос ждёт, решённый не меняется.
/datum/unit_test/economy_ui_treasury/requests/Run()
	var/obj/machinery/computer/account_database/console = allocate(/obj/machinery/computer/account_database)
	var/mob/living/carbon/human/hop = make_person(ACCOUNT_SRV, job_type = /datum/job/hop)
	var/mob/living/carbon/human/chief = make_person(ACCOUNT_ENG, list(ACCESS_CE))
	var/datum/bank_account/treasury = SSeconomy.treasury()
	var/datum/economy_department/engineering = SSeconomy.get_department(ACCOUNT_ENG)
	econ_test_set_balance(engineering.account, 0)
	econ_test_set_balance(treasury, 300)
	var/datum/econ_request/treasury/first = engineering.request_treasury(500, "Ремонт", chief)
	var/datum/econ_request/treasury/second = engineering.request_treasury(100, "Лампы", chief)
	TEST_ASSERT(first && second, "Запросы поданы")
	press(chief, console, "resolve_request", list("uid" = "[second.uid]", "approve" = 1))
	TEST_ASSERT_EQUAL(second.status, ECON_REQUEST_PENDING, "Глава отдела сам себе не одобряет")
	var/list/data = console.program.treasury_data(hop)
	var/list/requests = data["requests"]
	TEST_ASSERT_EQUAL(length(requests), 2, "Запросы видны в казне")
	var/list/entry = requests[1]
	TEST_ASSERT_EQUAL(entry["department_name"], engineering.name, "Название отдела в запросе")
	var/short = press(hop, console, "resolve_request", list("uid" = "[first.uid]", "approve" = 1))
	TEST_ASSERT_EQUAL(first.status, ECON_REQUEST_PENDING, "Без денег запрос ждёт")
	TEST_ASSERT_EQUAL(short, "В казне не хватает денег: запрос №[first.uid] ждёт решения.", "Отказ объяснён")
	press(hop, console, "resolve_request", list("uid" = "[second.uid]", "approve" = "1"))
	TEST_ASSERT_EQUAL(second.status, ECON_REQUEST_APPROVED, "ГП одобрил")
	TEST_ASSERT_EQUAL(engineering.account.account_balance, 100, "Деньги в бюджете отдела")
	TEST_ASSERT_EQUAL(treasury.account_balance, 200, "Деньги из казны")
	var/repeat = press(hop, console, "resolve_request", list("uid" = "[second.uid]", "approve" = 0))
	TEST_ASSERT_EQUAL(second.status, ECON_REQUEST_APPROVED, "Решённый запрос не меняется")
	TEST_ASSERT_EQUAL(repeat, "Запрос не найден или уже решён.", "Повтор объяснён")
	var/garbage = press(hop, console, "resolve_request", list("uid" = "[first.uid]", "approve" = "да"))
	TEST_ASSERT_EQUAL(garbage, "Неверное решение.", "Решение не числом отвергнуто")
	press(hop, console, "resolve_request", list("uid" = "[first.uid]", "approve" = 0))
	TEST_ASSERT_EQUAL(first.status, ECON_REQUEST_DENIED, "ГП отклонил")
	TEST_ASSERT_EQUAL(treasury.account_balance, 200, "Отказ казну не трогает")

/// Счёт открывается из казны с бумагой; грейд, отдел и блокировка меняются у чужого счёта экипажа, свой и внестанционный счёт не меняются.
/datum/unit_test/economy_ui_treasury/accounts/Run()
	var/obj/machinery/computer/account_database/console = allocate(/obj/machinery/computer/account_database)
	var/mob/living/carbon/human/hop = make_person(ACCOUNT_SRV, job_type = /datum/job/hop)
	var/mob/living/carbon/human/worker = make_person(ACCOUNT_CIV)
	var/datum/bank_account/own = econ_account_of(hop)
	var/datum/bank_account/member = econ_account_of(worker)
	var/datum/bank_account/treasury = SSeconomy.treasury()
	econ_test_set_balance(treasury, 1000)
	var/minted = SSeconomy.ledger.minted
	var/list/before = SSeconomy.bank_accounts.Copy()
	var/broke = press(hop, console, "open_account", list("holder" = "Иван", "funds" = "5000"))
	TEST_ASSERT_EQUAL(broke, "В казне не хватает денег на начальный взнос.", "Взнос больше казны")
	TEST_ASSERT_EQUAL(length(SSeconomy.bank_accounts - before), 0, "Счёт без денег в казне не открыт")
	press(hop, console, "open_account", list("holder" = "<b>Иван</b> Петров", "funds" = "300"))
	var/list/opened_list = SSeconomy.bank_accounts - before
	TEST_ASSERT_EQUAL(length(opened_list), 1, "Счёт открыт")
	var/datum/bank_account/opened = opened_list[1]
	TEST_ASSERT_EQUAL(opened.account_holder, "Иван Петров", "Имя очищено от разметки")
	TEST_ASSERT_EQUAL(opened.account_balance, 300, "Начальный взнос")
	TEST_ASSERT_EQUAL(treasury.account_balance, 700, "Взнос из казны")
	TEST_ASSERT_EQUAL(SSeconomy.ledger.minted, minted, "Открытие счёта не печатает деньги")
	var/obj/item/paper/notice = locate() in hop.held_items
	TEST_ASSERT_NOTNULL(notice, "Бумага со счётом в руке ГП")
	allocated += notice
	TEST_ASSERT(findtext(notice.get_raw_text(), "[opened.account_id]"), "На бумаге номер счёта")
	press(hop, console, "set_grade", list("number" = "[member.account_id]", "grade" = PAY_GRADE_HARD))
	TEST_ASSERT_EQUAL(member.pay_grade, PAY_GRADE_HARD, "Грейд счёта")
	press(hop, console, "set_grade", list("number" = "[member.account_id]", "grade" = "god"))
	TEST_ASSERT_EQUAL(member.pay_grade, PAY_GRADE_HARD, "Неизвестный грейд не ставится")
	var/self = press(hop, console, "set_grade", list("number" = "[own.account_id]", "grade" = PAY_GRADE_COMMAND))
	TEST_ASSERT_EQUAL(own.pay_grade, PAY_GRADE_EASY, "Свой оклад не меняется")
	TEST_ASSERT_EQUAL(self, "Свой счёт так менять нельзя.", "Отказ себе объяснён")
	var/unowned = press(hop, console, "set_grade", list("number" = "[opened.account_id]", "grade" = PAY_GRADE_EASY))
	TEST_ASSERT_NULL(opened.pay_grade, "Счёт без владельца на смене не ставится на оклад")
	TEST_ASSERT_EQUAL(unowned, "Оклад назначается только счёту члена экипажа.", "Отказ объяснён")
	member.owed_wages = 40
	member.wage_bonus = 10
	press(hop, console, "set_department", list("number" = "[member.account_id]", "department" = ACCOUNT_ENG))
	TEST_ASSERT_EQUAL(member.department_id, ACCOUNT_ENG, "Отдел счёта")
	TEST_ASSERT_EQUAL(member.owed_wages, 0, "Долг прежнего отдела снят")
	TEST_ASSERT_EQUAL(member.wage_bonus, 0, "Надбавка прежнего главы снята")
	press(hop, console, "set_department", list("number" = "[member.account_id]", "department" = ACCOUNT_CMD))
	TEST_ASSERT_EQUAL(member.department_id, ACCOUNT_ENG, "Казна не платит зарплату")
	press(hop, console, "toggle_block", list("number" = "[member.account_id]"))
	TEST_ASSERT(!member.transferable, "Счёт заблокирован")
	press(hop, console, "toggle_block", list("number" = "[member.account_id]"))
	TEST_ASSERT(member.transferable, "Счёт разблокирован")
	press(hop, console, "toggle_block", list("number" = "[own.account_id]"))
	TEST_ASSERT(own.transferable, "Свой счёт не блокируется")

/// Окно открывает счёт с историей и делом аудита, печатает выписку и сводку; поля правил - ровно ожидаемые, без порогов аудита.
/datum/unit_test/economy_ui_treasury/details/Run()
	var/obj/machinery/computer/account_database/console = allocate(/obj/machinery/computer/account_database)
	var/mob/living/carbon/human/hop = make_person(ACCOUNT_SRV, job_type = /datum/job/hop)
	var/mob/living/carbon/human/worker = make_person(ACCOUNT_CIV)
	var/datum/bank_account/member = econ_account_of(worker)
	member.credit(77, ECON_ADMIN)
	press(hop, console, "select_account", list("number" = "[member.account_id]"))
	var/list/data = console.program.treasury_data(hop)
	var/list/details = data["account"]
	TEST_ASSERT_NOTNULL(details, "Счёт открыт в окне")
	TEST_ASSERT_EQUAL(details["number"], member.account_id, "Тот самый счёт")
	var/list/history = details["history"]
	var/list/last = history[length(history)]
	TEST_ASSERT_EQUAL(last["amount"], 77, "История операций")
	press(hop, console, "print_account", list("number" = "[member.account_id]"))
	var/obj/item/paper/report = locate() in hop.held_items
	TEST_ASSERT_NOTNULL(report, "Выписка напечатана")
	allocated += report
	TEST_ASSERT(findtext(report.get_raw_text(), member.account_holder), "В выписке владелец")
	var/busy = press(hop, console, "print_summary")
	TEST_ASSERT_EQUAL(busy, "Принтер ещё печатает.", "Печать не чаще раза в несколько секунд")
	COOLDOWN_RESET(console.program, print_cooldown)
	qdel(report)
	press(hop, console, "print_summary")
	var/obj/item/paper/summary = locate() in hop.held_items
	TEST_ASSERT_NOTNULL(summary, "Сводка напечатана")
	allocated += summary
	var/list/static_data = console.program.treasury_static_data()
	var/static/list/expected = list("tax_max", "grades", "holder_max", "economy_minutes", "wage_minutes", "wage_floor", "owed_cap", "tax_nt_share", "cap_share", "grace_minutes", "treasury_max", "treasury_pending_max", "stall_fee", "stall_minutes", "rich_per_capita", "poor_per_capita", "audit_rights", "unowned_max", "tax_unrest_above", "tax_unrest_cut", "tax_unrest_nt_share", "tax_goodwill_upto", "tax_goodwill_premium", "work_premium_base", "tax_mood_minutes")
	TEST_ASSERT_EQUAL(length(static_data), length(expected), "Лишние или недостающие поля правил")
	for(var/key in expected)
		TEST_ASSERT(key in static_data, "Нет поля [key]")
	var/list/grades = static_data["grades"]
	TEST_ASSERT_EQUAL(length(grades), length(GLOB.econ_pay_grade_names), "Все грейды в окне")

/// Консоль создаёт и удаляет свою программу; ГП и капитан получают казну в КПК; дата для бумаг станции выставлена без консоли.
/datum/unit_test/economy_ui_treasury/console/Run()
	var/obj/machinery/computer/account_database/console = allocate(/obj/machinery/computer/account_database)
	var/datum/computer_file/program/treasury/inner = console.program
	TEST_ASSERT_NOTNULL(inner, "Программа консоли")
	TEST_ASSERT(istype(console.circuit, /obj/item/circuitboard/computer/account_database), "Плата консоли")
	qdel(console)
	TEST_ASSERT(QDELETED(inner), "Программа удалена с консолью")
	for(var/pda_type in list(/obj/item/modular_computer/pda/heads/captain, /obj/item/modular_computer/pda/heads/hop))
		var/obj/item/modular_computer/pda/pda = allocate(pda_type)
		TEST_ASSERT_NOTNULL(locate(/datum/computer_file/program/treasury) in pda.get_all_files(), "[pda_type] без казны")
	TEST_ASSERT(length(GLOB.current_date_string), "Дата станции для бумаг")
	var/mob/living/carbon/human/hop = make_person(ACCOUNT_SRV, job_type = /datum/job/hop)
	var/obj/item/modular_computer/pda/heads/hop/pda = allocate(/obj/item/modular_computer/pda/heads/hop)
	hop.put_in_hands(pda)
	var/datum/computer_file/program/treasury/app = locate() in pda.get_all_files()
	TEST_ASSERT_NOTNULL(app, "Казна в КПК ГП")
	var/datum/economy_department/service = SSeconomy.get_department(ACCOUNT_SRV)
	econ_test_set_balance(SSeconomy.treasury(), 100)
	econ_test_set_balance(service.account, 0)
	press(hop, app, "fund", list("department" = ACCOUNT_SRV, "amount" = 100))
	TEST_ASSERT_EQUAL(service.account.account_balance, 100, "ГП переводит из КПК")

/// Станционный прилавок виден в казне с арендатором и сроком.
/datum/unit_test/economy_ui_treasury/stalls/Run()
	var/obj/machinery/computer/account_database/console = allocate(/obj/machinery/computer/account_database)
	var/mob/living/carbon/human/hop = make_person(ACCOUNT_SRV, job_type = /datum/job/hop)
	var/mob/living/carbon/human/renter = make_person(ACCOUNT_CIV)
	var/datum/bank_account/renter_account = econ_account_of(renter)
	var/obj/machinery/vending/custom/stall = allocate(/obj/machinery/vending/custom)
	stall.make_rentable()
	stall.set_renter(renter_account, world.time + 10 MINUTES)
	var/list/data = console.program.treasury_data(hop)
	var/list/found
	for(var/list/entry as anything in data["stalls"])
		if(entry["renter"] == renter_account.account_holder)
			found = entry
	TEST_ASSERT_NOTNULL(found, "Прилавок с арендатором в казне")
	TEST_ASSERT(found["active"], "Аренда идёт")
	TEST_ASSERT_EQUAL(found["until"], stall.rent_end_text(), "Срок аренды")
	stall.set_renter(null, 0)

/// Взносы из казны ниже порога на разные новые счета без владельца складываются в одно дело оттока.
/datum/unit_test/economy_ui_treasury/pooled_siphon
	var/list/saved_flags

/datum/unit_test/economy_ui_treasury/pooled_siphon/New()
	. = ..()
	saved_flags = SSeconomy.audit_flags
	SSeconomy.audit_flags = list()

/datum/unit_test/economy_ui_treasury/pooled_siphon/Destroy()
	QDEL_LIST(SSeconomy.audit_flags)
	SSeconomy.audit_flags = saved_flags
	return ..()

/datum/unit_test/economy_ui_treasury/pooled_siphon/Run()
	var/obj/machinery/computer/account_database/console = allocate(/obj/machinery/computer/account_database)
	var/mob/living/carbon/human/hop = make_person(ACCOUNT_SRV, job_type = /datum/job/hop)
	var/datum/bank_account/treasury = SSeconomy.treasury()
	var/part = round(SSeconomy.settings.audit_bonus_threshold * 0.4)
	econ_test_set_balance(treasury, part * 3)
	for(var/i in 1 to 3)
		COOLDOWN_RESET(console.program, print_cooldown)
		press(hop, console, "open_account", list("holder" = "Пустой [i]", "funds" = "[part]"))
		for(var/obj/item/paper/notice in hop.held_items)
			qdel(notice)
		if(i < 3)
			TEST_ASSERT_EQUAL(length(SSeconomy.flags_for(treasury)), 0, "Взнос [i] ниже порога не помечен")
	TEST_ASSERT_EQUAL(treasury.account_balance, 0, "Все три счёта открыты")
	var/list/flags = SSeconomy.flags_for(treasury)
	TEST_ASSERT_EQUAL(length(flags), 1, "Три взноса на разные счета без владельца - одно дело")
	var/datum/econ_audit_flag/flag = flags[1]
	TEST_ASSERT_EQUAL(flag.kind, AUDIT_FLAG_BUDGET_SIPHON, "Дело оттока")
	TEST_ASSERT_EQUAL(flag.amount, part * 3, "Сумма дела - все взносы")

/datum/unit_test/economy_ui_treasury/orbital
	abstract_type = /datum/unit_test/economy_ui_treasury/orbital
	var/list/saved_objectives
	var/list/saved_seeded_tiers
	var/saved_cargo_points
	var/saved_completions
	var/list/saved_rewards
	var/list/saved_offers
	var/list/saved_bonus_rewards = list()
	var/list/saved_tier_completions = list()

/datum/unit_test/economy_ui_treasury/orbital/New()
	. = ..()
	saved_objectives = SSorbits.active_objectives
	saved_seeded_tiers = SSorbits.seeded_objective_tiers
	saved_cargo_points = GLOB.cargo_objective_points
	saved_completions = SSorbits.expedition_completions
	saved_rewards = SSorbits.pending_expedition_rewards
	saved_offers = SSorbits.possible_objectives
	SSorbits.active_objectives = list()
	SSorbits.seeded_objective_tiers = list()
	SSorbits.expedition_completions = 0
	SSorbits.pending_expedition_rewards = list()
	SSorbits.possible_objectives = list()
	for(var/datum/expedition_difficulty/difficulty as anything in SSorbits.expedition_difficulties)
		saved_bonus_rewards += list(difficulty.bonus_rewards)
		saved_tier_completions += difficulty.completions
		difficulty.bonus_rewards = list(/obj/structure/closet/crate/secure/expedition_vanguard = 100)
		difficulty.completions = 0

/datum/unit_test/economy_ui_treasury/orbital/Destroy()
	QDEL_LIST(SSorbits.active_objectives)
	QDEL_LIST(SSorbits.possible_objectives)
	QDEL_LIST(SSorbits.pending_expedition_rewards)
	SSorbits.active_objectives = saved_objectives
	SSorbits.seeded_objective_tiers = saved_seeded_tiers
	GLOB.cargo_objective_points = saved_cargo_points
	SSorbits.expedition_completions = saved_completions
	SSorbits.pending_expedition_rewards = saved_rewards
	SSorbits.possible_objectives = saved_offers
	for(var/datum/expedition_difficulty/difficulty as anything in SSorbits.expedition_difficulties)
		difficulty.bonus_rewards = saved_bonus_rewards[difficulty.level]
		difficulty.completions = saved_tier_completions[difficulty.level]
	return ..()

// Победа выдаёт основной груз и гарантированный бонус, но не деньги и не очки.
/datum/unit_test/economy_ui_treasury/orbital/no_cash/Run()
	var/mob/living/carbon/human/hop = make_person(ACCOUNT_SRV, job_type = /datum/job/hop)
	var/mob/living/carbon/human/vanguard = make_person(ACCOUNT_SCI, job_type = /datum/job/expeditor)
	var/obj/item/card/id/card = vanguard.get_idcard(TRUE)
	var/points_before = card.contraband_points
	var/datum/bank_account/ranger = econ_account_of(vanguard)
	var/ranger_before = ranger.account_balance
	var/datum/bank_account/crew = econ_account_of(hop)
	var/datum/bank_account/cargo = SSeconomy.get_dep_account(ACCOUNT_CAR)
	var/obj/machinery/computer/objective/computer = allocate(/obj/machinery/computer/objective)
	SSeconomy.tax_rate = 0
	var/cargo_before = cargo.account_balance
	var/crew_before = crew.account_balance
	for(var/number in 1 to 4)
		var/datum/orbital_objective/objective = new
		objective.difficulty_level = number
		objective.reward_department = ACCOUNT_MED
		SSorbits.active_objectives += objective
		objective.complete_objective()
		TEST_ASSERT_EQUAL(length(SSorbits.pending_expedition_rewards), number * 2, "Основная награда и бонус за каждую победу")
		var/datum/expedition_reward/bonus = SSorbits.pending_expedition_rewards[number * 2]
		TEST_ASSERT(bonus.vanguard_bonus, "Вторая награда адресована Авангарду")
		var/datum/expedition_difficulty/difficulty = SSorbits.expedition_difficulties[number]
		TEST_ASSERT_EQUAL(difficulty.completions, 1, "Победа засчитана только в собственном тире")
	TEST_ASSERT_EQUAL(cargo.account_balance, cargo_before, "Карго не получает деньги за миссии")
	TEST_ASSERT_EQUAL(crew.account_balance, crew_before, "Экипаж не получает деньги за миссии")
	TEST_ASSERT_EQUAL(ranger.account_balance, ranger_before, "Авангард не получает деньги за миссии")
	TEST_ASSERT_EQUAL(card.contraband_points, points_before, "Авангард не получает очки за миссии")
	TEST_ASSERT_EQUAL(GLOB.cargo_objective_points, saved_cargo_points, "Карго не получает очки за миссии")
	TEST_ASSERT_EQUAL(computer.ui_data(hop)["completions"], 4, "Консоль показывает успехи")
	TEST_ASSERT_EQUAL(computer.ui_data(hop)["pending_rewards"], 8, "Консоль показывает оба ящика за каждую победу")

// Заблокированную сложность нельзя принять подменой параметров TGUI.
/datum/unit_test/economy_ui_treasury/orbital/progression/Run()
	var/obj/machinery/computer/objective/computer = allocate(/obj/machinery/computer/objective)
	var/datum/orbital_objective/objective = new
	SSorbits.possible_objectives += objective
	for(var/invalid_level in list(0, 1.5, 5, "4"))
		SSorbits.assign_objective(computer, objective, invalid_level)
		TEST_ASSERT_EQUAL(length(SSorbits.active_objectives), 0, "Неверный уровень отвергнут")
	// Большое общее число побед не заменяет прохождение предыдущего тира.
	SSorbits.expedition_completions = 99
	for(var/datum/expedition_difficulty/difficulty as anything in SSorbits.expedition_difficulties)
		objective.difficulty_level = difficulty.level
		if(difficulty.level > 1)
			TEST_ASSERT_EQUAL(difficulty.required_completions, 3, "Каждый следующий тир требует три победы")
			var/datum/expedition_difficulty/previous_tier = SSorbits.expedition_difficulties[difficulty.level - 1]
			for(var/victory in 1 to 3)
				SSorbits.assign_objective(computer, objective, difficulty.level)
				TEST_ASSERT_EQUAL(length(SSorbits.active_objectives), 0, "[victory - 1] побед предыдущего тира недостаточно для тира [difficulty.level]")
				TEST_ASSERT_NULL(SSorbits.create_objective(difficulty.level), "Закрытый тир не выдаёт предложения")
				var/datum/orbital_objective/completed_objective = new
				completed_objective.difficulty_level = previous_tier.level
				completed_objective.reward_department = ACCOUNT_MED
				SSorbits.active_objectives += completed_objective
				completed_objective.complete_objective()
				TEST_ASSERT_EQUAL(previous_tier.completions, victory, "Победа пополняет счётчик предыдущего тира")
			TEST_ASSERT_EQUAL(SSorbits.count_objectives_for_tier(difficulty.level), 3, "Третья победа открывает начальный набор из трёх предложений")
			TEST_ASSERT_EQUAL(difficulty.completions, 0, "Победы предыдущего тира не переносятся в новый")
		SSorbits.assign_objective(computer, objective, difficulty.level == 1 ? 2 : 1)
		TEST_ASSERT(!(objective in SSorbits.active_objectives), "Подменой параметра нельзя изменить фиксированный тир")
		SSorbits.assign_objective(computer, objective, difficulty.level)
		TEST_ASSERT(objective in SSorbits.active_objectives, "Сложность [difficulty.level] открыта на пороге")
		TEST_ASSERT_EQUAL(objective.difficulty_level, difficulty.level, "Выбранная сложность сохранена внутри миссии")
		TEST_ASSERT_NULL(objective.linked_beacon, "До выбора карточки маяк не активирован")
		TEST_ASSERT_EQUAL(length(objective.reward_cards), 3, "Подтверждение предлагает три карточки")
		TEST_ASSERT_EQUAL(ACCOUNT_SEC in difficulty.department_reward_pools, difficulty.level >= 3, "Карточка СБ появляется только с III тира")
		var/list/unique_cards = list()
		for(var/department_id in objective.reward_cards)
			unique_cards |= department_id
		TEST_ASSERT_EQUAL(length(unique_cards), 3, "Все предложенные отделы различаются")
		var/original_cards = objective.reward_cards.Join(",")
		SSorbits.assign_objective(computer, objective)
		TEST_ASSERT_EQUAL(objective.reward_cards.Join(","), original_cards, "Повторное подтверждение не перебрасывает карточки")
		SSorbits.select_objective_reward(computer, objective, "invalid_department")
		for(var/department_id in difficulty.department_reward_pools)
			if(!(department_id in objective.reward_cards))
				SSorbits.select_objective_reward(computer, objective, department_id)
		TEST_ASSERT_NULL(objective.reward_department, "Нельзя выбрать карточку, которую сервер не предлагал")
		var/rewards_before_selection = length(SSorbits.pending_expedition_rewards)
		objective.complete_objective()
		TEST_ASSERT_EQUAL(length(SSorbits.pending_expedition_rewards), rewards_before_selection, "До выбора карточки нельзя завершить контракт")
		SSorbits.select_objective_reward(computer, objective, objective.reward_cards[1])
		TEST_ASSERT_EQUAL(objective.reward_department, objective.reward_cards[1], "Сервер фиксирует выбранный отдел")
		var/datum/orbital_object/z_linked/beacon/ruin/original_beacon = objective.linked_beacon
		SSorbits.select_objective_reward(computer, objective, objective.reward_cards[2])
		TEST_ASSERT_EQUAL(objective.reward_department, objective.reward_cards[1], "Нельзя повторно выбрать другую карточку")
		TEST_ASSERT_EQUAL(objective.linked_beacon, original_beacon, "Повторный выбор не создаёт второй маяк")
		QDEL_NULL(objective.linked_beacon)
		objective.reward_department = null
		SSorbits.active_objectives -= objective
		SSorbits.possible_objectives += objective
	SSorbits.possible_objectives -= objective
	SSorbits.active_objectives += objective
	var/completions_before = SSorbits.expedition_completions
	var/datum/expedition_difficulty/last_tier = SSorbits.expedition_difficulties[4]
	objective.remove_objective()
	TEST_ASSERT_EQUAL(SSorbits.expedition_completions, completions_before, "Отмена не добавляет победу")
	TEST_ASSERT_EQUAL(last_tier.completions, 0, "Отмена не добавляет победу в собственный тир")
	TEST_ASSERT_EQUAL(length(SSorbits.pending_expedition_rewards), 18, "Два ящика за девять побед, не за отмену")

// Большой каталог и несколько принятых контрактов не должны генерировать карты заранее.
/datum/unit_test/economy_ui_treasury/orbital/parallel_catalog/Run()
	var/max_z_before = world.maxz
	var/dynamic_levels_before = SSzclear.dynamic_levels_created
	SSorbits.refresh_objectives(TRUE)
	TEST_ASSERT_EQUAL(length(SSorbits.possible_objectives), 3, "Начальный открытый тир получает три предложения")
	var/list/initial_types = list()
	for(var/datum/orbital_objective/objective as anything in SSorbits.possible_objectives)
		TEST_ASSERT_EQUAL(objective.difficulty_level, 1, "Закрытые тиры не выдаются")
		initial_types |= objective.type
	TEST_ASSERT_EQUAL(length(initial_types), 3, "Первые три задачи различаются")
	SSorbits.refresh_objectives(TRUE)
	TEST_ASSERT_EQUAL(length(SSorbits.possible_objectives), 3, "Повторная проверка не дублирует начальные контракты")
	SSorbits.expedition_completions = 9
	SSorbits.refresh_objectives(TRUE)
	TEST_ASSERT_EQUAL(length(SSorbits.possible_objectives), 3, "Общие победы не открывают новые тиры")
	for(var/datum/expedition_difficulty/difficulty as anything in SSorbits.expedition_difficulties)
		if(difficulty.level < 4)
			difficulty.completions = 3
	SSorbits.refresh_objectives(TRUE)
	TEST_ASSERT_EQUAL(length(SSorbits.possible_objectives), 12, "Четыре открытых тира имеют по три предложения")
	var/obj/machinery/computer/objective/computer = allocate(/obj/machinery/computer/objective)
	var/datum/orbital_objective/first_objective
	var/datum/orbital_objective/second_objective
	for(var/datum/orbital_objective/objective as anything in SSorbits.possible_objectives.Copy())
		if(objective.difficulty_level != 1 || istype(objective, /datum/orbital_objective/nuclear_bomb))
			continue
		SSorbits.assign_objective(computer, objective)
		SSorbits.select_objective_reward(computer, objective, objective.reward_cards[1])
		if(!first_objective)
			first_objective = objective
		else
			second_objective = objective
	TEST_ASSERT_EQUAL(length(SSorbits.active_objectives), 2, "Несколько контрактов можно принять одновременно")
	for(var/datum/orbital_objective/objective as anything in SSorbits.active_objectives)
		TEST_ASSERT_NOTNULL(objective.linked_beacon, "Принятому контракту назначен маяк")
		TEST_ASSERT(!LAZYLEN(objective.linked_beacon.linked_z_level), "Маяку не выделяется Z-уровень до подлёта")
		TEST_ASSERT_NULL(objective.objective_z_level, "Карта не генерируется при выборе контракта")
	for(var/iteration in 1 to 10)
		SSorbits.refresh_objectives()
	for(var/datum/expedition_difficulty/difficulty as anything in SSorbits.expedition_difficulties)
		TEST_ASSERT_EQUAL(SSorbits.count_objectives_for_tier(difficulty.level), 6, "Лимит шесть учитывает предложения и активные миссии")
	TEST_ASSERT_EQUAL(world.maxz, max_z_before, "Каталог не создаёт дополнительные Z-уровни")
	TEST_ASSERT_EQUAL(SSzclear.dynamic_levels_created, dynamic_levels_before, "Выбор контрактов не расходует динамический пул")
	first_objective.objective_z_level = run_loc_floor_bottom_left.z
	second_objective.objective_z_level = run_loc_floor_bottom_left.z + 1
	TEST_ASSERT_EQUAL(SSorbits.find_objective_for_z(first_objective.objective_z_level), first_objective, "Первый сектор находит собственную миссию")
	TEST_ASSERT_EQUAL(SSorbits.find_objective_for_z(second_objective.objective_z_level), second_objective, "Соседняя миссия не перехватывает первый сектор")
	first_objective.objective_z_level = 0
	second_objective.objective_z_level = 0
	first_objective.remove_objective()
	TEST_ASSERT(second_objective in SSorbits.active_objectives, "Отмена одной миссии не отменяет соседнюю")
	TEST_ASSERT_EQUAL(SSorbits.count_objectives_for_tier(1), 5, "Отменённый контракт освобождает ровно один слот")
	var/datum/orbital_objective/offer = SSorbits.possible_objectives[1]
	var/offers_before = length(SSorbits.possible_objectives)
	offer.remove_objective()
	TEST_ASSERT_EQUAL(length(SSorbits.possible_objectives), offers_before - 1, "Непринятое предложение тоже можно отклонить")
	TEST_ASSERT_EQUAL(length(SSorbits.pending_expedition_rewards), 0, "За отмены награды не выдаются")

// Ни действующие, ни пустые счета не получают эмиссию; повторное завершение безопасно.
/datum/unit_test/economy_ui_treasury/orbital/needs_owner/Run()
	var/obj/machinery/computer/account_database/console = allocate(/obj/machinery/computer/account_database)
	var/mob/living/carbon/human/hop = make_person(ACCOUNT_SRV, job_type = /datum/job/hop)
	var/datum/bank_account/crew = econ_account_of(hop)
	econ_test_set_balance(SSeconomy.treasury(), 0)
	var/list/before = SSeconomy.bank_accounts.Copy()
	press(hop, console, "open_account", list("holder" = "Пустой счёт", "funds" = "0"))
	var/list/opened_list = SSeconomy.bank_accounts - before
	TEST_ASSERT_EQUAL(length(opened_list), 1, "Пустой счёт открыт")
	var/datum/bank_account/empty = opened_list[1]
	for(var/obj/item/paper/notice in hop.held_items)
		qdel(notice)
	var/crew_before = crew.account_balance
	var/datum/orbital_objective/objective = new
	objective.reward_department = ACCOUNT_MED
	SSorbits.active_objectives += objective
	objective.complete_objective()
	TEST_ASSERT_EQUAL(empty.account_balance, 0, "Пустой счёт без эмиссии")
	TEST_ASSERT_EQUAL(crew.account_balance, crew_before, "Действующий счёт тоже без эмиссии")
	var/datum/orbital_objective/next_objective = new
	SSorbits.active_objectives += next_objective
	objective.complete_objective()
	TEST_ASSERT(next_objective in SSorbits.active_objectives, "Старая цель не удаляет новый контракт")
	TEST_ASSERT_EQUAL(length(SSorbits.pending_expedition_rewards), 2, "Повтор не дублирует основную награду и бонус")
	var/datum/expedition_difficulty/first_tier = SSorbits.expedition_difficulties[1]
	TEST_ASSERT_EQUAL(first_tier.completions, 1, "Повторное завершение не дублирует прогресс тира")

// Налог не порождается; незаполненный пул IV тира — явно обозначенный шаблон отдела.
/datum/unit_test/economy_ui_treasury/orbital/elite_reward/Run()
	var/mob/living/carbon/human/hop = make_person(ACCOUNT_SRV, job_type = /datum/job/hop)
	var/datum/bank_account/crew = econ_account_of(hop)
	var/datum/bank_account/cargo = SSeconomy.get_dep_account(ACCOUNT_CAR)
	SSeconomy.tax_rate = 10
	var/cargo_before = cargo.account_balance
	var/list/history = crew.transaction_history.Copy()
	var/datum/orbital_objective/objective = new
	objective.difficulty_level = 4
	objective.reward_department = ACCOUNT_MED
	SSorbits.active_objectives += objective
	objective.complete_objective()
	TEST_ASSERT_EQUAL(cargo.account_balance, cargo_before, "Бесплатная награда не меняет бюджет")
	TEST_ASSERT_EQUAL(length(crew.transaction_history - history), 0, "Выплаты и налога нет")
	var/datum/expedition_reward/reward = SSorbits.pending_expedition_rewards[1]
	TEST_ASSERT_NULL(reward.pack_type, "Уникальная награда не является закупаемым набором")
	TEST_ASSERT_EQUAL(reward.crate_type, /obj/structure/closet/crate/expedition_department, "Выбран шаблон незаполненного пула отдела")
	var/obj/structure/closet/crate/blocker = allocate(/obj/structure/closet/crate, run_loc_floor_bottom_left)
	TEST_ASSERT(!reward.deliver(run_loc_floor_bottom_left), "Нельзя выдать ящик на занятую клетку")
	qdel(blocker)
	TEST_ASSERT(reward.deliver(run_loc_floor_bottom_left), "Ящик выдан после освобождения места")
	var/obj/structure/closet/crate/expedition_department/crate = locate() in run_loc_floor_bottom_left
	TEST_ASSERT_NOTNULL(crate, "Уникальный ящик создан")
	TEST_ASSERT(findtext(reward.delivery_note, "ещё не заполнен"), "Манифест явно сообщает о незаполненном пуле")
	QDEL_LIST(crate.contents)
	qdel(crate)
	// Разные отделы одного тира используют только собственную таблицу.
	var/datum/expedition_difficulty/difficulty = SSorbits.expedition_difficulties[4]
	var/list/saved_pools = difficulty.department_reward_pools
	difficulty.department_reward_pools = list(
		ACCOUNT_MED = list(/datum/supply_pack/medical/surgery = 1),
		ACCOUNT_CAR = list(/datum/supply_pack/service/wrapping_paper = 1),
	)
	var/datum/orbital_objective/selected_objective = allocate(/datum/orbital_objective)
	selected_objective.difficulty_level = 4
	selected_objective.reward_department = ACCOUNT_MED
	var/datum/expedition_reward/medical_reward = allocate(/datum/expedition_reward, selected_objective)
	selected_objective.reward_department = ACCOUNT_CAR
	var/datum/expedition_reward/cargo_reward = allocate(/datum/expedition_reward, selected_objective)
	difficulty.department_reward_pools = saved_pools
	TEST_ASSERT_EQUAL(medical_reward.pack_type, /datum/supply_pack/medical/surgery, "Карточка медицины выбирает медицинский пул")
	TEST_ASSERT_EQUAL(cargo_reward.pack_type, /datum/supply_pack/service/wrapping_paper, "Карточка карго выбирает пул карго")
	TEST_ASSERT_EQUAL(medical_reward.reward_department, ACCOUNT_MED, "Очередь сохраняет отдел отдельно от удаляемой миссии")

// Проверяем наполнение непосредственно, без зависимости от случайного выбора категории.
/datum/unit_test/economy_ui_treasury/orbital/bonus_contents/Run()
	var/datum/expedition_difficulty/profile = allocate(/datum/expedition_difficulty)
	TEST_ASSERT_EQUAL(profile.bonus_rewards[/obj/structure/closet/crate/secure/expedition_vanguard/research], 30, "Диски: вес 30")
	TEST_ASSERT_EQUAL(profile.bonus_rewards[/obj/structure/closet/crate/secure/expedition_vanguard/trophies], 40, "Трофеи: вес 40")
	TEST_ASSERT_EQUAL(profile.bonus_rewards[/obj/structure/closet/crate/secure/expedition_vanguard/resources], 20, "Ресурсы: вес 20")
	TEST_ASSERT_EQUAL(profile.bonus_rewards[/obj/structure/closet/crate/secure/expedition_vanguard/weapons], 10, "Оружие: вес 10")
	var/datum/orbital_objective/objective = allocate(/datum/orbital_objective)
	objective.reward_department = ACCOUNT_MED
	objective.reward_trophy_types = list(/obj/item/broken/xenotail)
	var/datum/expedition_reward/reward = allocate(/datum/expedition_reward, objective, TRUE)
	objective.reward_trophy_types.Cut()
	var/obj/structure/closet/crate/secure/expedition_vanguard/trophies/trophies = allocate(/obj/structure/closet/crate/secure/expedition_vanguard/trophies)
	trophies.fill_expedition_reward(reward)
	TEST_ASSERT(length(trophies.contents) >= 5 && length(trophies.contents) <= 8, "Трофейный ящик содержит 5–8 предметов")
	for(var/obj/item/item as anything in trophies.contents)
		TEST_ASSERT_EQUAL(item.type, /obj/item/broken/xenotail, "Трофеи берутся из снимка этой миссии")
	QDEL_LIST(trophies.contents)
	var/obj/structure/closet/crate/secure/expedition_vanguard/resources/resources = allocate(/obj/structure/closet/crate/secure/expedition_vanguard/resources)
	resources.fill_expedition_reward(reward)
	var/list/totals = list()
	for(var/obj/item/stack/stack in resources.contents)
		TEST_ASSERT(stack.amount <= stack.max_amount, "Количество разделено на допустимые стопки")
		totals[stack.type] += stack.amount
	for(var/resource_type in resources.resource_types)
		TEST_ASSERT_EQUAL(totals[resource_type], 100, "По 100 единиц [resource_type]")
	TEST_ASSERT_EQUAL(totals[/obj/item/stack/sheet/bluespace_crystal], 10, "Ровно 10 БС-кристаллов")
	TEST_ASSERT(ACCESS_GATEWAY in resources.req_access, "Бонус доступен Авангарду")
	QDEL_LIST(resources.contents)
	var/obj/structure/closet/crate/secure/expedition_vanguard/weapons/weapons = allocate(/obj/structure/closet/crate/secure/expedition_vanguard/weapons)
	weapons.fill_expedition_reward(reward)
	TEST_ASSERT_EQUAL(length(weapons.contents), length(weapons.weapon_types), "Оружие не дублируется и не пропускается")
	for(var/weapon_type in weapons.weapon_types)
		var/count = 0
		for(var/obj/item/weapon as anything in weapons.contents)
			if(weapon.type == weapon_type)
				count++
		TEST_ASSERT_EQUAL(count, 1, "По одному образцу [weapon_type]")
	QDEL_LIST(weapons.contents)

// Диски не содержат изученных технологий и не повторяются внутри ящика.
/datum/unit_test/economy_ui_treasury/orbital/research_bonus/Run()
	var/datum/orbital_objective/objective = allocate(/datum/orbital_objective)
	objective.reward_department = ACCOUNT_SCI
	var/datum/expedition_reward/reward = allocate(/datum/expedition_reward, objective, TRUE)
	var/obj/structure/closet/crate/secure/expedition_vanguard/research/crate = allocate(/obj/structure/closet/crate/secure/expedition_vanguard/research)
	var/list/unknown_nodes = list("bluespace_holding", "bluespace_portal", "bluespace_warping")
	var/list/saved_researched = SSresearch.science_tech.researched_nodes
	SSresearch.science_tech.researched_nodes = SSresearch.techweb_nodes.Copy()
	SSresearch.science_tech.researched_nodes -= unknown_nodes
	var/list/saved_generated = SSorbits.generated_research_nodes
	SSorbits.generated_research_nodes = saved_generated.Copy()
	crate.fill_expedition_reward(reward)
	SSorbits.generated_research_nodes = saved_generated
	SSresearch.science_tech.researched_nodes = saved_researched
	TEST_ASSERT_EQUAL(length(crate.contents), 3, "Оставшиеся три неизученных узла выданы без мусора")
	var/list/seen_nodes = list()
	for(var/obj/item/disk/tech_disk/research/disk in crate.contents)
		TEST_ASSERT(disk.node_id in unknown_nodes, "На диске только неизученная на момент отгрузки технология")
		TEST_ASSERT(!(disk.node_id in seen_nodes), "Технология не повторяется внутри ящика")
		TEST_ASSERT(disk.stored_research.researched_nodes[disk.node_id], "Диск действительно открывает свой узел")
		seen_nodes += disk.node_id
	QDEL_LIST(crate.contents)
	// При полном дереве не подменяем диски мусором или изученными узлами.
	SSresearch.science_tech.researched_nodes = SSresearch.techweb_nodes.Copy()
	crate.fill_expedition_reward(reward)
	SSresearch.science_tech.researched_nodes = saved_researched
	TEST_ASSERT_EQUAL(length(crate.contents), 0, "Полностью изученное дерево не выдаёт дубликаты")
	TEST_ASSERT(findtext(reward.delivery_note, "недостаточно"), "Нехватка неизученных узлов объяснена в манифесте")

// Шаттл сохраняет невместившиеся награды и доставляет их без заказа и оплаты.
/datum/unit_test/economy_ui_treasury/orbital/cargo_queue/Run()
	var/obj/docking_port/mobile/supply/saved_supply = SSshuttle.supply
	var/obj/docking_port/mobile/supply/shuttle = allocate(/obj/docking_port/mobile/supply, run_loc_floor_top_right)
	shuttle.shuttle_id = "unit_test_expedition_supply_[REF(src)]"
	shuttle.register()
	SSshuttle.assoc_mobile -= shuttle.shuttle_id
	allocated_force_qdel += shuttle
	// Тестовый порт не должен подменять настоящий шаттл в подсистеме.
	SSshuttle.supply = saved_supply
	shuttle.shuttle_areas = list()
	var/datum/orbital_objective/objective = allocate(/datum/orbital_objective)
	objective.difficulty_level = 4
	objective.reward_department = ACCOUNT_MED
	SSorbits.pending_expedition_rewards += new /datum/expedition_reward(objective)
	var/datum/bank_account/cargo = SSeconomy.get_dep_account(ACCOUNT_CAR)
	var/cargo_before = cargo.account_balance
	shuttle.load_expedition_rewards()
	TEST_ASSERT_EQUAL(length(SSorbits.pending_expedition_rewards), 1, "Нет грузовых клеток: награда остаётся в очереди")
	var/area/test_area = get_area(run_loc_floor_bottom_left)
	shuttle.shuttle_areas = list(test_area)
	shuttle.load_expedition_rewards()
	var/list/delivered = list()
	for(var/obj/structure/closet/crate/expedition_department/crate in test_area)
		delivered += crate
		QDEL_LIST(crate.contents)
		qdel(crate)
	TEST_ASSERT_EQUAL(length(SSorbits.pending_expedition_rewards), 0, "Свободное место: очередь отгружена")
	TEST_ASSERT_EQUAL(length(delivered), 1, "Ящик доставлен один раз")
	TEST_ASSERT_EQUAL(cargo.account_balance, cargo_before, "Доставка не списала деньги")
	shuttle.load_expedition_rewards()
	TEST_ASSERT_EQUAL(length(SSorbits.pending_expedition_rewards), 0, "Повторная загрузка не дублирует награду")

// Проверяем настоящий спавн на клетках, а не повторяем расчёт генератора в тесте.
/datum/unit_test/economy_ui_treasury/orbital/enemy_budget/Run()
	var/datum/expedition_difficulty/difficulty = allocate(/datum/expedition_difficulty)
	difficulty.enemy_counts = list(3, 2, 1, 1)
	var/datum/generator_settings/settings = allocate(/datum/generator_settings)
	settings.expedition_diverse_enemies = TRUE
	settings.expedition_enemy_tiers = list(
		list(/mob/living/simple_animal/expedition_unit_test = 1, /mob/living/simple_animal/expedition_unit_test/two = 1),
		list(/mob/living/simple_animal/expedition_unit_test/two = 1),
		list(/mob/living/simple_animal/expedition_unit_test/three = 1),
		list(/mob/living/simple_animal/expedition_unit_test/four = 1),
	)
	var/list/floors = list()
	for(var/turf/open/floor/floor in block(run_loc_floor_bottom_left, run_loc_floor_top_right))
		floors += floor
	var/datum/orbital_objective/objective = allocate(/datum/orbital_objective)
	TEST_ASSERT(!difficulty.spawn_enemies(settings, list(floors[1]), objective), "Недостаточно клеток: весь спавн отклоняется")
	TEST_ASSERT_NULL(objective.spawned_enemy_counts, "Частичный состав не записывается как полный")
	var/list/first_roll = objective.planned_enemy_counts
	TEST_ASSERT(difficulty.spawn_enemies(settings, floors, objective), "Настраиваемый состав размещён")
	TEST_ASSERT_EQUAL(objective.planned_enemy_counts, first_roll, "После отказа состав не перебрасывается")
	var/list/actual_counts = list(0, 0, 0, 0)
	var/list/enemies = list()
	var/list/tier_one_types = list()
	for(var/turf/open/floor/floor as anything in floors)
		for(var/mob/living/simple_animal/expedition_unit_test/enemy in floor)
			enemies += enemy
			allocated += enemy
			var/datum/component/expedition_unit_tier/marker = enemy.GetComponent(/datum/component/expedition_unit_tier)
			if(marker)
				actual_counts[marker.tier]++
				if(marker.tier == 1)
					tier_one_types |= enemy.type
	TEST_ASSERT_EQUAL(length(enemies), 7, "Размещено ровно семь юнитов")
	TEST_ASSERT_EQUAL(length(tier_one_types), 2, "Внутри T1 гарантированно представлены оба вида")
	TEST_ASSERT(!difficulty.spawn_enemies(settings, floors, objective), "Повторная генерация не дублирует отряд")
	for(var/tier in 1 to 4)
		TEST_ASSERT_EQUAL(actual_counts[tier], difficulty.enemy_counts[tier], "Точное число T[tier]")
		TEST_ASSERT_EQUAL(objective.spawned_enemy_counts[tier], actual_counts[tier], "В UI передаётся фактический состав T[tier]")
	for(var/datum/generator_settings/theme as anything in get_generator_settings_weighted_list())
		TEST_ASSERT_EQUAL(length(theme.expedition_enemy_tiers), 4, "Тема [theme.type] содержит четыре тира")
		for(var/list/tier_pool as anything in theme.expedition_enemy_tiers)
			TEST_ASSERT(length(tier_pool), "Тема [theme.type]: тир не пуст")
			for(var/enemy_type in tier_pool)
				TEST_ASSERT(ispath(enemy_type, /mob/living), "Тема [theme.type]: в тире только живые мобы")

// Шипящий сигнал содержит все взрослые касты, кроме императрицы, в родных тирах.
/datum/unit_test/economy_ui_treasury/orbital/terror_roster/Run()
	var/datum/generator_settings/abandoned/settings = allocate(/datum/generator_settings/abandoned)
	var/list/represented_types = list()
	for(var/tier in 1 to length(settings.expedition_enemy_tiers))
		var/list/pool = settings.expedition_enemy_tiers[tier]
		for(var/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/spider_type as anything in pool)
			TEST_ASSERT_EQUAL(initial(spider_type.spider_tier), tier, "[spider_type]: родной тир")
			TEST_ASSERT(initial(spider_type.expedition_noghost), "[spider_type]: установлен наследуемый запрет вселения")
			TEST_ASSERT(!initial(spider_type.ai_playercontrol_allowtype), "[spider_type]: нет гостевого управления")
			TEST_ASSERT(!ispath(spider_type, /mob/living/simple_animal/hostile/retaliate/poison/terror_spider/queen/empress), "Императрица исключена")
			var/base_type = text2path(copytext("[spider_type]", 1, -length("/mission_noghost")))
			represented_types |= base_type
	for(var/spider_type in subtypesof(/mob/living/simple_animal/hostile/retaliate/poison/terror_spider))
		if(findtext("[spider_type]", "/mission_noghost") || ispath(spider_type, /mob/living/simple_animal/hostile/retaliate/poison/terror_spider/queen/empress))
			continue
		TEST_ASSERT(spider_type in represented_types, "В экспедиции есть [spider_type]")
	TEST_ASSERT_EQUAL(length(represented_types), 14, "Тринадцать каст и усиленный лекарь")
	for(var/datum/expedition_difficulty/difficulty as anything in SSorbits.expedition_difficulties)
		var/list/profile = settings.expedition_compositions[difficulty.level]
		var/list/chances = profile["chance"]
		var/list/minimum = profile["min"]
		var/list/maximum = profile["max"]
		// Крайние вероятности проверяют обе ветки без зависимости от случайного броска.
		profile["chance"] = list(0, 0, 0, 0)
		var/list/none = settings.roll_expedition_composition(difficulty)
		profile["chance"] = list(100, 100, 100, 100)
		var/list/full = settings.roll_expedition_composition(difficulty)
		profile["chance"] = chances
		for(var/tier in 1 to 4)
			TEST_ASSERT_EQUAL(none[tier], 0, "Вероятность 0 не создаёт T[tier]")
			TEST_ASSERT(full[tier] >= minimum[tier] && full[tier] <= maximum[tier], "Численность T[tier] в заданном диапазоне")
		TEST_ASSERT_EQUAL(chances[4], difficulty.level == 4 ? 5 : 100, "Королева — редкий бросок только на IV")
		if(difficulty.level < 4)
			TEST_ASSERT_EQUAL(maximum[4], 0, "На I–III королев нет")

// Запрет сохраняется через кладку и заражение, не зависит от живой матери и текущего z.
/datum/unit_test/economy_ui_treasury/orbital/terror_noghost
	var/list/saved_spider_counters

/datum/unit_test/economy_ui_treasury/orbital/terror_noghost/New()
	. = ..()
	saved_spider_counters = list(GLOB.ts_count_dead, GLOB.ts_death_last, GLOB.ts_count_alive_station, GLOB.ts_count_alive_awaymission)

/datum/unit_test/economy_ui_treasury/orbital/terror_noghost/Destroy()
	. = ..()
	GLOB.ts_count_dead = saved_spider_counters[1]
	GLOB.ts_death_last = saved_spider_counters[2]
	GLOB.ts_count_alive_station = saved_spider_counters[3]
	GLOB.ts_count_alive_awaymission = saved_spider_counters[4]
	saved_spider_counters = null

/datum/unit_test/economy_ui_treasury/orbital/terror_noghost/Run()
	var/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/healer/mother = allocate(/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/healer/mission_noghost)
	var/mob/dead/observer/observer = allocate(/mob/dead/observer)
	mother.attack_ghost(observer)
	TEST_ASSERT_NULL(mother.key, "Призрак не занимает стартового паука")
	mother.DoLayTerrorEggs(/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/knight, 1)
	var/obj/structure/spider/eggcluster/terror_eggcluster/cluster = locate() in get_turf(mother)
	TEST_ASSERT_NOTNULL(cluster, "Создана настоящая кладка")
	allocated += cluster
	TEST_ASSERT(cluster.expedition_noghost, "Кладка наследует запрет")
	qdel(mother)
	cluster.amount_grown = 139
	cluster.process()
	var/obj/structure/spider/spiderling/terror_spiderling/spiderling = locate() in run_loc_floor_bottom_left
	TEST_ASSERT_NOTNULL(spiderling, "Из кладки вылупился паучонок")
	allocated += spiderling
	TEST_ASSERT(spiderling.expedition_noghost, "Паучонок наследует запрет без живой матери")
	spiderling.process()
	var/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/knight/offspring = locate() in run_loc_floor_bottom_left
	TEST_ASSERT_NOTNULL(offspring, "Вырос взрослый паук")
	allocated += offspring
	TEST_ASSERT(offspring.expedition_noghost && !offspring.ai_playercontrol_allowtype, "Взрослое потомство недоступно призракам")
	offspring.spider_awaymission = FALSE
	offspring.attack_ghost(observer)
	TEST_ASSERT_NULL(offspring.key, "Запрет не зависит от признака гейтвэя")
	var/mob/living/carbon/human/host = allocate(/mob/living/carbon/human, run_loc_floor_top_right)
	var/list/defilers_before = offspring.CountSpidersDetailed(FALSE, list(/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/defiler))
	var/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/defiler/defiler = allocate(/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/defiler/mission_noghost)
	var/list/defilers_after = offspring.CountSpidersDetailed(FALSE, list(/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/defiler))
	TEST_ASSERT_EQUAL(defilers_after[/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/defiler], defilers_before[/mob/living/simple_animal/hostile/retaliate/poison/terror_spider/defiler] + 1, "Подтип без гостевого управления учитывается как родная каста")
	var/datum/ai_behavior/terror_spin_web/web_behavior = allocate(/datum/ai_behavior/terror_spin_web)
	web_behavior.perform(1, defiler.ai_controller)
	var/obj/structure/spider/terrorweb/white/web = locate() in get_turf(defiler)
	TEST_ASSERT_NOTNULL(web, "ИИ осквернителя создал заражающую паутину")
	allocated += web
	TEST_ASSERT(web.expedition_noghost, "Паутина ИИ наследует запрет")
	var/obj/item/organ/body_egg/terror_eggs/infection = new(host)
	infection.mark_infector(web)
	TEST_ASSERT(infection.expedition_noghost, "Яйца от паутины наследуют запрет")
	infection.hatch_egg()
	var/obj/structure/spider/spiderling/terror_spiderling/infected_spiderling = locate() in get_turf(host)
	TEST_ASSERT_NOTNULL(infected_spiderling, "Из заражённого вылупился паучонок")
	allocated += infected_spiderling
	TEST_ASSERT(infected_spiderling.expedition_noghost, "Заражённое потомство недоступно призракам")
	infection.mark_infector(offspring)
	TEST_ASSERT(infection.expedition_noghost, "Укус тоже наследует запрет")

/mob/living/simple_animal/expedition_unit_test
	wander = FALSE
	stop_automated_movement = TRUE

/mob/living/simple_animal/expedition_unit_test/two

/mob/living/simple_animal/expedition_unit_test/three

/mob/living/simple_animal/expedition_unit_test/four

/// Казна держит не больше treasury_unowned_accounts_max счетов без владельца; отрицательный лимит в настройках отвергается.
/datum/unit_test/economy_ui_treasury/unowned_limit
	var/saved_limit

/datum/unit_test/economy_ui_treasury/unowned_limit/New()
	. = ..()
	saved_limit = SSeconomy.settings.treasury_unowned_accounts_max

/datum/unit_test/economy_ui_treasury/unowned_limit/Destroy()
	SSeconomy.settings.treasury_unowned_accounts_max = saved_limit
	return ..()

/datum/unit_test/economy_ui_treasury/unowned_limit/Run()
	var/obj/machinery/computer/account_database/console = allocate(/obj/machinery/computer/account_database)
	var/mob/living/carbon/human/hop = make_person(ACCOUNT_SRV, job_type = /datum/job/hop)
	SSeconomy.settings.treasury_unowned_accounts_max = SSeconomy.unowned_treasury_accounts() + 1
	var/list/before = SSeconomy.bank_accounts.Copy()
	press(hop, console, "open_account", list("holder" = "Первый", "funds" = "0"))
	TEST_ASSERT_EQUAL(length(SSeconomy.bank_accounts - before), 1, "Счёт в пределах лимита открыт")
	for(var/obj/item/paper/notice in hop.held_items)
		qdel(notice)
	COOLDOWN_RESET(console.program, print_cooldown)
	var/refusal = press(hop, console, "open_account", list("holder" = "Второй", "funds" = "0"))
	TEST_ASSERT_EQUAL(length(SSeconomy.bank_accounts - before), 1, "Сверх лимита счёт не открыт")
	TEST_ASSERT_EQUAL(refusal, "Из казны уже открыто [SSeconomy.settings.treasury_unowned_accounts_max] счетов, не принадлежащих никому из экипажа: больше открыть нельзя.", "Отказ объяснён")
	TEST_ASSERT_NULL(SSeconomy.open_account("Третий", 0), "Лимит держит и прямой вызов")
	TEST_ASSERT_NOTNULL(SSeconomy.settings.check_value("treasury_unowned_accounts_max", -1), "Отрицательный лимит отвергается")
