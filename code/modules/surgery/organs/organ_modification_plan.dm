// Короткоживущий снимок выбора: расчёт комплектации и установка принадлежат одной операции.
/datum/body_modification_plan
	var/datum/body_modification_catalogue/catalogue
	var/datum/preferences/preferences
	var/datum/species/preferred_species
	var/list/selected_organs
	var/list/selected_implants
	var/list/selected_quirks
	var/list/selected_placements
	var/list/allowed_placement_limbs

/datum/body_modification_plan/New(datum/preferences/choices)
	..()
	catalogue = GLOB.body_modifications
	preferences = choices
	preferred_species = choices.pref_species
	selected_organs = islist(choices.organ_mods) ? choices.organ_mods.Copy() : list()
	selected_implants = islist(choices.implant_mods) ? choices.implant_mods.Copy() : list()
	selected_quirks = islist(choices.all_quirks) ? choices.all_quirks.Copy() : list()
	selected_placements = choices.valid_organ_placements()
	allowed_placement_limbs = list()
	for(var/slot in selected_placements)
		var/limb_id = check_zone(selected_placements[slot])
		if(choices.organ_placement_limb_available(limb_id, preferred_species))
			allowed_placement_limbs[limb_id] = TRUE

/datum/body_modification_plan/Destroy()
	catalogue = null
	preferences = null
	preferred_species = null
	selected_organs = null
	selected_implants = null
	selected_quirks = null
	selected_placements = null
	allowed_placement_limbs = null
	return ..()

/datum/body_modification_plan/proc/apply(mob/living/carbon/human/character)
	if(!length(selected_organs) && !length(selected_implants) && !length(selected_placements))
		return TRUE
	if(QDELETED(character) || character.applying_body_mods)
		return FALSE
	var/datum/species/body_species = character.dna?.species
	character.applying_body_mods = TRUE
	. = body_species?.is_active_on(character) && apply_body_mod_plan(character, body_species)
	if(!QDELETED(character))
		character.applying_body_mods = FALSE

// Ограничения выбора зафиксированы заранее; физический разъём проверяется после каждого внешнего вызова.
/datum/body_modification_plan/proc/placement_limb_available(limb_id, mob/living/carbon/human/body)
	var/datum/limb_slot/limb = body.limb_slots?[limb_id]
	return allowed_placement_limbs[limb_id] && limb && limb.zone == limb_id && limb.allow_modules && !length(limb.aliases)

// Обработчик может забрать или удалить исходный орган уже при извлечении.
/datum/organ_placement/starting
	var/previous_slot
	var/previous_damage

/datum/organ_placement/starting/New(obj/item/organ/installed)
	..()
	previous_slot = installed.slot
	previous_damage = installed.damage

// Сначала возвращаем тот же экземпляр. Штатная замена допустима только в пустое место того же тела.
/datum/organ_placement/starting/finish(mob/living/carbon/body, datum/species/expected_species, atom/fallback, committed, drop_if_replaced)
	. = ..()
	if(committed || !expected_species?.is_active_on(body) || previous_slot == ORGAN_SLOT_BRAIN || body.getorganslot(previous_slot))
		return
	var/native_type = expected_species.resolve_organ_type(previous_slot)
	if(!native_type)
		return
	var/obj/item/organ/stock = body.grow_organ_in_slot(previous_slot, native_type, null, special = TRUE)
	if(stock?.installed_in(body) && stock.organ_origin == ORGAN_ORIGIN_SPECIES)
		stock.setOrganDamage(previous_damage)

