// Один запрос живёт только до конца синхронного опроса. В снимок попадают значения, без ссылок на тело.
/datum/medical_scan
	var/mob/viewer
	var/mode
	var/advanced
	var/flags = NONE
	var/list/data
	var/list/readers = list()
	var/list/diagnoses
	var/list/sections
	var/list/organ_rows
	var/list/limb_rows
	var/list/limb_names
	var/death_notice

/datum/medical_scan/Destroy()
	viewer = null
	readers = null
	data = null
	diagnoses = null
	sections = null
	organ_rows = null
	limb_rows = null
	limb_names = null
	return ..()

// Заявка принадлежит подписчику. Один физический модуль с несколькими местами не читается дважды.
/datum/medical_scan/proc/offer(datum/provider, reader)
	if(!data && readers && !QDELETED(provider) && reader)
		readers[provider] = reader

/datum/medical_scan/proc/current(mob/living/patient, list/listeners)
	if(QDELETED(src) || QDELETED(patient) || (viewer && QDELETED(viewer)))
		return FALSE
	var/current = patient.comp_lookup?[COMSIG_LIVING_MEDICAL_SCAN]
	if(length(listeners) != (islist(current) ? length(current) : !!current))
		return FALSE
	for(var/datum/listener as anything in listeners)
		if(QDELETED(listener) || !listener.signal_procs?[patient]?[COMSIG_LIVING_MEDICAL_SCAN])
			return FALSE
		if(listeners[listener] != (listener.signal_enabled ? listener.signal_procs[patient][COMSIG_LIVING_MEDICAL_SCAN] : null))
			return FALSE
	return TRUE

