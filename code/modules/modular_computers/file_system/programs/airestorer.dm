/datum/computer_file/program/aidiag
	filename = "aidiag"
	filedesc = "NT FRK"
	category = PROGRAM_CATEGORY_ROBO
	program_icon_state = "generic"
	extended_desc = "Набор для восстановления прошивки, способный реконструировать повреждённые ИИ-системы. Требуется прямое подключение ИИ через слот интелкарты."
	size = 12
	requires_ntnet = FALSE
	usage_flags = PROGRAM_CONSOLE
	transfer_access = ACCESS_HEADS
	available_on_ntnet = TRUE
	tgui_id = "NtosAiRestorer"
	program_icon = "laptop-code"
	/// Variable dictating if we are in the process of restoring the AI in the inserted intellicard
	var/restoring = FALSE
	var/obj/item/computer_hardware/ai_slot/restoring_slot
	var/obj/item/aicard/restoring_card
	var/mob/living/silicon/ai/restoring_ai

/datum/computer_file/program/aidiag/proc/get_ai(cardcheck)

	var/obj/item/computer_hardware/ai_slot/ai_slot

	if(computer)
		ai_slot = computer.all_components[MC_AI]

	if(computer && ai_slot?.check_functionality())
		if(cardcheck == 1)
			return ai_slot
		if(ai_slot.enabled && ai_slot.stored_card?.loc == ai_slot)
			if(cardcheck == 2)
				return ai_slot.stored_card
			if(ai_slot.stored_card.AI)
				return ai_slot.stored_card.AI

	return

/datum/computer_file/program/aidiag/ui_act(action, params)
	. = ..()
	if(.)
		return

	var/mob/living/silicon/ai/A = get_ai()
	var/obj/item/computer_hardware/ai_slot/slot = get_ai(1)
	var/obj/item/aicard/card = get_ai(2)

	switch(action)
		if("PRG_beginReconstruction")
			if(restoring || !slot || slot.locked || !card || card.flush || QDELETED(A) || A.loc != card || (A.health >= 100 && A.stat != DEAD))
				return FALSE
			restoring = TRUE
			restoring_ai = A
			restoring_card = card
			restoring_slot = slot
			slot.locked = TRUE
			A.notify_ghost_cloning("Ваши системные файлы восстанавливаются!", source = computer)
			return TRUE
		if("PRG_eject")
			return slot?.try_eject(usr)

/datum/computer_file/program/aidiag/process_tick()
	. = ..()
	if(!restoring) //Put the check here so we don't check for an ai all the time
		return
	var/mob/living/silicon/ai/A = restoring_ai
	if(QDELETED(A) || QDELETED(restoring_card) || QDELETED(restoring_slot) || get_ai(1) != restoring_slot || get_ai(2) != restoring_card || A.loc != restoring_card || restoring_card.AI != A || restoring_card.flush || !restoring_slot.locked)
		stop_restoring()
		return
	A.adjustOxyLoss(-5, FALSE, FALSE)
	A.adjustFireLoss(-5, FALSE, FALSE)
	A.adjustBruteLoss(-5, FALSE)

	// Please don't forget to update health, otherwise the below if statements will probably always fail.
	A.updatehealth()

	if(A.health >= 0 && A.stat == DEAD)
		if(A.revive(full_heal = FALSE, admin_revive = FALSE, medical_revive = TRUE))
			restoring_card.update_appearance()

	// Finished restoring
	if(A.health >= 100)
		stop_restoring()

	return TRUE


/datum/computer_file/program/aidiag/ui_data(mob/user)
	var/list/data = get_header_data()
	var/mob/living/silicon/ai/AI = get_ai()

	var/obj/item/aicard/aicard = get_ai(2)

	data["ejectable"] = TRUE
	data["card_present"] = !!aicard
	data["AI_present"] = FALSE
	data["error"] = null
	if(!aicard)
		data["error"] = "Вставьте intelliCard."
	else
		if(!AI)
			data["error"] = "На карте нет ИИ."
		else
			var/obj/item/aicard/cardhold = AI.loc
			if(cardhold.flush)
				data["error"] = "Выполняется очистка карты."
			else
				data["AI_present"] = TRUE
				data["name"] = AI.name
				data["restoring"] = restoring
				data["health"] = (AI.health + 100) / 2
				data["isDead"] = AI.stat == DEAD
				data["laws"] = AI.laws.get_law_list(include_zeroth = TRUE, render_html = FALSE)

	return data

/datum/computer_file/program/aidiag/kill_program(forced)
	stop_restoring()
	return ..()

/datum/computer_file/program/aidiag/Destroy()
	stop_restoring()
	return ..()

/datum/computer_file/program/aidiag/proc/stop_restoring()
	if(!QDELETED(restoring_slot) && restoring_slot.stored_card == restoring_card)
		restoring_slot.locked = FALSE
	restoring = FALSE
	restoring_slot = null
	restoring_card = null
	restoring_ai = null
