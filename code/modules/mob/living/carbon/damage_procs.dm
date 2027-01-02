

/mob/living/carbon/apply_damage(damage, damagetype = BRUTE, def_zone = null, blocked = FALSE, forced = FALSE, spread_damage = FALSE, wound_bonus = 0, bare_wound_bonus = 0, sharpness = SHARP_NONE)
	if(xen_aegis > 0 && !forced)
		balloon_alert_to_viewers("ineffective!")
		return FALSE
	SEND_SIGNAL(src, COMSIG_MOB_APPLY_DAMAGE, damage, damagetype, def_zone)
	var/hit_percent = (100-blocked)/100
	if(!forced && hit_percent <= 0)
		return FALSE

	var/obj/item/bodypart/BP = null
	if(!spread_damage)
		if(isbodypart(def_zone)) //we specified a bodypart object
			BP = def_zone
		else
			if(!def_zone)
				def_zone = ran_zone(def_zone)
			BP = get_bodypart(check_zone(def_zone))
			if(!BP)
				BP = bodyparts[1]

	var/damage_amount = forced ? damage : damage * hit_percent
	switch(damagetype)
		if(BRUTE)
			if(BP)
				if(BP.receive_damage(damage_amount, 0, wound_bonus = wound_bonus, bare_wound_bonus = bare_wound_bonus, sharpness = sharpness))
					update_damage_overlays()
			else //no bodypart, we deal damage with a more general method.
				adjustBruteLoss(damage_amount, forced = forced)
		if(BURN)
			var/burn_before = getFireLoss()
			if(BP)
				if(BP.receive_damage(0, damage_amount, wound_bonus = wound_bonus, bare_wound_bonus = bare_wound_bonus, sharpness = sharpness))
					update_damage_overlays()
			else
				adjustFireLoss(damage_amount, forced = forced)
			burn_blood(getFireLoss() - burn_before)
		if(TOX)
			return !!adjustToxLoss(damage_amount, forced = forced)
		if(OXY)
			adjustOxyLoss(damage_amount, forced = forced)
		if(CLONE)
			adjustCloneLoss(damage_amount, forced = forced)
		if(STAMINA)
			// Трейт должен блокировать любой положительный стамина-урон, в том числе
			// идущий напрямую в конечность в обход adjustStaminaLoss().
			if(!forced && damage_amount > 0 && HAS_TRAIT(src, TRAIT_NO_STAMINA_DAMAGE))
				return FALSE
			if(BP)
				if(damage > 0 ? BP.receive_damage(0, 0, damage_amount) : BP.heal_damage(0, 0, abs(damage_amount), FALSE, FALSE))
					update_damage_overlays()
			else
				adjustStaminaLoss(damage_amount, forced = forced)
		if(LUST_DAMAGE)
			handle_post_sex(damage_amount, null, null)
	return TRUE

/mob/living/carbon/proc/burn_blood(damage_amount)
	if(damage_amount <= 0 || blood_volume <= 0 || !get_blood_id() || HAS_TRAIT(src, TRAIT_NOBLOOD) || isprotean(src)) // BLUEMOON EDIT: наниты Protean не теряют гидравлику от ожогов
		return
	// Одна единица фактически полученного ожогового урона выжигает одну единицу крови.
	blood_volume = max(blood_volume - round(damage_amount), 0)



//These procs fetch a cumulative total damage from all bodyparts
/mob/living/carbon/getBruteLoss()
	var/amount = 0
	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		amount += BP.brute_dam
	return amount

/mob/living/carbon/getFireLoss()
	var/amount = 0
	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		amount += BP.burn_dam
	return amount

//In both these procs, only_organic / only_robotic are only used for healing, not for damaging. For now at least.
/mob/living/carbon/adjustBruteLoss(amount, updating_health = TRUE, forced = FALSE, only_robotic = FALSE, only_organic = TRUE)
	if(!forced && amount < 0 && HAS_TRAIT(src,TRAIT_NONATURALHEAL))
		return FALSE
	if(!forced && (status_flags & GODMODE))
		return FALSE
	if(amount > 0)
		take_overall_damage(amount, 0, 0, updating_health)
	else
		heal_overall_damage(abs(amount), 0, 0, only_robotic, only_organic, updating_health, forced)
	return amount

