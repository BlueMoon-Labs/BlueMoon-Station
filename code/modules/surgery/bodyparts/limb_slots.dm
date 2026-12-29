// Описание места не хранит владельца. Установленный экземпляр и свободное место различаются по индексу тела.
/datum/limb_slot
	var/obj/item/bodypart/part_type
	var/zone
	var/hand_index
	var/paired_id
	var/support
	var/allowed_type
	var/report_missing
	var/regenerates
	var/allow_modules
	// Дополнительные зоны указывают на то же физическое место даже после ампутации.
	var/list/aliases
	var/scan_name
	var/missing_text = "отсутствует"

/datum/limb_slot/New(obj/item/bodypart/part_type, hand_index, paired_id, support, allowed_type, report_missing = TRUE, regenerates = TRUE, allow_modules = TRUE)
	if(!ispath(part_type, /obj/item/bodypart))
		return
	src.part_type = part_type
	zone = initial(part_type.body_zone)
	src.hand_index = isnull(hand_index) ? initial(part_type.held_index) : hand_index
	src.paired_id = paired_id
	src.support = isnull(support) ? (initial(part_type.body_part) in list(LEG_LEFT, LEG_RIGHT)) : support
	src.allowed_type = allowed_type
	src.report_missing = report_missing
	src.regenerates = regenerates
	src.allow_modules = allow_modules

/datum/limb_slot/proc/accepts(obj/item/bodypart/part)
	return !QDELETED(part) && part.body_zone == zone && !!part.held_index == !!hand_index && (!allowed_type || istype(part, allowed_type))

/datum/limb_slot/proc/on_layout_gain(mob/living/carbon/body)
	return

/datum/limb_slot/proc/on_layout_loss(mob/living/carbon/body)
	return

// Обычные части берутся из исходного списка моба до создания ДНК. Описания доступны только для чтения.
/proc/native_limb_slot(obj/item/bodypart/part_type)
	RETURN_TYPE(/datum/limb_slot)
	var/static/list/by_type = list()
	var/static/list/pairs = list(BODY_ZONE_L_ARM = BODY_ZONE_R_ARM, BODY_ZONE_R_ARM = BODY_ZONE_L_ARM, BODY_ZONE_L_LEG = BODY_ZONE_R_LEG, BODY_ZONE_R_LEG = BODY_ZONE_L_LEG)
	if(!by_type[part_type])
		by_type[part_type] = new /datum/limb_slot(part_type, paired_id = pairs[initial(part_type.body_zone)])
	return by_type[part_type]

/mob/living/carbon
	var/list/native_limb_slots
	var/list/limb_slots
	var/list/limbs_by_id
	var/list/extra_limb_slots
	var/list/limb_aliases
	var/tmp/list/pending_limb_layout

/obj/item/bodypart
	var/limb_slot_id
	var/native_limb = FALSE

/mob/living/carbon/proc/index_limb(obj/item/bodypart/part, slot_id)
	var/datum/limb_slot/place = limb_slots?[slot_id]
	if(!place || !place.accepts(part) || part.owner || limbs_by_id[slot_id])
		return FALSE
	if(place.hand_index)
		if(place.hand_index > length(hand_bodyparts) || hand_bodyparts[place.hand_index])
			return FALSE
		part.held_index = place.hand_index
		hand_bodyparts[place.hand_index] = part
	part.limb_slot_id = slot_id
	part.owner = src
	bodyparts += part
	limbs_by_id[slot_id] = part
	part.RegisterSignal(src, COMSIG_LIVING_MEDICAL_SCAN, TYPE_PROC_REF(/obj/item/bodypart, on_medical_scan))
	return TRUE

/mob/living/carbon/proc/unindex_limb(obj/item/bodypart/part)
	part.UnregisterSignal(src, COMSIG_LIVING_MEDICAL_SCAN)
	bodyparts -= part
	if(limbs_by_id?[part.limb_slot_id] == part)
		limbs_by_id -= part.limb_slot_id
	if(part.held_index && part.held_index <= length(hand_bodyparts) && hand_bodyparts[part.held_index] == part)
		hand_bodyparts[part.held_index] = null

// Перестройка вида не восстанавливает утраченную часть в общем месте двух схем.
/datum/species/proc/sync_limb_layout(mob/living/carbon/body, datum/species/old_species, list/feature_ids)
	if(!body.native_limb_slots)
		return TRUE
	var/mob/living/carbon/human/human = astype(body, /mob/living/carbon/human)
	// При смене вида сохраняются применённые особенности. Явный пустой выбор снимает их.
	if(isnull(feature_ids))
		feature_ids = human?.applied_innate_features
	if(!length(feature_ids) && !length(human?.applied_innate_features) && isnull(limb_layout) && isnull(old_species?.limb_layout) && !limb_additions && !old_species?.limb_additions)
		return TRUE
	var/list/proposed = build_limb_layout(body)
	if(human && length(feature_ids))
		// Последовательность правок зависит от стабильных ID, даже если в двух слотах выбор сделан в разном порядке.
		for(var/feature_id in sort_list(feature_ids))
			var/datum/innate_feature/feature = GLOB.innate_features[feature_id]
			if(feature && !feature.modify_limb_layout(human, src, proposed))
				return FALSE
	return body.apply_limb_layout(proposed)

