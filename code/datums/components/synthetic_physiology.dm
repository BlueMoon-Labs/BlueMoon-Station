// Правила шасси действуют, пока есть хотя бы один источник соответствующего трейта.
// Встроенные устройства обслуживают свои события самостоятельно и могут пережить смену вида.
/datum/component/synthetic_physiology
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/static/list/events = list(
		COMSIG_CARBON_SURVIVAL_ITEM = PROC_REF(survival_item),
		COMSIG_CARBON_POST_METABOLISM = PROC_REF(on_metabolism),
		COMSIG_CARBON_POST_PHYSICAL_LIFE = PROC_REF(on_physical_life),
		COMSIG_CARBON_POWER_FED = PROC_REF(on_power_fed),
		COMSIG_CARBON_INHALED_GAS = PROC_REF(on_inhaled_gas),
		COMSIG_CARBON_PHYSIOLOGY_HUD = PROC_REF(on_hud),
		COMSIG_CARBON_ION_STORM = PROC_REF(on_ion_storm),
		COMSIG_CARBON_PRE_ORGAN_EMP = PROC_REF(on_pre_emp),
		COMSIG_CARBON_EMP_EXPOSURE = PROC_REF(on_exposure),
		COMSIG_CARBON_EMP_DISCHARGED = PROC_REF(on_discharge),
		COMSIG_CARBON_RADIATION_SYMPTOMS = PROC_REF(block_radiation_symptoms),
	)
	var/static/list/life_functions = list(
		COMSIG_CARBON_THERMOREGULATION = PROC_REF(thermal_regulation),
		COMSIG_CARBON_HUNGER_RATE = PROC_REF(hunger_rate),
		COMSIG_CARBON_CRITICAL_DECLINE = PROC_REF(lose_circulation),
		COMSIG_CARBON_BLOOD_RECOVERY = PROC_REF(circulate_coolant),
		COMSIG_CARBON_CIRCULATORY_FAILURE = PROC_REF(lose_circulation),
		COMSIG_CARBON_BRAIN_SYMPTOM = PROC_REF(malfunction),
		COMSIG_CARBON_INTOXICATION = PROC_REF(process_synthanol),
		COMSIG_CARBON_RADIATION_DAMAGE = PROC_REF(process_radiation),
	)
	var/shield_timer
	var/datum/physiology/shield_owner
	var/elapsed_seconds = 0
	var/list/fault_timers

/datum/component/synthetic_physiology/Initialize()
	if(!iscarbon(parent))
		return COMPONENT_INCOMPATIBLE

/datum/component/synthetic_physiology/RegisterWithParent()
	for(var/event in events)
		RegisterSignal(parent, event, events[event])
	register_life_functions(parent, life_functions, PROC_REF(on_life_function))
	refresh_physiology_hud(parent)

/datum/component/synthetic_physiology/UnregisterFromParent()
	UnregisterSignal(parent, events)
	unregister_life_functions(parent, life_functions)
	refresh_physiology_hud(parent)
	end_shield(TRUE)
	for(var/trait in fault_timers?.Copy())
		restore_system(trait, TRUE)

/datum/component/synthetic_physiology/Destroy(force, silent)
	. = ..()
	shield_owner = null
	fault_timers = null

/datum/component/synthetic_physiology/proc/survival_item(mob/living/carbon/body, purpose, category, default_type, list/choices)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent)
		return
	if(purpose == SURVIVAL_SPACE)
		choices |= /obj/item/device/cooler/charged
	else if(purpose == SURVIVAL_BOX)
		switch(category)
			if(/obj/item/clothing/mask)
				return COMPONENT_SKIP_SURVIVAL_ITEM
			if(/obj/item/tank/internals)
				return COMPONENT_NO_SURVIVAL_DEFAULT
			if(/obj/item/reagent_containers/hypospray/medipen)
				choices |= /obj/item/reagent_containers/hypospray/medipen/ferrocortex

