/// Потолок ожидания чужого кадра и слота съёмки.
#define RECORD_PHOTO_INFLIGHT_TIMEOUT (10 SECONDS)
#define RECORD_PHOTO_MAX_IN_FLIGHT 2

/// Источники, чьи кадры строятся прямо сейчас: источник -> время старта съёмки.
GLOBAL_LIST_EMPTY(record_photos_in_flight)

//TODO: someone please get rid of this shit
/datum/datacore
	var/list/medical = list()
	var/medicalPrintCount = 0
	var/list/general = list()
	var/list/security = list()
	var/securityPrintCount = 0
	var/securityCrimeCounter = 0
	///This list tracks characters spawned in the world and cannot be modified in-game. Currently referenced by respawn_character().
	var/list/locked = list()
	/// Name-indexed lookups for O(1) record access by character name
	var/list/medical_by_name = list()
	var/list/security_by_name = list()
	var/list/general_by_name = list()
	/// ID-indexed lookups for O(1) record access by hex ID
	var/list/medical_by_id = list()
	var/list/security_by_id = list()
	var/list/general_by_id = list()
	var/list/locked_by_id = list()

/// Ленивый источник фотографии записи: в манифесте лежит только снапшот внешности,
/// кадр строится при первом обращении и кэшируется. Один на general- и locked-запись.
/datum/record_photo_source
	/// Снапшот внешности; сам моб тут держать нельзя, запись живёт весь раунд.
	var/frozen_appearance
	/// Роль для запасного пути через манекен, если снапшота нет.
	var/assigned_role
	var/datum/weakref/prefs_ref
	var/icon/cached_icon
	/// Взводится перед съёмкой: неудачный кадр кэшируется наравне с удачным.
	var/generated = FALSE
	/// TRUE, пока съёмка идёт. Отдельный флаг от generated нужен потому, что съёмка спит
	/// гарантированно, и читатель в этом окне иначе прочёл бы пустой кэш как готовый.
	var/generating = FALSE
	/// Потолок ожидания чужого кадра и слота съёмки; переменная, чтобы тест мог её укоротить.
	var/inflight_timeout = RECORD_PHOTO_INFLIGHT_TIMEOUT

/datum/record_photo_source/New(mob/living/carbon/human/subject, assigned_role, datum/preferences/prefs)
	. = ..()
	src.assigned_role = assigned_role
	if(prefs)
		prefs_ref = WEAKREF(prefs)
	snapshot_appearance(subject)

/// Снимает снапшот внешности, пока кадр ещё не строился; латеджойн зовёт повторно.
/datum/record_photo_source/proc/snapshot_appearance(mob/living/carbon/human/subject)
	if(generated || QDELETED(subject))
		return FALSE
	if(subject.body_position != STANDING_UP || subject.alpha < 255)
		return FALSE
	frozen_appearance = subject.appearance
	return TRUE

/// Первый вызов снимает кадр, последующие отдают кэш. Проверка generating идёт перед
/// generated: флаги взводятся вместе, и читатель в окне съёмки иначе уходит с null.
/datum/record_photo_source/proc/get_photo_icon()
	if(generating)
		var/wait_deadline = world.time + inflight_timeout
		UNTIL(!generating || world.time > wait_deadline)
		if(generating)
			generating = FALSE
			log_world("## DATACORE: съёмка кадра записи не завершилась за [inflight_timeout / (1 SECONDS)] с, флаг снят принудительно")
		return cached_icon
	if(generated)
		return cached_icon
	generated = TRUE
	generating = TRUE
	var/slot_deadline = world.time + inflight_timeout
	UNTIL(length(GLOB.record_photos_in_flight) < RECORD_PHOTO_MAX_IN_FLIGHT || world.time > slot_deadline)
	if(length(GLOB.record_photos_in_flight) >= RECORD_PHOTO_MAX_IN_FLIGHT)
		evict_stuck_photo_builds()
	GLOB.record_photos_in_flight[src] = world.time
	try
		cached_icon = build_photo_icon()
	catch(var/exception/photo_error)
		cached_icon = null
		stack_trace("record_photo_source: съёмка кадра сорвалась ([photo_error])")
	// Снятие по ключу: уже вычищенная как зависшая съёмка не трогает чужие слоты.
	GLOB.record_photos_in_flight -= src
	frozen_appearance = null
	generating = FALSE
	return cached_icon

/// Выбрасывает из слотов съёмки только те, что идут дольше таймаута: живые снимут себя сами.
/datum/record_photo_source/proc/evict_stuck_photo_builds()
	for(var/datum/record_photo_source/other as anything in GLOB.record_photos_in_flight)
		if(world.time - GLOB.record_photos_in_flight[other] < inflight_timeout)
			continue
		GLOB.record_photos_in_flight -= other
		log_world("## DATACORE: съёмка кадра записи идёт дольше [inflight_timeout / (1 SECONDS)] с, слот освобождён")

