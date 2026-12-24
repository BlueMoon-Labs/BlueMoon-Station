/obj/machinery/forge_machine/universal_forge
	name = "universal forge"
	desc = "Универсальный кузнечный станок режет, прокатывает, точит и сваривает изделия из слитков."
	icon = 'modular_bluemoon/icons/obj/machines/universal_forge.dmi'
	icon_state = "Off"
	bound_width = 64
	circuit = /obj/item/circuitboard/machine/universal_forge
	uses_research_network = TRUE

	var/list/loaded_ingots = list()
	var/max_ingots = 3
	var/selected_recipe_id
	var/active = FALSE
	var/progress = 0
	var/cycle_time = 0
	var/mob/living/operator

	var/minigame_active = FALSE
	var/stage = 0
	var/stage_total = FORGE_CNC_STAGES
	var/anvil_step_started_at = 0
	var/anvil_step_deadline = 0
	var/anvil_step_time = 8
	var/list/anvil_sequence = list()
	var/list/stage_results = list()
	var/last_message = "Станок готов к работе."
	var/last_product_name
	var/last_product_desc
	var/last_product_icon
	var/last_product_quality = 0
	var/last_product_quality_color = "#c8c8c8"
	var/list/last_product_stats = list()
	var/last_product_at = 0
	var/last_product_affix_name
	var/last_product_affix_desc
	var/last_product_affix_color
	var/list/fresh_product_refs = list()

	var/assembly_active = FALSE
	var/assembly_step = 0
	var/assembly_total = FORGE_ASSEMBLY_STAGES
	var/list/assembly_parts = list()
	var/list/assembly_sequence = list()
	var/list/assembly_results = list()
	var/assembly_deadline = 0
	var/current_combo = 0
	var/best_combo = 0
	var/assembly_combo = 0

	var/quench_active = FALSE
	var/quench_position = 0
	var/quench_direction = 1
	var/quench_speed = 70
	var/quench_started_at = 0
	var/quench_run_id = 0
	var/quench_target_min = 38
	var/quench_target_max = 62
	var/quench_deadline = 0
	var/quench_result = 0
	var/quench_bonus = 0

	var/loaded_gloves_type
	var/loaded_shoes_type
	var/list/loaded_gloves_snapshot
	var/list/loaded_shoes_snapshot
	var/datum/forge_material/current_material
	var/current_quality = 0
	var/current_purity = 0
	var/recipe_status_cache_key
	var/list/recipe_status_cache = list()

/obj/machinery/forge_machine/universal_forge/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/contextual_screentip_bare_hands, lmb_text = list(
		INTENT_HELP = "Открыть панель",
		INTENT_GRAB = "Слить жидкость",
	))
	update_machine_icon()
	update_forge_maptext()

/obj/machinery/forge_machine/universal_forge/attack_hand(mob/user)
	if(user?.a_intent == INTENT_GRAB)
		drain_reagents(user)
		return TRUE
	ui_interact(user)
	return TRUE

/obj/machinery/forge_machine/universal_forge/Destroy()
	STOP_PROCESSING(SSfastprocess, src)
	for(var/obj/item/ingot/forged/ingot in loaded_ingots)
		ingot.forceMove(get_turf(src) || src)
	loaded_ingots.Cut()
	for(var/datum/weakref/product_ref in fresh_product_refs)
		var/obj/item/product = product_ref?.resolve()
		if(product && !QDELETED(product))
			product.remove_filter(FORGE_FRESH_OUTLINE_FILTER)
	fresh_product_refs.Cut()
	operator = null
	return ..()

/obj/machinery/forge_machine/universal_forge/is_forge_busy()
	return active || minigame_active || assembly_active || quench_active

/obj/machinery/forge_machine/universal_forge/examine(mob/user)
	. = ..()
	. += span_notice("Загружено слитков: <b>[loaded_ingots.len]</b>. Максимум: [max_ingots].")
	if(loaded_ingots.len)
		var/datum/forge_material/material = get_loaded_material()
		. += span_notice("Материал: <b>[material ? material.name : "смешанный"]</b>.")
	. += span_notice("Кузнечное дело: [get_forge_user_skill(user)].")
	. += span_notice("Клик по станку открывает панель с лотком, чертежами и ковкой. Alt+ЛКМ выгружает слитки и компоненты, а пустая рука с интентом «Захват» сливает жидкость.")

/obj/machinery/forge_machine/universal_forge/proc/get_forge_user_skill(mob/user)
	if(!user || QDELETED(user) || !user.mind)
		return 0
	return user.mind.get_skill_level(FORGE_SKILL)

/obj/machinery/forge_machine/universal_forge/proc/get_loaded_material()
	if(!loaded_ingots.len)
		return null
	var/obj/item/ingot/forged/first = loaded_ingots[1]
	if(!first.forge_material)
		return null
	for(var/obj/item/ingot/forged/ingot in loaded_ingots)
		if(ingot.forge_material != first.forge_material)
			return null
	return first.forge_material

/obj/machinery/forge_machine/universal_forge/proc/get_ingot_score(obj/item/ingot/forged/ingot)
	return ingot.purity * 100 + ingot.quality

/obj/machinery/forge_machine/universal_forge/proc/sort_ingots_by_score(list/ingots)
	var/list/result = ingots.Copy()
	for(var/i in 2 to result.len)
		var/obj/item/ingot/forged/current = result[i]
		var/j = i - 1
		while(j >= 1)
			var/obj/item/ingot/forged/other = result[j]
			if(get_ingot_score(other) >= get_ingot_score(current))
				break
			result[j + 1] = other
			j--
		result[j + 1] = current
	return result

/obj/machinery/forge_machine/universal_forge/proc/get_ingot_list_quality(list/ingots)
	if(!ingots?.len)
		return 0
	var/total_quality = 0
	for(var/obj/item/ingot/forged/ingot in ingots)
		total_quality += ingot.quality
	return round(total_quality / ingots.len)

/obj/machinery/forge_machine/universal_forge/proc/get_ingot_list_purity(list/ingots)
	if(!ingots?.len)
		return 0
	var/total_purity = 0
	for(var/obj/item/ingot/forged/ingot in ingots)
		total_purity += ingot.purity
	return round(total_purity / ingots.len, 0.1)

/obj/machinery/forge_machine/universal_forge/proc/get_recipe_ingots(datum/forge_recipe/recipe) as /list
	if(!recipe)
		return list()
	var/required_form = recipe.get_required_form()
	var/purity_needed = recipe.get_purity_required()
	var/list/candidates = list()
	for(var/obj/item/ingot/forged/ingot in loaded_ingots)
		if(required_form && ingot.blank_form != required_form)
			continue
		if(purity_needed > 0 && ingot.purity < purity_needed)
			continue
		if(recipe.forbid_stamina_only && ingot.forge_material?.stamina_only)
			continue
		if(recipe.required_material_id)
			if(!ingot.forge_material || ingot.forge_material.id != recipe.required_material_id)
				continue
		candidates += ingot
	if(recipe.required_material_id)
		return sort_ingots_by_score(candidates)
	var/list/groups = list()
	for(var/obj/item/ingot/forged/ingot in candidates)
		var/material_id = ingot.forge_material?.id
		if(!material_id)
			continue
		if(!groups[material_id])
			groups[material_id] = list()
		groups[material_id] += ingot
	var/list/best_group = list()
	for(var/material_id in groups)
		var/list/group = groups[material_id]
		if(group.len < recipe.ingot_cost)
			continue
		if(!best_group.len || get_ingot_list_quality(group) > get_ingot_list_quality(best_group))
			best_group = group
	return sort_ingots_by_score(best_group)

/obj/machinery/forge_machine/universal_forge/proc/get_best_ingots(amount, by_purity = FALSE)
	var/list/candidates = loaded_ingots.Copy()
	var/list/result = list()
	while(result.len < amount && candidates.len)
		var/best_index = 1
		for(var/i in 2 to candidates.len)
			var/obj/item/ingot/forged/current_best = candidates[best_index]
			var/obj/item/ingot/forged/candidate = candidates[i]
			var/current_score = by_purity ? (current_best.purity * 100 + current_best.quality) : current_best.quality
			var/candidate_score = by_purity ? (candidate.purity * 100 + candidate.quality) : candidate.quality
			if(candidate_score > current_score)
				best_index = i
		result += candidates[best_index]
		candidates.Cut(best_index, best_index + 1)
	return result

