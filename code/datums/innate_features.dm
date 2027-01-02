GLOBAL_LIST_INIT(innate_features, init_innate_features())

/proc/init_innate_features()
	var/list/features = list()
	for(var/datum/innate_feature/feature_type as anything in subtypesof(/datum/innate_feature))
		if(!initial(feature_type.id))
			continue
		var/datum/innate_feature/feature = new feature_type
		features[feature.id] = feature
	return features

// Общий справочник: условия одновременно используются интерфейсом и серверной проверкой.
/datum/innate_feature
	var/name = "Innate feature"
	var/desc
	var/id
	var/display_name
	var/primary = FALSE
	var/quirk_cost = 0
	var/required_taur_type
	var/list/required_bodyparts
	var/list/required_quirks
	var/list/incompatible_quirks
	var/list/incompatible_features
	var/medical_tooltip
	var/required_taur_display_name
	// Заменяемые части не могут одновременно служить местом для переносимых органов.
	var/replaces_required_bodyparts = FALSE

/datum/innate_feature/proc/requirements(datum/preferences/prefs)
	var/list/result = list()
	if(required_taur_type)
		var/datum/sprite_accessory/taur/taur = GLOB.taur_list[prefs.features["taur"]]
		var/datum/sprite_accessory/taur/required_taur = required_taur_type
		result += list(list("text" = "Тип тела: [required_taur_display_name || initial(required_taur.name)] (включая варианты)", "met" = istype(taur, required_taur_type) && !!prefs.pref_species.mutant_bodyparts["taur"]))
		result += list(list("text" = "Случайная внешность при входе отключена", "met" = !prefs.be_random_body))
	for(var/zone in required_bodyparts)
		var/list/modification = prefs.modified_limbs[zone]
		result += list(list("text" = "Естественная конечность: [ru_parse_zone(zone)]", "met" = !length(modification)))
	for(var/quirk in required_quirks)
		result += list(list("text" = "Необходим квирк: [quirk]", "met" = (quirk in prefs.all_quirks)))
	for(var/quirk in incompatible_quirks)
		result += list(list("text" = "Несовместимый квирк: [quirk]", "met" = !(quirk in prefs.all_quirks)))
	for(var/feature_id in incompatible_features)
		var/datum/innate_feature/other = GLOB.innate_features[feature_id]
		result += list(list("text" = "Несовместимая особенность: [other?.display_name]", "met" = !(feature_id in prefs.innate_features)))
	if(primary)
		var/available = TRUE
		for(var/feature_id in prefs.innate_features)
			var/datum/innate_feature/other = GLOB.innate_features[feature_id]
			if(other?.primary && other != src)
				available = FALSE
		result += list(list("text" = "Не более одной основной особенности", "met" = available))
	var/balance = prefs.quirk_balance() + ((id in prefs.innate_features) ? quirk_cost : 0)
	result += list(list("text" = "Стоимость: [quirk_cost] очк. квирков", "met" = !quirk_cost || balance >= quirk_cost))
	return result

/datum/innate_feature/proc/available(datum/preferences/prefs)
	for(var/list/requirement as anything in requirements(prefs))
		if(!requirement["met"])
			return FALSE
	return TRUE

/datum/innate_feature/proc/read_medical_scan(mob/living/carbon/human/body, datum/medical_scan/scan)
	SHOULD_NOT_SLEEP(TRUE)
	scan.add_feature(id, display_name || name, medical_tooltip)

// Меняем только записи предлагаемой схемы. Сами описания мест общие и доступны только для чтения.
// FALSE отменяет подготовку до смены вида, снятия конечностей и применения эффектов.
/datum/innate_feature/proc/modify_limb_layout(mob/living/carbon/human/body, datum/species/species, list/proposed)
	SHOULD_NOT_SLEEP(TRUE)
	return TRUE

/datum/innate_feature/proc/apply_to_human(mob/living/carbon/human/character)
	return

/datum/innate_feature/proc/remove_from_human(mob/living/carbon/human/character)
	return

