// Разъём отвечает за физическую установку и обслуживание. Заряд хранит сам предмет.
/datum/component/organ_socket/cell
	supported_item_type = /obj/item/stock_parts/cell
	var/datum/service_panel/cell/panel
	var/low_battery_warned = FALSE
	var/emp_generation = 0

/datum/component/organ_socket/cell/equipped

/datum/component/organ_socket/cell/create_item(mob/living/carbon/body)
	if(istype(get_area(body), /area/centcom/holding/shootingrange))
		return new /obj/item/stock_parts/cell/infinite(body)
	return ..()

/datum/component/organ_socket/cell/accepts(obj/item/stock_parts/cell/candidate)
	return ..() && candidate.maxcharge > 0

/datum/component/organ_socket/cell/RegisterWithParent()
	var/mob/living/carbon/body = parent
	panel = new(body, slot)
	RegisterSignal(body, COMSIG_CARBON_POWER_SOURCES, PROC_REF(on_sources))
	RegisterSignal(body, COMSIG_CARBON_POWER_ROUTED, PROC_REF(on_routed))
	RegisterSignal(body, COMSIG_LIVING_POWER_CAPABILITIES, PROC_REF(on_power_query))
	RegisterSignal(body, COMSIG_CARBON_PHYSIOLOGY_HUD, PROC_REF(on_hud))
	RegisterSignal(body, COMSIG_CARBON_HEAL_ORGANS, PROC_REF(on_organs_healed))
	. = ..()
	if(!QDELETED(src) && !item)
		refresh_power_sources(body)
	refresh_physiology_hud(body)

/datum/component/organ_socket/cell/proc/on_hud(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(!QDELETED(src) && body == parent)
		return PHYSIOLOGY_HUD_CHARGE | PHYSIOLOGY_HUD_HIDE_HUNGER

/datum/component/organ_socket/cell/UnregisterFromParent()
	var/mob/living/carbon/body = parent
	QDEL_NULL(panel)
	UnregisterSignal(body, list(COMSIG_CARBON_POWER_SOURCES, COMSIG_CARBON_POWER_ROUTED, COMSIG_LIVING_POWER_CAPABILITIES, COMSIG_CARBON_PHYSIOLOGY_HUD, COMSIG_CARBON_HEAL_ORGANS))
	disconnect_supply(body, item)
	. = ..()
	refresh_power_sources(body)
	refresh_physiology_hud(body)

/datum/component/organ_socket/cell/on_change(mob/living/carbon/body, obj/item/stock_parts/cell/previous, obj/item/stock_parts/cell/current)
	emp_generation++
	if(!QDELETED(src))
		refresh_power_sources(body)
	if(!QDELETED(current) && item == current)
		current.update_icon()
	return ..()

/datum/component/organ_socket/cell/proc/on_organs_healed(mob/living/carbon/body, admin_revive)
	SIGNAL_HANDLER
	if(!admin_revive || QDELETED(src) || QDELETED(body) || parent != body || QDELETED(item) || item.loc != body)
		return
	emp_generation++
	item.fully_heal_organ(admin_revive)
	if(!QDELETED(src) && !QDELETED(body))
		SEND_SIGNAL(body, COMSIG_CARBON_POWER_UPDATED)

/datum/component/organ_socket/cell/proc/on_sources(mob/living/carbon/body, datum/power_sources/choices)
	SIGNAL_HANDLER
	if(!QDELETED(src) && body == parent)
		offer_cell(choices, POWER_SOURCE_CELL)

/datum/component/organ_socket/cell/proc/offer_cell(datum/power_sources/choices, priority)
	var/obj/item/stock_parts/cell/cell = item
	var/datum/power_source/offer
	if(!QDELETED(cell))
		offer = choices.offer_supply(src, slot, TYPE_PROC_REF(/obj/item/stock_parts/cell, supply_level), TYPE_PROC_REF(/obj/item/stock_parts/cell, transfer_power), priority, cell, TYPE_PROC_REF(/obj/item/stock_parts/cell, prepare_exchange))
	choices.offer_port(src, slot, offer, priority)

// У выбранного порта остаются диагностика и обслуживание. Поставщика энергии выбираем отдельно.
/datum/component/organ_socket/cell/proc/on_routed(mob/living/carbon/body, datum/power_sources/choices, datum/old_port, obj/item/old_storage)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent || QDELETED(choices))
		return
	if(old_port == src)
		disconnect_supply(body, old_storage)
	if(choices.port == src && item == choices.charge_target?.device)
		connect_supply(body, item)

/datum/component/organ_socket/cell/proc/connect_supply(mob/living/carbon/body, obj/item/stock_parts/cell/active_cell)
	RegisterSignal(body, COMSIG_CARBON_POWER_EMP, PROC_REF(on_emp))
	RegisterSignal(body, COMSIG_CARBON_POWER_LEVEL, PROC_REF(on_level))
	active_cell?.connect_power_socket(body)

/datum/component/organ_socket/cell/proc/disconnect_supply(mob/living/carbon/body, obj/item/stock_parts/cell/old_cell)
	low_battery_warned = FALSE
	UnregisterSignal(body, list(COMSIG_CARBON_POWER_EMP, COMSIG_CARBON_POWER_LEVEL))
	old_cell?.disconnect_power_socket(body)

