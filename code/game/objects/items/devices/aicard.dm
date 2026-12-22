/obj/item/aicard
	name = "intelliCard"
	desc = "Устройство хранения данных для ИИ. Ожидается получение патента."
	icon = 'icons/obj/aicards.dmi'
	icon_state = "aicard" // aicard-full
	item_state = "electronic"
	lefthand_file = 'icons/mob/inhands/misc/devices_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/devices_righthand.dmi'
	w_class = WEIGHT_CLASS_SMALL
	slot_flags = ITEM_SLOT_BELT
	item_flags = NOBLUDGEON
	var/flush = FALSE
	/// Номер текущего цикла очистки; отмена не позволяет старому циклу продолжиться.
	var/wipe_generation = 0
	var/mob/living/silicon/ai/AI

/obj/item/aicard/aitater
	name = "intelliTater"
	desc = "Стильное обновление (?) карты IntelliCard."
	icon_state = "aitater"

/obj/item/aicard/aispook
	name = "intelliLantern"
	desc = "Удивительное обновление для intelliCard."
	icon_state = "aispook"

/obj/item/aicard/suicide_act(mob/living/user)
	user.visible_message("<span class='suicide'>[user] is trying to upload себя into [src]! That's not going to work out well!</span>")
	return BRUTELOSS

/obj/item/aicard/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if(!proximity || !target)
		return
	if(AI) //AI is on the card, implies user wants to upload it.
		upload_ai(target, user)
	else //No AI on the card, therefore the user wants to download one.
		target.transfer_ai(AI_TRANS_TO_CARD, user, null, src)
		if(AI)
			log_combat(user, AI, "carded", src)
	update_icon() //Whatever happened, update the card's state (icon, name) to match.

/obj/item/aicard/proc/upload_ai(atom/target, mob/user)
	var/mob/living/silicon/ai/occupant = AI
	if(QDELETED(target) || QDELETED(occupant) || occupant.loc != src || flush)
		return FALSE
	target.transfer_ai(AI_TRANS_FROM_CARD, user, occupant, src)
	if(AI == occupant || occupant.loc == src)
		return FALSE
	log_combat(user, occupant, "uploaded", src)
	update_icon()
	return TRUE

/obj/item/aicard/proc/capture_ai(mob/living/silicon/ai/target, mob/user)
	if(QDELETED(target) || AI || flush)
		return FALSE
	target.transfer_ai(AI_TRANS_TO_CARD, user, null, src)
	if(AI != target || target.loc != src)
		return FALSE
	log_combat(user, target, "carded", src)
	update_icon()
	return TRUE

/obj/item/aicard/update_icon()
	cut_overlays()
	if(AI)
		name = "[initial(name)] - [AI.name]"
		if(AI.stat == DEAD)
			icon_state = "[initial(icon_state)]-404"
		else
			icon_state = "[initial(icon_state)]-full"
		if(!AI.control_disabled)
			add_overlay("[initial(icon_state)]-on")
		AI.cancel_camera()
	else
		name = initial(name)
		icon_state = initial(icon_state)

/obj/item/aicard/ui_state(mob/user)
	return GLOB.hands_state

/obj/item/aicard/ui_interact(mob/user, datum/tgui/ui)
	ui = SStgui.try_update_ui(user, src, ui)
	if(!ui)
		ui = new(user, src, "Intellicard", name)
		ui.open()

/obj/item/aicard/ui_data()
	var/list/data = list("AI_present" = !QDELETED(AI) && AI.loc == src)
	if(AI)
		data["name"] = AI.name
		data["laws"] = AI.laws.get_law_list(include_zeroth = TRUE, render_html = FALSE)
		data["health"] = (AI.health + 100) / 2
		data["wireless"] = !AI.control_disabled //todo disabled->enabled
		data["radio"] = AI.radio_enabled
		data["isDead"] = AI.stat == DEAD
		data["isBraindead"] = AI.client ? FALSE : TRUE
	data["wiping"] = flush
	return data


/obj/item/aicard/ui_act(action, list/params, datum/tgui/ui, datum/ui_state/state)
	if(..())
		return TRUE
	var/mob/living/silicon/ai/target = AI
	if(QDELETED(target) || target.loc != src)
		return FALSE
	switch(action)
		if("wipe")
			if(flush)
				flush = FALSE
				wipe_generation++
			else
				if(target.stat == DEAD)
					return FALSE
				var/mob/user = ui.user
				var/confirmation = tgui_alert(user, "Очистка повредит нейроструктуру и приведёт к гибели [target.name]. Остановка не восстановит нанесённый ущерб. Начать?", name, list("Да", "Нет"))
				if(confirmation != "Да" || QDELETED(ui) || ui.user != user || ui.status != UI_INTERACTIVE || !can_start_wipe(user, target))
					return FALSE
				flush = TRUE
				wipe_generation++
				wipe_ai(target, wipe_generation)
			. = TRUE
		if("wireless")
			AI.set_control_disabled(!AI.control_disabled)
			to_chat(AI, "<span class='warning'>[src]'s wireless port has been [AI.control_disabled ? "disabled" : "enabled"]!</span>")
			. = TRUE
		if("radio")
			AI.radio_enabled = !AI.radio_enabled
			to_chat(AI, "<span class='warning'>Your Subspace Transceiver has been [AI.radio_enabled ? "enabled" : "disabled"]!</span>")
			. = TRUE
	update_icon()

/obj/item/aicard/proc/can_start_wipe(mob/user, mob/living/silicon/ai/target)
	return !QDELETED(src) && !QDELETED(user) && !QDELETED(target) && AI == target && target.loc == src && target.stat != DEAD && !flush && ui_status(user, ui_state(user)) == UI_INTERACTIVE

/obj/item/aicard/proc/wipe_ai(mob/living/silicon/ai/target, generation)
	set waitfor = FALSE
	to_chat(target, span_userdanger("ВАШИ СИСТЕМНЫЕ ФАЙЛЫ УДАЛЯЮТСЯ!"))
	while(!QDELETED(src) && !QDELETED(target) && AI == target && target.loc == src && target.stat != DEAD && flush && wipe_generation == generation)
		target.adjustOxyLoss(5)
		sleep(0.5 SECONDS)
	if(!QDELETED(src) && wipe_generation == generation)
		flush = FALSE
		update_icon()
