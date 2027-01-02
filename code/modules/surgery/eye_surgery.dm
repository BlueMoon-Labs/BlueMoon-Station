/datum/surgery/eye_surgery
	name = "Eye surgery"
	desc = "Хирургическая процедура, направленная на восстановление повреждений или коррекцию глаз пациента."
	steps = list(/datum/surgery_step/incise, /datum/surgery_step/retract_skin, /datum/surgery_step/clamp_bleeders, /datum/surgery_step/fix_eyes, /datum/surgery_step/close)
	target_mobtypes = list(/mob/living/carbon/human, /mob/living/carbon/monkey)
	target_organ_slot = ORGAN_SLOT_EYES
	requires_bodypart_type = BODYPART_ORGANIC
	icon_state = "eyeballs"
	radial_priority = SURGERY_RADIAL_PRIORITY_HEAL_ORGAN

/datum/surgery/eye_surgery/can_start(mob/user, mob/living/carbon/target, obj/item/tool, limb_id)
	. = ..()
	if(!.)
		return .

	var/obj/item/organ/eyes/E = target.getorganslot(ORGAN_SLOT_EYES)
	if(!E)
		return FALSE
	return TRUE

//fix eyes
/datum/surgery_step/fix_eyes
	name = "Исправить Глаза"
	implements = list(TOOL_HEMOSTAT = 100, TOOL_SCREWDRIVER = 45, /obj/item/pen = 25)
	time = 64

/datum/surgery_step/fix_eyes/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	display_results(user, target, "<span class='notice'>You begin to fix [target]'s eyes...</span>",
		"[user] begins to fix [target]'s eyes.",
		"[user] begins to perform surgery on [target]'s eyes.")

/datum/surgery_step/fix_eyes/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/organ/eyes/E = target.getorganslot(ORGAN_SLOT_EYES)
	display_results(user, target, "<span class='notice'>You succeed in fixing [target]'s eyes.</span>",
		"[user] successfully fixes [target]'s eyes!",
		"[user] completes the surgery on [target]'s eyes.")
	target.cure_blind(list(EYE_DAMAGE))
	target.set_blindness(0)
	target.cure_nearsighted(list(EYE_DAMAGE))
	target.set_blurriness(35)	//this will fix itself slowly.
	E.setOrganDamage(0)
	return TRUE

/datum/surgery_step/fix_eyes/failure(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	. = ..()
	damage_nearby_brain(user, target, target_zone)

// Соскользнувший инструмент может задеть только мозг в той же части тела, что и глаза.
/datum/surgery_step/proc/damage_nearby_brain(mob/user, mob/living/carbon/target, target_zone)
	if(!target.has_brain_in_bodypart(target_zone))
		display_results(user, target, span_warning("Инструмент соскальзывает с цели!"),
			span_warning("У [user] соскальзывает инструмент!"),
			span_warning("У [user] соскальзывает инструмент!"))
		return
	display_results(user, target, span_warning("Вы случайно задеваете мозг [target]!"),
		span_warning("[user] случайно задевает мозг [target]!"),
		span_warning("[user] случайно задевает мозг [target]!"))
	target.adjustOrganLoss(ORGAN_SLOT_BRAIN, 70)
