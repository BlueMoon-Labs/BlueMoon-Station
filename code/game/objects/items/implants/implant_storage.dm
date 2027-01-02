/obj/item/implant/storage
	name = "storage implant"
	desc = "Stores up to two big items in a bluespace pocket."
	icon_state = "storage"
	implant_color = "r"
	var/max_slot_stacking = 4
	var/obj/item/storage/bluespace_pocket/pocket

/obj/item/implant/storage/activate()
	. = ..()
	SEND_SIGNAL(pocket, COMSIG_TRY_STORAGE_SHOW, imp_in, TRUE)

/obj/item/implant/storage/removed(mob/living/source, silent = FALSE, special = 0)
	. = ..()
	if(!. || QDELETED(pocket))
		return
	if(pocket.loc != source)
		pocket = null
	else if(special)
		pocket.forceMove(src)
	else
		// Компонент хранилища уже выгружает содержимое на пол при удалении.
		QDEL_NULL(pocket)

/obj/item/implant/storage/Destroy()
	if(pocket?.loc == src || pocket?.loc == imp_in)
		QDEL_NULL(pocket)
	pocket = null
	return ..()

/obj/item/implant/storage/merge_into(obj/item/implant/storage/existing)
	if(pocket || QDELETED(existing.pocket) || existing.pocket.loc != existing.imp_in)
		return FALSE
	var/datum/component/storage/storage = existing.pocket.GetComponent(/datum/component/storage)
	if(storage && storage.max_items >= max_slot_stacking)
		return FALSE
	existing.pocket.AddComponent(/datum/component/storage/concrete/implant)
	return TRUE

/obj/item/implant/storage/implant(mob/living/target, mob/user, silent = FALSE, force = FALSE, preserve = FALSE)
	. = ..()
	if(. && !QDELETED(src) && imp_in == target)
		if(!QDELETED(pocket) && pocket.loc == src)
			pocket.forceMove(target)
		else
			pocket = new(target)

/obj/item/storage/bluespace_pocket
	name = "internal bluespace pocket"
	icon_state = "pillbox"
	w_class = WEIGHT_CLASS_TINY
	desc = "A tiny yet spacious pocket, usually found implanted inside sneaky syndicate agents and nowhere else."
	component_type = /datum/component/storage/concrete/implant
	resistance_flags = INDESTRUCTIBLE //A bomb!

/obj/item/implanter/storage
	name = "Implanter (storage)"
	imp_type = /obj/item/implant/storage
