/mob/living/carbon/human/getarmor(def_zone, type)
	if(HAS_TRAIT(src, TRAIT_ARMOR_BROKEN)) //trait that makes it act as if you have no armor at all, you take natural damage from all sources
		return FALSE
	var/armorval = 0
	var/organnum = 0

	if(def_zone)
		if(isbodypart(def_zone))
			var/obj/item/bodypart/bp = def_zone
			if(bp.body_part)
				return checkarmor(def_zone, type)
		var/obj/item/bodypart/affecting = get_bodypart(ran_zone(def_zone))
		return checkarmor(affecting, type)
		//If a specific bodypart is targetted, check how that bodypart is protected and return the value.

	//If you don't specify a bodypart, it checks ALL your bodyparts for protection, and averages out the values
	for(var/X in bodyparts)
		var/obj/item/bodypart/BP = X
		armorval += checkarmor(BP, type)
		organnum++
	return (armorval/max(organnum, 1))

/mob/living/carbon/human/proc/checkarmor(obj/item/bodypart/def_zone, d_type)
	if(!d_type || !def_zone)
		return FALSE
	var/protection = 0
	var/superheavy_bonus = 0
	var/coverage_flags = zone2body_parts_covered_complicated(def_zone.get_clothing_zone()) | def_zone.body_part
	var/list/body_parts = list(head, wear_mask, wear_suit, w_uniform, w_underwear, w_socks, w_shirt, back, gloves, wrists, shoes, belt, s_store, glasses, ears, ears_extra, wear_id, wear_neck) //Everything but pockets. Pockets are l_store and r_store. (if pockets were allowed, putting something armored, gloves or hats for example, would double up on the armor) //skyrat edit
	body_parts += w_top
	for(var/bp in body_parts)
		if(!bp)
			continue
		if(istype(bp, /obj/item/clothing))
			var/obj/item/clothing/C = bp
			if(C.body_parts_covered & coverage_flags && istype(C.armor, /datum/armor))
				var/rating = C.armor.getRating(d_type)
				if(isnum(rating))
					protection += rating
					if(C.superheavy_expanded && mob_weight == MOB_WEIGHT_HEAVY_SUPER && (d_type == MELEE || d_type == BULLET || d_type == LASER))
						var/size_bonus = round(max(get_size(src) - 1, 0) * SUPERHEAVY_ARMOR_BONUS)
						superheavy_bonus += min(size_bonus, SUPERHEAVY_ARMOR_MAX_BONUS)
	if(physiology?.armor)
		var/phys_rating = physiology.armor.getRating(d_type)
		if(isnum(phys_rating))
			protection += phys_rating
	if(mob_weight == MOB_WEIGHT_HEAVY_SUPER && (d_type == MELEE || d_type == BULLET || d_type == LASER))
		for(var/obj/item/implant/superheavy/defense/module in implants)
			if(module.active_until > world.time)
				superheavy_bonus += SUPERHEAVY_ARMOR_BONUS
				break
	protection += min(superheavy_bonus, SUPERHEAVY_ARMOR_MAX_BONUS)
	return protection

///Get all the clothing on a specific body part
/mob/living/carbon/human/proc/clothingonpart(obj/item/bodypart/def_zone)
	var/list/covering_part = list()
	var/coverage_flags = zone2body_parts_covered_complicated(def_zone?.get_clothing_zone()) | def_zone?.body_part
	var/list/body_parts = list(head, wear_mask, wear_suit, w_uniform, back, gloves, shoes, belt, s_store, glasses, ears, wear_id, wear_neck) //Everything but pockets. Pockets are l_store and r_store. (if pockets were allowed, putting something armored, gloves or hats for example, would double up on the armor)
	for(var/bp in body_parts)
		if(!bp)
			continue
		if(bp && istype(bp , /obj/item/clothing))
			var/obj/item/clothing/C = bp
			if(C.body_parts_covered & coverage_flags)
				covering_part += C
	return covering_part

/mob/living/carbon/human/on_hit(obj/item/projectile/P)
	if(dna && dna.species)
		dna.species.on_hit(P, src)


/mob/living/carbon/human/bullet_act(obj/item/projectile/P, def_zone, piercing_hit = FALSE)
	// Активный сандевистан с шансом уклоняет от любого проджектайла.
	if(try_sandevistan_dodge(P))
		return BULLET_ACT_FORCE_PIERCE
	if(dna && dna.species)
		var/spec_return = dna.species.bullet_act(P, src)
		if(spec_return)
			return spec_return

	if(mind) //martial art stuff
		if(mind.martial_art && mind.martial_art.can_use(src)) //Some martial arts users can deflect projectiles!
			var/martial_art_result = mind.martial_art.on_projectile_hit(src, P, def_zone, piercing_hit)
			if(!(martial_art_result == BULLET_ACT_HIT))
				return martial_art_result
	return ..()

/// Если у человека стоит активный сандевистан, с шансом уклоняется от проджектайла (возвращает TRUE).
/mob/living/carbon/human/proc/try_sandevistan_dodge(obj/item/projectile/P)
	var/obj/item/organ/cyberimp/brain/sandevistan/S = getorganslot(ORGAN_SLOT_BRAIN_SANDEVISTAN)
	if(!istype(S) || !S.active)
		return FALSE
	if(!prob(S.projectile_dodge_chance))
		return FALSE
	playsound(get_turf(src), pick('sound/weapons/bulletflyby.ogg', 'sound/weapons/bulletflyby2.ogg', 'sound/weapons/bulletflyby3.ogg'), 75, TRUE)
	balloon_alert_to_viewers("[src] уклоняется от снаряда!", "Вы уклоняетесь от снаряда!")
	return TRUE

/mob/living/carbon/human/proc/check_martial_melee_block()
	if(mind)
		if(mind.martial_art && prob(mind.martial_art.block_chance) && mind.martial_art.can_use(src) && throw_mode && !incapacitated(FALSE, TRUE))
			return TRUE
	return FALSE

/mob/living/carbon/human/hitby(atom/movable/AM, skipcatch = FALSE, hitpush = TRUE, blocked = FALSE, datum/thrownthing/throwingdatum)
	if(dna?.species)
		var/spec_return = dna.species.spec_hitby(AM, src)
		if(spec_return)
			return spec_return
	return ..()

/mob/living/carbon/human/grabbedby(mob/living/carbon/user, supress_message = 0)
	if(user == src && pulling && !pulling.anchored && grab_state >= GRAB_AGGRESSIVE && (HAS_TRAIT(src, TRAIT_FAT)) && ismonkey(pulling))
		devour_mob(pulling)
	else
		..()

/mob/living/carbon/human/grippedby(mob/living/user, instant = FALSE)
	if(w_uniform)
		w_uniform.add_fingerprint(user)
	..()


