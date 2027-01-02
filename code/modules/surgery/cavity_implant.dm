/datum/surgery/cavity_implant
	name = "Имплантировать Предмет в Тело"
	steps = list(/datum/surgery_step/incise, /datum/surgery_step/clamp_bleeders, /datum/surgery_step/retract_skin, /datum/surgery_step/incise, /datum/surgery_step/handle_cavity, /datum/surgery_step/close)
	target_mobtypes = list(/mob/living/carbon/human, /mob/living/carbon/monkey)
	possible_locs = list(BODY_ZONE_CHEST)
	is_healing = FALSE // BLUEMOON ADD
	icon_state = "drill"
	radial_priority = SURGERY_RADIAL_PRIORITY_OTHER_SECOND

/datum/surgery/cavity_implant/accepts_bodypart(obj/item/bodypart/part)
	return istype(part, /obj/item/bodypart/chest) && ..()

/datum/surgery_step/handle_cavity
	name = "Имплантировать Предмет"
	accept_hand = 1
	accept_any_item = 1
	implements = list(/obj/item = 100)
	repeatable = TRUE
	time = 32
	preop_sound = 'sound/surgery/organ1.ogg'
	success_sound = 'sound/surgery/organ2.ogg'
	var/datum/weakref/selected_item

/datum/surgery_step/handle_cavity/tool_check(mob/user, obj/item/tool)
	return !istype(tool, /obj/item/cautery) && !istype(tool, /obj/item/gun/energy/laser) && !tool.get_temperature()

/datum/surgery_step/handle_cavity/selection_valid(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(QDELETED(surgery) || surgery.target != target || !surgery.has_current_target())
		return FALSE
	var/obj/item/bodypart/chest/chest = surgery.operated_bodypart
	var/obj/item/item = selected_item?.resolve()
	if(!istype(chest) || !item || QDELETED(user) || user.get_active_held_item() != tool)
		return FALSE
	if(!tool)
		return chest.cavity_item == item && item.loc == target
	return item == tool && item.loc == user && !chest.cavity_item && tool_check(user, tool) \
		&& item.w_class <= WEIGHT_CLASS_NORMAL && !HAS_TRAIT(item, TRAIT_NODROP) && !isorgan(item)

/datum/surgery_step/handle_cavity/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/bodypart/chest/chest = surgery.operated_bodypart
	if(!istype(chest))
		return -1
	var/obj/item/item = tool || chest.cavity_item
	selected_item = item ? WEAKREF(item) : null
	if(!selection_valid(user, target, target_zone, tool, surgery))
		to_chat(user, span_warning(tool ? "Не удаётся поместить [tool] в полость." : "В полости ничего нет."))
		return -1
	if(tool)
		display_results(user, target, span_notice("Вы начинаете помещать [tool] в полость тела [target]."),
			"[user] начинает помещать [tool] в полость тела [target].",
			"[user] начинает помещать [tool.w_class > WEIGHT_CLASS_SMALL ? tool : "что-то"] в полость тела [target].")
	else
		display_results(user, target, span_notice("Вы прощупываете полость тела [target]."),
			"[user] прощупывает полость тела [target].", "[user] что-то ищет в теле [target].")

/datum/surgery_step/handle_cavity/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(!selection_valid(user, target, target_zone, tool, surgery))
		return FALSE
	var/obj/item/bodypart/chest/chest = surgery.operated_bodypart
	var/obj/item/item = selected_item.resolve()
	if(tool)
		if(!user.transferItemToLoc(item, target) || QDELETED(item) || item.loc != target)
			return FALSE
		if(QDELETED(surgery) || !surgery.has_current_target() || !chest.bind_cavity_item(item))
			if(!QDELETED(user) && !(item.item_flags & IN_INVENTORY) && chest.cavity_item != item)
				user.put_in_hands(item, merge_stacks = FALSE)
			return FALSE
		display_results(user, target, span_notice("Вы помещаете [item] в полость тела [target]."),
			"[user] помещает [item] в полость тела [target].",
			"[user] помещает [item.w_class > WEIGHT_CLASS_SMALL ? item : "что-то"] в полость тела [target].")
	else
		user.put_in_hands(item, merge_stacks = FALSE)
		if(QDELETED(item) || chest.cavity_item == item || (!user.is_holding(item) && item.loc != user.drop_location()))
			return FALSE
		display_results(user, target, span_notice("Вы извлекаете [item] из тела [target]."),
			"[user] извлекает [item] из тела [target].",
			"[user] извлекает [item.w_class > WEIGHT_CLASS_SMALL ? item : "что-то"] из тела [target].")
	return TRUE
