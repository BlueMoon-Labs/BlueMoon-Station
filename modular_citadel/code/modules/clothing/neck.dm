/datum/action/item_action/zanderlocket
	name = "Activate the locket"

/obj/item/clothing/neck/undertale
	name = "Sylphaen Heart Locket"
	desc = "Медальон в форме сердца... На лицевой стороне написано имя: «Zander Sylphaen». Что-то в этом ожерелье наполняет вас решимостью."
	icon = 'modular_citadel/icons/obj/clothing/cit_neck.dmi'
	item_state = "undertale"
	icon_state = "undertale"
	mob_overlay_icon = 'modular_citadel/icons/mob/clothing/necks.dmi'
	resistance_flags = FIRE_PROOF
	actions_types = list(/datum/action/item_action/zanderlocket)
	var/toggled = FALSE
	var/obj/effect/heart/heart

/datum/action/item_action/zanderlocket/Trigger()
	new/obj/effect/temp_visual/souldeath(owner.loc, owner)
	playsound(owner, 'sound/misc/souldeath.ogg', 100, FALSE)


/obj/item/clothing/neck/undertale/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/souldeath/neck)
