/datum/surgery/advanced/necrotic_revival
	name = "Necrotic Revival"
	desc = "Экспериментальная хирургическая процедура, которая стимулирует рост опухоли Romerol внутри мозга пациента. Требуется порошок зомби или резадон."
	steps = list(/datum/surgery_step/incise,
				/datum/surgery_step/retract_skin,
				/datum/surgery_step/saw,
				/datum/surgery_step/clamp_bleeders,
				/datum/surgery_step/bionecrosis,
				/datum/surgery_step/close)
	target_organ_slot = ORGAN_SLOT_BRAIN
	required_organ_operation = BRAIN_OP_NECROSIS
	requires_bodypart_type = 0
	is_healing = FALSE // BLUEMOON ADD
	icon_state = "blacktumor"

/datum/surgery/advanced/necrotic_revival/can_start(mob/user, mob/living/carbon/target, obj/item/tool, limb_id)
	return ..() && !target.getorganslot(ORGAN_SLOT_ZOMBIE)

/datum/surgery_step/bionecrosis
	name = "Запустить Бионекроз"
	implements = list(/obj/item/reagent_containers/syringe = 100, /obj/item/pen = 30)
	time = 50
	chems_needed = list(/datum/reagent/toxin/zombiepowder, /datum/reagent/medicine/rezadone)
	require_all_chems = FALSE

/datum/surgery_step/bionecrosis/selection_valid(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	return !QDELETED(target) && !target.getorganslot(ORGAN_SLOT_ZOMBIE)

/datum/surgery_step/bionecrosis/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(!selection_valid(user, target, target_zone, tool, surgery))
		return -1
	display_results(user, target, span_notice("Вы начинаете выращивать опухоль Ромерола в мозге [target]."),
		"[user] приступает к работе с мозгом [target].",
		"[user] начинает операцию на мозге [target].")

/datum/surgery_step/bionecrosis/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(QDELETED(surgery) || surgery.target != target || !surgery.has_current_target() || !selection_valid(user, target, target_zone, tool, surgery))
		return FALSE
	if(!implant_infection(target) || QDELETED(user) || QDELETED(surgery) || !surgery.has_current_target())
		return FALSE
	display_results(user, target, span_notice("Вам удалось вырастить опухоль Ромерола в мозге [target]."),
		"[user] успешно выращивает опухоль Ромерола в мозге [target]!",
		"[user] завершает вмешательство на мозге [target].")
	return TRUE
