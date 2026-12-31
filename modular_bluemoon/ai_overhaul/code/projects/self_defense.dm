/** Открывает заряжаемую электрическую защиту физических ядер. */
/datum/ai_project/shock_defense
	name = "Электрическая защита"
	description = "Позволяет ударить током людей в радиусе двух клеток от любого вашего ядра ИИ."
	research_cost = 3000
	ram_required = 0
	research_requirements = list(/datum/ai_project/induction_basic)
	can_be_run = FALSE

	category = AI_PROJECT_INDUCTION

	ability_path = /datum/action/innate/ai/shock_defense
	ability_recharge_cost = 2000

/datum/ai_project/shock_defense/finish()
	add_ability(/datum/action/innate/ai/shock_defense)

/** Расходует заряд на электрический импульс у доступных ядер своей сети. */
/datum/action/innate/ai/shock_defense
	name = "Электрическая защита"
	desc = "Удар током по всем в радиусе двух клеток от ваших ядер ИИ."
	button_icon_state = "emergency_lights"
	uses = 2
	max_uses = 2

/datum/action/innate/ai/shock_defense/Activate()
	var/list/shocked_targets = list()
	for(var/obj/machinery/ai/data_core/core as anything in owner_AI.controllable_data_cores())
		core.use_power(core.idle_power_usage)
		var/turf/core_turf = get_turf(core)
		if(!core_turf)
			continue
		for(var/mob/living/target in range(2, core_turf))
			if(target in shocked_targets || target.stat == DEAD)
				continue
			if(target == owner_AI || istype(target.loc, /obj/machinery/ai/data_core))
				continue
			shocked_targets += target
			core.Beam(target, icon_state = "lightning[rand(1, 12)]", time = 5, maxdistance = INFINITY)
			playsound(core, 'sound/magic/lightningbolt.ogg', 50, TRUE)
			target.set_shocked()
			addtimer(CALLBACK(target, TYPE_PROC_REF(/mob/living, reset_shocked)), 10)
			target.electrocute_act(13, core, 1, SHOCK_TESLA)

/datum/action/innate/ai/shock_defense/adjust_uses(amt, silent)
	uses = clamp(uses + amt, 0, max_uses)
	UpdateButtons()

/datum/action/innate/ai/shock_defense/IsAvailable(silent = FALSE)
	. = ..()
	if(!.)
		return FALSE
	if(!uses)
		if(!silent && owner)
			to_chat(owner, span_warning("Электрическая защита не имеет зарядов. Дождитесь перезарядки через нейронную панель."))
		return FALSE
	if(QDELETED(owner_AI) || !length(owner_AI.controllable_data_cores()))
		if(!silent && owner)
			to_chat(owner, span_warning("Электрическая защита недоступна: нет рабочего ядра ИИ своей сети."))
		return FALSE
	return TRUE
