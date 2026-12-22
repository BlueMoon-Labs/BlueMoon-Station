#define FORGE_WASH_VAT_BASE_VOLUME 600
#define FORGE_WASH_VAT_MAX_INGOTS 3
#define FORGE_WASH_VAT_LIQUID_PER_INGOT 20
#define FORGE_WASH_VAT_CLEANER_COST 5
#define FORGE_WASH_VAT_PUMP_COOLDOWN (0.2 SECONDS)
#define FORGE_WASH_VAT_UI_INTERVAL (0.4 SECONDS)

/datum/component/plumbing/simple_demand/all_dirs/wash_vat/send_request(dir)
	var/obj/machinery/forge_machine/wash_vat/vat = parent
	if(!istype(vat))
		return
	var/datum/ductnet/net = ducts[num2text(dir)]
	if(!net)
		return
	var/list/allowed_reagent_types = list()
	for(var/A in net.suppliers)
		var/datum/component/plumbing/supplier = A
		if(!supplier?.reagents)
			continue
		for(var/datum/reagent/reagent as anything in supplier.reagents.reagent_list)
			if(vat.is_allowed_vat_reagent(reagent))
				allowed_reagent_types |= reagent.type
	if(!length(allowed_reagent_types))
		return
	var/amount = MACHINE_REAGENT_TRANSFER / length(allowed_reagent_types)
	for(var/reagent_type in allowed_reagent_types)
		process_request(amount, reagent_type, dir)

/obj/machinery/forge_machine/wash_vat
	name = "forge wash vat"
	desc = "Чугунная ванна с мешалкой и сливным краном. Вымывает шлак и углеродную взвесь из горячих слитков перед ковкой."
	icon = 'icons/obj/objects.dmi'
	icon_state = "vat"
	circuit = /obj/item/circuitboard/machine/forge_wash_vat
	color = "#9baeb1"

	var/list/loaded_ingots = list()
	var/mob/living/operator
	var/wash_active = FALSE
	var/wash_pressure = 50
	var/wash_target_min = 46
	var/wash_target_max = 64
	var/wash_progress = 0
	var/wash_cleaner_active = FALSE
	var/last_pump_at = 0
	var/last_message = "Ванна пуста. Загрузите слитки и залейте воду или пиво."

/obj/machinery/forge_machine/wash_vat/Initialize(mapload)
	. = ..()
	if(reagents)
		reagents.maximum_volume = FORGE_WASH_VAT_BASE_VOLUME + part_capacity
	AddComponent(/datum/component/plumbing/simple_demand/all_dirs/wash_vat, anchored)
	last_ui_update = world.time
	AddElement(/datum/element/contextual_screentip_bare_hands, lmb_text = list(
		INTENT_HELP = "Открыть панель",
		INTENT_GRAB = "Слить жидкость и выгрузить слитки",
	))
	update_appearance()

/obj/machinery/forge_machine/wash_vat/RefreshParts()
	. = ..()
	if(reagents)
		reagents.maximum_volume = FORGE_WASH_VAT_BASE_VOLUME + part_capacity

/obj/machinery/forge_machine/wash_vat/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	for(var/obj/item/ingot/forged/ingot in loaded_ingots)
		ingot.forceMove(get_turf(src) || src)
	loaded_ingots.Cut()
	wash_cleaner_active = FALSE
	operator = null
	return ..()

/obj/machinery/forge_machine/wash_vat/is_forge_busy()
	return wash_active

/obj/machinery/forge_machine/wash_vat/update_appearance(updates)
	. = ..()
	color = wash_active ? "#79aeb8" : "#9baeb1"

/obj/machinery/forge_machine/wash_vat/examine(mob/user)
	. = ..()
	. += span_notice("Загружено слитков: <b>[loaded_ingots.len]</b> / [FORGE_WASH_VAT_MAX_INGOTS].")
	. += span_notice("Жидкость: <b>[get_wash_liquid_amount()]</b> / [reagents ? reagents.maximum_volume : 0] ед. (вода: [get_wash_liquid_amount(/datum/reagent/water)], пиво: [get_wash_liquid_amount(/datum/reagent/consumable/ethanol/beer)]).")
	. += span_notice("Для промывки подходит вода или пиво. Промывка требует давления в зелёной зоне.")
	. += span_notice("К ванне можно подключить жидкостные трубки: из сети она автоматически набирает воду, пиво и моющее средство. Откручивание ванны ключом отключает трубки.")
	. += span_notice("Клик открывает панель ванны. Клик пустой рукой с интентом «Захват» сливает жидкость и выгружает слитки.")

/obj/machinery/forge_machine/wash_vat/proc/get_forge_user_skill(mob/user)
	if(!user || QDELETED(user) || !user.mind)
		return 0
	return user.mind.get_skill_level(FORGE_SKILL)

