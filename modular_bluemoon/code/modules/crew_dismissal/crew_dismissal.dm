// BLUEMOON ADD - "Увольнение экипажа": приложение модульных консолей для
// кадрового увольнения с печатью бланка, проверкой печатей и отстранением от должности.
//
// Процесс:
//   1. ГП, НТР или Капитан вставляет ID, выбирает сотрудника и заполняет бланк.
//   2. Консоль печатает бланк с серийным номером.
//   3. Два главы - инициатор и один подтверждающий; три и больше - инициатор
//      и двое подтверждающих.
//   4. Подписанный бланк вставляется в сканер документов - программа проверяет
//      оригинальность, серийный номер, печати и ckey поставивших их игроков.
//   5. Вставляется ID сотрудника - карта понижается до ассистента, а на должность
//      оформляется отстранение на 10 часов игры (учёт - SSdismissal_terms).

#define HR_MAX_NAME 32
#define HR_MAX_RACE 48
#define HR_MAX_REASON 512
#define HR_MAX_ARTICLES 256
#define HR_MAX_NRP 256
#define HR_TERM_HOURS 10
#define HR_TERM_MINUTES (HR_TERM_HOURS * 60)

#define HR_STAMP_CAPTAIN "/obj/item/stamp/captain"
#define HR_STAMP_HOP "/obj/item/stamp/hop"
#define HR_STAMP_NTR "/obj/item/stamp/ntr"
#define HR_STAMP_HOS "/obj/item/stamp/hos"
#define HR_STAMP_CMO "/obj/item/stamp/cmo"
#define HR_STAMP_RD "/obj/item/stamp/rd"
#define HR_STAMP_CE "/obj/item/stamp/ce"
#define HR_STAMP_QM "/obj/item/stamp/qm"
#define HR_STAMP_LAW "/obj/item/stamp/law"
#define HR_STAMP_CENTCOM "/obj/item/stamp/centcom"
#define HR_STAMP_COMMAND "/obj/item/stamp/command"

/// Кто может подтвердить бланк второй печатью: любой глава, АВД, Капитан, ГП и ЦК.
#define HR_APPROVER_STAMPS list(HR_STAMP_CAPTAIN, HR_STAMP_HOP, HR_STAMP_NTR, HR_STAMP_CENTCOM, HR_STAMP_LAW, HR_STAMP_HOS, HR_STAMP_CMO, HR_STAMP_RD, HR_STAMP_CE, HR_STAMP_QM)

#define HR_ALL_DEPARTMENTS (DEPARTMENT_BITFLAG_SECURITY|DEPARTMENT_BITFLAG_COMMAND|DEPARTMENT_BITFLAG_SERVICE|DEPARTMENT_BITFLAG_SUPPLY|DEPARTMENT_BITFLAG_ENGINEERING|DEPARTMENT_BITFLAG_SCIENCE|DEPARTMENT_BITFLAG_MEDICAL|DEPARTMENT_BITFLAG_LAW)

#define HR_STATE_PRINTED "printed"
#define HR_STATE_APPROVED "approved"
#define HR_STATE_CONSUMED "consumed"
#define HR_STATE_CANCELLED "cancelled"

/// Все выписанные бланки текущего раунда: серийный номер -> /datum/crew_dismissal_record.
GLOBAL_LIST_EMPTY(crew_dismissal_records)
GLOBAL_VAR_INIT(crew_dismissal_serial, 0)

/datum/crew_dismissal_record
	var/serial = ""
	var/sequence = 0
	var/issuer_name = ""
	var/issuer_title = ""
	var/issuer_ckey = ""
	var/list/issuer_stamp_ids = list()
	var/employee_name = ""
	var/employee_ckey = ""
	var/employee_job = ""
	var/employee_race = ""
	var/reason = ""
	var/articles = ""
	var/nrp_points = ""
	var/approver_name = ""
	var/approver_ckey = ""
	var/command_count = 0
	var/required_stamps = 1
	var/state = HR_STATE_PRINTED
	var/approved = FALSE
	var/ban_id = 0
	/// Идёт оформление отстранения: повторная обработка и аннулирование запрещены.
	var/processing = FALSE
	var/datum/weakref/printed_paper

/datum/crew_dismissal_record/proc/to_ui()
	return list(
		"serial" = serial,
		"issuer_name" = issuer_name,
		"issuer_title" = issuer_title,
		"issuer_stamp" = stamp_list_display(issuer_stamp_ids),
		"employee_name" = employee_name,
		"employee_job" = employee_job,
		"employee_race" = employee_race,
		"reason" = reason,
		"articles" = articles,
		"nrp_points" = nrp_points,
		"approver_name" = approver_name,
		"command_count" = command_count,
		"required_stamps" = required_stamps,
		"state" = state,
		"approved" = approved,
		"ban_id" = ban_id,
	)

/// Человекочитаемое имя печати по её стабильному идентификатору.
/proc/stamp_display_name(stamp_id)
	switch("[stamp_id]")
		if(HR_STAMP_CAPTAIN)
			return "Капитан"
		if(HR_STAMP_HOP)
			return "Глава персонала"
		if(HR_STAMP_NTR)
			return "Представитель Nanotrasen"
		if(HR_STAMP_HOS)
			return "Глава службы безопасности"
		if(HR_STAMP_CMO)
			return "Главный врач"
		if(HR_STAMP_RD)
			return "Директор исследований"
		if(HR_STAMP_CE)
			return "Главный инженер"
		if(HR_STAMP_QM)
			return "Квартирмейстер"
		if(HR_STAMP_LAW)
			return "Агент внутренних дел"
		if(HR_STAMP_CENTCOM)
			return "Центральное командование"
		if(HR_STAMP_COMMAND)
			return "Командование"
	if(!stamp_id)
		return "неизвестная печать"
	return "[stamp_id]"