/mob/living/carbon/adjustFireLoss(amount, updating_health = TRUE, forced = FALSE, only_robotic = FALSE, only_organic = TRUE)
	if(!forced && amount < 0 && HAS_TRAIT(src,TRAIT_NONATURALHEAL))	//Vamps don't heal naturally.
		return FALSE
	if(!forced && (status_flags & GODMODE))
		return FALSE
	if(amount > 0)
		take_overall_damage(0, amount, 0, updating_health)
	else
		heal_overall_damage(0, abs(amount), 0, only_robotic, only_organic, updating_health, forced)
	return amount


//God save me from spaghettifying this - Syscorrupt damage is not affected by toxlovers.
/mob/living/carbon/adjustToxLoss(amount, updating_health = TRUE, forced = FALSE, toxins_type = TOX_DEFAULT)
	var/invert_toxins = !forced && HAS_TRAIT(src, TRAIT_TOXINLOVER) && toxins_type != TOX_SYSCORRUPT
	if(invert_toxins)
		amount = -amount
	. = ..()
	if(!isnum(.) || !.)
		return .
	if(invert_toxins)
		// don't allow toxinlover to push blood levels past BLOOD_VOLUME_MAXIMUM, but also don't set it back down to this if it's higher from something else
		var/blood_cap = blood_volume > BLOOD_VOLUME_MAXIMUM ? blood_volume : BLOOD_VOLUME_MAXIMUM
		if(amount > 0)
			blood_volume = min((blood_volume - (3 * amount)), blood_cap)	//5x was too much, this is punishing enough.
		else
			blood_volume = min((blood_volume - amount), blood_cap)
	if(. < 0 || stat == DEAD)
		return .
	var/new_tox = getToxLoss(TOX_OMNI)
	if(world.time < next_tox_vomit)
		return .
	if(new_tox >= 60)
		vomit(30, blood = TRUE, stun = TRUE, distance = 3, message = TRUE, vomit_type = VOMIT_TOXIC, harm = TRUE, force = TRUE)
		next_tox_vomit = world.time + (12 SECONDS)
	else if(new_tox >= 40)
		vomit(20, blood = FALSE, stun = TRUE, distance = 2, message = TRUE, vomit_type = VOMIT_TOXIC, harm = TRUE, force = TRUE)
		next_tox_vomit = world.time + (12 SECONDS)
	else if(new_tox >= 20)
		vomit(10, blood = FALSE, stun = TRUE, distance = 1, message = TRUE, vomit_type = VOMIT_TOXIC, harm = TRUE, force = TRUE)
		next_tox_vomit = world.time + (12 SECONDS)
	return .

/mob/living/carbon/getStaminaLoss()
	. = 0
	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		. += round(BP.stamina_dam * BP.stam_damage_coeff, DAMAGE_PRECISION)

/mob/living/carbon/adjustStaminaLoss(amount, updating_health = TRUE, forced = FALSE)
	if(!forced && (status_flags & GODMODE))
		return FALSE
	if(!forced && HAS_TRAIT(src, TRAIT_STAMINA_IMMUNE))
		return FALSE
	if(amount > 0)
		take_overall_damage(0, 0, amount, updating_health)
	else
		heal_overall_damage(0, 0, abs(amount), FALSE, FALSE, updating_health)
	return amount

/mob/living/carbon/setStaminaLoss(amount, updating = TRUE, forced = FALSE)
	var/current = getStaminaLoss()
	var/diff = amount - current
	if(!diff)
		return
	adjustStaminaLoss(diff, updating, forced)

/** adjustOrganLoss
  * inputs: slot (organ slot, like ORGAN_SLOT_HEART), amount (damage to be done), and maximum (currently an arbitrarily large number, can be set so as to limit damage)
  * outputs:
  * description: If an organ exists in the slot requested, and we are capable of taking damage (we don't have GODMODE on), call the damage proc on that organ.
  */
/mob/living/carbon/adjustOrganLoss(slot, amount, maximum)
	if(status_flags & GODMODE)
		return
	if(slot == ORGAN_SLOT_BRAIN && (SEND_SIGNAL(src, COMSIG_CARBON_BRAIN_DAMAGE, amount, maximum, FALSE) & COMPONENT_BRAIN_DAMAGE_HANDLED))
		return
	var/obj/item/organ/O = getorganslot(slot)
	O?.adjust_installed_damage(amount, maximum)