/obj/machinery/forge_machine/wash_vat/proc/get_wash_stats(mob/user)
	var/skill = get_forge_user_skill(user || operator)
	var/use_cleaner = wash_active ? wash_cleaner_active : reagents?.has_reagent(/datum/reagent/space_cleaner, FORGE_WASH_VAT_CLEANER_COST)
	var/half_width = clamp(9 + (skill * 0.65) + (part_precision * 2), 9, 24)
	var/leak = clamp(7.5 - (skill * 0.12) - (part_precision * 0.4), 3.5, 7.5)
	var/gain = clamp(4.5 + (skill * 0.16), 4.5, 7.5)
	if(use_cleaner)
		leak *= 0.9
		gain *= 1.25
	gain /= max(0.35, part_speed)
	return list(
		"half_width" = half_width,
		"leak" = leak,
		"gain" = gain,
		"center" = 55,
		"cleaner" = use_cleaner,
	)

/obj/machinery/forge_machine/wash_vat/proc/is_wash_liquid(datum/reagent/reagent)
	if(!reagent)
		return FALSE
	return istype(reagent, /datum/reagent/water) || istype(reagent, /datum/reagent/consumable/ethanol/beer)

/obj/machinery/forge_machine/wash_vat/proc/is_allowed_vat_reagent(datum/reagent/reagent)
	if(!reagent)
		return FALSE
	return is_wash_liquid(reagent) || istype(reagent, /datum/reagent/space_cleaner)

/obj/machinery/forge_machine/wash_vat/proc/get_wash_liquid_amount(reagent_filter = null)
	if(!reagents)
		return 0
	var/amount = 0
	for(var/datum/reagent/reagent as anything in reagents.reagent_list)
		if(!is_wash_liquid(reagent))
			continue
		if(reagent_filter && !istype(reagent, reagent_filter))
			continue
		amount += reagent.volume
	return round(amount, 0.1)

/obj/machinery/forge_machine/wash_vat/proc/consume_wash_liquid(amount)
	if(!reagents || amount <= 0)
		return 0
	var/remaining = amount
	var/removed = 0
	for(var/datum/reagent/reagent as anything in reagents.reagent_list.Copy())
		if(remaining <= 0)
			break
		if(!is_wash_liquid(reagent))
			continue
		var/take = min(remaining, reagent.volume)
		if(take <= 0)
			continue
		reagents.remove_reagent(reagent.type, take)
		remaining -= take
		removed += take
	return removed

/obj/machinery/forge_machine/wash_vat/proc/get_wash_liquid_cost()
	return loaded_ingots.len * FORGE_WASH_VAT_LIQUID_PER_INGOT

/obj/machinery/forge_machine/wash_vat/proc/get_loaded_purity()
	if(!loaded_ingots.len)
		return 0
	var/total_purity = 0
	for(var/obj/item/ingot/forged/ingot in loaded_ingots)
		total_purity += ingot.purity
	return round(total_purity / loaded_ingots.len, 0.1)

/obj/machinery/forge_machine/wash_vat/proc/operator_available()
	if(!operator || QDELETED(operator))
		return FALSE
	if(!operator.client)
		return FALSE
	if(operator.stat != CONSCIOUS)
		return FALSE
	return in_range(src, operator)

/obj/machinery/forge_machine/wash_vat/proc/can_start_wash(mob/user, set_message = TRUE)
	if(wash_active)
		return FALSE
	if(!is_operational())
		if(set_message)
			last_message = "Ванна обесточена: промывка недоступна."
		return FALSE
	if(!loaded_ingots.len)
		if(set_message)
			last_message = "Сначала загрузите слитки в ванну."
		return FALSE
	if(get_wash_liquid_amount() < get_wash_liquid_cost())
		if(set_message)
			last_message = "Недостаточно воды или пива: нужно [get_wash_liquid_cost()] ед."
		return FALSE
	var/purity_total = 0
	for(var/obj/item/ingot/forged/ingot in loaded_ingots)
		purity_total += ingot.purity
	if(purity_total >= loaded_ingots.len * FORGE_PURITY_MAX)
		if(set_message)
			last_message = "Все слитки уже очищены до предела."
		return FALSE
	return TRUE

/obj/machinery/forge_machine/wash_vat/proc/load_ingot(obj/item/ingot/forged/ingot, mob/user)
	if(wash_active)
		to_chat(user, span_warning("Ванна уже работает."))
		return TRUE
	if(loaded_ingots.len >= FORGE_WASH_VAT_MAX_INGOTS)
		to_chat(user, span_warning("В ванну помещается не больше [FORGE_WASH_VAT_MAX_INGOTS] слитков."))
		return TRUE
	if(!user.transferItemToLoc(ingot, src))
		return TRUE
	loaded_ingots += ingot
	last_message = "Загружен [ingot.name]."
	update_appearance()
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/forge_machine/wash_vat/insert_item(obj/item/I, mob/user)
	if(I.reagents?.total_volume)
		for(var/datum/reagent/reagent as anything in I.reagents.reagent_list)
			if(!is_allowed_vat_reagent(reagent))
				to_chat(user, span_warning("В ванну можно заливать только воду, пиво и моющее средство."))
				return TRUE
	return ..()

