#define SURGERY_VOLUNTARY_SLEEP_DURATION (6 SECONDS)

// Дополнительная зона того же места не создаёт вторую операцию.
/proc/get_surgery_zone(mob/living/patient, zone)
	if(iscarbon(patient))
		var/mob/living/carbon/body = patient
		return body.limb_aliases?[zone] || zone
	return zone

// Снимок действует до закрытия меню. Пустое место и доступ без конечности тоже привязаны к пациенту.
/datum/surgery_site
	var/datum/weakref/patient_ref
	var/access_zone
	var/limb_id
	var/obj/item/bodypart/part
	var/obj/item/organ_item
	var/datum/wound/wound
	var/obj/item/intervention_target

/datum/surgery_site/New(datum/surgery/procedure, mob/living/patient, zone, selected_id)
	..()
	patient_ref = WEAKREF(patient)
	access_zone = get_surgery_zone(patient, zone)
	intervention_target = procedure.get_intervention_target(patient)
	if(!iscarbon(patient))
		return
	var/mob/living/carbon/body = patient
	limb_id = procedure.resolve_limb_id(body, access_zone, selected_id)
	part = body.limbs_by_id?[limb_id]
	if(procedure.target_organ_slot)
		organ_item = body.get_anatomy_item(procedure.target_organ_slot)
	if(procedure.targetable_wound)
		wound = part?.get_wound_type(procedure.targetable_wound)

/datum/surgery_site/Destroy()
	patient_ref = null
	part = null
	organ_item = null
	wound = null
	intervention_target = null
	return ..()

/datum/surgery_site/proc/matches(datum/surgery/procedure, mob/living/patient, zone)
	if(QDELETED(procedure) || QDELETED(patient) || patient_ref?.resolve() != patient || access_zone != get_surgery_zone(patient, zone))
		return FALSE
	if(!procedure.can_operate_at(patient, access_zone) || !is_type_in_list(patient, procedure.target_mobtypes))
		return FALSE
	if(procedure.get_intervention_target(patient) != intervention_target || (intervention_target && QDELETED(intervention_target)))
		return FALSE
	if(!iscarbon(patient))
		return !limb_id && !procedure.target_organ_slot
	var/mob/living/carbon/body = patient
	if(!limb_id || procedure.resolve_limb_id(body, access_zone, limb_id) != limb_id || body.limbs_by_id?[limb_id] != part)
		return FALSE
	if(!procedure.accepts_bodypart(part) || (part && (part.owner != body || part.detaching)))
		return FALSE
	if(procedure.target_organ_slot && (QDELETED(organ_item) || body.get_anatomy_item(procedure.target_organ_slot) != organ_item))
		return FALSE
	if(procedure.targetable_wound && (QDELETED(wound) || part?.get_wound_type(procedure.targetable_wound) != wound))
		return FALSE
	return TRUE

/datum/surgery_site/proc/available(datum/surgery/procedure, mob/living/patient, zone, mob/user, obj/item/tool)
	SHOULD_CALL_PARENT(TRUE)
	if(QDELETED(user) || !matches(procedure, patient, zone) || (procedure.lying_required && !patient.lying))
		return FALSE
	if(!procedure.can_start(user, patient, tool, limb_id) || QDELETED(user) || (tool && QDELETED(tool)) || !matches(procedure, patient, zone))
		return FALSE
	var/response = SEND_SIGNAL(patient, COMSIG_MOB_CHECK_SURGERY, procedure, user, tool, zone, limb_id, part)
	return !(response & COMPONENT_CANCEL_SURGERY) && !QDELETED(user) && (!tool || !QDELETED(tool)) \
		&& matches(procedure, patient, zone) && (!procedure.lying_required || patient.lying)