/obj/machinery/forge_machine/universal_forge/proc/get_loaded_purity(amount = 0)
	if(!loaded_ingots.len)
		return 0
	if(!amount)
		amount = loaded_ingots.len
	return get_ingot_list_purity(get_best_ingots(min(amount, loaded_ingots.len), TRUE))

/obj/machinery/forge_machine/universal_forge/proc/get_selected_recipe() as /datum/forge_recipe
	if(!selected_recipe_id)
		return null
	return get_forge_recipe(selected_recipe_id)

/obj/machinery/forge_machine/universal_forge/proc/get_recipe_status_cache_key(mob/user, datum/forge_codex/codex)
	var/user_key = user ? "[REF(user)]" : "null"
	var/blueprint_count = 0
	if(codex)
		blueprint_count = length(codex.blueprints)
	var/datum/techweb/forge_web = get_forge_techweb()
	var/tech_key = forge_web ? "[REF(forge_web)]:[length(forge_web.researched_nodes)]" : "none"
	var/list/parts = list(user_key, "[blueprint_count]", "[get_forge_user_skill(user)]", "[is_operational()]", "[is_forge_busy()]", tech_key, "[reagents?.total_volume || 0]")
	if(gas_contents)
		// Рецепты проверяют моли конкретного газа, поэтому одной суммы молей мало.
		for(var/gas_id in gas_contents.get_gases())
			parts += "[gas_id]:[gas_contents.get_moles(gas_id)]"
	for(var/obj/item/ingot/forged/ingot as anything in loaded_ingots)
		parts += "[REF(ingot)]:[ingot.blank_form]:[ingot.purity]:[ingot.quality]:[ingot.forge_material?.id]"
	for(var/obj/item/stack/stack as anything in stored_stacks)
		parts += "[REF(stack)]x[stack.amount]"
	for(var/obj/item/component as anything in stored_components)
		parts += "[REF(component)]"
	if(reagents)
		for(var/datum/reagent/reagent as anything in reagents.reagent_list)
			parts += "[REF(reagent)]:[reagent.volume]"
	return parts.Join("|")

/obj/machinery/forge_machine/universal_forge/proc/get_recipe_ui_status(datum/forge_recipe/recipe, datum/forge_codex/codex, skill, operational, busy)
	var/tech_ready = recipe.tech_unlocked(get_forge_techweb())
	var/valid_product = ispath(recipe.product_type, /obj/item)
	var/blueprint_ok = TRUE
	if(recipe.blueprint_required)
		blueprint_ok = codex ? codex.knows_blueprint(recipe.id) : FALSE
	var/list/requirements = list()
	if(recipe.skill_required > 0)
		requirements += list(list(
			"text" = "Навык: [recipe.skill_required]",
			"missing" = skill < recipe.skill_required,
		))
	if(recipe.tech_required)
		requirements += list(list(
			"text" = "Исследование: [recipe.tech_label || recipe.tech_required]",
			"missing" = !tech_ready,
		))
	if(recipe.blueprint_required)
		requirements += list(list(
			"text" = "Чертёж мастера",
			"missing" = !blueprint_ok,
		))
	var/ingots_ready = TRUE
	if(recipe.ingot_cost > 0)
		var/required_form = recipe.get_required_form()
		var/form_name = required_form ? forge_form_title(required_form) : "слиток"
		var/material_name = ""
		if(recipe.required_material_id)
			var/datum/forge_material/required_material = get_forge_material(recipe.required_material_id)
			material_name = required_material ? " ([required_material.name])" : ""
		ingots_ready = get_recipe_ingots(recipe).len >= recipe.ingot_cost
		requirements += list(list(
			"text" = "x[recipe.ingot_cost] [form_name][material_name]",
			"missing" = !ingots_ready,
		))
		var/purity_needed = recipe.get_purity_required()
		if(purity_needed > 0)
			requirements += list(list(
				"text" = "Очистка: [purity_needed]/[FORGE_PURITY_MAX]",
				"missing" = !ingots_ready,
			))
	var/blocked = ""
	if(!valid_product)
		blocked = "Рецепт не настроен: отсутствует предмет-результат."
	else if(!operational)
		blocked = "Нет питания."
	else if(busy)
		blocked = "Станок занят."
	else if(skill < recipe.skill_required)
		blocked = "Нужен навык [recipe.skill_required]."
	else if(!tech_ready)
		blocked = "Нужно исследование сети: [recipe.tech_label || recipe.tech_required]."
	else if(!blueprint_ok)
		blocked = "Нужен чертёж мастера."
	else if(loaded_ingots.len < recipe.ingot_cost)
		blocked = "Нужно слитков: [recipe.ingot_cost]."
	else if(!ingots_ready)
		blocked = "Нет подходящих слитков: проверьте форму, материал и чистоту."
	for(var/stack_path in recipe.stacks)
		var/amount = recipe.stacks[stack_path]
		var/have_amount = get_stack_amount(stack_path)
		requirements += list(list(
			"text" = "x[amount] [forge_stack_name(stack_path)]",
			"missing" = have_amount < amount,
		))
		if(!blocked && have_amount < amount)
			blocked = "Не хватает: [forge_stack_name(stack_path)]."
	for(var/reagent_path in recipe.reagents)
		var/amount = recipe.reagents[reagent_path]
		var/has_amount = has_reagent(reagent_path, amount)
		requirements += list(list(
			"text" = "x[amount] ед. [forge_reagent_name(reagent_path)]",
			"missing" = !has_amount,
		))
		if(!blocked && !has_amount)
			blocked = "Не хватает реагента: [forge_reagent_name(reagent_path)]."
	for(var/gas_id in recipe.gases)
		var/amount = recipe.gases[gas_id]
		var/has_amount = has_gas(gas_id, amount)
		requirements += list(list(
			"text" = "x[amount] моль [forge_gas_name(gas_id)]",
			"missing" = !has_amount,
		))
		if(!blocked && !has_amount)
			blocked = "Не хватает газа: [forge_gas_name(gas_id)]."
	for(var/component_path in recipe.components)
		var/amount = recipe.components[component_path]
		var/has_amount = get_component_amount(component_path) >= amount
		var/obj/item/component_type = component_path
		requirements += list(list(
			"text" = "x[amount] [initial(component_type.name)]",
			"missing" = !has_amount,
		))
		if(!blocked && !has_amount)
			blocked = "Не хватает компонента: [initial(component_type.name)]."
	return list(
		"id" = recipe.id,
		"requirement_status" = requirements,
		"available" = !length(blocked),
		"blocked" = blocked,
		"tech_ready" = tech_ready,
	)

/obj/machinery/forge_machine/universal_forge/proc/build_recipe_status(mob/user)
	var/datum/forge_codex/codex = get_forge_codex(user)
	var/skill = get_forge_user_skill(user)
	var/operational = is_operational()
	var/busy = is_forge_busy()
	var/list/result = list()
	for(var/recipe_id in GLOB.forge_recipes)
		var/datum/forge_recipe/recipe = GLOB.forge_recipes[recipe_id]
		if(recipe.category == FORGE_CATEGORY_INGOT)
			continue
		result += list(get_recipe_ui_status(recipe, codex, skill, operational, busy))
	return result

/obj/machinery/forge_machine/universal_forge/proc/maybe_play_ready_sound(mob/user)
	if(!user || !prob(1))
		return
	var/datum/forge_recipe/recipe = get_selected_recipe()
	if(recipe && can_run_recipe(recipe, user))
		playsound(user, 'sound/items/bikehorn.ogg', 40, TRUE)

/obj/machinery/forge_machine/universal_forge/proc/update_forge_maptext()
	maptext = null

/obj/machinery/forge_machine/universal_forge/AltClick(mob/user)
	if(!Adjacent(user))
		return ..()
	if(is_forge_busy())
		to_chat(user, span_warning("Станок занят."))
		return TRUE
	selected_recipe_id = null
	eject_ingots(user)
	eject_components(user)
	update_forge_maptext()
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/forge_machine/universal_forge/proc/update_machine_icon()
	cut_overlays()
	icon_state = "Off"
	if(loaded_ingots.len)
		var/mutable_appearance/load_overlay = mutable_appearance(icon, "load")
		add_overlay(load_overlay)
	if(is_forge_busy())
		icon_state = "On"
		add_overlay(mutable_appearance(icon, "compressor"))
		add_overlay(mutable_appearance(icon, "welding"))

