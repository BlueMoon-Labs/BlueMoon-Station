/////////////////////////
///MIND CONTROL COLLAR///
/////////////////////////

//Ok, first - it's not mind control. Just forcing someone to do emotes that user added to remote thingy. Just a funny illegal ERP toy.

//Controller stuff
/obj/item/mind_controller
	name = "mind controller"
	desc = "Небольшой пульт для передачи базовых эмоций на ошейник."
	icon = 'modular_splurt/icons/obj/lewd_items/lewd_items.dmi'
	lefthand_file = 'modular_splurt/icons/mob/inhands/lewd_items/lewd_inhand_left.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/lewd_items/lewd_inhand_right.dmi'
	icon_state = "mindcontroller"
	item_state = "mindcontroller"
	var/obj/item/clothing/neck/mind_collar/collar = null
	w_class = WEIGHT_CLASS_SMALL

/obj/item/mind_controller/Initialize(mapload, collar)
    //Store the collar on creation.
	src.collar = collar
	. = ..() //very important to call parent in Initialize

/obj/item/mind_controller/attack_self(mob/user)
	if (collar)
		collar.emoting = stripped_input(user, "Change the emotion pattern")
		collar.emoting_proc()
//Collar stuff
/obj/item/clothing/neck/mind_collar
	name = "mind collar"
	desc = "Плотный воротник. По бокам у него есть странные высокотехнологичные излучатели."
	icon = 'modular_splurt/icons/obj/clothing/lewd_clothes/neck/lewd_neck.dmi'
	mob_overlay_icon = 'modular_splurt/icons/mob/clothing/lewd_clothing/neck/lewd_neck.dmi'
	icon_state = "mindcollar"
	item_state = "mindcollar"
	var/obj/item/mind_controller/remote = null
	pocket_storage_component_path = /datum/component/storage/concrete/pockets/small/collar/mind_collar
	var/emoting = "Shivers"

/obj/item/clothing/neck/mind_collar/Initialize()
	. = ..()
	remote = new /obj/item/mind_controller(src, src)
	remote.forceMove(src)
	AddComponent(/datum/component/latex_lockable, FALSE, list(
		"You can't seem to find the release latch for the collar!",
		"The collar refuses to budge while you tug at it.",
		"Your hands uselessly roam along the strange device.",
	))

/obj/item/clothing/neck/mind_collar/proc/emoting_proc()
	var/mob/living/carbon/human/U = src.loc
	if(istype(U) && src == U.wear_neck)
		U.emote("me", 1,"[emoting]", TRUE)

/obj/item/clothing/neck/mind_collar/Destroy()
	if(remote)
		remote.collar = null
		remote = null
	return ..()
