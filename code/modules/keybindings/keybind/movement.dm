/datum/keybinding/movement
	category = CATEGORY_MOVEMENT
	weight = WEIGHT_HIGHEST
	special = TRUE

/datum/keybinding/movement/north
	hotkey_keys = list("W", "North")
	name = "North"
	full_name = "Движение: север"
	description = "Двигает персонажа на север"

/datum/keybinding/movement/south
	hotkey_keys = list("S", "South")
	name = "South"
	full_name = "Движение: юг"
	description = "Двигает персонажа на юг"

/datum/keybinding/movement/west
	hotkey_keys = list("A", "West")
	name = "West"
	full_name = "Движение: запад"
	description = "Двигает персонажа на запад"

/datum/keybinding/movement/east
	hotkey_keys = list("D", "East")
	name = "East"
	full_name = "Движение: восток"
	description = "Двигает персонажа на восток"

/datum/keybinding/mob/face_north
	hotkey_keys = list("CtrlW", "CtrlNorth")
	name = "face_north"
	full_name = "Повернуться на север"
	description = ""
	category = CATEGORY_MOVEMENT

/datum/keybinding/mob/face_north/down(client/user)
	var/mob/M = user.mob
	M.northface()
	return TRUE

/datum/keybinding/mob/face_east
	hotkey_keys = list("CtrlD", "CtrlEast")
	name = "face_east"
	full_name = "Повернуться на восток"
	description = ""
	category = CATEGORY_MOVEMENT

/datum/keybinding/mob/face_east/down(client/user)
	var/mob/M = user.mob
	M.eastface()
	return TRUE

/datum/keybinding/mob/face_south
	hotkey_keys = list("CtrlS", "CtrlSouth")
	name = "face_south"
	full_name = "Повернуться на юг"
	description = ""
	category = CATEGORY_MOVEMENT

/datum/keybinding/mob/face_south/down(client/user)
	var/mob/M = user.mob
	M.southface()
	return TRUE

/datum/keybinding/mob/face_west
	hotkey_keys = list("CtrlA", "CtrlWest")
	name = "face_west"
	full_name = "Повернуться на запад"
	description = ""
	category = CATEGORY_MOVEMENT

/datum/keybinding/mob/face_west/down(client/user)
	var/mob/M = user.mob
	M.westface()
	return TRUE

/datum/keybinding/mob/shift_north
	hotkey_keys = list("CtrlShiftW", "CtrlShiftNorth")
	name = "pixel_shift_north"
	full_name = "Пиксельный сдвиг: север"
	description = ""
	category = CATEGORY_MOVEMENT

/datum/keybinding/mob/shift_north/down(client/user)
	var/mob/M = user.mob
	M.northshift()
	return TRUE

/datum/keybinding/mob/shift_east
	hotkey_keys = list("CtrlShiftD", "CtrlShiftEast")
	name = "pixel_shift_east"
	full_name = "Пиксельный сдвиг: восток"
	description = ""
	category = CATEGORY_MOVEMENT

/datum/keybinding/mob/shift_east/down(client/user)
	var/mob/M = user.mob
	M.eastshift()
	return TRUE

/datum/keybinding/mob/shift_south
	hotkey_keys = list("CtrlShiftS", "CtrlShiftSouth")
	name = "pixel_shift_south"
	full_name = "Пиксельный сдвиг: юг"
	description = ""
	category = CATEGORY_MOVEMENT

/datum/keybinding/mob/shift_south/down(client/user)
	var/mob/M = user.mob
	M.southshift()
	return TRUE

/datum/keybinding/mob/shift_west
	hotkey_keys = list("CtrlShiftA", "CtrlShiftWest")
	name = "pixel_shift_west"
	full_name = "Пиксельный сдвиг: запад"
	description = ""
	category = CATEGORY_MOVEMENT

/datum/keybinding/mob/shift_west/down(client/user)
	var/mob/M = user.mob
	M.westshift()
	return TRUE

/datum/keybinding/living/hold_sprint
	hotkey_keys = list()
	classic_keys = list()
	name = "hold_sprint"
	full_name = "Бег (удерживать)"
	description = "Удерживайте, чтобы бежать"
	category = CATEGORY_MOVEMENT

/datum/keybinding/living/hold_sprint/can_use(client/user)
	return ishuman(user.mob) || iscyborg(user.mob)

/datum/keybinding/living/hold_sprint/down(client/user)
	var/mob/living/L = user.mob
	L.sprint_hotkey(TRUE)
	return TRUE

/datum/keybinding/living/hold_sprint/up(client/user)
	var/mob/living/L = user.mob
	L.sprint_hotkey(FALSE)
	return TRUE

