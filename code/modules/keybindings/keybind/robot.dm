/datum/keybinding/robot
	category = CATEGORY_ROBOT
	weight = WEIGHT_ROBOT

/datum/keybinding/robot/can_use(client/user)
	return iscyborg(user.mob)

/datum/keybinding/robot/moduleone
	hotkey_keys = list("1")
	name = "module_one"
	full_name = "Переключить модуль 1"
	description = "Активирует или деактивирует модуль в первом слоте"

/datum/keybinding/robot/moduleone/down(client/user)
	var/mob/living/silicon/robot/R = user.mob
	R.toggle_module(1)
	return TRUE

/datum/keybinding/robot/moduletwo
	hotkey_keys = list("2")
	name = "module_two"
	full_name = "Переключить модуль 2"
	description = "Активирует или деактивирует модуль во втором слоте"

/datum/keybinding/robot/moduletwo/down(client/user)
	var/mob/living/silicon/robot/R = user.mob
	R.toggle_module(2)
	return TRUE

/datum/keybinding/robot/modulethree
	hotkey_keys = list("3")
	name = "module_three"
	full_name = "Переключить модуль 3"
	description = "Активирует или деактивирует модуль в третьем слоте"

/datum/keybinding/robot/modulethree/down(client/user)
	var/mob/living/silicon/robot/R = user.mob
	R.toggle_module(3)
	return TRUE

/datum/keybinding/robot/intent_cycle
	hotkey_keys = list("4")
	name = "cycle_intent"
	full_name = "Сменить интент (помощь/вред)"
	description = "Переключает интент между «помощь» и «вред»"

/datum/keybinding/robot/intent_cycle/down(client/user)
	var/mob/living/silicon/robot/R = user.mob
	R.a_intent_change(INTENT_HOTKEY_LEFT)
	return TRUE

/datum/keybinding/robot/unequip_module
	hotkey_keys = list("Q")
	name = "unequip_module"
	full_name = "Снять активный модуль"
	description = "Снимает активный модуль или высвобождает содержимое захвата"

/datum/keybinding/robot/unequip_module/down(client/user)
	var/mob/living/silicon/robot/R = user.mob
	R.uneq_active()
	return TRUE