// Общие образцы принадлежат реестру. Вызывающий код владеет только запрошенными снимками.
/proc/get_available_surgeries(obj/item/tool, mob/living/patient, mob/user, selected_zone, limb_id, list/sites)
	. = list()
	selected_zone = get_surgery_zone(patient, selected_zone)
	for(var/datum/surgery/procedure as anything in GLOB.surgeries_list)
		if(QDELETED(patient) || QDELETED(user) || (tool && QDELETED(tool)))
			break
		if(!procedure.can_operate_at(patient, selected_zone) || !is_type_in_list(patient, procedure.target_mobtypes))
			continue
		var/datum/surgery_site/site = new(procedure, patient, selected_zone, limb_id)
		if(site.available(procedure, patient, selected_zone, user, tool))
			.[procedure.name] = procedure
			if(sites)
				sites[procedure] = site
				continue
		qdel(site)

// При повторной проверке содержимое сумки должно остаться единственным выбранным предметом.
/proc/surgical_item_matches(obj/item/tool, obj/item/selected)
	if(QDELETED(tool) || QDELETED(selected))
		return FALSE
	return tool == selected || (istype(tool, /obj/item/organ_storage) && length(tool.contents) == 1 && tool.contents[1] == selected && selected.loc == tool)

/proc/surgery_access_valid(mob/user, mob/living/patient, obj/item/tool, zone)
	return !QDELETED(user) && !QDELETED(patient) && (!tool || !QDELETED(tool)) && user.Adjacent(patient) \
		&& !user.incapacitated() && user.get_active_held_item() == tool && get_surgery_zone(patient, user.zone_selected) == zone

// Нумерация различает одноимённые части и свободные места, не раскрывая служебные ключи схемы.
/proc/surgery_limb_choices(mob/living/carbon/body, zone)
	. = list()
	var/part_zone = get_surgery_zone(body, check_zone(zone))
	for(var/id in body.limb_slots)
		var/datum/limb_slot/place = body.limb_slots[id]
		if(place.zone != part_zone)
			continue
		var/obj/item/bodypart/part = body.limbs_by_id[id]
		var/title = part?.ru_name || initial(place.part_type.ru_name) || ru_parse_zone(part_zone)
		.["[length(.) + 1]. [title][part ? "" : " (отсутствует)"]"] = id

/proc/continue_surgery(mob/living/patient, mob/user, intent)
	var/zone = get_surgery_zone(patient, user.zone_selected)
	var/datum/surgery/selected
	var/list/candidates
	for(var/datum/surgery/operation as anything in patient.surgeries)
		if(operation.location != zone)
			continue
		if(!selected)
			selected = operation
			continue
		if(!candidates)
			candidates = list(selected)
		candidates += operation
	if(!selected)
		return FALSE
	if(candidates)
		var/obj/item/tool = user.get_active_held_item()
		var/list/choices = list()
		var/list/parts = surgery_limb_choices(patient, zone)
		for(var/label in parts)
			for(var/datum/surgery/operation as anything in candidates)
				if(operation.operated_limb_id == parts[label])
					choices["[label] — [operation.name]"] = operation
		var/choice = tgui_input_list(user, "Какую операцию продолжить?", "Хирургия", choices)
		selected = choices[choice]
		if(QDELETED(selected) || !surgery_access_valid(user, patient, tool, zone) || !(selected in patient.surgeries) || (selected.lying_required && !patient.lying))
			return TRUE
		selected.next_step(user, intent)
		return TRUE
	return selected.next_step(user, intent)

