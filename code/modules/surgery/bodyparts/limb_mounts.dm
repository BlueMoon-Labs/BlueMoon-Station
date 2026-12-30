// Гнездо принадлежит конкретному протезу. Тело индексирует занятые гнёзда по устойчивому ID места.
/obj/item/bodypart
	var/list/module_sockets
	var/list/stored_sockets
	var/detaching = FALSE

/mob/living/carbon
	var/list/limb_modules

/obj/item/organ
	// Автоматический монтаж нужен только органам, для которых предусмотрено физическое гнездо.
	var/limb_socket
	var/datum/limb_mount/limb_mount

/obj/item/implant
	var/datum/limb_mount/limb_mount

// До установки сохраняем точные цели выбора. После неё остаются только адреса и один предмет.
/datum/limb_mount
	var/obj/item/module
	var/primary_id
	var/paired_id
	var/socket_id
	var/list/organ_slots
	var/list/expected_parts
	var/list/expected_modules
	var/installing = FALSE
	var/installed = FALSE

/datum/limb_mount/Destroy()
	module = null
	expected_parts = null
	expected_modules = null
	organ_slots = null
	return ..()

/obj/item/bodypart/proc/accepts_module(obj/item/module, socket_id)
	var/allowed_type = module_sockets?[socket_id]
	return allowed_type && !QDELETED(module) && istype(module, allowed_type)

/obj/item/bodypart/proc/module_at(socket_id)
	RETURN_TYPE(/obj/item)
	if(owner && owner.limbs_by_id?[limb_slot_id] == src)
		return owner.limb_modules?[limb_slot_id]?[socket_id]

// Один предмет может занимать одноимённые гнёзда двух связанных частей.
/obj/item/proc/plan_limb_mount(obj/item/bodypart/part, socket_id)
	return null

/obj/item/organ/plan_limb_mount(obj/item/bodypart/part, socket_id)
	if(QDELETED(src) || QDELETED(part) || QDELETED(part.owner) || !limb_socket || owner || limb_mount || !can_insert_into_zone(part.body_zone, part.owner))
		return null
	var/list/roles = get_organ_slots()
	var/datum/limb_mount/plan = new
	if(!plan.select_parts(src, part, socket_id, length(roles) > 1))
		qdel(plan)
		return null
	// Дополнительное гнездо или вторая пара рук не перехватывают штатную роль.
	if(socket_id == limb_socket && part.owner.anatomy_limb_id(slot, part.body_zone) == part.limb_slot_id)
		plan.organ_slots = roles
		var/datum/species/form = part.owner.dna?.species
		for(var/role in roles)
			var/datum/organ_slot/place = form?.resolve_organ_socket(role)
			var/mapped_id = place?.limb_id
			if(mapped_id && !plan.expected_parts[mapped_id])
				plan.organ_slots = list()
				break
	else
		plan.organ_slots = list()
	return plan

/obj/item/implant/plan_limb_mount(obj/item/bodypart/part, socket_id)
	if(QDELETED(src) || QDELETED(part) || QDELETED(part.owner) || imp_in || limb_mount || !part.owner.can_be_implanted() || !can_be_implanted_in(part.owner))
		return null
	var/datum/limb_mount/plan = new
	if(!plan.select_parts(src, part, socket_id, FALSE))
		qdel(plan)
		return null
	return plan

/datum/limb_mount/proc/select_parts(obj/item/item, obj/item/bodypart/part, socket, paired)
	var/mob/living/carbon/body = part?.owner
	if(QDELETED(body) || QDELETED(part) || part.detaching || !part.accepts_module(item, socket) || body.limbs_by_id?[part.limb_slot_id] != part)
		return FALSE
	var/datum/limb_slot/place = body.limb_slots[part.limb_slot_id]
	if(!place?.allow_modules)
		return FALSE
	module = item
	socket_id = socket
	primary_id = part.limb_slot_id
	expected_parts = list()
	expected_parts[primary_id] = part
	if(paired)
		paired_id = place.paired_id
		var/datum/limb_slot/partner = body.limb_slots[paired_id]
		var/obj/item/bodypart/other = body.limbs_by_id[paired_id]
		if(!partner?.allow_modules || partner.paired_id != primary_id || QDELETED(other) || other == part || other.owner != body || other.detaching || !other.accepts_module(item, socket))
			return FALSE
		expected_parts[paired_id] = other
	expected_modules = list()
	for(var/id in expected_parts)
		expected_modules[id] = body.limb_modules?[id]?[socket_id]
	return TRUE