// Учёт происхождения защищает даже трансплантат того же типа, что и в редакторе.
/datum/body_modification_plan/proc/apply_organ_mod(mob/living/carbon/human/character, datum/species/body_species, organ_type, slot, modification_type, list/pending_grants, list/issued_items)
	RETURN_TYPE(/obj/item/organ)
	var/list/group = catalogue.body_mod_organ_group(slot, body_species)
	if(!body_species?.is_active_on(character) || !ispath(organ_type, /obj/item/organ) || (slot && !group?["anchor"] && !group?["additional"] && !body_species.resolve_organ_type(slot)))
		return null
	var/obj/item/organ/previous = slot ? character.getorganslot(slot) : null
	if(previous)
		if(previous.slot != slot || previous.contains_identity() || (previous.organ_origin != ORGAN_ORIGIN_SPECIES && previous.organ_origin != ORGAN_ORIGIN_PREFERENCES))
			return null
		if(previous.type == organ_type && previous.organ_modification == modification_type)
			return previous.apply_starting_preferences(character, preferences) && body_species.is_active_on(character) && previous.installed_in(character) ? previous : null
	var/obj/item/organ/candidate = new organ_type()
	if(QDELETED(candidate) || candidate.owner || candidate.loc)
		return null
	// Дополнительная часть комплекта получает адрес в Initialize(). Уже выданную деталь не пересоздаём.
	if(!slot && body_species.is_active_on(character))
		var/obj/item/organ/installed = character.getorganslot(candidate.slot)
		if(installed?.type == organ_type && installed.organ_origin == ORGAN_ORIGIN_PREFERENCES && installed.installed_in(character))
			candidate.discard_unclaimed()
			return installed
	if(modification_type && !candidate.apply_organ_modification(modification_type))
		candidate.discard_unclaimed()
		return null
	var/datum/organ_placement/starting/restore
	var/atom/fallback
	if(body_species.is_active_on(character) && (!slot || (candidate.slot == slot && character.getorganslot(slot) == previous)) && body_species.can_grow_organ(character, candidate.slot, organ_type) && candidate.can_install_automatically(character, previous))
		// Сохраняем вытесняемый орган до проверки скидки. Сигнал извлечения может занять освободившееся место.
		if(pending_grants && previous)
			fallback = character.drop_location()
			restore = new(previous)
			previous.Remove(TRUE)
		if(!restore || (body_species.is_active_on(character) && !QDELETED(candidate) && !candidate.loc && body_species.can_grow_organ(character, slot, organ_type) && candidate.can_install_automatically(character)))
			candidate.organ_origin = ORGAN_ORIGIN_PREFERENCES
			candidate.apply_starting_preferences(character, preferences)
	var/installed_here = !QDELETED(candidate) && body_species.is_active_on(character) && candidate.installed_in(character) && candidate.organ_origin == ORGAN_ORIGIN_PREFERENCES
	if(pending_grants && installed_here)
		pending_grants[candidate] = restore
	else if(restore)
		restore.finish(character, body_species, fallback, FALSE, FALSE)
		qdel(restore)
	if(QDELETED(candidate))
		return null
	if(!candidate.owner)
		candidate.organ_origin = ORGAN_ORIGIN_TRANSPLANT
		candidate.discard_unclaimed(character?.drop_location())
	// Пересадка внутри Insert() прерывает установку, но уже выданный физический предмет остаётся в расходах.
	if(issued_items && !installed_here && !QDELETED(candidate))
		issued_items += candidate
	return installed_here ? candidate : null

// В счёт входят только детали предыдущих выдач. После операции снимок больше не нужен.
/datum/body_modification_plan/proc/installed_body_mod_grants(mob/living/carbon/human/body, datum/species/form)
	var/list/grants = list()
	var/list/anatomy = body.installed_anatomy()
	for(var/slot in anatomy)
		var/obj/item/item = anatomy[slot]
		if(QDELETED(item))
			continue
		var/modification_type
		if(isorgan(item))
			var/obj/item/organ/organ = item
			if(organ.organ_origin != ORGAN_ORIGIN_PREFERENCES || organ.slot != slot || !organ.installed_in(body))
				continue
			modification_type = organ.organ_modification
		else if(!body.get_organ_socket(slot)?.granted_by_species || form.resolve_organ_socket(slot)?.socket.item_type == item.type)
			continue
		var/list/group = catalogue.body_mod_organ_group(slot, form)
		for(var/list/option as anything in group?["options"])
			if(option["cost"] > 0 && option["path"] == item.type && option["modification"] == modification_type)
				grants += list(list("slot" = slot, "option" = option, "cost" = option["cost"], "grants" = list(item)))
				break
	// У парной детали могут остаться оба адреса или только один. Цена всего набора одна.
	for(var/id in GLOB.body_modifications.implants)
		var/list/option = catalogue.body_mod_implant_option(id)
		if(!option["organ"] || option["cost"] <= 0)
			continue
		var/list/parts
		for(var/role in option["slots"])
			var/obj/item/organ/organ = anatomy[role]
			if(istype(organ) && organ.organ_origin == ORGAN_ORIGIN_PREFERENCES && (organ.type in option["paths"]) && organ.installed_in(body))
				LAZYOR(parts, organ)
		if(length(parts))
			grants += list(list("option" = option, "cost" = option["cost"], "grants" = parts))
	return grants