/datum/species/proc/build_limb_layout(mob/living/carbon/body)
	var/list/proposed = (isnull(limb_layout) ? body.native_limb_slots : limb_layout).Copy()
	for(var/id in limb_additions)
		proposed[id] = limb_additions[id]
	for(var/id in body.extra_limb_slots)
		if(!proposed[id])
			proposed[id] = body.extra_limb_slots[id]
	return proposed

/mob/living/carbon/proc/validate_limb_layout(list/proposed)
	if(!islist(proposed) || QDELETED(src))
		return null
	var/list/indices = list()
	var/list/aliases
	var/hand_count = 0
	for(var/id in proposed)
		var/datum/limb_slot/place = proposed[id]
		if(!istext(id) || !length(id) || !istype(place) || QDELETED(place) || !ispath(place.part_type, /obj/item/bodypart) || !place.zone)
			return null
		if(!isnum(place.hand_index) || place.hand_index < 0 || place.hand_index != round(place.hand_index) || !!place.hand_index != !!initial(place.part_type.held_index))
			return null
		if(!isnum(place.support) || place.support < 0 || (place.allowed_type && !ispath(place.part_type, place.allowed_type)))
			return null
		for(var/alias in place.aliases)
			if(!istext(alias) || !length(alias) || proposed[alias] || aliases?[alias])
				return null
			LAZYSET(aliases, alias, id)
		// У одиночной третьей руки партнёр может появиться позже. Если он есть, связь обязана быть взаимной.
		if(place.paired_id)
			var/datum/limb_slot/partner = proposed[place.paired_id]
			if(!istext(place.paired_id) || place.paired_id == id || (partner && (!istype(partner) || partner.paired_id != id)))
				return null
		if(place.hand_index)
			if(place.hand_index in indices)
				return null
			indices += place.hand_index
			hand_count = max(place.hand_index, hand_count)
	return hand_count

// Промежуточная потеря опоры при замене не должна уронить пациента или оборвать захват.
/mob/living/carbon/update_mobility()
	if(!pending_limb_layout)
		return ..()

/mob/living/carbon/proc/apply_limb_layout(list/proposed, list/grow_missing)
	if(pending_limb_layout)
		return FALSE
	var/hand_count = validate_limb_layout(proposed)
	if(isnull(hand_count))
		return FALSE
	pending_limb_layout = proposed
	. = prepare_limb_layout(proposed, hand_count, grow_missing)
	pending_limb_layout = null
	if(!QDELETED(src))
		update_mobility()

// При подготовке план владеет только ещё не установленными частями.
/mob/living/carbon/proc/prepare_limb_layout(list/proposed, hand_count, list/grow_missing)
	for(var/index in 1 to length(held_items))
		if(held_items[index] && (index > length(hand_bodyparts) || !hand_bodyparts[index]))
			return FALSE
	var/list/incoming = list()
	var/list/outgoing = list()
	var/list/previous = limb_slots
	var/datum/species/current_species = dna?.species
	for(var/id in previous)
		var/obj/item/bodypart/part = limbs_by_id[id]
		if(!part)
			continue
		var/datum/limb_slot/next = proposed[id]
		var/datum/limb_slot/old = previous[id]
		if(next && next.accepts(part) && (!part.native_limb || old.part_type == next.part_type) && part.fits_anatomy(src, id, proposed))
			continue
		outgoing[id] = part
	var/approved = TRUE
	for(var/id in proposed)
		if(previous[id] && !outgoing[id] && limbs_by_id[id])
			continue
		// При разделении утраченной опоры пустыми остаются все её прежние адреса.
		var/previous_id = limb_aliases?[id] || id
		if(previous[previous_id] && !limbs_by_id[previous_id] && !(id in grow_missing))
			continue
		var/datum/limb_slot/place = proposed[id]
		var/obj/item/bodypart/part = new place.part_type()
		incoming[id] = part
		if(QDELETED(part) || QDELETED(src) || part.owner || part.loc)
			approved = FALSE
			break
		part.limb_slot_id = id
		part.held_index = place.hand_index
		part.native_limb = TRUE
		part.update_limb(FALSE, src)
		if(!place.accepts(part) || !part.fits_anatomy(src, id, proposed) || !part.approve_attachment(src, TRUE, id) || dna?.species != current_species || limb_slots != previous)
			approved = FALSE
			break
	if(approved)
		. = commit_limb_layout(proposed, hand_count, outgoing, incoming)
	else
		. = FALSE
	for(var/id in incoming)
		var/obj/item/bodypart/part = incoming[id]
		if(!QDELETED(part) && !part.owner && !part.loc)
			qdel(part)