/proc/attempt_initiate_surgery(obj/item/I, mob/living/M, mob/user)
	if(!istype(M) || QDELETED(M) || QDELETED(user) || QDELETED(I))
		return FALSE
	var/selected_zone = get_surgery_zone(M, user.zone_selected)
	var/selected_id
	var/multiple_parts = FALSE
	if(iscarbon(M))
		var/mob/living/carbon/body = M
		var/list/parts = surgery_limb_choices(body, selected_zone)
		if(length(parts) > 1)
			multiple_parts = TRUE
			. = TRUE
			var/list/originals = body.limbs_by_id.Copy()
			var/choice = tgui_input_list(user, "Выберите место операции", "Хирургия", parts)
			selected_id = parts[choice]
			if(!selected_id || !surgery_access_valid(user, M, I, selected_zone) || !body.limb_slots?[selected_id] || originals[selected_id] != body.limbs_by_id[selected_id])
				return TRUE
		else if(length(parts))
			selected_id = parts[parts[1]]
	var/datum/surgery/current_surgery
	for(var/datum/surgery/operation as anything in M.surgeries)
		if(operation.location == selected_zone && (!multiple_parts || operation.operated_limb_id == selected_id))
			current_surgery = operation
			break
	if(!current_surgery)
		if(HAS_TRAIT(M, TRAIT_NAGA_ANATOMY) && (user.zone_selected == BODY_ZONE_L_LEG || user.zone_selected == BODY_ZONE_R_LEG))
			to_chat(user, span_warning("У [M] нет ног. Для удаления или пришивания опорного хвоста выберите пах на кукле прицеливания."))
			. = TRUE
		var/list/sites = list()
		var/list/available_surgeries = get_available_surgeries(I, M, user, selected_zone, selected_id, sites)
		if(!length(available_surgeries) || QDELETED(user) || QDELETED(M) || QDELETED(I))
			QDEL_LIST_ASSOC_VAL(sites)
			return . || QDELETED(user) || QDELETED(M) || QDELETED(I)
		var/choice = select_surgery(user, M, I, selected_zone, available_surgeries)
		var/datum/surgery/prototype = available_surgeries[choice]
		var/datum/surgery_site/site = sites[prototype]
		var/datum/surgery/procedure
		if(site)
			procedure = site.start(prototype, M, selected_zone, user, I)
		QDEL_LIST_ASSOC_VAL(sites)
		if(QDELETED(procedure) || QDELETED(user) || QDELETED(M))
			return TRUE
		user.visible_message("[user] накрывает [M] хирургической тканью.", \
			span_notice("Вы готовите [M] к операции «[procedure.name]»."))
		// BLUEMOON ADD START
		// Сокращаем только добровольный сон. Обрезание наркоза до шести секунд
		// может разбудить пациента до следующего вдоха: обычно между ними восемь секунд.
		if(M.voluntary_sleep_until > world.time && M.AmountSleeping() > SURGERY_VOLUNTARY_SLEEP_DURATION)
			M.SetSleeping(SURGERY_VOLUNTARY_SLEEP_DURATION)
			M.voluntary_sleep_until = world.time + SURGERY_VOLUNTARY_SLEEP_DURATION
		if(!HAS_TRAIT(M, CAN_BE_OPERATED_WITHOUT_PAIN) && !isbloodfledge(M))
			if(procedure.special_surgery_traits.len) // подсказка хирургу при начале процедуры
				if(OPERATION_NEED_FULL_ANESTHETIC in procedure.special_surgery_traits)
					to_chat(user, span_danger("Эта операция требует, чтобы пациент был без сознания для снижения риска провала. Обезболивающее поможет смягчить эффект."))
				if(OPERATION_MUST_BE_PERFORMED_AWAKE in procedure.special_surgery_traits)
					to_chat(user, span_boldwarning("Эта операция требует, чтобы пациент обязательно находился в сознании для снижения шанса провала. Также, рекомендуется обезболивающее."))
			else
				to_chat(user, span_notice("Для этой операции достаточно дать пациенту обезболивающее. Например, распылить сильный алкоголь, морфий или дать \"мазь шахтёра\"."))
		else
			to_chat(user, span_notice("Этой расе не обязательно находиться без сознания или принимать обезболивающее для операции."))
		if(M.mob_weight > MOB_WEIGHT_HEAVY)
			to_chat(user, span_notice("Огромный вес пациент позволяет относительно удобно оперировать его без операционного стола или иных приспособлений. Они НЕ повысят шанс операции."))
		// BLUEMOON ADD END

		log_combat(user, M, "operated on", null, "(OPERATION TYPE: [procedure.name]) (TARGET AREA: [selected_zone])")

	else if(!current_surgery.step_in_progress)
		attempt_cancel_surgery(current_surgery, I, M, user)

	return TRUE

/datum/surgery_site/proc/start(datum/surgery/prototype, mob/living/patient, zone, mob/user, obj/item/tool)
	if(!surgery_access_valid(user, patient, tool, zone) || !available(prototype, patient, zone, user, tool) || !surgery_access_valid(user, patient, tool, zone))
		return null
	for(var/datum/surgery/other as anything in patient.surgeries)
		if(other.location == zone && other.operated_limb_id == limb_id)
			return null
		if(other.operated_bodypart == part && istype(part, /obj/item/bodypart/l_leg/naga_tail))
			return null
	if(!prototype.ignore_clothes && !get_location_accessible(patient, zone, part))
		patient.balloon_alert(user, "Одежда мешает!")
		return null
	return new prototype.type(patient, zone, part, limb_id, src, user, tool)

