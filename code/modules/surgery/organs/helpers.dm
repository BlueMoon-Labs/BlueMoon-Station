/mob/proc/getorgan(typepath)
	return

/mob/proc/getorganszone(zone)
	return

/mob/proc/getorganslot(slot)
	return

/mob/living/carbon/getorgan(typepath)
	return (locate(typepath) in internal_organs)

/mob/living/carbon/getorganszone(zone, subzones = 0)
	var/list/returnorg = list()
	if(subzones)
		// Include subzones - groin for chest, eyes and mouth for head
		if(zone == BODY_ZONE_HEAD)
			returnorg = getorganszone(BODY_ZONE_PRECISE_EYES) + getorganszone(BODY_ZONE_PRECISE_MOUTH)
		if(zone == BODY_ZONE_CHEST)
			returnorg = getorganszone(BODY_ZONE_PRECISE_GROIN)

	for(var/X in internal_organs)
		var/obj/item/organ/O = X
		if(O.occupies_zone(zone))
			returnorg += O
	return returnorg

/mob/living/carbon/getorganslot(slot)
	if(!internal_organs_slot)
		return null
	return internal_organs_slot[slot]

// Сверяем индивидуальные дополнения только при смене вида, состава квирков или владельца.
// Старый список отличает новую выдачу от пустого места после извлечения.
/datum/species/proc/sync_quirk_organs(mob/living/carbon/body, list/incoming, list/outgoing)
	SIGNAL_HANDLER
	if(!is_active_on(body))
		return
	var/list/previous = body.quirk_organ_grants
	var/list/requested
	for(var/datum/quirk/source as anything in body.roundstart_quirks)
		if(QDELETED(source) || !length(source.organ_grants) || source.quirk_holder != body || (source.type in blacklisted_quirks) || !source.can_grant_organs(body))
			continue
		for(var/slot in source.organ_grants)
			// Временная форма может сохранить физический орган и пустой слот, но не вырастить новый.
			if(source.human_only && !ishuman(body) && !previous?[slot] && !(slot in incoming))
				continue
			if(requested?[slot] || slot == ORGAN_SLOT_BRAIN || resolve_organ_socket(slot))
				continue
			var/obj/item/organ/organ_type = source.organ_grants[slot]
			if(ispath(organ_type, /obj/item/organ) && !(initial(organ_type.organ_flags) & ORGAN_VITAL))
				LAZYSET(requested, slot, organ_type)

	body.quirk_organ_grants = requested
	for(var/slot in previous)
		if(!is_active_on(body) || body.quirk_organ_grants != requested)
			return
		var/obj/item/organ/current = body.getorganslot(slot)
		if(previous[slot] == requested?[slot])
			if(current?.organ_origin == ORGAN_ORIGIN_QUIRK && current.slot == slot)
				current.apply_species_zone(body)
			continue
		if(current?.organ_origin != ORGAN_ORIGIN_QUIRK || current.slot != slot || current.type != previous[slot])
			// Пустой слот и чужой трансплантат не дают нового органа при переносе.
			if(outgoing)
				outgoing[slot] = null
			continue
		if(resolve_organ_type(slot) == current.type)
			current.organ_origin = ORGAN_ORIGIN_SPECIES
			continue
		current.Remove(TRUE)
		if(outgoing)
			outgoing[slot] = (!QDELETED(current) && !current.owner && !current.loc) ? current : null
		else if(!QDELETED(current))
			current.discard_unclaimed()

	for(var/slot in requested)
		if(!is_active_on(body) || body.quirk_organ_grants != requested)
			return
		var/organ_type = requested[slot]
		if(previous?[slot] == organ_type || body.getorganslot(slot) || !can_grow_organ(body, slot, organ_type))
			continue
		var/obj/item/organ/organ
		if(slot in incoming)
			organ = incoming[slot]
		else
			organ = new organ_type()
		if(QDELETED(organ) || organ.owner || organ.loc)
			continue
		// У имплантов основной слот может определиться только в Initialize().
		if(organ.slot == slot && organ.type == organ_type && organ.can_install_automatically(body))
			organ.organ_origin = ORGAN_ORIGIN_QUIRK
			organ.Insert(body)
		if(!QDELETED(organ) && !organ.owner)
			organ.organ_origin = ORGAN_ORIGIN_TRANSPLANT
			if(!(slot in incoming))
				organ.discard_unclaimed()

// Потребители свойств органов продолжают получать только /obj/item/organ через getorganslot.
// Для проверки места установки и хирургии доступен сам предмет, включая детали шасси.
/mob/living/carbon/proc/get_anatomy_item(slot)
	RETURN_TYPE(/obj/item)
	if(slot == ORGAN_SLOT_BRAIN && consciousness_carrier)
		return consciousness_carrier
	return getorganslot(slot) || get_organ_socket(slot)?.item

/mob/living/carbon/proc/get_anatomy_zone(slot)
	var/obj/item/part = get_anatomy_item(slot)
	if(QDELETED(part))
		return null
	if(part != consciousness_carrier && isorgan(part))
		var/obj/item/organ/organ = part
		return organ.zone
	return dna?.species?.resolve_organ_zone(slot)