/datum/keybinding/living/toggle_sprint
	hotkey_keys = list("Shift")
	classic_keys = list("Shift")
	name = "toggle_sprint"
	full_name = "Бег (переключатель)"
	description = "Нажмите, чтобы включить или выключить бег"
	category = CATEGORY_MOVEMENT

/datum/keybinding/living/toggle_sprint/can_use(client/user)
	return ishuman(user.mob) || iscyborg(user.mob)

/datum/keybinding/living/toggle_sprint/down(client/user)
	var/mob/living/L = user.mob
	L.default_toggle_sprint()
	return TRUE

/datum/keybinding/living/look_vertically
	category = CATEGORY_MOVEMENT
	var/look_direction

/// Без проверки сознания: отпускание клавиши должно доходить и до потерявшего сознание.
/datum/keybinding/living/look_vertically/can_use(client/user)
	return isliving(user.mob)

/datum/keybinding/living/look_vertically/down(client/user)
	var/mob/living/looker = user.mob
	looker.look_vertically(look_direction)
	return TRUE

/datum/keybinding/living/look_vertically/up(client/user)
	var/mob/living/looker = user.mob
	if(looker.looking_vertically == look_direction)
		looker.end_look()
	return TRUE

/datum/keybinding/living/look_vertically/up_level
	hotkey_keys = list("P")
	name = "look_up"
	full_name = "Смотреть вверх (удерживать)"
	description = "Зажмите клавишу и подойдите к проёму, чтобы видеть этаж выше. Отпустите, чтобы вернуть камеру. В боевом режиме стреляйте по цели ЛКМ или ПКМ."
	special = TRUE
	look_direction = UP

/datum/keybinding/living/look_vertically/up_level/down(client/user)
	if(user.held_look_up_key || !length(user.keys_held))
		return TRUE
	// KeyDown добавляет физическую клавишу в конец списка до вызова биндов.
	user.held_look_up_key = user.keys_held[length(user.keys_held)]
	var/mob/living/looker = user.mob
	RegisterSignal(looker, COMSIG_MOVABLE_MOVED, PROC_REF(on_look_up_move))
	RegisterSignal(looker, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(on_look_up_logout))
	looker.look_vertically(UP, silent = TRUE)
	return TRUE

// Можно зажать клавишу заранее или пройти мимо нескольких проёмов, не нажимая её повторно.
/datum/keybinding/living/look_vertically/up_level/proc/on_look_up_move(mob/living/looker, atom/old_loc, movement_dir, forced)
	SIGNAL_HANDLER
	if(!forced && !looker.looking_vertically && looker.client?.eye == looker && old_loc != looker.loc)
		looker.look_vertically(UP, silent = TRUE)

/datum/keybinding/living/look_vertically/up_level/proc/on_look_up_logout(mob/living/looker, client/user)
	SIGNAL_HANDLER
	if(user)
		user.held_look_up_key = null
	UnregisterSignal(looker, list(COMSIG_MOVABLE_MOVED, COMSIG_MOB_CLIENT_LOGOUT))
	if(looker.looking_vertically == UP)
		looker.end_look(reset_view = FALSE)

/datum/keybinding/living/look_vertically/up_level/up(client/user)
	if(!user.held_look_up_key || (user.held_look_up_key in user.keys_held))
		return TRUE
	user.held_look_up_key = null
	UnregisterSignal(user.mob, list(COMSIG_MOVABLE_MOVED, COMSIG_MOB_CLIENT_LOGOUT))
	return ..()

/datum/keybinding/living/look_vertically/down_level
	hotkey_keys = list(";")
	name = "look_down"
	full_name = "Посмотреть вниз"
	description = "Удерживайте у открытого края или перил, чтобы видеть этаж ниже. В боевом режиме стреляйте по цели ЛКМ или ПКМ."
	look_direction = DOWN

/datum/keybinding/mob/toggle_move_intent
	hotkey_keys = list("Alt")
	name = "toggle_move_intent"
	full_name = "Удерживать: бег/шаг"
	description = "Пока клавиша зажата, режим «бег/шаг» меняется на противоположный; после отпускания возвращается"
	category = CATEGORY_MOVEMENT

/datum/keybinding/mob/toggle_move_intent/down(client/user)
	var/mob/M = user.mob
	M.toggle_move_intent()
	return TRUE

/datum/keybinding/mob/toggle_move_intent/up(client/user)
	var/mob/M = user.mob
	M.toggle_move_intent()
	return TRUE

/datum/keybinding/mob/toggle_move_intent_alternative
	hotkey_keys = list("Unbound")
	name = "toggle_move_intent_alt"
	full_name = "Нажать: бег/шаг"
	description = "Переключает «бег/шаг» на противоположный режим и не возвращает обратно"
	category = CATEGORY_MOVEMENT

/datum/keybinding/mob/toggle_move_intent_alternative/down(client/user)
	var/mob/M = user.mob
	M.toggle_move_intent()
	return TRUE
