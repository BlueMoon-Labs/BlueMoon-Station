#define MED_DATA_R_LIST	2	// Record list
#define MED_DATA_MAINT	3	// Records maintenance
#define MED_DATA_RECORD	4	// Record
#define MED_DATA_V_DATA	5	// Virus database
#define MED_DATA_MEDBOT	6	// Medbot monitor

#define FIELD(N, V, E) list(field = N, value = V, edit = E)
#define MED_FIELD(N, V, E, LB) list(field = N, value = V, edit = E, line_break = LB)

/obj/machinery/computer/med_data //TODO:SANITY
	name = "Medical Records Console"
	desc = "Терминал просмотра и записи медицинских данных экипажа."
	icon_keyboard = "med_key"
	icon_screen = "medcomp"
	req_one_access = list(ACCESS_MEDICAL, ACCESS_FORENSICS_LOCKERS)
	circuit = /obj/item/circuitboard/computer/med_data
	var/screen = null
	var/datum/data/record/active1 = null
	var/datum/data/record/active2 = null
	var/list/temp = null
	var/printing = null
	// The below are used to make modal generation more convenient
	var/static/list/field_edit_questions
	var/static/list/field_edit_choices

	light_color = LIGHT_COLOR_DARKBLUE

/obj/machinery/computer/med_data/syndie
	icon_keyboard = "syndie_key"

/obj/machinery/computer/med_data/Initialize()
	. = ..()
	field_edit_questions = list(
		// General
		"gender" = "Выберите новый пол:",
		"age" = "Введите новый возраст:",
		"fingerprint" = "Введите новый хэш отпечатков:",
		"p_stat" = "Выберите новый физический статус:",
		"m_stat" = "Выберите новый психический статус:",
		// Medical
		"blood_type" = "Выберите новую группу крови:",
		"b_dna" = "Введите новую ДНК:",
		"mi_dis" = "Введите незначительные ограничения:",
		"mi_dis_d" = "Опишите незначительные ограничения:",
		"ma_dis" = "Введите серьёзные ограничения:",
		"ma_dis_d" = "Опишите серьёзные ограничения:",
		"alg" = "Введите аллергии:",
		"alg_d" = "Опишите аллергии:",
		"cdi" = "Введите текущие заболевания:",
		"cdi_d" = "Опишите текущие заболевания:",
	)
	field_edit_choices = list(
		// General
		"gender" = list("Мужской", "Женский", "Другой"),
		"p_stat" = GLOB.med_record_status_ph,
		"m_stat" = GLOB.med_record_status_m,
		// Medical
		"blood_type" = list("A+", "A-", "B+", "B-", "AB+", "AB-", "O+", "O-"),
	)

/obj/machinery/computer/med_data/Destroy()
	active1 = null
	active2 = null
	return ..()

/obj/machinery/computer/med_data/attackby(obj/item/O, mob/user, params)
	if(ui_login_attackby(O, user))
		add_fingerprint(user)
		return
	return ..()

/obj/machinery/computer/med_data/AltClick(mob/user)
	. = ..()
	if(!can_interact(user))
		return
	ui_login_eject()

/obj/machinery/computer/med_data/attack_hand(mob/user)
	if(..())
		return
	if(is_away_level(z))
		to_chat(user, span_danger("Невозможно установить соединение") + ": вы слишком далеко от станции!")
		return
	add_fingerprint(user)
	ui_interact(user)

/obj/machinery/computer/med_data/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "MedicalRecords", "Medical Records")
		ui.open()
		ui.set_autoupdate(FALSE)

