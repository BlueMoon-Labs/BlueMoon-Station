/datum/keybinding/human/quick_equip_suitstorage
	hotkey_keys = list("ShiftQ")
	name = "quick_equipsuitstorage"
	full_name = "Быстро: хранилище костюма"
	description = "Положить предмет в хранилище костюма или достать его оттуда"

/datum/keybinding/human/quick_equip_suitstorage/down(client/user)
	var/mob/living/carbon/human/H = user.mob
	H.smart_equip_suitstorage()
	return TRUE

/datum/keybinding/human/quick_equip_lpocket
	hotkey_keys = list("Unbound")
	name = "quick_equip_lpocket"
	full_name = "Быстро: левый карман"
	description = "Положить предмет в левый карман или достать его оттуда"

/datum/keybinding/human/quick_equip_lpocket/down(client/user)
	var/mob/living/carbon/human/H = user.mob
	H.smart_equip_lpocket()
	return TRUE

/datum/keybinding/human/quick_equip_rpocket
	hotkey_keys = list("Unbound")
	name = "quick_equip_rpocket"
	full_name = "Быстро: правый карман"
	description = "Положить предмет в правый карман или достать его оттуда"

/datum/keybinding/human/quick_equip_rpocket/down(client/user)
	var/mob/living/carbon/human/H = user.mob
	H.smart_equip_rpocket()
	return TRUE