// Сверяем прежнюю покупку с заказом до первого сигнала. Замена в том же месте оплачивается вместо старой детали.
/datum/body_modification_plan/proc/reserve_body_mod_grants(mob/living/carbon/human/body, datum/species/form, list/steps, list/discounts, balance)
	var/list/reserved = installed_body_mod_grants(body, form)
	var/list/savings
	for(var/list/grant as anything in reserved)
		var/slot = grant["slot"]
		if(slot && discounts?[slot])
			continue
		var/list/matching
		for(var/list/step as anything in steps)
			if(slot ? step["slot"] == slot : step["option"] == grant["option"])
				matching = step
				break
		if(!matching)
			balance -= grant["cost"]
			if(balance < 0)
				return null
		else
			var/list/option = matching["option"]
			var/list/old_option = grant["option"]
			if(old_option["path"] != option["path"] || old_option["modification"] != option["modification"])
				matching["replaces"] = grant
				if(grant["cost"] > matching["cost"])
					LAZYADD(savings, list(matching))
				continue
			matching["existing"] = grant["grants"]
			matching["cost"] = 0
	// Удешевление оплаченного места проверяем до покупок, для которых нужны эти очки.
	if(length(savings))
		steps -= savings
		steps.Insert(1, savings)
	return reserved

/datum/body_modification_plan/proc/body_mod_grant_present(mob/living/carbon/human/body, list/existing, slot)
	if(!length(existing))
		return FALSE
	for(var/obj/item/item as anything in existing)
		if(QDELETED(item))
			return FALSE
		if(isorgan(item))
			var/obj/item/organ/organ = item
			if(organ.organ_origin != ORGAN_ORIGIN_PREFERENCES || !organ.installed_in(body))
				return FALSE
		else if(body.get_anatomy_item(slot) != item || !body.get_organ_socket(slot)?.granted_by_species)
			return FALSE
	return TRUE

// Фиксируем разрешённые варианты и места до первого сигнала. Настройки могут измениться прямо во время установки.
/datum/body_modification_plan/proc/apply_body_mod_plan(mob/living/carbon/human/character, datum/species/body_species)
	var/balance = ORGAN_MODIFICATION_BUDGET - catalogue.organ_modifications_cost(selected_organs, selected_implants, body_species, selected_quirks, preferred_species)
	if(balance < 0 || catalogue.organ_modifications_cost(selected_organs, selected_implants, preferred_species, selected_quirks, preferred_species) > ORGAN_MODIFICATION_BUDGET)
		return FALSE
	var/list/steps = list()
	var/list/discounts
	var/complete = TRUE
	for(var/slot in selected_organs)
		var/list/option = catalogue.body_mod_organ_option_for_body(slot, selected_organs[slot], body_species, preferred_species)
		if(!option)
			complete = FALSE
			continue
		if(option["cost"] < 0)
			LAZYSET(discounts, slot, option)
		else if(option["path"] || option["remove"])
			steps += list(list("slot" = slot, "option" = option, "cost" = option["cost"]))
	for(var/implant_id in selected_implants)
		var/list/option = catalogue.body_mod_implant_option(implant_id)
		if(!option?["path"] || catalogue.body_mod_implant_locked(option, preferred_species, selected_quirks) || catalogue.body_mod_implant_locked(option, body_species, selected_quirks))
			complete = FALSE
			continue
		steps += list(list("option" = option, "cost" = option["organ"] ? option["cost"] : 0))
	var/list/placements = selected_placements.Copy()
	var/list/placement_types = list()
	for(var/slot in placements)
		var/datum/body_modification/metadata = catalogue.relocatable_organ(slot, body_species, preferred_species, selected_organs, selected_implants, selected_quirks)
		if(metadata && metadata == catalogue.relocatable_organ(slot, preferred_species, preferred_species, selected_organs, selected_implants, selected_quirks))
			placement_types[slot] = metadata.item_type
		else
			complete = FALSE

	var/list/reserved = reserve_body_mod_grants(character, body_species, steps, discounts, balance)
	if(isnull(reserved))
		return FALSE
	return apply_body_mod_steps(character, body_species, steps, discounts, reserved, placements, placement_types) && complete

