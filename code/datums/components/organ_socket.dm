// Съёмный предмет занимает анатомический слот, но не становится вторым органом в internal_organs.
// Роль задаёт слот. Один тип разъёма может обслуживать несколько независимых мест.
/datum/component/organ_socket
	dupe_mode = COMPONENT_DUPE_ALLOWED
	var/slot
	// Предел возможностей реализации; конфигурацию и штатную деталь задаёт схема.
	var/supported_item_type
	var/obj/item/item
	var/granted_by_species = FALSE
	var/static/list/removal_signals = list(COMSIG_MOVABLE_MOVED, COMSIG_MOVABLE_ENTERED_NULLSPACE, COMSIG_PARENT_QDELETING)

/datum/component/organ_socket/Initialize(slot_id)
	var/mob/living/carbon/body = parent
	if(!istype(body) || !slot_id || !ispath(supported_item_type, /obj/item) || body.get_organ_socket(slot_id))
		return COMPONENT_INCOMPATIBLE
	slot = slot_id
	LAZYSET(body.anatomy_devices, slot, src)

/datum/component/organ_socket/RegisterWithParent()
	var/mob/living/carbon/body = parent
	RegisterSignal(body, COMSIG_CARBON_POST_REMOVE_LIMB, PROC_REF(on_detach))
	RegisterSignal(body, COMSIG_CARBON_TRANSFER_ANATOMY, PROC_REF(on_transfer_anatomy))
	var/datum/species/form = body.dna?.species
	var/datum/organ_slot/place = form?.resolve_organ_socket(slot)
	var/datum/organ_socket/socket = place?.socket
	if(!socket?.item_type)
		return
	var/obj/item/stock = create_item(body)
	if(!install(stock, null, TRUE) && stock?.is_unclaimed_in(body))
		qdel(stock)

/datum/component/organ_socket/proc/on_detach(mob/living/carbon/body, obj/item/bodypart/part, special, dismembered, id)
	SIGNAL_HANDLER
	if(special || !item || QDELETED(src) || QDELETED(body) || parent != body || body.anatomy_limb_id(slot) != id || body.limbs_by_id?[id])
		return
	var/obj/item/removed = disconnect()
	if(removed?.is_unclaimed_in(body))
		removed.forceMove(body.drop_location())

/datum/component/organ_socket/proc/on_transfer_anatomy(mob/living/carbon/body, mob/living/carbon/destination, atom/fallback)
	SIGNAL_HANDLER
	if(QDELETED(src) || QDELETED(body) || QDELETED(destination) || parent != body || !item || item.loc != body)
		return
	var/stock = granted_by_species && body.dna?.species?.type == destination.dna?.species?.type
	var/obj/item/device = disconnect()
	if(!device?.is_unclaimed_in(body))
		return
	var/datum/component/organ_socket/target = destination.get_organ_socket(slot)
	if(!QDELETED(target) && target.install(device, stock = stock))
		return
	if(!QDELETED(fallback) && device?.is_unclaimed_in(body))
		device.forceMove(fallback)

/datum/component/organ_socket/proc/create_item(mob/living/carbon/body)
	var/datum/species/form = body.dna?.species
	var/datum/organ_slot/place = form?.resolve_organ_socket(slot)
	var/datum/organ_socket/socket = place?.socket
	return socket?.create_item(body)

/datum/component/organ_socket/UnregisterFromParent()
	var/mob/living/carbon/body = parent
	if(body.anatomy_devices?[slot] == src)
		LAZYREMOVE(body.anatomy_devices, slot)
	UnregisterSignal(body, list(COMSIG_CARBON_POST_REMOVE_LIMB, COMSIG_CARBON_TRANSFER_ANATOMY))
	var/stock = granted_by_species
	var/obj/item/old = disconnect()
	if(!old?.is_unclaimed_in(body))
		return
	if(stock || QDELETED(body))
		qdel(old)
	else
		old.forceMove(body.drop_location())

/datum/component/organ_socket/proc/accepts(obj/item/candidate)
	var/mob/living/carbon/body = parent
	var/datum/species/form = body.dna?.species
	var/datum/organ_slot/place = form?.resolve_organ_socket(slot)
	var/datum/organ_socket/socket = place?.socket
	return istype(candidate, supported_item_type) && socket?.component_type == type && socket.accepts(candidate)