/obj/machinery/forge_machine/universal_forge/proc/start_processing_if_needed()
	START_PROCESSING(SSfastprocess, src)

/obj/machinery/forge_machine/universal_forge/proc/stop_processing_if_idle()
	if(!active && !minigame_active && !assembly_active && !quench_active)
		STOP_PROCESSING(SSfastprocess, src)

/obj/machinery/forge_machine/universal_forge/proc/insert_ingot(obj/item/I, mob/user)
	if(!istype(I, /obj/item/ingot/forged))
		to_chat(user, span_warning("В лоток можно положить только выплавленный слиток."))
		return FALSE
	if(is_forge_busy())
		to_chat(user, span_warning("[src] сейчас работает."))
		return TRUE
	if(loaded_ingots.len >= max_ingots)
		to_chat(user, span_warning("Лоток [src] уже заполнен: максимум [max_ingots] слитка."))
		return TRUE
	if(!user.transferItemToLoc(I, src))
		return TRUE
	loaded_ingots += I
	last_message = "Загружен [I.name]."
	update_machine_icon()
	update_forge_maptext()
	maybe_play_ready_sound(user)
	return TRUE

/obj/machinery/forge_machine/universal_forge/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/ingot/forged))
		insert_ingot(I, user)
		SStgui.update_uis(src)
		return TRUE
	if(is_loadable_item(I))
		if(!insert_item(I, user))
			ui_interact(user)
		else
			maybe_play_ready_sound(user)
			SStgui.update_uis(src)
		return TRUE
	if(istype(I, /obj/item/ingot))
		to_chat(user, span_warning("Станок принимает только слитки, выплавленные в кузнечной печи."))
		return TRUE
	return ..()

/obj/machinery/forge_machine/universal_forge/process(seconds_per_tick)
	bill_processing_power()
	if(operator && QDELETED(operator))
		operator = null
	if(active && is_operational())
		progress = min(100, progress + (seconds_per_tick * 100 / max(1, cycle_time)))
		if(progress >= 100)
			begin_minigame()
	else if(active)
		last_message = "Обработка приостановлена: нет питания."

	if(minigame_active)
		if(is_operational())
			if(world.time >= anvil_step_deadline)
				timeout_anvil_step()
		else
			var/anvil_pause = seconds_per_tick * 10
			anvil_step_deadline += anvil_pause
			anvil_step_started_at += anvil_pause
			last_message = "Формовка приостановлена: нет питания."

	if(assembly_active)
		if(is_operational())
			if(world.time >= assembly_deadline)
				finish_assembly(TRUE)
		else
			assembly_deadline += (seconds_per_tick * 10)
			last_message = "Сборка приостановлена: нет питания."

	if(quench_active)
		if(is_operational())
			var/list/live_quench = get_live_quench()
			quench_position = live_quench["position"]
			quench_direction = live_quench["direction"]
			if(world.time >= quench_deadline)
				finish_quench(TRUE)
		else
			var/quench_pause = seconds_per_tick * 10
			quench_deadline += quench_pause
			quench_started_at += quench_pause
			last_message = "Закалка приостановлена: нет питания."

	update_forge_maptext()
	// SStgui сам обновляет открытый интерфейс раз в свой проход; частый вызов
	// update_uis из process() только дублировал сборку ui_data.
	stop_processing_if_idle()

/obj/machinery/forge_machine/universal_forge/proc/can_run_recipe(datum/forge_recipe/recipe, mob/user, announce = FALSE)
	if(!recipe || recipe.category == FORGE_CATEGORY_INGOT || !ispath(recipe.product_type, /obj/item))
		return FALSE
	if(!is_operational())
		if(announce)
			to_chat(user, span_warning("[src] не работает: проверьте питание."))
		return FALSE
	if(is_forge_busy())
		if(announce)
			to_chat(user, span_warning("[src] уже занят."))
		return FALSE
	if(get_forge_user_skill(user) < recipe.skill_required)
		if(announce)
			to_chat(user, span_warning("Недостаточно навыка кузнечного дела. Требуется уровень [recipe.skill_required]."))
		return FALSE
	if(!recipe.tech_unlocked(get_forge_techweb()))
		if(announce)
			to_chat(user, span_warning("Технология ещё не исследована в сети: [recipe.tech_label || recipe.tech_required]."))
		return FALSE
	if(recipe.blueprint_required)
		var/datum/forge_codex/codex = get_forge_codex(user)
		if(!codex || !codex.knows_blueprint(recipe.id))
			if(announce)
				to_chat(user, span_warning("Нужен чертёж мастера: [recipe.name]."))
			return FALSE
	if(get_recipe_ingots(recipe).len < recipe.ingot_cost)
		if(announce)
			to_chat(user, span_warning("Нужны подходящие слитки: проверьте форму, материал и чистоту."))
		return FALSE

	for(var/stack_path in recipe.stacks)
		if(get_stack_amount(stack_path) < recipe.stacks[stack_path])
			return FALSE
	for(var/reagent_path in recipe.reagents)
		if(!has_reagent(reagent_path, recipe.reagents[reagent_path]))
			if(announce)
				to_chat(user, span_warning("Не хватает реагента: [forge_reagent_name(reagent_path)]."))
			return FALSE
	for(var/gas_id in recipe.gases)
		if(!has_gas(gas_id, recipe.gases[gas_id]))
			if(announce)
				to_chat(user, span_warning("Не хватает газа: [forge_gas_name(gas_id)] ([recipe.gases[gas_id]] моль)."))
			return FALSE
	for(var/component_path in recipe.components)
		if(get_component_amount(component_path) < recipe.components[component_path])
			return FALSE
	return TRUE

/obj/machinery/forge_machine/universal_forge/proc/get_blocked_reason(datum/forge_recipe/recipe, mob/user)
	if(!recipe)
		return "Рецепт не выбран."
	if(!ispath(recipe.product_type, /obj/item))
		return "Рецепт не настроен: отсутствует предмет-результат."
	if(!is_operational())
		return "Нет питания."
	if(is_forge_busy())
		return "Станок занят."
	if(get_forge_user_skill(user) < recipe.skill_required)
		return "Нужен навык [recipe.skill_required]."
	if(!recipe.tech_unlocked(get_forge_techweb()))
		return "Нужно исследование сети: [recipe.tech_label || recipe.tech_required]."
	if(recipe.blueprint_required)
		var/datum/forge_codex/codex = get_forge_codex(user)
		if(!codex || !codex.knows_blueprint(recipe.id))
			return "Нужен чертёж мастера."
	if(loaded_ingots.len < recipe.ingot_cost)
		return "Нужно слитков: [recipe.ingot_cost]."
	if(get_recipe_ingots(recipe).len < recipe.ingot_cost)
		return "Нет подходящих слитков: проверьте форму, материал и чистоту."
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
	return ""