#define SYNTH_LOW_BATTERY_PERCENT 20

/datum/component/organ_socket/cell/proc/on_level(mob/living/carbon/body)
	SIGNAL_HANDLER
	var/obj/item/stock_parts/cell/cell = item
	if(QDELETED(src) || body != parent || QDELETED(cell))
		return
	var/charge_percent = cell.percent()
	if(charge_percent > SYNTH_LOW_BATTERY_PERCENT)
		low_battery_warned = FALSE
	else if(!low_battery_warned && body.client)
		low_battery_warned = TRUE
		to_chat(body, span_warning("Низкий заряд батареи ([CEILING(charge_percent, 1)]%). Подключитесь к зарядной станции."))
		SEND_SOUND(body, sound('sound/machines/synth_battery_low.ogg', volume = 40))

/datum/component/power_supply/proc/on_medical_scan(mob/living/carbon/body, datum/medical_scan/scan)
	SIGNAL_HANDLER
	if(parent == body && (scan.mode & MEDICAL_SCAN_HEALTH) && sources?.port)
		scan.offer(src, PROC_REF(read_medical_scan))

/datum/component/power_supply/proc/read_medical_scan(mob/living/carbon/body, datum/medical_scan/scan)
	SHOULD_NOT_SLEEP(TRUE)
	var/datum/power_sources/original = sources
	var/capabilities = SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES)
	if(!(capabilities & POWER_CAP_SOCKET) || QDELETED(body) || QDELETED(src) || sources != original)
		return
	var/datum/power_report/report = new(body)
	if(QDELETED(body) || QDELETED(src) || sources != original)
		qdel(report)
		return
	var/obj/item/battery = report.device
	var/present = !QDELETED(battery)
	var/percent = present ? clamp(round(report.percent, 1), 0, 100) : 0
	var/status = present ? "Заряд ячейки: [percent]%." : "Батарея не установлена."
	if(!isnull(report.shared_percent))
		status += " Внутренний запас питания: [report.shared_percent]%."
	if(!isnull(report.reserve_percent))
		status += " Резервный накопитель: [report.reserve_percent]%."
	if(capabilities & POWER_CAP_SUPPLIED)
		status += (capabilities & POWER_CAP_RESERVE) ? " Тело работает от резерва." : " Питание поступает."
	if(!(capabilities & POWER_CAP_SUPPLIED))
		status = span_bolddanger(status)
	else if(!present || percent <= SYNTH_LOW_BATTERY_PERCENT)
		status = span_alert(status)
	else
		status = span_info(status)
	scan.add_organ(present ? battery : src, present ? battery.name : "Батарея", present ? battery : /obj/item/stock_parts/cell, null, status, location = body.anatomy_location(ORGAN_SLOT_POWER_CELL, battery))
	qdel(report)

#undef SYNTH_LOW_BATTERY_PERCENT

/datum/component/organ_socket/cell/proc/on_power_query(mob/living/carbon/body, datum/power_connection/connection)
	SIGNAL_HANDLER
	if(!QDELETED(src) && body == parent)
		return POWER_CAP_SOCKET | POWER_CAP_STATION_ACTIVE

/datum/component/organ_socket/cell/proc/on_emp(mob/living/carbon/body, severity)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent)
		return
	var/obj/item/stock_parts/cell/affected = item
	drain(body, affected, 40)
	if(!QDELETED(src) && item == affected)
		var/percent = rand(2, 20)
		var/ticks = rand(2, 20)
		drain_tick(affected ? WEAKREF(affected) : null, percent / ticks, ticks, emp_generation)

/datum/component/organ_socket/cell/proc/drain_tick(datum/weakref/affected, percent, ticks_left, generation)
	var/mob/living/carbon/body = parent
	if(QDELETED(src) || QDELETED(body) || body.stat == DEAD || ticks_left <= 0 || generation != emp_generation)
		return
	if(affected ? (!item || item != affected.resolve()) : item)
		return
	drain(body, item, percent)
	if(!QDELETED(src) && ticks_left > 1)
		addtimer(CALLBACK(src, PROC_REF(drain_tick), affected, percent, ticks_left - 1, generation), 1 SECONDS)

/datum/component/organ_socket/cell/proc/drain(mob/living/carbon/body, obj/item/stock_parts/cell/affected, percent)
	if(affected)
		SEND_SIGNAL(body, COMSIG_CARBON_TRANSFER_POWER, src, -affected.charge * percent / 100, FALSE, affected)
	else if(SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_CABLE)
		body.adjust_nutrition(-NUTRITION_LEVEL_FULL * percent / 100)
	if(!QDELETED(src))
		SEND_SIGNAL(body, COMSIG_CARBON_POWER_UPDATED)

// Требование питания сохраняется при извлечении батареи. Подключённый резерв может полностью его покрыть.
/datum/component/organ_socket/cell/equipped/main/on_sources(mob/living/carbon/body, datum/power_sources/choices)
	if(!QDELETED(src) && body == parent)
		choices.require_power(src)
		offer_cell(choices, POWER_SOURCE_MAIN)

/datum/component/organ_socket/cell/equipped/main/RegisterWithParent()
	var/static/list/functions = list(COMSIG_CARBON_DIGESTION = PROC_REF(digest))
	register_life_functions(parent, functions, PROC_REF(on_digestion))
	return ..()