/obj/machinery/computer/med_data/ui_data(mob/user)
	var/list/data = list()
	data["temp"] = temp
	data["screen"] = screen
	data["printing"] = printing
	// This proc appends login state to data.
	ui_login_data(data, user)
	if(data["loginState"]["logged_in"])
		switch(screen)
			if(MED_DATA_R_LIST)
				if(!isnull(GLOB.data_core.general))
					var/list/records = list()
					data["records"] = records
					for(var/datum/data/record/R in sortRecord(GLOB.data_core.general))
						records[++records.len] = list("ref" = "\ref[R]", "id" = R.fields["id"], "name" = R.fields["name"])
			if(MED_DATA_RECORD)
				var/list/general = list()
				data["general"] = general
				if(istype(active1, /datum/data/record) && GLOB.data_core.general.Find(active1))
					var/list/fields = list()
					general["fields"] = fields
					fields[++fields.len] = FIELD("Имя", active1.fields["name"], null)
					fields[++fields.len] = FIELD("ID", active1.fields["id"], null)
					fields[++fields.len] = FIELD("Пол", active1.fields["gender"], "gender")
					fields[++fields.len] = FIELD("Возраст", active1.fields["age"], "age")
					fields[++fields.len] = FIELD("Отпечаток", active1.fields["fingerprint"], "fingerprint")
					fields[++fields.len] = FIELD("Физ. статус", active1.fields["p_stat"], "p_stat")
					fields[++fields.len] = FIELD("Псих. статус", active1.fields["m_stat"], "m_stat")
					var/list/photos = list()
					general["photos"] = photos
					// ui_data гоняет SStgui и спать не может: кадр снимает ui_act("d_rec").
					var/front_base64 = active1.get_record_photo_base64("photo_front")
					if(front_base64)
						photos[++photos.len] = front_base64
					var/side_base64 = active1.get_record_photo_base64("photo_side")
					if(side_base64)
						photos[++photos.len] = side_base64
					general["has_photos"] = length(photos) > 0
					general["empty"] = 0
				else
					general["empty"] = 1

				var/list/medical = list()
				data["medical"] = medical
				if(istype(active2, /datum/data/record) && GLOB.data_core.medical.Find(active2))
					var/list/fields = list()
					medical["fields"] = fields
					fields[++fields.len] = MED_FIELD("Группа крови", active2.fields["blood_type"], "blood_type", FALSE)
					fields[++fields.len] = MED_FIELD("ДНК", active2.fields["b_dna"], "b_dna", TRUE)
					fields[++fields.len] = MED_FIELD("Незнач. ограничения", active2.fields["mi_dis"], "mi_dis", FALSE)
					fields[++fields.len] = MED_FIELD("Подробности", active2.fields["mi_dis_d"], "mi_dis_d", TRUE)
					fields[++fields.len] = MED_FIELD("Серьёзн. ограничения", active2.fields["ma_dis"], "ma_dis", FALSE)
					fields[++fields.len] = MED_FIELD("Подробности", active2.fields["ma_dis_d"], "ma_dis_d", TRUE)
					fields[++fields.len] = MED_FIELD("Аллергии", active2.fields["alg"], "alg", FALSE)
					fields[++fields.len] = MED_FIELD("Подробности", active2.fields["alg_d"], "alg_d", TRUE)
					fields[++fields.len] = MED_FIELD("Текущие заболевания", active2.fields["cdi"], "cdi", FALSE)
					fields[++fields.len] = MED_FIELD("Подробности", active2.fields["cdi_d"], "cdi_d", TRUE)
					fields[++fields.len] = MED_FIELD("Важные заметки", active2.formatted_notes(), "notes", TRUE)
					if(!active2.fields["comments"] || !islist(active2.fields["comments"]))
						active2.fields["comments"] = list()
					medical["comments"] = active2.fields["comments"]
					medical["empty"] = 0
				else
					medical["empty"] = 1
			if(MED_DATA_V_DATA)
				data["virus"] = list()
				for(var/D in typesof(/datum/disease))
					var/datum/disease/DS = new D(0)
					if(istype(DS, /datum/disease/advance))
						continue
					if(!DS.desc)
						continue
					data["virus"] += list(list("name" = DS.name, "D" = D))
			if(MED_DATA_MEDBOT)
				data["medbots"] = list()
				for(var/mob/living/simple_animal/bot/medbot/M in GLOB.bots_list)
					if(M.z != z)
						continue
					var/turf/T = get_turf(M)
					if(T)
						var/medbot = list()
						var/area/A = get_area(T)
						medbot["name"] = M.name
						medbot["area"] = A.name
						medbot["x"] = T.x
						medbot["y"] = T.y
						medbot["on"] = M.on
						if(!isnull(M.reagent_glass) && M.use_beaker)
							medbot["use_beaker"] = 1
							medbot["total_volume"] = M.reagent_glass.reagents.total_volume
							medbot["maximum_volume"] = M.reagent_glass.reagents.maximum_volume
						else
							medbot["use_beaker"] = 0
						data["medbots"] += list(medbot)

	data["modal"] = ui_modal_data(src)
	return data

