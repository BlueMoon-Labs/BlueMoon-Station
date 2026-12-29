/obj/item/implant
	name = "implant"
	icon = 'icons/obj/implants.dmi'
	icon_state = "generic" //Shows up as the action button icon
	actions_types = list(/datum/action/item_action/hands_free/activate)
	var/activated = TRUE //1 for implant types that can be activated, 0 for ones that are "always on" like mindshield implants
	var/mob/living/imp_in = null
	var/implant_color = "b"
	var/allow_multiple = FALSE
	var/removable = TRUE // BLUEMOON add
	var/uses = -1
	var/changing_owner = FALSE
	item_flags = DROPDEL


/obj/item/implant/proc/trigger(emote, mob/living/carbon/source)
	return

/obj/item/implant/proc/on_death(emote, mob/living/carbon/source)
	return

/obj/item/implant/proc/activate()
	SEND_SIGNAL(src, COMSIG_IMPLANT_ACTIVATED)

/obj/item/implant/ui_action_click()
	activate("action_button")

/obj/item/implant/proc/can_be_implanted_in(mob/living/target) // for human-only and other special requirements
	return TRUE

/mob/living/proc/can_be_implanted()
	return TRUE

/mob/living/silicon/can_be_implanted()
	return FALSE

/mob/living/simple_animal/can_be_implanted()
	return healable //Applies to robots and most non-organics, exceptions can override.



// Сигналы сначала согласуют установку. До окончания опроса ни один предмет не поглощается.
/obj/item/implant/proc/implant(mob/living/target, mob/user, silent = FALSE, force = FALSE, preserve = FALSE)
	SHOULD_CALL_PARENT(TRUE)
	if(QDELETED(src) || QDELETED(target) || imp_in || changing_owner)
		return FALSE
	changing_owner = TRUE
	var/datum/limb_mount/plan = limb_mount
	. = try_install_implant(target, user, force, preserve, args, plan, loc)
	if(!QDELETED(src))
		changing_owner = FALSE
		if(plan && !QDELETED(plan))
			plan.installing = FALSE

/obj/item/implant/proc/implant_site_valid(mob/living/target, atom/origin, datum/limb_mount/plan, list/previous)
	if(QDELETED(src) || QDELETED(target) || imp_in || loc != origin || limb_mount != plan || (plan && !plan.matches(target)))
		return FALSE
	if(length(previous) != length(target.implants))
		return FALSE
	for(var/i in 1 to length(previous))
		var/obj/item/implant/existing = previous[i]
		if(QDELETED(existing) || existing != target.implants[i] || existing.imp_in != target)
			return FALSE
	return TRUE

/obj/item/implant/proc/try_install_implant(mob/living/target, mob/user, force, preserve, list/arguments, datum/limb_mount/plan, atom/origin)
	if(plan)
		if(!iscarbon(target) || !plan.approve(target))
			return FALSE
		plan.installing = TRUE
	if(!force && (!target.can_be_implanted() || !can_be_implanted_in(target)))
		return FALSE
	var/list/previous = target.implants?.Copy()
	if(!implant_site_valid(target, origin, plan, previous) || (SEND_SIGNAL(src, COMSIG_IMPLANT_IMPLANTING, arguments) & COMPONENT_STOP_IMPLANTING) || !implant_site_valid(target, origin, plan, previous))
		return FALSE
	var/list/replaced
	var/obj/item/implant/receiver
	var/obj/item/implant/duplicate
	for(var/obj/item/implant/existing as anything in previous)
		var/flags = SEND_SIGNAL(existing, COMSIG_IMPLANT_OTHER, arguments, src)
		if((flags & COMPONENT_STOP_IMPLANTING) || !implant_site_valid(target, origin, plan, previous))
			return FALSE
		if(flags & COMPONENT_DELETE_NEW_IMPLANT)
			if(receiver || (flags & COMPONENT_DELETE_OLD_IMPLANT))
				return FALSE
			receiver = existing
		else if(flags & COMPONENT_DELETE_OLD_IMPLANT)
			LAZYADD(replaced, existing)
		else if(!allow_multiple && conflicts_with(existing))
			duplicate = existing

	// При переносе и монтаже в конкретное гнездо нужен именно этот экземпляр.
	if((preserve || plan) && (receiver || duplicate || length(replaced)))
		return FALSE
	if(receiver || duplicate)
		if(length(replaced))
			return FALSE
		if(receiver)
			SEND_SIGNAL(src, COMSIG_IMPLANT_MERGED, receiver)
		else if(!merge_into(duplicate))
			return FALSE
		if(!QDELETED(src) && !imp_in && loc == origin)
			qdel(src)
		return TRUE

	moveToNullspace()
	if(!implant_site_valid(target, null, plan, previous) || (plan && !plan.connect(target)))
		if(!QDELETED(src) && !imp_in && !loc && !QDELETED(origin))
			forceMove(origin)
		return FALSE
	imp_in = target
	LAZYADD(target.implants, src)
	for(var/obj/item/implant/old as anything in replaced)
		if(!QDELETED(old) && old.imp_in == target)
			SEND_SIGNAL(old, COMSIG_IMPLANT_REPLACED, src)
			if(!QDELETED(old) && old.imp_in == target)
				qdel(old)
		if(QDELETED(src) || QDELETED(target) || imp_in != target)
			return FALSE
	if(activated)
		for(var/datum/action/action as anything in actions)
			action.Grant(target)
	if(ishuman(target))
		var/mob/living/carbon/human/human = target
		human.sec_hud_set_implants()
	SEND_SIGNAL(src, COMSIG_IMPLANT_INSTALLED, arguments)
	if(QDELETED(src) || QDELETED(target) || imp_in != target)
		return FALSE
	if(plan)
		plan.installing = FALSE
		SEND_SIGNAL(target, COMSIG_CARBON_LIMB_MODULE_INSTALLED, src, plan.primary_id, plan.socket_id, plan.paired_id)
		if(QDELETED(src) || QDELETED(target) || imp_in != target || limb_mount != plan || !plan.installed)
			return FALSE
	if(user)
		log_combat(user, target, "implanted", "\a [name]")
	return TRUE