// До публикации схемы обработчики снятия могут забрать часть или занять её место.
// Восстанавливаем только оставшиеся в нашем распоряжении экземпляры, не вытесняя чужие.
/mob/living/carbon/proc/restore_detached_limbs(list/detached, list/held_before, atom/fallback, list/previous, datum/species/current_species)
	for(var/obj/item/bodypart/part as anything in detached)
		if(QDELETED(src) || limb_slots != previous || dna?.species != current_species)
			return
		if(QDELETED(part) || part.owner || part.loc != fallback || limbs_by_id[part.limb_slot_id])
			continue
		part.native_limb = detached[part]
		if(!part.attach_limb(src, TRUE, part.limb_slot_id))
			if(!QDELETED(part) && !part.owner)
				part.native_limb = FALSE
			continue
		var/obj/item/held = held_before?[part]
		if(!QDELETED(held) && held.loc == fallback && part.held_index && !held_items[part.held_index])
			put_in_hand(held, part.held_index)

/mob/living/carbon/proc/commit_limb_layout(list/proposed, hand_count, list/outgoing, list/incoming)
	var/list/previous = limb_slots
	var/datum/species/current_species = dna?.species
	var/atom/fallback = drop_location()
	var/list/detached = list()
	var/list/held_before
	var/list/release
	for(var/id in outgoing)
		var/obj/item/bodypart/part = outgoing[id]
		if(QDELETED(part) || part.detaching || part.owner != src || limbs_by_id[id] != part)
			return FALSE
	for(var/id in incoming)
		var/obj/item/bodypart/part = incoming[id]
		var/datum/limb_slot/place = proposed[id]
		if(!place?.accepts(part) || part.owner || part.loc || part.detaching || limbs_by_id[id] != outgoing[id] || !part.fits_anatomy(src, id, proposed))
			return FALSE
	// Совместимость определяет фактический экземпляр, включая гнёзда, созданные при Initialize().
	for(var/id in limb_modules)
		var/datum/limb_slot/next = proposed[id]
		var/datum/limb_slot/old = previous[id]
		var/obj/item/bodypart/replacement = incoming[id]
		if(!next?.allow_modules || next.zone != old?.zone || next.paired_id != old?.paired_id || (replacement && !replacement.fits_installed_modules(src, id)))
			for(var/socket in limb_modules[id])
				LAZYOR(release, limb_modules[id][socket])
	for(var/id in outgoing)
		var/obj/item/bodypart/part = outgoing[id]
		if(QDELETED(part) || part.owner != src || limbs_by_id[id] != part)
			restore_detached_limbs(detached, held_before, fallback, previous, current_species)
			return FALSE
		detached[part] = part.native_limb
		if(part.held_index && held_items[part.held_index])
			LAZYSET(held_before, part, held_items[part.held_index])
		part.drop_limb(TRUE)
		if(QDELETED(src) || dna?.species != current_species || limb_slots != previous || limbs_by_id[id] || (part.held_index && held_items[part.held_index]))
			restore_detached_limbs(detached, held_before, fallback, previous, current_species)
			return FALSE
	// После последнего внешнего вызова проверяем также сохранённые части и индексы.
	var/verified_count = validate_limb_layout(proposed)
	var/valid = !isnull(verified_count) && verified_count == hand_count
	for(var/id in limbs_by_id)
		var/datum/limb_slot/place = proposed[id]
		var/obj/item/bodypart/part = limbs_by_id[id]
		if(incoming[id] || !place?.accepts(part) || part.owner != src || part.limb_slot_id != id || !part.fits_anatomy(src, id, proposed))
			valid = FALSE
			break
	for(var/id in incoming)
		var/obj/item/bodypart/part = incoming[id]
		var/datum/limb_slot/place = proposed[id]
		if(!place?.accepts(part) || part.owner || part.loc || part.detaching || !part.fits_anatomy(src, id, proposed))
			valid = FALSE
			break
	if(length(bodyparts) != length(limbs_by_id) || length(held_items) != length(hand_bodyparts))
		valid = FALSE
	for(var/index in 1 to length(hand_bodyparts))
		var/obj/item/bodypart/hand = hand_bodyparts[index]
		if(hand ? (hand.held_index != index || limbs_by_id[hand.limb_slot_id] != hand) : held_items[index])
			valid = FALSE
			break
	if(!valid)
		restore_detached_limbs(detached, held_before, fallback, previous, current_species)
		return FALSE

	// С этого места до индексации последней части нет рассылок и вызовов интерфейса.
	limb_slots = proposed
	limb_aliases = null
	for(var/id in proposed)
		var/datum/limb_slot/place = proposed[id]
		for(var/alias in place.aliases)
			LAZYSET(limb_aliases, alias, id)
	var/reindexed = reindex_limb_inventory(hand_count)
	for(var/id in incoming)
		var/obj/item/bodypart/part = incoming[id]
		if(!index_limb(part, id))
			CRASH("Нарушена проверенная схема конечностей [type] в месте [id].")
	for(var/id in previous)
		var/datum/limb_slot/old = previous[id]
		if(old != proposed[id] && !QDELETED(src))
			old.on_layout_loss(src)
	for(var/id in proposed)
		var/datum/limb_slot/place = proposed[id]
		if(place != previous[id] && !QDELETED(src))
			place.on_layout_gain(src)
	for(var/obj/item/module as anything in release)
		if(!QDELETED(module) && !QDELETED(src) && limb_slots == proposed)
			module.release_limb_module(src)
	for(var/obj/item/bodypart/part as anything in detached)
		if(detached[part] && !QDELETED(part) && !part.owner && !length(part.contents) && part.loc == fallback)
			qdel(part)
	if(QDELETED(src) || dna?.species != current_species || limb_slots != proposed)
		return FALSE
	if(reindexed)
		hud_used?.build_hand_slots()
		update_inv_hands()
	for(var/id in incoming)
		if(QDELETED(src) || dna?.species != current_species || limb_slots != proposed)
			return FALSE
		var/obj/item/bodypart/part = incoming[id]
		if(QDELETED(part) || !part.finish_attachment(src, TRUE, id))
			continue
		if(!dna?.losing_species && !extra_limb_slots?[id] && current_species && (ROBOTIC_LIMBS in current_species.species_traits))
			part.change_bodypart_status(BODYPART_HYBRID, FALSE, TRUE)
	return !QDELETED(src) && dna?.species == current_species && limb_slots == proposed

