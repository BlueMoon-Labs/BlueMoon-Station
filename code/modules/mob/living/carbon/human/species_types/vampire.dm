/datum/species/vampire
	name = "Vampire"
	id = SPECIES_VAMPIRE
	default_color = "FFFFFF"
	species_traits = list(EYECOLOR,HAIR,FACEHAIR,LIPS,DRINKSBLOOD,HAS_FLESH,HAS_BONE)
	inherent_traits = list(TRAIT_NOHUNGER,TRAIT_NOTHIRST,TRAIT_NOBREATH,TRAIT_NOMARROW)
	inherent_biotypes = MOB_UNDEAD|MOB_HUMANOID
	mutant_bodyparts = list("mcolor" = "FFFFFF", "mam_tail" = "None", "ears" = "None", "deco_wings" = "None")
	exotic_bloodtype = "U"
	use_skintones = USE_SKINTONES_GRAYSCALE_CUSTOM
	blacklisted = TRUE
	limbs_id = SPECIES_HUMAN
	skinned_type = /obj/item/stack/sheet/animalhide/human
	species_category = SPECIES_CATEGORY_UNDEAD
	wings_icons = SPECIES_WINGS_DRAGON //closest to "bat" wings.
	inherent_spells = list(/obj/effect/proc_holder/spell/targeted/shapeshift/bat)


	organ_layout = list(
		BODY_ZONE_HEAD = list(
			ORGAN_SLOT_BRAIN = new /datum/organ_socket/organ(/obj/item/organ/brain),
			BODY_ZONE_PRECISE_EYES = list(
				ORGAN_SLOT_EYES = new /datum/organ_socket/organ(/obj/item/organ/eyes),
			),
			ORGAN_SLOT_EARS = new /datum/organ_socket/organ(/obj/item/organ/ears),
			BODY_ZONE_PRECISE_MOUTH = list(
				ORGAN_SLOT_TONGUE = new /datum/organ_socket/organ(/obj/item/organ/tongue/vampire),
			),
		),
		BODY_ZONE_CHEST = list(
			ORGAN_SLOT_HEART = new /datum/organ_socket/organ(/obj/item/organ/heart/vampire),
			ORGAN_SLOT_LIVER = new /datum/organ_socket/organ(/obj/item/organ/liver),
			ORGAN_SLOT_STOMACH = new /datum/organ_socket/organ(/obj/item/organ/stomach),
		),
	)
/datum/species/vampire/roundstart
	id = SPECIES_VAMPIRE_WEAK
	inherent_spells = null

/datum/species/vampire/roundstart/check_roundstart_eligible()
	return TRUE

/datum/species/vampire/on_species_gain(mob/living/carbon/human/C, datum/species/old_species)
	. = ..()
	if(!is_active_on(C))
		return
	to_chat(C, "Вы вампир. Вне гроба вы постепенно теряете кровь, а в гробу исцеляетесь. Чтобы пополнить запас крови, схватите живую жертву и используйте способность укуса.")
	if(!C.dna.skin_tone_override)
		C.skin_tone = "albino"
	C.update_body(0)

/datum/species/vampire/spec_life(mob/living/carbon/human/body)
	. = ..()
	if(!is_active_on(body) || body.stat == DEAD)
		return
	if(istype(body.loc, /obj/structure/closet/crate/coffin))
		body.heal_overall_damage(4, 4)
		if(is_active_on(body))
			body.adjustToxLoss(-4)
		if(is_active_on(body))
			body.adjustOxyLoss(-4)
		if(is_active_on(body))
			body.adjustCloneLoss(-4)
		return
	if(body.blood_volume > 0.5)
		body.blood_volume -= 0.5
	else
		body.adjustBruteLoss(1, FALSE)
	if(!is_active_on(body) || !istype(get_area(body), /area/service/chapel) || body.mind?.assigned_role == "Chaplain")
		return
	to_chat(body, span_danger("Вам здесь не место!"))
	body.adjustFireLoss(5)
	if(is_active_on(body))
		body.adjust_fire_stacks(6)
	if(is_active_on(body))
		body.IgniteMob()

/obj/item/organ/tongue/vampire
	name = "vampire tongue"
	actions_types = list(/datum/action/item_action/organ_action/vampire)
	color = "#1C1C1C"
	var/drain_cooldown = 0
	var/datum/callback/pending_bite

#define VAMP_DRAIN_AMOUNT 50
#define VAMP_DRAIN_DURATION (3 SECONDS)

/obj/item/organ/tongue/vampire/Remove(special)
	pending_bite = null
	return ..()

/obj/item/organ/tongue/vampire/proc/holding_victim(mob/living/carbon/body, mob/living/carbon/victim)
	return installed_in(body) && !(organ_flags & ORGAN_FAILING) && body.stat == CONSCIOUS \
		&& !QDELETED(victim) && victim != body && body.pulling == victim && victim.pulledby == body && body.Adjacent(victim)

/obj/item/organ/tongue/vampire/proc/can_drain(mob/living/carbon/body, mob/living/carbon/victim)
	if(!holding_victim(body, victim))
		return FALSE
	if(body.blood_volume >= BLOOD_VOLUME_MAXIMUM)
		to_chat(body, span_notice("Вы уже сыты!"))
		return FALSE
	if(!blood_sucking_checks(victim, TRUE, FALSE))
		return FALSE
	if(victim.stat == DEAD)
		to_chat(body, span_notice("Вам нужна живая жертва!"))
		return FALSE
	var/datum/species/form = victim.dna?.species
	if(victim.blood_volume <= 0 || (form && ((NOBLOOD in form.species_traits) || form.exotic_blood)))
		to_chat(body, span_notice("У [victim] нет подходящей крови!"))
		return FALSE
	return TRUE