/datum/component/synthetic_physiology/proc/on_life_function(mob/living/carbon/body, delta_time, times_fired, function_signal, datum/life_function/request)
	SIGNAL_HANDLER
	if(!QDELETED(src) && parent == body)
		request.offer(src, life_functions[function_signal], "[type]")

/datum/component/synthetic_physiology/can_perform_life_function(mob/living/carbon/body, function_signal, datum/subject)
	return !QDELETED(src) && parent == body

// Вспомогательный контур получает метаболиты BZ даже при отсутствии потребности в кислороде.
/datum/component/synthetic_physiology/proc/on_inhaled_gas(mob/living/carbon/body, datum/gas_mixture/breath)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent || QDELETED(breath) || !HAS_TRAIT(body, TRAIT_NOBREATH) || !HAS_TRAIT(body, TRAIT_AUXILIARY_LUNGS))
		return
	var/moles = breath.total_moles()
	if(moles <= 0)
		return
	var/partial_pressure = breath.get_moles(GAS_BZ) / moles * breath.return_pressure()
	if(partial_pressure > 1)
		body.reagents.add_reagent(/datum/reagent/bz_metabolites, 5)
	else if(partial_pressure > 0.1)
		body.reagents.add_reagent(/datum/reagent/bz_metabolites, 1)