/proc/select_surgery(mob/user, mob/living/M, obj/item/I, selected_zone, list/available_surgeries)
	var/P
	if(user?.client?.prefs?.surgical_disable_radial)
		P = tgui_input_list(user, "Выберите операцию", "Хирургия", available_surgeries)
	else
		var/list/choices = list()
		if(LAZYLEN(available_surgeries) > 8)
			// Sorted operations to healing and improving
			var/static/list/options = list(
			"Лечение" = list("icon" = 'modular_citadel/icons/mob/citadel_refs/borg HUDs.dmi', "state" = "medihound"),
			"Остальное" = list("icon" = 'modular_citadel/icons/mob/citadel_refs/borg HUDs.dmi', "state" = "science")
			)

			for(var/text in options)
				var/info = options[text]
				var/mutable_appearance/app = new /mutable_appearance()
				app.icon = info["icon"]
				app.icon_state = info["state"]
				app.name = text
				choices[text] = app

			P = show_radial_menu(user, get_turf(M), choices, require_near = TRUE, radius = 20)
			if(!P || !surgery_access_valid(user, M, I, selected_zone))
				return

		// get mutable_appearance for available_surgeries
		choices = list()
		var/list/order = list() // names
		var/list/prios = list() // priorities
		for(var/S_name in available_surgeries)
			var/datum/surgery/S = available_surgeries[S_name]
			if(!isnull(P) && (P == "Лечение") != S.is_healing) // for understanding: if(P == "Лечение" && !S.is_healing || P != "Лечение" && S.is_healing)
				continue
			var/mutable_appearance/app = new /mutable_appearance()
			app.icon = S.icon
			app.icon_state = S.icon_state
			app.name = S.name
			choices[S_name] = app

			// prioritization of lists
			var/p = S.radial_priority
			var/i = 1
			while (i <= prios.len && prios[i] <= p)
				i++
			prios.Insert(i, p)
			order.Insert(i, S_name)

		// reassembling list
		var/list/sorted = list()
		for (var/i = 1 to order.len)
			var/key = order[i]
			sorted[key] = choices[key]
		choices = sorted

		var/radial_radius = 27 + clamp(choices.len - 5, 0, 3) * 3 // 6 = 30, 7 = 33, 8+ = 36

		P = show_radial_menu(user, M, choices, require_near = TRUE, radius = radial_radius, tooltips = TRUE)
	return P

/proc/attempt_cancel_surgery(datum/surgery/S, obj/item/I, mob/living/M, mob/user)
	var/selected_zone = user.zone_selected
	if(S.status == 1)
		M.surgeries -= S
		user.visible_message("[user] removes [I] from [M]'s [parse_zone(selected_zone)].", \
			"<span class='notice'>You remove [I] from [M]'s [parse_zone(selected_zone)].</span>")
		qdel(S)
	else if(S.can_cancel)
		var/required_tool_type = TOOL_CAUTERY
		var/obj/item/close_tool = user.get_inactive_held_item()
		var/is_robotic = (S.requires_bodypart_type == BODYPART_ROBOTIC || S.requires_bodypart_type == BODYPART_HYBRID)
		if(is_robotic)
			required_tool_type = TOOL_SCREWDRIVER
		if(iscyborg(user))
			close_tool = locate(/obj/item/cautery) in user.held_items
			if(!close_tool)
				to_chat(user, "<span class='warning'>You need to equip a cautery in an inactive slot to stop [M]'s surgery!</span>")
				return
		else if(!close_tool || close_tool.tool_behaviour != required_tool_type)
			to_chat(user, "<span class='warning'>You need to hold a [is_robotic ? "screwdriver" : "cautery"] in your inactive hand to stop [M]'s surgery!</span>")
			return
		M.surgeries -= S
		user.visible_message("<span class='notice'>[user] closes [M]'s [parse_zone(selected_zone)] with [close_tool] and removes [I].</span>", \
			"<span class='notice'>You close [M]'s [parse_zone(selected_zone)] with [close_tool] and remove [I].</span>")
		qdel(S)

