/datum/keybinding/carbon/showoff
	hotkey_keys = list("ShiftG")
	name = "showoff"
	full_name = "Показать предмет в руке"
	description = "Показывает предмет в руке — рядом стоящие могут осмотреть его, \
	если в руке ничего нет, вы показываете руку."
	category = CATEGORY_CARBON

/datum/keybinding/carbon/showoff/down(client/user)
	var/mob/living/carbon/L = user.mob
	L.showoff()
	return TRUE