// Снимок всех физических частей анатомии, включая предметы в разъёмах.
/mob/living/carbon/proc/installed_anatomy()
	var/list/result = internal_organs_slot.Copy()
	if(consciousness_carrier)
		result[ORGAN_SLOT_BRAIN] = consciousness_carrier
	for(var/slot in anatomy_devices)
		var/obj/item/device = get_anatomy_item(slot)
		if(!QDELETED(device))
			result[slot] = device
	return result

// Точное место берём у установленного органа, а для съёмной детали — у разъёма тела.
/mob/living/carbon/proc/anatomy_location(slot, obj/item/device)
	var/obj/item/organ/organ = device
	if(istype(organ) && organ.limb_mount)
		var/list/places = list()
		for(var/id in list(organ.limb_mount.primary_id, organ.limb_mount.paired_id))
			var/datum/limb_slot/place = limb_slots?[id]
			var/obj/item/bodypart/part = limbs_by_id?[id]
			if(place)
				places += place.scan_name || part?.ru_name || ru_parse_zone(place.zone)
		return jointext(places, ", ")
	var/zone = istype(organ) ? organ.zone : get_anatomy_zone(slot) || dna?.species?.resolve_organ_zone(slot)
	return zone && zone != "abstract" ? ru_parse_zone(zone) : "Внутри тела"

// Название установленного предмета для осмотра, сканирования и операций.
/mob/living/carbon/proc/get_brain_name(include_missing = FALSE)
	if(consciousness_carrier)
		var/datum/component/consciousness_carrier/component = get_consciousness_component()
		return component?.display_name || consciousness_carrier.name
	var/obj/item/organ/brain = getorganslot(ORGAN_SLOT_BRAIN)
	if(brain)
		return brain.ru_name || brain.name
	if(!include_missing)
		return null
	var/datum/species/species = dna?.species
	var/datum/organ_socket/consciousness/socket = species?.resolve_consciousness_socket()
	var/obj/item/expected_item = socket?.item_type
	if(expected_item)
		return socket.display_name || initial(expected_item.name)
	var/obj/item/organ/expected_brain = species?.resolve_organ_type(ORGAN_SLOT_BRAIN)
	return expected_brain ? initial(expected_brain.ru_name) || initial(expected_brain.name) : "мозг"

/mob/living/carbon/proc/supports_organ_operation(slot, operation, datum/surgery/procedure, target_zone)
	SHOULD_CALL_PARENT(TRUE)
	if(QDELETED(src) || !slot)
		return FALSE
	var/result = SEND_SIGNAL(src, COMSIG_CARBON_CHECK_SURGERY, slot, operation, procedure, target_zone)
	if(QDELETED(src) || (result & COMPONENT_SURGERY_BLOCKED))
		return FALSE
	return !operation || (result & COMPONENT_SURGERY_ALLOWED)

/mob/living/carbon/proc/supports_brain_operation(operation)
	return operation && supports_organ_operation(ORGAN_SLOT_BRAIN, operation)

// Для точных зон глаза и рот делят голову. При нескольких одинаковых частях вид может указать конкретное место.
/mob/living/carbon/proc/anatomy_limb_id(slot, target_zone)
	var/datum/species/form = dna?.species
	if(!target_zone)
		target_zone = get_anatomy_zone(slot) || form?.resolve_organ_zone(slot)
	// Абстрактный орган не принадлежит штатной конечности своей роли.
	if(target_zone == "abstract")
		return null
	var/datum/organ_slot/place = form?.resolve_organ_socket(slot)
	var/id = place?.limb_id
	if(id)
		return id
	if(!target_zone)
		return null
	return get_surgery_zone(src, check_zone(target_zone))

/mob/living/carbon/proc/has_brain_in_bodypart(body_zone)
	var/target_zone = get_anatomy_zone(ORGAN_SLOT_BRAIN)
	if(!body_zone || !target_zone)
		return FALSE
	var/id = get_surgery_zone(src, limb_slots?[body_zone] ? body_zone : check_zone(body_zone))
	return anatomy_limb_id(ORGAN_SLOT_BRAIN, target_zone) == id

/mob/living/carbon/proc/get_organ_in_bodypart(slot, body_zone)
	RETURN_TYPE(/obj/item/organ)
	var/obj/item/organ/organ = getorganslot(slot)
	if(!organ || !body_zone)
		return null
	var/id = get_surgery_zone(src, limb_slots?[body_zone] ? body_zone : check_zone(body_zone))
	if(organ.installed_limb_id(src) == id)
		return organ

// У отрезанной головы не должно быть следов извлечения мозга, если его там не было изначально.
/mob/living/carbon/proc/brain_in_head()
	var/target_zone = get_anatomy_zone(ORGAN_SLOT_BRAIN) || dna?.species?.resolve_organ_zone(ORGAN_SLOT_BRAIN)
	return target_zone ? check_zone(target_zone) == BODY_ZONE_HEAD : !dna?.species
