/datum/keybinding/carbon
	category = CATEGORY_CARBON
	weight = WEIGHT_MOB

/datum/keybinding/carbon/can_use(client/user)
	return iscarbon(user.mob)

/datum/keybinding/carbon/toggle_throw_mode
	hotkey_keys = list("R", "Southwest") // END
	name = "toggle_throw_mode"
	full_name = "Переключить режим броска"
	description = "Включает или выключает бросание предмета в руке."
	category = CATEGORY_CARBON

/datum/keybinding/carbon/toggle_throw_mode/can_use(client/user)
	return iscarbon(user.mob) || (istype(user.mob, /mob/living/simple_animal) && user.mob:dextrous)

/datum/keybinding/carbon/toggle_throw_mode/down(client/user)
	var/mob/living/carbon/C = user.mob
	if(istype(C))
		C.toggle_throw_mode()
	else if(istype(user.mob, /mob/living/simple_animal))
		var/mob/living/simple_animal/S = user.mob
		S.toggle_throw_mode()
	return TRUE

/datum/keybinding/carbon/select_help_intent
	hotkey_keys = list("1")
	name = "select_help_intent"
	full_name = "Выбрать интент: помощь"
	description = ""
	category = CATEGORY_CARBON

/datum/keybinding/carbon/select_help_intent/can_use(client/user)
	return iscarbon(user.mob) || isswarmer(user.mob) || (istype(user.mob, /mob/living/simple_animal) && user.mob:dextrous)

/datum/keybinding/carbon/select_help_intent/down(client/user)
	user.mob?.a_intent_change(INTENT_HELP)
	return TRUE

/datum/keybinding/carbon/select_disarm_intent
	hotkey_keys = list("2")
	name = "select_disarm_intent"
	full_name = "Выбрать интент: разоружение"
	description = ""
	category = CATEGORY_CARBON

/datum/keybinding/carbon/select_disarm_intent/can_use(client/user)
	return iscarbon(user.mob) || isswarmer(user.mob) || (istype(user.mob, /mob/living/simple_animal) && user.mob:dextrous)

/datum/keybinding/carbon/select_disarm_intent/down(client/user)
	user.mob?.a_intent_change(INTENT_DISARM)
	return TRUE

/datum/keybinding/carbon/select_grab_intent
	hotkey_keys = list("3")
	name = "select_grab_intent"
	full_name = "Выбрать интент: захват"
	description = ""
	category = CATEGORY_CARBON

/datum/keybinding/carbon/select_grab_intent/can_use(client/user)
	return iscarbon(user.mob) || isswarmer(user.mob) || (istype(user.mob, /mob/living/simple_animal) && user.mob:dextrous)

/datum/keybinding/carbon/select_grab_intent/down(client/user)
	user.mob?.a_intent_change(INTENT_GRAB)
	return TRUE

/datum/keybinding/carbon/select_harm_intent
	hotkey_keys = list("4")
	name = "select_harm_intent"
	full_name = "Выбрать интент: вред"
	description = ""
	category = CATEGORY_CARBON

/datum/keybinding/carbon/select_harm_intent/can_use(client/user)
	return iscarbon(user.mob) || isswarmer(user.mob) || (istype(user.mob, /mob/living/simple_animal) && user.mob:dextrous)

/datum/keybinding/carbon/select_harm_intent/down(client/user)
	user.mob?.a_intent_change(INTENT_HARM)
	return TRUE

/datum/keybinding/carbon/give
	hotkey_keys = list("CtrlG")
	name = "Give_Item"
	full_name = "Предложить предмет"
	description = "Предлагает предмет из активной руки; получатель должен принять предложение"

/datum/keybinding/carbon/give/down(client/user)
	var/mob/living/carbon/C = user.mob
	C.give()
	return TRUE