/// Список допустимых печатей одной строкой.
/proc/stamp_list_display(list/stamp_ids)
	if(!length(stamp_ids))
		return "неизвестная печать"
	var/list/names = list()
	for(var/stamp_id in stamp_ids)
		names += stamp_display_name(stamp_id)
	return jointext(names, " / ")

/datum/computer_file/program/crew_dismissal
	filename = "plexagondismissal"
	filedesc = "Crew Dismissal"
	category = PROGRAM_CATEGORY_CREW
	program_icon_state = "id"
	extended_desc = "Кадровое приложение для оформления увольнения сотрудников: печать бланка, проверка подписей и оформление отстранения от должности на срок отработки."
	transfer_access = ACCESS_HEADS
	requires_ntnet = FALSE
	size = 6
	tgui_id = "NtosCrewDismissal"
	program_icon = "user-slash"
	usage_flags = PROGRAM_CONSOLE

	var/datum/crew_dismissal_record/active_record
	var/list/last_check
	var/last_error
	var/last_notice

/* ============================================================
   События железа
   ============================================================ */

/datum/computer_file/program/crew_dismissal/event_idinsert(is_background, obj/item/card/id/id_card, device_type)
	. = ..()
	if(!is_background)
		push_update()

/datum/computer_file/program/crew_dismissal/event_idremoved(is_background, obj/item/card/id/id_card, device_type)
	. = ..()
	if(!is_background)
		push_update()

/datum/computer_file/program/crew_dismissal/event_paperinsert(is_background, obj/item/paper/paper, device_type)
	. = ..()
	if(is_background)
		return
	last_check = null
	if(active_record && active_record.approved)
		last_notice = "Бланк [active_record.serial] вставлен. Нажмите «Проверить документ»."
	push_update()

/datum/computer_file/program/crew_dismissal/event_paperremoved(is_background, obj/item/paper/paper, device_type)
	. = ..()
	if(is_background)
		return
	last_check = null
	push_update()

/* ============================================================
   Поиск железа и карт
   ============================================================ */

/datum/computer_file/program/crew_dismissal/proc/get_scanner()
	if(!computer)
		return null
	var/obj/item/computer_hardware/paper_scanner/scanner = computer.all_components[MC_PAPER_SCAN]
	return scanner

/datum/computer_file/program/crew_dismissal/proc/get_printer()
	if(!computer)
		return null
	var/obj/item/computer_hardware/printer/printer = computer.all_components[MC_PRINT]
	return printer

/datum/computer_file/program/crew_dismissal/proc/get_card_slot(slot_number = 1) as /obj/item/computer_hardware/card_slot
	if(!computer)
		return null
	var/slot_key = slot_number == 2 ? MC_CARD2 : MC_CARD
	var/obj/item/computer_hardware/card_slot/card_slot = computer.all_components[slot_key]
	return card_slot

/datum/computer_file/program/crew_dismissal/proc/get_card(slot_number = 1)
	return get_card_slot(slot_number)?.stored_card

/// Карта инициатора: сначала та, что принадлежит оператору, затем руководящая.
/datum/computer_file/program/crew_dismissal/proc/pick_issuer_card(mob/operator)
	var/obj/item/card/id/primary = get_card(1)
	var/obj/item/card/id/secondary = get_card(2)
	if(operator)
		if(primary?.registered_name == operator.real_name)
			return primary
		if(secondary?.registered_name == operator.real_name)
			return secondary
	if(primary && get_issuer_context(primary))
		return primary
	if(secondary && get_issuer_context(secondary))
		return secondary
	return primary || secondary

/// Контекст главы по его ID: название, требуемая печать, отделы и право увольнять глав.
/datum/computer_file/program/crew_dismissal/proc/get_issuer_context(obj/item/card/id/id_card)
	if(!istype(id_card))
		return null
	var/canonical = GetJobName(id_card.assignment)
	switch(canonical)
		if("Captain")
			return list("title" = "Капитан", "stamp_ids" = list(HR_STAMP_CAPTAIN, HR_STAMP_COMMAND), "departments" = HR_ALL_DEPARTMENTS, "can_dismiss_heads" = TRUE)
		if("NanoTrasen Representative")
			return list("title" = "Представитель Nanotrasen", "stamp_ids" = list(HR_STAMP_NTR, HR_STAMP_LAW), "departments" = HR_ALL_DEPARTMENTS, "can_dismiss_heads" = TRUE)
		if("Head of Personnel")
			return list("title" = "Глава персонала", "stamp_ids" = list(HR_STAMP_HOP, HR_STAMP_COMMAND), "departments" = (DEPARTMENT_BITFLAG_COMMAND|DEPARTMENT_BITFLAG_SERVICE), "can_dismiss_heads" = FALSE)
	// Инициировать увольнение могут только ГП, НТР и Капитан. Остальные главы -
	// только подтверждают бланк второй печатью.
	// Запасной путь для нестандартных должностей по доступам.
	if(ACCESS_CAPTAIN in id_card.access)
		return list("title" = "Капитан", "stamp_ids" = list(HR_STAMP_CAPTAIN, HR_STAMP_COMMAND), "departments" = HR_ALL_DEPARTMENTS, "can_dismiss_heads" = TRUE)
	if(ACCESS_HOP in id_card.access)
		return list("title" = "Глава персонала", "stamp_ids" = list(HR_STAMP_HOP, HR_STAMP_COMMAND), "departments" = (DEPARTMENT_BITFLAG_COMMAND|DEPARTMENT_BITFLAG_SERVICE), "can_dismiss_heads" = FALSE)
	return null