/** setOrganLoss
  * inputs: slot (organ slot, like ORGAN_SLOT_HEART), amount(damage to be set to)
  * outputs:
  * description: If an organ exists in the slot requested, and we are capable of taking damage (we don't have GODMODE on), call the set damage proc on that organ, which can
  *				 set or clear the failing variable on that organ, making it either cease or start functions again, unlike adjustOrganLoss.
  */
/mob/living/carbon/setOrganLoss(slot, amount)
	if(status_flags & GODMODE)
		return
	if(slot == ORGAN_SLOT_BRAIN && (SEND_SIGNAL(src, COMSIG_CARBON_BRAIN_DAMAGE, amount, null, TRUE) & COMPONENT_BRAIN_DAMAGE_HANDLED))
		return
	var/obj/item/organ/O = getorganslot(slot)
	if(O)
		O.setOrganDamage(amount)
		O.onSetDamage(amount)

/** getOrganLoss
  * inputs: slot (organ slot, like ORGAN_SLOT_HEART)
  * outputs: organ damage
  * description: If an organ exists in the slot requested, return the amount of damage that organ has
  */
/mob/living/carbon/getOrganLoss(slot)
	if(slot == ORGAN_SLOT_BRAIN && consciousness_carrier)
		var/datum/component/consciousness_carrier/component = get_consciousness_component()
		if(component)
			return component.get_damage()
	var/obj/item/organ/O = getorganslot(slot)
	if(O)
		return O.damage

/mob/living/carbon/proc/adjustAllOrganLoss(amount, maximum)
	SHOULD_CALL_PARENT(TRUE)
	if(status_flags & GODMODE)
		return
	SEND_SIGNAL(src, COMSIG_CARBON_DAMAGE_ALL_ORGANS, amount, maximum)

/mob/living/carbon/proc/getFailingOrgans()
	.=list()
	for(var/obj/item/organ/O in internal_organs)
		if(O.organ_flags & ORGAN_FAILING)
			.+=O

////////////////////////////////////////////

//Returns a list of damaged bodyparts
/mob/living/carbon/proc/get_damaged_bodyparts(brute = FALSE, burn = FALSE, stamina = FALSE, list/status)
	var/list/obj/item/bodypart/parts = list()
	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		if(status && !status.Find(BP.status))
			continue
		if((brute && BP.brute_dam) || (burn && BP.burn_dam) || (stamina && BP.stamina_dam))
			parts += BP
	return parts

//Returns a list of damageable bodyparts
/mob/living/carbon/proc/get_damageable_bodyparts()
	var/list/obj/item/bodypart/parts = list()
	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		if(BP.brute_dam + BP.burn_dam < BP.max_damage)
			parts += BP
	return parts

// Равномерный выбор без временного списка. Для проверки повтора достаточно первой подходящей части.
/mob/living/carbon/proc/pick_healing_target(brute, burn, stamina, only_robotic = FALSE, only_organic = TRUE, first_only = FALSE)
	RETURN_TYPE(/obj/item/bodypart)
	var/candidates = 0
	for(var/obj/item/bodypart/part as anything in bodyparts)
		if(!(brute && part.brute_dam) && !(burn && part.burn_dam) && !(stamina && part.stamina_dam))
			continue
		if(part.owner != src || part.detaching || !part.can_heal_damage(brute, burn, stamina, only_robotic, only_organic))
			continue
		if(first_only)
			return part
		candidates++
		if(candidates == 1 || rand(1, candidates) == 1)
			. = part

/mob/living/carbon/heal_bodypart_damage(brute = 0, burn = 0, stamina = 0, updating_health = TRUE, only_robotic = FALSE, only_organic = TRUE, obj/item/bodypart/selected)
	var/obj/item/bodypart/picked = selected || pick_healing_target(brute, burn, stamina, only_robotic, only_organic)
	if(QDELETED(picked) || picked.detaching || picked.owner != src || limbs_by_id?[picked.limb_slot_id] != picked)
		return FALSE
	var/damage_before = picked.brute_dam + picked.burn_dam + picked.stamina_dam
	if(picked.heal_damage(brute, burn, stamina, only_robotic, only_organic, updating_health))
		update_damage_overlays()
	return !QDELETED(picked) && picked.owner == src && picked.brute_dam + picked.burn_dam + picked.stamina_dam != damage_before