/obj/machinery/forge_machine/universal_forge/proc/get_requirement_status(datum/forge_recipe/recipe, mob/user)
	. = list()
	if(!recipe)
		return
	if(recipe.skill_required > 0)
		. += list(list(
			"text" = "Навык: [recipe.skill_required]",
			"missing" = get_forge_user_skill(user) < recipe.skill_required,
		))
	if(recipe.tech_required)
		. += list(list(
			"text" = "Исследование: [recipe.tech_label || recipe.tech_required]",
			"missing" = !recipe.tech_unlocked(get_forge_techweb()),
		))
	if(recipe.blueprint_required)
		var/datum/forge_codex/codex = get_forge_codex(user)
		. += list(list(
			"text" = "Чертёж мастера",
			"missing" = !codex || !codex.knows_blueprint(recipe.id),
		))
	if(recipe.ingot_cost > 0)
		var/required_form = recipe.get_required_form()
		var/form_name = required_form ? forge_form_title(required_form) : "слиток"
		var/material_name = ""
		if(recipe.required_material_id)
			var/datum/forge_material/required_material = get_forge_material(recipe.required_material_id)
			material_name = required_material ? " ([required_material.name])" : ""
		var/ingot_missing = get_recipe_ingots(recipe).len < recipe.ingot_cost
		var/purity_needed = recipe.get_purity_required()
		. += list(list(
			"text" = "x[recipe.ingot_cost] [form_name][material_name]",
			"missing" = ingot_missing,
		))
		if(purity_needed > 0)
			. += list(list(
				"text" = "Очистка: [purity_needed]/[FORGE_PURITY_MAX]",
				"missing" = ingot_missing,
			))
	for(var/stack_path in recipe.stacks)
		. += list(list(
			"text" = "x[recipe.stacks[stack_path]] [forge_stack_name(stack_path)]",
			"missing" = get_stack_amount(stack_path) < recipe.stacks[stack_path],
		))
	for(var/reagent_path in recipe.reagents)
		. += list(list(
			"text" = "x[recipe.reagents[reagent_path]] ед. [forge_reagent_name(reagent_path)]",
			"missing" = !has_reagent(reagent_path, recipe.reagents[reagent_path]),
		))
	for(var/gas_id in recipe.gases)
		. += list(list(
			"text" = "x[recipe.gases[gas_id]] моль [forge_gas_name(gas_id)]",
			"missing" = !has_gas(gas_id, recipe.gases[gas_id]),
		))
	for(var/component_path in recipe.components)
		var/obj/item/component_type = component_path
		. += list(list(
			"text" = "x[recipe.components[component_path]] [initial(component_type.name)]",
			"missing" = get_component_amount(component_path) < recipe.components[component_path],
		))
	return .

/obj/machinery/forge_machine/universal_forge/proc/snapshot_gloves(obj/item/clothing/gloves/source)
	var/list/snapshot = list(
		"siemens_coefficient" = source.siemens_coefficient,
		"max_heat_protection_temperature" = source.max_heat_protection_temperature,
		"heat_protection" = source.heat_protection,
		"cold_protection" = source.cold_protection,
		"min_cold_protection_temperature" = source.min_cold_protection_temperature,
		"clothing_flags" = source.clothing_flags,
	)
	if(istype(source, /obj/item/clothing/gloves/tackler))
		var/obj/item/clothing/gloves/tackler/tackler = source
		snapshot["tackler"] = list(
			"stamina_cost" = tackler.tackle_stam_cost,
			"base_knockdown" = tackler.base_knockdown,
			"range" = tackler.tackle_range,
			"min_distance" = tackler.min_distance,
			"speed" = tackler.tackle_speed,
			"skill_mod" = tackler.skill_mod,
		)
	return snapshot

/obj/machinery/forge_machine/universal_forge/proc/apply_gloves_snapshot(obj/item/clothing/gloves/target, list/snapshot)
	if(!target || !snapshot)
		return
	target.siemens_coefficient = snapshot["siemens_coefficient"]
	target.max_heat_protection_temperature = snapshot["max_heat_protection_temperature"]
	target.heat_protection = snapshot["heat_protection"]
	target.cold_protection = snapshot["cold_protection"]
	target.min_cold_protection_temperature = snapshot["min_cold_protection_temperature"]
	target.clothing_flags = snapshot["clothing_flags"]
	if(istype(target, /obj/item/clothing/gloves/tackler) && snapshot["tackler"])
		var/obj/item/clothing/gloves/tackler/tackler = target
		var/list/tackle = snapshot["tackler"]
		tackler.tackle_stam_cost = tackle["stamina_cost"]
		tackler.base_knockdown = tackle["base_knockdown"]
		tackler.tackle_range = tackle["range"]
		tackler.min_distance = tackle["min_distance"]
		tackler.tackle_speed = tackle["speed"]
		tackler.skill_mod = tackle["skill_mod"]

/obj/machinery/forge_machine/universal_forge/proc/snapshot_shoes(obj/item/clothing/shoes/source)
	var/list/snapshot = list(
		"clothing_flags" = source.clothing_flags,
		"permeability_coefficient" = source.permeability_coefficient,
		"heat_protection" = source.heat_protection,
		"cold_protection" = source.cold_protection,
		"max_heat_protection_temperature" = source.max_heat_protection_temperature,
		"min_cold_protection_temperature" = source.min_cold_protection_temperature,
		"slowdown" = source.slowdown,
	)
	if(istype(source, /obj/item/clothing/shoes/bhop))
		var/obj/item/clothing/shoes/bhop/bhop = source
		snapshot["bhop"] = list(
			"jumpdistance" = bhop.jumpdistance,
			"jumpspeed" = bhop.jumpspeed,
			"recharging_rate" = bhop.recharging_rate,
		)
	return snapshot

/obj/machinery/forge_machine/universal_forge/proc/apply_shoes_snapshot(obj/item/clothing/shoes/target, list/snapshot)
	if(!target || !snapshot)
		return
	target.clothing_flags = snapshot["clothing_flags"]
	target.permeability_coefficient = snapshot["permeability_coefficient"]
	target.heat_protection = snapshot["heat_protection"]
	target.cold_protection = snapshot["cold_protection"]
	target.max_heat_protection_temperature = snapshot["max_heat_protection_temperature"]
	target.min_cold_protection_temperature = snapshot["min_cold_protection_temperature"]
	target.slowdown = snapshot["slowdown"]
	if(istype(target, /obj/item/clothing/shoes/bhop) && snapshot["bhop"])
		var/obj/item/clothing/shoes/bhop/bhop = target
		var/list/jump = snapshot["bhop"]
		bhop.jumpdistance = jump["jumpdistance"]
		bhop.jumpspeed = jump["jumpspeed"]
		bhop.recharging_rate = jump["recharging_rate"]

/obj/machinery/forge_machine/universal_forge/proc/consume_recipe_inputs(datum/forge_recipe/recipe)
	for(var/stack_path in recipe.stacks)
		consume_stack(stack_path, recipe.stacks[stack_path])
	for(var/reagent_path in recipe.reagents)
		consume_reagent(reagent_path, recipe.reagents[reagent_path])
	for(var/gas_id in recipe.gases)
		consume_gas(gas_id, recipe.gases[gas_id])
	for(var/component_path in recipe.components)
		var/obj/item/component = find_component(component_path)
		if(component)
			if(istype(component, /obj/item/clothing/gloves))
				loaded_gloves_type = component.type
				loaded_gloves_snapshot = snapshot_gloves(component)
			else if(istype(component, /obj/item/clothing/shoes))
				loaded_shoes_type = component.type
				loaded_shoes_snapshot = snapshot_shoes(component)
		consume_component(component_path, recipe.components[component_path])

/obj/machinery/forge_machine/universal_forge/proc/consume_ingots(list/ingots)
	for(var/obj/item/ingot/forged/ingot in ingots)
		loaded_ingots -= ingot
		qdel(ingot)

/obj/machinery/forge_machine/universal_forge/proc/start_forging(mob/user)
	var/datum/forge_recipe/recipe = get_selected_recipe()
	if(!can_run_recipe(recipe, user, TRUE))
		return FALSE

	var/list/recipe_ingots = get_recipe_ingots(recipe)
	var/list/obj/item/ingot/forged/used_ingots = list()
	for(var/i in 1 to recipe.ingot_cost)
		used_ingots += recipe_ingots[i]
	current_material = used_ingots[1]?.forge_material
	current_quality = get_ingot_list_quality(used_ingots)
	current_purity = get_ingot_list_purity(used_ingots)
	loaded_gloves_type = null
	loaded_shoes_type = null
	loaded_gloves_snapshot = null
	loaded_shoes_snapshot = null
	consume_recipe_inputs(recipe)
	consume_ingots(used_ingots)

	active = TRUE
	progress = 0
	cycle_time = max(4, recipe.time / 20) * part_speed
	operator = user
	last_message = "Обработка началась: [recipe.name]."
	use_power = ACTIVE_POWER_USE
	update_machine_icon()
	update_forge_maptext()
	start_processing_if_needed()
	playsound(src, FORGE_SFX_GRIND, 38, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.92, 1.06))
	return TRUE

