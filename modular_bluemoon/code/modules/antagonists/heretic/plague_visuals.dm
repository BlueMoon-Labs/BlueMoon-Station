/// Капюшон Мора прячет маску, поэтому клюв лекаря рисуется поверх шляпы: окуляры и клюв видны из-под полей.
/obj/item/clothing/head/hooded/cult_hoodie/eldritch/worn_overlays(isinhands = FALSE, icon_file, used_state, style_flags = NONE)
	. = ..()
	if(isinhands)
		return
	var/obj/item/clothing/mask/gas/heretic_plague/beak = plague_beak_under_hood()
	if(!beak)
		return
	var/mutable_appearance/beak_overlay = mutable_appearance(beak.mob_overlay_icon, beak.hooded_worn_state)
	beak_overlay.appearance_flags |= RESET_COLOR
	. += beak_overlay

/// Маска Мора на лице того, кто носит этот капюшон поднятым на робе Мора.
/obj/item/clothing/head/hooded/cult_hoodie/eldritch/proc/plague_beak_under_hood()
	var/mob/living/carbon/human/wearer = loc
	if(!ishuman(wearer) || wearer.head != src)
		return null
	var/obj/item/clothing/mask/gas/heretic_plague/beak = wearer.wear_mask
	if(!istype(beak) || beak.mask_adjusted)
		return null
	var/datum/component/suit_hood/link = GetComponent(/datum/component/suit_hood)
	var/obj/item/clothing/suit/hooded/cultrobes/eldritch/robe = link?.suit
	if(!istype(robe) || robe.robe_path != PATH_PLAGUE)
		return null
	return beak

/obj/item/clothing/mask/gas/heretic_plague
	/// Стейт на лице под капюшоном Мора: маска, срезанная по полям шляпы.
	var/hooded_worn_state = "plague_mask_hooded"

/mob/living/carbon/human/wear_mask_update(obj/item/clothing/C, toggle_off = 1)
	. = ..()
	if(head && istype(C, /obj/item/clothing/mask/gas/heretic_plague))
		update_inv_head()