/// Собственно съёмка; вынесена отдельным проком, чтобы тест считал реальные генерации.
/datum/record_photo_source/proc/build_photo_icon()
	var/static/list/show_directions = list(SOUTH, WEST)
	// no_anim: фотография в записи статична, а без флага getFlatIcon тянет все кадры
	// анимации каждого оверлея - это самая дорогая часть съёмки.
	if(frozen_appearance)
		return build_flat_multidir_icon(null, show_directions, no_anim = TRUE, snapshot_appearance = frozen_appearance)
	var/datum/preferences/prefs = prefs_ref?.resolve()
	if(!assigned_role && !prefs)
		return icon('icons/effects/effects.dmi', "nothing")
	var/datum/job/photo_job = assigned_role ? SSjob.GetJob(assigned_role) : null
	return get_flat_human_icon(null, photo_job, prefs, DUMMY_HUMAN_SLOT_MANIFEST, show_directions, no_anim = TRUE)

/// Обновляет снапшот внешности в записи после того, как моба дообули на латеджойне.
/datum/datacore/proc/refresh_manifest_photo_source(mob/living/carbon/human/subject)
	if(QDELETED(subject))
		return FALSE
	var/datum/data/record/general_record = general_by_name[subject.real_name]
	var/datum/record_photo_source/source = general_record?.photo_source
	if(!source)
		return FALSE
	return source.snapshot_appearance(subject)

/// Registers a record in the appropriate index lists. Call after adding to medical/security/general lists.
/datum/datacore/proc/register_record(datum/data/record/R, record_type)
	var/rname = R.fields["name"]
	var/rid = R.fields["id"]
	switch(record_type)
		if("general")
			if(rname)
				general_by_name[rname] = R
			if(rid)
				general_by_id[rid] = R
		if("medical")
			if(rname)
				medical_by_name[rname] = R
			if(rid)
				medical_by_id[rid] = R
		if("security")
			if(rname)
				security_by_name[rname] = R
			if(rid)
				security_by_id[rid] = R

/// Reindexes a record after name or id change. Call with old values before the change.
/datum/datacore/proc/reindex_record(datum/data/record/R, old_name, old_id)
	// Remove old keys
	if(old_name)
		if(general_by_name[old_name] == R)
			general_by_name -= old_name
		if(medical_by_name[old_name] == R)
			medical_by_name -= old_name
		if(security_by_name[old_name] == R)
			security_by_name -= old_name
	if(old_id)
		if(general_by_id[old_id] == R)
			general_by_id -= old_id
		if(medical_by_id[old_id] == R)
			medical_by_id -= old_id
		if(security_by_id[old_id] == R)
			security_by_id -= old_id
	// Insert new keys
	var/new_name = R.fields["name"]
	var/new_id = R.fields["id"]
	if(new_name)
		if(R in general)
			general_by_name[new_name] = R
		if(R in medical)
			medical_by_name[new_name] = R
		if(R in security)
			security_by_name[new_name] = R
	if(new_id)
		if(R in general)
			general_by_id[new_id] = R
		if(R in medical)
			medical_by_id[new_id] = R
		if(R in security)
			security_by_id[new_id] = R

/// Removes a person's records except permanent warrants. Returns the general record's rank if found.
/datum/datacore/proc/remove_records_by_name(target_name)
	var/announce_rank = null
	var/datum/data/record/gen = general_by_name[target_name]
	if(gen)
		announce_rank = gen.fields["rank"]
		if(!gen.locked_security_reason)
			qdel(gen)
	var/datum/data/record/med = medical_by_name[target_name]
	if(med)
		qdel(med)
	var/datum/data/record/sec = security_by_name[target_name]
	if(sec && !sec.locked_security_reason)
		qdel(sec)
	// Locked-записи индексируются по id, не по имени - ищем перебором.
	// Без этого GLOB.data_core.locked бесконечно копит записи ушедших в крио,
	// а каждая держит mind (скиллы, антаг-датумы, флэт-иконку).
	for(var/datum/data/record/locked_record as anything in locked.Copy())
		if(locked_record.fields["name"] == target_name)
			qdel(locked_record)
	return announce_rank

/datum/data
	var/name = "data"

/datum/data/record
	name = "record"
	var/list/fields = list()
	/// A permanent warrant protects the arrest status and its general/security records.
	var/locked_security_reason
	/// Ленивый источник фотографии, общий у general- и locked-записи; пуст у записей с консоли.
	var/datum/record_photo_source/photo_source
	var/tmp/notes_source
	var/tmp/notes_html

// Записи могут меняться и вне консоли. При повторном просмотре сверяем сам исходник.
/datum/data/record/proc/formatted_notes()
	var/notes = fields["notes"]
	if(!istext(notes) || !length(notes))
		notes_source = null
		notes_html = null
		return ""
	if(notes_source != notes)
		notes_source = notes
		notes_html = format_flavor_for_tgui(html_decode(notes))
	return notes_html

// Отдельный HTML-блок не даёт Markdown бумаги повторно разобрать текст и экранированные символы.
/datum/data/record/proc/paper_notes()
	return "\n\n<div>[formatted_notes()]</div>\n\n"

/// All gameplay status changes must preserve permanent arrest warrants.
/datum/data/record/proc/set_security_status(status)
	if(locked_security_reason && status != SEC_RECORD_STATUS_ARREST)
		return FALSE
	fields["criminal"] = status
	return TRUE