/obj/machinery/forge_machine/wash_vat/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/ingot/forged))
		load_ingot(I, user)
		ui_interact(user)
		return TRUE
	if(I.reagents && I.reagents.total_volume)
		insert_item(I, user)
		ui_interact(user)
		return TRUE
	return ..()

/obj/machinery/forge_machine/wash_vat/attack_hand(mob/user)
	if(user?.a_intent == INTENT_GRAB)
		eject_ingots(user, TRUE)
		return TRUE
	ui_interact(user)
	return TRUE

/obj/machinery/forge_machine/wash_vat/AltClick(mob/user)
	if(!Adjacent(user))
		return ..()
	eject_ingots(user)
	return TRUE

/obj/machinery/forge_machine/wash_vat/proc/eject_ingots(mob/user, drain_reagents = FALSE)
	if(wash_active)
		if(user)
			to_chat(user, span_warning(drain_reagents ? "Нельзя слить жидкость во время промывки." : "Нельзя выгрузить слитки во время промывки."))
		return
	if(!loaded_ingots.len && !(drain_reagents && reagents?.total_volume))
		last_message = drain_reagents ? "В ванне нет жидкости и слитков." : "В ванне нет слитков."
		if(user)
			to_chat(user, span_warning(last_message))
		SStgui.update_uis(src)
		return
	var/ejected_ingots = loaded_ingots.len
	for(var/obj/item/ingot/forged/ingot in loaded_ingots)
		if(user && user.put_in_hands(ingot))
			continue
		ingot.forceMove(get_turf(src) || src)
	loaded_ingots.Cut()
	var/had_liquid = reagents?.total_volume
	if(drain_reagents && had_liquid)
		reagents.clear_reagents()
	if(drain_reagents)
		if(ejected_ingots && had_liquid)
			last_message = "Слитки выгружены, жидкость слита из ванны."
		else if(ejected_ingots)
			last_message = "Слитки выгружены из ванны."
		else
			last_message = "Жидкость слита из ванны."
	else
		last_message = "Слитки выгружены из ванны. Жидкость осталась в ванне."
	if(user)
		to_chat(user, span_notice(last_message))
	SStgui.update_uis(src)

/obj/machinery/forge_machine/wash_vat/proc/start_wash(mob/user)
	if(!can_start_wash(user))
		to_chat(user, span_warning(last_message))
		return FALSE
	if(operator && operator != user && operator_available())
		to_chat(user, span_warning("Ванной уже управляет другой кузнец."))
		return FALSE
	var/list/stats = get_wash_stats(user)
	var/used_cleaner = stats["cleaner"]
	consume_wash_liquid(get_wash_liquid_cost())
	if(used_cleaner)
		reagents.remove_reagent(/datum/reagent/space_cleaner, FORGE_WASH_VAT_CLEANER_COST)
	operator = user
	wash_active = TRUE
	wash_cleaner_active = used_cleaner
	wash_pressure = 55
	wash_progress = 0
	last_pump_at = 0
	wash_target_min = clamp(stats["center"] - stats["half_width"], 0, 100)
	wash_target_max = clamp(stats["center"] + stats["half_width"], 0, 100)
	last_message = "Промывка началась. Качайте насос и держите давление в зелёной зоне."
	if(used_cleaner)
		last_message += " Моющее средство ускоряет очистку."
	use_power = ACTIVE_POWER_USE
	START_PROCESSING(SSfastprocess, src)
	update_appearance()
	playsound(src, 'sound/effects/bubbles.ogg', 35, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.9, 1.1))
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/forge_machine/wash_vat/proc/pump(mob/user)
	if(!wash_active)
		return FALSE
	if(operator && operator != user && operator_available())
		to_chat(user, span_warning("Ванной уже управляет другой кузнец."))
		return FALSE
	if(world.time < last_pump_at + FORGE_WASH_VAT_PUMP_COOLDOWN)
		return FALSE
	if(!operator_available())
		operator = user
	last_pump_at = world.time
	wash_pressure = min(100, wash_pressure + 12)
	playsound(src, 'sound/effects/watersplash.ogg', 18, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.8, 1.12))
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/forge_machine/wash_vat/proc/finish_wash()
	if(!wash_active)
		return
	wash_active = FALSE
	wash_progress = 0
	var/list/stats = get_wash_stats(operator)
	wash_pressure = stats["center"]
	var/cleaned = 0
	for(var/obj/item/ingot/forged/ingot in loaded_ingots)
		if(ingot.add_purity(1))
			cleaned++
	if(cleaned)
		var/earned_points = max(1, cleaned * 2)
		var/datum/forge_codex/codex = get_forge_codex(operator)
		if(codex)
			codex.forge_points += earned_points
		last_message = "Промывка завершена. Очищено слитков: [cleaned]. Получено [earned_points] кузнечных очков."
		playsound(src, 'sound/machines/chime.ogg', 32, TRUE)
	else
		last_message = "Промывка завершена, но слитки уже были чистыми."
	wash_cleaner_active = FALSE
	operator = null
	use_power = IDLE_POWER_USE
	STOP_PROCESSING(SSfastprocess, src)
	update_appearance()
	SStgui.update_uis(src)

