/obj/machinery/forge_machine/forge_furnace
	name = "universal forge furnace"
	desc = "Кузнечная печь принимает листовой металл, добавки и топливо, чтобы выплавить сплав и отлить слитки."
	icon = 'modular_bluemoon/icons/obj/machines/forge_furnace_layers.dmi'
	icon_state = "off"
	circuit = /obj/item/circuitboard/machine/forge_furnace
	uses_research_network = TRUE

	var/selected_recipe_id
	var/active = FALSE
	var/progress = 0
	var/cycle_time = 0
	var/mob/living/pour_user
	var/pour_state = FORGE_POUR_IDLE
	var/pour_position = 0
	var/pour_active_elapsed = 0
	var/pour_active_since = 0
	var/pour_speed = 50
	var/pour_target_min = 40
	var/pour_target_max = 60
	var/pour_stage = 0
	var/pour_run_id = 0
	var/list/pour_results = list()
	var/temperature = 20
	var/target_temperature = 800
	var/draft = 1
	var/mold_form = "ingot"
	var/thermal_quality = 0
	var/smelt_fuel_quality = 0
	var/next_stoke = 0
	var/last_quality = 0
	var/last_result_at = 0
	var/last_result_name = ""
	var/last_message = "Печь готова к работе."
	var/next_gas_refill = 0

/obj/machinery/forge_machine/forge_furnace/Initialize(mapload)
	. = ..()
	update_machine_icon()
	update_forge_maptext()

/obj/machinery/forge_machine/forge_furnace/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	pour_user = null
	return ..()

/obj/machinery/forge_machine/forge_furnace/is_forge_busy()
	return active || pour_state != FORGE_POUR_IDLE

/obj/machinery/forge_machine/forge_furnace/examine(mob/user)
	. = ..()
	. += span_notice("Топливо: <b>[fuel_units]/[max_fuel_units]</b>.")
	. += span_notice("Внутренняя ёмкость: [stored_stacks.len] стек(ов), [stored_components.len] компонент(ов).")
	. += span_notice("Реагенты: [reagents ? reagents.total_volume : 0]/[reagents ? reagents.maximum_volume : 0].")
	var/gas_moles = gas_contents ? gas_contents.total_moles() : 0
	. += span_notice("Газ: [round(gas_moles, 0.1)] моль.")
	. += span_notice("Газопровод: [get_forge_pipe_status()]. Приёмный контур: до [FORGE_PIPE_GAS_CAP] моль.")
	. += span_notice("Кузнечное дело: [get_forge_user_skill(user)].")
	. += span_notice("Клик по печи открывает панель управления горном и разливом. Alt+ЛКМ: выгрузить содержимое.")
	. += span_notice("Топливо и шихта загружаются из рук через панель.")

/obj/machinery/forge_machine/forge_furnace/proc/get_forge_user_skill(mob/user)
	if(!user || QDELETED(user) || !user.mind)
		return 0
	return user.mind.get_skill_level(FORGE_SKILL)

/obj/machinery/forge_machine/forge_furnace/proc/get_selected_recipe() as /datum/forge_recipe
	if(!selected_recipe_id)
		return null
	return get_forge_recipe(selected_recipe_id)

/obj/machinery/forge_machine/forge_furnace/proc/get_recipe_target_temperature(datum/forge_recipe/recipe)
	if(!recipe)
		return 800
	return 680 + (recipe.difficulty * 60)

/obj/machinery/forge_machine/forge_furnace/proc/get_mold_forms()
	return list(
		list(
			"id" = "ingot",
			"name" = "СЛИТОК",
			"desc" = "Универсальная заготовка для инструментов и простых изделий. Широкий допуск разлива.",
			"use" = "инструменты",
			"width" = 5,
			"speed" = -5,
		),
		list(
			"id" = "billet",
			"name" = "БРУСОК",
			"desc" = "Плотная заготовка для брони и тяжёлых изделий. Узкая струя и ровная отливка.",
			"use" = "броня",
			"width" = 0,
			"speed" = 4,
		),
		list(
			"id" = "blade",
			"name" = "КЛИНОК",
			"desc" = "Тонкая заготовка для клинкового оружия. Самый узкий допуск разлива.",
			"use" = "оружие",
			"width" = -3,
			"speed" = 8,
		),
	)

/obj/machinery/forge_machine/forge_furnace/proc/get_mold_form()
	var/list/forms = get_mold_forms()
	for(var/list/form in forms)
		if(form["id"] == mold_form)
			return form
	return forms[1]