/// Off-station personnel may not have a manifest entry until a warrant is issued.
/datum/datacore/proc/issue_permanent_arrest(datum/mind/subject, crime_name, reason, issuing_authority)
	var/subject_name = subject.current?.real_name || subject.name
	var/datum/data/record/general_record = general_by_name[subject_name]
	var/datum/data/record/security_record = security_by_name[subject_name]
	if(!general_record)
		var/record_id = security_record?.fields["id"]
		if(!record_id)
			do
				record_id = num2hex(rand(1, 16777215), 6)
			while(general_by_id[record_id] || security_by_id[record_id])
		general_record = new
		general_record.fields = list(
			"id" = record_id,
			"name" = subject_name,
			"rank" = subject.assigned_role || "Неизвестно",
			"real_rank" = subject.assigned_role || "Неизвестно",
			"gender" = "Неизвестно",
			"age" = "Неизвестен",
			"species" = "Неизвестен",
			"fingerprint" = "Неизвестно",
			"p_stat" = MED_RECORD_STATUS_PH_HEALTHY,
			"m_stat" = MED_RECORD_STATUS_M_STABLE,
		)
		if(ishuman(subject.current))
			var/mob/living/carbon/human/person = subject.current
			general_record.fields["gender"] = person.gender
			general_record.fields["age"] = person.age
			general_record.fields["species"] = person.dna.species.name
			general_record.fields["fingerprint"] = md5(person.dna.uni_identity)
			general_record.photo_source = new(person, subject.assigned_role)
		general += general_record
		register_record(general_record, "general")
	if(!security_record)
		security_record = new
		security_record.fields = list(
			"id" = general_record.fields["id"],
			"name" = subject_name,
			"rank" = general_record.fields["rank"],
			"criminal" = SEC_RECORD_STATUS_NONE,
			"mi_crim" = list(),
			"ma_crim" = list(),
			"fines" = list(),
			"comments" = list(),
			"actions_logs" = list(),
			"notes" = "No notes.",
		)
		security += security_record
		register_record(security_record, "security")
	if(security_record.locked_security_reason)
		return security_record
	var/datum/data/crime/charge = createCrimeEntry(crime_name, reason, issuing_authority, STATION_TIME_TIMESTAMP("hh:mm:ss", world.time), TRUE)
	charge.permanent = TRUE
	LAZYADD(security_record.fields["ma_crim"], charge)
	set_criminal_status(null, security_record, SEC_RECORD_STATUS_ARREST, reason, issuing_authority, user_name = issuing_authority)
	security_record.locked_security_reason = reason
	general_record.locked_security_reason = reason
	return security_record

/// Единственная дверь к полям photo_front/photo_side: первое обращение снимает кадр и
/// раскладывает по обоим полям. generate = FALSE - только заглянуть, для списков в ui_data.
/datum/data/record/proc/get_record_photo(photo_field = "photo_front", generate = TRUE)
	var/obj/item/photo/existing = fields[photo_field]
	if(istype(existing))
		return existing
	// В поле бывает сырая /icon (запись с консоли, последствия ЭМИ) - её вызывающий читает сам.
	if(!generate || !photo_source || isicon(fields[photo_field]))
		return null
	var/icon/photo_icon = photo_source.get_photo_icon()
	if(!photo_icon)
		return null
	// Съёмка спит: за это окно запись могли стереть с консоли.
	if(QDELETED(src))
		return null
	// На том же сне поле мог заполнить другой читатель этой записи.
	existing = fields[photo_field]
	if(istype(existing))
		return existing
	try
		apply_record_photo_icon(photo_icon)
	catch(var/exception/photo_apply_error)
		stack_trace("get_record_photo: раскладка кадра по записи сорвалась ([photo_apply_error])")
		return null
	existing = fields[photo_field]
	return istype(existing) ? existing : null

/// base64 фотографии записи для ui_data консолей: только чтение готового. Съёмки здесь
/// нет намеренно - ui_data гоняет SStgui, усыплять его нельзя.
/datum/data/record/proc/get_record_photo_base64(photo_field = "photo_front")
	var/obj/item/photo/photo = get_record_photo(photo_field, generate = FALSE)
	if(photo)
		return photo.picture?.get_base64()
	var/existing = fields[photo_field]
	if(isicon(existing))
		return icon2base64(existing)
	return null

/// Раскладывает снятый кадр по полям general-записи: анфас - юг, профиль - запад.
/datum/data/record/proc/apply_record_photo_icon(icon/photo_icon)
	var/record_name = fields["name"] || "Unknown"
	var/datum/picture/picture_front = new
	picture_front.picture_name = record_name
	picture_front.picture_desc = "This is [record_name]."
	picture_front.picture_image = icon(photo_icon, dir = SOUTH)
	var/datum/picture/picture_side = new
	picture_side.picture_name = record_name
	picture_side.picture_desc = "This is [record_name]."
	picture_side.picture_image = icon(photo_icon, dir = WEST)
	// Чужое значение не перетираем: его мог положить upd_photo за время сна съёмки.
	if(isnull(fields["photo_front"]))
		fields["photo_front"] = new /obj/item/photo(null, picture_front)
	if(isnull(fields["photo_side"]))
		fields["photo_side"] = new /obj/item/photo(null, picture_side)