/obj/machinery/forge_machine/universal_forge/proc/begin_minigame()
	var/datum/forge_recipe/recipe = get_selected_recipe()
	if(!recipe)
		active = FALSE
		return
	active = FALSE
	progress = 100
	minigame_active = TRUE
	stage = 1
	stage_total = clamp(3 + round(recipe.difficulty / 2), 3, 6)
	anvil_sequence.Cut()
	var/list/anvil_pool = forge_anvil_actions()
	for(var/i in 1 to stage_total)
		anvil_sequence += pick(anvil_pool)["id"]
	stage_results.Cut()
	current_combo = 0
	best_combo = 0
	assembly_combo = 0
	start_anvil_step()
	use_power = ACTIVE_POWER_USE
	update_machine_icon()
	update_forge_maptext()
	playsound(src, 'sound/machines/chime.ogg', 28, TRUE)
	if(operator)
		to_chat(operator, span_notice("Формовка началась. Повторите последовательность ударов; быстрые точные приёмы дают идеальный результат."))

/obj/machinery/forge_machine/universal_forge/proc/start_anvil_step()
	var/datum/forge_recipe/recipe = get_selected_recipe()
	if(!recipe)
		reset_after_minigame()
		return
	var/skill = get_forge_user_skill(operator)
	anvil_step_time = clamp(7 - (recipe.difficulty * 0.35) + (skill * 0.12) + (part_precision * 0.2), 4, 10)
	anvil_step_started_at = world.time
	anvil_step_deadline = world.time + (anvil_step_time SECONDS)
	last_message = "Формовка [stage]/[stage_total]: [forge_stage_name(recipe, stage)]."
	update_forge_maptext()

/obj/machinery/forge_machine/universal_forge/proc/get_anvil_action(action_id)
	for(var/list/action in forge_anvil_actions())
		if(action["id"] == action_id)
			return action
	return null

/obj/machinery/forge_machine/universal_forge/proc/get_live_quench()
	var/elapsed = max(0, (world.time - quench_started_at) / 10)
	var/distance = quench_speed * elapsed
	var/phase = distance % 200
	if(phase <= 100)
		return list("position" = phase, "direction" = 1)
	return list("position" = 200 - phase, "direction" = -1)

/obj/machinery/forge_machine/universal_forge/proc/begin_assembly()
	var/datum/forge_recipe/recipe = get_selected_recipe()
	if(!recipe)
		reset_after_minigame()
		return
	minigame_active = FALSE
	assembly_active = TRUE
	assembly_parts = forge_assembly_parts(recipe)
	assembly_total = assembly_parts.len
	assembly_step = 1
	assembly_sequence = list()
	for(var/index in 1 to assembly_total)
		assembly_sequence += index
	assembly_sequence = shuffle(assembly_sequence)
	assembly_results.Cut()
	assembly_deadline = world.time + 12 SECONDS
	last_message = "Ковка завершена. Установите детали: [jointext(assembly_parts, " · ")]."
	update_machine_icon()
	update_forge_maptext()
	playsound(src, 'sound/effects/clangsmall2.ogg', 34, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.9, 1.1))
	if(operator)
		to_chat(operator, span_notice("Ковка завершена. Установите подсвеченные детали; ошибка снижает качество."))
	SStgui.update_uis(src)

/obj/machinery/forge_machine/universal_forge/proc/get_assembly_target()
	if(!assembly_active || assembly_step < 1 || assembly_step > assembly_sequence.len)
		return 0
	return assembly_sequence[assembly_step]

/obj/machinery/forge_machine/universal_forge/proc/timeout_anvil_step()
	if(!minigame_active)
		return
	var/list/action = stage >= 1 && stage <= anvil_sequence.len ? get_anvil_action(anvil_sequence[stage]) : null
	stage_results += -1
	current_combo = 0
	last_message = "Приём «[action ? action["name"] : "удар"]» сорвался: слишком медленно."
	stage++
	playsound(src, FORGE_SFX_ANVIL_MUTED, 32, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.8, 0.96))
	if(stage > stage_total)
		begin_assembly()
	else
		start_anvil_step()
	update_forge_maptext()
	SStgui.update_uis(src)

/obj/machinery/forge_machine/universal_forge/proc/assemble(mob/user, part_index, request_stage)
	if(!assembly_active)
		return FALSE
	if(!is_operational())
		to_chat(user, span_warning("Станок обесточен. Сборка приостановлена."))
		return FALSE
	if(operator && !QDELETED(operator) && operator != user)
		to_chat(user, span_warning("Станком управляет другой кузнец."))
		return FALSE
	if(isnull(request_stage))
		return FALSE
	var/requested_stage = isnum(request_stage) ? request_stage : text2num(request_stage)
	if(requested_stage != assembly_step)
		return FALSE
	part_index = isnum(part_index) ? part_index : text2num(part_index)
	if(!isnum(part_index) || part_index < 1 || part_index > assembly_parts.len)
		return FALSE
	var/target = get_assembly_target()
	if(part_index == target)
		assembly_results += 2
		assembly_combo++
		last_message = "Деталь «[assembly_parts[part_index]]» встала на место."
		playsound(src, 'sound/effects/clangsmall1.ogg', 44, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.88, 1.16))
		playsound(src, 'sound/items/Ratchet.ogg', 26, TRUE)
		do_sparks(1, FALSE, src)
	else
		assembly_results += -1
		assembly_combo = 0
		last_message = "Не та деталь. Сейчас нужна «[assembly_parts[target]]»."
		playsound(src, 'sound/effects/clang2.ogg', 30, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.78, 0.94))
	assembly_step++
	if(assembly_step > assembly_total)
		finish_assembly()
	else
		assembly_deadline = world.time + 12 SECONDS
		update_machine_icon()
		update_forge_maptext()
		SStgui.update_uis(src)
	return TRUE

/obj/machinery/forge_machine/universal_forge/proc/finish_assembly(timed_out = FALSE)
	if(!assembly_active)
		return
	if(timed_out)
		while(assembly_results.len < assembly_total)
			assembly_results += -1
	assembly_active = FALSE
	assembly_step = assembly_total + 1
	begin_quench()

/obj/machinery/forge_machine/universal_forge/proc/begin_quench()
	var/datum/forge_recipe/recipe = get_selected_recipe()
	if(!recipe)
		complete_item()
		return
	quench_active = TRUE
	quench_position = 0
	quench_direction = 1
	quench_started_at = world.time
	quench_run_id++
	var/skill = get_forge_user_skill(operator)
	var/half_width = clamp(5 - (recipe.difficulty * 0.8) + (skill * 0.5) + round(part_precision / 2) + round(get_forge_precision_bonus(operator) / 2), 4, 20)
	var/center = rand(30, 70)
	quench_target_min = clamp(center - half_width, 0, 100)
	quench_target_max = clamp(center + half_width, 0, 100)
	quench_speed = clamp(50 + (recipe.difficulty * 5) - (skill * 1.4), 24, 100)
	quench_deadline = world.time + 7 SECONDS
	quench_result = 0
	quench_bonus = 0
	last_message = "Сборка завершена. Окуните изделие в закалочную ванну в яркой зоне."
	update_machine_icon()
	update_forge_maptext()
	playsound(src, 'sound/machines/hiss.ogg', 25, TRUE)
	SStgui.update_uis(src)

/obj/machinery/forge_machine/universal_forge/proc/finish_quench(timed_out = FALSE)
	if(!quench_active)
		return
	if(!is_operational())
		return
	if(timed_out)
		quench_result = -1
	else
		var/list/live_quench = get_live_quench()
		quench_position = live_quench["position"]
		quench_direction = live_quench["direction"]
		var/center = (quench_target_min + quench_target_max) / 2
		var/half = max(1, (quench_target_max - quench_target_min) / 2)
		var/difference = abs(quench_position - center)
		if(difference <= half * 0.35)
			quench_result = 2
		else if(difference <= half)
			quench_result = 1
		else if(difference <= half * 2.5)
			quench_result = 0
		else
			quench_result = -1
	quench_bonus = quench_result == 2 ? 1 : (quench_result < 1 ? -1 : 0)
	if(quench_result == 2)
		last_message = "Идеальная закалка: металл звенит и держит кромку."
		playsound(src, 'sound/machines/hiss.ogg', 45, TRUE)
		do_sparks(3, FALSE, src)
	else if(quench_result == 1)
		last_message = "Закалка удалась. Металл спокойно отдал жар."
		playsound(src, 'sound/machines/hiss.ogg', 35, TRUE)
		do_sparks(1, FALSE, src)
	else
		last_message = "Закалка испортила кромку: металл перегрет или перестужен."
		playsound(src, 'sound/effects/clang2.ogg', 30, TRUE)
	quench_active = FALSE
	complete_item()