/proc/get_location_modifier(mob/M)
	var/turf/T = get_turf(M)
	if(locate(/obj/structure/table/optable, T))
		return TRUE
	else if(locate(/obj/structure/table, T))
		return 0.8
	else if(locate(/obj/structure/bed, T))
		return 0.7
	else
		return 0.5


/proc/get_location_accessible(mob/M, location, obj/item/bodypart/selected_part)
	var/covered_locations = 0	//based on body_parts_covered
	var/face_covered = 0	//based on flags_inv
	var/eyesmouth_covered = 0	//based on flags_cover
	var/required_coverage = NONE
	if(iscarbon(M))
		var/mob/living/carbon/C = M
		if(HAS_TRAIT(C, TRAIT_NAGA_ANATOMY) && (location == BODY_ZONE_PRECISE_GROIN || location == BODY_ZONE_L_LEG || location == BODY_ZONE_R_LEG))
			required_coverage = NAGA_TAIL_COVERAGE
			location = BODY_ZONE_CHEST
		if(location == BODY_ZONE_L_LEG || location == BODY_ZONE_R_LEG)
			var/obj/item/bodypart/limb = selected_part || C.get_bodypart(location)
			if(limb)
				location = limb.get_clothing_zone()
		for(var/obj/item/clothing/I in list(C.back, C.wear_mask, C.head))
			covered_locations |= I.body_parts_covered
			face_covered |= I.flags_inv
			eyesmouth_covered |= I.flags_cover
		if(ishuman(C))
			var/mob/living/carbon/human/H = C
			// Нижнее бельё, майка, носки и часы не мешают хирургическому доступу.
			for(var/obj/item/I in list(H.wear_suit, H.w_uniform, H.shoes, H.belt, H.gloves, H.glasses, H.ears, H.ears_extra))
				covered_locations |= I.body_parts_covered
				face_covered |= I.flags_inv
				eyesmouth_covered |= I.flags_cover

	if(covered_locations & required_coverage)
		return FALSE
	switch(location)
		if(BODY_ZONE_HEAD)
			if(covered_locations & HEAD)
				return FALSE
		if(BODY_ZONE_PRECISE_EYES)
			if(covered_locations & HEAD || face_covered & HIDEEYES || eyesmouth_covered & GLASSESCOVERSEYES)
				return FALSE
		if(BODY_ZONE_PRECISE_MOUTH)
			if(covered_locations & HEAD || face_covered & HIDEFACE || eyesmouth_covered & MASKCOVERSMOUTH || eyesmouth_covered & HEADCOVERSMOUTH)
				return FALSE
		if(BODY_ZONE_CHEST)
			if(covered_locations & CHEST)
				return FALSE
		if(BODY_ZONE_PRECISE_GROIN)
			if(covered_locations & GROIN)
				return FALSE
		if(BODY_ZONE_L_ARM)
			if(covered_locations & ARM_LEFT)
				return FALSE
		if(BODY_ZONE_R_ARM)
			if(covered_locations & ARM_RIGHT)
				return FALSE
		if(BODY_ZONE_L_LEG)
			if(covered_locations & LEG_LEFT)
				return FALSE
		if(BODY_ZONE_R_LEG)
			if(covered_locations & LEG_RIGHT)
				return FALSE
		if(BODY_ZONE_PRECISE_L_HAND)
			if(covered_locations & HAND_LEFT)
				return FALSE
		if(BODY_ZONE_PRECISE_R_HAND)
			if(covered_locations & HAND_RIGHT)
				return FALSE
		if(BODY_ZONE_PRECISE_L_FOOT)
			if(covered_locations & FOOT_LEFT)
				return FALSE
		if(BODY_ZONE_PRECISE_R_FOOT)
			if(covered_locations & FOOT_RIGHT)
				return FALSE

	return TRUE

#undef SURGERY_VOLUNTARY_SLEEP_DURATION