/obj/machinery/forge_machine/forge_furnace/proc/update_forge_maptext()
	maptext = null

/obj/machinery/forge_machine/forge_furnace/proc/stoke_furnace(mob/user)
	if(!is_operational())
		to_chat(user, span_warning("Печь обесточена: горн не работает."))
		return FALSE
	if(pour_state != FORGE_POUR_IDLE)
		if(user)
			to_chat(user, span_warning("Нельзя поддувать в горн во время разлива."))
		return FALSE
	draft = min(2, draft + 1)
	var/stoke_heat = upgrade_heating > 0 ? FORGE_FURNACE_STABILIZED_STOKE_HEAT : FORGE_FURNACE_STOKE_HEAT
	temperature = min(1200, temperature + stoke_heat)
	start_processing_if_needed()
	if(world.time >= next_stoke)
		next_stoke = world.time + 1.2 SECONDS
		playsound(src, pick(FORGE_SFX_BELLOWS, FORGE_SFX_STOKE), 38, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.9, 1.12))
		visible_message(span_notice("[user] поддаёт воздух в горн [src]."))
	update_forge_maptext()
	return TRUE

/obj/machinery/forge_machine/forge_furnace/AltClick(mob/user)
	if(!Adjacent(user))
		return ..()
	if(is_forge_busy())
		to_chat(user, span_warning("Печь занята. Дождитесь окончания разлива."))
		return TRUE
	selected_recipe_id = null
	target_temperature = get_recipe_target_temperature(null)
	eject_storage(user)
	update_forge_maptext()
	return TRUE

/obj/machinery/forge_machine/forge_furnace/proc/update_machine_icon()
	cut_overlays()
	if(pour_state == FORGE_POUR_ACTIVE)
		icon_state = "on"
		add_overlay(mutable_appearance(icon, "crucible_on"))
		add_overlay(mutable_appearance(icon, "handle_on"))
		add_overlay(mutable_appearance(icon, "lava"))
		add_overlay(mutable_appearance(icon, "effect"))
		return
	if(pour_state == FORGE_POUR_READY)
		icon_state = "on"
		add_overlay(mutable_appearance(icon, "crucible_on"))
		add_overlay(mutable_appearance(icon, "handle_on"))
		add_overlay(mutable_appearance(icon, "lava"))
		add_overlay(mutable_appearance(icon, "effect"))
		return
	if(active)
		icon_state = "on"
		add_overlay(mutable_appearance(icon, "crucible_on"))
		add_overlay(mutable_appearance(icon, "handle_on"))
		var/lava_state = (get_selected_recipe()?.fuel_type == GAS_PLASMA) ? "lava_plasma" : "lava"
		add_overlay(mutable_appearance(icon, lava_state))
		add_overlay(mutable_appearance(icon, "effect"))
		return
	icon_state = "off"
	add_overlay(mutable_appearance(icon, "handle_off"))

/obj/machinery/forge_machine/forge_furnace/proc/start_processing_if_needed()
	START_PROCESSING(SSfastprocess, src)

/obj/machinery/forge_machine/forge_furnace/proc/stop_processing_if_idle()
	if(!active && pour_state != FORGE_POUR_ACTIVE && temperature <= 20)
		STOP_PROCESSING(SSfastprocess, src)

/obj/machinery/forge_machine/forge_furnace/process(seconds_per_tick)
	if(pour_user && QDELETED(pour_user))
		pour_user = null
	if(world.time >= next_gas_refill)
		next_gas_refill = world.time + 1 SECONDS
		refill_gas_from_pipes()
	bill_processing_power()
	if(active && is_operational())
		var/fuel_quality = smelt_fuel_quality
		var/temperature_drift = (20 + (draft * 18) - (max(0, temperature - target_temperature) * FORGE_FURNACE_COOLING)) * (1 - (fuel_quality * 0.1))
		temperature = clamp(temperature + (temperature_drift * seconds_per_tick), 20, 1200)
		progress = min(100, progress + (seconds_per_tick * 100 / max(1, cycle_time)))
		if(progress >= 100)
			finish_smelt()
	else if(active)
		last_message = "Плавка приостановлена: нет питания."
	else if(temperature > 20)
		var/idle_cooling = FORGE_FURNACE_IDLE_COOLING
		if(upgrade_heating > 0)
			idle_cooling *= FORGE_FURNACE_STABILIZED_IDLE_COOLING_MULT
		temperature = max(20, temperature - idle_cooling * seconds_per_tick)

	if(pour_state == FORGE_POUR_ACTIVE)
		if(is_operational())
			if(!pour_active_since)
				pour_active_since = world.time
			if(get_pour_elapsed() >= FORGE_POUR_TIMEOUT)
				finish_pour(null, TRUE)
			else
				pour_position = get_live_pour()
		else
			pause_pour_clock()
			last_message = "Разлив приостановлен: нет питания."

	if(!active && temperature <= 20)
		last_ui_update = 0
	update_forge_maptext()
	var/ui_interval = 10
	if(world.time >= last_ui_update + ui_interval)
		last_ui_update = world.time
		SStgui.update_uis(src)
	stop_processing_if_idle()

