/datum/surgery/implant_removal
	name = "Implant removal"
	steps = list(/datum/surgery_step/incise, /datum/surgery_step/clamp_bleeders, /datum/surgery_step/retract_skin, /datum/surgery_step/extract_implant, /datum/surgery_step/close)
	target_mobtypes = list(/mob/living/carbon/human, /mob/living/carbon/monkey)
	possible_locs = list(BODY_ZONE_CHEST)
	is_healing = FALSE // BLUEMOON ADD
	icon = 'icons/obj/syringe.dmi'
	icon_state = "implantcase-0"
	radial_priority = SURGERY_RADIAL_PRIORITY_OTHER_FIRST

// Вне стандартного доступа операция доступна только при наличии съёмного модуля.
/datum/surgery/implant_removal/can_operate_at(mob/living/patient, target_zone)
	return ..() || (iscarbon(patient) && target_zone == check_zone(target_zone))

/datum/surgery/implant_removal/can_start(mob/user, mob/living/carbon/patient, obj/item/tool, limb_id)
	if(!..())
		return FALSE
	var/obj/item/bodypart/part = patient.limbs_by_id?[limb_id]
	if(!part)
		part = get_target_bodypart(patient, user.zone_selected)
	if(part?.limb_slot_id == BODY_ZONE_CHEST)
		return TRUE
	for(var/obj/item/implant/implant as anything in patient.implants)
		if(implant.can_extract_from(patient, part))
			return TRUE
	return FALSE

/obj/item/implant/proc/can_extract_from(mob/living/carbon/patient, obj/item/bodypart/part)
	if(!removable || QDELETED(src) || imp_in != patient || QDELETED(part) || part.owner != patient || !(src in patient.implants))
		return FALSE
	if(!limb_mount)
		return part.limb_slot_id == BODY_ZONE_CHEST
	return part.module_at(limb_mount.socket_id) == src

/datum/surgery_step/extract_implant
	name = "Изъять Импланты"
	implements = list(TOOL_HEMOSTAT = 100, TOOL_CROWBAR = 65)
	repeatable = TRUE
	time = 64
	success_sound = 'sound/surgery/hemostat1.ogg'
	var/obj/item/implant/selected_implant
	var/list/selected_anchors

/datum/surgery_step/extract_implant/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	selected_implant = null
	selected_anchors = null
	var/list/implants = list()
	var/list/mounts = list()
	var/list/counts = list()
	for(var/obj/item/implant/implant as anything in target.implants)
		if(implant.can_extract_from(target, surgery.operated_bodypart))
			implants[avoid_assoc_duplicate_keys(implant.name, counts)] = implant
			mounts[implant] = implant.limb_mount?.capture_anchors(target)
	if(!length(implants))
		to_chat(user, span_warning("Здесь нет доступных для извлечения имплантов."))
		return -1
	var/choice = show_radial_menu(user, target, implants, require_near = TRUE, tooltips = TRUE)
	selected_implant = implants[choice]
	if(QDELETED(selected_implant) || QDELETED(surgery) || !surgery_access_valid(user, target, tool, target_zone))
		return -1
	selected_anchors = mounts[selected_implant]
	if(!selection_valid(user, target, target_zone, tool, surgery))
		return -1
	display_results(user, target, span_notice("Вы готовитесь извлечь [selected_implant] у [target]."),
		"[user] готовится извлечь [selected_implant] у [target].", "[user] оперирует [target].")

/datum/surgery_step/extract_implant/selection_valid(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(QDELETED(surgery) || QDELETED(selected_implant) || !selected_implant.can_extract_from(target, surgery.operated_bodypart))
		return FALSE
	if(!selected_anchors)
		return !selected_implant.limb_mount
	return selected_implant.limb_mount?.matches_anchors(target, selected_anchors)

/datum/surgery_step/extract_implant/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(!selection_valid(user, target, target_zone, tool, surgery))
		return FALSE
	selected_implant.removed(target)
	if(!QDELETED(selected_implant) && selected_implant.imp_in)
		return FALSE
	display_results(user, target, span_notice("Вы извлекаете имплант у [target]."),
		"[user] извлекает имплант у [target].", "[user] извлекает что-то у [target].")
	if(QDELETED(selected_implant) || selected_implant.loc)
		return TRUE
	var/obj/item/implantcase/container = locate() in user.held_items
	if(!container)
		container = locate() in get_turf(target)
	if(!container || container.imp)
		qdel(selected_implant)
		return TRUE
	container.imp = selected_implant
	selected_implant.forceMove(container)
	container.update_icon()
	display_results(user, target, span_notice("Вы помещаете [selected_implant] в [container]."),
		"[user] помещает [selected_implant] в [container].", "[user] убирает имплант в [container].")
	return TRUE

/datum/surgery/implant_removal/mechanic
	name = "implant removal"
	requires_bodypart_type = BODYPART_ROBOTIC
	steps = list(
		/datum/surgery_step/mechanic_open,
		/datum/surgery_step/open_hatch,
		/datum/surgery_step/mechanic_unwrench,
		/datum/surgery_step/extract_implant,
		/datum/surgery_step/mechanic_wrench,
		/datum/surgery_step/mechanic_close)