/datum/component/organ_socket/cell/equipped/main/UnregisterFromParent()
	var/static/list/functions = list(COMSIG_CARBON_DIGESTION)
	unregister_life_functions(parent, functions)
	return ..()

/datum/component/organ_socket/cell/equipped/main/proc/on_digestion(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request)
	SIGNAL_HANDLER
	if(!QDELETED(src) && body == parent && ishuman(body))
		request.offer(src, PROC_REF(digest), slot, LIFE_PRIORITY_FALLBACK, PROC_REF(can_digest))

/datum/component/organ_socket/cell/equipped/main/proc/can_digest(mob/living/carbon/body)
	return body == parent && body.dna?.species?.is_active_on(body)

/datum/component/organ_socket/cell/equipped/main/can_perform_life_function(mob/living/carbon/body, function_signal, datum/subject)
	return !QDELETED(src) && ishuman(body) && istext(slot) && length(slot) && can_digest(body)

/datum/component/organ_socket/cell/equipped/main/proc/digest(mob/living/carbon/human/body, delta_time, times_fired, function_signal)
	SHOULD_NOT_SLEEP(TRUE)
	var/datum/species/species = body.dna?.species
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_UPDATED)
	if(QDELETED(src) || !species.is_active_on(body))
		return
	if(body.client || (times_fired + body.life_periodic_phase) % 2 == 0)
		species.handle_digestion(body)
		if(QDELETED(src) || !species.is_active_on(body) || body.stat == DEAD)
			return
		if(body.nutrition >= NUTRITION_LEVEL_FED)
			body.satiety += 5

/datum/service_panel/cell
	label = "батареи"

/datum/service_panel/cell/matches_zone(selected, zone)
	// Для штатной панели по-прежнему подходит любой выбор, кроме головы.
	return zone == BODY_ZONE_CHEST ? selected != BODY_ZONE_HEAD : ..()

/datum/service_panel/cell/describe_contents(list/lines)
	var/obj/item/stock_parts/cell/cell = body.get_anatomy_item(slot)
	if(!QDELETED(cell))
		lines += span_info("Батарея: [cell.name], [round(cell.percent())]% заряда.\n")
	else
		lines += span_danger("Батарея не установлена!\n")

/datum/service_panel/cell/accepts_tool(obj/item/tool)
	if(!open)
		return FALSE
	var/datum/component/organ_socket/socket = body.get_organ_socket(slot)
	return !QDELETED(socket) && (tool ? istype(tool, /obj/item/stock_parts/cell) : !!socket.item)

/datum/service_panel/cell/use_panel(obj/item/tool, mob/user)
	if(!accepts_tool(tool))
		return
	var/datum/component/organ_socket/socket = body.get_organ_socket(slot)
	if(user == body)
		to_chat(user, span_warning("Для замены собственной батареи нужна помощь другого персонажа."))
		return
	if(tool)
		if(socket.item)
			to_chat(user, span_warning("В [body] уже установлена батарея. Сначала извлеките её Альт+ПКМ."))
		else if(socket.install(tool, user))
			body.visible_message(span_notice("[user] вставляет [tool] в панель [body]."), span_notice("[user] устанавливает вам [tool]."))
		return
	var/obj/item/cell = socket.disconnect()
	if(QDELETED(body) || QDELETED(cell) || cell.loc != body || body.get_anatomy_item(slot) == cell)
		return
	cell.update_icon()
	if(QDELETED(user) || !user.put_in_active_hand(cell))
		cell.forceMove(body.drop_location())
	body.visible_message(span_notice("[user] извлекает [cell] из панели [body]."), span_notice("[user] извлекает у вас [cell]."))

// Привязка существует до следующего изменения состава. Заряд и проверка работоспособности остаются у предмета.
/datum/power_source
	var/datum/provider
	var/datum/device
	var/slot
	var/priority
	var/ambiguous = FALSE
	var/read_level
	var/transfer
	var/prepare_exchange

/datum/power_source/Destroy()
	provider = null
	device = null
	return ..()

/datum/power_source/proc/level(mob/living/carbon/body)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(src) || QDELETED(body) || QDELETED(provider) || QDELETED(device) || !provider.signal_enabled || !provider.signal_procs?[body]?[COMSIG_CARBON_POWER_SOURCES])
		return null
	return call(device, read_level)(body)

// Потребность в питании, доступ для внешней зарядки и готовые к работе источники независимы.
/datum/power_sources
	var/list/consumers
	var/datum/reserve
	var/datum/port
	var/datum/power_source/charge_target
	var/list/outputs = list()
	var/reserve_slot
	var/reserve_priority
	var/port_slot
	var/port_priority

/datum/power_sources/Destroy()
	consumers = null
	reserve = null
	port = null
	charge_target = null
	QDEL_LIST(outputs)
	return ..()

/datum/power_sources/proc/require_power(datum/consumer)
	if(!QDELETED(consumer))
		LAZYADD(consumers, consumer)

// Эти органы обслуживают один общий запас nutrition. В него нельзя копировать заряд отсоединённой детали.
/datum/power_sources/proc/offer_reserve(datum/source, slot, priority)
	if(QDELETED(source) || !slot || (reserve && (priority < reserve_priority || (priority == reserve_priority && sorttextEx(slot, reserve_slot) != 1))))
		return
	reserve = source
	reserve_slot = slot
	reserve_priority = priority

