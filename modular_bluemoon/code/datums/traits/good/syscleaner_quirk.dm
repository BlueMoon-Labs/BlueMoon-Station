/datum/quirk/syscleaner

	name = "Система Бэкапов"
	desc = "ТОЛЬКО ДЛЯ СИНТЕТИКОВ! У вас установлена очень параноидальная система, которая постоянно проверяет целостность прошивки и восстанавливает её из бэкапов при малейших отклонениях. Это позволяет восстанавливать повреждения ПО (aka \"токсины\"), однако процесс увеличивает потребление энергии и мешает эффективной работе систем защиты от ЭМИ."
	gain_text = span_warning("Резервное копирование завершено. Рекомендация: удаление директории furryporn может ускорить процесс примерно на 400%.")
	lose_text = span_notice("Кому нужны бэкапы? Я использую самую стабильную операционную систему в мире...")
	value = 2
	mob_trait = TRAIT_BLUEMOON_SYSCLEANER
	on_spawn_immediate = FALSE // иначе on_spawn из-за потенциального удаления квирка ломается
	processing_quirk = TRUE
	body_effect_trait = TRAIT_ROBOTIC_ORGANISM
	var/syscleaning_in_progress = FALSE
	var/cooldown_until = 0
	var/warned = FALSE // вместо трейта
	var/warn_state = 0 // 0 = норма, 1 = перегрев, 2 = кулдаун

/datum/quirk/syscleaner/on_spawn()
	. = ..()
	if(!isrobotic(quirk_holder))
		to_chat(quirk_holder, span_warning("Все квирки были сброшены, т.к. квирк [src] не подходит виду персонажа."))
		var/list/user_quirks = quirk_holder.roundstart_quirks
		user_quirks -= src
		for(var/datum/quirk/Q as anything in user_quirks)
			qdel(Q)
		qdel(src)

/datum/quirk/syscleaner/proc/stop_cleaning(mob/living/carbon/human/body)
	if(!syscleaning_in_progress)
		return
	syscleaning_in_progress = FALSE
	body.physiology?.remove_modifier(src, "system_cleaning")
	REMOVE_TRAIT(body, TRAIT_SYSCLEANER_IN_PROGRESS, REF(src))

/datum/quirk/syscleaner/on_process()
	. = ..()
	var/mob/living/carbon/human/H = quirk_holder
	if(!istype(H) || !isrobotic(H))
		return

	if(H.bodytemperature > BODYTEMP_HEAT_DAMAGE_LIMIT && !HAS_TRAIT(H, TRAIT_RESISTHEAT))
		cooldown_until = world.time + 1 MINUTES
		if(warn_state != 1)
			if(warn_state == 2)
				to_chat(H, span_warning("ПРЕДУПРЕЖДЕНИЕ: Повторный перегрев до завершения восстановления. Блокировка запуска."))
			else
				to_chat(H, span_warning("ПРЕДУПРЕЖДЕНИЕ: Критический перегрев процессора. Система резервного копирования прошивки аварийно отключена для снижения тепловыделения."))
			warn_state = 1
		stop_cleaning(H)
		return

	if(world.time < cooldown_until)
		if(warn_state != 2)
			warn_state = 2
			to_chat(H, span_warning("УВЕДОМЛЕНИЕ: Температура нормализована, однако система резервного копирования ещё восстанавливается после перегрева. Ожидайте, приблизительное время... Минута."))
		stop_cleaning(H)
		return

	if(warn_state != 0)
		warn_state = 0
		to_chat(H, span_notice("УВЕДОМЛЕНИЕ: Система резервного копирования прошивки возобновляет работу."))

	var/consumed_damage = H.getToxLoss(TOX_SYSCORRUPT)
	if (!consumed_damage)
		stop_cleaning(H)
		return

	if(!syscleaning_in_progress)
		if(!H.physiology?.set_modifier(src, "system_cleaning", list("hunger_mod" = 1.6)))
			return
		syscleaning_in_progress = TRUE
		ADD_TRAIT(H, TRAIT_SYSCLEANER_IN_PROGRESS, REF(src))
		if(!syscleaning_in_progress || H != quirk_holder || QDELETED(H))
			return

	var/heal_multiplier = H.getMaxHealth() / 100
	var/toxheal = -0.6

	if (consumed_damage > 40 * heal_multiplier)
		heal_multiplier *= 0.5
	H.adjustToxLoss(toxheal * heal_multiplier, TRUE, TRUE, TOX_SYSCORRUPT)

/datum/quirk/syscleaner/on_body_loss(mob/living/body)
	if(ishuman(body))
		stop_cleaning(body)
