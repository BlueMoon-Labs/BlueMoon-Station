/datum/keybinding/ai
	category = CATEGORY_ROBOT
	weight = WEIGHT_ROBOT

/datum/keybinding/ai/can_use(client/user)
	return isAI(user.mob)

/datum/keybinding/ai/restore_camera_1
	hotkey_keys = list("1")
	name = "ai_restore_camera_1"
	full_name = "ИИ: вернуть взор к точке 1"
	description = "Возвращает взор ИИ к сохранённой точке 1."

/datum/keybinding/ai/restore_camera_1/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.restore_camera_position(1)

/datum/keybinding/ai/restore_camera_2
	hotkey_keys = list("2")
	name = "ai_restore_camera_2"
	full_name = "ИИ: вернуть взор к точке 2"
	description = "Возвращает взор ИИ к сохранённой точке 2."

/datum/keybinding/ai/restore_camera_2/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.restore_camera_position(2)

/datum/keybinding/ai/restore_camera_3
	hotkey_keys = list("3")
	name = "ai_restore_camera_3"
	full_name = "ИИ: вернуть взор к точке 3"
	description = "Возвращает взор ИИ к сохранённой точке 3."

/datum/keybinding/ai/restore_camera_3/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.restore_camera_position(3)

/datum/keybinding/ai/restore_camera_4
	hotkey_keys = list("4")
	name = "ai_restore_camera_4"
	full_name = "ИИ: вернуть взор к точке 4"
	description = "Возвращает взор ИИ к сохранённой точке 4."

/datum/keybinding/ai/restore_camera_4/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.restore_camera_position(4)

/datum/keybinding/ai/restore_camera_5
	hotkey_keys = list("5")
	name = "ai_restore_camera_5"
	full_name = "ИИ: вернуть взор к точке 5"
	description = "Возвращает взор ИИ к сохранённой точке 5."

/datum/keybinding/ai/restore_camera_5/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.restore_camera_position(5)

/datum/keybinding/ai/restore_camera_6
	hotkey_keys = list("6")
	name = "ai_restore_camera_6"
	full_name = "ИИ: вернуть взор к точке 6"
	description = "Возвращает взор ИИ к сохранённой точке 6."

/datum/keybinding/ai/restore_camera_6/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.restore_camera_position(6)

/datum/keybinding/ai/restore_camera_7
	hotkey_keys = list("7")
	name = "ai_restore_camera_7"
	full_name = "ИИ: вернуть взор к точке 7"
	description = "Возвращает взор ИИ к сохранённой точке 7."

/datum/keybinding/ai/restore_camera_7/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.restore_camera_position(7)

/datum/keybinding/ai/restore_camera_8
	hotkey_keys = list("8")
	name = "ai_restore_camera_8"
	full_name = "ИИ: вернуть взор к точке 8"
	description = "Возвращает взор ИИ к сохранённой точке 8."

/datum/keybinding/ai/restore_camera_8/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.restore_camera_position(8)

/datum/keybinding/ai/restore_camera_9
	hotkey_keys = list("9")
	name = "ai_restore_camera_9"
	full_name = "ИИ: вернуть взор к точке 9"
	description = "Возвращает взор ИИ к сохранённой точке 9."

/datum/keybinding/ai/restore_camera_9/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.restore_camera_position(9)

/datum/keybinding/ai/save_camera_1
	hotkey_keys = list("Ctrl1")
	name = "ai_save_camera_1"
	full_name = "ИИ: сохранить точку 1"
	description = "Сохраняет текущее положение взора ИИ в точке 1."

/datum/keybinding/ai/save_camera_1/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.save_camera_position(1)

/datum/keybinding/ai/save_camera_2
	hotkey_keys = list("Ctrl2")
	name = "ai_save_camera_2"
	full_name = "ИИ: сохранить точку 2"
	description = "Сохраняет текущее положение взора ИИ в точке 2."

/datum/keybinding/ai/save_camera_2/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.save_camera_position(2)

/datum/keybinding/ai/save_camera_3
	hotkey_keys = list("Ctrl3")
	name = "ai_save_camera_3"
	full_name = "ИИ: сохранить точку 3"
	description = "Сохраняет текущее положение взора ИИ в точке 3."

/datum/keybinding/ai/save_camera_3/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.save_camera_position(3)

/datum/keybinding/ai/save_camera_4
	hotkey_keys = list("Ctrl4")
	name = "ai_save_camera_4"
	full_name = "ИИ: сохранить точку 4"
	description = "Сохраняет текущее положение взора ИИ в точке 4."

/datum/keybinding/ai/save_camera_4/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.save_camera_position(4)

/datum/keybinding/ai/save_camera_5
	hotkey_keys = list("Ctrl5")
	name = "ai_save_camera_5"
	full_name = "ИИ: сохранить точку 5"
	description = "Сохраняет текущее положение взора ИИ в точке 5."

/datum/keybinding/ai/save_camera_5/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.save_camera_position(5)

/datum/keybinding/ai/save_camera_6
	hotkey_keys = list("Ctrl6")
	name = "ai_save_camera_6"
	full_name = "ИИ: сохранить точку 6"
	description = "Сохраняет текущее положение взора ИИ в точке 6."

/datum/keybinding/ai/save_camera_6/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.save_camera_position(6)

/datum/keybinding/ai/save_camera_7
	hotkey_keys = list("Ctrl7")
	name = "ai_save_camera_7"
	full_name = "ИИ: сохранить точку 7"
	description = "Сохраняет текущее положение взора ИИ в точке 7."

/datum/keybinding/ai/save_camera_7/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.save_camera_position(7)

/datum/keybinding/ai/save_camera_8
	hotkey_keys = list("Ctrl8")
	name = "ai_save_camera_8"
	full_name = "ИИ: сохранить точку 8"
	description = "Сохраняет текущее положение взора ИИ в точке 8."

/datum/keybinding/ai/save_camera_8/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.save_camera_position(8)

/datum/keybinding/ai/save_camera_9
	hotkey_keys = list("Ctrl9")
	name = "ai_save_camera_9"
	full_name = "ИИ: сохранить точку 9"
	description = "Сохраняет текущее положение взора ИИ в точке 9."

/datum/keybinding/ai/save_camera_9/down(client/user)
	var/mob/living/silicon/ai/AI = user.mob
	return AI.save_camera_position(9)