// Уровень в единицах питания, передача в GQ. Нулевой уровень допускает зарядку, null означает отказ узла.
/datum/power_sources/proc/offer_supply(datum/provider, slot, read_level, transfer, priority = POWER_SOURCE_BACKUP, datum/device = provider, prepare_exchange)
	RETURN_TYPE(/datum/power_source)
	if(QDELETED(provider) || QDELETED(device) || !istext(slot) || !length(slot) || !read_level || !transfer)
		return
	var/datum/power_source/offer = new
	offer.provider = provider
	offer.device = device
	offer.slot = slot
	offer.priority = priority
	offer.read_level = read_level
	offer.transfer = transfer
	offer.prepare_exchange = prepare_exchange
	var/index = 1
	for(var/datum/power_source/existing as anything in outputs)
		if(priority == existing.priority && slot == existing.slot)
			if(existing.device == device && existing.provider == provider && existing.read_level == read_level && existing.transfer == transfer && existing.prepare_exchange == prepare_exchange)
				qdel(offer)
				return existing
			existing.ambiguous = TRUE
			offer.ambiguous = TRUE
		if(priority > existing.priority || (priority == existing.priority && sorttextEx(slot, existing.slot) == 1))
			break
		index++
	outputs.Insert(index, offer)
	return offer

// Получаем источник и его уровень за один проход, без временного списка и хранения показаний между вызовами.
#define READ_POWER_OUTPUT(candidates, target_body, selected, selected_level) \
	for(var/datum/power_source/offer as anything in candidates) { \
		if(offer.ambiguous) { continue; } \
		selected_level = offer.level(target_body); \
		if(selected_level > 0) { \
			selected = offer; \
			break; \
		} \
	}

/datum/power_sources/proc/select_output(mob/living/carbon/body)
	RETURN_TYPE(/datum/power_source)
	var/datum/power_source/output
	var/level
	READ_POWER_OUTPUT(outputs, body, output, level)
	return output

// Занятый порт принимает заряд и при нулевом уровне. Отдельный орган сам решает, предоставлять ли такой доступ.
/datum/power_sources/proc/offer_port(datum/source, slot, datum/power_source/device, priority = POWER_SOURCE_CELL)
	if(QDELETED(source) || !slot || (port && !device && charge_target))
		return
	if(port && !!device == !!charge_target && (priority < port_priority || (priority == port_priority && sorttextEx(slot, port_slot) != 1)))
		return
	port = source
	port_slot = slot
	port_priority = priority
	charge_target = device

/proc/refresh_power_sources(mob/living/carbon/body)
	if(QDELETED(body))
		return
	var/datum/power_sources/next = new
	var/datum/component/power_supply/supply = body.GetComponent(/datum/component/power_supply)
	var/datum/power_sources/old = supply?.sources
	SEND_SIGNAL(body, COMSIG_CARBON_POWER_SOURCES, next)
	// Вложенная смена состава уже установила более свежие привязки.
	if(QDELETED(body) || QDELETED(next) || body.GetComponent(/datum/component/power_supply) != supply || supply?.sources != old)
		qdel(next)
		return
	if(!next.port && !next.reserve && !length(next.consumers) && !length(next.outputs))
		// Даже при полном отключении шины модули должны снять эффекты последнего разъёма.
		if(old?.port)
			SEND_SIGNAL(body, COMSIG_CARBON_POWER_ROUTED, next, old.port, old.charge_target?.device)
		qdel(next)
		if(!QDELETED(supply) && supply.sources == old)
			qdel(supply)
		return
	if(!supply)
		supply = body.AddComponent(/datum/component/power_supply)
	if(QDELETED(supply) || QDELETED(body))
		qdel(next)
		return
	supply.select_sources(next)

// Один арбитр на тело. Обработчики расходов не подписываются параллельно у каждого накопителя.
/datum/component/power_supply
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/datum/power_sources/sources
	var/datum/weakref/shutdown_effect
	var/static/list/events = list(
		COMSIG_LIVING_MEDICAL_SCAN = PROC_REF(on_medical_scan),
		COMSIG_LIVING_POWER_CAPABILITIES = PROC_REF(on_power_query),
		COMSIG_LIVING_EXCHANGE_POWER = PROC_REF(on_exchange_power),
		COMSIG_CARBON_RESERVE_LIFE = PROC_REF(on_reserve_life),
		COMSIG_CARBON_RESERVE_EMP = PROC_REF(on_reserve_emp),
		COMSIG_CARBON_POWER_UPDATED = PROC_REF(on_power_updated),
		COMSIG_CARBON_POWER_REPORT = PROC_REF(on_report),
		COMSIG_CARBON_TRANSFER_POWER = PROC_REF(on_transfer),
		COMSIG_CARBON_POWER_DEVICE = PROC_REF(on_device),
		COMSIG_CARBON_SET_NUTRITION = PROC_REF(on_set_nutrition),
		COMSIG_CARBON_ADJUST_NUTRITION = PROC_REF(on_adjust_nutrition),
		COMSIG_PROCESS_BORGCHARGER_OCCUPANT = PROC_REF(on_station_charge),
	)