/datum/computer_file/program/crew_dismissal/proc/card_summary(obj/item/card/id/id_card)
	if(!istype(id_card))
		return null
	return list(
		"name" = id_card.registered_name || "Без имени",
		"job" = id_card.get_assignment_name() || "Без должности",
	)

/* ============================================================
   Список экипажа
   ============================================================ */

/datum/computer_file/program/crew_dismissal/proc/build_crew_list(list/context, obj/item/card/id/issuer_id)
	. = list()
	if(!context || !GLOB.data_core)
		return
	var/mask = context["departments"]
	var/can_dismiss_heads = context["can_dismiss_heads"]
	var/issuer_name = issuer_id?.registered_name
	var/list/seen = list()
	for(var/datum/data/record/general in GLOB.data_core.general)
		var/full_name = general.fields["name"]
		if(!full_name || full_name == issuer_name || seen[full_name])
			continue
		var/real_rank = general.fields["real_rank"]
		var/rank = general.fields["rank"] || real_rank
		var/datum/job/job = SSjob.name_occupations[real_rank]
		if(!job)
			continue
		if(job.departments & DEPARTMENT_BITFLAG_SILICON)
			continue // синтетиков кадровый терминал не увольняет
		if(!(job.departments & mask))
			continue
		var/is_head = is_manifest_record_head(real_rank, rank, general.fields["custom_job"])
		if(is_head && !can_dismiss_heads)
			continue
		var/list/name_parts = list()
		for(var/part in splittext(full_name, " "))
			if(length(part))
				name_parts += part
		var/first_name = name_parts.len ? name_parts[1] : full_name
		var/last_name = name_parts.len > 1 ? jointext(name_parts.Copy(2), " ") : ""
		seen[full_name] = TRUE
		. += list(list(
			"name" = full_name,
			"first" = first_name,
			"last" = last_name,
			"rank" = rank,
			"real_rank" = real_rank,
			"species" = general.fields["species"] || "Неизвестно",
			"head" = is_head,
		))

/// Сколько сотрудников командования сейчас на станции. Считаются главы,
/// Капитан и НТР; ОСЩ (Blueshield) и Офицер Мостика (Bridge Officer) - нет.
/// Увольняемый не считается: он не может подтверждать собственный бланк.
/datum/computer_file/program/crew_dismissal/proc/count_command_staff(datum/crew_dismissal_record/record)
	var/count = 0
	if(!GLOB.data_core)
		return count
	for(var/datum/data/record/general in GLOB.data_core.general)
		var/full_name = general.fields["name"]
		if(!full_name)
			continue
		if(record && full_name == record.employee_name)
			continue
		var/real_rank = general.fields["real_rank"]
		var/datum/job/job = SSjob.name_occupations[real_rank]
		if(!job)
			continue
		var/is_command = (job.departments & DEPARTMENT_BITFLAG_COMMAND) || real_rank == "NanoTrasen Representative" || real_rank == "Internal Affairs Agent"
		if(!is_command)
			continue
		if(real_rank in list("Bridge Officer", "Blueshield"))
			continue
		count++
	return count

/* ============================================================
   UI
   ============================================================ */

/datum/computer_file/program/crew_dismissal/ui_data(mob/user)
	var/list/data = get_header_data()
	if(!computer)
		return data

	var/obj/item/card/id/primary = get_card(1)
	var/obj/item/card/id/secondary = get_card(2)
	data["card_primary"] = card_summary(primary)
	data["card_secondary"] = card_summary(secondary)

	var/obj/item/card/id/issuer_id = pick_issuer_card(user)
	var/list/context = get_issuer_context(issuer_id)
	data["authorized"] = !!context
	if(context)
		data["issuer"] = list(
			"name" = issuer_id.registered_name || issuer_id.name,
			"title" = context["title"],
			"stamp" = stamp_list_display(context["stamp_ids"]),
			"can_dismiss_heads" = context["can_dismiss_heads"],
		)
		data["crew"] = build_crew_list(context, issuer_id)
	else
		data["issuer"] = null
		data["crew"] = list()

	var/obj/item/computer_hardware/paper_scanner/scanner = get_scanner()
	data["has_scanner"] = !!scanner
	data["has_printer"] = !!get_printer()
	data["paper_loaded"] = (scanner?.stored_paper) ? TRUE : FALSE
	data["paper_name"] = scanner?.stored_paper?.name

	if(!active_record)
		active_record = recover_record(issuer_id, scanner)
	if(active_record)
		data["record"] = active_record.to_ui()
	else
		data["record"] = null
	data["paper_check"] = last_check
	data["error"] = last_error
	data["notice"] = last_notice
	return data

/// Восстанавливает текущий бланк после перезапуска программы или закрытия окна.
/datum/computer_file/program/crew_dismissal/proc/recover_record(obj/item/card/id/issuer_id, obj/item/computer_hardware/paper_scanner/scanner)
	if(scanner?.stored_paper)
		var/datum/crew_dismissal_record/from_paper = record_from_paper(scanner.stored_paper)
		if(from_paper)
			return from_paper
	if(!issuer_id?.registered_name)
		return null
	var/datum/crew_dismissal_record/latest
	for(var/serial as anything in GLOB.crew_dismissal_records)
		var/datum/crew_dismissal_record/record = GLOB.crew_dismissal_records[serial]
		if(record.state == HR_STATE_CONSUMED || record.state == HR_STATE_CANCELLED)
			continue
		if(record.issuer_name != issuer_id.registered_name)
			continue
		if(!latest || record.sequence > latest.sequence)
			latest = record
	return latest