// Замена допустима только для извлекаемых органов. Обычный имплант использует свои правила слияния.
/datum/limb_mount/proc/matches(mob/living/carbon/body, replace_current = FALSE, cleared = FALSE)
	if(QDELETED(src) || QDELETED(body) || QDELETED(module) || installed || !length(expected_parts))
		return FALSE
	for(var/id in expected_parts)
		var/obj/item/bodypart/part = expected_parts[id]
		var/datum/limb_slot/place = body.limb_slots?[id]
		if(QDELETED(part) || part.detaching || part.owner != body || body.limbs_by_id?[id] != part || !place?.allow_modules || !part.accepts_module(module, socket_id))
			return FALSE
		if(paired_id && place.paired_id != (id == primary_id ? paired_id : primary_id))
			return FALSE
		var/obj/item/organ/previous = part.module_at(socket_id)
		if(previous != (cleared ? null : expected_modules[id]))
			return FALSE
		if(previous && (!replace_current || !istype(previous) || QDELETED(previous) || previous.owner != body || (previous.organ_flags & ORGAN_UNREMOVABLE)))
			return FALSE
	for(var/role in organ_slots)
		var/obj/item/organ/previous = body.getorganslot(role)
		if(previous && (!replace_current || (previous != expected_modules[primary_id] && previous != expected_modules[paired_id])))
			return FALSE
	return TRUE

/datum/limb_mount/proc/replacements()
	. = list()
	for(var/id in expected_modules)
		if(expected_modules[id])
			. |= expected_modules[id]

/datum/limb_mount/proc/approve(mob/living/carbon/body, replace_current = FALSE)
	SHOULD_CALL_PARENT(TRUE)
	if(installing || !matches(body, replace_current))
		return FALSE
	installing = TRUE
	var/atom/previous_location = module.loc
	var/denied = SEND_SIGNAL(body, COMSIG_CARBON_CHECK_LIMB_MODULE, module, expected_parts[primary_id], socket_id, expected_parts[paired_id]) & COMPONENT_DENY_LIMB_MODULE
	if(QDELETED(src))
		return FALSE
	installing = FALSE
	return !denied && matches(body, replace_current) && module.loc == previous_location

/datum/limb_mount/proc/connect(mob/living/carbon/body)
	if(!matches(body, cleared = TRUE))
		return FALSE
	for(var/id in expected_parts)
		var/list/modules = body.limb_modules?[id]
		if(!modules)
			modules = list()
			LAZYSET(body.limb_modules, id, modules)
		modules[socket_id] = module
	expected_parts = null
	expected_modules = null
	installed = TRUE
	return TRUE

/datum/limb_mount/proc/disconnect(mob/living/carbon/body)
	SHOULD_CALL_PARENT(TRUE)
	if(!installed || !body)
		return
	installed = FALSE
	for(var/id in list(primary_id, paired_id))
		var/list/modules = body.limb_modules?[id]
		if(modules?[socket_id] != module)
			continue
		modules -= socket_id
		if(!length(modules))
			LAZYREMOVE(body.limb_modules, id)
	SEND_SIGNAL(body, COMSIG_CARBON_LIMB_MODULE_REMOVED, module, primary_id, socket_id, paired_id)

/datum/limb_mount/proc/parts(mob/living/carbon/body)
	. = list()
	if(!installed || QDELETED(body))
		return
	var/obj/item/bodypart/primary = body.limbs_by_id?[primary_id]
	if(primary?.module_at(socket_id) == module)
		. += primary
	var/obj/item/bodypart/other = body.limbs_by_id?[paired_id]
	if(other?.module_at(socket_id) == module)
		. += other