/datum/component/power_supply/Initialize()
	if(!iscarbon(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/power_supply/RegisterWithParent()
	for(var/event in events)
		RegisterSignal(parent, event, events[event])

/datum/component/power_supply/UnregisterFromParent()
	UnregisterSignal(parent, events)
	reset_shutdown()
	QDEL_NULL(sources)

/datum/component/power_supply/proc/select_sources(datum/power_sources/next)
	var/mob/living/carbon/body = parent
	var/datum/power_sources/previous = sources
	var/datum/old_port = previous?.port
	var/datum/old_storage = previous?.charge_target?.device
	var/was_mirrored = previous?.mirrors_supply()
	sources = next
	qdel(previous)
	if(old_port != next.port || old_storage != next.charge_target?.device)
		SEND_SIGNAL(body, COMSIG_CARBON_POWER_ROUTED, next, old_port, old_storage)
	if(QDELETED(src) || sources != next || QDELETED(body))
		return
	if(was_mirrored && !next.mirrors_supply())
		body.set_nutrition(0)
	if(!QDELETED(src) && sources == next)
		refresh()

/datum/component/power_supply/proc/on_power_updated(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(!QDELETED(src) && body == parent)
		refresh()

/datum/component/power_supply/proc/on_reserve_life(mob/living/carbon/body, datum/source, functional)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent || length(sources?.consumers) || source != sources?.reserve || QDELETED(source))
		return
	refresh(FALSE)
	if(!QDELETED(src) && functional && body.nutrition >= NUTRITION_LEVEL_FED)
		SEND_SIGNAL(body, COMSIG_CARBON_POWER_FED)

/datum/component/power_supply/proc/on_reserve_emp(mob/living/carbon/body, datum/source, severity)
	SIGNAL_HANDLER
	// Когда питание отражает физическую ячейку или аккумулятор, разрядом управляет сам разъём.
	if(QDELETED(src) || body != parent || source != sources?.reserve || !sources?.uses_shared_reserve())
		return
	switch(severity)
		if(1 to 50)
			body.adjust_nutrition(-50)
			to_chat(body, span_warning("Тревога: обнаружена малая утечка энергии!"))
		if(50 to INFINITY)
			body.adjust_nutrition(-100)
			to_chat(body, span_warning("Тревога: обнаружена серьёзная утечка энергии!"))

// Только для действий с ожиданием. За один сеанс нельзя незаметно переключиться на другую деталь.
/datum/power_connection
	var/mob/living/body
	var/obj/item/plug
	var/datum/provider
	var/datum/storage
	var/level
	var/capabilities = NONE

/datum/power_connection/New(mob/living/target, obj/item/cord)
	body = target
	plug = cord
	refresh()

/datum/power_connection/Destroy()
	body = null
	plug = null
	provider = null
	storage = null
	return ..()

/datum/power_connection/proc/bind(datum/controller, datum/reservoir, available)
	if(!isnull(level) || QDELETED(controller) || QDELETED(reservoir))
		return FALSE
	if(provider && (provider != controller || storage != reservoir))
		return FALSE
	provider = controller
	storage = reservoir
	level = available
	return TRUE

/datum/power_connection/proc/refresh()
	level = null
	if(QDELETED(body))
		return FALSE
	capabilities = SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES, src)
	if(QDELETED(body) || QDELETED(provider) || QDELETED(storage) || (plug && (QDELETED(plug) || plug.loc != body || !(plug in body.held_items) || !(capabilities & POWER_CAP_CORD))))
		return FALSE
	return !isnull(level) && (capabilities & POWER_CAP_CABLE) && !(capabilities & POWER_CAP_BLOCKED)

// Согласование обеих сторон проводится до расхода. Привязанные проки используют единицы своего накопителя.
/datum/power_exchange
	var/datum/power_connection/connection
	var/datum/requester
	var/datum/storage
	var/datum/executor
	var/perform
	var/refund
	var/amount
	var/debited = 0
	var/committed = FALSE

/datum/power_exchange/Destroy()
	connection = null
	requester = null
	storage = null
	executor = null
	return ..()

/datum/power_exchange/proc/bind(datum/provider, apply_proc, refund_proc, value)
	if(executor || QDELETED(provider) || !apply_proc || !value || (value < 0 && !refund_proc))
		return FALSE
	executor = provider
	perform = apply_proc
	refund = refund_proc
	amount = value
	return TRUE

/datum/power_exchange/proc/current()
	if(QDELETED(src) || QDELETED(executor) || QDELETED(storage) || QDELETED(requester))
		return FALSE
	return !connection || (!QDELETED(connection) && connection.storage == storage && connection.refresh())

/datum/power_exchange/proc/commit()
	SHOULD_NOT_SLEEP(TRUE)
	if(committed || !current())
		return FALSE
	committed = TRUE
	return call(executor, perform)(src)

/datum/power_exchange/proc/notify_body()
	if(!QDELETED(connection?.body))
		var/mob/living/body = connection.body
		SEND_SIGNAL(body, COMSIG_CARBON_POWER_UPDATED)
		connection.refresh()

/datum/power_exchange/proc/send_to(datum/power_exchange/recipient, datum/callback/check)
	SHOULD_NOT_SLEEP(TRUE)
	if(QDELETED(recipient) || recipient.storage == storage || amount >= 0 || recipient.amount <= 0 || !recipient.current())
		return FALSE
	if((check && !check.Invoke()) || !commit())
		return FALSE
	. = (!check || check.Invoke()) && recipient.commit()
	if(!. && debited > 0 && !QDELETED(executor))
		call(executor, refund)(src)
	notify_body()
	if(.)
		recipient.notify_body()

/datum/power_connection/proc/prepare(datum/requester, amount)
	RETURN_TYPE(/datum/power_exchange)
	if(!amount || QDELETED(requester) || QDELETED(provider) || QDELETED(storage) || !refresh())
		return
	var/datum/power_exchange/request = new
	request.connection = src
	request.requester = requester
	request.storage = storage
	var/result = SEND_SIGNAL(body, COMSIG_LIVING_EXCHANGE_POWER, src, requester, amount, request)
	if((result & COMPONENT_POWER_REJECTED) || !(result & COMPONENT_POWER_READY) || !request.current())
		qdel(request)
		return
	return request

/datum/power_connection/proc/exchange(datum/requester, amount)
	var/datum/power_exchange/request = prepare(requester, amount)
	if(!request)
		return FALSE
	. = request.commit()
	if(.)
		request.notify_body()
	qdel(request)

// Общий запас доступен только его владельцу. Показания физических источников не образуют второй запас.
/datum/power_sources/proc/uses_shared_reserve()
	return !length(consumers) && !length(outputs) && !QDELETED(reserve)

/datum/power_sources/proc/mirrors_supply()
	return length(consumers) || (length(outputs) && (port || reserve))

/datum/component/power_supply/proc/on_report(mob/living/carbon/body, datum/power_report/report)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent || QDELETED(report) || !sources)
		return
	if(sources.uses_shared_reserve())
		report.shared_percent = clamp(round(body.nutrition / NUTRITION_LEVEL_FULL * 100, 1), 0, 100)
		return
	if(!isnull(report.reserve_percent))
		return
	var/datum/power_source/output
	var/level
	READ_POWER_OUTPUT(sources.outputs, body, output, level)
	if(output && output != sources.charge_target)
		report.reserve_percent = clamp(round(level / NUTRITION_LEVEL_FULL * 100, 1), 0, 100)

