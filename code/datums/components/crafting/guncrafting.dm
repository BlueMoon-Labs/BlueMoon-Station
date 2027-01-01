// PARTS //
/obj/item/weaponcrafting
	icon = 'icons/obj/improvised.dmi'

/obj/item/weaponcrafting/receiver
	name = "modular receiver"
	desc = "Прототип модульной ствольной коробки со спусковым механизмом для огнестрельного оружия."
	icon = 'icons/obj/improvised.dmi'
	icon_state = "receiver"

/obj/item/weaponcrafting/stock
	name = "rifle stock"
	desc = "Классический приклад винтовки, служащий рукояткой, грубо вырезанный из дерева."
	custom_materials = list(/datum/material/wood = MINERAL_MATERIAL_AMOUNT * 6)
	icon_state = "riflestock"

/obj/item/weaponcrafting/string
	name = "wound thread"
	desc = "Длинная нить, чем-то напоминающая катушку кабеля."
	icon_state = "durastring"