/datum/body_modification_plan/proc/apply_body_mod_steps(mob/living/carbon/human/character, datum/species/body_species, list/steps, list/discounts, list/reserved, list/placements, list/placement_types)
	var/complete = TRUE
	var/extra_points = 0
	// Скидка привязана к конкретному выданному предмету, а не только к типу или наличию разъёма.
	for(var/slot in discounts)
		var/list/option = discounts[slot]
		var/list/group = catalogue.body_mod_organ_group(slot, body_species)
		if(!group?["socket_type"] || !apply_anatomy_device(character, body_species, slot, option) || !body_species.is_active_on(character))
			return FALSE
		var/obj/item/device = character.get_anatomy_item(slot)
		if(QDELETED(device) || device.type != option["path"])
			return FALSE
		discounts[slot] = device
		extra_points -= option["cost"]

	var/remaining = remaining_body_mod_points(reserved)
	var/list/expected = list()
	var/list/implants = list()
	var/list/pending_grants = length(discounts) || length(reserved) ? list() : null
	var/atom/fallback = character.drop_location()
	for(var/list/step as anything in steps)
		// Без скидки сразу подтверждаем возврат за предыдущую замену, пока не потратили его на следующую.
		if(!length(discounts) && length(pending_grants))
			if(!finish_body_mod_grants(character, body_species, reserved, steps, discounts, pending_grants, fallback, extra_points))
				complete = FALSE
			remaining = remaining_body_mod_points(reserved + steps)
		if(!body_species.is_active_on(character) || !body_discounts_installed(character, discounts))
			complete = FALSE
			break
		var/list/option = step["option"]
		var/slot = step["slot"]
		// Между шагами прежний предмет может уйти другому владельцу. Бесплатную копию не выдаём.
		var/list/existing = step["existing"]
		var/list/replaced = step["replaces"]
		var/list/obj/item/previous = replaced?["grants"]
		if((replaced && !body_mod_grant_present(character, previous, slot)) || (slot && existing && !body_mod_grant_present(character, existing, slot)))
			complete = FALSE
			continue
		var/credit = replaced?["cost"] || 0
		if(step["cost"] > 0 && step["cost"] > remaining + extra_points + credit)
			complete = FALSE
			continue
		var/list/obj/item/issued_items
		if(pending_grants && step["cost"] > 0)
			issued_items = list()
			step["grants"] = issued_items
		if(slot)
			if(catalogue.body_mod_organ_option_for_body(slot, option["id"], body_species, preferred_species) != option)
				complete = FALSE
				continue
			if(option["remove"])
				var/obj/item/organ/current = character.getorganslot(slot)
				if(current && (current.organ_origin == ORGAN_ORIGIN_SPECIES || current.organ_origin == ORGAN_ORIGIN_PREFERENCES) && !current.contains_identity())
					current.Remove(TRUE)
					if(!QDELETED(current))
						current.discard_unclaimed(fallback)
				if(replaced && QDELETED(current))
					remaining += credit
				expected[slot] = null
				continue
			var/list/group = catalogue.body_mod_organ_group(slot, body_species)
			if(group?["socket_type"])
				if(!apply_anatomy_device(character, body_species, slot, option, issued_items) || !body_species.is_active_on(character))
					if(length(issued_items) && !QDELETED(issued_items[1]))
						remaining -= step["cost"]
					complete = FALSE
					continue
				var/obj/item/device = character.get_anatomy_item(slot)
				if(QDELETED(device) || device.type != option["path"])
					complete = FALSE
					continue
				expected[slot] = device
				if(issued_items)
					issued_items |= device
					if(step["cost"] > remaining || length(pending_grants))
						pending_grants[device] = null
				if(replaced && (!length(previous) || QDELETED(previous[1])))
					remaining += credit
				remaining -= step["cost"]
				continue
		else if(catalogue.body_mod_implant_locked(option, body_species, selected_quirks))
			complete = FALSE
			continue
		else if(!option["organ"])
			var/obj/item/implant/implant = apply_starting_implant(character, body_species, option["path"])
			if(implant)
				implants += implant
			else
				complete = FALSE
			continue

		// У независимых частей общая цена. Полностью отклонённый комплект очков не расходует.
		var/list/paths = slot ? list(option["path"]) : option["paths"]
		var/installed = FALSE
		for(var/organ_type in paths)
			if(!body_species.is_active_on(character) || !body_discounts_installed(character, discounts) || (!slot && existing && !body_mod_grant_present(character, existing, slot)))
				complete = FALSE
				break
			// Временно сохраняем и деталь, чья прежняя цена нужна для покупки замены.
			var/conditional = step["cost"] > 0 && (step["cost"] > remaining || length(pending_grants))
			var/obj/item/organ/organ = apply_organ_mod(character, body_species, organ_type, slot, option["modification"], conditional ? pending_grants : null, issued_items)
			if(!organ)
				complete = FALSE
				continue
			installed = TRUE
			expected[organ.slot] = organ
			if(replaced && (!length(previous) || QDELETED(previous[1]) || pending_grants?[organ]))
				remaining += credit
			if(existing)
				existing |= organ
			else if(issued_items)
				issued_items |= organ
		if(installed || length(issued_items))
			remaining -= step["cost"]

	if(length(placements) && body_species.is_active_on(character) && body_discounts_installed(character, discounts))
		if(!apply_organ_placements(character, body_species, placements, placement_types, expected))
			complete = FALSE
	if(length(pending_grants) && !finish_body_mod_grants(character, body_species, reserved, steps, discounts, pending_grants, fallback, extra_points))
		return FALSE
	return complete && body_species.is_active_on(character) && body_discounts_installed(character, discounts) && body_mods_installed(character, expected, implants, placements)