/datum/component/synthetic_physiology/proc/on_power_fed(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(!QDELETED(src) && body == parent)
		body.satiety += 5

/datum/component/synthetic_physiology/proc/hunger_rate(mob/living/carbon/body)
	return 2 * HUNGER_FACTOR

/datum/component/synthetic_physiology/proc/circulate_coolant(mob/living/carbon/body)
	body.blood_volume = min(BLOOD_VOLUME_NORMAL, body.blood_volume)

/datum/component/synthetic_physiology/proc/lose_circulation(mob/living/carbon/body)
	body.adjustToxLoss(1, toxins_type = TOX_SYSCORRUPT)

/datum/component/synthetic_physiology/proc/malfunction(mob/living/carbon/body)
	if(prob(25))
		body.emote("malf")
	else
		body.say(pick_list_replacements(BRAIN_DAMAGE_FILE, "synth_brain_damage"), forced = "brain damage")

/datum/component/synthetic_physiology/proc/block_radiation_symptoms(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(!QDELETED(src) && body == parent)
		return COMPONENT_BLOCK_RADIATION_SYMPTOMS

/datum/component/synthetic_physiology/proc/process_radiation(mob/living/carbon/body)
	var/threshold = HAS_TRAIT(body, TRAIT_ROBOT_RADSHIELDING) ? RAD_UPGRADED_ROBOT_SAFE : RAD_DEFAULT_ROBOT_SAFE
	if(body.radiation > threshold)
		body.adjustToxLoss(log(body.radiation - threshold) * RAD_TOX_COEFFICIENT, toxins_type = TOX_SYSCORRUPT)

/datum/component/synthetic_physiology/proc/thermal_regulation(mob/living/carbon/body)
	var/static/datum/thermal_regulation/hydraulic/model = new
	return model

/datum/component/synthetic_physiology/proc/on_hud(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(!QDELETED(src) && parent == body)
		return PHYSIOLOGY_HUD_SYNTH_HEALTH | PHYSIOLOGY_HUD_COOLANT | PHYSIOLOGY_HUD_HIDE_THIRST

/datum/component/synthetic_physiology/proc/on_physical_life(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(QDELETED(src) || parent != body || QDELETED(body) || !body.loc)
		return
	var/atom/movable/screen/synth/coolant_counter/display = body.hud_used?.coolant_display
	if(display && !display.invisibility)
		display.update_counter(body)

/datum/component/synthetic_physiology/proc/on_ion_storm(mob/living/carbon/human/body)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent || !HAS_TRAIT(body, TRAIT_BLUEMOON_EMP_VULNERABILITY))
		return
	if((SEND_SIGNAL(body, COMSIG_ATOM_EMP_ACT, 1) & EMP_PROTECT_CONTENTS) || QDELETED(src) || body != parent || QDELETED(body))
		return
	body.visible_message(span_warning("[body] вздрагивает, когда сквозь [body.ru_ego()] корпус проходит электромагнитный импульс."), span_boldwarning("Электромагнитная буря сбивает ваши сенсоры! Системы визуализации сбоят..."))
	write_exception(body, CORRUPTION_ERROR_CRITICAL)
	body.blur_eyes(30)
	body.overlay_fullscreen("ion_storm_static", /atom/movable/screen/fullscreen/tiled/flash/static)
	body.clear_fullscreen("ion_storm_static", 8)
	body.Jitter(15)
	body.Dizzy(10)
	SEND_SIGNAL(body, COMSIG_ADD_MOOD_EVENT, "ion_storm", /datum/mood_event/ion_storm)

#define EMP_SHIELD_DRAIN 5
#define EMP_SHIELD_DURATION (10 SECONDS)

/datum/component/synthetic_physiology/proc/on_pre_emp(mob/living/carbon/body, severity)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent || severity <= 0)
		return
	body.adjustToxLoss(round(log(severity) * 2.5, 0.1), toxins_type = TOX_SYSCORRUPT)
	if(!ishuman(body) || QDELETED(src) || body != parent || shield_timer)
		return
	var/mob/living/carbon/human/human = body
	var/duration = EMP_SHIELD_DURATION
	if(HAS_TRAIT(body, TRAIT_SYSCLEANER_IN_PROGRESS))
		duration /= 2
	if(HAS_TRAIT(body, TRAIT_NANOBOT_REPAIR_IN_PROGRESS))
		duration /= 2
	if(HAS_TRAIT(body, TRAIT_BLUEMOON_EMP_VULNERABILITY))
		duration /= 4
	duration = max(duration, 1 SECONDS)
	// Своя подписка не снимает защиту снаряжения с теми же битами.
	RegisterSignal(body, COMSIG_ATOM_EMP_ACT, PROC_REF(protect_contents))
	shield_owner = human.physiology
	if(shield_owner)
		shield_owner.set_modifier(src, "emp_shield", list("hunger_mod" = EMP_SHIELD_DRAIN))
	shield_timer = addtimer(CALLBACK(src, PROC_REF(end_shield)), duration, TIMER_STOPPABLE)
	to_chat(body, span_boldwarning("Обнаружен ЭМИ. Повышенная защита компонентов включена на [duration / (1 SECONDS)] с."))

/datum/component/synthetic_physiology/proc/protect_contents(mob/living/carbon/body)
	SIGNAL_HANDLER
	if(shield_timer && !QDELETED(src) && parent == body)
		return EMP_PROTECT_CONTENTS

/datum/component/synthetic_physiology/proc/end_shield(silent = FALSE)
	if(!shield_timer)
		return
	deltimer(shield_timer)
	shield_timer = null
	UnregisterSignal(parent, COMSIG_ATOM_EMP_ACT)
	if(!QDELETED(shield_owner))
		shield_owner.remove_modifier(src, "emp_shield")
	shield_owner = null
	if(!silent && !QDELETED(parent))
		to_chat(parent, span_boldwarning("Система повышенной защиты от ЭМИ отключена."))

#undef EMP_SHIELD_DRAIN
#undef EMP_SHIELD_DURATION

/datum/component/synthetic_physiology/proc/on_exposure(mob/living/carbon/human/body, severity, datum/emp_exposure/exposure)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent)
		return
	body.apply_status_effect(/datum/status_effect/robotic_emp, severity / 20)
	body.hud_used?.coolant_display?.jam(round(severity / 20, 1))
	exposure.multiplier *= 0.25
	exposure.stun_per_limb = FALSE
	exposure.overload_message = "Тревога! Перегрузка конечностей."

/datum/component/synthetic_physiology/proc/on_discharge(mob/living/carbon/human/body, severity, datum/emp_exposure/exposure)
	SIGNAL_HANDLER
	if(QDELETED(src) || body != parent)
		return
	body.Stun(4 SECONDS, TRUE, TRUE)
	body.emote("robotic_scream")
	do_sparks(8, TRUE, body)
	body.Jitter(200)
	body.do_jitter_animation(body.jitteriness)
	body.electrocution_animation(40)

/datum/component/synthetic_physiology/proc/process_synthanol(mob/living/carbon/body)
	body.process_intoxication(/datum/mood_event/drunk_synth,
		span_robot("Вы фиксируете лёгкое уменьшение повреждений корпуса под действием жидкости..."),
		span_robot("Вы ощущаете разгон аналитических процессоров..."))
	if(QDELETED(src) || body != parent || QDELETED(body))
		return
	if(body.mind?.assigned_role == "Roboticist" && prob(3))
		to_chat(body, span_robot("Ваши манипуляторы подрагивают, вас переполняют мысли о превосходстве синтетической расы... Нужно построить больше роботов!"))

	if(body.drunkenness >= 41)
		body.Dizzy(5)
		if(prob(5))
			body.emote(
				pick("ping", "beep", "buzz", "buzz2")
			)
		if(prob(10))
			do_fake_sparks(2, TRUE, body)
		if(prob(15))
			body.jitteriness += 3
		if(HAS_TRAIT(body, TRAIT_DRUNK_HEALING))
			if(prob(5))
				to_chat(body, span_robot("Перегрузка системы, вызванная выпитой жидкостью, ещё сильнее ускоряет процессы саморемонта..."))
			body.adjustBruteLoss(-0.3, FALSE)
			body.adjustFireLoss(-0.15, FALSE)

	if(body.drunkenness >= 51)
		if(prob(5))
			to_chat(body, span_warning("Зафиксирована перегрузка сенсоров!"))
			body.blur_eyes(10)
		if(HAS_TRAIT(body, TRAIT_DRUNK_HEALING))
			body.adjustBruteLoss(-0.4, FALSE)
			body.adjustFireLoss(-0.2, FALSE)
		if (prob(25))
			body.slurring += 5
		if(prob(5))
			to_chat(body, span_warning("Вы испускаете сноп искр, теряя заряд!"))
			do_sparks(4, TRUE, body)
			body.adjust_nutrition(-40)

	if(body.drunkenness >= 81)
		if (prob(5))
			to_chat(body, span_warning("Употреблённая жидкость вызывает критические ошибки в вашей системе..."))
		body.adjustToxLoss(1, TRUE, FALSE, TOX_SYSCORRUPT)
		if(prob(5) && !body.stat)
			to_chat(body, span_userdanger("ОШИБ%!№..."))
			body.emote("malf")
			body.drowsyness += 2
			body.Dizzy(10)
			body.AdjustUnconscious(6 SECONDS)

	if(body.drunkenness >= 91)
		if(prob(5))
			var/part_name = body.get_brain_name()
			if(part_name)
				to_chat(body, span_warning("Обнаружены каскадные повреждения. Пострадавшая часть — [html_encode(part_name)]."))
		body.adjustOrganLoss(ORGAN_SLOT_BRAIN, 0.8, 60)
		body.adjustToxLoss(1.2, TRUE, FALSE, TOX_SYSCORRUPT)
		if(prob(20) && !body.stat)
			if(SSshuttle.emergency.mode == SHUTTLE_DOCKED && is_station_level(body.z))
				if(prob(10))
					to_chat(body, span_warning("Ваша система фиксирует прибытие шаттла и переходит в режим овердрайва, чтобы не отключиться от перегрузки синтанолом..."))
			else
				playsound(body, 'modular_splurt/sound/misc/connection_terminated.ogg', 40, FALSE)
				body.emote("me", EMOTE_VISIBLE, "с громким щелчком выключается, падая на пол!")
				to_chat(body, span_userdanger("Обновление операционной системы, пожалуйста, ожи%@#$$!"))
				body.AdjustUnconscious(90 SECONDS)
				SEND_SIGNAL(body, COMSIG_CARBON_SYSTEM_SHUTDOWN)
