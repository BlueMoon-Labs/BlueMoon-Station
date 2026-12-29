#define SURGERY_SYNTHTISSUE_DOSE 10
#define SURGERY_SYNTHTISSUE_NECROSIS 80

/datum/surgery/graft_synthtissue
	name = "Graft synthtissue"
	desc = "Хирургическая процедура, по трансплантации синтетической ткани (Synthtissue). Восстанавливает внутренние органы пациента. При чистоте ткани более 80%, способна исцелить даже органы полностью пораженные некрозом."
	target_mobtypes = list(/mob/living/carbon/human, /mob/living/carbon/monkey)
	possible_locs = list(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_GROIN, BODY_ZONE_PRECISE_EYES)
	steps = list(
	/datum/surgery_step/incise,
	/datum/surgery_step/retract_skin,
	/datum/surgery_step/saw,
	/datum/surgery_step/clamp_bleeders,
	/datum/surgery_step/incise,
	/datum/surgery_step/graft_synthtissue,
	/datum/surgery_step/close
	)
	special_surgery_traits = list(OPERATION_NEED_FULL_ANESTHETIC) // BLUEMOON ADD - операция требует, чтобы пациент находился без сознания
	icon = 'icons/mob/human_parts_greyscale.dmi'
	icon_state = "human_chest_m"
	//radial_priority = SURGERY_RADIAL_PRIORITY_HEAL_ADDITIONAL // in end of list

//repair organs
/datum/surgery_step/graft_synthtissue
	name = "Трансплантировать Синтетическую Ткань"
	implements = list(TOOL_HEMOSTAT = 100, TOOL_SCREWDRIVER = 35, /obj/item/pen = 15)
	repeatable = TRUE
	time = 75
	chems_needed = list(/datum/reagent/synthtissue)
	var/obj/item/organ/chosen_organ
	var/health_restored
	var/list/selected_anchors

/datum/surgery_step/graft_synthtissue/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	chosen_organ = null
	selected_anchors = null
	health_restored = 0
	if(target.reagents.get_reagent_amount(/datum/reagent/synthtissue) < SURGERY_SYNTHTISSUE_DOSE)
		to_chat(user, span_notice("Для пересадки нужно не менее [SURGERY_SYNTHTISSUE_DOSE] ед. синтетической ткани."))
		return -1
	var/list/organs = list()
	var/list/counts = list()
	var/list/anchors = list()
	for(var/obj/item/organ/organ as anything in target.getorganszone(target_zone))
		if(!organ.accessible_from_limb(surgery.operated_bodypart, target_zone))
			continue
		organ.on_find(user)
		if(QDELETED(surgery) || QDELETED(target) || QDELETED(user))
			return -1
		if(QDELETED(organ) || organ.owner != target)
			continue
		organs[avoid_assoc_duplicate_keys(organ.ru_name || organ.name, counts)] = organ
		if(organ.limb_mount)
			anchors[organ] = organ.limb_mount.capture_anchors(target)
	if(!length(organs))
		to_chat(user, span_notice("В выбранном месте нет доступных органов."))
		return -1
	var/choice = tgui_input_list(user, "Какой орган выбрать?", "Операция", organs)
	chosen_organ = organs[choice]
	selected_anchors = anchors[chosen_organ]
	if(!surgery_access_valid(user, target, tool, target_zone) || !selection_valid(user, target, target_zone, tool, surgery) || !available_tissue(user, target))
		return -1
	user.visible_message("[user] начинает пересадку синтетической ткани на [chosen_organ].")

/datum/surgery_step/graft_synthtissue/selection_valid(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(QDELETED(surgery) || QDELETED(chosen_organ) || chosen_organ.owner != target || !chosen_organ.accessible_from_limb(surgery.operated_bodypart, target_zone))
		return FALSE
	return (!selected_anchors && !chosen_organ.limb_mount) || chosen_organ.limb_mount?.matches_anchors(target, selected_anchors)

/datum/surgery_step/graft_synthtissue/proc/available_tissue(mob/user, mob/living/carbon/target)
	var/datum/reagent/synthtissue/tissue = target.reagents.get_reagent(/datum/reagent/synthtissue)
	if(QDELETED(tissue) || tissue.volume < SURGERY_SYNTHTISSUE_DOSE)
		to_chat(user, span_notice("Для пересадки нужно не менее [SURGERY_SYNTHTISSUE_DOSE] ед. синтетической ткани."))
		return null
	if((chosen_organ.organ_flags & ORGAN_FAILING) && tissue.data["grown_volume"] < SURGERY_SYNTHTISSUE_NECROSIS)
		to_chat(user, span_notice("Для восстановления отказавшего органа нужна ткань чистотой от [SURGERY_SYNTHTISSUE_NECROSIS]%."))
		return null
	return tissue

/datum/surgery_step/graft_synthtissue/consume_attempt(mob/user, mob/living/carbon/target, obj/item/tool, datum/surgery/surgery)
	if(!selection_valid(user, target, surgery.location, tool, surgery))
		return FALSE
	var/datum/reagent/synthtissue/tissue = available_tissue(user, target)
	if(!tissue)
		return FALSE
	health_restored = 10 + tissue.data["grown_volume"] / 10
	return target.reagents.remove_reagent(/datum/reagent/synthtissue, SURGERY_SYNTHTISSUE_DOSE)

/datum/surgery_step/graft_synthtissue/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(!health_restored || !selection_valid(user, target, target_zone, tool, surgery))
		return FALSE
	user.visible_message("[user] пересаживает синтетическую ткань на [chosen_organ].", span_notice("Вы успешно пересадили [SURGERY_SYNTHTISSUE_DOSE] ед. синтетической ткани на [chosen_organ]."))
	chosen_organ.applyOrganDamage(-health_restored)
	return TRUE

/datum/surgery_step/graft_synthtissue/failure(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	. = ..()
	user.visible_message(span_warning("[user] случайно повреждает [chosen_organ]!"), span_warning("Вы повредили [chosen_organ]! Проверьте запас синтетической ткани перед повторной попыткой."))
	chosen_organ.applyOrganDamage(10)

#undef SURGERY_SYNTHTISSUE_DOSE
#undef SURGERY_SYNTHTISSUE_NECROSIS