// Прежние покупки занимают очки целиком, даже если без батареи уже превышают бюджет.
/datum/body_modification_plan/proc/remaining_body_mod_points(list/reserved)
	. = ORGAN_MODIFICATION_BUDGET
	for(var/list/grant as anything in reserved)
		for(var/obj/item/item as anything in grant["grants"])
			if(!QDELETED(item))
				. -= grant["cost"]
				break

// До удаления каждого оригинала проверяем оплату именно этой замены. Сигнал удаления может отозвать скидку или отменить возврат очков.
/datum/body_modification_plan/proc/finish_body_mod_grants(mob/living/carbon/human/body, datum/species/form, list/reserved, list/steps, list/discounts, list/pending, atom/fallback, extra_points)
	for(var/obj/item/organ/issued in pending)
		var/datum/organ_placement/starting/restore = pending[issued]
		if(!restore)
			continue
		if(!form.is_active_on(body) || QDELETED(issued) || !issued.installed_in(body) || issued.organ_origin != ORGAN_ORIGIN_PREFERENCES || issued.contains_identity())
			continue
		var/available = body_discounts_installed(body, discounts) ? extra_points : 0
		if(!(issued in unpaid_body_mods(reserved, steps, available, restore.organ)))
			restore.finish(body, form, fallback, TRUE, FALSE)
	// После сигналов опираемся только на фактически исчезнувшие предметы.
	var/discounts_valid = form.is_active_on(body) && body_discounts_installed(body, discounts)
	var/list/unpaid = unpaid_body_mods(reserved, steps, discounts_valid ? extra_points : 0)
	for(var/obj/item/item as anything in pending)
		if(!isorgan(item))
			if((item in unpaid) && form.is_active_on(body))
				var/datum/component/organ_socket/socket = body.get_organ_socket(unpaid[item])
				socket?.cancel_starting_item(body, form, item)
			continue
		var/obj/item/organ/issued = item
		var/datum/organ_placement/starting/restore = pending[issued]
		var/ours = form.is_active_on(body) && !QDELETED(issued) && issued.installed_in(body) && issued.organ_origin == ORGAN_ORIGIN_PREFERENCES && !issued.contains_identity()
		if(ours && (issued in unpaid))
			issued.Remove(TRUE)
			if(!QDELETED(issued))
				issued.discard_unclaimed(fallback)
		if(restore)
			if(!ours || (issued in unpaid))
				restore.finish(body, form, fallback, FALSE, FALSE)
			qdel(restore)
	pending.Cut()
	return discounts_valid && !length(unpaid)