/obj/machinery/computer/med_data/ui_act(action, params)
	if(..())
		return
	if(machine_stat & (NOPOWER|BROKEN))
		return

	if(!GLOB.data_core.general.Find(active1))
		active1 = null
	if(!GLOB.data_core.medical.Find(active2))
		active2 = null

	. = TRUE
	if(ui_act_modal(action, params))
		return
	if(ui_login_act(action, params))
		return

	switch(action)
		if("cleartemp")
			temp = null
		else
			. = FALSE

	if(.)
		return

	if(ui_login_get().logged_in)
		. = TRUE
		switch(action)
			if("edit_notes")
				if(!active2 || screen != MED_DATA_RECORD)
					return
				var/datum/data/record/record = active2
				var/previous_notes = record.fields["notes"]
				var/new_notes = tgui_input_text(usr, "Введите важные заметки", "Медицинские записи", html_decode(previous_notes), max_length = MAX_MESSAGE_LEN, multiline = TRUE)
				if(!istext(new_notes) || length_char(new_notes) > MAX_MESSAGE_LEN || QDELETED(src) || QDELETED(usr))
					return
				if((machine_stat & (NOPOWER|BROKEN)) || !ui_login_get().logged_in || !usr.canUseTopic(src, !hasSiliconAccessInArea(usr)))
					return
				if(QDELETED(record) || active2 != record || !(record in GLOB.data_core.medical) || record.fields["notes"] != previous_notes)
					return
				record.fields["notes"] = html_encode_readable(new_notes)
			if("screen")
				screen = clamp(text2num(params["screen"]) || 0, MED_DATA_R_LIST, MED_DATA_MEDBOT)
				active1 = null
				active2 = null
			if("vir")
				var/type = text2path(params["vir"] || "")
				if(!ispath(type, /datum/disease))
					return

				var/datum/disease/D = new type(0)
				var/list/payload = list(
					name = D.name,
					max_stages = D.max_stages,
					spread_text = D.spread_text,
					cure = D.cure_text || "None",
					desc = D.desc,
					severity = D.severity
				)
				ui_modal_message(src, "virus", "", null, payload)
				qdel(D)
			if("del_all")
				for(var/datum/data/record/R in GLOB.data_core.medical)
					qdel(R)
				set_temp("Все медицинские записи удалены.")
			if("del_r")
				if(active2)
					set_temp("Медицинская запись удалена.")
					qdel(active2)
			if("d_rec")
				var/datum/data/record/general_record = locate(params["d_rec"] || "")
				if(!GLOB.data_core.general.Find(general_record))
					set_temp("Запись не найдена.", "danger")
					return

				var/datum/data/record/medical_record
				for(var/datum/data/record/M in GLOB.data_core.medical)
					if(M.fields["name"] == general_record.fields["name"] && M.fields["id"] == general_record.fields["id"])
						medical_record = M
						break

				active1 = general_record
				active2 = medical_record
				screen = MED_DATA_RECORD
				// Съёмка уступает тик, поэтому стоит после выставления экрана.
				general_record.get_record_photo("photo_front")
			if("new")
				if(istype(active1, /datum/data/record) && !istype(active2, /datum/data/record))
					var/datum/data/record/R = new /datum/data/record()
					R.fields["name"] = active1.fields["name"]
					R.fields["id"] = active1.fields["id"]
					R.name = "Medical Record #[R.fields["id"]]"
					R.fields["blood_type"] = "Неизвестно"
					R.fields["b_dna"] = "Неизвестно"
					R.fields["mi_dis"] = "Отсутствуют"
					R.fields["mi_dis_d"] = "Незначительных ограничений не вменялось."
					R.fields["ma_dis"] = "Отсутствуют"
					R.fields["ma_dis_d"] = "Значительных ограничений не диагностировалось."
					R.fields["alg"] = "Отсутствуют"
					R.fields["alg_d"] = "Аллергии не были обнаружены на момент записи."
					R.fields["cdi"] = "Отсутствуют"
					R.fields["cdi_d"] = "Болезни не диагностировались на момент записи."
					R.fields["notes"] = "Записи отсутствуют."
					GLOB.data_core.medical += R
					GLOB.data_core.register_record(R, "medical")
					active2 = R
					screen = MED_DATA_RECORD
					set_temp("Медицинская запись создана.", "success")
			if("del_c")
				var/index = text2num(params["del_c"] || "")
				if(!index || !istype(active2, /datum/data/record))
					return

				var/list/comments = active2.fields["comments"]
				index = clamp(index, 1, length(comments))
				if(comments[index])
					comments.Cut(index, index + 1)
			if("search")
				active1 = null
				active2 = null
				var/t1 = lowertext(params["t1"] || "")
				if(!length(t1))
					return

				for(var/datum/data/record/R in GLOB.data_core.medical)
					if(t1 == lowertext(R.fields["name"]) || t1 == lowertext(R.fields["id"]) || t1 == lowertext(R.fields["b_dna"]))
						active2 = R
						break
				if(!active2)
					set_temp("Медицинская запись не найдена. Введите точное имя, ID или ДНК.", "danger")
					return
				for(var/datum/data/record/E in GLOB.data_core.general)
					if(E.fields["name"] == active2.fields["name"] && E.fields["id"] == active2.fields["id"])
						active1 = E
						break
				screen = MED_DATA_RECORD
				active1?.get_record_photo("photo_front")
			if("print_p")
				if(!printing)
					printing = TRUE
					playsound(loc, 'sound/goonstation/machines/printer_dotmatrix.ogg', 50, TRUE)
					SStgui.update_uis(src)
					addtimer(CALLBACK(src, PROC_REF(print_finish)), 5 SECONDS)
			else
				return FALSE