/// То же самое для locked-записи, где фото лежит сырой иконкой (голограмма ИИ).
/datum/data/record/proc/get_record_image(generate = TRUE)
	var/icon/existing = fields["image"]
	if(isicon(existing))
		return existing
	if(!generate || !photo_source || !isnull(existing))
		return null
	var/icon/photo_icon = photo_source.get_photo_icon()
	if(!photo_icon)
		return null
	if(QDELETED(src))
		return null
	existing = fields["image"]
	if(isicon(existing))
		return existing
	// Копия, а не общий cached_icon: правка на месте (Blend, Scale) видна всем читателям.
	photo_icon = icon(photo_icon)
	fields["image"] = photo_icon
	return photo_icon

/datum/data/record/Destroy()
	// Консоли кэшируют выбранную запись в active1/active2 и обнуляют их только в
	// собственном Destroy - удалённая запись иначе висит на консоли вечно.
	for(var/obj/machinery/computer/secure_data/sec_console as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/secure_data))
		if(sec_console.active1 == src)
			sec_console.active1 = null
		if(sec_console.active2 == src)
			sec_console.active2 = null
	for(var/obj/machinery/computer/med_data/med_console as anything in SSmachines.get_machines_by_type_and_subtypes(/obj/machinery/computer/med_data))
		if(med_console.active1 == src)
			med_console.active1 = null
		if(med_console.active2 == src)
			med_console.active2 = null
	// Только general-запись владеет фотографиями. Security-запись после EMP
	// может ссылаться на те же объекты и не должна удалять их из-под владельца.
	if(src in GLOB.data_core.general)
		var/obj/item/photo/photo_front = fields["photo_front"]
		if(istype(photo_front))
			qdel(photo_front)
		var/obj/item/photo/photo_side = fields["photo_side"]
		if(istype(photo_side))
			qdel(photo_side)
	var/record_name = fields["name"]
	var/record_id = fields["id"]
	if(record_name)
		if(GLOB.data_core.medical_by_name[record_name] == src)
			GLOB.data_core.medical_by_name -= record_name
		if(GLOB.data_core.security_by_name[record_name] == src)
			GLOB.data_core.security_by_name -= record_name
		if(GLOB.data_core.general_by_name[record_name] == src)
			GLOB.data_core.general_by_name -= record_name
	if(record_id)
		if(GLOB.data_core.medical_by_id[record_id] == src)
			GLOB.data_core.medical_by_id -= record_id
		if(GLOB.data_core.security_by_id[record_id] == src)
			GLOB.data_core.security_by_id -= record_id
		if(GLOB.data_core.general_by_id[record_id] == src)
			GLOB.data_core.general_by_id -= record_id
		if(GLOB.data_core.locked_by_id[record_id] == src)
			GLOB.data_core.locked_by_id -= record_id
	var/list/fines = fields["fines"]
	if(islist(fines))
		for(var/datum/data/crime/f as anything in fines)
			if(f.fine_timer_id)
				deltimer(f.fine_timer_id)
				f.fine_timer_id = null
	GLOB.data_core.medical -= src
	GLOB.data_core.security -= src
	GLOB.data_core.general -= src
	GLOB.data_core.locked -= src
	// Источник общий с парной записью: обнуляем только свою ссылку.
	photo_source = null
	. = ..()

/datum/data/crime
	/// Permanent charges cannot be removed or marked as served through record tools.
	var/permanent = FALSE
	name = "crime"
	var/crimeName = ""
	var/crimeDetails = ""
	var/author = ""
	var/time = ""
	var/dataId = 0
	// BLUEMOON ADD START - авторизация ЦК и возможность пометить правонарушение как уже обработанное
	var/centcom_enforced = FALSE // Создана ли данная запись сотрудниками ЦК
	var/penalties_incurred = FALSE // Понёс ли субъект наказание за свои преступления
	// BLUEMOON ADD END
	var/fine = 0
	var/paid = 0
	var/fine_deadline = 0
	var/fine_duration = 0
	var/fine_timer_id = null
	var/fine_issued_by = ""

/datum/data/crime/proc/alert_fine_owner(mob/sender, atom/source, target_name, message)
	message = replacetext(message, "—", "-")
	var/list/datum/computer_file/program/messenger/target_messengers = list()
	for(var/obj/item/modular_computer/pda/pda_device in GLOB.PDAs)
		if(pda_device.hidden || pda_device.toff)
			continue
		if(lowertext(trim(pda_device.saved_identification)) != lowertext(trim(target_name)))
			continue
		var/datum/computer_file/program/messenger/messenger = locate(/datum/computer_file/program/messenger) in pda_device.get_all_files()
		if(!messenger || messenger.invisible)
			continue
		target_messengers += messenger
	if(!length(target_messengers))
		for(var/datum/computer_file/program/messenger/messenger as anything in GLOB.pda_messengers_by_name)
			if(lowertext(trim(messenger.computer?.saved_identification)) != lowertext(trim(target_name)))
				continue
			if(messenger.invisible)
				continue
			target_messengers += messenger
			break
	if(!length(target_messengers))
		for(var/messenger_ref in GLOB.pda_messengers)
			var/datum/computer_file/program/messenger/messenger = GLOB.pda_messengers[messenger_ref]
			if(messenger.invisible)
				continue
			if(lowertext(trim(messenger.computer?.saved_identification)) != lowertext(trim(target_name)))
				continue
			target_messengers += messenger
			break
	if(!length(target_messengers))
		if(sender)
			to_chat(sender, span_warning("ПДА адресата [target_name] не найден - сообщение не доставлено."))
		return FALSE
	var/msg_text = message
	var/datum/signal/subspace/messaging/tablet_message/signal = new(source, list(
		"ref" = null,
		"message" = msg_text,
		"targets" = target_messengers,
		"rigged" = FALSE,
		"everyone" = FALSE,
		"photo" = null,
		"automated" = TRUE,
		"fakename" = "Служба Безопасности",
		"fakejob" = "Штрафной Сервер",
	))
	signal.data["done"] = FALSE
	signal.data["reject"] = FALSE
	signal.send_to_receivers()
	if(!signal.data["done"])
		signal.broadcast()
		signal.mark_done()
	if(sender)
		sender.log_message("(PDA: Штрафной Сервер) sent \"[message]\" to [signal.format_target()]", LOG_PDA)
	return TRUE