/obj/machinery/forge_machine/wash_vat/process(seconds_per_tick)
	bill_processing_power()
	if(operator && QDELETED(operator))
		operator = null
	if(!wash_active)
		STOP_PROCESSING(SSfastprocess, src)
		return
	if(!is_operational())
		last_message = "Ванна обесточена. Промывка приостановлена."
	else
		var/list/stats = get_wash_stats(operator)
		wash_pressure = max(0, wash_pressure - (stats["leak"] * seconds_per_tick))
		if(wash_pressure >= wash_target_min && wash_pressure <= wash_target_max)
			wash_progress = min(100, wash_progress + (stats["gain"] * seconds_per_tick))
		else if(wash_pressure > wash_target_max + 12)
			wash_progress = max(0, wash_progress - (stats["gain"] * 0.8 * seconds_per_tick))
		if(wash_progress >= 100)
			finish_wash()
			return
		if(world.time >= last_ui_update + FORGE_WASH_VAT_UI_INTERVAL)
			last_ui_update = world.time
			SStgui.update_uis(src)

/obj/machinery/forge_machine/wash_vat/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "ForgeWasher", "Промывочная ванна")
		ui.open()

/obj/machinery/forge_machine/wash_vat/ui_data(mob/user)
	. = list()
	if(operator && QDELETED(operator))
		operator = null
	.["active"] = wash_active
	.["pressure"] = round(wash_pressure, 0.1)
	.["target_min"] = round(wash_target_min, 0.1)
	.["target_max"] = round(wash_target_max, 0.1)
	.["progress"] = round(wash_progress, 0.1)
	.["skill"] = get_forge_user_skill(user)
	var/datum/forge_codex/forge_codex = get_forge_codex(user)
	.["points"] = forge_codex ? forge_codex.forge_points : 0
	.["message"] = last_message
	.["water"] = get_wash_liquid_amount(/datum/reagent/water)
	.["beer"] = get_wash_liquid_amount(/datum/reagent/consumable/ethanol/beer)
	.["water_max"] = reagents ? reagents.maximum_volume : 0
	.["liquid_cost"] = get_wash_liquid_cost()
	.["cleaner"] = wash_active ? wash_cleaner_active : reagents?.has_reagent(/datum/reagent/space_cleaner, FORGE_WASH_VAT_CLEANER_COST)
	.["purity"] = get_loaded_purity()
	.["max_purity"] = FORGE_PURITY_MAX
	.["can_start"] = can_start_wash(user, FALSE)
	.["ingots"] = list()
	for(var/obj/item/ingot/forged/ingot in loaded_ingots)
		.["ingots"] += list(list(
			"name" = ingot.name,
			"material" = ingot.forge_material?.name,
			"quality" = forge_quality_name(ingot.quality),
			"quality_color" = forge_quality_color(ingot.quality),
			"form" = forge_form_title(ingot.blank_form),
			"purity" = ingot.purity,
			"purity_name" = forge_purity_name(ingot.purity),
			"purity_max" = FORGE_PURITY_MAX,
		))

/obj/machinery/forge_machine/wash_vat/ui_act(action, params)
	. = ..()
	if(.)
		return
	var/mob/user = usr
	if(!user)
		return TRUE

	switch(action)
		if("start")
			start_wash(user)
		if("pump")
			pump(user)
		if("eject")
			eject_ingots(user)
			return TRUE
		if("close")
			SStgui.close_user_uis(user, src)
			return TRUE

	SStgui.update_uis(src)
	return TRUE

/obj/item/circuitboard/machine/forge_wash_vat
	name = "forge wash vat (circuit board)"
	build_path = /obj/machinery/forge_machine/wash_vat
	req_components = list(
		/obj/item/stock_parts/manipulator = 1,
		/obj/item/stock_parts/micro_laser = 1,
		/obj/item/stock_parts/matter_bin = 1,
	)
