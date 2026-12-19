
/obj/machinery/forge_machine
	name = "forge machine"
	desc = "Станок для выплавки и ковки оборудования."
	density = TRUE
	anchored = TRUE
	use_power = IDLE_POWER_USE
	idle_power_usage = 20
	active_power_usage = 500
	init_process = FALSE
	interaction_flags_machine = INTERACT_MACHINE_OPEN

	var/list/stored_stacks = list()
	var/list/stored_components = list()
	var/datum/gas_mixture/gas_contents
	var/fuel_units = 0
	var/fuel_quality_sum = 0
	var/max_fuel_units = 500
	var/last_ui_update = 0
	var/next_ambience = 0
	var/part_speed = 1
	var/part_precision = 0
	var/part_capacity = 0
	var/upgrade_speed = 0
	var/upgrade_precision = 0
	var/upgrade_capacity = 0
	var/forge_upgrade_count = 0
	var/max_forge_upgrades = 3
	var/next_power_bill = 0

/obj/machinery/forge_machine/proc/is_forge_busy()
	return FALSE

// Иконки печи и универсального станка больше одного тайла, поэтому
// стандартный IsObscured() проверяет соседний тайл (северный/восточный)
// и блокирует клик по машине из-за двери, окна или другого плотного объекта рядом.
/obj/machinery/forge_machine/IsObscured()
	if(!isturf(loc))
		return FALSE
	for(var/atom/movable/AM in loc)
		if(AM == src)
			continue
		if((AM.flags_1 & PREVENT_CLICK_UNDER_1) && AM.density && AM.layer > layer)
			return TRUE
	return FALSE

/obj/machinery/forge_machine/proc/bill_processing_power()
	if(!use_power)
		return
	if(world.time < next_power_bill)
		return
	next_power_bill = world.time + SSmachines.wait
	auto_use_power()

/obj/machinery/forge_machine/proc/play_forge_ambience()
	if(world.time < next_ambience)
		return
	next_ambience = world.time + 30 SECONDS
	playsound(src, FORGE_SFX_FORGE_LOOP, 20, TRUE)

/obj/machinery/forge_machine/proc/forge_fuel_value(obj/item/I)
	if(istype(I, /obj/item/stack/sheet/mineral/plasma))
		return 10
	if(istype(I, /obj/item/stack/sheet/mineral/coal))
		return 5
	if(istype(I, /obj/item/stack/sheet/mineral/wood))
		return 3
	return 0

/obj/machinery/forge_machine/proc/forge_fuel_grade(obj/item/I)
	if(istype(I, /obj/item/stack/sheet/mineral/plasma))
		return 2
	if(istype(I, /obj/item/stack/sheet/mineral/coal))
		return 1
	return 0

/obj/machinery/forge_machine/proc/get_fuel_quality()
	if(fuel_units <= 0)
		return 0
	return clamp(fuel_quality_sum / fuel_units, 0, 2)

/proc/forge_fuel_quality_name(quality)
	switch(clamp(round(quality), 0, 2))
		if(0)
			return "слабое"
		if(1)
			return "стабильное"
		else
			return "плазменное"

/obj/machinery/forge_machine/proc/get_held_action(obj/item/I)
	if(!I)
		return null
	if(forge_fuel_value(I))
		return "fuel"
	if(istype(I, /obj/item/tank) || istype(I, /obj/item/stack) || istype(I, /obj/item/forge_component) || istype(I, /obj/item/assembly/signaler/anomaly) || istype(I, /obj/item/clothing/gloves) || istype(I, /obj/item/clothing/shoes))
		return "chamber"
	if(I.reagents?.total_volume)
		return "chamber"
	return null

/obj/machinery/forge_machine/proc/try_fuel_item(obj/item/I, mob/user)
	var/fuel_value = forge_fuel_value(I)
	if(!fuel_value)
		return FALSE
	if(fuel_units >= max_fuel_units)
		to_chat(user, span_warning("Топливный резервуар [src] уже полон."))
		return TRUE
	var/obj/item/stack/fuel_stack = I
	if(!istype(fuel_stack))
		return FALSE
	var/fuel_grade = forge_fuel_grade(I)
	fuel_stack.use(1)
	var/units_before = fuel_units
	fuel_units = min(max_fuel_units, fuel_units + fuel_value)
	fuel_quality_sum += max(0, fuel_units - units_before) * fuel_grade
	to_chat(user, span_notice("Вы подкладываете топливо. Запас: [fuel_units]/[max_fuel_units]. Качество: [forge_fuel_quality_name(get_fuel_quality())]."))
	playsound(src, 'sound/machines/hiss.ogg', 35, TRUE)
	return TRUE