/**
  * Called in ui_act() to process modal actions
  *
  * Arguments:
  * * action - The action passed by tgui
  * * params - The params passed by tgui
  */
/obj/machinery/computer/med_data/proc/ui_act_modal(action, params)
	. = TRUE
	var/id = params["id"] // The modal's ID
	var/list/arguments = istext(params["arguments"]) ? json_decode(params["arguments"]) : params["arguments"]
	switch(ui_modal_act(src, action, params))
		if(UI_MODAL_OPEN)
			switch(id)
				if("edit")
					var/field = arguments["field"]
					if(field in list("name", "id"))
						if(active1?.locked_security_reason)
							set_temp("Эта общая запись заблокирована навсегда: [active1.locked_security_reason]", "danger")
							return
					if(!length(field) || !field_edit_questions[field])
						return
					var/question = field_edit_questions[field]
					var/choices = field_edit_choices[field]
					if(length(choices))
						ui_modal_choice(src, id, question, arguments = arguments, value = arguments["value"], choices = choices)
					else
						ui_modal_input(src, id, question, arguments = arguments, value = arguments["value"])
				if("add_c")
					ui_modal_input(src, id, "Введите ваше сообщение:")
				else
					return FALSE
		if(UI_MODAL_ANSWER)
			var/answer = params["answer"]
			switch(id)
				if("edit")
					var/field = arguments["field"]
					if(field in list("name", "id"))
						if(active1?.locked_security_reason)
							set_temp("Эта общая запись заблокирована навсегда: [active1.locked_security_reason]", "danger")
							return
						if(field == "name")
							var/datum/data/record/current_security_by_name = GLOB.data_core.security_by_name[active1?.fields["name"]]
							var/datum/data/record/locked_security_by_name = GLOB.data_core.security_by_name[answer]
							if(locked_security_by_name && locked_security_by_name != current_security_by_name && locked_security_by_name.locked_security_reason)
								set_temp("Нельзя использовать это имя: запись службы безопасности заблокирована навсегда: [locked_security_by_name.locked_security_reason]", "danger")
								return
							var/datum/data/record/locked_general_by_name = GLOB.data_core.general_by_name[answer]
							if(locked_general_by_name && locked_general_by_name != active1 && locked_general_by_name.locked_security_reason)
								set_temp("Нельзя использовать это имя: общая запись заблокирована навсегда: [locked_general_by_name.locked_security_reason]", "danger")
								return
						else
							var/datum/data/record/current_security_by_id = GLOB.data_core.security_by_id[active1?.fields["id"]]
							var/datum/data/record/locked_security_by_id = GLOB.data_core.security_by_id[answer]
							if(locked_security_by_id && locked_security_by_id != current_security_by_id && locked_security_by_id.locked_security_reason)
								set_temp("Нельзя использовать этот ID: запись службы безопасности заблокирована навсегда: [locked_security_by_id.locked_security_reason]", "danger")
								return
							var/datum/data/record/locked_general_by_id = GLOB.data_core.general_by_id[answer]
							if(locked_general_by_id && locked_general_by_id != active1 && locked_general_by_id.locked_security_reason)
								set_temp("Нельзя использовать этот ID: общая запись заблокирована навсегда: [locked_general_by_id.locked_security_reason]", "danger")
								return
					if(!length(field) || !field_edit_questions[field])
						return
					var/list/choices = field_edit_choices[field]
					if(length(choices) && !(answer in choices))
						return

					if(field == "age")
						var/new_age = text2num(answer)
						if(new_age < AGE_MIN || new_age > AGE_MAX)
							set_temp("Недопустимый возраст. Должен быть от [AGE_MIN] до [AGE_MAX].", "danger")
							return
						answer = new_age

					if(istype(active2) && (field in active2.fields))
						active2.fields[field] = answer
					else if(istype(active1) && (field in active1.fields))
						active1.fields[field] = answer
				if("add_c")
					var/datum/ui_login/state = ui_login_get()
					if(!length(answer) || !istype(active2) || !length(state.name))
						return
					active2.fields["comments"] += list(list(
						header = "Made by [state.name] ([state.name]) on [GLOB.current_date_string] [STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)]",
						text = answer
					))
				else
					return FALSE
		else
			return FALSE