/obj/machinery/forge_machine/forge_furnace/proc/can_run_recipe(datum/forge_recipe/recipe, mob/user, announce = FALSE)
	if(!recipe)
		return FALSE
	if(!is_operational())
		if(announce)
			to_chat(user, span_warning("[src] не работает: проверьте питание."))
		return FALSE
	if(active || pour_state != FORGE_POUR_IDLE)
		if(announce)
			to_chat(user, span_warning("[src] уже занята."))
		return FALSE
	if(get_forge_user_skill(user) < recipe.skill_required)
		if(announce)
			to_chat(user, span_warning("Недостаточно навыка кузнечного дела. Требуется уровень [recipe.skill_required]."))
		return FALSE
	if(!recipe.tech_unlocked(get_forge_techweb()))
		if(announce)
			to_chat(user, span_warning("Технология ещё не исследована в сети: [recipe.tech_label || recipe.tech_required]."))
		return FALSE

	for(var/stack_path in recipe.stacks)
		if(get_stack_amount(stack_path) < recipe.stacks[stack_path])
			return FALSE
	for(var/reagent_path in recipe.reagents)
		if(!has_reagent(reagent_path, recipe.reagents[reagent_path]))
			return FALSE
	for(var/gas_id in recipe.gases)
		if(!has_gas(gas_id, recipe.gases[gas_id]))
			return FALSE
	for(var/component_path in recipe.components)
		if(get_component_amount(component_path) < recipe.components[component_path])
			return FALSE

	if(recipe.fuel_type == "any")
		if(fuel_units < recipe.fuel_amount)
			return FALSE
	else if(recipe.fuel_type && recipe.fuel_type != "none")
		if(!has_gas(recipe.fuel_type, recipe.fuel_amount))
			return FALSE

	return TRUE

/obj/machinery/forge_machine/forge_furnace/proc/get_blocked_reason(datum/forge_recipe/recipe, mob/user)
	if(!recipe)
		return "Рецепт не выбран."
	if(!is_operational())
		return "Нет питания."
	if(active || pour_state != FORGE_POUR_IDLE)
		return "Машина занята."
	if(get_forge_user_skill(user) < recipe.skill_required)
		return "Нужен навык [recipe.skill_required]."
	if(!recipe.tech_unlocked(get_forge_techweb()))
		return "Нужно исследование сети: [recipe.tech_label || recipe.tech_required]."
	for(var/stack_path in recipe.stacks)
		if(get_stack_amount(stack_path) < recipe.stacks[stack_path])
			return "Не хватает: [forge_stack_name(stack_path)]."
	for(var/reagent_path in recipe.reagents)
		if(!has_reagent(reagent_path, recipe.reagents[reagent_path]))
			return "Не хватает реагента: [forge_reagent_name(reagent_path)]."
	for(var/gas_id in recipe.gases)
		if(!has_gas(gas_id, recipe.gases[gas_id]))
			return "Не хватает газа: [forge_gas_name(gas_id)]."
	for(var/component_path in recipe.components)
		if(get_component_amount(component_path) < recipe.components[component_path])
			var/obj/item/component_type = component_path
			return "Не хватает компонента: [initial(component_type.name)]."
	if(recipe.fuel_type == "any" && fuel_units < recipe.fuel_amount)
		return "Не хватает топлива."
	if(recipe.fuel_type && recipe.fuel_type != "none" && recipe.fuel_type != "any" && !has_gas(recipe.fuel_type, recipe.fuel_amount))
		return "Не хватает газового топлива: [forge_gas_name(recipe.fuel_type)]."
	return ""