/datum/datacore/proc/createCrimeEntry(cname = "", cdetails = "", author = "", time = "", centcom_enforced = FALSE) // BLUEMOON EDIT - авторизация ЦК
	var/datum/data/crime/c = new /datum/data/crime
	c.crimeName = cname
	c.crimeDetails = cdetails
	c.author = author
	c.time = time
	c.dataId = ++securityCrimeCounter
	c.centcom_enforced = centcom_enforced // BLUEMOON EDIT - авторизация ЦК
	return c

/datum/datacore/proc/addMinorCrime(id = "", datum/data/crime/crime)
	for(var/datum/data/record/R in security)
		if(R.fields["id"] == id)
			var/list/crimes = R.fields["mi_crim"]
			crimes |= crime
			return

/datum/datacore/proc/removeMinorCrime(id, cDataId, centcom_authority = FALSE) // BLUEMOON EDIT - авторизация ЦК
	for(var/datum/data/record/R in security)
		if(R.fields["id"] == id)
			var/list/crimes = R.fields["mi_crim"]
			for(var/datum/data/crime/crime in crimes)
				if(crime.dataId == text2num(cDataId))
					if(crime.permanent || (crime.centcom_enforced && !centcom_authority))
						return
					crimes -= crime
					return

/datum/datacore/proc/removeMajorCrime(id, cDataId, centcom_authority = FALSE) // BLUEMOON EDIT - авторизация ЦК
	for(var/datum/data/record/R in security)
		if(R.fields["id"] == id)
			var/list/crimes = R.fields["ma_crim"]
			for(var/datum/data/crime/crime in crimes)
				if(crime.dataId == text2num(cDataId))
					if(crime.permanent || (crime.centcom_enforced && !centcom_authority))
						return
					crimes -= crime
					return

/datum/datacore/proc/addMajorCrime(id = "", datum/data/crime/crime)
	for(var/datum/data/record/R in security)
		if(R.fields["id"] == id)
			var/list/crimes = R.fields["ma_crim"]
			crimes |= crime
			return

#define FINE_MAX_AMOUNT 10000
#define FINE_PRESET_15 (15 MINUTES)
#define FINE_PRESET_20 (20 MINUTES)
#define FINE_PRESET_25 (25 MINUTES)
#define FINE_PRESET_30 (30 MINUTES)
#define FINE_PRESETS list(FINE_PRESET_15, FINE_PRESET_20, FINE_PRESET_25, FINE_PRESET_30)

/datum/datacore/proc/createFineEntry(cname = "", cdetails = "", author = "", time = "", fine_amount = 0, duration = FINE_PRESET_15)
	var/datum/data/crime/c = new /datum/data/crime
	c.crimeName = cname
	c.crimeDetails = cdetails
	c.author = author
	c.time = time
	c.dataId = ++securityCrimeCounter
	c.fine = fine_amount
	c.paid = 0
	c.fine_duration = duration
	c.fine_deadline = world.time + duration
	c.fine_issued_by = author
	return c

/datum/datacore/proc/addFine(id = "", datum/data/crime/fine_datum)
	for(var/datum/data/record/R in security)
		if(R.fields["id"] == id)
			var/list/fines = R.fields["fines"]
			if(!islist(fines))
				fines = list()
				R.fields["fines"] = fines
			fines |= fine_datum
			var/dur = fine_datum.fine_duration
			if(dur > 0)
				fine_datum.fine_timer_id = addtimer(CALLBACK(src, PROC_REF(on_fine_expire), id, fine_datum.dataId), dur, TIMER_STOPPABLE)
			return TRUE
	return FALSE

/datum/datacore/proc/removeFine(id, cDataId)
	for(var/datum/data/record/R in security)
		if(R.fields["id"] == id)
			var/list/fines = R.fields["fines"]
			if(!islist(fines))
				return FALSE
			for(var/datum/data/crime/crime in fines)
				if(crime.dataId == text2num("[cDataId]"))
					if(crime.fine_timer_id)
						deltimer(crime.fine_timer_id)
						crime.fine_timer_id = null
					fines -= crime
					qdel(crime)
					return TRUE
	return FALSE

/datum/datacore/proc/payFine(id, cDataId, amount)
	for(var/datum/data/record/R in security)
		if(R.fields["id"] == id)
			var/list/fines = R.fields["fines"]
			if(!islist(fines))
				return FALSE
			for(var/datum/data/crime/crime in fines)
				if(crime.dataId == text2num("[cDataId]"))
					if(crime.fine <= 0)
						return FALSE
					amount = clamp(amount, 1, crime.fine)
					crime.paid += amount
					crime.fine -= amount
					if(crime.fine < 0)
						crime.fine = 0
					if(crime.fine == 0)
						// полностью оплачен - снимаем таймер
						if(crime.fine_timer_id)
							deltimer(crime.fine_timer_id)
							crime.fine_timer_id = null
						crime.fine_deadline = 0
					return amount
	return FALSE

