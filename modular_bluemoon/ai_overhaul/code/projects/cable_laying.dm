/** Открывает заряжаемую способность прокладки оптоволокна от существующего кабеля. */
/datum/ai_project/cable_laying
	name = "Автономная прокладка оптоволокна"
	description = "Позволяет ИИ самостоятельно протягивать оптоволоконный кабель от существующей линии к видимой клетке. Новый сегмент подключается к соседним проводам и занимает одну свободную клетку."
	research_cost = 6000
	ram_required = 0
	can_be_run = FALSE
	category = AI_PROJECT_MISC
	ability_path = /datum/action/innate/ai/ranged/cable_laying
	ability_recharge_cost = 250

/datum/ai_project/cable_laying/finish()
	add_ability(/datum/action/innate/ai/ranged/cable_laying)

/** Прокладывает один сегмент оптоволокна от соседнего кабеля к видимой клетке. */
/datum/action/innate/ai/ranged/cable_laying
	parent_type = /datum/action/innate/ai/ranged/neural_project
	name = "Прокладка оптоволокна"
	desc = "Нажмите на свободную видимую клетку рядом с существующим оптоволокном."
	button_icon_state = "ai_core"
	uses = 10
	max_uses = 10
	enable_text = span_notice("Выберите свободную видимую клетку рядом с существующим оптоволокном.")
	disable_text = span_notice("Прокладка оптоволокна отменена.")

/datum/action/innate/ai/ranged/cable_laying/IsAvailable(feedback = FALSE)
	return uses > 0 && ..() && owner_AI && !owner_AI.control_disabled && !owner_AI.incapacitated() && owner_AI.in_network_core()

/datum/action/innate/ai/ranged/cable_laying/adjust_uses(amount, silent)
	uses = clamp(uses + amount, 0, max_uses)
	UpdateButtons()

/datum/action/innate/ai/ranged/cable_laying/do_ability(mob/living/user, atom/clicked_on)
	if(!clicked_on || user != owner_AI || !IsAvailable() || !owner_AI.can_see(clicked_on))
		return FALSE
	var/turf/target = get_turf(clicked_on)
	if(!target || !ai_cable_supported_turf(target) || !ai_supported_location(target) || !ai_same_debug_environment(target, owner_AI))
		to_chat(owner, span_warning("Здесь нельзя проложить оптоволокно."))
		return FALSE
	if(!ai_can_place_cable(target, NORTH | SOUTH | EAST | WEST))
		to_chat(owner, span_warning("На этой клетке уже есть кабель или заняты его окончания."))
		return FALSE

	var/obj/structure/ai_ethernet/source
	var/source_direction
	for(var/direction in GLOB.cardinals)
		var/connect_direction = turn(direction, 180)
		for(var/obj/structure/ai_ethernet/candidate as anything in ai_cables_on_tile(get_step(target, direction)))
			if(!(candidate.ports & connect_direction) && !candidate.set_ports(candidate.ports | connect_direction))
				continue
			source = candidate
			source_direction = connect_direction
			break
		if(source)
			break
	if(!source)
		to_chat(owner, span_warning("Новый кабель должен расти от существующего оптоволокна на соседней клетке."))
		return FALSE

	var/obj/structure/ai_ethernet/cable = new(target, NORTH | SOUTH | EAST | WEST, TRUE)
	if(QDELETED(cable))
		to_chat(owner, span_warning("Не удалось создать сегмент оптоволокна."))
		return FALSE

	animate_cable_growth(cable, target, source_direction)
	adjust_uses(-1)
	log_game("[key_name(owner_AI)] laid a fiber optic cable at [AREACOORD(target)].")
	to_chat(owner, span_notice("Сегмент оптоволокна проложен в [get_area_name(target)]."))
	return TRUE

/** Проявляет кабель из соседней линии: спрайт выезжает из источника и подсвечивается. */
/datum/action/innate/ai/ranged/cable_laying/proc/animate_cable_growth(obj/structure/ai_ethernet/cable, turf/target, direction)
	var/dx = (direction & EAST) ? 1 : ((direction & WEST) ? -1 : 0)
	var/dy = (direction & NORTH) ? 1 : ((direction & SOUTH) ? -1 : 0)
	cable.alpha = 0
	cable.pixel_x = -dx * world.icon_size
	cable.pixel_y = -dy * world.icon_size
	animate(cable, alpha = 255, pixel_x = 0, pixel_y = 0, time = 0.5 SECONDS, easing = SINE_EASING | EASE_OUT)
	new /obj/effect/temp_visual/ai_cable_growth(target, cable.icon_state, direction)

/** Светящийся след кабеля, выезжающий из соседней клетки. */
/obj/effect/temp_visual/ai_cable_growth
	name = "растущее оптоволокно"
	icon = 'modular_bluemoon/ai_overhaul/icons/layer_cable.dmi'
	layer = WIRE_LAYER
	plane = FLOOR_PLANE
	randomdir = FALSE
	duration = 6
	alpha = 200
	color = "#a1ebe2"

/obj/effect/temp_visual/ai_cable_growth/Initialize(mapload, state, direction)
	if(state)
		icon_state = state
	switch(direction)
		if(NORTH)
			pixel_y = -world.icon_size
		if(SOUTH)
			pixel_y = world.icon_size
		if(EAST)
			pixel_x = -world.icon_size
		if(WEST)
			pixel_x = world.icon_size
	. = ..()
	set_light(2)
	animate(src, pixel_x = 0, pixel_y = 0, alpha = 0, time = 0.5 SECONDS, easing = SINE_EASING | EASE_OUT)