/obj/item/organ/tongue/vampire/proc/bite_protected(mob/living/carbon/body, mob/living/carbon/victim)
	if(victim.anti_magic_check(FALSE, TRUE, FALSE, 0))
		to_chat(victim, span_warning("[body] пытается укусить вас, но вовремя останавливается!"))
		to_chat(body, span_warning("[victim] под святой защитой! Вы едва успеваете отпрянуть."))
		return TRUE
	return QDELETED(victim) || !blood_sucking_checks(victim, TRUE, TRUE)

/obj/item/organ/tongue/vampire/proc/drain_blood(mob/living/carbon/body, mob/living/carbon/victim, datum/callback/attempt)
	if(!attempt || pending_bite != attempt || !holding_victim(body, victim) || bite_protected(body, victim))
		return FALSE
	// Проверка магии сама рассылает сигнал. После неё сверяем захват и ту же непрерывную установку языка.
	if(pending_bite != attempt || !can_drain(body, victim))
		return FALSE
	var/amount = min(victim.blood_volume, VAMP_DRAIN_AMOUNT, BLOOD_VOLUME_MAXIMUM - body.blood_volume)
	victim.blood_volume -= amount
	body.blood_volume += amount
	to_chat(victim, span_danger("[body] пьёт вашу кровь!"))
	to_chat(body, span_notice("Вы пьёте кровь!"))
	playsound(body, 'sound/items/drink.ogg', 30, TRUE, -2)
	if(!victim.blood_volume)
		to_chat(body, span_warning("Вы выпили всю кровь [victim]!"))
	return TRUE

/obj/item/organ/tongue/vampire/proc/bite(mob/living/carbon/body, mob/living/carbon/victim)
	if(pending_bite || drain_cooldown >= world.time)
		to_chat(body, span_notice("Подождите несколько секунд перед следующим укусом."))
		return FALSE
	if(!can_drain(body, victim))
		return FALSE
	drain_cooldown = world.time + VAMP_DRAIN_DURATION
	var/datum/callback/attempt = CALLBACK(src, PROC_REF(holding_victim), body, victim)
	pending_bite = attempt
	. = !bite_protected(body, victim) && pending_bite == attempt && holding_victim(body, victim) \
		&& do_after(body, VAMP_DRAIN_DURATION, target = victim, extra_checks = attempt) \
		&& drain_blood(body, victim, attempt)
	if(pending_bite == attempt)
		pending_bite = null

/datum/action/item_action/organ_action/vampire
	name = "Drain Victim"
	desc = "Выпить кровь у живой жертвы, которую вы удерживаете. Достаточно пассивного захвата."

/datum/action/item_action/organ_action/vampire/Trigger(trigger_flags)
	var/mob/living/carbon/body = owner
	var/obj/item/organ/tongue/vampire/tongue = target
	if(!istype(body) || !istype(tongue) || !..() || QDELETED(src) || owner != body || target != tongue || !tongue.installed_in(body) || !iscarbon(body.pulling))
		return FALSE
	return tongue.bite(body, body.pulling)

#undef VAMP_DRAIN_AMOUNT
#undef VAMP_DRAIN_DURATION

/obj/item/organ/heart/vampire
	name = "vampire heart"
	actions_types = list(/datum/action/item_action/organ_action/vampire_heart)
	color = "#1C1C1C"
	installed_signals = list(COMSIG_CARBON_STATUS_TAB = PROC_REF(show_blood_level))

/datum/body_modification/organ_heart_vampire
	item_type = /obj/item/organ/heart/vampire
	organ_policy = list(
		"base" = /obj/item/organ/heart/vampire,
		"modifications" = list(/datum/organ_modification/reinforced),
	)

/obj/item/organ/heart/vampire/proc/show_blood_level(mob/living/carbon/body, list/lines)
	SIGNAL_HANDLER
	if(installed_in(body))
		lines += "Запас крови: [body.blood_volume]/[BLOOD_VOLUME_MAXIMUM]."

/datum/action/item_action/organ_action/vampire_heart
	name = "Check Blood Level"
	desc = "Проверить, сколько крови у вас осталось."

/datum/action/item_action/organ_action/vampire_heart/Trigger(trigger_flags)
	var/mob/living/carbon/body = owner
	var/obj/item/organ/heart/vampire/heart = target
	if(!istype(body) || !istype(heart) || !..() || QDELETED(src) || owner != body || target != heart || !heart.installed_in(body))
		return FALSE
	to_chat(body, span_notice("Запас крови: [body.blood_volume]/[BLOOD_VOLUME_MAXIMUM]."))
	return TRUE

/obj/effect/proc_holder/spell/targeted/shapeshift/bat
	name = "Bat Form"
	desc = "Take on the shape a space bat."
	invocation = "Squeak!"
	charge_max = 50
	cooldown_min = 50
	shapeshift_type = /mob/living/simple_animal/hostile/retaliate/bat
	var/transfer_name = TRUE

/obj/effect/proc_holder/spell/targeted/shapeshift/bat/Shapeshift(mob/living/caster, datum/callback/validate)
	var/mob/living/carbon/human/body = caster
	var/datum/species/vampire/form = ishuman(body) ? body.dna?.species : null
	if(!istype(form) || !(/obj/effect/proc_holder/spell/targeted/shapeshift/bat in form.inherent_spells) || !form.is_active_on(body))
		to_chat(caster, span_warning("Сейчас вы не можете принять облик летучей мыши."))
		return FALSE
	return ..(caster, CALLBACK(form, TYPE_PROC_REF(/datum/species, is_active_on), body))

/obj/effect/proc_holder/spell/targeted/shapeshift/bat/on_shift(mob/living/caster, mob/living/shape)
	if(transfer_name)
		shape.name = caster.name