/obj/machinery/forge_machine/proc/grant_forge_xp(mob/living/user, amount)
	if(!user?.mind || amount <= 0)
		return
	var/datum/skill/level/forge_skill = GLOB.skill_datums[FORGE_SKILL]
	if(!forge_skill)
		return
	var/datum/forge_codex/codex = get_forge_codex(user)
	if(codex)
		amount = round(max(0, amount) * max(0, codex.get_xp_multiplier()))
	if(amount <= 0)
		return
	var/current_xp = user.mind.get_skill_value(FORGE_SKILL, FALSE)
	var/maximum_xp = forge_skill.get_skill_level_value(forge_skill.max_levels)
	if(current_xp >= maximum_xp)
		return
	var/affinity = max(user.mind.get_skill_affinity(FORGE_SKILL), 0.1)
	var/adjusted_gain = min(amount, max(0, (maximum_xp - current_xp) / affinity))
	if(adjusted_gain <= 0)
		return
	user.mind.auto_gain_experience(FORGE_SKILL, adjusted_gain, maximum_xp + 1, silent = FALSE)

/obj/machinery/forge_machine/Initialize(mapload)
	. = ..()
	create_reagents(500, TRANSPARENT)
	gas_contents = new /datum/gas_mixture(500)
	gas_contents.set_volume(500)
	last_ui_update = world.time
	RefreshParts()

/obj/machinery/forge_machine/RefreshParts()
	. = ..()
	var/manipulator_rating = 1
	var/laser_rating = 1
	var/bin_rating = 1
	if(component_parts)
		for(var/obj/item/stock_parts/part in component_parts)
			if(istype(part, /obj/item/stock_parts/manipulator))
				manipulator_rating += part.rating - 1
			else if(istype(part, /obj/item/stock_parts/micro_laser))
				laser_rating += part.rating - 1
			else if(istype(part, /obj/item/stock_parts/matter_bin))
				bin_rating += part.rating - 1
	part_speed = clamp(1 - (manipulator_rating - 1) * 0.07, 0.55, 1)
	part_precision = clamp(round((laser_rating - 1) * 0.5), 0, 3)
	part_capacity = clamp((bin_rating - 1) * 100, 0, 300)
	part_speed = clamp(part_speed - (upgrade_speed * 0.08), 0.35, 1)
	part_precision = min(part_precision + upgrade_precision, 6)
	part_capacity += upgrade_capacity * 100
	max_fuel_units = 500 + part_capacity * 2
	if(reagents)
		reagents.maximum_volume = 500 + part_capacity
	if(gas_contents)
		gas_contents.set_volume(500 + part_capacity)
	maptext = null

/obj/machinery/forge_machine/Destroy()
	var/turf/drop_turf = get_turf(src)
	for(var/obj/item/stack/stack in stored_stacks)
		stack.forceMove(drop_turf || src)
	for(var/obj/item/item in stored_components)
		item.forceMove(drop_turf || src)
	if(drop_turf && gas_contents?.total_moles())
		drop_turf.assume_air(gas_contents)
	QDEL_NULL(reagents)
	QDEL_NULL(gas_contents)
	stored_stacks.Cut()
	stored_components.Cut()
	return ..()

/obj/machinery/forge_machine/proc/is_component_item(obj/item/I)
	return istype(I, /obj/item/forge_component) || istype(I, /obj/item/assembly/signaler/anomaly) || istype(I, /obj/item/stock_parts) || istype(I, /obj/item/clothing/gloves) || istype(I, /obj/item/clothing/shoes) || istype(I, /obj/item/melee/baton/cattleprod)

/obj/machinery/forge_machine/proc/is_loadable_item(obj/item/I)
	if(istype(I, /obj/item/stack) || istype(I, /obj/item/tank) || is_component_item(I))
		return TRUE
	if(I.reagents)
		return TRUE
	return FALSE

/obj/machinery/forge_machine/examine(mob/user)
	. = ..()
	if(forge_upgrade_count)
		. += span_notice("Кузнечные модули: <b>[forge_upgrade_count]/[max_forge_upgrades]</b>.")
		. += span_notice("Привод: <b>[upgrade_speed]</b> · Стабилизатор: <b>[upgrade_precision]</b> · Резервуар: <b>[upgrade_capacity]</b>.")
	else
		. += span_notice("Можно установить до <b>[max_forge_upgrades]</b> кузнечных модулей.")
	. += span_notice("Газопровод: [get_forge_pipe_status()]. Приёмный контур: до [FORGE_PIPE_GAS_CAP] моль.")