// Сначала оплачиваем уцелевшие покупки, затем распределяем остаток между новыми наборами.
/datum/body_modification_plan/proc/unpaid_body_mods(list/reserved, list/steps, extra_points, obj/item/organ/retiring)
	var/list/unpaid = list()
	var/remaining = remaining_body_mod_points(reserved) + extra_points
	for(var/list/step as anything in steps)
		var/list/grants = step["grants"]
		for(var/obj/item/item as anything in grants)
			if(QDELETED(item))
				continue
			var/cost = step["cost"]
			var/list/replaced = step["replaces"]
			// До подтверждения учитывать разницу цен можно только для вытесняемого сейчас экземпляра.
			if(replaced && !QDELETED(retiring) && retiring == replaced["grants"][1] && !retiring.owner && !retiring.loc && !retiring.contains_identity())
				cost -= replaced["cost"]
			if(cost <= 0 || cost <= remaining)
				remaining -= cost
			else if(isorgan(item))
				unpaid += grants
			else
				unpaid[item] = step["slot"]
			break
	return unpaid

/datum/body_modification_plan/proc/apply_starting_implant(mob/living/carbon/human/character, datum/species/body_species, implant_type)
	RETURN_TYPE(/obj/item/implant)
	var/obj/item/implant/implant = locate(implant_type) in character.implants
	if(implant)
		return implant
	implant = new implant_type
	if(QDELETED(implant) || implant.imp_in || implant.loc)
		return null
	if(body_species.is_active_on(character))
		implant.implant(character, null, TRUE, TRUE, preserve = TRUE)
	if(QDELETED(implant))
		return null
	if(implant.imp_in == character)
		return implant
	if(!implant.imp_in && !implant.loc)
		qdel(implant)
	return null

/datum/body_modification_plan/proc/body_mods_installed(mob/living/carbon/human/body, list/expected, list/implants, list/placements)
	if(length(placements) && !body_placements_fit(body.dna.species, list()))
		return FALSE
	for(var/slot in expected)
		var/obj/item/item = expected[slot]
		if(body.get_anatomy_item(slot) != item)
			return FALSE
		if(!item)
			continue
		if(QDELETED(item))
			return FALSE
		if(isorgan(item))
			var/obj/item/organ/organ = item
			if(!organ.installed_in(body) || (organ.organ_origin != ORGAN_ORIGIN_PREFERENCES && organ.organ_origin != ORGAN_ORIGIN_SPECIES))
				return FALSE
			var/zone = placements[slot]
			if(zone)
				var/datum/organ_slot/place = body.dna.species.resolve_organ_socket(slot)
				var/obj/item/bodypart/limb = body.limbs_by_id?[check_zone(zone)]
				if(place?.zone != zone || place.limb_id != check_zone(zone) || QDELETED(limb) || limb.detaching || !organ.accessible_from_limb(limb, zone))
					return FALSE
			for(var/role in organ.limb_mount?.organ_slots)
				if(body.getorganslot(role) != organ)
					return FALSE
		else if(item.loc != body)
			return FALSE
	for(var/obj/item/implant/implant as anything in implants)
		if(QDELETED(implant) || implant.imp_in != body || !(implant in body.implants))
			return FALSE
	return TRUE

/datum/body_modification_plan/proc/body_discounts_installed(mob/living/carbon/human/body, list/discounts)
	for(var/slot in discounts)
		var/obj/item/device = discounts[slot]
		var/datum/component/organ_socket/socket = body.get_organ_socket(slot)
		if(QDELETED(device) || device.loc != body || QDELETED(socket) || socket.item != device || !socket.granted_by_species)
			return FALSE
	return TRUE