/**
  * Called when the print timer finishes
  */
/obj/machinery/computer/med_data/proc/print_finish()
	var/obj/item/paper/P = new /obj/item/paper(loc)
	// Отступы многострочной строки Markdown бумаги воспринимает как блоки кода.
	var/report_text = "<center><b>Медицинская карта</b></center>"
	if(istype(active1, /datum/data/record) && GLOB.data_core.general.Find(active1))
		P.name = "paper - 'Medical Record: [active1.fields["name"]]'"
		report_text += "Имя: [examine_record_text(active1.fields["name"])] ИД: [examine_record_text(active1.fields["id"])]<br>"
		report_text += "Пол: [examine_record_text(active1.fields["gender"])]<br>"
		report_text += "Возраст: [examine_record_text(active1.fields["age"])]<br>"
		report_text += "Раса: [examine_record_text(active1.fields["species"])]<br>"
		report_text += "Отпечатки пальцев: [examine_record_text(active1.fields["fingerprint"])]<br>"
		report_text += "Физическое состояние: [examine_record_text(active1.fields["p_stat"])]<br>"
		report_text += "Психологическое состояние: [examine_record_text(active1.fields["m_stat"])]<br>"
	else
		report_text += "<b>Общая запись утеряна.</b><br>"
	if(istype(active2, /datum/data/record) && GLOB.data_core.medical.Find(active2))
		report_text += "<center><b>Медицинские данные</b></center>"
		report_text += "Группа крови: [examine_record_text(active2.fields["blood_type"])]<br>"
		report_text += "ДНК: [examine_record_text(active2.fields["b_dna"])]<br>"
		report_text += "<b>Незначительные ограничения:</b> [examine_record_text(active2.fields["mi_dis"])]<br>"
		report_text += "Подробности: [examine_record_text(active2.fields["mi_dis_d"])]<br>"
		report_text += "<b>Серьёзные ограничения:</b> [examine_record_text(active2.fields["ma_dis"])]<br>"
		report_text += "Подробности: [examine_record_text(active2.fields["ma_dis_d"])]<br>"
		report_text += "<b>Аллергии:</b> [examine_record_text(active2.fields["alg"])]<br>"
		report_text += "Подробности: [examine_record_text(active2.fields["alg_d"])]<br>"
		report_text += "<b>Текущие заболевания:</b> [examine_record_text(active2.fields["cdi"])] (см. также комментарии)<br>"
		report_text += "Подробности: [examine_record_text(active2.fields["cdi_d"])]<br>"
		report_text += "<b>Важные заметки:</b>[active2.paper_notes()]"
		report_text += "<center><b>Комментарии и журнал</b></center>"
		for(var/comment in active2.fields["comments"])
			if(islist(comment))
				report_text += "<b>[examine_record_text(comment["header"])]</b><br>[examine_record_text(comment["text"])]<br>"
			else if(istext(comment))
				// HUD сохраняет подпись и текст одной строкой с разделителем <br>.
				report_text += "[replacetext(examine_record_text(comment), "&lt;br&gt;", "<br>")]<br>"
	else
		report_text += "<b>Медицинская запись утеряна.</b><br>"

	P.add_raw_text(report_text)
	P.update_appearance()
	printing = FALSE
	SStgui.update_uis(src)

