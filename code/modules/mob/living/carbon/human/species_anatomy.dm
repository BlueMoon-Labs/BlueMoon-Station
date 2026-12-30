// Только органные сокеты участвуют в типизированном контракте internal_organs.
/datum/species/proc/resolve_organ_type(slot)
	var/datum/organ_socket/organ/socket = resolve_organ_socket(slot)?.socket
	return istype(socket) ? socket.item_type : null

// Индивидуальный имплант следует за связанным органом, если не имеет собственного места в дереве.
/datum/species/proc/placement_role(slot, associated_slot)
	if(associated_slot && !resolve_organ_socket(slot))
		return associated_slot
	return slot

// Зона доступа к штатному органу, в том числе когда сам орган уже извлекли.
/datum/species/proc/resolve_organ_zone(slot, obj/item/organ/organ_type)
	if(!organ_type)
		organ_type = resolve_organ_type(slot)
	if(organ_type && initial(organ_type.associated_slot))
		var/role = placement_role(slot, initial(organ_type.associated_slot))
		if(role != slot)
			slot = role
			organ_type = resolve_organ_type(role) || organ_type
	var/datum/organ_slot/place = resolve_organ_socket(slot)
	if(place)
		return place.zone
	if(organ_type)
		return initial(organ_type.zone)

// Глаза и рот используют точные хирургические зоны, но зависят от наличия головы.
/datum/species/proc/can_grow_organ(mob/living/carbon/body, slot, obj/item/organ/organ_type)
	if(!organ_type)
		return FALSE
	if(!ishuman(body))
		return TRUE
	var/role = placement_role(slot, initial(organ_type.associated_slot))
	var/target_zone = (role != slot && body.get_anatomy_zone(role)) || resolve_organ_zone(slot, organ_type)
	var/datum/organ_slot/place = resolve_organ_socket(role)
	return target_zone && body.get_bodypart(place?.limb_id || check_zone(target_zone))

/datum/species/proc/accepts_consciousness_carrier(obj/item/device)
	return !!resolve_consciousness_socket()?.accepts(device)

// В Life достаточно обходить жизненно важные слоты, индекс меняется только вместе со схемой.
/datum/species/proc/get_vital_organ_slots()
	organ_slots()
	return vital_organ_slots

// Виды вправе заменить штатный экземпляр, стороннюю деталь возвращаем владельцу.
/datum/species/proc/grant_species_organ(mob/living/carbon/body, slot, obj/item/organ/previous, special = FALSE)
	RETURN_TYPE(/obj/item/organ)
	if(!is_active_on(body))
		return null
	return body.grow_organ_in_slot(slot, resolve_organ_type(slot), previous, special, drop_if_replaced = previous && previous.organ_origin != ORGAN_ORIGIN_SPECIES)

// Снятие при смене формы не передаёт личность. Возвращаем чужой предмет и любой занятый мозг.
/datum/species/proc/release_organ(mob/living/carbon/body, obj/item/organ/organ)
	var/atom/fallback = body.drop_location() || body
	var/stock = organ.organ_origin == ORGAN_ORIGIN_SPECIES
	var/was_inside = organ.loc == body
	organ.remove_for_transformation()
	if(QDELETED(organ) || organ.owner || (organ.loc && (!was_inside || organ.loc != body)))
		return
	if(stock && !organ.contains_identity())
		organ.discard_unclaimed(fallback)
	else if(!QDELETED(fallback))
		organ.forceMove(fallback)

// Роль с тем же назначением допускает донорский подтип, включая кибернетическую замену.
/datum/species/proc/accepts_transplant(obj/item/organ/organ, datum/species/old_species, obj/item/organ/organ_type)
	if(!organ_type || organ.organ_origin == ORGAN_ORIGIN_SPECIES)
		return FALSE
	if(organ.type == organ_type)
		return TRUE
	if(old_species && old_species.resolve_organ_type(organ.slot) != organ_type)
		return FALSE
	// Обязательные слоты проверяют совместимость также при каждом биологическом тике.
	return !(initial(organ_type.organ_flags) & ORGAN_VITAL) || istype(organ, organ_type) || (organ.slot == ORGAN_SLOT_BRAIN && istype(organ, /obj/item/organ/brain) && ispath(organ_type, /obj/item/organ/brain))