/obj/machinery/forge_machine/forge_furnace/proc/consume_recipe_inputs(datum/forge_recipe/recipe)
	for(var/stack_path in recipe.stacks)
		consume_stack(stack_path, recipe.stacks[stack_path])
	for(var/reagent_path in recipe.reagents)
		consume_reagent(reagent_path, recipe.reagents[reagent_path])
	for(var/gas_id in recipe.gases)
		consume_gas(gas_id, recipe.gases[gas_id])
	for(var/component_path in recipe.components)
		consume_component(component_path, recipe.components[component_path])
	if(recipe.fuel_type == "any")
		var/consumed = min(fuel_units, recipe.fuel_amount)
		if(fuel_units > 0)
			fuel_quality_sum = max(0, fuel_quality_sum - (fuel_quality_sum / fuel_units) * consumed)
		fuel_units = max(0, fuel_units - consumed)
		if(fuel_units <= 0)
			fuel_quality_sum = 0
	else if(recipe.fuel_type && recipe.fuel_type != "none")
		consume_gas(recipe.fuel_type, recipe.fuel_amount)

/obj/machinery/forge_machine/forge_furnace/proc/start_smelt(mob/user)
	refill_gas_from_pipes()
	var/datum/forge_recipe/recipe = get_selected_recipe()
	if(!can_run_recipe(recipe, user, TRUE))
		return FALSE
	var/batch_fuel_quality = get_fuel_quality()
	consume_recipe_inputs(recipe)
	active = TRUE
	progress = 0
	smelt_fuel_quality = batch_fuel_quality
	cycle_time = max(5, recipe.time / 20) * part_speed * (1 - (smelt_fuel_quality * 0.08))
	var/start_temperature = upgrade_heating > 0 ? FORGE_FURNACE_STABILIZED_START_TEMPERATURE : FORGE_FURNACE_START_TEMPERATURE
	temperature = max(temperature, start_temperature)
	target_temperature = get_recipe_target_temperature(recipe)
	draft = 1
	thermal_quality = 0
	pour_user = user
	last_message = "Плавка началась. Горн выйдет на режим через [round(cycle_time)] секунд."
	use_power = ACTIVE_POWER_USE
	update_machine_icon()
	update_forge_maptext()
	start_processing_if_needed()
	playsound(src, FORGE_SFX_IGNITION, 45, TRUE)
	playsound(src, FORGE_SFX_FORGE_LOOP, 24, TRUE)
	return TRUE

/obj/machinery/forge_machine/forge_furnace/proc/finish_smelt()
	if(pour_user && QDELETED(pour_user))
		pour_user = null
	var/datum/forge_recipe/recipe = get_selected_recipe()
	if(!recipe)
		active = FALSE
		use_power = IDLE_POWER_USE
		return
	active = FALSE
	progress = 100
	pour_state = FORGE_POUR_READY
	var/fuel_quality = smelt_fuel_quality
	var/good_heat = 80 + (fuel_quality * 15)
	var/bad_heat = 180 + (fuel_quality * 15)
	thermal_quality = abs(temperature - target_temperature) <= good_heat ? 1 : (abs(temperature - target_temperature) > bad_heat ? -1 : 0)
	use_power = IDLE_POWER_USE
	last_message = "Сплав готов. Откройте заслонку и вылейте металл в форму."
	update_machine_icon()
	update_forge_maptext()
	SStgui.update_uis(src)

/obj/machinery/forge_machine/forge_furnace/proc/begin_pour()
	if(pour_state != FORGE_POUR_READY)
		return
	if(!is_operational())
		last_message = "Печь обесточена: заслонка заблокирована."
		return
	var/datum/forge_recipe/recipe = get_selected_recipe()
	if(!recipe)
		pour_state = FORGE_POUR_IDLE
		return
	pour_state = FORGE_POUR_ACTIVE
	pour_results.Cut()
	pour_stage = 1
	prepare_pour_stage()
	use_power = ACTIVE_POWER_USE
	update_machine_icon()
	update_forge_maptext()
	playsound(src, FORGE_SFX_ANVIL_MUTED, 38, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.9, 1.12))
	start_processing_if_needed()
	SStgui.update_uis(src)
	if(pour_user && !QDELETED(pour_user))
		to_chat(pour_user, span_notice("Металл пошёл. Нажмите «Перекрыть струю», когда указатель в зелёной зоне формы; яркая полоса — идеальный разлив."))

