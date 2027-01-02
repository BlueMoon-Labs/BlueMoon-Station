// Описания сокетов разделяются между неизменяемыми схемами и не хранят состояние тела.
/datum/organ_socket
	var/obj/item/item_type
	var/list/accepted_types
	var/display_name
	var/regenerates = TRUE
	var/component_type

/datum/organ_socket/New(obj/item/item_type, regenerates, list/accepted_types, display_name)
	if(!isnull(item_type))
		src.item_type = item_type
	if(!isnull(regenerates))
		src.regenerates = regenerates
	if(!isnull(accepted_types))
		src.accepted_types = accepted_types.Copy()
	if(!isnull(display_name))
		src.display_name = display_name
	if(src.item_type && !ispath(src.item_type, /obj/item))
		CRASH("Сокет [type] требует путь штатного предмета, получено [src.item_type].")
	for(var/allowed_type in src.accepted_types)
		if(!ispath(allowed_type, /obj/item))
			CRASH("Сокет [type] содержит недопустимый тип [allowed_type].")
	return ..()

/datum/organ_socket/proc/accepts(obj/item/item)
	return !QDELETED(item) && accepts_type(item.type)

/datum/organ_socket/proc/accepts_type(candidate_type)
	if(!ispath(candidate_type, /obj/item))
		return FALSE
	if(isnull(accepted_types))
		return item_type && ispath(candidate_type, item_type)
	for(var/allowed_type in accepted_types)
		if(ispath(candidate_type, allowed_type))
			return TRUE
	return FALSE

/datum/organ_socket/proc/create_item(mob/living/carbon/body, candidate_type = item_type)
	return candidate_type && accepts_type(candidate_type) ? new candidate_type(body) : null

/datum/organ_socket/proc/replace_starting_item(mob/living/carbon/body, slot, candidate_type, list/issued_items)
	return FALSE

// Физическая совместимость и допуск стартовой детали проверяются одним владельцем.
/datum/organ_socket/proc/allows_starting_type(candidate_type)
	return accepts_type(candidate_type)

/datum/organ_socket/organ

/datum/organ_socket/organ/New(obj/item/item_type, regenerates, list/accepted_types, display_name)
	. = ..()
	if(!ispath(src.item_type, /obj/item/organ))
		CRASH("Органный сокет [type] требует путь органа, получено [src.item_type].")

// Описывает только место для съёмного модуля. У сокета нет штатного предмета для выдачи или регенерации.
/datum/organ_socket/optional
	regenerates = FALSE

/datum/organ_socket/consciousness
	regenerates = FALSE

/datum/organ_socket/consciousness/posibrain
	item_type = /obj/item/mmi/posibrain
	accepted_types = list(/obj/item/mmi)
	display_name = IPC_POSIBRAIN_NAME

// Второй аргумент конструктора запрещает объявление свободной роли при создании носителя в теле.
/datum/organ_socket/consciousness/create_item(mob/living/carbon/body, candidate_type = item_type)
	return candidate_type && accepts_type(candidate_type) ? new candidate_type(body, TRUE) : null

/datum/organ_socket/consciousness/replace_starting_item(mob/living/carbon/body, slot, candidate_type, list/issued_items)
	var/datum/species/form = body.dna?.species
	if(!form?.is_active_on(body) || form.resolve_organ_socket(slot)?.socket != src || !allows_starting_type(candidate_type))
		return FALSE
	var/obj/item/previous = body.get_anatomy_item(slot)
	if(previous?.type == candidate_type)
		return TRUE
	var/datum/component/consciousness_carrier/old_component = previous?.GetComponent(/datum/component/consciousness_carrier)
	if(previous && (!old_component || !body.carrier_granted_by_species))
		return FALSE
	var/obj/item/candidate = create_item(body, candidate_type)
	var/datum/component/consciousness_carrier/component = candidate?.GetComponent(/datum/component/consciousness_carrier)
	if(!component?.prepare_starting_item(body) || !form.is_active_on(body) || body.consciousness_carrier != previous)
		discard_starting_candidate(body, candidate)
		return FALSE
	var/atom/fallback = body.drop_location()
	if(previous && body.remove_consciousness_carrier(FALSE) != previous)
		discard_starting_candidate(body, candidate)
		return FALSE
	if(form.is_active_on(body) && candidate?.is_unclaimed_in(body) && component.can_discard_starting_item() && body.install_consciousness_carrier(candidate, FALSE, return_to = body))
		body.carrier_granted_by_species = TRUE
		// Органический мозг и любой носитель с личностью сохраняются вместе с предметом.
		if(!QDELETED(previous) && previous.loc == fallback && !QDELETED(old_component) && !old_component.preserve_on_clear && old_component.can_discard_starting_item())
			qdel(previous)
		return TRUE
	if(form.is_active_on(body) && !QDELETED(previous) && previous.loc == fallback && !QDELETED(old_component) && old_component.can_discard_starting_item() && body.install_consciousness_carrier(previous, FALSE))
		body.carrier_granted_by_species = TRUE
	discard_starting_candidate(body, candidate)
	return FALSE

