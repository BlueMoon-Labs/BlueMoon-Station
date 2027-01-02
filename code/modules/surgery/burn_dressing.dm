
/////BURN FIXING SURGERIES//////

///// Debride burnt flesh
/datum/surgery/debride
	name = "Debride infected flesh"
	desc = "Хирургическая процедура, при которой удаляются инфицированные или обоженные ткани."
	steps = list(/datum/surgery_step/debride, /datum/surgery_step/dress)
	target_mobtypes = list(/mob/living/carbon/human)
	possible_locs = list(BODY_ZONE_R_ARM,BODY_ZONE_L_ARM,BODY_ZONE_R_LEG,BODY_ZONE_L_LEG,BODY_ZONE_CHEST,BODY_ZONE_HEAD)
	requires_real_bodypart = TRUE
	targetable_wound = /datum/wound/burn
	icon_state = "fugu_gland"
	radial_priority = SURGERY_RADIAL_PRIORITY_HEAL_WOUND
	ignore_clothes = TRUE

/datum/surgery/debride/can_start(mob/living/user, mob/living/carbon/target, obj/item/tool, limb_id)
	if(!..())
		return FALSE
	var/obj/item/bodypart/targeted_bodypart = get_target_bodypart(target, user.zone_selected, limb_id)
	var/datum/wound/burn/burn_wound = targeted_bodypart?.get_wound_type(targetable_wound)
	if(QDELETED(burn_wound))
		return FALSE
	if(requires_bodypart_type == BODYPART_HYBRID)
		return burn_wound.synthetic_mode && !burn_wound.nanogel_active
	return !burn_wound.synthetic_mode && burn_wound.infestation > 0

/datum/surgery/debride/biomech
	name = "Замена проводки"
	desc = "Восстановление внешней проводки и внутренних цепей без наногеля. Потребуется 5 единиц кабеля."
	steps = list(/datum/surgery_step/mechanic_open, /datum/surgery_step/cut_wires, /datum/surgery_step/replace_wires, /datum/surgery_step/mechanic_close)
	requires_bodypart_type = BODYPART_HYBRID
	icon_state = "robot_healing"

// Проводка той же конечности может получить следующую степень ожога прямо во время ремонта.
/datum/surgery/debride/biomech/replace_target_wound(datum/wound/previous, datum/wound/burn/replacement)
	if(previous != operated_wound || QDELETED(replacement) || !istype(replacement) || !replacement.synthetic_mode || replacement.limb != operated_bodypart || replacement.victim != target)
		return FALSE
	if(replacement.attached_surgery || operated_bodypart.get_wound_type(targetable_wound) != replacement)
		return FALSE
	previous.attached_surgery = null
	operated_wound = replacement
	replacement.attached_surgery = src
	return TRUE

//SURGERY STEPS

///// Debride
/datum/surgery_step/debride
	name = "Удалить Заражённую Плоть"
	implements = list(TOOL_SCALPEL = 100, TOOL_HEMOSTAT = 85, TOOL_SAW = 60, TOOL_WIRECUTTER = 40)
	time = 30
	repeatable = TRUE
	preop_sound = 'sound/surgery/scalpel1.ogg'
	success_sound = 'sound/surgery/retractor2.ogg'
	failure_sound = 'sound/surgery/organ1.ogg'

/datum/surgery_step/debride/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	if(surgery.operated_wound)
		var/datum/wound/burn/burn_wound = surgery.operated_wound
		if(burn_wound.infestation <= 0)
			to_chat(user, "<span class='notice'>[target]'s [parse_zone(user.zone_selected)] has no infected flesh to remove!</span>")
			surgery.status++
			repeatable = FALSE
			return
		display_results(user, target, "<span class='notice'>You begin to excise infected flesh from [target]'s [parse_zone(user.zone_selected)]...</span>",
			"<span class='notice'>[user] begins to excise infected flesh from [target]'s [parse_zone(user.zone_selected)] with [tool].</span>",
			"<span class='notice'>[user] begins to excise infected flesh from [target]'s [parse_zone(user.zone_selected)].</span>")
	else
		user.visible_message("<span class='notice'>[user] looks for [target]'s [parse_zone(user.zone_selected)].</span>", "<span class='notice'>You look for [target]'s [parse_zone(user.zone_selected)]...</span>")