// Схема помнит хирургический адрес даже после извлечения органа. Учитываем и пустые перенесённые места.
/datum/body_modification_plan/proc/body_placements_fit(datum/species/form, list/changes)
	var/datum/species/stock = GLOB.species_datums[form.id]
	if(stock?.type != form.type)
		stock = preferred_species
	var/list/occupied = list()
	for(var/slot in changes)
		var/zone = changes[slot]
		if(zone in occupied)
			return FALSE
		occupied += zone
	var/list/slots = form.organ_slots()
	for(var/slot in slots)
		if(changes[slot])
			continue
		var/datum/organ_slot/place = slots[slot]
		if(!istype(place.socket, /datum/organ_socket/optional))
			var/stock_type = stock?.resolve_organ_type(slot)
			var/datum/body_modification/native = stock_type ? GLOB.body_modifications.declarations[stock_type] : null
			if(!length(native?.placement_zones) || place.zone == stock.resolve_organ_zone(slot, stock_type))
				continue
		if(place.zone in occupied)
			return FALSE
		occupied += place.zone
	return length(occupied) <= MAX_ORGAN_RELOCATIONS

// Перемещаем только реально выданные органы. Трансплантат, общий прототип и схема настроек остаются у владельцев.
/datum/body_modification_plan/proc/apply_organ_placements(mob/living/carbon/human/body, datum/species/form, list/selected, list/placement_types, list/expected)
	if(form == preferred_species || form == preferences?.pref_species || form == GLOB.species_datums[form.id] || !form.is_active_on(body))
		return FALSE
	var/complete = TRUE
	var/list/changes = list()
	for(var/slot in selected)
		if(!form.is_active_on(body))
			return FALSE
		var/zone = selected[slot]
		var/limb_id = check_zone(zone)
		var/obj/item/bodypart/limb = body.limbs_by_id?[limb_id]
		if(QDELETED(limb) || limb.detaching || limb.owner != body || limb.body_zone != limb_id || !placement_limb_available(limb_id, body))
			complete = FALSE
			continue
		var/obj/item/organ/organ = body.getorganslot(slot)
		if(QDELETED(organ) || !organ.installed_in(body) || organ.slot != slot || organ.contains_identity() || (organ.organ_origin != ORGAN_ORIGIN_SPECIES && organ.organ_origin != ORGAN_ORIGIN_PREFERENCES))
			complete = FALSE
			continue
		var/datum/body_modification/metadata = GLOB.body_modifications.declarations[organ.type]
		if(!metadata || placement_types[slot] != organ.type || !(zone in metadata.placement_zones))
			complete = FALSE
			continue
		var/datum/organ_slot/place = form.resolve_organ_socket(slot)
		var/native_type = form.resolve_organ_type(slot)
		var/datum/body_modification/native = native_type ? GLOB.body_modifications.declarations[native_type] : null
		if(native_type ? !(zone in native?.placement_zones) : (place && (!istype(place.socket, /datum/organ_socket/optional) || !place.socket.accepts(organ))))
			complete = FALSE
			continue
		if(expected[slot] && expected[slot] != organ)
			complete = FALSE
			continue
		expected[slot] = organ
		changes[slot] = zone
	// Проверяем итог до первой записи, чтобы разрешить взаимный обмен местами и исключить наложение при отказе.
	if(!body_placements_fit(form, changes))
		return FALSE
	for(var/slot in changes)
		var/zone = changes[slot]
		var/limb_id = check_zone(zone)
		var/obj/item/organ/organ = expected[slot]
		var/datum/organ_slot/place = form.resolve_organ_socket(slot)
		if(place && place.zone == zone && place.limb_id == limb_id && organ.zone == zone)
			continue
		var/datum/organ_socket/socket = place?.socket
		if(!socket)
			socket = new /datum/organ_socket/optional(accepted_types = list(organ.type))
		form.set_organ_socket(slot, socket, limb_id, zone)
		organ.apply_species_zone(body)
		if(organ.zone != zone || !organ.installed_in(body))
			complete = FALSE
	for(var/obj/item/organ/linked as anything in body.internal_organs)
		if(linked.associated_slot && changes[linked.associated_slot])
			linked.apply_species_zone(body)
	return complete

// Меняем только штатную съёмную деталь; чужой трансплантат и его личность сохраняются.
/datum/body_modification_plan/proc/apply_anatomy_device(mob/living/carbon/human/body, datum/species/form, slot, list/option, list/issued_items)
	if(!form?.is_active_on(body) || catalogue.body_mod_organ_locked(slot, form))
		return FALSE
	var/datum/organ_socket/socket = form.resolve_organ_socket(slot)?.socket
	return !!socket?.replace_starting_item(body, slot, option["path"], issued_items)