/obj/machinery/forge_machine/universal_forge/proc/anvil_step(mob/user, action_id, request_stage)
	if(!minigame_active)
		return FALSE
	if(!is_operational())
		to_chat(user, span_warning("Станок обесточен. Формовка приостановлена."))
		return FALSE
	if(operator && !QDELETED(operator) && operator != user)
		to_chat(user, span_warning("Станком управляет другой кузнец."))
		return FALSE
	if(isnull(request_stage))
		return FALSE
	var/requested_stage = isnum(request_stage) ? request_stage : text2num(request_stage)
	if(requested_stage != stage)
		// Запрос пришёл после тайм-аута этапа: он относится к уже показанному
		// игроку этапу и не должен менять счёт, комбо или stage_results.
		return FALSE
	if(stage < 1 || stage > anvil_sequence.len)
		return FALSE
	var/expected = anvil_sequence[stage]
	var/list/expected_action = get_anvil_action(expected)
	var/list/used_action = get_anvil_action(action_id)
	if(!used_action)
		return FALSE
	var/elapsed = max(0, (world.time - anvil_step_started_at) / 10)
	var/result = 0
	if(action_id == expected)
		result = elapsed <= (anvil_step_time * 0.45) ? 2 : 1
	else
		result = -1
	stage_results += result
	if(result == 2)
		current_combo++
		best_combo = max(best_combo, current_combo)
		last_message = "Идеальный приём «[used_action["name"]]»."
	else if(result == 1)
		current_combo = 0
		last_message = "Приём «[used_action["name"]]» выполнен, но медленно."
	else
		current_combo = 0
		last_message = "Не тот приём. Нужен «[expected_action["name"]]»."
	var/strike_sound = result == 2 ? FORGE_SFX_ANVIL_RING : result == 1 ? FORGE_SFX_ANVIL_LIGHT : FORGE_SFX_ANVIL_MUTED
	playsound(src, strike_sound, 46, TRUE, 2, SOUND_FALLOFF_EXPONENT, rand(0.86, 1.16))
	if(result > 0)
		playsound(src, 'sound/effects/sparks1.ogg', 20, TRUE)
	do_sparks(result > 0 ? 3 : 1, FALSE, src)
	stage++
	if(stage > stage_total)
		begin_assembly()
	else
		start_anvil_step()
	update_forge_maptext()
	SStgui.update_uis(src)
	return TRUE

/obj/machinery/forge_machine/universal_forge/proc/complete_item()
	var/datum/forge_recipe/recipe = get_selected_recipe()
	if(!recipe)
		reset_after_minigame()
		return
	var/total_result = 0
	for(var/result in stage_results)
		total_result += result
	var/assembly_result = 0
	if(assembly_results.len)
		var/assembly_total_result = 0
		for(var/result in assembly_results)
			assembly_total_result += result
		assembly_result = round(assembly_total_result / assembly_total)

	var/combo_bonus = best_combo >= stage_total ? 1 : 0
	var/datum/forge_material/material = current_material
	var/quality = forge_product_quality(get_forge_user_skill(operator), current_quality + current_purity, round(total_result / stage_total), assembly_result, combo_bonus, quench_bonus)
	if(!material)
		last_message = "Ошибка: материал слитков потерян. Обратитесь к администрации."
		reset_after_minigame()
		return

	last_product_affix_name = null
	last_product_affix_desc = null
	last_product_affix_color = null
	var/product_path = recipe.product_type
	if(recipe.random_product && recipe.random_products.len)
		product_path = pick(recipe.random_products)
	var/obj/item/product = new product_path(get_turf(src))
	var/datum/forge_affix/affix
	if(product)
		if(istype(product, /obj/item/melee/forge))
			var/obj/item/melee/forge/weapon = product
			weapon.configure(material, quality)
		else if(istype(product, /obj/item/clothing/head/helmet/forge/blob))
			var/obj/item/clothing/head/helmet/forge/blob/helmet = product
			helmet.configure(material, quality)
		else if(istype(product, /obj/item/clothing/head/helmet/forge))
			var/obj/item/clothing/head/helmet/forge/helmet = product
			helmet.configure(material, quality)
		else if(istype(product, /obj/item/clothing/suit/armor/forge))
			var/obj/item/clothing/suit/armor/forge/chest = product
			chest.configure(material, quality)
		else if(istype(product, /obj/item/clothing/gloves/forge))
			var/obj/item/clothing/gloves/forge/gloves = product
			var/obj/item/clothing/gloves/source_gloves
			if(loaded_gloves_type)
				source_gloves = new loaded_gloves_type()
				apply_gloves_snapshot(source_gloves, loaded_gloves_snapshot)
			gloves.configure(material, quality, source_gloves)
			if(source_gloves)
				qdel(source_gloves)
		else if(istype(product, /obj/item/clothing/shoes/forge))
			var/obj/item/clothing/shoes/forge/boots = product
			var/obj/item/clothing/shoes/source_boots
			if(loaded_shoes_type)
				source_boots = new loaded_shoes_type()
				apply_shoes_snapshot(source_boots, loaded_shoes_snapshot)
			boots.configure(material, quality, source_boots)
			if(source_boots)
				qdel(source_boots)
		else if(istype(product, /obj/item/pickaxe/forge))
			var/obj/item/pickaxe/forge/pickaxe = product
			pickaxe.configure(material, quality)
		else if(istype(product, /obj/item/shovel/forge))
			var/obj/item/shovel/forge/shovel = product
			shovel.configure(material, quality)
		else
			forge_configure_smithing(product, material, quality)

		if(istype(product, /obj/item/melee/forge))
			affix = roll_forge_affix(quality, best_combo, quench_bonus, "weapon", product, operator)
			if(affix)
				affix.apply_to_weapon(product, quality)
		else if(istype(product, /obj/item/clothing))
			affix = roll_forge_affix(quality, best_combo, quench_bonus, "armor", product, operator)
			if(affix)
				affix.apply_to_armor(product, quality)

		last_product_name = product.name
		last_product_desc = product.desc
		last_product_stats = list()
		if(product.force > 0)
			last_product_stats += list(list("label" = "Урон", "value" = round(product.force)))
			var/datum/component/two_handed/grip = product.GetComponent(/datum/component/two_handed)
			if(grip?.force_wielded)
				last_product_stats += list(list("label" = "Урон (2 руки)", "value" = round(grip.force_wielded)))
		if(istype(product, /obj/item/pickaxe) || istype(product, /obj/item/shovel) || istype(product, /obj/item/melee/forge/hammer_axe))
			last_product_stats += list(list("label" = "Скорость", "value" = "x[product.toolspeed]"))
		if(product.throwforce > 0)
			last_product_stats += list(list("label" = "Бросок", "value" = product.throwforce))
		if(product.armour_penetration > 0)
			last_product_stats += list(list("label" = "Пробитие", "value" = product.armour_penetration))
		if(product.wound_bonus > 0)
			last_product_stats += list(list("label" = "Травмы", "value" = "+[product.wound_bonus]"))
		if(istype(product, /obj/item/clothing))
			var/obj/item/clothing/clothing = product
			if(clothing.armor)
				last_product_stats += list(list("label" = "Защита", "value" = "[clothing.armor.getRating(MELEE)] / [clothing.armor.getRating(BULLET)] / [clothing.armor.getRating(LASER)]"))
		last_product_stats += list(list("label" = "Материал", "value" = material.name))
		last_product_stats += list(list("label" = "Качество", "value" = forge_quality_name(quality)))
		if(best_combo > 0)
			last_product_stats += list(list("label" = "Серия", "value" = "x[best_combo]"))
		if(combo_bonus > 0)
			last_product_stats += list(list("label" = "Бонус", "value" = "+[combo_bonus]"))
		if(quench_bonus != 0)
			last_product_stats += list(list("label" = "Закалка", "value" = quench_bonus > 0 ? "+[quench_bonus]" : "[quench_bonus]"))
		if(affix)
			last_product_affix_name = affix.name
			last_product_affix_desc = affix.desc
			last_product_affix_color = affix.color
			last_product_stats += list(list("label" = "Руна", "value" = affix.name))
		mark_fresh_forge_product(product)
		var/icon/flat = getFlatIcon(product, no_anim = TRUE)
		if(flat)
			last_product_icon = icon2base64_scaled(flat, 2)

	last_product_quality = quality
	last_product_quality_color = forge_quality_color(quality)
	last_product_at = world.time
	last_message = "Изделие готово: [product ? product.name : recipe.name]. Качество: [forge_quality_name(quality)]."
	visible_message(span_notice("[src] завершает обработку. Получен [product ? product.name : recipe.name]."))
	if(product)
		product.pixel_x = rand(-6, 6)
		product.pixel_y = rand(-4, 4)

	var/datum/forge_codex/codex = get_forge_codex(operator)
	if(codex)
		var/list/new_milestones = codex.record_craft(recipe, quality, affix)
		if(codex.last_points_earned > 0 && operator)
			to_chat(operator, span_notice("Кузнечные очки: +[codex.last_points_earned]."))
		if(new_milestones.len && operator)
			to_chat(operator, span_notice("Кодекс мастера: [jointext(new_milestones, ", ")]."))
			playsound(src, 'sound/effects/kaching.ogg', 25, TRUE)
	if(operator?.mind)
		var/quality_multiplier = quality < 0 ? 0.25 : (1 + (quality * 0.2))
		grant_forge_xp(operator, round(recipe.xp * quality_multiplier))

	reset_after_minigame()

