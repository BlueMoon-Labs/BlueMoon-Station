/obj/item/clothing
	/// Explicitly enabled for cloaks and capes, regardless of their equipment slot.
	var/can_conceal = FALSE
	/// These settings belong to the cloak and only affect its wearer.
	var/conceal_back = FALSE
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

/obj/item/clothing/item_action_slot_check(slot, mob/user, datum/action/action)
	if(istype(action, /datum/action/item_action/cloak_concealment))
		return can_conceal && ishuman(user) && (slot == ITEM_SLOT_NECK || slot == ITEM_SLOT_OCLOTHING) && (slot_flags & slot)
	return ..()

/obj/item/clothing/proc/is_concealment_wearer(mob/user)
	if(!can_conceal || !ishuman(user))
		return FALSE
	var/mob/living/carbon/human/wearer = user
	return wearer.wear_neck == src || wearer.wear_suit == src

/obj/item/clothing/proc/toggle_cloak_concealment(mob/user, datum/action/item_action/cloak_concealment/action)
	if(!is_concealment_wearer(user) || user.incapacitated())
		return FALSE
	var/mob/living/carbon/human/wearer = user
	switch(action.type)
		if(/datum/action/item_action/cloak_concealment/back)
			conceal_back = !conceal_back
			wearer.update_inv_back()
			to_chat(wearer, span_notice("Вы [conceal_back ? "прячете снаряжение на спине под плащом" : "открываете снаряжение на спине"]."))
		if(/datum/action/item_action/cloak_concealment/tail)
			conceal_tail = !conceal_tail
			wearer.update_mutant_bodyparts()
			to_chat(wearer, span_notice("Вы [conceal_tail ? "прячете хвост под плащом" : "выпускаете хвост из-под плаща"]."))
		if(/datum/action/item_action/cloak_concealment/wings)
			conceal_wings = !conceal_wings
			wearer.update_mutant_bodyparts()
			to_chat(wearer, span_notice("Вы [conceal_wings ? "прячете крылья и отростки на спине под плащом" : "открываете крылья и отростки на спине"]."))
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

/datum/action/item_action/cloak_concealment/IsAvailable(silent = FALSE)
	if(!..())
		return FALSE
	var/obj/item/clothing/cloak = target
	return istype(cloak) && cloak.is_concealment_wearer(owner)

/datum/action/item_action/cloak_concealment/Trigger(trigger_flags)
	if(!IsAvailable())
		return FALSE
	if(SEND_SIGNAL(src, COMSIG_ACTION_TRIGGER, target, owner) & COMPONENT_ACTION_BLOCK_TRIGGER)
		return FALSE
	// Hooded and toggleable suits use ui_action_click for their own existing actions.
	var/obj/item/clothing/cloak = target
	return cloak.toggle_cloak_concealment(owner, src)

/datum/action/item_action/cloak_concealment/back
	name = "Скрыть/показать снаряжение на спине"
	desc = "Спрятать рюкзак или другое снаряжение на спине под плащом либо показать его."
	icon_icon = 'modular_splurt/icons/obj/storage.dmi'
	button_icon_state = "backpack_faded"

/datum/action/item_action/cloak_concealment/tail
	name = "Скрыть/показать хвост"
	desc = "Спрятать хвост и его шипы под плащом либо выпустить их наружу."
	icon_icon = 'icons/obj/surgery.dmi'
	button_icon_state = "severedtail"

/datum/action/item_action/cloak_concealment/wings
	name = "Скрыть/показать крылья"
	desc = "Спрятать крылья и отростки на спине под плащом либо показать их."
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "flight"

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