/datum/component/organ_socket/proc/on_check_item(obj/item/candidate, mob/living/carbon/body)
	SIGNAL_HANDLER
	if(candidate == item && !QDELETED(src) && (!body || parent == body))
		return COMPONENT_ITEM_INSTALLED

/datum/component/organ_socket/proc/valid_target(mob/living/carbon/body, datum/species/species, obj/item/bodypart/part, obj/item/candidate, obj/item/expected, atom/origin)
	// Ответ о занятости может сам переместить предмет или изменить тело.
	if(QDELETED(candidate) || candidate.loc != origin || candidate.is_in_organ_socket())
		return FALSE
	if(QDELETED(src) || !species?.is_active_on(body) || QDELETED(candidate) || candidate.loc != origin || item != expected || candidate == expected)
		return FALSE
	if(QDELETED(part) || part.detaching || body.get_bodypart(body.anatomy_limb_id(slot)) != part || body.get_organ_socket(slot) != src)
		return FALSE
	if(expected && (QDELETED(expected) || expected.loc != body || !granted_by_species))
		return FALSE
	return accepts(candidate) && candidate != body.consciousness_carrier

// Оба запроса проверяют прежний вид, физическую опору, предмет и место, откуда его передали.
/datum/component/organ_socket/proc/can_install(mob/living/carbon/body, datum/species/species, obj/item/bodypart/part, obj/item/candidate, obj/item/expected, atom/origin)
	if(!valid_target(body, species, part, candidate, expected, origin))
		return FALSE
	if(SEND_SIGNAL(body, COMSIG_CARBON_CHECK_SOCKET, slot, candidate, expected) & COMPONENT_SOCKET_BLOCKED)
		return FALSE
	return valid_target(body, species, part, candidate, expected, origin)

/datum/component/organ_socket/proc/install(obj/item/candidate, mob/user, stock = FALSE, replace_stock = FALSE, datum/callback/validate)
	var/mob/living/carbon/body = parent
	var/obj/item/previous = item
	if(QDELETED(body) || QDELETED(candidate) || (previous && (!replace_stock || !granted_by_species)))
		return FALSE
	if(validate && !validate.Invoke())
		return FALSE
	var/datum/species/species = body.dna?.species
	var/obj/item/bodypart/part = body.get_bodypart(body.anatomy_limb_id(slot))
	var/atom/origin = candidate.loc
	if(!can_install(body, species, part, candidate, previous, origin))
		return FALSE
	if(user)
		if(QDELETED(user) || !user.transferItemToLoc(candidate, body))
			return FALSE
	else if(origin != body)
		candidate.forceMove(body)
	if(!can_install(body, species, part, candidate, previous, body) || (validate && !validate.Invoke()) || (candidate.item_flags & IN_INVENTORY) || body.is_holding(candidate))
		return_candidate(candidate, body, origin, user)
		return FALSE
	if(previous)
		UnregisterSignal(previous, removal_signals)
		UnregisterSignal(previous, list(COMSIG_ITEM_CHECK_SOCKET, COMSIG_ITEM_EQUIPPED))
	item = candidate
	granted_by_species = stock
	RegisterSignal(item, removal_signals, PROC_REF(on_removed))
	RegisterSignal(item, COMSIG_ITEM_CHECK_SOCKET, PROC_REF(on_check_item))
	RegisterSignal(item, COMSIG_ITEM_EQUIPPED, PROC_REF(on_equipped))
	on_change(body, previous, candidate)
	var/previous_free = previous?.is_unclaimed_in(body)
	var/installed = !QDELETED(src) && !QDELETED(body) && !QDELETED(candidate) && item == candidate && candidate.loc == body
	if(previous_free)
		if(installed || QDELETED(body))
			qdel(previous)
		else if(QDELETED(src) || item || !species.is_active_on(body) || body.get_bodypart(body.anatomy_limb_id(slot)) != part || !install(previous, null, TRUE))
			if(previous?.is_unclaimed_in(body))
				previous.forceMove(body.drop_location())
	if(!installed)
		return_candidate(candidate, body, origin, user)
	return installed && !QDELETED(src) && !QDELETED(body) && !QDELETED(candidate) && item == candidate && candidate.loc == body