/datum/datacore/proc/getFine(id, cDataId)
	for(var/datum/data/record/R in security)
		if(R.fields["id"] == id)
			var/list/fines = R.fields["fines"]
			if(!islist(fines))
				return null
			for(var/datum/data/crime/crime in fines)
				if(crime.dataId == text2num("[cDataId]"))
					return crime
	return null

/datum/datacore/proc/on_fine_expire(id, cDataId)
	var/datum/data/crime/fine = getFine(id, cDataId)
	if(!fine)
		return
	if(fine.fine <= 0)
		return
	var/datum/data/record/R = null
	for(var/datum/data/record/S in security)
		if(S.fields["id"] == id)
			R = S
			break
	if(!R)
		return
	fine.fine_timer_id = null
	var/datum/data/crime/c303 = createCrimeEntry("303 - Неуплата установленного штрафа в срок", "Субъект не уплатил штраф \"[fine.crimeName]\" ([fine.paid]/[fine.paid + fine.fine] кр. уплачено) в установленный срок. Первоначальная статья: [fine.crimeName] - [fine.crimeDetails]. Выдавший штраф: [fine.fine_issued_by].", "Система", STATION_TIME_TIMESTAMP("hh:mm:ss", world.time))
	GLOB.data_core.addMajorCrime(id, c303)
	var/cur = R.fields["criminal"]
	if(cur != SEC_RECORD_STATUS_ARREST && cur != SEC_RECORD_STATUS_EXECUTE)
		R.fields["criminal"] = SEC_RECORD_STATUS_ARREST
		update_all_mob_security_hud()
	GLOB.data_core.append_sec_logs(id, "%%GEN_AUTH%% автоматически выдал статью 303 (неуплата штрафа \"[fine.crimeName]\" от [fine.fine_issued_by]) и установил статус *Арестовать* (просрочка [DisplayTimeText(fine.fine_duration)] )", "Система", "Автоматика штрафов")
	log_game("Fine [fine.crimeName] ([fine.dataId]) for ID [id] expired unpaid. Added 303 and set ARREST.")
	for(var/datum/mind/M as anything in SSticker.minds)
		if(M.name == R.fields["name"])
			SSdirector.bump_antag_activity(M, DIRECTOR_ACTIVITY_WANTED)
			break

// BLUEMOON ADD START - возможность пометить правонарушение как обработанное | Логи
/datum/datacore/proc/switch_incur(id, cDataId)
	for(var/datum/data/record/R in security)
		if(R.fields["id"] == id)
			var/list/crimes = R.fields["mi_crim"] + R.fields["ma_crim"]
			for(var/datum/data/crime/crime in crimes)
				if(crime.dataId == text2num(cDataId))
					if(crime.permanent)
						return
					crime.penalties_incurred = !crime.penalties_incurred
					return

/datum/datacore/proc/get_actions_logs(id)
	for(var/datum/data/record/R in security)
		if(R.fields["id"] == id)
			var/list/logs = R.fields["actions_logs"]
			return logs

/datum/datacore/proc/append_sec_logs(id, log, auth_name, auth_rank)
	var/display_name = html_encode(html_decode(auth_name))
	var/display_rank = html_encode(html_decode(auth_rank))
	for(var/datum/data/record/R in security)
		if(R.fields["id"] == id)
			var/timestamp = "\[[STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)]\]"
			var/log_text = "<b>[timestamp]</b> [log]"
			log_text = replacetext(log_text, "%%RANK%%", "<u>[display_rank]</u>")
			log_text = replacetext(log_text, "%%AUTH%%", "<u>[display_name]</u>")
			log_text = replacetext(log_text, "%%GEN_AUTH%%", "<u>[display_name] ([display_rank])</u>")
			R.fields["actions_logs"] += log_text

// отдельная запись квирков когда они реально записаны
/datum/datacore/proc/notes_traits_modify(mob/living/carbon/human/H)
	var/datum/data/record/foundrecord = GLOB.data_core.medical_by_name[H.real_name]
	if(foundrecord)
		var/traits_dat = H.get_trait_string(TRUE)
		if(!traits_dat)
			return
		else
			foundrecord.fields["notes"] += "\n информация о чертах на начало смены: [traits_dat]"
// BLUEMOON ADD END

/datum/datacore/proc/manifest()
	// Обход списка идёт по снапшоту, снятому на входе в цикл, а CHECK_TICK усыпляет
	// прок: к следующей итерации игрок мог отключиться, а его моб - уйти в qdel.
	// Поэтому валидность проверяется заново на каждой итерации, иначе рантайм на
	// N.client.prefs роняет манифест всем, кто стоит в списке дальше.
	for(var/mob/dead/new_player/N in GLOB.player_list)
		CHECK_TICK
		if(QDELETED(N) || !N.client)
			continue
		var/mob/living/character = N.new_character
		if(QDELETED(character))
			continue
		log_manifest(N.ckey, character.mind, character)
		if(ishuman(character) && N.client.prefs)
			manifest_inject(character, N.client, N.client.prefs)

