// Накопленное время измеряется в секундах с учётом редких тиков. Для исправных систем
// счётчик продолжает расти, поэтому первый сбой после долгой работы может наступить сразу.
#define CORRUPTION_MINOR 10
#define CORRUPTION_MAJOR 35
#define CORRUPTION_CRITICAL 65
#define CORRUPTION_CATASTROPHIC 100

/datum/component/synthetic_physiology/proc/on_metabolism(mob/living/carbon/body, delta_time, times_fired)
	SIGNAL_HANDLER
	if(QDELETED(src) || parent != body || QDELETED(body) || body.stat == DEAD)
		return
	elapsed_seconds += delta_time
	var/corruption = body.getToxLoss(TOX_SYSCORRUPT)
	var/interval
	var/severity
	switch(corruption)
		if(0 to CORRUPTION_MINOR)
			return
		if(CORRUPTION_MINOR to CORRUPTION_MAJOR)
			interval = 20
			severity = CORRUPTION_ERROR_MINOR
		if(CORRUPTION_MAJOR to CORRUPTION_CRITICAL)
			interval = 18
			severity = CORRUPTION_ERROR_MAJOR
		if(CORRUPTION_CRITICAL to CORRUPTION_CATASTROPHIC)
			interval = 16
			severity = CORRUPTION_ERROR_CRITICAL
		if(CORRUPTION_CATASTROPHIC to INFINITY)
			interval = 14
			severity = CORRUPTION_ERROR_CATASTROPHIC
	if(!interval || elapsed_seconds < interval)
		return
	elapsed_seconds = 0
	// Каждый новый код ошибки создаёт поверхность maptext. Выводим его только в момент проверки.
	write_exception(body, severity)
	if(QDELETED(src) || parent != body || QDELETED(body) || !prob(corruption))
		return
	var/static/list/minor = list("avoided" = 3, "dropthing" = 1, "movetile" = 1, "shortdeaf" = 1, "flopover" = 1, "nutriloss" = 1, "selfflash" = 1, "harmies" = 1)
	var/static/list/major = minor + list("longdeaf" = 1, "longknockdown" = 1, "shortlimbdisable" = 1, "shortblind" = 1, "shortstun" = 1, "shortmute" = 1, "vomit" = 1, "hallucinate" = 1, "jamcoolanthud" = 1)
	var/static/list/critical = major + list("receporgandamage" = 1, "longlimbdisable" = 1, "blindmutedeaf" = 1, "longstun" = 1, "sleep" = 1, "inducetrauma" = 1, "amplifycorrupt" = 1, "changetemp" = 1)
	var/event = pickweight(corruption >= CORRUPTION_CRITICAL ? critical : (corruption >= CORRUPTION_MAJOR ? major : minor))
	body.log_message("Получен сбой [event], системные повреждения [corruption], степень [severity].", LOG_ATTACK)
	apply_fault(body, event)

#undef CORRUPTION_MINOR
#undef CORRUPTION_MAJOR
#undef CORRUPTION_CRITICAL
#undef CORRUPTION_CATASTROPHIC

/datum/component/synthetic_physiology/proc/report(mob/living/carbon/body, message, size, channel = "ERROR", notice = FALSE)
	if(QDELETED(src) || parent != body || QDELETED(body))
		return
	to_chat(body, notice ? span_notice(message) : span_warning(message))
	SEND_SIGNAL(body, COMSIG_NEURAL_INTERFACE_WRITE_LOG, message, channel, null, size)