/datum/medical_scan/proc/collect(mob/living/patient, mob/user, requested, detailed)
	SHOULD_CALL_PARENT(TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	if(!istype(patient) || QDELETED(patient) || (user && QDELETED(user)) || mode)
		return
	if(requested != MEDICAL_SCAN_HEALTH && requested != MEDICAL_SCAN_CHEMISTRY && requested != (MEDICAL_SCAN_HEALTH | MEDICAL_SCAN_CHEMISTRY) && requested != MEDICAL_SCAN_BRIEF && requested != MEDICAL_SCAN_WOUNDS && requested != MEDICAL_SCAN_SENSOR && requested != MEDICAL_SCAN_MONITOR)
		return
	viewer = user
	mode = requested
	advanced = detailed
	var/list/subscriptions = patient.comp_lookup?[COMSIG_LIVING_MEDICAL_SCAN]
	if(!subscriptions)
		return
	var/list/listeners = islist(subscriptions) ? subscriptions.Copy() : list(subscriptions)
	// Выключение слушателя и замена его прока тоже прерывают опрос.
	for(var/datum/listener as anything in listeners)
		listeners[listener] = listener.signal_enabled ? listener.signal_procs?[patient]?[COMSIG_LIVING_MEDICAL_SCAN] : null
	flags = SEND_SIGNAL(patient, COMSIG_LIVING_MEDICAL_SCAN, src)
	if((flags & COMPONENT_SCAN_BLOCKED) || !current(patient, listeners) || !listeners[patient] || !readers[patient])
		return
	if(mode & (MEDICAL_SCAN_SENSOR | MEDICAL_SCAN_MONITOR))
		data = list()
	else
		data = list("scanTime" = STATION_TIME_TIMESTAMP("hh:mm:ss", world.time), "sections" = list(), "report" = "")
		diagnoses = list()
		sections = list()
		organ_rows = list()
		limb_rows = list()
		limb_names = list()
	if(mode & MEDICAL_SCAN_HEALTH)
		data["innateFeatures"] = list()
		data["implants"] = list()
		data["missingOrgans"] = list()
		data["quirks"] = list()
	// Сначала общие показания. Привязанные проки остальных источников дополняют независимые строки.
	call(patient, readers[patient])(patient, src)
	if(QDELETED(src) || QDELETED(patient))
		return
	for(var/datum/provider as anything in readers)
		if(provider == patient)
			continue
		if(QDELETED(provider) || !provider.signal_enabled || !listeners[provider] || provider.signal_procs?[patient]?[COMSIG_LIVING_MEDICAL_SCAN] != listeners[provider])
			return
		call(provider, readers[provider])(patient, src)
		if(QDELETED(src) || QDELETED(patient))
			return
	if(current(patient, listeners))
		if(mode & (MEDICAL_SCAN_SENSOR | MEDICAL_SCAN_MONITOR))
			return data
		return render()

/proc/request_medical_scan(mob/user, mob/living/patient, mode, advanced = FALSE)
	var/datum/medical_scan/scan = new
	. = scan.collect(patient, user, mode, advanced)
	if(!QDELETED(scan))
		qdel(scan)

/datum/medical_scan/proc/add_diagnosis(message)
	if(length(message))
		diagnoses += message

/datum/medical_scan/proc/add_section(title, message)
	if(!length(message))
		return
	var/list/lines = sections[title]
	if(!lines)
		lines = list()
		sections[title] = lines
	lines += message

/datum/medical_scan/proc/add_feature(id, title, tooltip)
	var/list/features = data["innateFeatures"]
	features += list(list("id" = id, "name" = title, "tooltip" = tooltip))

/datum/medical_scan/proc/add_missing(title, obj/item/expected, location)
	var/list/missing = data["missingOrgans"]
	missing += list(list("name" = capitalize(title), "icon" = icon2base64html(expected, sourceonly = TRUE), "location" = location))

/datum/medical_scan/proc/add_organ(datum/source, title, obj/item/icon_source, damage, diagnosis, critical = FALSE, unit = "%", location)
	if(QDELETED(source) || organ_rows[source] || !length(diagnosis))
		return
	organ_rows[source] = list(
		"name" = capitalize(title),
		"icon" = icon2base64html(icon_source, sourceonly = TRUE),
		"damage" = advanced ? damage : null,
		"damageUnit" = unit,
		"status" = diagnosis,
		"warning" = medical_scan_warning(diagnosis),
		"critical" = critical,
		"location" = location,
	)

/mob/living/proc/on_medical_scan(mob/living/patient, datum/medical_scan/scan)
	SIGNAL_HANDLER
	scan.offer(src, PROC_REF(read_medical_scan))
	if(HAS_TRAIT(src, TRAIT_UNDEAD))
		return COMPONENT_SCAN_UNSTABLE

/mob/living/proc/read_medical_scan(mob/living/patient, datum/medical_scan/scan)
	SHOULD_CALL_PARENT(TRUE)
	SHOULD_NOT_SLEEP(TRUE)
	if(scan.mode & (MEDICAL_SCAN_SENSOR | MEDICAL_SCAN_MONITOR))
		scan.data["absoluteHealth"] = health
		scan.data["state"] = stat
		if(scan.mode == MEDICAL_SCAN_MONITOR)
			scan.data["damageRatio"] = maxHealth > 0 ? (maxHealth - health) / maxHealth : null
			scan.data["flatline"] = stat == DEAD || HAS_TRAIT(src, TRAIT_FAKEDEATH)
			scan.data["breathless"] = losebreath || HAS_TRAIT(src, TRAIT_NOBREATH)
		return
	scan.data["patientRealName"] = real_name || "Неизвестный"
	if(scan.mode & MEDICAL_SCAN_CHEMISTRY)
		read_chemical_scan(scan)
	if(!(scan.mode & (MEDICAL_SCAN_HEALTH | MEDICAL_SCAN_BRIEF)))
		return
	read_scan_vitals(scan)
	if(scan.mode & MEDICAL_SCAN_HEALTH)
		read_scan_diagnosis(scan)
		read_scan_quirks(scan)
		read_scan_surgeries(scan)
		read_scan_infections(scan)

/mob/living/proc/read_scan_vitals(datum/medical_scan/scan)
	var/oxy_loss = round(getOxyLoss(), 0.001)
	var/tox_loss = round(getToxLoss(), 0.001)
	var/fire_loss = round(getFireLoss(), 0.001)
	var/brute_loss = round(getBruteLoss(), 0.001)

	var/masked = HAS_TRAIT(src, TRAIT_FAKEDEATH) && !scan.advanced
	var/unstable = scan.flags & COMPONENT_SCAN_UNSTABLE
	if(masked)
		if(unstable)
			oxy_loss = (rand(0, 100) - (tox_loss + fire_loss + brute_loss))
			tox_loss = (rand(0, 100) - (oxy_loss + fire_loss + brute_loss))
			fire_loss = (rand(0, 100) - (oxy_loss + tox_loss + brute_loss))
			brute_loss = (rand(0, 100) - (oxy_loss + tox_loss + fire_loss))
		else
			oxy_loss = max(rand(1, 40), oxy_loss, (300 - (tox_loss + fire_loss + brute_loss))) // Маскировка смерти увеличивает измеренное кислородное голодание.
	var/list/data = scan.data
	data["health"] = (stat == DEAD || masked || !maxHealth) ? null : round(health / maxHealth * 100, 0.001)
	data["dead"] = stat == DEAD || (masked && !unstable)
	data["unknown"] = (masked && unstable) || !maxHealth
	data["robotic"] = HAS_TRAIT(src, TRAIT_ROBOTIC_ORGANISM)
	data["temperatureC"] = round(bodytemperature - T0C, 0.001)
	data["temperatureF"] = round(bodytemperature * 1.8 - 459.67, 0.001)
	data["damageLevels"] = list("oxy" = oxy_loss, "tox" = tox_loss, "burn" = fire_loss, "brute" = brute_loss)
	if(scan.mode & MEDICAL_SCAN_BRIEF)
		data["radiation"] = radiation
		return
	if(!tod || (stat != DEAD && !masked))
		return
	var/msg = ""
	// Точное время добавляется только на бумагу, прошедшее время доступно во всех форматах.
	scan.data["deathReport"] = "[span_info("Время смерти:")] [tod]"
	if(unstable)
		var/zdelta = round(rand(-world.time, world.time) - timeofdeath)
		msg += span_danger("Обнаружена аномалия, неточные данные. Субъект умер [DisplayTimeText(zdelta)] назад, дефибрилляция ещё возможна!") + "\n"
	else
		var/tdelta = round(world.time - timeofdeath)
		msg += span_danger("Субъект умер [DisplayTimeText(tdelta)] назад.")
		if(tdelta < (DEFIB_TIME_LIMIT * 10))
			if(scan.flags & COMPONENT_SCAN_HEART_FAILURE)
				msg += " " + span_danger("Требуется вмешательство в сердце для дефибрилляции.")
			else
				msg += " " + span_danger("Дефибрилляция ещё возможна!")
			if(scan.advanced)
				if(get_ghost() || key || client)
					msg += span_danger(" Вмешательство рекомендовано.") + "\n"
				else
					msg += "\n"

	scan.death_notice = msg

/mob/living/proc/read_scan_diagnosis(datum/medical_scan/scan)
	var/list/levels = scan.data["damageLevels"]
	var/brute_loss = levels["brute"]
	var/fire_loss = levels["burn"]
	var/oxy_loss = levels["oxy"]
	var/tox_loss = levels["tox"]
	if(brute_loss > 10)
		scan.add_diagnosis(span_alert("Травмы: [brute_loss > 50 ? "серьёзные" : "незначительные"]"))
	if(fire_loss > 10)
		scan.add_diagnosis(span_alert("Ожоги: [fire_loss > 50 ? "серьёзные" : "незначительные"]"))
	if(oxy_loss > 10)
		scan.add_diagnosis(span_alert("Кислородное голодание: [oxy_loss > 50 ? "серьёзное" : "незначительное"]"))
	if(tox_loss > 10)
		scan.add_diagnosis(span_alert("[scan.data["robotic"] ? "Повреждение системы" : "Отравление"]: [tox_loss > 50 ? "серьёзное" : "незначительное"]"))
	var/stamina_loss = getStaminaLoss()
	if(stamina_loss)
		scan.add_diagnosis(span_alert("Усталость[scan.advanced ? ": [round(stamina_loss, 0.001)]%" : " обнаружена"]"))
	var/clone_loss = getCloneLoss()
	if(clone_loss)
		scan.add_diagnosis(span_alert("Повреждения ДНК: [clone_loss > 30 ? "серьёзные" : "незначительные"][scan.advanced ? " ([round(clone_loss, 0.001)])" : ""]"))
	if(radiation)
		var/radiation_message = "Облучение: [round(radiation, 0.001)] rad[radiation > RAD_MOB_SAFE ? ", опасно!" : ""]"
		scan.add_diagnosis(radiation > RAD_MOB_SAFE ? span_alert(radiation_message) : span_info(radiation_message))
	if(HAS_TRAIT_FROM(src, TRAIT_NANITES_IMMUNITY, NANITES_IMMUNITY_FROM_REAGENT))
		scan.add_diagnosis(span_info("<b>Обнаружено действие Nanite Protector.</b>"))

/mob/living/proc/read_scan_quirks(datum/medical_scan/scan)
	// Сохраняем фильтр медицинского сканера. Внутри каждой группы сортируем особенности по названию.
	var/list/negative_quirks = list()
	var/list/positive_quirks = list()
	var/list/neutral_quirks = list()
	for(var/datum/quirk/quirk as anything in roundstart_quirks)
		if(quirk.flavor_quirk)
			continue
		if(quirk.value < 0)
			negative_quirks += quirk
		else if(quirk.value > 0)
			positive_quirks += quirk
		else
			neutral_quirks += quirk
	var/list/quirks = scan.data["quirks"]
	for(var/list/quirk_group as anything in list(negative_quirks, positive_quirks, neutral_quirks))
		for(var/datum/quirk/quirk as anything in sort_list(quirk_group, GLOBAL_PROC_REF(cmp_quirk_asc)))
			quirks += list(list("name" = quirk.name, "value" = quirk.value))

/mob/living/proc/read_scan_surgeries(datum/medical_scan/scan)
	var/msg = ""
	if(sterilize_power)
		msg += span_nicegreen("Ткани пациента продезинфицированы. Шанс успеха операции повышен на [round(sterilize_power, 0.001)] %.") + span_info(" Эффект продлится ещё [DisplayTimeText(_sterilize_expire - world.time)].\n")
	for(var/datum/surgery/procedure as anything in surgeries)
		if(QDELETED(procedure) || !procedure.has_current_target())
			continue
		var/datum/surgery_step/step = procedure.get_surgery_step()
		if(!step)
			continue
		var/chance = step.get_chance(src, scan.viewer, scan.viewer?.get_inactive_held_item(), procedure, TRUE)
		qdel(step)
		msg += span_danger("Начата операция на [procedure.operated_bodypart?.ru_name_v || ru_parse_zone(procedure.location)], шанс на успех в текущих условиях: [round(clamp(chance, 0, 100), 0.001)] %\n")
	scan.add_section("Операции", msg)

/mob/living/proc/read_scan_infections(datum/medical_scan/scan)
	var/msg = ""
	for(var/datum/disease/D as anything in diseases)
		if(!(D.visibility_flags & HIDDEN_SCANNER))
			msg += span_alert("<b>Внимание: обнаружена инфекция - [html_encode(D.form)]</b>\nНаименование: [html_encode(D.name)].\nТип: [html_encode(D.spread_text)].\nСтадия: [D.stage]/[D.max_stages].\nВозможное лечение: [html_encode(D.cure_text)]") + "\n"

	scan.add_section("Инфекции", msg)

/mob/living/proc/read_chemical_scan(datum/medical_scan/scan)
	var/list/visible = list()
	scan.data["reagents"] = visible
	var/list/addictions = list()
	scan.data["addictions"] = addictions
	var/msg = ""
	for(var/datum/reagent/reagent as anything in reagents?.reagent_list)
		if(reagent.chemical_flags & REAGENT_INVISIBLE)
			continue
		var/invalid = is_reagent_processing_invalid(reagent, src)
		visible += list(list("name" = reagent.name, "volume" = round(reagent.volume, 0.001), "overdosed" = reagent.overdosed, "inactive" = invalid))
		var/reagent_text = "[round(reagent.volume, 0.001)] u [html_encode(reagent.name)]"
		msg += "[span_notice(reagent_text)][reagent.overdosed ? " — [span_bolddanger("ПЕРЕДОЗИРОВКА")]" : ""]<br>"
	if(!length(visible))
		msg = span_notice("В организме не обнаружены реагенты.")
	msg += "<br>"
	var/addiction_text = ""
	for(var/datum/reagent/reagent as anything in reagents?.addiction_list)
		addictions += reagent.name
		addiction_text += "[length(addiction_text) ? ", " : ""][html_encode(reagent.name)]"
	if(length(addictions))
		msg += span_danger("Зависимости: [addiction_text].")
	else
		msg += span_notice("Химические зависимости не обнаружены.")
	scan.add_section("Реагенты в организме", msg)
	msg = ""
	var/datum/reagent/impure/fermiTox/isomers = reagents?.has_reagent(/datum/reagent/impure/fermiTox)
	if(istype(isomers))
		switch(isomers.volume)
			if(5 to 10)
				msg = span_notice("Обнаружено незначительное количество токсичных изомеров.")
			if(10 to 25)
				msg = span_danger("Обнаружены токсичные изомеры.")
			if(25 to 50)
				msg = span_danger("Обнаружено повышенное количество токсичных изомеров.")
			if(50 to 95)
				msg = span_danger("Обнаружено очень много токсичных изомеров.")
			if(95 to INFINITY)
				msg = span_danger("Обнаружено крайне опасное количество токсичных изомеров.")
	scan.add_section("Дополнительная диагностика", msg)