/datum/innate_feature/naga_tail
	name = "Supporting tail"
	desc = "Заменяет обе ноги одним повреждаемым хвостом. Персонаж умеет передвигаться только хвостом: после переноса разума в тело с ногами сможет лишь ползать. Медик может ампутировать обе ноги нового тела и пересадить опорный хвост через пах. Обувной слот недоступен; хвост защищён от стекла и мусора, как при «Твёрдых ступнях». MOD-костюм разворачивается и включается без ботинок. Критический перелом замедляет движение, но не лишает хвост опорной функции."
	id = INNATE_NAGA_TAIL
	display_name = "Опорный хвост"
	required_taur_type = /datum/sprite_accessory/taur/naga
	required_bodyparts = list(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	replaces_required_bodyparts = TRUE
	incompatible_quirks = list(/datum/quirk/hard_soles::name)
	medical_tooltip = "У пациента отсутствуют ноги. Хирургические операции на опорном хвосте необходимо начинать в области паха. Пересадка хвоста в тело с ногами возможна после ампутации обеих ног."
	required_taur_display_name = "Змеиный хвост-туловище"

/datum/innate_feature/naga_tail/modify_limb_layout(mob/living/carbon/human/body, datum/species/species, list/proposed)
	if(!species.mutant_bodyparts["taur"])
		return TRUE
	// При загрузке настроек ДНК может быть временно пустой. До применения выбора сохраняем старую опору.
	if(!body.dna.losing_species || !HAS_TRAIT(body, TRAIT_NAGA_ANATOMY))
		var/datum/sprite_accessory/taur/taur = GLOB.taur_list[body.dna.features["taur"]]
		if(!istype(taur, required_taur_type))
			return TRUE
	var/datum/limb_slot/left = proposed[BODY_ZONE_L_LEG]
	var/datum/limb_slot/right = proposed[BODY_ZONE_R_LEG]
	if(!istype(left) || !istype(right) || left.zone != BODY_ZONE_L_LEG || right.zone != BODY_ZONE_R_LEG)
		return FALSE
	var/static/datum/limb_slot/naga_tail/tail = new
	proposed[BODY_ZONE_L_LEG] = tail
	proposed -= BODY_ZONE_R_LEG
	return TRUE

// Навык принадлежит личности; изменение анатомии тела само по себе его не переписывает.
/datum/mind/proc/set_naga_locomotion(enabled, update_mobility = TRUE)
	var/previous = HAS_TRAIT(src, TRAIT_NAGA_LOCOMOTION)
	if(enabled)
		ADD_TRAIT(src, TRAIT_NAGA_LOCOMOTION, INNATE_NAGA_TAIL)
	else
		REMOVE_TRAIT(src, TRAIT_NAGA_LOCOMOTION, INNATE_NAGA_TAIL)
	. = previous != HAS_TRAIT(src, TRAIT_NAGA_LOCOMOTION)
	if(update_mobility && isliving(current) && .)
		current?.update_mobility()

/datum/mind/proc/on_medical_scan(mob/living/carbon/human/body, datum/medical_scan/scan)
	SIGNAL_HANDLER
	if(current == body && body.mind == src && (scan.mode & MEDICAL_SCAN_HEALTH))
		scan.offer(src, PROC_REF(read_medical_scan))

/datum/mind/proc/read_medical_scan(mob/living/carbon/human/body, datum/medical_scan/scan)
	SHOULD_NOT_SLEEP(TRUE)
	if(current != body || body.mind != src)
		return
	if(HAS_TRAIT(src, TRAIT_NAGA_LOCOMOTION) && !HAS_TRAIT(body, TRAIT_NAGA_ANATOMY))
		scan.add_feature(TRAIT_NAGA_LOCOMOTION, "Хвостовая моторика", "Пациент умеет передвигаться только опорным хвостом. Ноги этого тела не дают ему возможности ходить. Для восстановления ходьбы ампутируйте обе ноги, затем пересадите опорный хвост через доступ в паху.")
	else if(HAS_TRAIT(body, TRAIT_NAGA_ANATOMY) && !HAS_TRAIT(src, TRAIT_NAGA_LOCOMOTION))
		scan.add_feature(TRAIT_NAGA_LOCOMOTION, "Ножная моторика", "Пациент умеет ходить только на ногах и не умеет пользоваться опорным хвостом этого тела. Возможно лишь ползание на руках. Для привычного передвижения требуется тело с ногами.")

/mob/living/carbon/human
	var/list/applied_innate_features

/mob/living/carbon/human/proc/sync_innate_features()
	SHOULD_CALL_PARENT(TRUE)
	if(!dna?.species || pending_limb_layout)
		return FALSE
	var/list/selected = dna.features["innate_features"]
	var/list/next_features = list()
	if(islist(selected))
		for(var/feature_id in selected)
			if(istext(feature_id) && GLOB.innate_features[feature_id])
				next_features |= feature_id
	if((length(next_features) || length(applied_innate_features)) && !dna.species.sync_limb_layout(src, dna.species, next_features))
		return FALSE
	for(var/feature_id in applied_innate_features)
		if(feature_id in next_features)
			continue
		var/datum/innate_feature/feature = GLOB.innate_features[feature_id]
		feature?.remove_from_human(src)
	applied_innate_features = next_features
	for(var/feature_id in next_features)
		var/datum/innate_feature/feature = GLOB.innate_features[feature_id]
		feature.apply_to_human(src)
	SEND_SIGNAL(src, COMSIG_HUMAN_BODY_FORM_CHANGED, TRUE)
	return TRUE

/datum/preferences
	var/list/innate_features = list()

/datum/preferences/proc/innate_features_cost()
	. = 0
	for(var/feature_id in innate_features)
		var/datum/innate_feature/feature = GLOB.innate_features[feature_id]
		if(feature)
			. += feature.quirk_cost

// Сохраняем только известные уникальные идентификаторы; недоступный выбор виден в редакторе, но не применяется.
/datum/preferences/proc/sanitize_innate_features()
	var/list/sanitized = list()
	var/has_primary = FALSE
	if(islist(innate_features))
		for(var/feature_id in innate_features)
			if(!istext(feature_id))
				continue
			var/datum/innate_feature/feature = GLOB.innate_features[feature_id]
			if(!feature || (feature.primary && has_primary))
				continue
			sanitized |= feature_id
			has_primary ||= feature.primary
	innate_features = sanitized

/datum/preferences/proc/valid_innate_features()
	var/list/selected = list()
	for(var/feature_id in innate_features)
		var/datum/innate_feature/feature = GLOB.innate_features[feature_id]
		if(feature?.available(src))
			selected += feature_id
	return selected

/datum/preferences/proc/apply_innate_features(mob/living/carbon/human/character)
	var/datum/dna/original_dna = character.dna
	var/list/previous = original_dna.features["innate_features"]
	var/list/selected = valid_innate_features()
	original_dna.features["innate_features"] = selected
	// Настройки меняют навык и тело вместе, без промежуточного падения из-за несовпадения моторики.
	var/datum/mind/person = character.mind
	var/was_trained = person && HAS_TRAIT_FROM(person, TRAIT_NAGA_LOCOMOTION, INNATE_NAGA_TAIL)
	var/motor_changed = person?.set_naga_locomotion(INNATE_NAGA_TAIL in selected, update_mobility = FALSE)
	if(!character.sync_innate_features())
		if(!QDELETED(original_dna) && original_dna.features["innate_features"] == selected)
			original_dna.features["innate_features"] = previous
		// Внешний источник может сохранять навык при смене собственного источника.
		if(!QDELETED(person))
			person.set_naga_locomotion(was_trained)
		return FALSE
	if(motor_changed && !QDELETED(character))
		character.update_mobility()
	return TRUE

/datum/character_setup/proc/build_innate_data()
	var/list/items = list()
	for(var/feature_id in GLOB.innate_features)
		var/datum/innate_feature/feature = GLOB.innate_features[feature_id]
		items += list(list(
			"id" = feature.id,
			"name" = feature.display_name,
			"desc" = feature.desc,
			"primary" = feature.primary,
			"selected" = (feature_id in prefs.innate_features),
			"available" = feature.available(prefs),
			"requirements" = feature.requirements(prefs),
		))
	return list("items" = items, "balance" = prefs.quirk_balance())

/datum/character_setup/proc/toggle_innate_feature(feature_id)
	if(!istext(feature_id))
		return
	var/datum/innate_feature/feature = GLOB.innate_features[feature_id]
	if(!feature)
		return
	if(feature_id in prefs.innate_features)
		if(prefs.quirk_balance() + feature.quirk_cost < min(0, prefs.quirk_balance()))
			return
		prefs.innate_features -= feature_id
	else if(feature.available(prefs))
		prefs.innate_features += feature_id
	preview_dirty = TRUE