/datum/component/power_supply/proc/on_set_nutrition(mob/living/carbon/body, amount)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent || !sources?.mirrors_supply())
		return
	var/datum/power_source/output
	var/level
	READ_POWER_OUTPUT(sources.outputs, body, output, level)
	if(amount != (output ? level : 0))
		return COMPONENT_NUTRITION_BLOCKED

/datum/component/power_supply/proc/on_adjust_nutrition(mob/living/carbon/body, change, limit, datum/requester, datum/storage)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent || !sources?.mirrors_supply())
		return
	// Зарядка привязана к порту до сигнала преобразования. Для расхода выбираем источник при передаче.
	var/datum/power_source/target = change > 0 ? sources.charge_target : null
	if(!change || (change > 0 && (!target || (storage && target.device != storage))))
		return COMPONENT_NUTRITION_BLOCKED
	var/amount = converted_energy(body, requester, change)
	if(!amount || (change > 0 && QDELETED(target)))
		return COMPONENT_NUTRITION_BLOCKED
	var/result = route_transfer(body, requester || body, amount, FALSE, storage, target)
	return (result & COMPONENT_POWER_TRANSFERRED) ? COMPONENT_NUTRITION_APPLIED : COMPONENT_NUTRITION_BLOCKED

/datum/component/power_supply/proc/converted_energy(mob/living/carbon/body, datum/requester, change)
	var/amount = change * SYNTH_GQ_PER_NUTRITION
	if(change > 0 && body.comp_lookup?[COMSIG_CARBON_CONVERT_CHARGE])
		var/datum/power_conversion/conversion = new
		conversion.requester = requester || body
		conversion.amount = change
		var/veto = SEND_SIGNAL(body, COMSIG_CARBON_CONVERT_CHARGE, conversion)
		amount *= conversion.multiplier
		qdel(conversion)
		if(veto & COMPONENT_POWER_REJECTED)
			return 0
	return amount

/datum/component/power_supply/proc/on_device(mob/living/carbon/body, datum/consumer)
	SIGNAL_HANDLER
	if(QDELETED(src) || parent != body || !sources || (!sources.port && !length(sources.consumers)))
		return
	if(length(sources.consumers))
		return route_transfer(body, consumer, -1, TRUE)
	var/datum/power_source/output = sources.select_output(body)
	// У автономного вычислителя прежний расход 0,1 из общего запаса. Отдельный накопитель отдаёт 1 GQ.
	if((!output || output == sources.charge_target) && body.nutrition > 0.1)
		body.nutrition -= 0.1
		return COMPONENT_POWER_TRANSFERRED
	if(output)
		return transfer(body, consumer, -1, TRUE, output)
	return COMPONENT_POWER_REJECTED

/datum/component/power_supply/proc/on_transfer(mob/living/carbon/body, datum/requester, amount, exact, datum/expected)
	SIGNAL_HANDLER
	return route_transfer(body, requester, amount, exact, expected)

/datum/component/power_supply/proc/transfer(mob/living/carbon/body, datum/requester, amount, exact, datum/power_source/target)
	if(QDELETED(target))
		return COMPONENT_POWER_REJECTED
	return route_transfer(body, requester, amount, exact, target.device, target)