/datum/species/proc/sync_brain(mob/living/carbon/body, datum/species/old_species, replace_current)
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/brain_type = resolve_organ_type(ORGAN_SLOT_BRAIN)
	if(brain && (!brain_type || (replace_current && brain.type != brain_type && !brain.decoy_override && !accepts_transplant(brain, old_species, brain_type))))
		release_organ(body, brain)
		if(!is_active_on(body))
			return
		brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	if(brain)
		brain.apply_species_zone(body)
		return
	// Пустая заготовка не содержит личности. До Insert предыдущий мозг уже снят без передачи разума.
	grant_species_organ(body, ORGAN_SLOT_BRAIN, special = TRUE)

/datum/species/proc/sync_organ_slot(mob/living/carbon/body, slot, datum/species/old_species, replace_current)
	var/organ_type = resolve_organ_type(slot)
	// Исчезнувшие штатные органы уже сняты; у нового вида нет права забирать трансплантат.
	if(!organ_type)
		// Для съёмной детали сохраняется только адрес: смена формы не должна выдавать её повторно.
		if(istype(old_species?.resolve_organ_socket(slot)?.socket, /datum/organ_socket/optional) || istype(resolve_organ_socket(slot)?.socket, /datum/organ_socket/optional))
			var/obj/item/organ/module = body.getorganslot(slot)
			module?.apply_species_zone(body)
		return
	var/obj/item/organ/current = body.getorganslot(slot)
	if(current && current.slot != slot)
		return
	var/no_regrowth = !resolve_organ_socket(slot)?.socket.regenerates
	var/datum/organ_slot/old_place = old_species?.resolve_organ_socket(slot)
	// Совместимая модель сохраняет и дополнительный модуль, и пустоту после его извлечения.
	if(no_regrowth && (body.flags_1 & INITIALIZED_1) && old_place && !old_place.socket.regenerates && old_species.resolve_organ_type(slot) == organ_type)
		current?.apply_species_zone(body)
		return
	if(!can_grow_organ(body, slot, organ_type))
		if(current && (current.organ_origin == ORGAN_ORIGIN_SPECIES || old_place?.socket.regenerates))
			release_organ(body, current)
		return
	if(current)
		// Совместимый штатный орган сохраняет повреждения и ресурс. Дополнительный модуль не вытесняет чужую деталь.
		if(!replace_current || current.type == organ_type || (no_regrowth && current.organ_origin != ORGAN_ORIGIN_SPECIES) || accepts_transplant(current, old_species, organ_type))
			current.apply_species_zone(body)
			return
	grant_species_organ(body, slot, current, special = slot == ORGAN_SLOT_EYES)

/datum/species/proc/regenerate_organs(mob/living/carbon/body, datum/species/old_species, replace_current = TRUE)
	if(!is_active_on(body))
		return
	var/is_dullahan = HAS_TRAIT(body, TRAIT_DULLAHAN)
	// Удаляем выданные видом органы, которых больше нет в схеме.
	if(old_species)
		for(var/obj/item/organ/previous as anything in body.internal_organs.Copy())
			if(QDELETED(previous) || previous.owner != body || previous.organ_origin != ORGAN_ORIGIN_SPECIES || previous.slot == ORGAN_SLOT_BRAIN || resolve_organ_type(previous.slot))
				continue
			if(is_dullahan && (previous.slot == ORGAN_SLOT_EYES || previous.slot == ORGAN_SLOT_EARS || previous.slot == ORGAN_SLOT_TONGUE))
				continue
			// При переходе между видовой и индивидуальной схемой сохраняем сам орган и его ресурс.
			var/kept_by_quirk = FALSE
			for(var/datum/quirk/source as anything in body.roundstart_quirks)
				if(!QDELETED(source) && source.quirk_holder == body && !(source.type in blacklisted_quirks) && source.organ_grants?[previous.slot] == previous.type && source.can_grant_organs(body))
					previous.organ_origin = ORGAN_ORIGIN_QUIRK
					kept_by_quirk = TRUE
					break
			if(kept_by_quirk)
				continue
			release_organ(body, previous)
			if(!is_active_on(body))
				return

	if(!is_dullahan || resolve_consciousness_socket())
		sync_brain(body, old_species, replace_current)
		if(!is_active_on(body))
			return
	var/list/roles = old_species ? (organ_slots() | old_species.organ_slots()) : organ_slots()
	for(var/slot in roles)
		if(slot == ORGAN_SLOT_BRAIN || (is_dullahan && (slot == ORGAN_SLOT_EYES || slot == ORGAN_SLOT_EARS || slot == ORGAN_SLOT_TONGUE)))
			continue
		sync_organ_slot(body, slot, old_species, replace_current)
		if(!is_active_on(body))
			return