/obj/machinery/forge_machine/proc/install_forge_upgrade(obj/item/forge_upgrade/module, mob/user)
	if(!module)
		return FALSE
	if(is_forge_busy())
		to_chat(user, span_warning("Нельзя устанавливать модуль во время работы [src]."))
		return TRUE
	if(forge_upgrade_count >= max_forge_upgrades)
		to_chat(user, span_warning("В [src] уже установлен максимум кузнечных модулей."))
		return TRUE
	var/module_name = module.name
	switch(module.upgrade_stat)
		if("speed")
			upgrade_speed++
		if("precision")
			upgrade_precision++
		if("capacity")
			upgrade_capacity++
		else
			return FALSE
	forge_upgrade_count++
	qdel(module)
	RefreshParts()
	to_chat(user, span_notice("Вы устанавливаете [module_name] в [src]. Модулей: [forge_upgrade_count]/[max_forge_upgrades]."))
	playsound(src, 'sound/items/deconstruct.ogg', 30, TRUE)
	return TRUE

/obj/machinery/forge_machine/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/forge_upgrade))
		return install_forge_upgrade(I, user)
	if(is_loadable_item(I))
		ui_interact(user)
		return TRUE
	return ..()

/obj/machinery/forge_machine/screwdriver_act(mob/living/user, obj/item/I)
	if(is_forge_busy())
		balloon_alert(user, "Занято!")
		return STOP_ATTACK_PROC_CHAIN
	if(default_deconstruction_screwdriver(user, icon_state, icon_state, I))
		return STOP_ATTACK_PROC_CHAIN
	return ..()

/obj/machinery/forge_machine/crowbar_act(mob/living/user, obj/item/I)
	if(is_forge_busy())
		balloon_alert(user, "Занято!")
		return STOP_ATTACK_PROC_CHAIN
	if(default_deconstruction_crowbar(I))
		return STOP_ATTACK_PROC_CHAIN
	return ..()

/obj/machinery/forge_machine/proc/insert_item(obj/item/I, mob/user)
	if(is_forge_busy())
		to_chat(user, span_warning("Нельзя загружать материалы во время работы [src]."))
		return TRUE

	if(istype(I, /obj/item/tank))
		var/obj/item/tank/gas_tank = I
		if(!gas_tank.air_contents)
			to_chat(user, span_warning("В [gas_tank] нет газа."))
			return TRUE
		gas_tank.air_contents.transfer_to(gas_contents, min(50, gas_tank.air_contents.total_moles()))
		to_chat(user, span_notice("Вы подключаете [gas_tank] к газовому порту [src] и перекачиваете часть газа."))
		playsound(src, 'sound/machines/hiss.ogg', 40, TRUE)
		return TRUE

	if(I.reagents)
		if(!I.reagents.total_volume)
			to_chat(user, span_warning("В [I] нет реагентов."))
			return TRUE
		var/free_volume = reagents.maximum_volume - reagents.total_volume
		if(free_volume <= 0)
			to_chat(user, span_warning("Резервуар [src] заполнен."))
			return TRUE
		var/transferred = I.reagents.trans_to(src, min(250, free_volume, I.reagents.total_volume))
		if(transferred)
			to_chat(user, span_notice("Вы переливаете [round(transferred, 0.1)] ед. реагентов из [I] в [src]."))
		else
			to_chat(user, span_warning("Реагенты не удалось перелить."))
		return TRUE

	if(istype(I, /obj/item/stack))
		var/obj/item/stack/stack = I
		if(!user.transferItemToLoc(stack, src))
			return TRUE
		for(var/obj/item/stack/stored_stack in stored_stacks)
			if(stack.can_merge(stored_stack))
				stack.merge(stored_stack)
				if(QDELETED(stack))
					break
		if(QDELETED(stack))
			return TRUE
		stored_stacks += stack
		to_chat(user, span_notice("Вы загружаете [stack] в [src]."))
		return TRUE

	if(is_component_item(I))
		if(stored_components.len >= 24)
			to_chat(user, span_warning("В [src] не осталось свободного места для компонентов."))
			return TRUE
		if(!user.transferItemToLoc(I, src))
			return TRUE
		stored_components += I
		to_chat(user, span_notice("Вы загружаете [I] в [src]."))
		return TRUE

	return FALSE

/obj/machinery/forge_machine/wrench_act(mob/living/user, obj/item/I)
	. = ..()
	default_unfasten_wrench(user, I, 5)
	return TRUE

/obj/machinery/forge_machine/proc/get_stack_amount(stack_path)
	var/amount = 0
	for(var/obj/item/stack/stack in stored_stacks)
		if(istype(stack, stack_path))
			amount += stack.amount
	return amount

/obj/machinery/forge_machine/proc/consume_stack(stack_path, amount)
	var/remaining = amount
	for(var/obj/item/stack/stack in stored_stacks.Copy())
		if(remaining <= 0)
			break
		if(!istype(stack, stack_path))
			continue
		var/used = min(stack.amount, remaining)
		stack.use(used)
		remaining -= used
		if(QDELETED(stack))
			stored_stacks -= stack
	return remaining <= 0

/obj/machinery/forge_machine/proc/get_component_amount(component_path)
	var/amount = 0
	for(var/obj/item/component in stored_components)
		if(istype(component, component_path))
			amount++
	return amount

