/obj/item/clothing/glasses/phantomthief
	name = "suspicious paper mask"
	desc = "Дешёвая бумажная маска для лица марки «Синдикат». Они и не поймут, откуда прилетело."
	mob_overlay_icon = 'icons/mob/clothing/mask.dmi'
	icon = 'icons/obj/clothing/masks.dmi'
	icon_state = "ninjaOLD"
	item_state = "ninjaOLD"

/obj/item/clothing/glasses/phantomthief/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/wearertargeting/phantomthief)

/obj/item/clothing/glasses/phantomthief/syndicate
	name = "suspicious plastic mask"
	desc = "Дешевая, громоздкая пластиковая маска для лица марки Syndicate. Вам нужно ворваться, чтобы вырваться."
	var/nextadrenalinepop

/obj/item/clothing/glasses/phantomthief/syndicate/examine(mob/user)
	. = ..()
	if(user.get_item_by_slot(ITEM_SLOT_EYES) == src)
		if(world.time >= nextadrenalinepop)
			. += "<span class='notice'>The built-in adrenaline injector is ready for use.</span>"
		else
			. += "<span class='notice'>[DisplayTimeText(nextadrenalinepop - world.time)] left before the adrenaline injector can be used again."

/obj/item/clothing/glasses/phantomthief/syndicate/proc/injectadrenaline(mob/living/user, was_forced = FALSE)
	if(SEND_SIGNAL(user, COMSIG_COMBAT_MODE_CHECK, COMBAT_MODE_TOGGLED) && world.time >= nextadrenalinepop)
		nextadrenalinepop = world.time + 5 MINUTES
		user.reagents.add_reagent(/datum/reagent/syndicateadrenals, 5)
		user.playsound_local(user, 'sound/misc/adrenalinject.ogg', 100, 0, pressure_affected = FALSE)

/obj/item/clothing/glasses/phantomthief/syndicate/equipped(mob/user, slot)
	. = ..()
	if(!istype(user))
		return
	if(slot != ITEM_SLOT_EYES)
		return
	RegisterSignal(user, COMSIG_LIVING_COMBAT_ENABLED, PROC_REF(injectadrenaline))

/obj/item/clothing/glasses/phantomthief/syndicate/dropped(mob/user)
	. = ..()
	if(!istype(user))
		return
	UnregisterSignal(user, COMSIG_LIVING_COMBAT_ENABLED)
