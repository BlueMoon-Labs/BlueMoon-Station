/datum/keybinding/carbon/showoff
	hotkey_keys = list("ShiftG")
	name = "showoff"
	full_name = "Показать предмет в руке"
	description = "Показывает предмет в руке — рядом стоящие могут осмотреть его, \
	если предмета нет, сообщение о руке видно только вам."
	category = CATEGORY_CARBON

/datum/keybinding/carbon/showoff/down(client/user)
	var/mob/living/carbon/L = user.mob
	L.showoff()
	return TRUE