/obj/machinery/forge_machine/universal_forge/proc/mark_fresh_forge_product(obj/item/product)
	if(!product)
		return
	for(var/i = length(fresh_product_refs) to 1 step -1)
		var/datum/weakref/product_ref = fresh_product_refs[i]
		var/datum/resolved = product_ref?.resolve()
		if(isnull(resolved) || QDELETED(resolved))
			fresh_product_refs.Cut(i, i + 1)
	fresh_product_refs += WEAKREF(product)
	product.add_filter(FORGE_FRESH_OUTLINE_FILTER, 1, outline_filter(1, FORGE_FRESH_OUTLINE_COLOR))
	RegisterSignal(product, COMSIG_ITEM_PICKUP, PROC_REF(on_fresh_forge_product_picked_up))
	RegisterSignal(product, COMSIG_MOVABLE_MOVED, PROC_REF(on_fresh_forge_product_moved))

/obj/machinery/forge_machine/universal_forge/proc/on_fresh_forge_product_picked_up(obj/item/product, mob/taker)
	SIGNAL_HANDLER
	clear_fresh_forge_outline(product)

/obj/machinery/forge_machine/universal_forge/proc/on_fresh_forge_product_moved(obj/item/product, atom/old_loc, movement_dir, forced)
	SIGNAL_HANDLER
	if(!isturf(product.loc))
		clear_fresh_forge_outline(product)

/obj/machinery/forge_machine/universal_forge/proc/clear_fresh_forge_outline(obj/item/product)
	if(QDELETED(product))
		return
	product.remove_filter(FORGE_FRESH_OUTLINE_FILTER)
	UnregisterSignal(product, list(COMSIG_ITEM_PICKUP, COMSIG_MOVABLE_MOVED))
	for(var/i = length(fresh_product_refs) to 1 step -1)
		var/datum/weakref/product_ref = fresh_product_refs[i]
		var/datum/resolved = product_ref?.resolve()
		if(isnull(resolved) || QDELETED(resolved) || resolved == product)
			fresh_product_refs.Cut(i, i + 1)

/obj/machinery/forge_machine/universal_forge/proc/reset_after_minigame()
	minigame_active = FALSE
	assembly_active = FALSE
	active = FALSE
	progress = 0
	stage = 0
	anvil_step_started_at = 0
	anvil_step_deadline = 0
	anvil_step_time = 8
	anvil_sequence.Cut()
	stage_results.Cut()
	assembly_step = 0
	assembly_parts.Cut()
	assembly_sequence.Cut()
	assembly_results.Cut()
	assembly_deadline = 0
	current_combo = 0
	best_combo = 0
	assembly_combo = 0
	quench_active = FALSE
	quench_position = 0
	quench_direction = 1
	quench_deadline = 0
	quench_result = 0
	quench_bonus = 0
	operator = null
	loaded_gloves_type = null
	loaded_shoes_type = null
	loaded_gloves_snapshot = null
	loaded_shoes_snapshot = null
	current_material = null
	current_quality = 0
	current_purity = 0
	use_power = IDLE_POWER_USE
	update_machine_icon()
	update_forge_maptext()
	stop_processing_if_idle()
	SStgui.update_uis(src)

/obj/machinery/forge_machine/universal_forge/proc/eject_ingots(mob/user)
	if(is_forge_busy())
		to_chat(user, span_warning("Нельзя выгрузить слитки во время работы."))
		return
	for(var/obj/item/ingot/forged/ingot in loaded_ingots)
		ingot.forceMove(get_turf(src))
	loaded_ingots.Cut()
	update_machine_icon()
	update_forge_maptext()
	to_chat(user, span_notice("Вы выгружаете слитки из [src]."))

/obj/machinery/forge_machine/universal_forge/proc/eject_components(mob/user)
	if(is_forge_busy())
		to_chat(user, span_warning("Нельзя выгрузить компоненты во время работы."))
		return
	for(var/obj/item/component in stored_components)
		component.forceMove(get_turf(src))
	stored_components.Cut()
	for(var/obj/item/stack/stack in stored_stacks)
		stack.forceMove(get_turf(src))
	stored_stacks.Cut()
	to_chat(user, span_notice("Вы выгружаете компоненты и материалы из [src]."))

/obj/machinery/forge_machine/universal_forge/proc/drain_reagents(mob/user)
	if(is_forge_busy())
		to_chat(user, span_warning("Нельзя слить жидкость во время работы."))
		return
	if(!reagents?.total_volume)
		to_chat(user, span_warning("В [src] нет жидкости."))
		return
	var/drained_volume = reagents.total_volume
	reagents.clear_reagents()
	last_message = "Жидкость слита из [src]."
	to_chat(user, span_notice("Вы сливаете [drained_volume] ед. жидкости из [src]."))
	SStgui.update_uis(src)

/obj/machinery/forge_machine/universal_forge/ui_assets(mob/user)
	. = ..() || list()
	. += get_asset_datum(/datum/asset/simple/tgui_forge)

/obj/machinery/forge_machine/universal_forge/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		play_forge_ambience()
		ui = new(user, src, "UniversalForge", "Универсальный станок")
		ui.open()

/obj/machinery/forge_machine/universal_forge/ui_static_data(mob/user)
	. = list()
	.["recipe_defs"] = list()
	for(var/recipe_id in GLOB.forge_recipes)
		var/datum/forge_recipe/recipe = GLOB.forge_recipes[recipe_id]
		if(recipe.category == FORGE_CATEGORY_INGOT)
			continue
		.["recipe_defs"] += list(list(
			"id" = recipe.id,
			"name" = recipe.name,
			"desc" = recipe.desc,
			"category" = recipe.category,
			"unique" = recipe.unique,
			"ingot_cost" = recipe.ingot_cost,
			"form" = recipe.get_required_form() ? forge_form_title(recipe.get_required_form()) : null,
			"tech" = recipe.tech_label,
		))
	return .

