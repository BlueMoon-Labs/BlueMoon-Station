/datum/surgery/prosthetic_replacement
	name = "Prosthetic replacement"
	steps = list(/datum/surgery_step/incise, /datum/surgery_step/clamp_bleeders, /datum/surgery_step/retract_skin, /datum/surgery_step/replace_limb/add_prosthetic)
	target_mobtypes = list(/mob/living/carbon/human, /mob/living/carbon/monkey)
	possible_locs = list(BODY_ZONE_R_ARM, BODY_ZONE_L_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_HEAD)
	requires_bodypart = FALSE //need a missing limb
	requires_bodypart_type = 0
	icon_state = "surgery_any"
	radial_priority = SURGERY_RADIAL_PRIORITY_HEAL_EMERGENCY

/datum/surgery/prosthetic_replacement/can_start(mob/user, mob/living/carbon/target, obj/item/tool, limb_id)
	if(!iscarbon(target))
		return FALSE
	if(ishuman(target) && isrobotic(target))
		return FALSE
	var/mob/living/carbon/C = target
	if(HAS_TRAIT(C, TRAIT_NAGA_ANATOMY) && (user.zone_selected == BODY_ZONE_L_LEG || user.zone_selected == BODY_ZONE_R_LEG))
		return FALSE
	if(!get_target_bodypart(C, user.zone_selected, limb_id)) //can only start if limb is missing
		return TRUE

/datum/surgery/prosthetic_replacement/robotic
	name = "Prosthetic replacement"
	steps = list(/datum/surgery_step/mechanic_open, /datum/surgery_step/replace_limb/add_prosthetic)
	target_mobtypes = list(/mob/living/carbon/human)
	possible_locs = list(BODY_ZONE_R_ARM, BODY_ZONE_L_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_HEAD)
	requires_bodypart = FALSE
	requires_bodypart_type = 0
	icon_state = "surgery_any"
	radial_priority = SURGERY_RADIAL_PRIORITY_HEAL_EMERGENCY

/datum/surgery/prosthetic_replacement/robotic/can_start(mob/user, mob/living/carbon/target, obj/item/tool, limb_id)
	if(!iscarbon(target) || !ishuman(target) || !isrobotic(target))
		return FALSE
	var/mob/living/carbon/C = target
	if(!get_target_bodypart(C, user.zone_selected, limb_id)) //can only start if limb is missing
		return TRUE
	return FALSE

/datum/surgery_step/replace_limb/add_prosthetic
	name = "Добавить Конечность"
	implements = list(/obj/item/bodypart = 100, /obj/item/organ_storage = 100, /obj/item/chainsaw = 100, /obj/item/melee/synthetic_arm_blade = 100)
	replace_existing = FALSE

// Отрицательное значение означает несовместимость. Штрафы отторжения прежние.
/obj/item/bodypart/proc/graft_rejection(mob/living/carbon/patient)
	if(ismonkey(patient) && (is_robotic_limb() || animal_origin != MONKEY_BODYPART))
		return -1
	if(is_robotic_limb())
		return 0
	if(ishuman(patient))
		if(animal_origin)
			return -1
		if(patient.dna.species.id != species_id)
			return 30
	return 10

/datum/surgery_step/replace_limb/add_prosthetic/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	graft = null
	if(isbodypart(tool) || istype(tool, /obj/item/organ_storage))
		if(!select_graft(tool, target, surgery) || graft.graft_rejection(target) < 0)
			to_chat(user, span_warning("Эту часть тела нельзя установить в выбранное место."))
			return -1
	else
		var/datum/limb_slot/place = target.limb_slots?[surgery.operated_limb_id]
		if(!place?.hand_index)
			to_chat(user, span_warning("[tool] можно установить только вместо руки."))
			return -1
	display_results(user, target, span_notice("Вы готовитесь установить [graft || tool] пациенту [target]."),
		"[user] готовится установить [graft || tool] пациенту [target].", "[user] оперирует [target].")

