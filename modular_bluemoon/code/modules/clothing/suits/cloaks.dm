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

/// Chameleon clothing gains or loses the menu along with its selected disguise.
/obj/item/clothing/proc/set_cloak_concealment_available(enabled)
	can_conceal = enabled
	var/datum/action/item_action/cloak_concealment/menu = locate() in actions
	if(can_conceal)
		if(!menu)
			menu = new /datum/action/item_action/cloak_concealment(src)
	else
		conceal_back = FALSE
		conceal_tail = FALSE
		conceal_wings = FALSE
		QDEL_NULL(menu)

	var/mob/living/carbon/human/wearer = loc
	if(!istype(wearer) || (wearer.wear_neck != src && wearer.wear_suit != src))
		return
	if(menu && item_action_slot_check(current_equipped_slot, wearer, menu))
		menu.Grant(wearer)
	// update_item() also handles randomisation, without calling update_look().
	wearer.update_inv_back()
	wearer.update_mutant_bodyparts()

/obj/item/clothing/proc/toggle_cloak_concealment(mob/user, part)
	if(!is_concealment_wearer(user) || user.incapacitated())
		return FALSE
	var/mob/living/carbon/human/wearer = user
	switch(part)
		if("back")
			conceal_back = !conceal_back
			wearer.update_inv_back()
			to_chat(wearer, span_notice("Вы [conceal_back ? "прячете снаряжение на спине под плащом" : "открываете снаряжение на спине"]."))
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

/datum/action/item_action/cloak_concealment
	name = "Настроить плащ"
	desc = "Открыть радиальное меню, чтобы скрыть или показать снаряжение на спине, хвост и крылья."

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
	var/mob/user = owner
	var/back_label = "[cloak.conceal_back ? "Показать" : "Спрятать"] снаряжение на спине"
	var/tail_label = "[cloak.conceal_tail ? "Показать" : "Спрятать"] хвост"
	var/wings_label = "[cloak.conceal_wings ? "Показать" : "Спрятать"] крылья"
	var/list/choices = list(
		"[back_label]" = image(icon = cloak.conceal_back ? 'modular_splurt/icons/obj/storage.dmi' : 'icons/obj/storage.dmi', icon_state = cloak.conceal_back ? "backpack_faded" : "backpack"),
		"[tail_label]" = image(icon = 'icons/obj/surgery.dmi', icon_state = "severedtail"),
		"[wings_label]" = image(icon = 'icons/mob/actions/actions_items.dmi', icon_state = "flight"),
	)
	var/list/parts = list("[back_label]" = "back", "[tail_label]" = "tail", "[wings_label]" = "wings")
	var/choice = choose_concealment(user, choices)
	// The cloak may have been removed, transferred or deleted while the menu was open.
	if(!choice || !can_use_menu(user))
		return FALSE
	return cloak.toggle_cloak_concealment(user, parts[choice])

/datum/action/item_action/cloak_concealment/proc/can_use_menu(mob/user)
	return !QDELETED(src) && !QDELETED(target) && owner == user && IsAvailable(TRUE)

/datum/action/item_action/cloak_concealment/proc/choose_concealment(mob/user, list/choices)
	return show_radial_menu(user, target, choices, custom_check = CALLBACK(src, PROC_REF(can_use_menu), user), require_near = TRUE, tooltips = TRUE)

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

