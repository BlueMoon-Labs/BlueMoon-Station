/datum/keybinding/living
	category = CATEGORY_HUMAN
	weight = WEIGHT_MOB

/datum/keybinding/living/can_use(client/user)
	return isliving(user.mob)

/datum/keybinding/living/quick_equip
	hotkey_keys = list("E")
	name = "quick_equip"
	full_name = "Быстрое снаряжение"
	description = "Быстро положить предмет в лучший доступный слот"

/datum/keybinding/living/quick_equip/down(client/user)
	var/mob/living/carbon/human/H = user.mob
	H.quick_equip()
	return TRUE

/datum/keybinding/living/resist
	hotkey_keys = list("B")
	name = "resist"
	full_name = "Сопротивляться"
	description = "Пытается освободиться: вырваться из захвата, отвязаться, выбраться из контейнера, сбить пламя, вытащить застрявший предмет."

/datum/keybinding/living/resist/down(client/user)
	var/mob/living/L = user.mob
	L.resist()
	return TRUE

/datum/keybinding/living/toggle_resting
	hotkey_keys = list("V")
	name = "toggle_resting"
	full_name = "Лечь / встать"
	description = "Переключает, лежите вы намеренно или нет."

/datum/keybinding/living/toggle_resting/can_use(client/user)
	return !isswarmer(user.mob) && ..()

/datum/keybinding/living/toggle_resting/down(client/user)
	var/mob/living/L = user.mob
	L.lay_down()

/datum/keybinding/living/cancel_action
	hotkey_keys = list("Unbound")
	name = "cancel_action"
	full_name = "Отменить действие"
	description = "Отменяет текущее взаимодействие (последнее ожидание)."

/// Technically you shouldn't be doing any actions if you were sleeping either but...
/datum/keybinding/living/can_use(client/user)
	. = ..()
	var/mob/living/mob = user.mob
	return . && (mob.stat == CONSCIOUS)

/datum/keybinding/living/cancel_action/down(client/user)
	var/mob/M = user.mob
	if(length(M.do_afters))
		var/atom/target = M.do_afters[M.do_afters.len]
		to_chat(M, "<span class='notice'>You stop interacting with \the [target].</span>")
		LAZYREMOVE(M.do_afters, target)
	else
		to_chat(M, "<span class='notice'>There's nothing that you can cancel right now.</span>")
	return TRUE

/datum/keybinding/living/jump
	hotkey_keys = list("Space")
	name = "Jump"
	full_name = "Прыжок"
	description = "Прыжок на месте. С зажатой клавишей движения - прыжок с разбега на две клетки, через дыру в полу или стол."
	keybind_signal = COMSIG_KB_LIVING_JUMP

/datum/keybinding/living/jump/down(client/user)
	var/mob/living/L = user.mob
	if(L.resting || L.buckled)
		return FALSE
	L.emote("jump")
	SEND_SIGNAL(L, COMSIG_KB_LIVING_JUMP, keybindings_calculate_movement_dir(user.keys_held, user.movement_keys))
	return TRUE