/**
  * Sets a temporary message to display to the user
  *
  * Arguments:
  * * text - Text to display, null/empty to clear the message from the UI
  * * style - The style of the message: (color name), info, success, warning, danger, virus
  */
/obj/machinery/computer/med_data/proc/set_temp(text = "", style = "info", update_now = FALSE)
	temp = list(text = text, style = style)
	if(update_now)
		SStgui.update_uis(src)

/obj/machinery/computer/med_data/emp_act(severity)
	if(machine_stat & (BROKEN|NOPOWER))
		return ..(severity)

	for(var/datum/data/record/R in GLOB.data_core.medical)
		if(prob(10/severity))
			switch(rand(1,6))
				if(1)
					R.fields["name"] = pick("[pick(GLOB.first_names_male)] [pick(GLOB.last_names)]", "[pick(GLOB.first_names_female)] [pick(GLOB.last_names_female)]")
				if(2)
					R.fields["gender"] = pick("Мужской", "Женский", "Другой", "Клоун")
				if(3)
					R.fields["age"] = rand(5, 85)
				if(4)
					R.fields["blood_type"] = pick("A-", "B-", "AB-", "O-", "A+", "B+", "AB+", "O+")
				if(5)
					R.fields["p_stat"] = pick(GLOB.med_record_status_ph)
				if(6)
					R.fields["m_stat"] = pick(GLOB.med_record_status_m)
			continue

		else if(prob(1))
			qdel(R)
			continue

	..(severity)

/obj/machinery/computer/med_data/ui_login_on_login(datum/ui_login/state)
	active1 = null
	active2 = null
	screen = MED_DATA_R_LIST

/obj/machinery/computer/med_data/laptop
	name = "medical laptop"
	desc = "Дешёвый, тормозящий ноутбук бренда Nanotrasen."
	icon_state = "laptop"
	icon_keyboard = "laptop_key"
	icon_screen = "medlaptop"
	density = 0

#undef MED_DATA_R_LIST
#undef MED_DATA_MAINT
#undef MED_DATA_RECORD
#undef MED_DATA_V_DATA
#undef MED_DATA_MEDBOT
#undef FIELD
#undef MED_FIELD