// Отменяем только свою неоплаченную выдачу. При снятии обработчик может сам занять освободившееся место.
/datum/component/organ_socket/proc/cancel_starting_item(mob/living/carbon/body, datum/species/form, obj/item/issued)
	if(QDELETED(src) || QDELETED(issued) || parent != body || item != issued || issued.loc != body || !granted_by_species)
		return
	disconnect()
	if(issued?.is_unclaimed_in(body))
		qdel(issued)
	if(QDELETED(src) || item || !form.is_active_on(body) || body.get_organ_socket(slot) != src)
		return
	var/datum/organ_slot/place = form.resolve_organ_socket(slot)
	var/datum/organ_socket/socket = place?.socket
	if(socket?.item_type)
		socket.replace_starting_item(body, slot, socket.item_type)

/datum/component/organ_socket/proc/return_candidate(obj/item/candidate, mob/living/carbon/body, atom/origin, mob/user)
	if(QDELETED(body) || !candidate?.is_unclaimed_in(body))
		return
	if(!QDELETED(user))
		if(!user.put_in_active_hand(candidate))
			candidate.forceMove(user.drop_location())
	else if(origin != body)
		candidate.forceMove(!QDELETED(origin) ? origin : body.drop_location())

/datum/component/organ_socket/proc/disconnect()
	var/obj/item/old = item
	if(!old)
		return
	UnregisterSignal(old, removal_signals)
	UnregisterSignal(old, list(COMSIG_ITEM_CHECK_SOCKET, COMSIG_ITEM_EQUIPPED))
	item = null
	granted_by_species = FALSE
	on_change(parent, old, null)
	return old

/datum/component/organ_socket/proc/on_change(mob/living/carbon/body, obj/item/previous, obj/item/current)
	SHOULD_CALL_PARENT(TRUE)
	if(!QDELETED(body) && item == current)
		SEND_SIGNAL(body, COMSIG_CARBON_SOCKET_CHANGED, slot, previous, current)

// При перекладывании из внутреннего разъёма в руки loc может остаться тем же.
/datum/component/organ_socket/proc/on_equipped(obj/item/old)
	SIGNAL_HANDLER
	if(item == old)
		disconnect()

/datum/component/organ_socket/proc/on_removed(obj/item/old)
	SIGNAL_HANDLER
	if(item == old && (QDELETED(old) || old.loc != parent))
		disconnect()

// Все обработчики предлагают действия без побочных эффектов. Один клик запускает только одно действие.
/datum/body_service
	var/list/options
	var/priority = SERVICE_FALLBACK

/datum/body_service/Destroy()
	QDEL_LIST_ASSOC_VAL(options)
	return ..()

/datum/body_service/proc/offer(label, datum/callback/action, weight = SERVICE_EXACT)
	if(weight < priority)
		qdel(action)
		return
	if(weight > priority)
		QDEL_LIST_ASSOC_VAL(options)
		priority = weight
	var/title = label
	var/index = 1
	while(options?[title])
		title = "[label] ([++index])"
	LAZYSET(options, title, action)

/proc/try_body_service(mob/living/carbon/body, obj/item/tool, mob/user)
	if(!body.comp_lookup?[COMSIG_CARBON_SERVICE] || QDELETED(user) || (body.lying && length(body.surgeries)))
		return FALSE
	var/datum/species/species = body.dna?.species
	var/selected = user.zone_selected
	var/datum/body_service/request = new
	var/result = SEND_SIGNAL(body, COMSIG_CARBON_SERVICE, tool, user, request)
	if((result & COMPONENT_SERVICE_BLOCKED) || QDELETED(request) || QDELETED(body) || QDELETED(user) || body.dna?.species != species || user.zone_selected != selected || (tool && QDELETED(tool)))
		qdel(request)
		return TRUE
	if(!length(request.options))
		qdel(request)
		return FALSE
	var/choice = request.options[1]
	if(length(request.options) > 1)
		choice = tgui_input_list(user, "Что вы хотите сделать?", "Обслуживание", request.options)
	var/datum/callback/action = request.options[choice]
	if(action && !QDELETED(action.object) && !QDELETED(body) && !QDELETED(user) && user.zone_selected == selected && body.dna?.species == species && !(body.lying && length(body.surgeries)))
		if(tool ? (!QDELETED(tool) && user.is_holding(tool) && user.Adjacent(body)) : user.canUseTopic(body, BE_CLOSE))
			action.Invoke()
	qdel(request)
	// Отмена меню и потеря доступа поглощают исходный клик, как и выполненное действие.
	return TRUE