/// Ищет зарегистрированный бланк по серийному номеру, напечатанному на бумаге.
/datum/computer_file/program/crew_dismissal/proc/record_from_paper(obj/item/paper/document)
	if(!istype(document))
		return null
	var/text = document.get_raw_text()
	for(var/serial as anything in GLOB.crew_dismissal_records)
		if(!findtext(text, serial))
			continue
		var/datum/crew_dismissal_record/record = GLOB.crew_dismissal_records[serial]
		if(record.state == HR_STATE_CONSUMED || record.state == HR_STATE_CANCELLED)
			continue
		return record
	return null

/datum/computer_file/program/crew_dismissal/ui_act(action, params, datum/tgui/ui)
	. = ..()
	if(.)
		return
	if(!computer)
		return
	switch(action)
		if("print_form")
			. = print_form(params)
		if("check_paper")
			. = check_paper()
		if("process")
			. = process_dismissal(usr)
		if("eject_paper")
			. = eject_paper(usr)
		if("eject_card")
			. = eject_card(text2num(params["slot"]), usr)
		if("cancel")
			. = cancel_record()
	if(.)
		push_update()

/* ============================================================
   Печать бланка
   ============================================================ */

/datum/computer_file/program/crew_dismissal/proc/print_form(list/params)
	last_error = null
	last_notice = null
	if(active_record && active_record.state != HR_STATE_CONSUMED && active_record.state != HR_STATE_CANCELLED)
		last_error = "Сначала завершите или аннулируйте бланк [active_record.serial]."
		return TRUE
	var/obj/item/card/id/issuer_id = pick_issuer_card(usr)
	var/list/context = get_issuer_context(issuer_id)
	if(!context)
		last_error = "Вставьте ID-карту ГП, НТР или Капитана."
		return TRUE
	var/obj/item/computer_hardware/printer/printer = get_printer()
	if(!printer)
		last_error = "В консоли отсутствует принтер."
		return TRUE

	var/first_name = copytext_char(trim(params["first_name"] || ""), 1, HR_MAX_NAME + 1)
	var/last_name = copytext_char(trim(params["last_name"] || ""), 1, HR_MAX_NAME + 1)
	var/race = copytext_char(trim(params["race"] || ""), 1, HR_MAX_RACE + 1)
	var/reason = copytext_char(trim(params["reason"] || ""), 1, HR_MAX_REASON + 1)
	var/articles = copytext_char(trim(params["articles"] || ""), 1, HR_MAX_ARTICLES + 1)
	var/nrp_points = copytext_char(trim(params["nrp_points"] || ""), 1, HR_MAX_NRP + 1)
	var/full_name = trim("[first_name] [last_name]")

	if(!first_name)
		last_error = "Укажите имя сотрудника."
		return TRUE
	if(!reason)
		last_error = "Укажите причину увольнения."
		return TRUE

	var/list/target
	for(var/list/entry as anything in build_crew_list(context, issuer_id))
		if(entry["name"] == full_name)
			target = entry
			break
	if(!target)
		last_error = "Сотрудник [full_name] не найден в подведомственных вам отделах."
		return TRUE

	var/serial = "HR-[GLOB.round_id]-[add_zero(num2text(++GLOB.crew_dismissal_serial), 5)]"
	var/datum/crew_dismissal_record/record = new
	record.serial = serial
	record.sequence = GLOB.crew_dismissal_serial
	record.issuer_name = issuer_id.registered_name || issuer_id.name
	record.issuer_title = context["title"]
	record.issuer_ckey = resolve_ckey(record.issuer_name) || usr?.ckey || ""
	var/list/context_stamps = context["stamp_ids"]
	record.issuer_stamp_ids = context_stamps.Copy()
	record.employee_name = full_name
	record.employee_ckey = resolve_ckey(full_name) || ""
	record.employee_job = target["real_rank"]
	record.employee_race = race
	record.reason = reason
	record.articles = articles
	record.nrp_points = nrp_points
	record.command_count = count_command_staff(record)
	// 2 главы - две печати, 3 и больше - три. Один глава просто не сможет
	// поставить недостающую печать и завершить процедуру.
	record.required_stamps = record.command_count >= 3 ? 3 : 2

	var/obj/item/paper/printed = printer.print_text(build_form_html(record), "Форма увольнения [serial]")
	if(!printed)
		last_error = "Принтер не смог напечатать бланк: проверьте бумагу и состояние модуля."
		return TRUE
	record.printed_paper = WEAKREF(printed)
	GLOB.crew_dismissal_records[serial] = record
	active_record = record
	last_check = null
	last_notice = "Бланк [serial] напечатан. Требуется печатей: [record.required_stamps] (инициатор и [record.required_stamps - 1] подтверждающих). Поставьте печати и вставьте бланк в сканер."
	return TRUE

