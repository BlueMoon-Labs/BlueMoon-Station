/** Проверяет право пользователя печатать аварийный код на этой консоли связи. */
/obj/machinery/computer/communications/proc/can_issue_ai_control_code(mob/user)
	if(syndicate || !ishuman(user) || user.incapacitated() || !user.Adjacent(src) || !can_interact(user) || !authenticated_as_silicon_or_captain(user) || !has_communication())
		return FALSE
	var/obj/item/held_item = user.get_active_held_item()
	var/obj/item/card/id/card = held_item?.GetID()
	return ACCESS_CAPTAIN in card?.access

/** Обновляет общий аварийный код и печатает его после проверки доступа и задержки. */
/obj/machinery/computer/communications/proc/issue_ai_control_code(mob/user)
	if(!can_issue_ai_control_code(user))
		return FALSE
	GLOB.ai_control_code = num2text(rand(100000, 999999), 6, 10)
	new /obj/item/paper/ai_control_code(drop_location())
	user.log_message("issued a new AI control console emergency access code.", LOG_GAME)
	playsound(src, 'sound/machines/terminal_insert_disc.ogg', 30, FALSE)
	return TRUE