// Владелец панели создаёт её при подключении и удаляет при снятии. Открыта максимум одна панель тела.
/datum/service_panel
	var/mob/living/carbon/body
	var/slot
	var/open = FALSE
	var/label
	var/static/list/events = list(
		COMSIG_CARBON_PANEL_OPENED = PROC_REF(on_panel_opened),
		COMSIG_CARBON_PANEL_STATUS = PROC_REF(on_panel_status),
		COMSIG_CARBON_SERVICE = PROC_REF(on_service),
		COMSIG_SPECIES_LOSS = PROC_REF(on_panel_opened),
		COMSIG_CARBON_EXAMINE_PANELS = PROC_REF(on_examine),
	)

/datum/service_panel/New(mob/living/carbon/owner, organ_slot)
	body = owner
	slot = organ_slot
	for(var/event in events)
		RegisterSignal(body, event, events[event])

/datum/service_panel/Destroy()
	UnregisterSignal(body, events)
	body = null
	return ..()

/datum/service_panel/proc/on_panel_opened(mob/living/carbon/source, datum/other)
	SIGNAL_HANDLER
	if(source == body && other != src)
		open = FALSE

/datum/service_panel/proc/on_panel_status(mob/living/carbon/source)
	SIGNAL_HANDLER
	if(source == body && open)
		return COMPONENT_PANEL_OPEN

/datum/service_panel/proc/on_examine(mob/living/carbon/source, list/lines)
	SIGNAL_HANDLER
	if(source != body || QDELETED(body))
		return
	lines += "Техническая панель [label] [open ? span_warning("открыта") : "закрыта"].\n"
	if(open)
		describe_contents(lines)

/datum/service_panel/proc/describe_contents(list/lines)
	return

/datum/service_panel/proc/on_service(mob/living/carbon/source, obj/item/tool, mob/user, datum/body_service/request)
	SIGNAL_HANDLER
	if(QDELETED(src) || source != body || QDELETED(body) || QDELETED(user))
		return
	if(tool?.tool_behaviour != TOOL_SCREWDRIVER)
		if(accepts_tool(tool))
			request.offer("Панель [label]", CALLBACK(src, PROC_REF(use_panel), tool, user))
		return
	var/zone = body.get_anatomy_zone(slot) || body.dna?.species?.resolve_organ_zone(slot)
	if(!zone || !matches_zone(user.zone_selected, zone))
		return
	var/obj/item/bodypart/part = body.get_bodypart(body.anatomy_limb_id(slot, zone))
	if(!part)
		return COMPONENT_SERVICE_BLOCKED
	request.offer("[open ? "Закрыть" : "Открыть"] панель [label]", CALLBACK(src, PROC_REF(toggle), tool, user, part, zone, open), user.zone_selected == zone ? SERVICE_EXACT : SERVICE_DEFAULT)

/datum/service_panel/proc/matches_zone(selected, zone)
	return selected == zone

/datum/service_panel/proc/accepts_tool(obj/item/tool)
	return FALSE

/datum/service_panel/proc/use_panel(obj/item/tool, mob/user)
	return

/datum/service_panel/proc/toggle(obj/item/tool, mob/user, obj/item/bodypart/part, zone, was_open)
	if(QDELETED(body) || QDELETED(part) || open != was_open || body.get_bodypart(body.anatomy_limb_id(slot, zone)) != part)
		return
	if(!open && !get_location_accessible(body, zone))
		to_chat(user, span_warning("Экипировка закрывает доступ к панели."))
		return
	var/datum/species/original = body.dna.species
	var/selected = user.zone_selected
	if(!tool.use_tool(body, user, 2 SECONDS, volume = 50))
		return
	if(QDELETED(src) || QDELETED(body) || QDELETED(user) || QDELETED(tool) || QDELETED(part) || body.dna?.species != original || user.zone_selected != selected || !user.is_holding(tool) || !user.Adjacent(body))
		return
	if((body.lying && length(body.surgeries)) || open != was_open || body.get_bodypart(body.anatomy_limb_id(slot, zone)) != part || (body.get_anatomy_zone(slot) || original.resolve_organ_zone(slot)) != zone)
		return
	if(!open && !get_location_accessible(body, zone))
		to_chat(user, span_warning("Экипировка закрывает доступ к панели."))
		return
	open = !open
	if(open)
		SEND_SIGNAL(body, COMSIG_CARBON_PANEL_OPENED, src)
	if(!QDELETED(body) && !QDELETED(src))
		body.visible_message(span_notice("[user] [open ? "открывает" : "закрывает"] панель [label] у [body]."), span_notice("Вам [open ? "открывают" : "закрывают"] панель [label]."))
