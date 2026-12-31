/datum/component/changeling_evolution
	var/datum/antagonist/changeling/changeling
	var/applied_damage_resistance = 0
	var/applied_stun_mod = 1
	var/acid_damage = 15
	var/heal_per_second = 0.5

/datum/component/changeling_evolution/Initialize(changeling_ref)
	. = ..()
	if(!ishuman(parent) || !changeling_ref)
		return COMPONENT_INCOMPATIBLE
	changeling = changeling_ref
	RegisterSignal(parent, COMSIG_CARBON_ATTACKED_BY, PROC_REF(on_attacked_by))
	RegisterSignal(parent, COMSIG_ATOM_ATTACK_HAND, PROC_REF(on_attack_hand))
	RegisterSignal(parent, COMSIG_LIVING_BIOLOGICAL_LIFE, PROC_REF(on_life))
	RegisterSignal(parent, COMSIG_PARENT_QDELETING, PROC_REF(on_parent_deleting))
	refresh_evolution()

/datum/component/changeling_evolution/UnregisterFromParent()
	UnregisterSignal(parent, list(
		COMSIG_CARBON_ATTACKED_BY,
		COMSIG_ATOM_ATTACK_HAND,
		COMSIG_LIVING_BIOLOGICAL_LIFE,
		COMSIG_PARENT_QDELETING,
	))
	restore_physiology()
	return ..()

/datum/component/changeling_evolution/Destroy(force, silent)
	changeling = null
	return ..()

/datum/component/changeling_evolution/proc/on_parent_deleting(datum/source)
	SIGNAL_HANDLER
	qdel(src)

/datum/component/changeling_evolution/proc/get_stage_data()
	if(!changeling || QDELETED(changeling))
		return null
	return changeling.get_evolution_stage_data(changeling.evolution_stage + 1)

/datum/component/changeling_evolution/proc/restore_physiology()
	var/mob/living/carbon/human/host = parent
	if(!ishuman(host))
		return
	host.physiology.damage_resistance -= applied_damage_resistance
	if(applied_stun_mod)
		host.physiology.stun_mod /= applied_stun_mod
	applied_damage_resistance = 0
	applied_stun_mod = 1

/datum/component/changeling_evolution/proc/refresh_evolution()
	var/list/stage_data = get_stage_data()
	var/mob/living/carbon/human/host = parent
	if(!stage_data || !ishuman(host))
		return
	var/resistance = stage_data["resistance"]
	var/new_damage_resistance = resistance
	var/new_stun_mod = 1 - resistance / 100
	host.physiology.damage_resistance += new_damage_resistance - applied_damage_resistance
	if(applied_stun_mod)
		host.physiology.stun_mod /= applied_stun_mod
	host.physiology.stun_mod *= new_stun_mod
	applied_damage_resistance = new_damage_resistance
	applied_stun_mod = new_stun_mod

/datum/component/changeling_evolution/proc/on_life(datum/source, delta_time, times_fired)
	SIGNAL_HANDLER
	var/list/stage_data = get_stage_data()
	if(!stage_data)
		return
	var/mob/living/carbon/human/host = parent
	if(host.stat == DEAD)
		return
	if(stage_data["apex"] && host.on_fire)
		return
	var/regen_multiplier = stage_data["regen"]
	if(!regen_multiplier)
		return
	var/heal_amount = heal_per_second * regen_multiplier * delta_time
	host.adjustBruteLoss(-heal_amount)
	host.adjustFireLoss(-heal_amount)

/datum/component/changeling_evolution/proc/on_attacked_by(datum/source, obj/item/weapon, mob/living/attacker, obj/item/bodypart/affecting)
	SIGNAL_HANDLER
	if(!can_retaliate(attacker))
		return
	var/mob/living/carbon/attacker_carbon = attacker
	INVOKE_ASYNC(src, PROC_REF(retaliate), attacker, attacker_carbon.get_holding_bodypart_of_item(weapon))