/datum/component/power_supply/proc/route_transfer(mob/living/carbon/body, datum/requester, amount, exact, datum/expected, datum/power_source/target)
	if(QDELETED(src) || QDELETED(body) || body != parent || !sources || !amount)
		return COMPONENT_POWER_REJECTED
	// Переданную привязку проверяем всегда. Свой выбор повторяем, только если его мог изменить обработчик.
	var/recheck_output = !!target
	if(!target)
		target = amount > 0 ? sources.charge_target : sources.select_output(body)
	if(QDELETED(target) || target.ambiguous || target.device == requester || (expected && target.device != expected))
		return COMPONENT_POWER_REJECTED
	if(body.comp_lookup?[COMSIG_CARBON_CHECK_POWER])
		recheck_output = TRUE
		if(SEND_SIGNAL(body, COMSIG_CARBON_CHECK_POWER, requester, amount, exact, target.device) & COMPONENT_POWER_REJECTED)
			return COMPONENT_POWER_REJECTED
		if(QDELETED(src) || QDELETED(body) || parent != body || QDELETED(target) || target.ambiguous || !sources)
			return COMPONENT_POWER_REJECTED
	if(requester && QDELETED(requester))
		return COMPONENT_POWER_REJECTED
	if(amount > 0 ? (target != sources.charge_target || isnull(target.level(body))) : (recheck_output && target != sources.select_output(body)))
		return COMPONENT_POWER_REJECTED
	var/result = call(target.device, target.transfer)(body, requester, amount, exact)
	if(!QDELETED(src) && parent == body && !QDELETED(body))
		refresh()
	return result

// Кабель и станция привязаны к месту зарядки, независимо от текущего поставщика питания.
/datum/component/power_supply/proc/storage_level(mob/living/carbon/body, datum/power_source/output, output_level)
	if(!length(sources.consumers) && QDELETED(sources.reserve))
		return
	var/datum/power_source/target = sources.charge_target
	if(target?.prepare_exchange && !target.ambiguous)
		return target == output ? output_level : target.level(body)
	if(sources.uses_shared_reserve())
		return body.nutrition

/datum/component/power_supply/proc/available_storage()
	var/mob/living/carbon/body = parent
	if(QDELETED(src) || QDELETED(body) || !sources || isnull(storage_level(body)))
		return
	return sources.charge_target ? sources.charge_target.device : sources.reserve

/datum/component/power_supply/proc/on_power_query(mob/living/carbon/body, datum/power_connection/connection)
	SIGNAL_HANDLER
	if(QDELETED(src) || QDELETED(body) || body != parent || !sources)
		return NONE
	var/datum/power_source/output
	var/output_level
	READ_POWER_OUTPUT(sources.outputs, body, output, output_level)
	var/shared = sources.uses_shared_reserve()
	. = NONE
	if(output || (shared && body.nutrition > 0))
		. |= POWER_CAP_SUPPLIED
	if(shared || (output && output != sources.charge_target))
		. |= POWER_CAP_RESERVE
	var/level = storage_level(body, output, output_level)
	if(isnull(level))
		return
	var/datum/storage = sources.charge_target ? sources.charge_target.device : sources.reserve
	if(QDELETED(storage) || (connection && (connection.body != body || !connection.bind(src, storage, level))))
		return
	. |= POWER_CAP_CABLE
	if(level <= NUTRITION_LEVEL_STARVING)
		. |= POWER_CAP_LOW
	if(level >= NUTRITION_LEVEL_WELL_FED)
		. |= POWER_CAP_FULL
	if(level > NUTRITION_LEVEL_WELL_FED)
		. |= POWER_CAP_STOP_CHARGING

/datum/component/power_supply/proc/on_exchange_power(mob/living/carbon/body, datum/power_connection/connection, datum/requester, amount, datum/power_exchange/request)
	SIGNAL_HANDLER
	if(QDELETED(connection) || QDELETED(src) || connection.provider != src || connection.body != body || body != parent)
		return
	if(QDELETED(request) || request.storage != available_storage() || request.connection != connection || !amount)
		return COMPONENT_POWER_REJECTED
	var/datum/power_sources/original = sources
	if(SEND_SIGNAL(body, COMSIG_CARBON_CHECK_NUTRITION, amount, INFINITY, requester, request.storage) & COMPONENT_NUTRITION_BLOCKED)
		return COMPONENT_POWER_REJECTED
	if(QDELETED(original) || original != sources || QDELETED(body) || QDELETED(request))
		return COMPONENT_POWER_REJECTED
	if(original.uses_shared_reserve())
		if(body.nutrition < -amount || !request.bind(src, PROC_REF(apply_reserve_exchange), PROC_REF(refund_reserve_exchange), amount))
			return COMPONENT_POWER_REJECTED
		return COMPONENT_POWER_READY
	var/datum/power_source/target = original.charge_target
	if(!target?.prepare_exchange || (amount < 0 && original.select_output(body) != target))
		return COMPONENT_POWER_REJECTED
	var/energy = converted_energy(body, requester, amount)
	if(!energy || QDELETED(target) || (SEND_SIGNAL(body, COMSIG_CARBON_CHECK_POWER, requester, energy, TRUE, request.storage) & COMPONENT_POWER_REJECTED))
		return COMPONENT_POWER_REJECTED
	if(QDELETED(target) || QDELETED(request) || request.storage != available_storage() || !call(target.device, target.prepare_exchange)(request, energy))
		return COMPONENT_POWER_REJECTED
	return COMPONENT_POWER_READY