// Сохраняем опоры установленного модуля на время выбора и работы. Утрата второй руки допустима
// до начала операции, но замена любой из опор после выбора отменяет конкретное вмешательство.
/datum/limb_mount/proc/capture_anchors(mob/living/carbon/body)
	return list(src, body.limbs_by_id?[primary_id], body.limbs_by_id?[paired_id])

/datum/limb_mount/proc/matches_anchors(mob/living/carbon/body, list/anchors)
	if(QDELETED(src) || !installed || QDELETED(module) || QDELETED(body) || !anchors || anchors[1] != src)
		return FALSE
	var/obj/item/bodypart/primary = body.limbs_by_id?[primary_id]
	if(QDELETED(primary) || primary != anchors[2] || primary.detaching || primary.module_at(socket_id) != module)
		return FALSE
	if(!paired_id)
		return TRUE
	var/obj/item/bodypart/other = body.limbs_by_id?[paired_id]
	return other == anchors[3] && (!other || (!QDELETED(other) && !other.detaching && other.module_at(socket_id) == module))

// При нескольких подходящих гнёздах сохраняем каждую пару до ответа хирурга.
/obj/item/proc/choose_limb_mount(obj/item/bodypart/part, mob/user, replace_current = FALSE)
	RETURN_TYPE(/datum/limb_mount)
	if(QDELETED(part) || QDELETED(part.owner))
		return null
	var/mob/living/carbon/body = part.owner
	var/list/options = list()
	var/index = 0
	for(var/socket in part.module_sockets)
		index++
		var/datum/limb_mount/plan = plan_limb_mount(part, socket)
		if(!plan)
			continue
		if(!plan.matches(body, replace_current))
			qdel(plan)
			continue
		var/list/replaced = plan.replacements()
		var/description = length(replaced) ? "заменить [jointext(replaced, ", ")]" : "свободно"
		options["Гнездо №[index] ([description])"] = plan
	if(!length(options))
		return null
	var/choice = length(options) == 1 ? options[1] : tgui_input_list(user, "Выберите гнездо для [src]", "Установка модуля", options)
	var/datum/limb_mount/selected = options[choice]
	if(!selected?.matches(body, replace_current))
		selected = null
	for(var/label in options)
		if(options[label] != selected)
			qdel(options[label])
	return selected

// Установку выполняет сам предмет. План привязан к одному вызову, включая отказ и слияние зарядов.
/obj/item/proc/install_limb_module(datum/limb_mount/plan, mob/user, special = FALSE, replace_current = FALSE)
	return FALSE

/obj/item/organ/install_limb_module(datum/limb_mount/plan, mob/user, special = FALSE, replace_current = FALSE)
	if(owner || limb_mount || QDELETED(plan) || plan.module != src)
		return FALSE
	var/obj/item/bodypart/part = plan.expected_parts?[plan.primary_id]
	var/mob/living/carbon/body = part?.owner
	if(!plan.matches(body, replace_current) || !can_insert_into_zone(part.body_zone, body))
		return FALSE
	limb_mount = plan
	var/old_zone = zone
	var/atom/previous_location = loc
	prepare_insert(body, part.body_zone)
	if(!QDELETED(src) && !owner && loc == previous_location && limb_mount == plan && !QDELETED(plan) && plan.matches(body, replace_current))
		Insert(body, special, drop_if_replaced = TRUE)
	if(!QDELETED(src) && owner == body && limb_mount == plan && !QDELETED(plan) && plan.installed)
		return TRUE
	if(!QDELETED(src) && !owner && (!limb_mount || limb_mount == plan))
		limb_mount = null
		prepare_insert(body, old_zone)
	return FALSE