/obj/machinery/forge_machine/universal_forge/ui_data(mob/user)
	. = list()
	var/datum/forge_codex/codex = get_forge_codex(user)
	var/forge_skill = get_forge_user_skill(user)
	.["active"] = active
	.["progress"] = round(progress, 0.1)
	.["selected"] = selected_recipe_id
	.["skill"] = forge_skill
	.["quality_cap_name"] = forge_quality_cap_name(forge_skill)
	.["points"] = codex ? codex.forge_points : 0
	.["message"] = last_message
	.["last_product"] = list(
		"name" = last_product_name,
		"desc" = last_product_desc,
		"icon" = is_forge_busy() ? null : last_product_icon,
		"stats" = last_product_stats,
		"quality" = last_product_quality,
		"quality_color" = last_product_quality_color,
		"quality_name" = forge_quality_name(last_product_quality),
		"affix_name" = last_product_affix_name,
		"affix_desc" = last_product_affix_desc,
		"affix_color" = last_product_affix_color,
	)
	.["codex"] = codex ? codex.get_ui_data() : null
	.["product_fresh"] = (last_product_icon && (world.time - last_product_at <= 30)) ? TRUE : FALSE
	var/obj/item/held_item = user?.get_active_held_item()
	.["held"] = held_item ? held_item.name : null
	.["ingots"] = list()
	for(var/obj/item/ingot/forged/ingot in loaded_ingots)
		.["ingots"] += list(list(
			"name" = ingot.name,
			"material" = ingot.forge_material?.name,
			"material_color" = ingot.forge_material?.color,
			"tier" = ingot.forge_material?.tier_label,
			"quality" = forge_quality_name(ingot.quality),
			"quality_color" = forge_quality_color(ingot.quality),
			"form" = forge_form_title(ingot.blank_form),
			"purity" = ingot.purity,
			"purity_name" = forge_purity_name(ingot.purity),
			"purity_max" = FORGE_PURITY_MAX,
		))
	var/datum/forge_material/material = get_loaded_material()
	.["loaded_material"] = material ? material.name : null
	.["loaded_tier"] = material ? material.tier_label : null
	.["loaded_purity"] = get_loaded_purity()
	.["purity_max"] = FORGE_PURITY_MAX
	.["material_color"] = material ? material.color : null
	.["material_info"] = material ? list(
		"damage" = material.damage_mult,
		"armor" = material.armor_mult,
		"penetration" = material.penetration_mult,
		"special" = material.special,
		"magic_armor" = material.magic_armor,
		"laser_armor" = material.laser_armor,
	) : null
	.["mixed"] = (loaded_ingots.len > 0 && !material)
	var/list/current_anvil_action = minigame_active && stage >= 1 && stage <= anvil_sequence.len ? get_anvil_action(anvil_sequence[stage]) : null
	.["minigame"] = list(
		"active" = minigame_active,
		"stage" = stage,
		"total" = stage_total,
		"stage_name" = current_anvil_action ? current_anvil_action["name"] : "ФОРМОВКА",
		"sequence" = anvil_sequence,
		"actions" = forge_anvil_actions(),
		"results" = stage_results,
		"time_left" = minigame_active ? max(0, round((anvil_step_deadline - world.time) / 10, 0.1)) : 0,
		"time_total" = round(anvil_step_time, 0.1),
	)
	.["upgrades"] = list(
		"speed" = round((1 - part_speed) * 100),
		"precision" = part_precision,
		"capacity" = part_capacity,
	)
	.["combo"] = current_combo
	.["best_combo"] = best_combo
	.["combo_bonus"] = best_combo >= stage_total ? 1 : 0
	var/stage_score = 0
	if(stage_results.len)
		var/stage_total_result = 0
		for(var/result in stage_results)
			stage_total_result += result
		stage_score = round(stage_total_result / stage_total)
	var/assembly_score = 0
	if(assembly_results.len)
		var/assembly_total_result = 0
		for(var/result in assembly_results)
			assembly_total_result += result
		assembly_score = round(assembly_total_result / assembly_total)
	var/projected_combo_bonus = best_combo >= stage_total ? 1 : 0
	var/projected_blank = current_quality
	var/projected_purity = current_purity
	var/datum/forge_recipe/projected_recipe = get_selected_recipe()
	if(!is_forge_busy() && projected_recipe)
		var/list/projected_ingots = get_recipe_ingots(projected_recipe)
		if(projected_ingots.len >= projected_recipe.ingot_cost)
			var/list/projected_used = list()
			for(var/i in 1 to projected_recipe.ingot_cost)
				projected_used += projected_ingots[i]
			projected_blank = get_ingot_list_quality(projected_used)
			projected_purity = get_ingot_list_purity(projected_used)
	var/projected_quality = forge_product_quality(forge_skill, projected_blank + projected_purity, stage_score, assembly_score, projected_combo_bonus, quench_bonus)
	.["projected_quality"] = forge_quality_name(projected_quality)
	.["projected_quality_color"] = forge_quality_color(projected_quality)
	var/assembly_target = get_assembly_target()
	.["assembly"] = list(
		"active" = assembly_active,
		"step" = assembly_step,
		"total" = assembly_total,
		"target" = assembly_target,
		"results" = assembly_results,
		"combo" = assembly_combo,
		"time_left" = assembly_active ? max(0, round((assembly_deadline - world.time) / 10, 0.1)) : 0,
		"time_total" = 12,
		"parts" = list(),
	)
	for(var/index in 1 to assembly_parts.len)
		.["assembly"]["parts"] += list(list(
			"id" = index,
			"name" = assembly_parts[index],
			"is_target" = (index == assembly_target),
		))
	var/list/live_quench = (quench_active && is_operational()) ? get_live_quench() : list("position" = quench_position, "direction" = quench_direction)
	.["quench"] = list(
		"active" = quench_active,
		"position" = round(live_quench["position"], 0.1),
		"speed" = quench_speed,
		"direction" = live_quench["direction"],
		"run" = quench_run_id,
		"target_min" = quench_target_min,
		"target_max" = quench_target_max,
		"time_left" = quench_active ? max(0, round((quench_deadline - world.time) / 10, 0.1)) : 0,
		"time_total" = 7,
		"result" = quench_result,
		"bonus" = quench_bonus,
		"running" = quench_active && is_operational(),
	)
	.["recipe_status"] = list()
	var/status_key = get_recipe_status_cache_key(user, codex)
	if(!length(recipe_status_cache) || status_key != recipe_status_cache_key)
		recipe_status_cache = build_recipe_status(user)
		recipe_status_cache_key = status_key
	.["recipe_status"] = recipe_status_cache
	return .

/obj/machinery/forge_machine/universal_forge/ui_act(action, params)
	. = ..()
	if(.)
		return
	var/mob/user = usr
	if(!user)
		return TRUE

	switch(action)
		if("select")
			if(is_forge_busy())
				to_chat(user, span_warning("Нельзя менять чертёж во время работы."))
			else
				var/datum/forge_recipe/recipe = get_forge_recipe(params["id"])
				if(recipe && recipe.category != FORGE_CATEGORY_INGOT)
					selected_recipe_id = recipe.id
					last_message = "Выбран чертёж: [recipe.name]."
					playsound(src, 'sound/effects/clangsmall1.ogg', 25, TRUE)
					update_forge_maptext()
					maybe_play_ready_sound(user)
		if("start")
			if(!get_selected_recipe())
				to_chat(user, span_warning("Сначала выберите чертёж."))
			else
				start_forging(user)
		if("anvil")
			anvil_step(user, params["action"], params["stage"])
		if("assemble")
			assemble(user, params["part"], params["stage"])
		if("quench")
			if(!quench_active)
				to_chat(user, span_warning("Сначала завершите сборку изделия."))
			else if(operator && !QDELETED(operator) && operator != user)
				to_chat(user, span_warning("Станком управляет другой кузнец."))
			else
				finish_quench()
		if("load_ingot")
			var/obj/item/held = user.get_active_held_item()
			if(!held)
				to_chat(user, span_warning("Возьмите слиток в руку."))
			else
				insert_ingot(held, user)
		if("load_component")
			var/obj/item/held = user.get_active_held_item()
			if(!held)
				to_chat(user, span_warning("Возьмите материал в руку."))
			else if(istype(held, /obj/item/ingot))
				to_chat(user, span_warning("Слитки загружаются в лоток, а не в детали."))
			else if(!insert_item(held, user))
				to_chat(user, span_warning("Этот предмет не подходит для загрузки."))
			else
				maybe_play_ready_sound(user)
		if("eject")
			eject_ingots(user)
		if("eject_components")
			eject_components(user)
		if("close")
			SStgui.close_user_uis(user, src)
			return TRUE

	SStgui.update_uis(src)
	return TRUE


/obj/item/circuitboard/machine/universal_forge
	name = "universal forge (circuit board)"
	build_path = /obj/machinery/forge_machine/universal_forge
	req_components = list(
		/obj/item/stock_parts/micro_laser = 2,
		/obj/item/stock_parts/manipulator = 2,
		/obj/item/stock_parts/matter_bin = 1,
	)