/datum/component/synthetic_physiology/proc/apply_fault(mob/living/carbon/body, event)
	var/size = rand(12, 24)
	switch(event)
		if("avoided")
			report(body, "Защита предотвратила сбой. Рекомендуется диагностика.", 12, "SYSTEM", TRUE)
			body.adjustToxLoss(-0.2, toxins_type = TOX_SYSCORRUPT)
		if("dropthing")
			body.drop_all_held_items()
			report(body, "Сбой в цепях управления руками.", size)
		if("movetile")
			if(CHECK_MOBILITY(body, MOBILITY_MOVE) && !ismovable(body.loc))
				step(body, pick(GLOB.cardinals))
				report(body, "Сбой в системе управления движением.", size)
		if("shortdeaf")
			disable_system(body, TRAIT_DEAF, 5 SECONDS)
			to_chat(body, span_hear("<b>ЗЗЗЗТ</b>"))
			SEND_SIGNAL(body, COMSIG_NEURAL_INTERFACE_WRITE_LOG, "ЗЗЗЗТ", "ERROR", null, 20)
		if("flopover")
			body.DefaultCombatKnockdown(1)
			report(body, "Сбой в цепях приводов.", size)
		if("nutriloss")
			body.adjust_nutrition(-50)
			report(body, "Скачок напряжения во внутреннем накопителе.", size)
		if("selfflash")
			if(body.flash_act(override_protection = TRUE))
				body.confused += 4
				report(body, "Перегрузка сенсоров!", size)
		if("harmies")
			body.apply_a_intent(INTENT_HARM)
			report(body, "Подсистема намерений откалибрована.", size, "SYSTEM", TRUE)
		if("longdeaf")
			disable_system(body, TRAIT_DEAF, 20 SECONDS)
			report(body, "Слуховая подсистема отключена.", size, "SYSTEM", TRUE)
		if("longknockdown")
			body.DefaultCombatKnockdown(50)
			report(body, "Серьёзный сбой приводов. Перезагрузка.", size, "SYSTEM")
		if("shortlimbdisable", "longlimbdisable")
			var/paralysis = pick(TRAIT_PARALYSIS_L_ARM, TRAIT_PARALYSIS_R_ARM, TRAIT_PARALYSIS_L_LEG, TRAIT_PARALYSIS_R_LEG)
			if(event == "shortlimbdisable")
				disable_system(body, paralysis, 5 SECONDS)
				to_chat(body, span_warning("Частичный отказ управления конечностями. Перезагрузка."))
			else
				disable_system(body, paralysis, 25 SECONDS)
				report(body, "Критический отказ управления конечностями. Перезагрузка.", size)
		if("shortblind")
			disable_system(body, TRAIT_BLIND, 5 SECONDS)
			report(body, "Зрительные рецепторы отключены. Перезагрузка.", size, "SYSTEM")
		if("shortstun")
			body.Stun(3 SECONDS)
			report(body, "Взаимная блокировка основных систем, код ошибки [rand(101, 999)].", size)
		if("shortmute")
			disable_system(body, TRAIT_MUTE, 5 SECONDS)
			report(body, "Матрица связи отключена для обслуживания.", size, "SYSTEM", TRUE)
		if("vomit")
			report(body, "Удаление загрязнений.", size, "SYSTEM", TRUE)
			body.vomit()
		if("hallucinate")
			body.hallucination += 20
		if("jamcoolanthud")
			body.hud_used?.coolant_display?.jam(10)
		if("receporgandamage")
			body.adjustOrganLoss(ORGAN_SLOT_EARS, rand(10, 20))
			body.adjustOrganLoss(ORGAN_SLOT_EYES, rand(10, 20))
			report(body, "Скачок напряжения в слуховой и зрительной системах!", size)
		if("blindmutedeaf")
			disable_system(body, TRAIT_BLIND, (rand(10, 25)) SECONDS)
			disable_system(body, TRAIT_DEAF, (rand(15, 35)) SECONDS)
			disable_system(body, TRAIT_MUTE, (rand(20, 45)) SECONDS)
			report(body, "Критическая ошибка нескольких систем. Запущено восстановление.", size)
		if("longstun")
			body.Stun(8 SECONDS)
			report(body, "Деление на ноль. Активирована аварийная защита.", size)
		if("sleep")
			addtimer(CALLBACK(src, PROC_REF(power_down)), (rand(6, 10)) SECONDS)
			report(body, "Получена команда отключения с приоритетом 1. Подготовка к выключению.", size)
		if("inducetrauma")
			report(body, "Сильные помехи в основной матрице. Возможны осложнения.", size)
			var/resistance = pick(65;TRAUMA_RESILIENCE_BASIC, 35;TRAUMA_RESILIENCE_SURGERY)
			var/trauma_type = pickweight(list(BRAIN_TRAUMA_MILD = 80, BRAIN_TRAUMA_SEVERE = 10))
			body.gain_trauma_type(trauma_type, resistance)
		if("amplifycorrupt")
			body.adjustToxLoss(5, toxins_type = TOX_SYSCORRUPT)
			report(body, "Сбой защиты! Требуется срочное вмешательство.", size)
		if("changetemp")
			body.adjust_bodytemperature(rand(150, 250))
			report(body, "Критический сбой подачи охлаждающей жидкости в узле [rand(6, 99)]!", size)

