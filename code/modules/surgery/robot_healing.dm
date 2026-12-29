//Almost copypaste of tend wounds, with some changes

/datum/surgery/robot_healing
	name = "Repair Robotic Limbs"
	desc = "A surgical procedure that provides repairs and maintenance to robotic limbs. Is slightly more efficient when the patient is severely damaged."
	replaced_by = /datum/surgery
	steps = list(/datum/surgery_step/mechanic_open,
				/datum/surgery_step/pry_off_plating,
				/datum/surgery_step/cut_wires,
				/datum/surgery_step/robot_heal,
				/datum/surgery_step/mechanic_close)

	target_mobtypes = list(/mob/living/carbon/human, /mob/living/carbon/monkey)
	possible_locs = list(BODY_ZONE_CHEST)
	requires_bodypart_type = 0 //You can do this on anyone, but it won't really be useful on people without augments.
	ignore_clothes = TRUE
	icon_state = "robot_healing"
	radial_priority = SURGERY_RADIAL_PRIORITY_HEAL_BASE_COMBO
	var/healing_step_type
	var/antispam = FALSE

/datum/surgery/robot_healing/basic
	name = "Repair Robotic Limbs (Basic)"
	replaced_by = /datum/surgery/robot_healing/upgraded
	healing_step_type = /datum/surgery_step/robot_heal/basic
	desc = "A surgical procedure that provides basic repairs and maintenance to a patient's robotic limbs. Heals slightly more when the patient is severely injured."

/datum/surgery/robot_healing/upgraded
	name = "Repair Robotic Limbs (Adv.)"
	requires_tech = TRUE
	replaced_by = /datum/surgery/robot_healing/upgraded/femto
	healing_step_type = /datum/surgery_step/robot_heal/upgraded
	desc = "A surgical procedure that provides advanced repairs and maintenance to a patient's robotic limbs. Heals more when the patient is severely injured."

/datum/surgery/robot_healing/upgraded/femto
	name = "Repair Robotic Limbs (Exp.)"
	requires_tech = TRUE
	replaced_by = null // as good as it gets
	healing_step_type = /datum/surgery_step/robot_heal/upgraded/femto
	desc = "A surgical procedure that provides experimental repairs and maintenance to a patient's robotic limbs. Heals considerably more when the patient is severely injured."

/datum/surgery/robot_healing/build_steps()
	if(!healing_step_type)
		return ..()
	return list(/datum/surgery_step/mechanic_open,
				/datum/surgery_step/pry_off_plating,
				/datum/surgery_step/cut_wires,
				healing_step_type,
				/datum/surgery_step/mechanic_close)

/datum/surgery_step/robot_heal
	name = "Отремонтировать"
	implements = list(TOOL_WELDER = 100, /obj/item/stack/cable_coil = 100)
	repeatable = TRUE
	time = 15
	var/brutehealing = 0
	var/burnhealing = 0
	var/missinghpbonus = 0 //heals an extra point of damage per X missing damage of type (burn damage for burn healing, brute for brute). Smaller Number = More Healing!

/datum/surgery_step/robot_heal/tool_check(mob/user, obj/item/tool)
	return !QDELETED(tool) && tool.tool_use_check(user, 1)

/datum/surgery/robot_healing/can_start(mob/user, mob/living/carbon/target, obj/item/tool, limb_id) // hey delta? why is the check for this all the way down here
	for(var/obj/item/bodypart/B in target.bodyparts)
		if(B.is_robotic_limb())
			return ..()

/datum/surgery_step/robot_heal/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/datum/surgery/robot_healing/repair = surgery
	if(istype(repair) && !repair.antispam)
		var/operation = implement_type == TOOL_WELDER ? "устранить вмятины" : "восстановить проводку"
		display_results(user, target, span_notice("Вы пытаетесь [operation] у [target]."),
			span_notice("[user] пытается [operation] у [target]."), span_notice("[user] ремонтирует [target]."))

/datum/surgery_step/robot_heal/proc/select_part(mob/living/carbon/target, first_only = FALSE)
	RETURN_TYPE(/obj/item/bodypart)
	return target.pick_healing_target(implement_type == TOOL_WELDER, implement_type == /obj/item/stack/cable_coil, only_robotic = TRUE, only_organic = FALSE, first_only = first_only)

/datum/surgery_step/robot_heal/selection_valid(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	return !!select_part(target, TRUE)

/datum/surgery_step/robot_heal/should_repeat(mob/user, mob/living/carbon/target, obj/item/tool, datum/surgery/surgery)
	return select_part(target, TRUE) && tool_check(user, tool)

/datum/surgery_step/robot_heal/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/obj/item/bodypart/part = select_part(target)
	if(!part || !tool_check(user, tool) || get_implement_type(tool) != implement_type)
		return FALSE
	var/welding = implement_type == TOOL_WELDER
	var/covered = !get_location_accessible(target, target_zone, surgery?.operated_bodypart)
	var/brute = surgical_healing(welding ? brutehealing : 0, target.getBruteLoss(), missinghpbonus, target.stat, covered)
	var/burn = surgical_healing(welding ? 0 : burnhealing, target.getFireLoss(), missinghpbonus, target.stat, covered)
	if(welding ? !tool.use_tool(target, user, 0, volume = 50, amount = 1) : !tool.use(1))
		return FALSE
	if(QDELETED(target) || QDELETED(part) || (surgery && (QDELETED(surgery) || !surgery.has_current_target())))
		return FALSE
	if(!target.heal_bodypart_damage(brute, burn, only_robotic = TRUE, only_organic = FALSE, selected = part))
		return FALSE
	display_results(user, target, span_notice("Вы устранили часть повреждений [target][covered ? ". Одежда мешает ремонту" : ""]."),
		"[user] ремонтирует [target].", "[user] ремонтирует [target].")
	if(istype(surgery, /datum/surgery/robot_healing))
		var/datum/surgery/robot_healing/repair = surgery
		repair.antispam = TRUE
	return TRUE

/datum/surgery_step/robot_heal/failure(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	. = ..()
	display_results(user, target, "<span class='warning'>You screwed up!</span>",
		"<span class='warning'>[user] screws up!</span>",
		"<span class='notice'>[user] fixes some of [target]'s damage.</span>", TRUE)
	var/urdamageamt_brute = 0
	if(implement_type == TOOL_WELDER)
		urdamageamt_brute = brutehealing * 0.8
	var/urdamageamt_burn = 0
	if(implement_type == /obj/item/stack/cable_coil)
		urdamageamt_burn = burnhealing * 0.8
	if(missinghpbonus)
		urdamageamt_brute += round((target.getBruteLoss()/ (missinghpbonus*2)),0.1)
		urdamageamt_burn += round((target.getFireLoss()/ (missinghpbonus*2)),0.1)

	target.take_bodypart_damage(urdamageamt_brute, urdamageamt_burn)

/***************************STEPS***************************/

/datum/surgery_step/robot_heal/basic
	name = "Починить повреждения"
	brutehealing = 10
	burnhealing = 10
	missinghpbonus = 15

/datum/surgery_step/robot_heal/upgraded
	brutehealing = 10
	burnhealing = 10
	missinghpbonus = 10

/datum/surgery_step/robot_heal/upgraded/femto
	brutehealing = 10
	burnhealing = 10
	missinghpbonus = 5