/// HTML бланка. Обычная бумага пропускает только разрешённые атрибуты, поэтому без CSS.
/datum/computer_file/program/crew_dismissal/proc/build_form_html(datum/crew_dismissal_record/record)
	var/safe_reason = replacetext(html_encode(record.reason), "\n", "<br>")
	var/safe_articles = record.articles ? replacetext(html_encode(record.articles), "\n", "<br>") : "<i>не указаны</i>"
	var/safe_nrp = record.nrp_points ? replacetext(html_encode(record.nrp_points), "\n", "<br>") : "<i>не указаны</i>"
	var/safe_employee = html_encode(record.employee_name)
	var/safe_job = html_encode(record.employee_job)
	var/safe_race = html_encode(record.employee_race || "Не указана")
	var/safe_issuer = html_encode(record.issuer_name)
	var/safe_issuer_title = html_encode(record.issuer_title)
	var/safe_stamp = html_encode(stamp_list_display(record.issuer_stamp_ids))
	var/safe_serial = html_encode(record.serial)

	// Ячейки под печати: 2 - инициатор и ещё один; 3+ - инициатор и ещё двое.
	var/stamp_cells = "<td width='50%'><b>Печать инициатора:</b><br>требуется печать «[safe_stamp]»<br><br><br><br>______________________</td>"
	stamp_cells += "<td width='50%'><b>Подтверждающая печать 1:</b><br>глава отдела / АВД / Капитан / ГП / ЦК<br><br><br><br>______________________</td>"
	if(record.required_stamps >= 3)
		stamp_cells += "</tr><tr><td colspan='2'><b>Подтверждающая печать 2:</b><br>ещё один глава отдела / АВД / Капитан / ГП / ЦК (другой игрок)<br><br><br><br>______________________</td>"

	return {"
<h2 align='center'>ФОРМА УВОЛЬНЕНИЯ ЭКИПАЖА</h2>
<p align='center'><i>Nanotrasen · Отдел кадров · [html_encode(station_name())]</i></p>
<hr>
<table border='1' cellpadding='4' cellspacing='0' width='100%'>
<tr><td width='34%'><b>Серийный номер</b></td><td>[safe_serial]</td></tr>
<tr><td><b>Сотрудник</b></td><td>[safe_employee]</td></tr>
<tr><td><b>Раса</b></td><td>[safe_race]</td></tr>
<tr><td><b>Должность</b></td><td>[safe_job]</td></tr>
<tr><td><b>Инициатор</b></td><td>[safe_issuer], [safe_issuer_title]</td></tr>
<tr><td><b>Причина увольнения</b></td><td>[safe_reason]</td></tr>
<tr><td><b>Нарушенные статьи КЗ</b></td><td>[safe_articles]</td></tr>
<tr><td><b>Нарушенные пункты НРП</b></td><td>[safe_nrp]</td></tr>
<tr><td><b>Мера</b></td><td>Увольнение от должности. И [HR_TERM_HOURS] часов обязательной отработкой для восстановления должности</td></tr>
</table>
<br>
<table width='100%'>
<tr>[stamp_cells]</tr>
</table>
<hr>
<p align='center'><font size='2'>Документ действителен только с [record.required_stamps] печатями от разных сотрудников. После подписания вставьте его в сканер документов консоли отдела кадров.<br>
Серийный номер для проверки: <b>[safe_serial]</b></font></p>
"}

/* ============================================================
   Проверка бланка
   ============================================================ */

/datum/computer_file/program/crew_dismissal/proc/check_paper()
	last_error = null
	last_notice = null
	last_check = list(
		"checked" = TRUE,
		"approved" = FALSE,
		"serial_found" = FALSE,
		"stamps" = list(),
		"errors" = list(),
	)
	var/obj/item/computer_hardware/paper_scanner/scanner = get_scanner()
	if(!scanner)
		last_check["errors"] += "В консоли нет модуля сканера документов."
		return TRUE
	var/obj/item/paper/document = scanner.stored_paper
	if(!istype(document))
		last_check["errors"] += "Вставьте подписанный бланк в сканер документов."
		return TRUE

	var/datum/crew_dismissal_record/record = active_record || record_from_paper(document)
	if(record)
		active_record = record
	else
		last_check["errors"] += "Бланк не зарегистрирован в системе отдела кадров."
		return TRUE
	if(record.state == HR_STATE_CANCELLED || record.state == HR_STATE_CONSUMED)
		last_check["errors"] += "Бланк аннулирован или уже обработан."
		return TRUE

	var/obj/item/paper/registered_paper = record.printed_paper?.resolve()
	if(registered_paper != document)
		last_check["errors"] += "Это не оригинал бланка: копия, дубликат или подделка."
	if(findtext(document.get_raw_text(), record.serial))
		last_check["serial_found"] = TRUE
	else
		last_check["errors"] += "Серийный номер не найден на бланке."

	var/list/stamp_entries = list()
	if(document.raw_stamp_data)
		for(var/datum/paper_stamp/stamp as anything in document.raw_stamp_data)
			var/list/entry = list(
				"id" = stamp.stamp_id || "",
				"ckey" = stamp.stamped_by || "",
				"character" = stamp.stamped_by_name || "",
				"name" = stamp_display_name(stamp.stamp_id),
				"by" = stamp.stamped_by_name || stamp.stamped_by || "неизвестно",
			)
			stamp_entries += list(entry)
			last_check["stamps"] += list(list(
				"id" = entry["id"],
				"name" = entry["name"],
				"by" = entry["by"],
			))

	// 2 главы - две печати, 3 и больше - три. Требуемое число зафиксировано
	// при печати бланка.
	var/required_others = max(0, record.required_stamps - 1)
	last_check["command_count"] = record.command_count
	last_check["required_stamps"] = record.required_stamps
	last_check["required_others"] = required_others

	if(record.required_stamps > 0)
		// Печать привязана к ckey игрока, а персонаж увольняемого определяется
		// по имени: один ckey может иметь нескольких персонажей, и кукла без
		// игрока не должна считаться «самим собой».
		var/issuer_stamp_ckey
		var/issuer_stamp_character
		for(var/list/entry as anything in stamp_entries)
			if(!(entry["id"] in record.issuer_stamp_ids))
				continue
			// Печать инициатора ищем по ckey владельца бланка: один и тот же
			// тип печати может быть у разных сотрудников.
			if(!entry["ckey"] || (record.issuer_ckey && entry["ckey"] != record.issuer_ckey))
				continue
			issuer_stamp_ckey = entry["ckey"]
			issuer_stamp_character = entry["character"]
			break
		if(!issuer_stamp_ckey)
			last_check["errors"] += "Печать инициатора не найдена или не привязана к сотруднику: [stamp_list_display(record.issuer_stamp_ids)]."
		else
			if((issuer_stamp_character && issuer_stamp_character == record.employee_name) || record.issuer_name == record.employee_name)
				last_check["errors"] += "Инициатор не может увольнять самого себя (тот же персонаж)."
			var/list/approver_ckeys = list()
			var/list/approver_names = list()
			var/list/approver_ckey_list = list()
			for(var/list/entry as anything in stamp_entries)
				if(approver_ckey_list.len >= required_others)
					break
				if(!(entry["id"] in HR_APPROVER_STAMPS))
					continue
				if(!entry["ckey"] || entry["ckey"] == issuer_stamp_ckey)
					continue // тот же игрок, что и инициатор
				if(entry["character"] && entry["character"] == record.employee_name)
					continue // увольняемый персонаж не утверждает своё увольнение
				if(approver_ckeys[entry["ckey"]])
					continue // один игрок - одна подтверждающая печать
				approver_ckeys[entry["ckey"]] = TRUE
				approver_ckey_list += entry["ckey"]
				approver_names += entry["by"]
			record.approver_name = jointext(approver_names, ", ")
			record.approver_ckey = jointext(approver_ckey_list, ", ")
			if(approver_ckey_list.len < required_others)
				last_check["errors"] += "Требуется подтверждающих печатей: [required_others] от разных сотрудников, найдено: [approver_ckey_list.len]."

	if(!length(last_check["errors"]))
		last_check["approved"] = TRUE
		record.approved = TRUE
		record.state = HR_STATE_APPROVED
		last_notice = "Документ одобрен. Вставьте ID-карту сотрудника и завершите увольнение."
	else
		// Неудачная проверка отменяет прежнее одобрение: иначе устаревший
		// approved позволил бы оформить увольнение без повторной проверки.
		record.approved = FALSE
		last_error = "Документ отклонён: [jointext(last_check["errors"], " ")]"
	return TRUE

/* ============================================================
   Завершение увольнения
   ============================================================ */

/datum/computer_file/program/crew_dismissal/proc/process_dismissal(mob/user)
	last_error = null
	last_notice = null
	if(!active_record)
		last_error = "Нет активного бланка."
		return TRUE
	if(active_record.processing)
		last_error = "Увольнение уже оформляется, подождите."
		return TRUE
	if(active_record.state == HR_STATE_CANCELLED || active_record.state == HR_STATE_CONSUMED)
		last_error = "Бланк аннулирован или уже обработан."
		return TRUE
	if(!active_record.approved)
		last_error = "Бланк ещё не одобрен."
		return TRUE
	// Дальше работаем с конкретным бланком: active_record может смениться,
	// пока выполняется запрос к базе данных.
	var/datum/crew_dismissal_record/record = active_record
	var/obj/item/computer_hardware/paper_scanner/scanner = get_scanner()
	var/obj/item/paper/document = scanner?.stored_paper
	if(!document || document != record.printed_paper?.resolve())
		last_error = "Оригинал одобренного бланка должен находиться в сканере."
		return TRUE

	var/obj/item/card/id/target_card = find_target_card(record)
	if(!target_card)
		last_error = "Вставьте ID-карту увольняемого сотрудника во второй слот."
		return TRUE
	if(target_card.registered_name != record.employee_name)
		last_error = "Имя на карте не совпадает с бланком."
		return TRUE
	var/expected_job = GetJobName(record.employee_job)
	if(expected_job == "Unknown")
		expected_job = record.employee_job
	var/card_job = GetJobName(target_card.assignment)
	if(card_job == "Unknown")
		card_job = target_card.assignment
	if(card_job != expected_job)
		last_error = "Должность на карте не совпадает с бланком."
		return TRUE

	var/target_ckey = resolve_ckey(record.employee_name)
	if(!target_ckey)
		last_error = "Не удалось определить ckey сотрудника. Он должен быть в текущем раунде."
		return TRUE
	if(record.employee_ckey && target_ckey != record.employee_ckey)
		last_error = "ckey сотрудника не совпадает с записью бланка."
		return TRUE

	var/datum/job/assistant = SSjob.GetJob("Assistant")
	if(!assistant)
		last_error = "В конфигурации сервера нет должности ассистента для понижения карты."
		return TRUE

	// Антагониста увольняют по той же процедуре, но срок отстранения ему не
	// назначают: его роль и так завершится вместе с раундом. Берём любой
	// антаг-датум, включая мягкие роли, - "не важно какой".
	var/datum/mind/target_mind = get_target_mind(target_ckey, record.employee_name)
	var/is_antagonist = FALSE
	if(target_mind)
		is_antagonist = (length(target_mind.antag_datums) || target_mind.special_role) ? TRUE : FALSE

	// Запись бана привязываем к ckey инициатора, а не к тому, кто физически нажал
	// кнопку. Если инициатор отключился, берём сохранённый в бланке ckey.
	var/client/issuer_client = GLOB.directory[record.issuer_ckey]
	var/client/actor_client = user?.client
	var/issuer_key = issuer_client?.key || record.issuer_ckey
	var/issuer_cid = issuer_client?.computer_id || actor_client?.computer_id
	var/issuer_ip = issuer_client?.address || actor_client?.address

	var/audit_reason = "Увольнение экипажа ([record.issuer_title]): [record.reason]"
	if(record.articles)
		audit_reason += " | Статьи КЗ: [record.articles]"
	if(record.nrp_points)
		audit_reason += " | НРП: [record.nrp_points]"
	if(record.approver_name)
		audit_reason += " | Подтвердил: [record.approver_name]"
	audit_reason += " | Бланк [record.serial]."

	// Замок держится до конца оформления: повторный process не должен успеть
	// пройти has_active_suspension и создать второй бан через issue().
	record.processing = TRUE
	var/datum/dismissal_term/term_record
	if(is_antagonist)
		record.ban_id = 0
		audit_reason += " | Отстранение не назначено: антагонист."
	else
		if(has_active_suspension(target_ckey, expected_job))
			record.processing = FALSE
			last_error = "У сотрудника уже есть активное отстранение от должности."
			return TRUE
		audit_reason += " | Отстранение от должности: [HR_TERM_HOURS] часов игры, снимается после отработки или администрацией."
		audit_reason = copytext_char(audit_reason, 1, 2048)
		term_record = SSdismissal_terms.issue(
			target_ckey,
			record.employee_name,
			expected_job,
			audit_reason,
			record.issuer_ckey,
			issuer_key,
			issuer_cid,
			issuer_ip,
			HR_TERM_MINUTES,
		)
		if(!term_record)
			record.processing = FALSE
			last_error = "Не удалось оформить отстранение. Проверьте соединение с базой данных."
			return TRUE
		if(record.state == HR_STATE_CANCELLED)
			// Бланк аннулировали, пока шёл запрос: снимаем только что выданное
			// отстранение, чтобы оно не осталось сиротой.
			record.processing = FALSE
			SSdismissal_terms.lift_ban(term_record)
			last_error = "Бланк был аннулирован во время оформления - отстранение отменено."
			return TRUE
		record.ban_id = term_record.ban_id

	demote_card(target_card, assistant)
	notify_dismissal(record, target_ckey, term_record, is_antagonist, issuer_key, audit_reason)
	record.state = HR_STATE_CONSUMED
	record.processing = FALSE

	// Понижённую карту возвращаем в мир, чтобы она не осталась забытой в слоте.
	for(var/slot_number in list(1, 2))
		var/obj/item/computer_hardware/card_slot/card_slot = get_card_slot(slot_number)
		if(card_slot?.stored_card == target_card)
			card_slot.try_eject()
			break

	if(document)
		var/datum/asset/spritesheet/paper_sheet = get_asset_datum(/datum/asset/spritesheet/simple/paper)
		document.add_stamp(paper_sheet.icon_class_name("stamp-machine"), rand(0, 400), rand(0, 500), rand(0, 360), "stamp-machine", "[/obj/item/stamp/machine]")
		document.update_appearance()
	scanner.try_eject()
	if(active_record == record)
		active_record = null
	last_check = null
	last_notice = "Увольнение оформлено: ID-карта понижена до ассистентской. Кадровая мера зафиксирована в центральной системе."
	return TRUE

/// Ищет ID увольняемого среди вставленных карт по имени с бланка.
/datum/computer_file/program/crew_dismissal/proc/find_target_card(datum/crew_dismissal_record/record)
	for(var/slot_number in list(1, 2))
		var/obj/item/card/id/id_card = get_card(slot_number)
		if(!istype(id_card))
			continue
		if(id_card.registered_name == record.employee_name)
			return id_card
	return null

/// Понижает карту до ассистентской и урезает доступы.
/datum/computer_file/program/crew_dismissal/proc/demote_card(obj/item/card/id/id_card, datum/job/assistant)
	id_card.access = assistant.get_access()
	id_card.assignment = assistant.title
	id_card.custom_job = ""
	id_card.special_assignment = null
	if(id_card.registered_account)
		id_card.registered_account.set_job(assistant)
	id_card.update_label()
	id_card.update_manifest()

/// ckey по имени персонажа: сначала живые клиенты, затем записи манифеста.
/datum/computer_file/program/crew_dismissal/proc/resolve_ckey(player_name)
	if(!player_name)
		return null
	for(var/client/C in GLOB.clients)
		if(C.mob?.real_name == player_name)
			return C.ckey
	for(var/mob/M in GLOB.player_list)
		if(M.real_name == player_name && M.ckey)
			return M.ckey
	if(GLOB.data_core)
		for(var/datum/data/record/locked_record in GLOB.data_core.locked)
			if(locked_record.fields["name"] != player_name)
				continue
			var/mind_ref = locked_record.fields["mindref"]
			if(!istype(mind_ref, /datum/mind))
				continue
			var/datum/mind/mind = mind_ref
			if(mind.key)
				return ckey(mind.key)
			if(mind.current?.ckey)
				return mind.current.ckey
	return null

/// Разум сотрудника по ckey или записи манифеста - для проверки антагонизма.
/datum/computer_file/program/crew_dismissal/proc/get_target_mind(target_ckey, player_name) as /datum/mind
	var/client/target_client = GLOB.directory[target_ckey]
	if(target_client?.mob?.mind)
		return target_client.mob.mind
	if(GLOB.data_core)
		for(var/datum/data/record/locked_record in GLOB.data_core.locked)
			if(locked_record.fields["name"] != player_name)
				continue
			var/mind_ref = locked_record.fields["mindref"]
			if(istype(mind_ref, /datum/mind))
				return mind_ref
	return null

/// Активное отстранение от должности у ckey (обычное или с неотбытым сроком).
/datum/computer_file/program/crew_dismissal/proc/has_active_suspension(target_ckey, job)
	for(var/datum/dismissal_term/record as anything in SSdismissal_terms.records_for_ckey(target_ckey))
		if(record.job == job)
			return TRUE
	if(!SSdbcore.Connect())
		return FALSE
	var/datum/db_query/query = SSdbcore.NewQuery({"
		SELECT 1 FROM [format_table_name("ban")]
		WHERE ckey = :ckey AND job = :job
		AND (bantype = 'JOB_PERMABAN' OR (bantype = 'JOB_TEMPBAN' AND expiration_time > Now()))
		AND (unbanned IS NULL OR unbanned = 0)
		LIMIT 1
	"}, list("ckey" = target_ckey, "job" = job))
	if(!query.warn_execute())
		qdel(query)
		return FALSE
	var/banned = query.NextRow()
	qdel(query)
	return banned

/// Уведомление администрации, бота и самого сотрудника.
/datum/computer_file/program/crew_dismissal/proc/notify_dismissal(datum/crew_dismissal_record/record, target_ckey, datum/dismissal_term/term_record, is_antagonist, issuer_key, audit_reason)
	var/plain = "[key_name(usr)] уволил [record.employee_name] с должности [record.employee_job] через консоль отдела кадров. [audit_reason]"
	message_admins("[key_name_admin(usr)] оформил увольнение [html_encode(record.employee_name)] ([html_encode(record.employee_job)]) через консоль отдела кадров. [html_encode(audit_reason)]")
	log_game(plain)
	var/list/bot_event = list(
		"type" = "ban_a",
		"title" = is_antagonist ? "Увольнение экипажа (без отстранения)" : "Увольнение экипажа (отстранение на [HR_TERM_HOURS] часов)",
		"player" = target_ckey,
		"admin" = issuer_key || usr?.key || "CrewDismissal",
		"reason" = audit_reason,
		"banduration" = null,
		"bantimestamp" = SQLtime(),
		"round" = GLOB.round_id,
		"additional_info" = list("ban_job" = record.employee_job),
	)
	if(term_record)
		bot_event["additional_info"]["ban_type"] = BANTYPE_JOB_PERMA
	GLOB.bot_event_sending_que += list(bot_event)
	var/client/target_client = GLOB.directory[target_ckey]
	if(target_client)
		if(is_antagonist)
			to_chat(target_client, span_boldannounce("Вы уволены с должности [record.employee_job]. Срок отстранения не назначен."))
		else
			to_chat(target_client, span_boldannounce("Вы уволены с должности [record.employee_job]. Отстранение: [HR_TERM_HOURS] часов игры на станции - срок идёт только за игру, а не за ожидание. Снять его может администрация."))

/* ============================================================
   Прочие действия
   ============================================================ */

/datum/computer_file/program/crew_dismissal/proc/eject_paper(mob/user)
	var/obj/item/computer_hardware/paper_scanner/scanner = get_scanner()
	if(!scanner)
		last_error = "В консоли нет модуля сканера документов."
		return TRUE
	if(scanner.try_eject(user))
		last_notice = "Документ извлечён из сканера."
		last_check = null
	return TRUE

/datum/computer_file/program/crew_dismissal/proc/eject_card(slot_number, mob/user)
	var/obj/item/computer_hardware/card_slot/card_slot = get_card_slot(slot_number)
	if(card_slot?.try_eject(user))
		last_notice = "ID-карта извлечена."
	return TRUE

/datum/computer_file/program/crew_dismissal/proc/cancel_record()
	last_error = null
	if(!active_record)
		last_notice = "Активного бланка нет."
		return TRUE
	if(active_record.processing)
		last_error = "Нельзя аннулировать бланк, пока оформляется отстранение."
		return TRUE
	active_record.state = HR_STATE_CANCELLED
	active_record.approved = FALSE
	active_record = null
	last_check = null
	last_notice = "Бланк аннулирован. Можно оформить новый."
	return TRUE

#undef HR_MAX_NAME
#undef HR_MAX_RACE
#undef HR_MAX_REASON
#undef HR_MAX_ARTICLES
#undef HR_MAX_NRP
#undef HR_TERM_HOURS
#undef HR_TERM_MINUTES
#undef HR_STAMP_CAPTAIN
#undef HR_STAMP_HOP
#undef HR_STAMP_NTR
#undef HR_STAMP_HOS
#undef HR_STAMP_CMO
#undef HR_STAMP_RD
#undef HR_STAMP_CE
#undef HR_STAMP_QM
#undef HR_STAMP_LAW
#undef HR_STAMP_CENTCOM
#undef HR_STAMP_COMMAND
#undef HR_APPROVER_STAMPS
#undef HR_ALL_DEPARTMENTS
#undef HR_STATE_PRINTED
#undef HR_STATE_APPROVED
#undef HR_STATE_CONSUMED
#undef HR_STATE_CANCELLED