/datum/datacore/proc/manifest_modify(name, assignment, real_rank, custom_job)
	if(!name || !assignment && !real_rank)
		return
	var/datum/data/record/foundrecord = GLOB.data_core.general_by_name[name]
	if(foundrecord)
		if(assignment)
			foundrecord.fields["rank"] = assignment
			foundrecord.fields["custom_job"] = custom_job
		if(real_rank)
			foundrecord.fields["real_rank"] = real_rank

GLOBAL_LIST_INIT(manifest_department_names, list(
	DEPARTMENT_COMMAND = "Командование",
	DEPARTMENT_SECURITY = "Служба Безопасности",
	DEPARTMENT_ENGINEERING = "Инженерный отдел",
	DEPARTMENT_MEDICAL = "Медицинский отдел",
	DEPARTMENT_SCIENCE = "Научный отдел",
	DEPARTMENT_SUPPLY = "Отдел снабжения",
	DEPARTMENT_SERVICE = "Отдел сервиса",
	DEPARTMENT_SILICON = "Синтетика",
	DEPARTMENT_LAW = "Юридический отдел",
	"Misc" = "Прочее",
))

/// "профессия|должность|своё название карты" -> глава ли. Свободные названия не кэшируются.
GLOBAL_LIST_EMPTY(manifest_head_cache)

/// Глава ли запись: метка главы рации с теми же аргументами, что у карты в say.dm.
/proc/is_manifest_record_head(real_rank, rank, custom_job)
	if(!rank)
		return FALSE
	var/key = "[real_rank]|[rank]|[custom_job]"
	. = GLOB.manifest_head_cache[key]
	if(!isnull(.))
		return
	. = is_radio_job_head(real_rank, rank, custom_job)
	if(SSjob.initialized && (!custom_job || GetJobName(custom_job) != "Unknown"))
		GLOB.manifest_head_cache[key] = .

// Общий порядок отделов и состав профессий для манифеста и списка готовых персонажей.
/proc/get_manifest_departments()
	return list(
		DEPARTMENT_COMMAND		= GLOB.command_positions,
		DEPARTMENT_SECURITY		= GLOB.security_positions,
		DEPARTMENT_ENGINEERING	= GLOB.engineering_positions,
		DEPARTMENT_MEDICAL		= GLOB.medical_positions,
		DEPARTMENT_SCIENCE		= GLOB.science_positions,
		DEPARTMENT_SUPPLY		= GLOB.supply_positions,
		DEPARTMENT_SERVICE		= GLOB.civilian_positions,
		DEPARTMENT_LAW			= GLOB.law_positions,
		DEPARTMENT_SILICON		= GLOB.nonhuman_positions
	)

/datum/datacore/proc/get_manifest()
	var/list/departments = get_manifest_departments()
	// Отдел -> три яруса: капитан, главы, остальные, внутри яруса порядок записей.
	var/list/tiers_by_department = list()
	for(var/datum/data/record/t in GLOB.data_core.general)
		var/rank = t.fields["rank"]
		var/department_check = GetJobName(t.fields["real_rank"])
		var/head = is_manifest_record_head(t.fields["real_rank"], rank, t.fields["custom_job"])
		var/list/entry = list(
			"name" = t.fields["name"],
			"rank" = rank,
			"head" = head,
		)
		var/tier = head ? (department_check == "Captain" ? 1 : 2) : 3
		var/list/entry_departments = list()
		for(var/department in departments)
			if(department_check in departments[department])
				entry_departments += department
		if(!length(entry_departments))
			entry_departments += "Misc"
		for(var/department in entry_departments)
			var/list/tiers = tiers_by_department[department]
			if(!tiers)
				tiers = list(list(), list(), list())
				tiers_by_department[department] = tiers
			var/list/bucket = tiers[tier]
			bucket += list(entry)
	var/list/manifest_out = list()
	for(var/department in tiers_by_department)
		var/list/tiers = tiers_by_department[department]
		manifest_out[department] = tiers[1] + tiers[2] + tiers[3]
	return manifest_out

/// Таблица списка экипажа для печати, главы со звёздочкой и жирным.
/datum/datacore/proc/get_manifest_html()
	var/list/department_names = GLOB.manifest_department_names
	var/list/manifest = get_manifest()
	var/list/dat = list("<table><tr><th>Имя</th><th>Должность</th></tr>")
	for(var/department in manifest)
		dat += "<tr><th colspan=2>[department_names[department] || department]</th></tr>"
		for(var/list/entry as anything in manifest[department])
			var/name = html_encode(entry["name"])
			var/rank = html_encode(entry["rank"])
			if(entry["head"])
				dat += "<tr><td><b>[name]</b></td><td><b>★ [rank]</b></td></tr>"
			else
				dat += "<tr><td>[name]</td><td>[rank]</td></tr>"
	dat += "</table>"
	return jointext(dat, "")