/obj/machinery/forge_machine/forge_furnace/proc/prepare_pour_stage()
	var/datum/forge_recipe/recipe = get_selected_recipe()
	var/skill = get_forge_user_skill(pour_user)
	var/list/mold = get_mold_form()
	var/half_width = clamp(4 + (skill * 0.6) - (recipe.difficulty * 1.2) - (pour_stage - 1) + (mold["width"] * 0.5) + part_precision + get_forge_precision_bonus(pour_user), 3, 20)
	var/center = rand(22, 78)
	pour_target_min = clamp(center - half_width, 0, 100)
	pour_target_max = clamp(center + half_width, 0, 100)
	pour_speed = clamp(34 + (recipe.difficulty * 7) - (skill * 1.8) + mold["speed"], 10, 110)
	pour_run_id++
	pour_position = 0
	pour_active_elapsed = 0
	pour_active_since = world.time
	last_message = "Заполните форму и перекройте струю."

/obj/machinery/forge_machine/forge_furnace/proc/pause_pour_clock()
	if(!pour_active_since)
		return
	pour_active_elapsed += max(0, world.time - pour_active_since)
	pour_active_since = 0

/obj/machinery/forge_machine/forge_furnace/proc/get_pour_elapsed()
	if(!pour_active_since)
		return pour_active_elapsed
	return pour_active_elapsed + max(0, world.time - pour_active_since)

/obj/machinery/forge_machine/forge_furnace/proc/get_live_pour()
	var/elapsed = max(0, get_pour_elapsed() / 10)
	var/distance = pour_speed * elapsed
	var/phase = distance % 200
	if(phase <= 100)
		return phase
	return 200 - phase

/obj/machinery/forge_machine/forge_furnace/proc/get_live_pour_direction()
	var/elapsed = max(0, get_pour_elapsed() / 10)
	var/phase = (pour_speed * elapsed) % 200
	return phase <= 100 ? 1 : -1

/obj/machinery/forge_machine/forge_furnace/proc/get_pour_average()
	if(pour_results.len < FORGE_POUR_STAGES)
		return -1
	var/total = 0
	for(var/result in pour_results)
		total += result
	return round(total / FORGE_POUR_STAGES)

/obj/machinery/forge_machine/forge_furnace/proc/finish_pour(mob/user, timed_out = FALSE)
	if(pour_state != FORGE_POUR_ACTIVE)
		return
	if(!is_operational())
		if(user)
			to_chat(user, span_warning("Печь обесточена: разлив заблокирован."))
		return
	var/datum/forge_recipe/recipe = get_selected_recipe()
	if(!recipe)
		pour_state = FORGE_POUR_IDLE
		pour_active_since = 0
		pour_active_elapsed = 0
		return

	if(timed_out)
		while(pour_results.len < FORGE_POUR_STAGES)
			pour_results += -1
	else
		pour_position = get_live_pour()
		var/center = (pour_target_min + pour_target_max) / 2
		var/half = max(1, (pour_target_max - pour_target_min) / 2)
		var/difference = abs(pour_position - center)
		var/result = -1
		if(difference <= half * 0.35)
			result = 2
		else if(difference <= half)
			result = 1
		else if(difference <= half * 2.5)
			result = 0
		pour_results += result
	if(pour_results.len < FORGE_POUR_STAGES)
		pour_stage++
		prepare_pour_stage()
		update_forge_maptext()
		playsound(src, 'sound/effects/clangsmall1.ogg', 35, TRUE)
		do_sparks(1, FALSE, src)
		return

	var/list/mold = get_mold_form()
	var/skill = get_forge_user_skill(pour_user)
	var/mastery_bonus = skill >= 15 ? 1 : 0
	var/quality = clamp(forge_quality_from_pour(get_pour_average()) + thermal_quality + mastery_bonus, FORGE_QUALITY_MIN, min(FORGE_QUALITY_MAX, forge_quality_cap(skill)))
	var/datum/forge_material/material = get_forge_material(recipe.material_id)
	if(material)
		var/obj/item/ingot/forged/ingot
		switch(mold_form)
			if("billet")
				ingot = new /obj/item/ingot/forged/billet(get_turf(src), material, quality)
			if("blade")
				ingot = new /obj/item/ingot/forged/blade(get_turf(src), material, quality)
			else
				ingot = new /obj/item/ingot/forged(get_turf(src), material, quality)
		if(ingot)
			ingot.pixel_x = rand(-6, 6)
			ingot.pixel_y = rand(-4, 4)
	var/result_text = "[forge_quality_name(quality)] [material ? material.prefix : ""] слиток · [mold["name"]]"
	last_quality = quality
	last_result_at = world.time
	last_result_name = result_text
	last_message = timed_out ? "Струя переполнила форму: [result_text]." : "Разлив завершён: [result_text]."
	visible_message(span_notice("[src] заканчивает разлив. Получен [result_text]."))
	playsound(src, quality >= 2 ? FORGE_SFX_ANVIL_RING : FORGE_SFX_ANVIL_HEAVY, 55, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.92, 1.08))
	playsound(src, 'sound/effects/sparks3.ogg', 28, TRUE)
	do_sparks(3, FALSE, src)

	var/mob/living/actual_user = user || pour_user
	if(QDELETED(actual_user))
		actual_user = null
	var/datum/forge_codex/codex = get_forge_codex(actual_user)
	if(codex)
		var/list/new_milestones = codex.record_craft(recipe, quality, null)
		if(codex.last_points_earned > 0 && actual_user)
			to_chat(actual_user, span_notice("Кузнечные очки: +[codex.last_points_earned]."))
		if(new_milestones.len && actual_user)
			to_chat(actual_user, span_notice("Кодекс мастера: [jointext(new_milestones, ", ")]."))
			playsound(src, 'sound/effects/kaching.ogg', 25, TRUE)
	if(actual_user?.mind)
		var/quality_multiplier = quality < 0 ? 0.25 : (1 + (quality * 0.2))
		var/xp = round(recipe.xp * quality_multiplier)
		grant_forge_xp(actual_user, xp)

	pour_state = FORGE_POUR_IDLE
	pour_stage = 0
	pour_results.Cut()
	pour_active_since = 0
	pour_active_elapsed = 0
	progress = 0
	pour_user = null
	use_power = IDLE_POWER_USE
	update_machine_icon()
	update_forge_maptext()
	stop_processing_if_idle()
	SStgui.update_uis(src)