/obj/item/implant/install_limb_module(datum/limb_mount/plan, mob/user, special = FALSE, replace_current = FALSE)
	if(imp_in || limb_mount || QDELETED(plan) || plan.module != src)
		return FALSE
	var/obj/item/bodypart/part = plan.expected_parts?[plan.primary_id]
	var/mob/living/carbon/body = part?.owner
	if(!plan.matches(body))
		return FALSE
	limb_mount = plan
	var/success = implant(body, user, special, preserve = TRUE)
	if(!QDELETED(src) && limb_mount == plan && !imp_in)
		limb_mount = null
	return success && !QDELETED(src) && !QDELETED(plan) && imp_in == body && plan.installed && limb_mount == plan

/obj/item/bodypart/proc/install_module(obj/item/item, socket_id, mob/user, special = FALSE)
	if(QDELETED(item) || QDELETED(owner))
		return FALSE
	var/datum/limb_mount/plan = item.plan_limb_mount(src, socket_id)
	if(!plan)
		return FALSE
	. = item.install_limb_module(plan, user, special)
	if(!QDELETED(plan) && !plan.installed)
		qdel(plan)

// Содержимое отделённой конечности сохраняет адрес гнезда до фактического извлечения.
/obj/item/bodypart/Exited(atom/movable/gone, atom/newLoc)
	. = ..()
	LAZYREMOVE(stored_sockets, gone)

/obj/item/bodypart/proc/detach_modules(mob/living/carbon/body)
	var/list/modules = body.limb_modules?[limb_slot_id]
	for(var/socket_id in modules?.Copy())
		var/obj/item/item = modules[socket_id]
		if(QDELETED(item) || !item.detach_limb_module(body, src))
			continue
		if(!QDELETED(item) && item.loc == src)
			LAZYSET(stored_sockets, item, socket_id)

/obj/item/proc/detach_limb_module(mob/living/carbon/body, obj/item/bodypart/part)
	return FALSE

/obj/item/organ/detach_limb_module(mob/living/carbon/body, obj/item/bodypart/part)
	if(owner != body || limb_mount?.primary_id != part.limb_slot_id)
		return FALSE
	if(QDELETED(part))
		Remove(TRUE)
		if(!QDELETED(src) && !owner)
			forceMove(body.drop_location())
	else
		transfer_to_limb(part, body)
	return TRUE

/obj/item/implant/detach_limb_module(mob/living/carbon/body, obj/item/bodypart/part)
	if(imp_in != body || limb_mount?.primary_id != part.limb_slot_id)
		return FALSE
	var/atom/fallback = body.drop_location()
	removed(body, TRUE, TRUE)
	if(!QDELETED(src) && !imp_in && !loc)
		forceMove(QDELETED(part) ? fallback : part)
	return TRUE

// При штатной замене сохраняются обе связи парного модуля и единственный набор подписок.
/obj/item/bodypart/proc/fits_installed_modules(mob/living/carbon/body, id)
	var/list/modules = body.limb_modules?[id]
	for(var/socket_id in modules)
		if(!accepts_module(modules[socket_id], socket_id))
			return FALSE
	return TRUE

// При исключении места из схемы отсоединяем также парное устройство, оставшееся на другой части.
/mob/living/carbon/proc/release_limb_modules(id)
	var/list/modules = limb_modules?[id]
	for(var/socket in modules?.Copy())
		var/obj/item/module = modules[socket]
		if(!QDELETED(module))
			module.release_limb_module(src)

/obj/item/proc/release_limb_module(mob/living/carbon/body)
	return

/obj/item/organ/release_limb_module(mob/living/carbon/body)
	if(owner != body || !limb_mount)
		return
	Remove(TRUE)
	if(!QDELETED(src) && !owner && !loc)
		forceMove(body.drop_location())

/obj/item/implant/release_limb_module(mob/living/carbon/body)
	if(imp_in != body || !limb_mount)
		return
	var/atom/fallback = body.drop_location()
	removed(body, TRUE, TRUE)
	if(!QDELETED(src) && !imp_in && !loc && !QDELETED(fallback))
		forceMove(fallback)
