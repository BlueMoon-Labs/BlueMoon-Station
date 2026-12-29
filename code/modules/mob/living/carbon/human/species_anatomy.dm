/datum/species/proc/organ_roles()
	if(!isnull(organ_layout))
		return organ_layout
	return length(organ_additions) ? (legacy_organ_roles | organ_additions) : legacy_organ_roles

// Для органов, обеспечивающих штатную физиологию, отдельно проверяем основную схему.
/datum/species/proc/resolve_organ_type(slot, include_additions = TRUE)
	if(slot == ORGAN_SLOT_BRAIN && consciousness_carrier_type)
		return null
	if(!isnull(organ_layout))
		return organ_layout[slot]
	if(include_additions && organ_additions?[slot])
		return organ_additions[slot]
	switch(slot)
		if(ORGAN_SLOT_BRAIN)
			return mutant_brain
		if(ORGAN_SLOT_HEART)
			return (NOBLOOD in species_traits) ? null : mutant_heart
		if(ORGAN_SLOT_LUNGS)
			if((TRAIT_NOBREATH in inherent_traits) && !(TRAIT_AUXILIARY_LUNGS in inherent_traits))
				return null
			return mutantlungs || /obj/item/organ/lungs
		if(ORGAN_SLOT_LIVER)
			return (NOLIVER in species_traits) ? null : (mutantliver || /obj/item/organ/liver)
		if(ORGAN_SLOT_STOMACH)
			return (NOSTOMACH in species_traits) ? null : (mutantstomach || /obj/item/organ/stomach)
		if(ORGAN_SLOT_APPENDIX)
			return (TRAIT_NOHUNGER in inherent_traits) ? null : mutantappendix
		if(ORGAN_SLOT_TAIL)
			return mutanttail
		if(ORGAN_SLOT_EYES)
			return mutanteyes || /obj/item/organ/eyes
		if(ORGAN_SLOT_EARS)
			return mutantears || /obj/item/organ/ears
		if(ORGAN_SLOT_TONGUE)
			return mutanttongue || /obj/item/organ/tongue
	return null

// Явное размещение вида приоритетнее привязки к соседней роли. Следуем только на один уровень.
/datum/species/proc/placement_role(slot, associated_slot)
	if(associated_slot && !organ_zones?[slot] && !organ_limb_slots?[slot] && !organ_sockets?[slot])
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
	if(slot && organ_zones?[slot])
		return organ_zones[slot]
	var/id = organ_limb_slots?[slot]
	if(id)
		var/datum/limb_slot/place = limb_layout?[id] || limb_additions?[id]
		return place?.zone || id
	var/datum/component/organ_socket/socket_type = organ_sockets?[slot]
	if(socket_type)
		return initial(socket_type.zone)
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
	return target_zone && body.get_bodypart(organ_limb_slots?[role] || check_zone(target_zone))

/datum/species/proc/accepts_consciousness_carrier(obj/item/device)
	return consciousness_carrier_type && !QDELETED(device) && istype(device, consciousness_carrier_family || consciousness_carrier_type)

/datum/species/proc/make_consciousness_carrier(mob/living/carbon/body)
	if(length(consciousness_carrier_args))
		return new consciousness_carrier_type(arglist(list(body) + consciousness_carrier_args))
	return new consciousness_carrier_type(body)

// В Life достаточно обходить жизненно важные слоты. Пустая схема отличается от старой анатомии.
/datum/species/proc/get_vital_organ_slots()
	if(isnull(organ_layout))
		return null
	if(indexed_organ_layout != organ_layout)
		indexed_organ_layout = organ_layout
		vital_organ_slots = list()
		for(var/slot in organ_layout)
			var/obj/item/organ/organ_type = organ_layout[slot]
			if(initial(organ_type.organ_flags) & ORGAN_VITAL)
				vital_organ_slots += slot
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
	// Обязательные слоты явной схемы проверяют тип также при каждом биологическом тике.
	return isnull(organ_layout) || !(initial(organ_type.organ_flags) & ORGAN_VITAL) || istype(organ, organ_type)

/datum/species/proc/sync_brain(mob/living/carbon/body, datum/species/old_species, replace_current)
	var/obj/item/organ/brain/brain = body.getorganslot(ORGAN_SLOT_BRAIN)
	var/brain_type = resolve_organ_type(ORGAN_SLOT_BRAIN)
	if(brain && (!brain_type || (replace_current && !brain.decoy_override && !accepts_transplant(brain, old_species, brain_type))))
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
	var/obj/item/organ/current = body.getorganslot(slot)
	if(current && current.slot != slot)
		return
	var/additional = isnull(organ_layout) && organ_additions?[slot]
	// Совместимая модель сохраняет и дополнительный модуль, и пустоту после его извлечения.
	if(additional && (body.flags_1 & INITIALIZED_1) && isnull(old_species?.organ_layout) && old_species?.organ_additions?[slot] == organ_type)
		current?.apply_species_zone(body)
		return
	if(!can_grow_organ(body, slot, organ_type))
		if(current && (current.organ_origin == ORGAN_ORIGIN_SPECIES || (slot in legacy_organ_roles)))
			release_organ(body, current)
		return
	if(current)
		// Извлечение аппендикса лечит аппендицит. Дополнительная установка не вытесняет чужой модуль.
		var/keep_module = !(slot in legacy_organ_roles) && (current.type == organ_type || (additional && current.organ_origin != ORGAN_ORIGIN_SPECIES))
		var/keep_appendix = slot == ORGAN_SLOT_APPENDIX && current.type == organ_type
		if(!replace_current || keep_module || keep_appendix || accepts_transplant(current, old_species, organ_type))
			current.apply_species_zone(body)
			return
	grant_species_organ(body, slot, current, special = slot == ORGAN_SLOT_EYES)

/datum/species/proc/regenerate_organs(mob/living/carbon/body, datum/species/old_species, replace_current = TRUE)
	if(!is_active_on(body))
		return
	// Дополнения вне стандартных ролей уходят только вместе с выдавшим их видом.
	if(length(old_species?.organ_additions) || length(old_species?.organ_layout))
		for(var/obj/item/organ/previous as anything in body.internal_organs.Copy())
			if(QDELETED(previous) || previous.owner != body || previous.organ_origin != ORGAN_ORIGIN_SPECIES || (previous.slot in legacy_organ_roles) || resolve_organ_type(previous.slot))
				continue
			release_organ(body, previous)
			if(!is_active_on(body))
				return

	var/is_dullahan = HAS_TRAIT(body, TRAIT_DULLAHAN)
	if(!is_dullahan || consciousness_carrier_type)
		sync_brain(body, old_species, replace_current)
		if(!is_active_on(body))
			return
	for(var/slot in legacy_organ_roles)
		if(slot == ORGAN_SLOT_BRAIN || (is_dullahan && (slot == ORGAN_SLOT_EYES || slot == ORGAN_SLOT_EARS || slot == ORGAN_SLOT_TONGUE)))
			continue
		sync_organ_slot(body, slot, old_species, replace_current)
		if(!is_active_on(body))
			return
	var/list/other_roles = isnull(organ_layout) ? organ_additions : organ_layout
	for(var/slot in other_roles)
		if(slot in legacy_organ_roles)
			continue
		sync_organ_slot(body, slot, old_species, replace_current)
		if(!is_active_on(body))
			return