/obj/machinery/forge_machine/forge_furnace/proc/eject_storage(mob/user)
	if(is_forge_busy())
		to_chat(user, span_warning("Нельзя выгрузить материалы во время работы."))
		return
	for(var/obj/item/stack/stack in stored_stacks)
		stack.forceMove(get_turf(src))
	for(var/obj/item/component in stored_components)
		component.forceMove(get_turf(src))
	stored_stacks.Cut()
	stored_components.Cut()
	if(reagents?.total_volume)
		reagents.clear_reagents()
	to_chat(user, span_notice("Вы выгружаете содержимое [src] на пол и сливаете реагенты."))
	update_forge_maptext()
	SStgui.update_uis(src)

/obj/machinery/forge_machine/forge_furnace/ui_interact(mob/user, datum/tgui/ui)
	refill_gas_from_pipes()
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		play_forge_ambience()
		ui = new(user, src, "ForgeFurnace", "Кузнечная печь")
		ui.open()

/obj/machinery/forge_machine/forge_furnace/ui_data(mob/user)
	if(pour_user && QDELETED(pour_user))
		pour_user = null
	refill_gas_from_pipes()
	. = list()
	.["active"] = active
	.["progress"] = round(progress, 0.1)
	.["selected"] = selected_recipe_id
	.["skill"] = get_forge_user_skill(user)
	.["quality_cap_name"] = forge_quality_cap_name(get_forge_user_skill(user))
	var/datum/forge_codex/forge_codex = get_forge_codex(user)
	.["points"] = forge_codex ? forge_codex.forge_points : 0
	.["fuel"] = fuel_units
	.["max_fuel"] = max_fuel_units
	var/fuel_quality_value = (active || pour_state != FORGE_POUR_IDLE) ? smelt_fuel_quality : get_fuel_quality()
	.["fuel_quality"] = round(fuel_quality_value, 0.1)
	.["fuel_quality_name"] = (active || pour_state != FORGE_POUR_IDLE || fuel_units > 0) ? forge_fuel_quality_name(fuel_quality_value) : "—"
	.["temperature"] = round(temperature)
	var/datum/forge_recipe/selected = get_selected_recipe()
	var/display_target = (!active && pour_state == FORGE_POUR_IDLE && selected) ? get_recipe_target_temperature(selected) : target_temperature
	.["target_temperature"] = display_target
	.["good_heat"] = round(80 + fuel_quality_value * 15)
	.["bad_heat"] = round(180 + fuel_quality_value * 15)
	.["draft"] = draft
	.["message"] = last_message
	.["last_quality"] = forge_quality_name(last_quality)
	.["last_quality_value"] = last_quality
	.["last_quality_color"] = forge_quality_color(last_quality)
	.["last_result_fresh"] = (last_result_at && (world.time - last_result_at <= 30)) ? TRUE : FALSE
	.["last_result_name"] = last_result_name
	.["upgrades"] = list(
		"speed" = round((1 - part_speed) * 100),
		"precision" = part_precision,
		"capacity" = part_capacity,
		"heating" = upgrade_heating,
	)
	.["mold"] = mold_form
	.["molds"] = get_mold_forms()
	var/obj/item/held_item = user?.get_active_held_item()
	.["held"] = held_item ? held_item.name : null
	.["held_action"] = held_item ? get_held_action(held_item) : null
	.["phase"] = pour_state == FORGE_POUR_ACTIVE ? "pouring" : (pour_state == FORGE_POUR_READY ? "ready" : (active ? "smelting" : "idle"))
	.["pour"] = list(
		"active" = (pour_state == FORGE_POUR_ACTIVE) && is_operational(),
		"stage" = pour_stage,
		"stages" = FORGE_POUR_STAGES,
		"results" = pour_results,
		"position" = (pour_state == FORGE_POUR_ACTIVE) ? round(get_live_pour(), 0.1) : round(pour_position, 0.1),
		"speed" = pour_speed,
		"direction" = get_live_pour_direction(),
		"run" = pour_run_id,
		"target_min" = pour_target_min,
		"target_max" = pour_target_max,
		"time_left" = (pour_state == FORGE_POUR_ACTIVE) ? max(0, round((FORGE_POUR_TIMEOUT - get_pour_elapsed()) / 10, 0.1)) : 0,
		"time_total" = FORGE_POUR_TIMEOUT / 10,
	)
	.["selected_available"] = selected ? can_run_recipe(selected, user) : FALSE
	.["selected_blocked"] = selected ? get_blocked_reason(selected, user) : "Сначала выберите сплав."
	.["stored"] = list(
		"stacks" = list(),
		"components" = list(),
		"reagents" = list(),
		"gases" = list(),
	)
	for(var/obj/item/stack/stack in stored_stacks)
		.["stored"]["stacks"] += list(list("name" = stack.name, "amount" = stack.amount))
	for(var/obj/item/component in stored_components)
		.["stored"]["components"] += list(list("name" = component.name))
	if(reagents)
		for(var/datum/reagent/reagent as anything in reagents.reagent_list)
			.["stored"]["reagents"] += list(list("name" = reagent.name, "volume" = round(reagent.volume, 0.01)))
	if(gas_contents)
		for(var/gas_id in gas_contents.get_gases())
			var/moles = gas_contents.get_moles(gas_id)
			if(moles > 0.01)
				.["stored"]["gases"] += list(list("name" = forge_gas_name(gas_id), "moles" = round(moles, 0.01)))
	.["recipes"] = list()
	for(var/recipe_id in GLOB.forge_recipes)
		var/datum/forge_recipe/recipe = GLOB.forge_recipes[recipe_id]
		if(recipe.category != FORGE_CATEGORY_INGOT)
			continue
		var/datum/forge_material/material = get_forge_material(recipe.material_id)
		var/recipe_available = can_run_recipe(recipe, user)
		.["recipes"] += list(list(
			"id" = recipe.id,
			"name" = recipe.name,
			"desc" = recipe.desc,
			"tier" = recipe.tier_label,
			"color" = material ? material.color : "#8d897e",
			"requirements" = recipe.get_requirement_lines(),
			"available" = recipe_available,
			"blocked" = recipe_available ? "" : get_blocked_reason(recipe, user),
			"tech" = recipe.tech_label,
			"tech_ready" = recipe.tech_unlocked(get_forge_techweb()),
		))
	return .