/datum/component/changeling_evolution/proc/on_attack_hand(datum/source, mob/user)
	SIGNAL_HANDLER
	if(!can_retaliate(user))
		return
	var/mob/living/carbon/attacker_carbon = user
	INVOKE_ASYNC(src, PROC_REF(retaliate), user, attacker_carbon.get_active_hand())

/datum/component/changeling_evolution/proc/can_retaliate(mob/living/attacker)
	var/mob/living/carbon/human/host = parent
	if(!ishuman(attacker) || QDELETED(attacker) || attacker == host || QDELETED(host))
		return FALSE
	if(host.stat == DEAD || attacker.stat == DEAD || attacker.a_intent != INTENT_HARM)
		return FALSE
	var/list/stage_data = get_stage_data()
	return stage_data && (stage_data["acid_blood"] || stage_data["rip_chance"] > 0)

/datum/component/changeling_evolution/proc/pick_limb_to_tear(mob/living/carbon/human/attacker, target_head)
	if(target_head && !HAS_TRAIT(attacker, TRAIT_NODECAP))
		// Обычный can_dismembered() головы требует глубокого крита, а ответный удар возможен и по здоровому нападающему.
		var/obj/item/bodypart/head/head = attacker.get_bodypart(BODY_ZONE_HEAD)
		if(head?.dismemberable && head.owner == attacker)
			return head
	var/list/limbs = list()
	for(var/obj/item/bodypart/part as anything in attacker.bodyparts)
		if(QDELETED(part) || !part.dismemberable || part.owner != attacker)
			continue
		switch(part.body_zone)
			if(BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG, BODY_ZONE_TAIL)
				limbs += part
	return length(limbs) ? pick(limbs) : null

/datum/component/changeling_evolution/proc/retaliate(mob/living/carbon/human/attacker, obj/item/bodypart/attacking_part)
	if(QDELETED(src) || QDELETED(attacker) || !can_retaliate(attacker))
		return
	if(attacking_part && (QDELETED(attacking_part) || !(attacking_part in attacker.bodyparts)))
		attacking_part = null
	var/list/stage_data = get_stage_data()
	if(stage_data["acid_blood"])
		splash_acid(attacker, attacking_part)
	var/rip_chance = stage_data["rip_chance"]
	if(!rip_chance || QDELETED(src) || QDELETED(attacker) || attacker.stat == DEAD || HAS_TRAIT(attacker, TRAIT_NODISMEMBER))
		return
	// Один бросок на удар: шанс обезглавливания не зависит от стадии и числа оставшихся конечностей.
	var/roll = rand(1, 100)
	if(roll > rip_chance)
		return
	var/obj/item/bodypart/target_part = pick_limb_to_tear(attacker, roll <= changeling.evolution_head_rip_chance)
	if(target_part)
		tear_off_limb(attacker, target_part)

/datum/component/changeling_evolution/proc/splash_acid(mob/living/carbon/human/attacker, obj/item/bodypart/attacking_part)
	var/mob/living/carbon/human/host = parent
	attacker.apply_damage(acid_damage, BURN, attacking_part)
	attacker.visible_message(
		span_danger("Кислотная кровь [host] брызжет на [attacker]!"),
		span_userdanger("Кислотная кровь врага обжигает вас в ответ на удар!"),
	)
	log_combat(host, attacker, "splashed acid blood on", attacking_part)

/datum/component/changeling_evolution/proc/tear_off_limb(mob/living/carbon/human/attacker, obj/item/bodypart/target_part)
	var/mob/living/carbon/human/host = parent
	var/limb_name = target_part.ru_name_y
	var/log_name = target_part.name
	if(!target_part.dismember())
		return
	attacker.visible_message(
		span_danger("[host] ответным ударом отрывает [attacker] [limb_name]!"),
		span_userdanger("Ответным ударом вам отрывает [limb_name]!"),
	)
	playsound(get_turf(attacker), 'sound/effects/splat.ogg', 60, TRUE)
	log_combat(host, attacker, "tore off [log_name] with evolution retaliation")