// Как и прежде, при наложении сбоев систему возвращает в строй первый срок восстановления.
/datum/component/synthetic_physiology/proc/disable_system(mob/living/carbon/body, trait, duration)
	if(QDELETED(src) || parent != body || QDELETED(body))
		return
	var/previous = fault_timers?[trait]
	if(previous)
		if(timeleft(previous) <= duration)
			return
		deltimer(previous)
	LAZYSET(fault_timers, trait, addtimer(CALLBACK(src, PROC_REF(restore_system), trait), duration, TIMER_STOPPABLE))
	if(trait == TRAIT_BLIND)
		body.become_blind(REF(src))
	else
		ADD_TRAIT(body, trait, REF(src))
		if(trait != TRAIT_MUTE && trait != TRAIT_DEAF)
			body.update_disabled_bodyparts()

/datum/component/synthetic_physiology/proc/restore_system(trait, silent = FALSE)
	var/mob/living/carbon/body = parent
	var/timer = fault_timers?[trait]
	if(!timer)
		return
	if(silent)
		deltimer(timer)
	LAZYREMOVE(fault_timers, trait)
	if(QDELETED(body))
		return
	var/message
	if(trait == TRAIT_BLIND)
		body.cure_blind(REF(src))
		message = "Зрительные рецепторы снова в сети."
	else
		REMOVE_TRAIT(body, trait, REF(src))
		switch(trait)
			if(TRAIT_MUTE)
				message = "Подсистема связи восстановлена."
			if(TRAIT_DEAF)
				message = "Слух восстановлен."
			else
				body.update_disabled_bodyparts()
				message = "Управление конечностями восстановлено."
	if(!silent)
		report(body, message, 12, "SYSTEM", TRUE)

/datum/component/synthetic_physiology/proc/power_down()
	var/mob/living/carbon/body = parent
	if(QDELETED(src) || QDELETED(body))
		return
	report(body, "Подготовка завершена. Выключение.", 12, "SYSTEM", TRUE)
	body.Sleeping(10 SECONDS)

/datum/component/synthetic_physiology/proc/write_exception(mob/living/carbon/body, severity)
	var/size = rand(9, 22)
	var/memory = rand(11111111, 99999999)
	switch(severity)
		if(CORRUPTION_ERROR_MINOR)
			SEND_SIGNAL(body, COMSIG_NEURAL_INTERFACE_WRITE_LOG, "ИСКЛЮЧЕНИЕ: ОШИБКА 0x[memory]", "ERROR", null, 12)
			SEND_SIGNAL(body, COMSIG_NEURAL_INTERFACE_WRITE_DATA, "EXCEPTION", "0x[memory]", 10 SECONDS)
		if(CORRUPTION_ERROR_MAJOR)
			SEND_SIGNAL(body, COMSIG_NEURAL_INTERFACE_WRITE_LOG, "ИС4444@#НИЕ: ОШ@##КА 0x[memory]", "ERROR", null, 12)
			SEND_SIGNAL(body, COMSIG_NEURAL_INTERFACE_WRITE_DATA, "EXCEPTION", "0x[memory]@##@", 5 SECONDS)
		if(CORRUPTION_ERROR_CRITICAL)
			SEND_SIGNAL(body, COMSIG_NEURAL_INTERFACE_WRITE_LOG, "ИС12@#НИЕ: ОШ@##КА 0@##x[memory]@#$ 2 3 @ # #@34#@#", "E@$E@#", "#ff0000", size)
			SEND_SIGNAL(body, COMSIG_NEURAL_INTERFACE_WRITE_DATA, "EXCEPTION", "[rand(1, 9)]x[memory]@##@", 5 SECONDS)
		if(CORRUPTION_ERROR_CATASTROPHIC)
			SEND_SIGNAL(body, COMSIG_NEURAL_INTERFACE_WRITE_LOG, "ИСggg@#НИЕ К#РИ@#ТИЧ#ЕСКОЕ: ОШ@##КА 0@##x[memory]@#$ 2 @##@#CRIT F@#AIL 3 @ # #@34#@@#@#", "E###########SWE@#", "#ff0000", size)
			SEND_SIGNAL(body, COMSIG_NEURAL_INTERFACE_WRITE_DATA, "EXCEPTION", "[rand(1, 9)]x[memory]@##HELP@##@#AHASHHAHAHAHA", 5 SECONDS)