/mob/living/carbon/human/attacked_by(obj/item/I, mob/living/user, attackchain_flags = NONE, damage_multiplier = 1)
	if(!I || !user)
		return FALSE

	var/obj/item/bodypart/affecting
	if(user == src)
		affecting = get_bodypart(check_zone(user.zone_selected)) //stabbing yourself always hits the right target
	else
		affecting = get_bodypart(ran_zone(user.zone_selected))
	var/target_area = parse_zone(check_zone(user.zone_selected)) //our intended target

	SEND_SIGNAL(I, COMSIG_ITEM_ATTACK_ZONE, src, user, affecting)

	SSblackbox.record_feedback("nested tally", "item_used_for_combat", 1, list("[I.force]", "[I.type]"))
	SSblackbox.record_feedback("tally", "zone_targeted", 1, target_area)

	// the attacked_by code varies among species
	return dna.species.spec_attacked_by(I, user, affecting, a_intent, src, attackchain_flags, damage_multiplier)

/mob/living/carbon/human/attack_hulk(mob/living/carbon/human/user, does_attack_animation = FALSE)
	if(user.a_intent == INTENT_HARM)
		. = ..(user, TRUE)
		if(.)
			return
		var/hulk_verb_continous = "smashes"
		var/hulk_verb_simple = "smash"
		if(prob(50))
			hulk_verb_continous = "pummels"
			hulk_verb_simple = "pummel"
		playsound(loc, user.dna.species.attack_sound, 25, 1, -1)
		visible_message(span_danger("[user] [hulk_verb_continous] [src]!"), \
						span_userdanger("[user] [hulk_verb_continous] you!"), null, COMBAT_MESSAGE_RANGE, null, user,
						span_danger("You [hulk_verb_simple] [src]!"))
		apply_damage(15, BRUTE, wound_bonus=10)
		return TRUE

/mob/living/carbon/human/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	. = ..()
	if(.) //To allow surgery to return properly.
		return
	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		dna.species.spec_attack_hand(H, src, null, act_intent, unarmed_attack_flags)