/obj/machinery/forge_machine/forge_furnace/ui_act(action, params)
	. = ..()
	if(.)
		return
	var/mob/user = usr
	if(!user)
		return TRUE

	switch(action)
		if("select")
			if(is_forge_busy())
				to_chat(user, span_warning("Нельзя менять рецепт во время работы."))
			else
				var/datum/forge_recipe/recipe = get_forge_recipe(params["id"])
				if(recipe && recipe.category == FORGE_CATEGORY_INGOT)
					selected_recipe_id = recipe.id
					target_temperature = get_recipe_target_temperature(recipe)
					last_message = "Выбран [recipe.name]."
					playsound(src, 'sound/effects/clangsmall1.ogg', 25, TRUE)
					update_forge_maptext()
		if("fuel")
			var/obj/item/held = user.get_active_held_item()
			if(!held)
				to_chat(user, span_warning("Возьмите топливо в руку."))
			else if(is_forge_busy())
				to_chat(user, span_warning("Сейчас топка занята."))
			else if(!try_fuel_item(held, user))
				to_chat(user, span_warning("Это не топливо для горна."))
		if("chamber")
			var/obj/item/held = user.get_active_held_item()
			if(!held)
				to_chat(user, span_warning("Возьмите материал в руку."))
			else if(!insert_item(held, user))
				to_chat(user, span_warning("Этот предмет не подходит для загрузки."))
		if("mold")
			if(is_forge_busy())
				to_chat(user, span_warning("Нельзя менять форму во время работы печи."))
			else
				var/list/forms = get_mold_forms()
				for(var/list/form in forms)
					if(form["id"] == params["id"])
						mold_form = form["id"]
						last_message = "Установлена форма: [form["name"]]."
						playsound(src, 'sound/items/Ratchet.ogg', 28, TRUE)
						playsound(src, 'sound/effects/clangsmall1.ogg', 18, TRUE)
						break
		if("stoke")
			stoke_furnace(user)
		if("heat")
			if(active)
				stoke_furnace(user)
			else if(!get_selected_recipe())
				to_chat(user, span_warning("Сначала выберите сплав в книге."))
			else
				start_smelt(user)
		if("gate")
			if(pour_state == FORGE_POUR_READY)
				begin_pour()
			else if(pour_state == FORGE_POUR_IDLE)
				to_chat(user, span_warning("Сначала завершите плавку."))
		if("pour")
			if(pour_state == FORGE_POUR_ACTIVE)
				if(pour_user && !QDELETED(pour_user) && user != pour_user)
					to_chat(user, span_warning("Разлив контролирует тот, кто запустил плавку."))
					return TRUE
				if(isnull(params["stage"]))
					return TRUE
				var/requested_stage = isnum(params["stage"]) ? params["stage"] : text2num(params["stage"])
				if(requested_stage != pour_stage)
					return TRUE
				finish_pour(user)
		if("eject")
			eject_storage(user)
		if("close")
			SStgui.close_user_uis(user, src)
			return TRUE

	SStgui.update_uis(src)
	return TRUE