/datum/organ_socket/consciousness/proc/discard_starting_candidate(mob/living/carbon/body, obj/item/candidate)
	if(!candidate?.is_unclaimed_in(body))
		return
	var/datum/component/consciousness_carrier/component = candidate.GetComponent(/datum/component/consciousness_carrier)
	if(component?.can_discard_starting_item())
		qdel(candidate)
	else
		candidate.forceMove(body.drop_location())

/datum/organ_socket/item
	regenerates = FALSE

/datum/organ_socket/item/New(obj/item/item_type, regenerates, list/accepted_types, display_name)
	. = ..()
	var/datum/component/organ_socket/socket_type = component_type
	if(!ispath(socket_type, /datum/component/organ_socket))
		CRASH("Предметный сокет [type] требует компонент установки.")
	var/supported_type = initial(socket_type.supported_item_type)
	if(!ispath(supported_type, /obj/item) || (src.item_type && !ispath(src.item_type, supported_type)))
		CRASH("Штатная деталь сокета [type] не поддерживается компонентом [socket_type].")
	for(var/allowed_type in src.accepted_types)
		if(!ispath(allowed_type, supported_type))
			CRASH("Тип [allowed_type] в сокете [type] не поддерживается компонентом [socket_type].")

/datum/organ_socket/item/replace_starting_item(mob/living/carbon/body, slot, candidate_type, list/issued_items)
	var/datum/species/form = body.dna?.species
	if(!form?.is_active_on(body) || form.resolve_organ_socket(slot)?.socket != src || !allows_starting_type(candidate_type))
		return FALSE
	var/datum/component/organ_socket/socket = body.get_organ_socket(slot)
	if(QDELETED(socket) || (socket.item && !socket.granted_by_species))
		return FALSE
	if(socket.item?.type == candidate_type)
		return TRUE
	var/obj/item/candidate = create_item(body, candidate_type)
	// Унесённый в ходе установки предмет остаётся в расходах, пока физически существует.
	if(issued_items && !QDELETED(candidate))
		issued_items += candidate
	if(!QDELETED(candidate) && socket.install(candidate, stock = TRUE, replace_stock = TRUE))
		// При удалении прежнего предмета обработчик мог подменить даже однотипную деталь.
		return form.is_active_on(body) && !QDELETED(socket) && !QDELETED(candidate) && socket.item == candidate && candidate.loc == body && socket.granted_by_species
	if(candidate?.is_unclaimed_in(body))
		qdel(candidate)
	return FALSE

/datum/organ_socket/item/cell
	accepted_types = list(/obj/item/stock_parts/cell)
	component_type = /datum/component/organ_socket/cell

/datum/organ_socket/item/cell/allows_starting_type(candidate_type)
	if(!..())
		return FALSE
	var/obj/item/stock_parts/cell/cell_type = candidate_type
	return ispath(cell_type, /obj/item/stock_parts/cell) && !initial(cell_type.self_recharge)

/datum/organ_socket/item/cell/equipped
	item_type = /obj/item/stock_parts/cell/super
	component_type = /datum/component/organ_socket/cell/equipped

/datum/organ_socket/item/cell/equipped/main
	component_type = /datum/component/organ_socket/cell/equipped/main

/datum/organ_socket/item/slime_extract
	accepted_types = list(/obj/item/slime_extract)
	component_type = /datum/component/organ_socket/slime_extract

// Производный адрес принадлежит индексу вида. Физический предмет хранится только на теле.
/datum/organ_slot
	var/datum/organ_socket/socket
	var/limb_id
	var/zone

/datum/organ_slot/New(datum/organ_socket/socket, limb_id, zone)
	src.socket = socket
	src.limb_id = limb_id
	src.zone = zone
	return ..()

/datum/organ_slot/Destroy()
	socket = null
	return ..()

// Копируем ветви перед заменой, сохраняя общие неизменяемые описания сокетов.
/proc/organ_layout_without_slot(list/branch, slot)
	var/list/result = list()
	for(var/key in branch)
		var/value = branch[key]
		if(islist(value))
			var/list/children = organ_layout_without_slot(value, slot)
			if(length(children))
				result[key] = children
		else if(key != slot)
			result[key] = value
	return result
