/obj/item/clothing/gloves/cbrn/mopp
	icon = 'modular_bluemoon/icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hands.dmi'
	icon_state = "mopp"
	item_state = "mopp"

/obj/item/clothing/gloves/cbrn/engineer
	icon = 'modular_bluemoon/icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hands.dmi'
	icon_state = "cbrn_engi"
	item_state = "cbrn_engi"

//////////////////////////////////////////////////////////////////////
/obj/item/clothing/gloves/cbrn/medical
	name = "medical CBRN gloves"
	desc = "Химическая, биологическая, радиологическая и ядерная защита. Толстые чёрные перчатки для работы в опасных условиях, по-видимому, покрытые тонким слоем нитрила для лучшего сцепления."
	icon = 'modular_bluemoon/icons/obj/clothing/gloves.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/hands.dmi'
	icon_state = "cbrn_med"
	item_state = "cbrn_med"
	var/carrytrait = TRAIT_QUICK_CARRY

/obj/item/clothing/gloves/cbrn/medical/equipped(mob/user, slot)
	..()
	if(slot == ITEM_SLOT_GLOVES)
		ADD_TRAIT(user, carrytrait, GLOVE_TRAIT)

/obj/item/clothing/gloves/cbrn/medical/dropped(mob/user)
	..()
	REMOVE_TRAIT(user, carrytrait, GLOVE_TRAIT)

// research nod
/datum/design/cbrn/cbrnglovesmed
	name = "Medical CBRN Gloves"
	desc = "Пара медицинских перчаток ХБРЯ."
	id = "cbrn_glovesmed"
	build_type = PROTOLATHE
	materials = list(/datum/material/plastic = 400, /datum/material/uranium = 55, /datum/material/iron = 200)
	build_path = /obj/item/clothing/gloves/cbrn/medical
	category = list("Equipment")
	departmental_flags = DEPARTMENTAL_FLAG_MEDICAL

//////////////////////////////////////////////////////////////////////