/obj/item/circuitboard/machine/forge_furnace
	name = "universal forge furnace (circuit board)"
	build_path = /obj/machinery/forge_machine/forge_furnace
	req_components = list(
		/obj/item/stock_parts/micro_laser = 2,
		/obj/item/stock_parts/matter_bin = 2,
		/obj/item/stock_parts/manipulator = 2,
	)

/proc/forge_pipe_gas_types()
	var/static/list/gas_types
	if(isnull(gas_types))
		gas_types = list()
		for(var/recipe_id in GLOB.forge_recipes)
			var/datum/forge_recipe/recipe = GLOB.forge_recipes[recipe_id]
			if(recipe.category != FORGE_CATEGORY_INGOT)
				continue
			if(recipe.fuel_type && recipe.fuel_type != "any" && recipe.fuel_type != "none" && !(recipe.fuel_type in gas_types))
				gas_types += recipe.fuel_type
			for(var/gas_id in recipe.gases)
				if(!(gas_id in gas_types))
					gas_types += gas_id
	return gas_types

/obj/machinery/forge_machine/forge_furnace/proc/find_connected_gas_pipes()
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

/obj/machinery/forge_machine/forge_furnace/proc/refill_gas_from_pipes()
	if(!gas_contents)
		return 0
	var/space = FORGE_PIPE_GAS_CAP - gas_contents.total_moles()
	if(space <= 0)
		return 0
	var/list/gas_types = forge_pipe_gas_types()
	if(!length(gas_types))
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

/obj/machinery/forge_machine/forge_furnace/proc/get_forge_pipe_status()
	var/list/pipes = find_connected_gas_pipes()
	if(!length(pipes))
		return "не подключён (нужна труба в клетке печи или по соседству)"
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