/obj/machinery/forge_machine/proc/find_component(component_path)
	for(var/obj/item/component in stored_components)
		if(istype(component, component_path))
			return component
	return null

/obj/machinery/forge_machine/proc/consume_component(component_path, amount = 1)
	var/remaining = amount
	for(var/obj/item/component in stored_components.Copy())
		if(remaining <= 0)
			break
		if(!istype(component, component_path))
			continue
		stored_components -= component
		qdel(component)
		remaining--
	return remaining <= 0

/obj/machinery/forge_machine/proc/has_reagent(reagent_path, amount)
	return reagents?.has_reagent(reagent_path, amount)

/obj/machinery/forge_machine/proc/consume_reagent(reagent_path, amount)
	return reagents?.remove_reagent(reagent_path, amount)

/obj/machinery/forge_machine/proc/has_gas(gas_id, moles)
	if(!gas_contents)
		return FALSE
	return gas_contents.get_moles(gas_id) >= moles

/obj/machinery/forge_machine/proc/consume_gas(gas_id, moles)
	if(!gas_contents)
		return FALSE
	gas_contents.adjust_moles(gas_id, -moles)
	return TRUE

/proc/forge_pipe_gas_types()
	var/static/list/gas_types
	if(isnull(gas_types))
		gas_types = list()
		for(var/recipe_id in GLOB.forge_recipes)
			var/datum/forge_recipe/recipe = GLOB.forge_recipes[recipe_id]
			if(recipe.fuel_type && recipe.fuel_type != "any" && recipe.fuel_type != "none" && !(recipe.fuel_type in gas_types))
				gas_types += recipe.fuel_type
			for(var/gas_id in recipe.gases)
				if(!(gas_id in gas_types))
					gas_types += gas_id
	return gas_types

/obj/machinery/forge_machine/proc/find_connected_gas_pipes()
	. = list()
	var/turf/base_turf = get_turf(src)
	if(!base_turf)
		return
	var/list/checked_turfs = list(base_turf)
	for(var/direction in GLOB.cardinals)
		var/turf/neighbor = get_step(base_turf, direction)
		if(neighbor)
			checked_turfs += neighbor
	for(var/turf/check_turf in checked_turfs)
		for(var/obj/machinery/atmospherics/pipe/pipe in check_turf)
			if(pipe.parent?.air)
				. += pipe

/obj/machinery/forge_machine/proc/refill_gas_from_pipes()
	if(!gas_contents)
		return 0
	var/list/gas_types = forge_pipe_gas_types()
	if(!length(gas_types))
		return 0
	var/space = FORGE_PIPE_GAS_CAP - gas_contents.total_moles()
	if(space <= 0)
		return 0
	var/moved_total = 0
	for(var/obj/machinery/atmospherics/pipe/pipe in find_connected_gas_pipes())
		if(space <= 0)
			break
		var/datum/pipeline/pipeline = pipe.parent
		var/datum/gas_mixture/pipe_air = pipeline?.air
		if(!pipe_air)
			continue
		var/moved_pipe = 0
		for(var/gas_id in gas_types)
			if(space <= 0)
				break
			var/available = pipe_air.get_moles(gas_id)
			if(available <= 0)
				continue
			var/take = min(available, space)
			if(take <= 0)
				continue
			pipe_air.adjust_moles(gas_id, -take)
			gas_contents.adjust_moles(gas_id, take)
			space -= take
			moved_pipe += take
			moved_total += take
		if(moved_pipe > 0)
			pipeline.mark_dirty()
	return moved_total

/obj/machinery/forge_machine/proc/get_forge_pipe_status()
	var/list/pipes = find_connected_gas_pipes()
	if(!length(pipes))
		return "не подключён (нужна труба в клетке машины или по соседству)"
	var/list/gas_types = forge_pipe_gas_types()
	var/list/amounts = list()
	var/list/seen_pipelines = list()
	for(var/obj/machinery/atmospherics/pipe/pipe in pipes)
		var/datum/pipeline/pipeline = pipe.parent
		if(!pipeline || (pipeline in seen_pipelines))
			continue
		seen_pipelines += pipeline
		var/datum/gas_mixture/pipe_air = pipeline.air
		if(!pipe_air)
			continue
		for(var/gas_id in gas_types)
			amounts[gas_id] = (amounts[gas_id] || 0) + pipe_air.get_moles(gas_id)
	var/list/supply = list()
	for(var/gas_id in gas_types)
		var/amount = amounts[gas_id] || 0
		if(amount > 0.01)
			supply += "[forge_gas_name(gas_id)] [round(amount, 0.1)] моль"
	if(!length(supply))
		return "подключён, но нужного газа в сети нет"
	return "подключён ([jointext(supply, ", ")])"