/datum/component/power_supply/proc/apply_reserve_exchange(datum/power_exchange/request)
	var/mob/living/carbon/body = parent
	if(!sources?.uses_shared_reserve() || sources.reserve != request.storage || body.nutrition < -request.amount)
		return FALSE
	var/previous = body.nutrition
	body.set_nutrition(previous + request.amount)
	if(QDELETED(body) || previous == body.nutrition)
		return FALSE
	request.debited = max(0, previous - body.nutrition)
	return TRUE

/datum/component/power_supply/proc/refund_reserve_exchange(datum/power_exchange/request)
	var/mob/living/carbon/body = parent
	if(sources?.uses_shared_reserve() && sources.reserve == request.storage && !QDELETED(body))
		body.set_nutrition(body.nutrition + request.debited)

/datum/component/power_supply/proc/transfer_energy(mob/living/carbon/body, datum/storage, datum/source, amount, limit = INFINITY)
	if(!amount || QDELETED(storage) || QDELETED(body) || QDELETED(src))
		return FALSE
	if(storage == sources?.reserve)
		var/previous = body.nutrition
		body.adjust_nutrition(amount, limit)
		if(!QDELETED(src) && !QDELETED(body))
			refresh()
			return body.nutrition != previous
		return FALSE
	if((SEND_SIGNAL(body, COMSIG_CARBON_CHECK_NUTRITION, amount, limit, source, storage) & COMPONENT_NUTRITION_BLOCKED) || storage != available_storage())
		return FALSE
	var/result = SEND_SIGNAL(body, COMSIG_CARBON_ADJUST_NUTRITION, amount, limit, source, storage)
	return (result & COMPONENT_NUTRITION_APPLIED) && !(result & COMPONENT_NUTRITION_BLOCKED)

/datum/component/power_supply/proc/on_station_charge(mob/living/carbon/body, amount, repairs)
	SIGNAL_HANDLER
	if(amount <= 0 || QDELETED(src) || body != parent || (SEND_SIGNAL(body, COMSIG_LIVING_POWER_CAPABILITIES) & POWER_CAP_BLOCKED))
		return
	var/datum/storage = available_storage()
	if(storage)
		transfer_energy(body, storage, src, amount / 10, NUTRITION_LEVEL_WELL_FED)

#define SYNTH_SHUTDOWN_RANGE 3
#define SYNTH_SHUTDOWN_DURATION (5 SECONDS)

/datum/component/power_supply/proc/reset_shutdown()
	var/datum/status_effect/incapacitating/unconscious/effect = shutdown_effect?.resolve()
	shutdown_effect = null
	effect?.withdraw(REF(src))

/datum/component/power_supply/proc/refresh(sync_level = TRUE)
	var/mob/living/carbon/body = parent
	var/datum/power_sources/current = sources
	if(QDELETED(src) || QDELETED(body) || !current)
		return
	var/datum/power_source/output
	var/level
	READ_POWER_OUTPUT(current.outputs, body, output, level)
	if(current.mirrors_supply() && (sync_level || !output || output != current.charge_target))
		if(!output)
			level = 0
		if(body.nutrition != level)
			body.set_nutrition(level)
	if(QDELETED(src) || QDELETED(body) || sources != current)
		return
	if(!length(current.consumers) && !current.reserve)
		reset_shutdown()
		return
	if(body.stat == DEAD)
		return
	if(output || (current.uses_shared_reserve() && body.nutrition > 0))
		if(shutdown_effect)
			reset_shutdown()
			if(!QDELETED(body) && !body.IsUnconscious())
				to_chat(body, span_notice("Питание восстановлено. Вы приходите в себя."))
		if(!QDELETED(body) && output && output == current.charge_target)
			SEND_SIGNAL(body, COMSIG_CARBON_POWER_LEVEL)
		return
	if(!shutdown_effect?.resolve())
		var/no_storage = !length(current.outputs) && !current.uses_shared_reserve()
		body.visible_message(
			span_warning(no_storage ? "[body] отключается без питания." : "[body] отключается из-за разрядки накопителя."),
			span_danger(no_storage ? "Нет питания! Системы отключаются." : "Накопитель разряжен! Системы отключаются."),
			vision_distance = SYNTH_SHUTDOWN_RANGE,
		)
		playsound(body, 'sound/machines/synth_battery_empty.ogg', 25, FALSE, extrarange = SYNTH_SHUTDOWN_RANGE - SOUND_RANGE, ignore_walls = FALSE, local_only = TRUE)
	var/datum/status_effect/incapacitating/unconscious/effect = body.Unconscious(SYNTH_SHUTDOWN_DURATION, TRUE, TRUE, REF(src))
	if(!QDELETED(effect))
		if(QDELETED(src) || parent != body || !sources || sources.select_output(body) || (sources.uses_shared_reserve() && body.nutrition > 0))
			effect.withdraw(REF(src))
		else
			shutdown_effect = WEAKREF(effect)

#undef SYNTH_SHUTDOWN_RANGE
#undef SYNTH_SHUTDOWN_DURATION
#undef READ_POWER_OUTPUT