// При перестановке индексов предмет и активная кисть следуют за сохранённой физической рукой.
/mob/living/carbon/proc/reindex_limb_inventory(hand_count)
	var/changed = length(hand_bodyparts) != hand_count || length(held_items) != hand_count
	if(!changed)
		for(var/obj/item/bodypart/hand in hand_bodyparts)
			var/datum/limb_slot/place = limb_slots[hand.limb_slot_id]
			if(place.hand_index != hand.held_index)
				changed = TRUE
				break
	if(!changed)
		return FALSE
	var/list/new_hands = new/list(hand_count)
	var/list/new_items = new/list(hand_count)
	var/active_index = active_hand_index > hand_count ? 1 : active_hand_index
	for(var/index in 1 to length(hand_bodyparts))
		var/obj/item/bodypart/hand = hand_bodyparts[index]
		if(!hand)
			continue
		var/datum/limb_slot/place = limb_slots[hand.limb_slot_id]
		hand.held_index = place.hand_index
		new_hands[place.hand_index] = hand
		new_items[place.hand_index] = held_items[index]
		if(index == active_hand_index)
			active_index = place.hand_index
	hand_bodyparts = new_hands
	held_items = new_items
	active_hand_index = active_index
	return TRUE

/mob/living/carbon/proc/resize_hand_inventory(hand_count)
	if(length(held_items) == hand_count && length(hand_bodyparts) == hand_count)
		return
	if(hand_count < length(held_items))
		for(var/index in length(held_items) to (hand_count + 1) step -1)
			dropItemToGround(held_items[index], TRUE)
	hand_bodyparts.len = hand_count
	held_items.len = hand_count
	if(active_hand_index > hand_count)
		active_hand_index = 1
	hud_used?.build_hand_slots()

/mob/living/carbon/proc/grow_limb_in_slot(slot_id, add_scar = FALSE, noheal = FALSE)
	if(!limb_slots?[slot_id] || limbs_by_id[slot_id])
		return FALSE
	var/obj/item/bodypart/part = newBodyPart(slot_id, FALSE, FALSE)
	if(!part)
		return FALSE
	if(add_scar)
		if(!noheal)
			part.brute_dam = 0
			part.burn_dam = 0
			part.brutestate = 0
			part.burnstate = 0
		var/datum/scar/scar = new
		var/datum/wound/loss/loss = new
		scar.generate(part, loss)
		qdel(loss)
	part.native_limb = TRUE
	if(!part.attach_limb(src, TRUE, slot_id))
		if(!QDELETED(part) && !part.owner && !part.loc)
			qdel(part)
		return FALSE
	if(!extra_limb_slots?[slot_id] && dna?.species && (ROBOTIC_LIMBS in dna.species.species_traits))
		part.change_bodypart_status(BODYPART_HYBRID, FALSE, TRUE)
	return TRUE