/datum/datacore/proc/manifest_inject(mob/living/carbon/human/H, client/C, datum/preferences/prefs)
	set waitfor = FALSE
	if(H.mind && (H.mind.assigned_role != H.mind.special_role)  && (H.mind.assigned_role != "Stowaway"))
		var/assignment
		var/real_rank
		if(H.mind.assigned_role)
			real_rank = H.mind.assigned_role
		else if(H.job)
			real_rank = H.job
		else
			real_rank = "Unassigned"

		// Берем название роли из карточки, с учетом наклеек и альт. названия
		var/custom_job
		if(H.wear_id)
			var/obj/item/card/id/id_card = H.wear_id.GetID()
			if(istype(id_card))
				assignment = id_card.get_assignment_name()
				custom_job = id_card.custom_job
		if(!assignment)
			// Если не удалось, пробуем получить из префов
			if(C && C.prefs && C.prefs.alt_titles_preferences[assignment])
				assignment = C.prefs.alt_titles_preferences[assignment]
			// Иначе берем стандартное название
			else
				assignment = real_rank

		var/static/record_id_num = 1001
		var/id = num2hex(record_id_num++,6)
		if(!C)
			C = H.client
		var/datum/record_photo_source/photo_source = new(H, H.mind.assigned_role, C?.prefs || prefs)

		//These records should ~really~ be merged or something
		//General Record
		var/datum/data/record/G = new()
		G.fields["id"]			= id
		G.fields["name"]		= H.real_name
		G.fields["rank"]		= assignment
		G.fields["custom_job"]	= custom_job
		G.fields["real_rank"]	= GetJobName(real_rank)
		G.fields["age"]			= H.age
		G.fields["species"]		= H.dna.species.name
		G.fields["fingerprint"]	= md5(H.dna.uni_identity)
		G.fields["p_stat"]		= MED_RECORD_STATUS_PH_HEALTHY
		G.fields["m_stat"]		= MED_RECORD_STATUS_M_STABLE
		G.fields["gender"] 		= GLOB.gender_to_string["[H.gender]"] || "Другой"
		G.photo_source			= photo_source
		general += G
		general_by_name[H.real_name] = G
		general_by_id[id] = G

		//Medical Record
		var/datum/data/record/M = new()
		M.fields["id"]			= id
		M.fields["name"]		= H.real_name
		M.fields["blood_type"]	= H.dna.blood_type
		M.fields["b_dna"]		= H.dna.unique_enzymes
		M.fields["mi_dis"]		= "Отсутствуют"
		M.fields["mi_dis_d"]	= "Незначительных ограничений не вменялось."
		M.fields["ma_dis"]		= "Отсутствуют"
		M.fields["ma_dis_d"]	= "Значительных ограничений не диагностировалось."
		M.fields["alg"]			= "Отсутствуют"
		M.fields["alg_d"]		= "Аллергии не были обнаружены на момент записи."
		M.fields["cdi"]			= "Отсутствуют"
		M.fields["cdi_d"]		= "Болезни не диагностировались на момент записи."
		M.fields["notes"]		= normalize_character_record(prefs.medical_records)
		medical += M
		medical_by_name[H.real_name] = M
		medical_by_id[id] = M

		//Security Record
		var/datum/data/record/S = new()
		S.fields["id"]			= id
		S.fields["name"]		= H.real_name
		// BLUEMOON CHANGE START - Установление статуса заключенного
		if(real_rank == "Prisoner")
			S.fields["criminal"]	= SEC_RECORD_STATUS_INCARCERATED
		else
			S.fields["criminal"]	= SEC_RECORD_STATUS_NONE
		// BLUEMOON CHANGE END
		S.fields["mi_crim"]		= list()
		S.fields["mi_crim_d"]	= list()
		S.fields["ma_crim"]		= list()
		S.fields["ma_crim_d"]	= "No major crime convictions."
		S.fields["fines"] = list() // CATCRINGE ADD - штрафы
		S.fields["notes"]		= normalize_character_record(prefs.security_records) || "No notes."
		// BLUEMOON ADD START - логи
		S.fields["actions_logs"] = list(
			"<u>[GLOB.current_date_string] | [STATION_TIME_TIMESTAMP("hh:mm:ss", world.time)] ЗАПИСЬ НАЧАТА. СУБЪЕКТ - [H.real_name] | [assignment] | [id];</u><br>"
			)
		// BLUEMOON ADD END
		LAZYINITLIST(S.fields["comments"])
		security += S
		security_by_name[H.real_name] = S
		security_by_id[id] = S
		// BLUEMOON ADD START - Установление статуса заключенного
		if(real_rank == "Prisoner")
			H.sec_hud_set_security_status()
		// BLUEMOON ADD END

		//Locked Record
		var/datum/data/record/L = new()
		L.fields["id"]			= md5("[H.real_name][H.mind.assigned_role]")	//surely this should just be id, like the others?
		L.fields["name"]		= H.real_name
		L.fields["rank"] 		= assignment
		L.fields["real_rank"]	= GetJobName(real_rank)
		L.fields["age"]			= H.age
		G.fields["gender"] 		= GLOB.gender_to_string["[H.gender]"] || "Другой"
		L.fields["blood_type"]	= H.dna.blood_type
		L.fields["b_dna"]		= H.dna.unique_enzymes
		L.fields["identity"]	= H.dna.uni_identity
		L.fields["species"]		= H.dna.species.type
		L.fields["features"]	= H.dna.features
		L.fields["mindref"]		= H.mind
		L.photo_source			= photo_source
		locked += L
		locked_by_id[L.fields["id"]] = L
	return