/obj/item/implant/proc/conflicts_with(obj/item/implant/existing)
	return istype(existing, type)

/obj/item/implant/proc/merge_into(obj/item/implant/existing)
	if(existing.uses >= initial(existing.uses) * 2)
		return FALSE
	existing.uses = uses == -1 ? -1 : min(existing.uses + uses, initial(existing.uses) * 2)
	return TRUE

/obj/item/implant/proc/removed(mob/living/source, silent = FALSE, special = 0)
	SHOULD_CALL_PARENT(TRUE)
	if(!source || imp_in != source)
		return FALSE
	var/was_changing = changing_owner
	changing_owner = TRUE
	// До внешних вызовов разрываем обе связи, включая адреса парного модуля.
	imp_in = null
	LAZYREMOVE(source.implants, src)
	if(limb_mount)
		var/datum/limb_mount/previous_mount = limb_mount
		limb_mount = null
		previous_mount.disconnect(source)
		qdel(previous_mount)
	for(var/datum/action/action as anything in actions)
		action.Remove(source)
	if(ishuman(source) && !QDELETED(source))
		var/mob/living/carbon/human/human = source
		human.sec_hud_set_implants()
	SEND_SIGNAL(src, COMSIG_IMPLANT_REMOVING, args)
	changing_owner = was_changing
	return TRUE

/obj/item/implant/Destroy()
	if(imp_in)
		removed(imp_in)
	QDEL_NULL(limb_mount)
	return ..()

// Вызывается после переноса личности и формирования конечностей нового тела.
/mob/living/carbon/proc/transfer_transformation_implants(mob/living/carbon/destination)
	if(QDELETED(destination) || destination == src || !length(implants))
		return
	var/atom/fallback = destination.drop_location() || drop_location()
	// removed() исключает предмет из списка и освобождает его крепление.
	for(var/obj/item/implant/device as anything in implants.Copy())
		if(QDELETED(device) || device.imp_in != src)
			continue
		var/primary_id = device.limb_mount?.primary_id
		var/paired_id = device.limb_mount?.paired_id
		var/socket_id = device.limb_mount?.socket_id
		device.removed(src, TRUE, TRUE)
		if(QDELETED(device) || device.imp_in || device.loc)
			continue
		// При конфликте сохраняем оба экземпляра, включая содержимое и заряды.
		if(!QDELETED(destination))
			if(socket_id)
				var/obj/item/bodypart/part = destination.limbs_by_id?[primary_id]
				var/datum/limb_mount/plan = device.plan_limb_mount(part, socket_id)
				if(plan && plan.paired_id == paired_id)
					device.install_limb_module(plan, null, TRUE)
				if(!QDELETED(plan) && !plan.installed)
					qdel(plan)
			else
				device.implant(destination, null, TRUE, preserve = TRUE)
		// Обработчик отказа может сам переместить или удалить предмет.
		if(!QDELETED(device) && !device.imp_in && !device.loc && !QDELETED(fallback))
			device.forceMove(fallback)

/obj/item/implant/proc/get_data()
	return "No information available about this implant."

/obj/item/implant/dropped(mob/user)
	. = 1
	..()