/datum/surgery_step/debride/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	var/datum/wound/burn/burn_wound = surgery.operated_wound
	if(burn_wound)
		display_results(user, target, "<span class='notice'>You successfully excise some of the infected flesh from [target]'s [parse_zone(target_zone)].</span>",
			"<span class='notice'>[user] successfully excises some of the infected flesh from [target]'s [parse_zone(target_zone)] with [tool]!</span>",
			"<span class='notice'>[user] successfully excises some of the infected flesh from  [target]'s [parse_zone(target_zone)]!</span>")
		log_combat(user, target, "excised infected flesh in", addition="INTENT: [uppertext(user.a_intent)]")
		surgery.operated_bodypart.receive_damage(brute=3, wound_bonus=CANT_WOUND)
		burn_wound.infestation -= 1.5
		burn_wound.sanitization += 1.5
		if(burn_wound.infestation <= 0)
			repeatable = FALSE
	else
		to_chat(user, "<span class='warning'>[target] has no infected flesh there!</span>")
	return ..()

/datum/surgery_step/debride/failure(mob/user, mob/living/target, target_zone, obj/item/tool, datum/surgery/surgery, var/fail_prob = 0)
	. = ..()
	display_results(user, target, "<span class='notice'>You carve away some of the healthy flesh from [target]'s [parse_zone(target_zone)].</span>",
		"<span class='notice'>[user] carves away some of the healthy flesh from [target]'s [parse_zone(target_zone)] with [tool]!</span>",
		"<span class='notice'>[user] carves away some of the healthy flesh from  [target]'s [parse_zone(target_zone)]!</span>")
	surgery.operated_bodypart.receive_damage(brute=rand(4,8), sharpness=TRUE)

/datum/surgery_step/debride/should_repeat(mob/user, mob/living/carbon/target, obj/item/tool, datum/surgery/surgery)
	var/datum/wound/burn/burn_wound = surgery.operated_wound
	return burn_wound && burn_wound.infestation > 0.25

///// Dressing burns
/datum/surgery_step/dress
	name = "Перевязать Повреждённую Область"
	implements = list(/obj/item/stack/medical/gauze = 100, /obj/item/stack/sticky_tape/surgical = 100)
	time = 40

/datum/surgery_step/dress/preop(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery)
	var/datum/wound/burn/burn_wound = surgery.operated_wound
	if(burn_wound)
		display_results(user, target, "<span class='notice'>You begin to dress the burns on [target]'s [parse_zone(user.zone_selected)]...</span>",
			"<span class='notice'>[user] begins to dress the burns on [target]'s [parse_zone(user.zone_selected)] with [tool].</span>",
			"<span class='notice'>[user] begins to dress the burns on [target]'s [parse_zone(user.zone_selected)].</span>")
	else
		user.visible_message("<span class='notice'>[user] looks for [target]'s [parse_zone(user.zone_selected)].</span>", "<span class='notice'>You look for [target]'s [parse_zone(user.zone_selected)]...</span>")

/datum/surgery_step/dress/tool_check(mob/user, obj/item/stack/tool)
	return istype(tool) && tool.tool_use_check(user, 1)

/datum/surgery_step/dress/success(mob/user, mob/living/carbon/target, target_zone, obj/item/tool, datum/surgery/surgery, default_display_results = FALSE)
	var/datum/wound/burn/burn_wound = surgery.operated_wound
	if(!istype(burn_wound) || !surgery.has_current_target() || !surgery.operated_bodypart.apply_gauze(tool))
		return FALSE
	if(QDELETED(surgery) || QDELETED(burn_wound) || surgery.operated_wound != burn_wound || !surgery.has_current_target())
		return FALSE
	burn_wound.sanitization += 3
	burn_wound.flesh_healing += 5
	display_results(user, target, span_notice("Вы перевязали [ru_kogo_zone(target_zone)] пациента [target]."),
		span_notice("[user] перевязывает [ru_kogo_zone(target_zone)] пациента [target]."), span_notice("[user] накладывает повязку."))
	log_combat(user, target, "dressed burns in", addition = "INTENT: [uppertext(user.a_intent)]")
	return TRUE

/datum/surgery_step/dress/failure(mob/user, mob/living/target, target_zone, obj/item/tool, datum/surgery/surgery, var/fail_prob = 0)
	. = ..()
	if(istype(tool, /obj/item/stack))
		var/obj/item/stack/used_stack = tool
		used_stack.use(1)