/datum/surgery_step/replace_limb/add_prosthetic/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(graft)
		if(QDELETED(graft))
			return FALSE
		var/rejection = graft.graft_rejection(target)
		if(rejection < 0 || !..())
			return FALSE
		if(rejection)
			target.adjustToxLoss(rejection)
		return TRUE
	var/is_saw = istype(tool, /obj/item/chainsaw)
	if((!is_saw && !istype(tool, /obj/item/melee/synthetic_arm_blade)) || QDELETED(surgery) || !surgery.has_current_target() || user.get_active_held_item() != tool)
		return FALSE
	var/id = surgery.operated_limb_id
	var/datum/limb_slot/place = target.limb_slots?[id]
	if(!place?.hand_index || target.get_item_for_held_index(place.hand_index))
		return FALSE
	var/obj/item/bodypart/arm = target.newBodyPart(id, FALSE, FALSE)
	if(!arm)
		return FALSE
	arm.is_pseudopart = TRUE
	if(!arm.attach_limb(target, FALSE, id))
		if(!QDELETED(arm) && !arm.owner)
			qdel(arm)
		return FALSE
	var/obj/item/mounted = is_saw ? new /obj/item/mounted_chainsaw(target) : new /obj/item/melee/arm_blade(target, TRUE, TRUE)
	if(QDELETED(tool) || user.get_active_held_item() != tool || !target.put_in_hand(mounted, place.hand_index))
		qdel(mounted)
		if(arm.owner == target)
			arm.drop_limb(TRUE)
		return FALSE
	display_results(user, target, span_notice("Вы закрепляете [tool]."),
		"[user] закрепляет [tool].", "[user] завершает установку.")
	qdel(tool)
	return TRUE

// В паху сохраняется туловище, поэтому наличие хвоста проверяется отдельно от доступа.
/datum/surgery/naga_tail_replacement
	name = "Supporting tail transplantation"
	desc = "Пересадка опорного хвоста через доступ в области паха. У тела с ногами сначала необходимо ампутировать обе ноги."
	icon_state = "surgery_any"
	steps = list(/datum/surgery_step/incise, /datum/surgery_step/clamp_bleeders, /datum/surgery_step/retract_skin, /datum/surgery_step/replace_limb/add_prosthetic/naga_tail, /datum/surgery_step/close/naga_tail_replacement)
	possible_locs = list(BODY_ZONE_PRECISE_GROIN)
	requires_bodypart_type = 0
	radial_priority = SURGERY_RADIAL_PRIORITY_HEAL_EMERGENCY
	special_surgery_traits = list(OPERATION_NEED_FULL_ANESTHETIC)

/datum/surgery/naga_tail_replacement/can_start(mob/user, mob/living/carbon/target, obj/item/tool, limb_id)
	if(!ishuman(target))
		return FALSE
	var/mob/living/carbon/human/human = target
	return human.can_receive_naga_tail() && ..()

/datum/surgery_step/close/naga_tail_replacement/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	. = ..()
	var/obj/item/bodypart/bodypart = surgery.operated_bodypart
	if(bodypart)
		// После разреза и одного зажима остаётся 7 стеков; обычное прижигание снимает 3.
		bodypart.generic_bleedstacks = max(0, bodypart.generic_bleedstacks - 4)
		bodypart.update_part_wound_overlay()
	return TRUE

/datum/surgery_step/replace_limb/add_prosthetic/naga_tail
	name = "Пришить опорный хвост"
	implements = list(/obj/item/bodypart/l_leg/naga_tail = 100)

/datum/surgery_step/replace_limb/add_prosthetic/naga_tail/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/mob/living/carbon/human/human = target
	if(!istype(human) || !human.can_receive_naga_tail())
		return -1
	display_results(user, target, span_notice("Вы начинаете пришивать опорный хвост [target]..."),
		"[user] начинает пришивать опорный хвост [target].",
		"[user] начинает пришивать опорный хвост [target].")

/datum/surgery_step/replace_limb/add_prosthetic/naga_tail/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/mob/living/carbon/human/human = target
	if(!istype(human) || !human.can_receive_naga_tail())
		return FALSE
	var/obj/item/bodypart/l_leg/naga_tail/tail = tool
	if(!istype(tail) || !user.temporarilyRemoveItemFromInventory(tail))
		return FALSE
	if(!tail.attach_limb(target))
		user.put_in_hands(tail)
		return FALSE
	display_results(user, target, span_notice("Вы пришили опорный хвост [target]."),
		"[user] пришивает опорный хвост [target]!",
		"[user] пришивает опорный хвост [target]!")
	log_combat(user, target, "surgically attached supporting tail")
	return TRUE
