/obj/item/clothing
	/// Explicitly enabled for cloaks and capes, regardless of their equipment slot.
	var/can_conceal = FALSE
	/// These settings belong to the cloak and only affect its wearer.
	var/conceal_tail = FALSE
	var/conceal_wings = FALSE

/obj/item/clothing/neck/cloak
	can_conceal = TRUE

/obj/item/clothing/suit/hooded/cloak
	can_conceal = TRUE

/obj/item/clothing/suit/hooded/teshari
	can_conceal = TRUE

/obj/item/clothing/suit/armor/hos/trenchcoat/cloak
	can_conceal = TRUE

/obj/item/clothing/suit/toggle/owlwings
	can_conceal = TRUE

/obj/item/clothing/suit/poncho
	can_conceal = TRUE

/obj/item/clothing/suit/toggle/warm_poncho
	can_conceal = TRUE

/obj/item/clothing/suit/bm/sergal_leather_cape
	can_conceal = TRUE

/obj/item/clothing/suit/bm/sergal_red_cape
	can_conceal = TRUE

/obj/item/clothing/suit/commjacket
	can_conceal = TRUE

/obj/item/clothing/suit/donator/bm/agentcape
	can_conceal = TRUE

/obj/item/clothing/suit/donator/bm/lightning_holocloak
	can_conceal = TRUE

/obj/item/clothing/proc/is_concealment_wearer(mob/user)
	if(!can_conceal || !ishuman(user))
		return FALSE
	var/mob/living/carbon/human/wearer = user
	return wearer.wear_neck == src || wearer.wear_suit == src

/// Chameleon clothing gains or loses concealment along with its selected disguise.
/obj/item/clothing/proc/set_cloak_concealment_available(enabled)
	can_conceal = enabled
	if(!can_conceal)
		conceal_tail = FALSE
		conceal_wings = FALSE

	var/mob/living/carbon/human/wearer = loc
	if(!istype(wearer) || (wearer.wear_neck != src && wearer.wear_suit != src))
		return
	// update_item() also handles randomisation, without calling update_look().
	wearer.update_mutant_bodyparts()

/obj/item/clothing/proc/toggle_cloak_concealment(mob/user, part)
	if(!is_concealment_wearer(user) || user.incapacitated())
		return FALSE
	var/mob/living/carbon/human/wearer = user
	switch(part)
		if("tail")
			conceal_tail = !conceal_tail
			wearer.update_mutant_bodyparts()
			to_chat(wearer, span_notice("Вы [conceal_tail ? "прячете хвост под плащом" : "выпускаете хвост из-под плаща"]."))
		if("wings")
			conceal_wings = !conceal_wings
			wearer.update_mutant_bodyparts()
			to_chat(wearer, span_notice("Вы [conceal_wings ? "прячете крылья и отростки на спине под плащом" : "открываете крылья и отростки на спине"]."))
		else
			return FALSE
	return TRUE

/// Keep animated variants and the spines accompanying a tail concealed too.
/obj/item/clothing/proc/conceals_mutant_part(mutant_part)
	if(!can_conceal)
		return FALSE
	switch(mutant_part)
		if("tail_lizard", "waggingtail_lizard", "mam_tail", "mam_waggingtail", "xenotail", "spines", "waggingspines")
			return conceal_tail
		if("wings", "wingsopen", "deco_wings", "insect_wings", "xenodorsal")
			return conceal_wings
	return FALSE

/mob/living/carbon/human/verb/toggle_cloak_tail()
	set name = "Скрыть/показать хвост"
	set category = "IC.Person"
	set desc = "Спрятать хвост и его шипы под надетым плащом или выпустить их наружу."
	return toggle_worn_cloak_part("tail")

/mob/living/carbon/human/verb/toggle_cloak_wings()
	set name = "Скрыть/показать крылья"
	set category = "IC.Person"
	set desc = "Спрятать крылья и спинные отростки под надетым плащом или показать их."
	return toggle_worn_cloak_part("wings")

/// One character verb controls both worn cloaks, including mixed concealment states.
/mob/living/carbon/human/proc/toggle_worn_cloak_part(part)
	if(incapacitated() || restrained() || !(part in list("tail", "wings")))
		return FALSE
	var/list/cloaks = list()
	var/was_concealed = FALSE
	for(var/obj/item/clothing/cloak in list(wear_neck, wear_suit))
		if(!cloak.is_concealment_wearer(src))
			continue
		cloaks += cloak
		was_concealed = was_concealed || (part == "tail" ? cloak.conceal_tail : cloak.conceal_wings)
	if(!length(cloaks))
		to_chat(src, span_warning("Чтобы спрятать хвост или крылья, нужно надеть плащ."))
		return FALSE
	for(var/obj/item/clothing/cloak as anything in cloaks)
		var/is_concealed = part == "tail" ? cloak.conceal_tail : cloak.conceal_wings
		if(is_concealed == was_concealed)
			cloak.toggle_cloak_concealment(src, part)
	return TRUE

/obj/item/clothing/neck/cloak/chronos
	name = "new mecca cape"
	desc = "A cloak that smells of the blood of cromags, soldiers from New Mecca, as well as whores from the limousine."
	icon = 'modular_bluemoon/icons/obj/clothing/cloaks.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/neck.dmi'
	icon_state = "torch_cape"
	item_state = "torch_cape"
	flags_inv = HIDEMASK|HIDEEARS|HIDEFACIALHAIR


/obj/item/clothing/neck/cloak/oversize
	name = "Oversized checkered shirt"
	desc = " A simple, sturdy oversized shirt from an unknown brand with a patch on the chest pocket that reads: Letting my heart speak"
	icon = 'modular_bluemoon/icons/obj/clothing/cloaks.dmi'
	mob_overlay_icon = 'modular_bluemoon/icons/mob/clothing/neck.dmi'
	icon_state = "oversize"
	item_state = "oversize"
	flags_inv = HIDEEARS