//Damages ONE bodypart randomly selected from damagable ones.
//It automatically updates damage overlays if necessary
//It automatically updates health status
/mob/living/carbon/take_bodypart_damage(brute = 0, burn = 0, stamina = 0, updating_health = TRUE, required_status, check_armor = FALSE, wound_bonus = 0, bare_wound_bonus = 0, sharpness = SHARP_NONE)
	var/list/obj/item/bodypart/parts = get_damageable_bodyparts()
	if(!parts.len)
		return
	var/obj/item/bodypart/picked = pick(parts)
	if(picked.receive_damage(brute, burn, stamina,check_armor ? run_armor_check(picked, (brute ? MELEE : burn ? FIRE : stamina ? ENERGY : null)) : FALSE, wound_bonus = wound_bonus, bare_wound_bonus = bare_wound_bonus, sharpness = sharpness))
		update_damage_overlays()

//Heal MANY bodyparts, in random order
/mob/living/carbon/heal_overall_damage(brute = 0, burn = 0, stamina = 0, only_robotic = FALSE, only_organic = TRUE, updating_health = TRUE, forced = FALSE)
	var/list/obj/item/bodypart/parts = get_damaged_bodyparts(brute, burn, stamina)
	if(!length(parts))
		return

	var/update = NONE
	while(parts.len && (brute > 0 || burn > 0 || stamina > 0))
		var/obj/item/bodypart/picked = pick(parts)

		var/brute_was = picked.brute_dam
		var/burn_was = picked.burn_dam
		var/stamina_was = picked.stamina_dam

		update |= picked.heal_damage(brute, burn, stamina, only_robotic, only_organic, FALSE, forced = forced)

		brute = round(brute - (brute_was - picked.brute_dam), DAMAGE_PRECISION)
		burn = round(burn - (burn_was - picked.burn_dam), DAMAGE_PRECISION)
		stamina = round(stamina - (stamina_was - picked.stamina_dam), DAMAGE_PRECISION)

		parts -= picked
	if(updating_health)
		updatehealth()
	if(update)
		update_damage_overlays()
	update_stamina() //CIT CHANGE - makes sure update_stamina() always gets called after a health update

/// damage MANY bodyparts, in random order
/mob/living/carbon/take_overall_damage(brute = 0, burn = 0, stamina = 0, updating_health = TRUE, required_status)
	if(status_flags & GODMODE)
		return	//godmode

	var/list/obj/item/bodypart/parts = get_damageable_bodyparts(required_status)
	var/update = 0
	while(parts.len && (brute > 0 || burn > 0 || stamina > 0))
		var/obj/item/bodypart/picked = pick(parts)
		var/brute_per_part = round(brute/parts.len, DAMAGE_PRECISION)
		var/burn_per_part = round(burn/parts.len, DAMAGE_PRECISION)
		var/stamina_per_part = round(stamina/parts.len, DAMAGE_PRECISION)

		var/brute_was = picked.brute_dam
		var/burn_was = picked.burn_dam
		var/stamina_was = picked.stamina_dam


		update |= picked.receive_damage(brute_per_part, burn_per_part, stamina_per_part, FALSE, required_status, wound_bonus = CANT_WOUND) // disabling wounds from these for now cuz your entire body snapping cause your heart stopped would suck

		brute	= round(brute - (picked.brute_dam - brute_was), DAMAGE_PRECISION)
		burn	= round(burn - (picked.burn_dam - burn_was), DAMAGE_PRECISION)
		stamina = round(stamina - (picked.stamina_dam - stamina_was), DAMAGE_PRECISION)

		parts -= picked
	if(updating_health)
		updatehealth()
	if(update)
		update_damage_overlays()
	update_stamina()

///Returns a list of bodyparts with wounds (in case someone has a wound on an otherwise fully healed limb)
/mob/living/carbon/proc/get_wounded_bodyparts(brute = FALSE, burn = FALSE, stamina = FALSE, status)
	var/list/obj/item/bodypart/parts = list()
	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		if(LAZYLEN(BP.wounds))
			parts += BP
	return parts