/mob/living/carbon/human/attack_paw(mob/living/carbon/monkey/M)
	if(!M.CheckActionCooldown(CLICK_CD_MELEE))
		return
	M.DelayNextAction()
	var/dam_zone = pick(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	var/obj/item/bodypart/affecting = get_bodypart(ran_zone(dam_zone))
	if(!affecting)
		affecting = get_bodypart(BODY_ZONE_CHEST)
	if(M.a_intent == INTENT_HELP)
		return ..() //shaking

	if(M.a_intent == INTENT_DISARM) //Always drop item in hand, if no item, get stunned instead.
		var/obj/item/I = get_active_held_item()
		if(I && dropItemToGround(I))
			playsound(loc, 'sound/weapons/slash.ogg', 25, 1, -1)
			visible_message(span_danger("[M] разоружает [src]!"), \
					span_userdanger("[M] разоружил вас!"), null, COMBAT_MESSAGE_RANGE, null, M,
					span_danger("Вы разоружили [src]!"))
		else if(!M.client || prob(5)) // only natural monkeys get to stun reliably, (they only do it occasionaly)
			playsound(loc, 'sound/weapons/pierce.ogg', 25, 1, -1)
			DefaultCombatKnockdown(100)
			log_combat(M, src, "tackled")
			visible_message(span_danger("[M] повалил [src]!"), \
				span_userdanger("[M] повалил вас!"), null, COMBAT_MESSAGE_RANGE, null, M,
				span_danger("Вы повалили [src]!"))

	if(M.limb_destroyer)
		dismembering_strike(M, affecting.body_zone)

	if(can_inject(M, 1, affecting))//Thick suits can stop monkey bites.
		if(..()) //successful monkey bite, this handles disease contraction.
			var/damage = rand(1, 3)
			apply_damage(damage, BRUTE, affecting, run_armor_check(affecting, MELEE))
		return TRUE

/mob/living/carbon/human/attack_alien(mob/living/carbon/alien/humanoid/M)
	. = ..()
	if(!.)
		return
	if(M.a_intent == INTENT_HARM)
		if (w_uniform)
			w_uniform.add_fingerprint(M)
		var/damage = prob(90) ? M.meleeSlashHumanPower : 0
		if(!damage)
			playsound(loc, 'sound/weapons/slashmiss.ogg', 50, 1, -1)
			visible_message(span_danger("[M] has lunged at [src]!"), \
				span_userdanger("[M] has lunged at you!"), target = M, \
				target_message = span_danger("You have lunged at [src]!"))
			return FALSE
		var/obj/item/bodypart/affecting = get_bodypart(ran_zone(M.zone_selected))
		if(!affecting)
			affecting = get_bodypart(BODY_ZONE_CHEST)
		var/armor_block = run_armor_check(affecting, MELEE, null, null,10)

		playsound(loc, 'sound/weapons/slice.ogg', 25, 1, -1)
		visible_message(span_danger("[M] has slashed at [src]!"), \
			span_userdanger("[M] has slashed at you!"), target = M, \
			target_message = span_danger("You have slashed at [src]!"))
		log_combat(M, src, "attacked")
		if(!dismembering_strike(M, M.zone_selected)) //Dismemberment successful
			return TRUE
		apply_damage(damage, BRUTE, affecting, armor_block)

	if(M.a_intent == INTENT_DISARM) //Always drop item in hand, if no item, get stun instead.
		var/obj/item/I = get_active_held_item()
		if(I && dropItemToGround(I))
			playsound(loc, 'sound/weapons/slash.ogg', 25, 1, -1)
			visible_message(span_danger("[M] has disarmed [src]!"), \
					span_userdanger("[M] has disarmed you!"), target = M, \
					target_message = span_danger("You have disarmed [src]!"))
		else
			playsound(loc, 'sound/weapons/pierce.ogg', 25, 1, -1)
			DefaultCombatKnockdown(M.meleeKnockdownPower)
			log_combat(M, src, "tackled")
			visible_message(span_danger("[M] has tackled down [src]!"), \
				span_userdanger("[M] has tackled you down!"), target = M, \
				target_message = span_danger("You have tackled down [src]!"))

/mob/living/carbon/human/attack_larva(mob/living/carbon/alien/larva/L)
	. = ..()
	if(!.) //unsuccessful larva bite.
		return
	var/damage = rand(1, 3)
	if(stat != DEAD)
		L.amount_grown = min(L.amount_grown + damage, L.max_grown)
		var/obj/item/bodypart/affecting = get_bodypart(ran_zone(L.zone_selected))
		if(!affecting)
			affecting = get_bodypart(BODY_ZONE_CHEST)
		var/armor_block = run_armor_check(affecting, MELEE)
		apply_damage(damage, BRUTE, affecting, armor_block)


/mob/living/carbon/human/attack_animal(mob/living/simple_animal/M)
	. = ..()
	if(.)
		var/damage = .
		var/dam_zone = dismembering_strike(M, pick(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
		if(!dam_zone) //Dismemberment successful
			return TRUE
		var/obj/item/bodypart/affecting = get_bodypart(ran_zone(dam_zone))
		if(!affecting)
			affecting = get_bodypart(BODY_ZONE_CHEST)
		var/armor = run_armor_check(affecting, MELEE, armour_penetration = M.armour_penetration)
		apply_damage(damage, M.melee_damage_type, affecting, armor, wound_bonus = M.wound_bonus, bare_wound_bonus = M.bare_wound_bonus, sharpness = M.sharpness)

/mob/living/carbon/human/attack_slime(mob/living/simple_animal/slime/M)
	. = ..()
	if(!.) //unsuccessful slime attack
		return
	var/damage = rand(5, 25)
	var/wound_mod = -45 // 25^1.4=90, 90-45=45
	if(M.is_adult)
		damage = rand(10, 35)
		wound_mod = -90 // 35^1.4=145, 145-90=55

	var/dam_zone = dismembering_strike(M, pick(BODY_ZONE_HEAD, BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG))
	if(!dam_zone) //Dismemberment successful
		return TRUE

	var/obj/item/bodypart/affecting = get_bodypart(ran_zone(dam_zone))
	if(!affecting)
		affecting = get_bodypart(BODY_ZONE_CHEST)
	var/armor_block = run_armor_check(affecting, MELEE)
	apply_damage(damage, BRUTE, affecting, armor_block, wound_bonus=wound_mod)


/mob/living/carbon/human/ex_act(severity, target, origin)
	if(TRAIT_BOMBIMMUNE in dna.species.species_traits)
		return
	..()
	if (!severity || QDELETED(src))
		return
	var/brute_loss = 0
	var/burn_loss = 0
	var/bomb_armor = getarmor(null, BOMB)

	//200 max knockdown for EXPLODE_HEAVY
	//160 max knockdown for EXPLODE_LIGHT

	switch (severity)
		if (EXPLODE_DEVASTATE)
			if(bomb_armor < EXPLODE_GIB_THRESHOLD) //gibs the mob if their bomb armor is lower than EXPLODE_GIB_THRESHOLD
				var/datum/explosion/exp_gib = origin
				if(istype(exp_gib) && exp_gib.explosion_attacker && exp_gib.explosion_attacker != src)
					log_combat(exp_gib.explosion_attacker, src, "gibbed with explosion", exp_gib.explosion_source)
				for(var/I in contents)
					var/atom/A = I
					if(!QDELETED(A))
						A.ex_act(severity)
				if(istype(origin, /datum/explosion))
					gib(was_explosion = origin)
				else
					gib()
				return
			else
				brute_loss = 500
				var/atom/throw_target = get_edge_target_turf(src, get_dir(src, get_step_away(src, src)))
				throw_at(throw_target, 200, 4)
				damage_clothes(400 - bomb_armor, BRUTE, BOMB)

		if (EXPLODE_HEAVY)
			brute_loss = 60
			burn_loss = 60
			if(bomb_armor)
				brute_loss = 30*(2 - round(bomb_armor*0.01, 0.05))
				burn_loss = brute_loss				//damage gets reduced from 120 to up to 60 combined brute+burn
			damage_clothes(200 - bomb_armor, BRUTE, BOMB)
			if (!istype(ears, /obj/item/clothing/ears/earmuffs))
				adjustEarDamage(30, 120)
			Unconscious(20)							//short amount of time for follow up attacks against elusive enemies like wizards
			Knockdown((200 - (bomb_armor * 1.6)) / 4) 	//between ~1 and ~5 seconds of knockdown depending on bomb armor
			adjustStaminaLoss(brute_loss)

		if(EXPLODE_LIGHT)
			brute_loss = 30
			if(bomb_armor)
				brute_loss = 15*(2 - round(bomb_armor*0.01, 0.05))
			damage_clothes(max(50 - bomb_armor, 0), BRUTE, BOMB)
			if (!istype(ears, /obj/item/clothing/ears/earmuffs))
				adjustEarDamage(15,60)
			Knockdown((160 - (bomb_armor * 1.6)) / 4)		//100 bomb armor will prevent knockdown altogether
			adjustStaminaLoss(brute_loss)

	take_overall_damage(brute_loss,burn_loss)

	var/datum/explosion/exp = origin
	if(istype(exp) && exp.explosion_attacker && exp.explosion_attacker != src)
		log_combat(exp.explosion_attacker, src, "exploded", exp.explosion_source, "наносит [brute_loss + burn_loss] урона")

	//attempt to dismember bodyparts
	if(severity <= 2 || !bomb_armor)
		var/max_limb_loss = round(4/severity) //so you don't lose four limbs at severity 3.
		for(var/X in bodyparts)
			var/obj/item/bodypart/BP = X
			if(prob(50/severity) && !prob(getarmor(BP, BOMB)) && BP.body_zone != BODY_ZONE_HEAD && BP.body_zone != BODY_ZONE_CHEST)
				BP.brute_dam = BP.max_damage
				BP.dismember()
				max_limb_loss--
				if(!max_limb_loss)
					break


/mob/living/carbon/human/blob_act(obj/structure/blob/B)
	if(stat == DEAD)
		return
	show_message("<span class='userdanger'>Блоб атакует вас!</span>")
	var/dam_zone = pick(BODY_ZONE_CHEST, BODY_ZONE_PRECISE_L_HAND, BODY_ZONE_PRECISE_R_HAND, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	var/obj/item/bodypart/affecting = get_bodypart(ran_zone(dam_zone))
	apply_damage(rand(15, 30), BRUTE, affecting, run_armor_check(affecting, MELEE))


///Calculates the siemens coeff based on clothing and species, can also restart hearts.
/mob/living/carbon/human/electrocute_act(shock_damage, source, siemens_coeff = 1, flags = NONE)
	//Calculates the siemens coeff based on clothing. Completely ignores the arguments
	if(flags & SHOCK_TESLA) //I hate this entire block. This gets the siemens_coeff for tesla shocks
		if(gloves && gloves.siemens_coefficient <= 0)
			siemens_coeff -= 0.5
		if(wear_suit)
			if(wear_suit.siemens_coefficient == -1)
				siemens_coeff -= 1
			else if(wear_suit.siemens_coefficient <= 0)
				siemens_coeff -= 0.95
		siemens_coeff = max(siemens_coeff, 0)
	else if(!(flags & SHOCK_NOGLOVES)) //This gets the siemens_coeff for all non tesla shocks
		if(gloves)
			siemens_coeff *= gloves.siemens_coefficient
	siemens_coeff *= physiology.siemens_coeff
	. = ..()
	//Don't go further if the shock was blocked/too weak.
	if(!.)
		return
	//Note we both check that the user is in cardiac arrest and can actually heartattack
	//If they can't, they're missing their heart and this would runtime
	if(undergoing_cardiac_arrest() && can_heartattack() && !(flags & SHOCK_ILLUSION))
		if(shock_damage * siemens_coeff >= 1 && prob(25))
			var/obj/item/organ/heart/heart = getorganslot(ORGAN_SLOT_HEART)
			if(heart.Restart() && stat == CONSCIOUS)
				to_chat(src, "<span class='notice'>Вы чувствуете, как ваше сердце забилось вновь!</span>")
	electrocution_animation(40)

/mob/living/carbon/human/emp_act(severity)
	. = ..()
	if(. & EMP_PROTECT_CONTENTS)
		return
	dna.species.spec_emp_act(src, severity)
	var/informed = FALSE
	if(isrobotic(src))
		apply_status_effect(/datum/status_effect/robotic_emp, severity / 20)
	severity *= 0.5
	var/do_not_stun = FALSE
	if(HAS_TRAIT(src, TRAIT_ROBOTIC_ORGANISM))
		hud_used?.coolant_display.jam(round(severity / 10, 1))	//Messes up the cooling system readout.
		severity *= 0.5 //Robotpeople take less limb damage, but instead suffer system corruption (see carbon emp_act)
		severity *= 0.5
		do_not_stun = TRUE
		if(synth_radio)
			synth_radio.start_jamming()
			to_chat(src, span_danger("ВНИМАНИЕ: радиопомехи! Встроенная радиосистема искажает сигнал."))
		if(synth_battery)
			synth_battery.use(synth_battery.charge * 0.4)
			synth_battery.update_icon()
			sync_synth_nutrition()
		else
			adjust_nutrition(-NUTRITION_LEVEL_FULL * 0.4)
		refresh_synth_battery_state()
		start_synth_emp_drain()
		Stun(4 SECONDS, TRUE, TRUE)
		emote("robotic_scream")
		do_sparks(8, TRUE, src)
		Jitter(200)
		do_jitter_animation(jitteriness)
		electrocution_animation(40)
	for(var/obj/item/bodypart/L in src.bodyparts)
		if(L.is_robotic_limb())
			if(!informed)
				// BLUEMOON ADD START
				if(HAS_TRAIT(src, TRAIT_ROBOTIC_ORGANISM))
					to_chat(src, "<span class='userdanger'>Alert: перегрузка конечностей.</span>")
				else
				// BLUEMOON ADD END
					to_chat(src, "<span class='userdanger'>Вы ощущаете острую боль от перегрузки вашей роботизированной конечности.</span>")
				informed = TRUE
			L.receive_damage(0,severity/10)
			if(!do_not_stun)	//Tiny bit better than checking for the trait another six times in succession
				Stun(severity*2)

/mob/living/carbon/human/proc/start_synth_emp_drain()
	var/total_percent = rand(2, 20)
	var/ticks = rand(2, 20)
	synth_emp_drain_tick(total_percent / ticks, ticks)

/mob/living/carbon/human/proc/synth_emp_drain_tick(percent, ticks_left)
	if(QDELETED(src) || stat == DEAD || ticks_left <= 0)
		return
	if(synth_battery)
		synth_battery.use(synth_battery.charge * percent / 100)
		synth_battery.update_icon()
		sync_synth_nutrition()
	else
		adjust_nutrition(-NUTRITION_LEVEL_FULL * percent / 100)
	refresh_synth_battery_state()
	addtimer(CALLBACK(src, PROC_REF(synth_emp_drain_tick), percent, ticks_left - 1), 1 SECONDS)

/mob/living/carbon/human/acid_act(acidpwr, acid_volume, bodyzone_hit)
	var/list/damaged = list()
	var/list/inventory_items_to_kill = list()
	var/acidity = acidpwr * min(acid_volume*0.005, 0.1)
	//HEAD//
	if(!bodyzone_hit || bodyzone_hit == BODY_ZONE_HEAD) //only if we didn't specify a zone or if that zone is the head.
		var/obj/item/clothing/head_clothes = null
		if(glasses)
			head_clothes = glasses
		if(wear_mask)
			head_clothes = wear_mask
		if(wear_neck)
			head_clothes = wear_neck
		if(head)
			head_clothes = head
		if(head_clothes)
			if(!(head_clothes.resistance_flags & UNACIDABLE))
				head_clothes.acid_act(acidpwr, acid_volume)
				update_inv_glasses()
				update_inv_wear_mask()
				update_inv_neck()
				update_inv_head()
			else
				to_chat(src, "<span class='notice'>Ваша одежда - [head_clothes.name] - защищает ваше лицо и голову от кислоты!</span>")
		else
			. = get_bodypart(BODY_ZONE_HEAD)
			if(.)
				damaged += .
			if(ears)
				inventory_items_to_kill += ears

	//CHEST//
	if(!bodyzone_hit || bodyzone_hit == BODY_ZONE_CHEST)
		var/obj/item/clothing/chest_clothes = null
		if(w_uniform)
			chest_clothes = w_uniform
		if(wear_suit && (wear_suit.body_parts_covered & CHEST))
			chest_clothes = wear_suit
		if(chest_clothes)
			if(!(chest_clothes.resistance_flags & UNACIDABLE))
				chest_clothes.acid_act(acidpwr, acid_volume)
				update_inv_w_uniform()
				update_inv_wear_suit()
			else
				to_chat(src, "<span class='notice'>Ваша одежда - [chest_clothes.name] - защищает ваше тело от кислоты!</span>")
		else
			. = get_bodypart(BODY_ZONE_CHEST)
			if(.)
				damaged += .
			if(wear_id)
				inventory_items_to_kill += wear_id
			if(r_store)
				inventory_items_to_kill += r_store
			if(l_store)
				inventory_items_to_kill += l_store
			if(s_store)
				inventory_items_to_kill += s_store


	//ARMS & HANDS//
	if(!bodyzone_hit || bodyzone_hit == BODY_ZONE_L_ARM || bodyzone_hit == BODY_ZONE_R_ARM)
		var/obj/item/clothing/arm_clothes = null
		if(w_uniform && ((w_uniform.body_parts_covered & HANDS) || (w_uniform.body_parts_covered & ARMS)))
			arm_clothes = w_uniform
		if(gloves && ((gloves.body_parts_covered & HANDS) || (gloves.body_parts_covered & ARMS)))
			arm_clothes = gloves //gloves (incl. MOD gauntlets) are the outer layer over the uniform's arms
		if(wear_suit && ((wear_suit.body_parts_covered & HANDS) || (wear_suit.body_parts_covered & ARMS)))
			arm_clothes = wear_suit

		if(arm_clothes)
			if(!(arm_clothes.resistance_flags & UNACIDABLE))
				arm_clothes.acid_act(acidpwr, acid_volume)
				update_inv_gloves()
				update_inv_w_uniform()
				update_inv_wear_suit()
			else
				to_chat(src, "<span class='notice'>Ваша одежда - [arm_clothes.name] - защищает ваши руки от кислоты!</span>")
		else
			. = get_bodypart(BODY_ZONE_R_ARM)
			if(.)
				damaged += .
			. = get_bodypart(BODY_ZONE_L_ARM)
			if(.)
				damaged += .


	// Нижняя опора: хвост закрывается одеждой на теле.
	if(!bodyzone_hit || bodyzone_hit == BODY_ZONE_L_LEG || bodyzone_hit == BODY_ZONE_R_LEG || bodyzone_hit == "feet")
		var/obj/item/clothing/leg_clothes = null
		var/lower_body_coverage = HAS_TRAIT(src, TRAIT_NAGA_ANATOMY) ? CHEST : (FEET | (bodyzone_hit != "feet" ? LEGS : NONE))
		if(w_uniform && (w_uniform.body_parts_covered & lower_body_coverage))
			leg_clothes = w_uniform
		if(shoes && (shoes.body_parts_covered & lower_body_coverage))
			leg_clothes = shoes
		if(wear_suit && (wear_suit.body_parts_covered & lower_body_coverage))
			leg_clothes = wear_suit
		if(leg_clothes)
			if(!(leg_clothes.resistance_flags & UNACIDABLE))
				leg_clothes.acid_act(acidpwr, acid_volume)
				update_inv_shoes()
				update_inv_w_uniform()
				update_inv_wear_suit()
			else
				to_chat(src, span_notice("Ваша одежда - [leg_clothes.name] - защищает ваш[HAS_TRAIT(src, TRAIT_NAGA_ANATOMY) ? " хвост" : "и ноги"] от кислоты!"))
		else
			. = get_bodypart(BODY_ZONE_R_LEG)
			if(.)
				damaged |= .
			. = get_bodypart(BODY_ZONE_L_LEG)
			if(.)
				damaged |= .


	//DAMAGE//
	for(var/obj/item/bodypart/affecting in damaged)
		affecting.receive_damage(acidity, 2*acidity)

		if(affecting.name == BODY_ZONE_HEAD)
			if(prob(min(acidpwr*acid_volume/10, 90))) //Applies disfigurement
				affecting.receive_damage(acidity, 2*acidity)
				if(!HAS_TRAIT(src, TRAIT_ROBOTIC_ORGANISM)) // BLUEMOON ADD - роботы не кричат от боли
					emote("scream")
				facial_hair_style = "Shaved"
				hair_style = "Bald"
				update_hair()
				ADD_TRAIT(src, TRAIT_DISFIGURED, TRAIT_GENERIC)

		update_damage_overlays()

	//MELTING INVENTORY ITEMS//
	//these items are all outside of armour visually, so melt regardless.
	if(!bodyzone_hit)
		if(back)
			inventory_items_to_kill += back
		if(belt)
			inventory_items_to_kill += belt

		inventory_items_to_kill += held_items

	for(var/obj/item/I in inventory_items_to_kill)
		I.acid_act(acidpwr, acid_volume)
	return TRUE

/mob/living/carbon/human/singularity_act()
	var/gain = 20
	if(mind)
		if((mind.assigned_role == "Station Engineer") || (mind.assigned_role == "Chief Engineer") )
			gain = 100
		if(HAS_TRAIT(mind, TRAIT_CLOWN_MENTALITY))
			gain = rand(-300, 300)
	investigate_log("([key_name(src)]) has been consumed by the singularity.", INVESTIGATE_SINGULO) //Oh that's where the clown ended up!
	gib()
	return(gain)

/mob/living/carbon/human/help_shake_act(mob/living/carbon/M)
	if(!istype(M))
		return

	if(health >= 0)
		if(src == M)
			if(has_status_effect(STATUS_EFFECT_CHOKINGSTRAND))
				to_chat(src, "<span class='notice'>You attempt to remove the durathread strand from around your neck.</span>")
				if(do_after(src, 3.5 SECONDS, src))
					to_chat(src, "<span class='notice'>You succesfuly remove the durathread strand.</span>")
					remove_status_effect(STATUS_EFFECT_CHOKINGSTRAND)
				return
			var/to_send = "<div class='info'>"
			visible_message("<span class='notice'>[src] осматривает себя.</span>","")
			to_send += "<span class='notice'><center><b>Вы осматриваете себя</b></span></center><hr>"

			var/list/missing = list(BODY_ZONE_HEAD, BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
			var/naga_anatomy = HAS_TRAIT(src, TRAIT_NAGA_ANATOMY)
			if(naga_anatomy)
				missing -= BODY_ZONE_R_LEG
			for(var/X in bodyparts)
				var/obj/item/bodypart/LB = X
				missing -= LB.body_zone
				if(LB.is_pseudopart) //don't show injury text for fake bodyparts; ie chainsaw arms or synthetic armblades
					continue
				var/limb_max_damage = LB.max_damage
				var/status = ""
				var/brutedamage = LB.brute_dam
				var/burndamage = LB.burn_dam
				if(hallucination)
					if(prob(30))
						brutedamage += rand(30,40)
					if(prob(30))
						burndamage += rand(30,40)

				if(HAS_TRAIT(src, TRAIT_SELF_AWARE))
					status = "[brutedamage] процентов увечий и [burndamage] процентов ожогов"
					if(!brutedamage && !burndamage)
						status = "не повреждена"

				else
					if(brutedamage > 0)
						status = LB.light_brute_msg
					if(brutedamage > (limb_max_damage*0.4))
						status = LB.medium_brute_msg
					if(brutedamage > (limb_max_damage*0.8))
						status = LB.heavy_brute_msg
					if(brutedamage > 0 && burndamage > 0)
						status += " и "

					if(burndamage > (limb_max_damage*0.8))
						status += LB.heavy_burn_msg
					else if(burndamage > (limb_max_damage*0.2))
						status += LB.medium_burn_msg
					else if(burndamage > 0)
						status += LB.light_burn_msg

					if(status == "")
						status = "в норме"
						if(LB.wounds)
							status = "имеет увечье"
				var/no_damage
				if(status == "в норме" || status == "не повреждена")
					no_damage = TRUE
				to_send += "<span class='[no_damage ? "notice" : "warning"]'>Ваша [LB.ru_name] [status].</span>\n"

				for(var/thing in LB.wounds)
					var/datum/wound/W = thing
					var/msg
					switch(W.severity)
						if(WOUND_SEVERITY_TRIVIAL)
							msg = span_danger("Она страдает от [lowertext(W.ru_name_r)].\n")
						if(WOUND_SEVERITY_MODERATE)
							msg = "<span class='warning'>Она страдает от [lowertext(W.ru_name_r)]!</span>\n"
						if(WOUND_SEVERITY_SEVERE)
							msg = "<span class='warning'><b>Она страдает от [lowertext(W.ru_name_r)]!</b></span>\n"
						if(WOUND_SEVERITY_CRITICAL)
							msg = "<span class='warning'><b>Она страдает от [lowertext(W.ru_name_r)]!!</b></span>\n"
					to_send += "   [msg]"

				for(var/obj/item/I in LB.embedded_objects)
					if(I.isEmbedHarmless())
						to_send += "\n\t<a href='?src=[REF(src)];embedded_object=[REF(I)];embedded_limb=[REF(LB)]' class='warning'>В вашей [LB.ru_name_v] прорезался \a [I]!</a>"
					else
						to_send += "\n\t<a href='?src=[REF(src)];embedded_object=[REF(I)];embedded_limb=[REF(LB)]' class='warning'>В вашей [LB.ru_name_v] застрял \a [I]!</a>"

				if(LB.current_gauze)
					to_send += "\n\t<a href='?src=[REF(src)];remove_gauze=1;gauze_limb=[REF(LB)]' class='notice'>На вашей [LB.ru_name_v] наложен \a [LB.current_gauze].</a>"

			for(var/t in missing)
				if(naga_anatomy && t == BODY_ZONE_L_LEG)
					to_send += span_boldannounce("Ваш опорный хвост оторван!") + "\n"
				else
					to_send += span_boldannounce("Ваша [ru_parse_zone(t)] отсутствует!") + "\n"

			if(is_bleeding())
				var/list/obj/item/bodypart/bleeding_limbs = list()
				for(var/i in bodyparts)
					var/obj/item/bodypart/BP = i
					if(BP.get_bleed_rate())
						bleeding_limbs += BP

				var/num_bleeds = LAZYLEN(bleeding_limbs)
				var/bleed_text = "У вас кровотечение в"
				switch(num_bleeds)
					if(1 to 2)
						bleed_text += " [bleeding_limbs[1].ru_name_v][num_bleeds == 2 ? " and [bleeding_limbs[2].ru_name_v]" : ""]"
					if(3 to INFINITY)
						for(var/i in 1 to (num_bleeds - 1))
							var/obj/item/bodypart/BP = bleeding_limbs[i]
							bleed_text += " [BP.ru_name_v],"
						bleed_text += " и [bleeding_limbs[num_bleeds].ru_name_v]"
				to_send += span_danger("\n[bleed_text]!\n")

			var/robotic_user = isrobotic(src)

			if(getStaminaLoss())
				if(getStaminaLoss() > 30)
					if(robotic_user)
						to_send += span_info("Ресурс ваших сервоприводов исчерпан.\n")
					else
						to_send += span_info("Вы полностью измотаны.\n")
				else
					if(robotic_user)
						to_send += span_info("Вы чувствуете истощённость сервоприводных конденсаторов.\n")
					else
						to_send += span_info("Вы чувствуете усталость.\n")
			if(HAS_TRAIT(src, TRAIT_SELF_AWARE))
				if(!robotic_user)
					switch(toxloss)
						if(10 to 19.99)
							to_send += span_danger("Вы ощущаете тошноту.\n")
						if(20 to 39.99)
							to_send += span_danger("Вам становится очень плохо.\n")
						if(40 to INFINITY)
							to_send += span_danger("Вас складывает пополам и выворачивает наружу!\n")
					switch(oxyloss)
						if(10 to 19.99)
							to_send += span_danger("У вас кружится голова.\n")
						if(20 to 29.99)
							to_send += span_danger("У вас темнеет в глазах.\n")
						if(30 to INFINITY)
							to_send += span_danger("Вы задыхаетесь!\n")
				else
					switch(toxloss)
						if(10 to 19.99)
							to_send += span_danger("Обнаружена коррозия контактов.\n")
						if(20 to 39.99)
							to_send += span_danger("Коррозия затронула глубины корпуса!\n")
						if(40 to INFINITY)
							to_send += span_danger("ВНИМАНИЕ: коррозия поразила позитронный мозг!\n")

			if(!robotic_user)
				switch(nutrition)
					if(NUTRITION_LEVEL_FULL to INFINITY)
						to_send += span_info("Вы объелись!\n")
					if(NUTRITION_LEVEL_WELL_FED to NUTRITION_LEVEL_FULL)
						to_send += span_info("Вы сыты!\n")
					if(NUTRITION_LEVEL_FED to NUTRITION_LEVEL_WELL_FED)
						to_send += span_info("Вы не голодны.\n")
					if(NUTRITION_LEVEL_HUNGRY to NUTRITION_LEVEL_FED)
						to_send += span_info("Вам бы перекусить.\n")
					if(NUTRITION_LEVEL_STARVING to NUTRITION_LEVEL_HUNGRY)
						to_send += span_info("У вас ощутимый голод.\n")
					if(0 to NUTRITION_LEVEL_STARVING)
						to_send += span_danger("Вы голодаете!\n")
				switch(thirst)
					if(THIRST_LEVEL_FULL to INFINITY)
						to_send += span_info("Вы переполнены водой!\n")
					if(THIRST_LEVEL_QUENCHED to THIRST_LEVEL_FULL)
						to_send += span_info("Вы напились.\n")
					if(THIRST_LEVEL_BIT_THIRSTY to THIRST_LEVEL_QUENCHED)
						to_send += span_info("Вы не испытываете жажду.\n")
					if(THIRST_LEVEL_THIRSTY to THIRST_LEVEL_BIT_THIRSTY)
						to_send += span_info("Вам не помешало бы промочить горло.\n")
					if(THIRST_LEVEL_PARCHED to THIRST_LEVEL_THIRSTY)
						to_send += span_danger("Вы ощущаете жажду!\n")
					if(0 to THIRST_LEVEL_PARCHED)
						to_send += span_danger("У вас обезвоживание!\n")
			else
				switch(nutrition)
					if(NUTRITION_LEVEL_FULL to INFINITY)
						to_send += span_info("Батарея переполнена энергией!\n")
					if(NUTRITION_LEVEL_WELL_FED to NUTRITION_LEVEL_FULL)
						to_send += span_info("Батарея полностью заряжена!\n")
					if(NUTRITION_LEVEL_FED to NUTRITION_LEVEL_WELL_FED)
						to_send += span_info("Статус заряда: средний.\n")
					if(NUTRITION_LEVEL_HUNGRY to NUTRITION_LEVEL_FED)
						to_send += span_info("Рекомендуется зарядить батарею.\n")
					if(NUTRITION_LEVEL_STARVING to NUTRITION_LEVEL_HUNGRY)
						to_send += span_info("Статус заряда: низкий.\n")
					if(0 to NUTRITION_LEVEL_STARVING)
						to_send += span_danger("ВНИМАНИЕ: критически мало заряда!\n")

			//TODO: Convert these messages into vague messages, thereby encouraging actual dignosis.
			//Compiles then shows the list of damaged organs and broken organs
			var/list/broken = list()
			var/list/damaged = list()
			var/broken_message
			var/damaged_message
			//var/broken_plural
			//var/damaged_plural
			//Sets organs into their proper list
			for(var/O in internal_organs)
				var/obj/item/organ/organ = O
				if(organ.organ_flags & ORGAN_FAILING)
					if(broken.len)
						broken += ", "
					broken += organ.ru_name
				else if(organ.damage > organ.low_threshold)
					if(damaged.len)
						damaged += ", "
					damaged += organ.ru_name
			//Checks to enforce proper grammar, inserts words as necessary into the list
			if(broken.len)
				if(broken.len > 1)
					broken.Insert(broken.len, "и ")
					//broken_plural = TRUE
				//else
					//var/holder = broken[1]	//our one and only element
					//if(holder[length(holder)] == "")
						//broken_plural = TRUE
				//Put the items in that list into a string of text
				for(var/B in broken)
					broken_message += B
				to_send += "\n<span class='warning'> Ваша орган - [broken_message] - не функционирует!</span>"
			if(damaged.len)
				if(damaged.len > 1)
					damaged.Insert(damaged.len, "и ")
					//damaged_plural = TRUE
				//else
					//var/holder = damaged[1]
					//if(holder[length(holder)] == "")
						//damaged_plural = TRUE
				for(var/D in damaged)
					damaged_message += D
				to_send += span_info("<div style='margin-top:6px'>Ваш орган - [damaged_message] - повреждён.</div>")

			if(roundstart_quirks.len)
				to_send += span_notice("<div style='margin-top:6px'>У вас есть следующие особенности: [get_trait_string()].</div>")
			//SPLURT edit
			for(var/obj/item/organ/genital/G in internal_organs)
				if(CHECK_BITFIELD(G.genital_flags, GENITAL_IMPOTENT))
					if(istype(G, /obj/item/organ/genital/breasts))
						to_send += "<span class='lewd'>\nYour [G.name] are frustratingly numb to any pleasurable sensations.</span>"
					else
						to_send += "<span class='lewd'>\nYour [G.name] is frustratingly numb to any pleasurable sensations.</span>"
				if(CHECK_BITFIELD(G.genital_flags, GENITAL_EDGINGONLY))
					to_send += "<span class='lewd'>\nYour [G.name] quivers with need, seemingly growing increasingly aroused without ever quite reaching climax.</span>"
				if(CHECK_BITFIELD(G.genital_flags, GENITAL_DISAPPOINTING))
					if(istype(G, /obj/item/organ/genital/breasts))
						to_send += "<span class='lewd'>\nYour [G.name] dribbles a fine stream of slick milk as it throbs desperately for a satisfying, yet unlikely release.</span>"
					else
						to_send += "<span class='lewd'>\nYour [G.name] dribbles a fine stream of slick lubricant as it throbs desperately for a satisfying, yet unlikely release.</span>"
				if(CHECK_BITFIELD(G.genital_flags, GENITAL_OVERSTIM))
					to_send += "<span class='lewd'>\nYour [G.name] bristles with need, jolting you with pleasure at every slight touch.</span>"
				if(CHECK_BITFIELD(G.genital_flags, GENITAL_HYPERSENS))
					if(istype(G, /obj/item/organ/genital/breasts))
						to_send += "<span class='lewd'>\nYour [G.name] are quivering with maddening lust. Even a strong draft or a shifting of your clothes is nearly enough to blank your mind of everything except the need for more.</span>"
					to_send += "<span class='lewd'>\nYour [G.name] is quivering with maddening lust. Even a strong draft or a shifting of your clothes is nearly enough to blank your mind of everything except the need for more.</span>"

			if(HAS_TRAIT(src, TRAIT_IMPOTENT_ANUS))
				to_send += "<span class='lewd'>\nYour anus is frustratingly numb to any pleasurable sensations.</span>"
			if(HAS_TRAIT(src, TRAIT_EDGINGONLY_ANUS))
				to_send += "<span class='lewd'>\nYour anus winks with need, seemingly growing increasingly aroused without ever quite reaching climax.</span>"
			if(HAS_TRAIT(src, TRAIT_DISAPPOINTING_ANUS))
				to_send += "<span class='lewd'>\nYour anus winks, desperately asking for something to stuff it.</span>"
			if(HAS_TRAIT(src, TRAIT_OVERSTIM_ANUS))
				to_send += "<span class='lewd'>\nYour anus bristles with need, jolting you with pleasure at every slight touch.</span>"
			if(HAS_TRAIT(src, TRAIT_HYPERSENS_ANUS))
				to_send += "<span class='lewd'>\nYour anus is quivering with maddening lust. Even a strong draft or a shifting of your clothes is nearly enough to blank your mind of everything except the need for more.</span>"
			//
			to_chat(src, examine_block(to_send))
		else
			if(wear_suit)
				wear_suit.add_fingerprint(M)
			else if(w_uniform)
				w_uniform.add_fingerprint(M)

			..()

/mob/living/carbon/human/check_self_for_injuries()
	if(stat == DEAD || stat == UNCONSCIOUS)
		return

	visible_message("<span class='notice'>[src] осматривает себя.</span>", "")
	var/output = "<span class='notice'>Вы осматриваете себя на предмет повреждений.</span><hr>"

	var/list/missing = list(BODY_ZONE_HEAD, BODY_ZONE_CHEST, BODY_ZONE_L_ARM, BODY_ZONE_R_ARM, BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
	var/naga_anatomy = HAS_TRAIT(src, TRAIT_NAGA_ANATOMY)
	if(naga_anatomy)
		missing -= BODY_ZONE_R_LEG

	for(var/X in bodyparts)
		var/obj/item/bodypart/LB = X
		missing -= LB.body_zone
		if(LB.is_pseudopart) //don't show injury text for fake bodyparts; ie chainsaw arms or synthetic armblades
			continue
		var/self_aware = FALSE
		if(HAS_TRAIT(src, TRAIT_SELF_AWARE))
			self_aware = TRUE
		var/limb_max_damage = LB.max_damage
		var/status = ""
		var/brutedamage = LB.brute_dam
		var/burndamage = LB.burn_dam
		if(hallucination)
			if(prob(30))
				brutedamage += rand(30,40)
			if(prob(30))
				burndamage += rand(30,40)

		if(HAS_TRAIT(src, TRAIT_SELF_AWARE))
			status = "[brutedamage] процентов увечий и [burndamage] процентов ожогов"
			if(!brutedamage && !burndamage)
				status = "не повреждена"

		else
			if(brutedamage > 0)
				status = LB.light_brute_msg
			if(brutedamage > (limb_max_damage*0.4))
				status = LB.medium_brute_msg
			if(brutedamage > (limb_max_damage*0.8))
				status = LB.heavy_brute_msg
			if(brutedamage > 0 && burndamage > 0)
				status += " и "

			if(burndamage > (limb_max_damage*0.8))
				status += LB.heavy_burn_msg
			else if(burndamage > (limb_max_damage*0.2))
				status += LB.medium_burn_msg
			else if(burndamage > 0)
				status += LB.light_burn_msg

			if(status == "")
				status = "в норме"
		var/no_damage
		if(status == "в норме" || status == "не повреждена")
			no_damage = TRUE
		var/isdisabled = " "
		if(LB.is_disabled())
			isdisabled = " не функционирует "
			if(no_damage)
				isdisabled += " но в остальном "
			else
				isdisabled += " и "
		output += "\n\t <span class='[no_damage ? "notice" : "warning"]'>Ваша [LB.ru_name][isdisabled][self_aware ? "  " : "  "][status].</span>"

		for(var/thing in LB.wounds)
			var/datum/wound/W = thing
			var/msg
			switch(W.severity)
				if(WOUND_SEVERITY_TRIVIAL)
					msg = span_danger("\t Ваша [LB.ru_name] страдает от [lowertext(W.ru_name_r)].")
				if(WOUND_SEVERITY_MODERATE)
					msg = "\t <span class='warning'>Ваша [LB.ru_name] страдает от [lowertext(W.ru_name_r)]!</span>"
				if(WOUND_SEVERITY_SEVERE)
					msg = "\t <span class='warning'><b>Ваша [LB.ru_name] страдает от [lowertext(W.ru_name_r)]!</b></span>"
				if(WOUND_SEVERITY_CRITICAL)
					msg = "\t <span class='warning'><b>Ваша [LB.ru_name] страдает от [lowertext(W.ru_name_r)]!!</b></span>"
			output += "\n[msg]"

		for(var/obj/item/I in LB.embedded_objects)
			if(I.isEmbedHarmless())
				output += "\n\t <a href='?src=[REF(src)];embedded_object=[REF(I)];embedded_limb=[REF(LB)]' class='warning'>В вашей [LB.ru_name_v] прорезался \a [I]!</a>"
			else
				output += "\n\t <a href='?src=[REF(src)];embedded_object=[REF(I)];embedded_limb=[REF(LB)]' class='warning'>В вашей [LB.ru_name_v] застрял \a [I]!</a>"

		if(LB.current_gauze)
			output += "\n\t <a href='?src=[REF(src)];remove_gauze=1;gauze_limb=[REF(LB)]' class='notice'>На вашей [LB.ru_name_v] наложен \a [LB.current_gauze].</a>"
	for(var/zone in missing)
		if(naga_anatomy && zone == BODY_ZONE_L_LEG)
			output += "\n" + span_boldannounce("Ваш опорный хвост оторван!")
		else
			output += "\n" + span_boldannounce("Ваша [ru_parse_zone(zone)] отсутствует!")
	to_chat(src, examine_block(output))

/mob/living/carbon/human/damage_clothes(damage_amount, damage_type = BRUTE, damage_flag = 0, def_zone)
	if(damage_type != BRUTE && damage_type != BURN)
		return
	damage_amount *= 0.5 //0.5 multiplier for balance reason, we don't want clothes to be too easily destroyed
	var/list/torn_items = list()

	//HEAD//
	if(!def_zone || def_zone == BODY_ZONE_HEAD)
		var/obj/item/clothing/head_clothes = null
		if(glasses)
			head_clothes = glasses
		if(wear_mask)
			head_clothes = wear_mask
		if(wear_neck)
			head_clothes = wear_neck
		if(head)
			head_clothes = head
		if(head_clothes)
			torn_items += head_clothes
		else if(ears)
			torn_items += ears

	//CHEST//
	if(!def_zone || def_zone == BODY_ZONE_CHEST)
		var/obj/item/clothing/chest_clothes = null
		if(w_uniform)
			chest_clothes = w_uniform
		if(wear_suit && (wear_suit.body_parts_covered & CHEST))
			chest_clothes = wear_suit
		if(chest_clothes)
			torn_items += chest_clothes

	//ARMS & HANDS//
	if(!def_zone || def_zone == BODY_ZONE_L_ARM || def_zone == BODY_ZONE_R_ARM)
		var/obj/item/clothing/arm_clothes = null
		if(w_uniform && ((w_uniform.body_parts_covered & HANDS) || (w_uniform.body_parts_covered & ARMS)))
			arm_clothes = w_uniform
		if(gloves && ((gloves.body_parts_covered & HANDS) || (gloves.body_parts_covered & ARMS)))
			arm_clothes = gloves //gloves (incl. MOD gauntlets) are the outer layer over the uniform's arms
		if(wear_suit && ((wear_suit.body_parts_covered & HANDS) || (wear_suit.body_parts_covered & ARMS)))
			arm_clothes = wear_suit
		if(arm_clothes)
			torn_items |= arm_clothes

	// Нижняя опора: используем ту же область одежды, что и при расчёте брони.
	if(!def_zone || def_zone == BODY_ZONE_L_LEG || def_zone == BODY_ZONE_R_LEG)
		var/obj/item/clothing/leg_clothes = null
		var/lower_body_coverage = HAS_TRAIT(src, TRAIT_NAGA_ANATOMY) ? CHEST : (FEET | LEGS)
		if(w_uniform && (w_uniform.body_parts_covered & lower_body_coverage))
			leg_clothes = w_uniform
		if(shoes && (shoes.body_parts_covered & lower_body_coverage))
			leg_clothes = shoes
		if(wear_suit && (wear_suit.body_parts_covered & lower_body_coverage))
			leg_clothes = wear_suit
		if(leg_clothes)
			torn_items |= leg_clothes

	for(var/obj/item/I in torn_items)
		I.take_damage(damage_amount, damage_type, damage_flag, 0)
