// До ожидания запоминаем предмет, даже когда хирург держит контейнер.
/datum/surgery_step/replace_limb
	name = "Заменить Конечность"
	implements = list(/obj/item/bodypart = 100, /obj/item/organ_storage = 100)
	time = 32
	changes_limb = TRUE
	var/obj/item/bodypart/graft
	var/replace_existing = TRUE

/datum/surgery_step/replace_limb/proc/select_graft(obj/item/tool, mob/living/carbon/target, datum/surgery/surgery)
	graft = null
	if(istype(tool, /obj/item/organ_storage))
		if(length(tool.contents) != 1 || !isbodypart(tool.contents[1]))
			return FALSE
		graft = tool.contents[1]
	else if(isbodypart(tool))
		graft = tool
	return !QDELETED(graft) && !graft.owner && !istype(graft, /obj/item/bodypart/l_leg/naga_tail) \
		&& graft.compatible_limb_slot(target, surgery.operated_limb_id, replace_existing, replace_existing)

/datum/surgery_step/replace_limb/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(istype(surgery.operated_bodypart, /obj/item/bodypart/l_leg/naga_tail))
		to_chat(user, span_warning("Опорный хвост пересаживают через доступ в области паха."))
		return -1
	if(!select_graft(tool, target, surgery) || (!graft.is_robotic_limb() && !graft.forcereplace))
		to_chat(user, span_warning("Для выбранного места нужен совместимый протез."))
		return -1
	display_results(user, target, span_notice("Вы готовите [graft] к установке [target]."),
		"[user] готовит [graft] к установке [target].", "[user] оперирует [target].")

/datum/surgery_step/replace_limb/selection_valid(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(!graft)
		return !replace_existing && !istype(tool, /obj/item/organ_storage)
	if(QDELETED(graft) || graft.owner || !surgical_item_matches(tool, graft))
		return FALSE
	if(replace_existing ? (!graft.is_robotic_limb() && !graft.forcereplace) : graft.graft_rejection(target) < 0)
		return FALSE
	return graft.compatible_limb_slot(target, surgery.operated_limb_id, replace_existing, replace_existing)

/datum/surgery_step/replace_limb/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(QDELETED(graft) || graft.owner || QDELETED(tool) || QDELETED(surgery) || surgery.target != target || !surgery.has_current_target())
		return FALSE
	if(user.get_active_held_item() != tool || !selection_valid(user, target, target_zone, tool, surgery))
		return FALSE
	if(tool == graft && !user.temporarilyRemoveItemFromInventory(tool))
		return FALSE
	var/slot_id = surgery.operated_limb_id
	if(QDELETED(graft) || graft.loc != (tool == graft ? user : tool) || QDELETED(surgery) || !surgery.has_current_target() || !graft.attach_limb(target, replace_existing, slot_id, replace_existing))
		if(!QDELETED(graft) && !graft.owner && !QDELETED(user) && tool == graft && graft.loc == user)
			user.put_in_hands(graft)
		return FALSE
	display_results(user, target, span_notice("Вы устанавливаете [graft] пациенту [target]."),
		"[user] устанавливает [graft] пациенту [target].", "[user] завершает операцию на [target].")
	if(replace_existing)
		log_combat(user, target, "augmented", addition = "by giving them a new [parse_zone(target_zone)] INTENT: [uppertext(user.a_intent)]")
	return TRUE

/datum/surgery/augmentation
	name = "Augmentation"
	steps = list(/datum/surgery_step/incise, /datum/surgery_step/clamp_bleeders, /datum/surgery_step/retract_skin, /datum/surgery_step/replace_limb)
	target_mobtypes = list(/mob/living/carbon/human)
	possible_locs = list(BODY_ZONE_R_ARM,BODY_ZONE_L_ARM,BODY_ZONE_R_LEG,BODY_ZONE_L_LEG,BODY_ZONE_CHEST,BODY_ZONE_HEAD)
	requires_real_bodypart = TRUE
	special_surgery_traits = list(OPERATION_NEED_FULL_ANESTHETIC) // BLUEMOON ADD - операция требует, чтобы пациент находился без сознания
	is_healing = FALSE // BLUEMOON ADD
	icon_state = "surgery_any"
	radial_priority = SURGERY_RADIAL_PRIORITY_OTHER_THIRD

/datum/surgery/augmentation/can_start(mob/user, mob/living/carbon/target, obj/item/tool, limb_id)
	if(istype(get_target_bodypart(target, user.zone_selected, limb_id), /obj/item/bodypart/l_leg/naga_tail))
		return FALSE
	return ..()

//The augmentation surgery for synthetic limbs
/datum/surgery/augmentation/synth
	requires_bodypart_type = BODYPART_HYBRID
	steps = list(/datum/surgery_step/mechanic_open, /datum/surgery_step/pry_off_plating, /datum/surgery_step/cut_wires, /datum/surgery_step/prepare_electronics, /datum/surgery_step/replace_limb)
