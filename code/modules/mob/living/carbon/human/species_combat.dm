/datum/species/proc/check_weakness(obj/item, mob/living/attacker)
	return FALSE

/datum/species/proc/help(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	// BLUEMOON ADD START
	if(target.buckled && (istype(target.buckled, /obj/structure/table/optable) || istype(target.buckled, /obj/machinery/stasis)))
		target.buckled.user_unbuckle_mob(target, user)
		return TRUE
	// BLUEMOON ADD END
	if(target.health >= 0 && !HAS_TRAIT(target, TRAIT_FAKEDEATH) || iszombie(target) && !target.lying)
		target.help_shake_act(user)
		if(target != user)
			log_combat(user, target, "shaked")
		return TRUE
	else
		var/we_breathe = !HAS_TRAIT(user, TRAIT_NOBREATH)
		var/we_lung = user.getorganslot(ORGAN_SLOT_LUNGS)

		if(we_breathe && we_lung)
			user.do_cpr(target)
		else if(we_breathe && !we_lung)
			to_chat(user, "<span class='warning'>You have no lungs to breathe with, so you cannot peform CPR.</span>")
		else
			to_chat(user, "<span class='notice'>You do not breathe, so you cannot perform CPR.</span>")

/datum/species/proc/grab(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	// BLUEMOON ADD START отстегавание с опер стола.
	if(target.buckled && (istype(target.buckled, /obj/structure/table/optable) || istype(target.buckled, /obj/machinery/stasis)))
		target.buckled.user_unbuckle_mob(target, user)
	// BLUEMOON ADD START - щит/стойка блокирует любые попытки схватить
	if(target.can_block_grab_attempt(user))
		log_combat(user, target, "attempted to grab")
		return FALSE
	// BLUEMOON ADD END
	if(target.check_martial_melee_block())
		target.visible_message("<span class='warning'>[target] blocks [user]'s grab attempt!</span>", target = user, \
			target_message = "<span class='warning'>[target] blocks your grab attempt!</span>")
		return FALSE
	if(attacker_style && attacker_style.grab_act(user,target))
		return TRUE
	else
		target.grabbedby(user)
		return TRUE

/datum/species/proc/harm(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style, attackchain_flags = NONE)
	if(!attacker_style && HAS_TRAIT(user, TRAIT_PACIFISM))
		to_chat(user, "<span class='warning'>You don't want to harm [target]!</span>")
		return FALSE
	if(IS_STAMCRIT(user)) //CITADEL CHANGE - makes it impossible to punch while in stamina softcrit
		to_chat(user, "<span class='warning'>You're too exhausted.</span>") //CITADEL CHANGE - ditto
		return FALSE //CITADEL CHANGE - ditto
	if(target.check_martial_melee_block())
		target.visible_message("<span class='warning'>[target] blocks [user]'s attack!</span>", target = user, \
			target_message = "<span class='warning'>[target] blocks your attack!</span>")
		return FALSE

	if(!(attackchain_flags & ATTACK_IS_PARRY_COUNTERATTACK))
		if(HAS_TRAIT(user, TRAIT_PUGILIST))//CITADEL CHANGE - makes punching cause staminaloss but funny martial artist types get a discount
			if(!user.UseStaminaBuffer(1.5, warn = TRUE))
				return
		else if(!user.UseStaminaBuffer(3.5, warn = TRUE))
			return

	if(attacker_style && attacker_style.harm_act(user,target))
		return TRUE
	else

		var/datum/species/attacker_species = user.dna.species // Bluemoon ADD: harm() is dispatched through the target's species.
		var/atk_verb = attacker_species.attack_verb // Bluemoon EDIT
		var/can_kick = user.get_num_supporting_limbs() > 0
		if(atk_verb == ATTACK_EFFECT_KICK && !can_kick)
			atk_verb = ATTACK_EFFECT_PUNCH
		if(!(target.mobility_flags & MOBILITY_STAND) && can_kick)
			atk_verb = ATTACK_EFFECT_KICK
		var/tail_attack = atk_verb == ATTACK_EFFECT_KICK && HAS_TRAIT(user, TRAIT_NAGA_ANATOMY)

		switch(atk_verb)
			if(ATTACK_EFFECT_KICK)
				user.do_attack_animation(target, ATTACK_EFFECT_KICK)
			if(ATTACK_EFFECT_CLAW)
				user.do_attack_animation(target, ATTACK_EFFECT_CLAW)
			if(ATTACK_EFFECT_SMASH)
				user.do_attack_animation(target, ATTACK_EFFECT_SMASH)
			else
				user.do_attack_animation(target, ATTACK_EFFECT_PUNCH)

		var/damage = rand(user.dna.species.punchdamagelow, user.dna.species.punchdamagehigh)
		var/punchwoundbonus = user.dna.species.punchwoundbonus
		var/punchedstam = target.getStaminaLoss()
		var/punchedbrute = target.getBruteLoss()

		//CITADEL CHANGES - makes resting and disabled combat mode reduce punch damage, makes being out of combat mode result in you taking more damage
		if(!CHECK_MOBILITY(user, MOBILITY_STAND))
			damage *= 0.65
		//END OF CITADEL CHANGES

		var/obj/item/bodypart/affecting = target.get_bodypart(ran_zone(user.zone_selected))
		if(HAS_TRAIT(user, TRAIT_PUGILIST))
			affecting = target.get_bodypart(check_zone(user.zone_selected)) // if you're going the based unarmed route you won't miss

		if(!affecting) //Maybe the bodypart is missing? Or things just went wrong..
			affecting = target.get_bodypart(BODY_ZONE_CHEST) //target chest instead, as failsafe. Or hugbox? You decide.

		if(!damage || !affecting)//future-proofing for species that have 0 damage/weird cases where no zone is targeted
			playsound(target.loc, user.dna.species.miss_sound, 25, TRUE, -1)
			if(tail_attack)
				target.visible_message(span_danger("[user] промахивается хвостом по [target]!"), \
					span_danger("Вы уклоняетесь от удара хвостом [user]!"), span_hear("Вы слышите свист!"), null, COMBAT_MESSAGE_RANGE, null, \
					user, span_warning("Вы промахиваетесь хвостом по [target]!"))
			else
				target.visible_message("<span class='danger'>[user]'s [atk_verb] misses [target]!</span>", \
								"<span class='danger'>You avoid [user]'s [atk_verb]!</span>", "<span class='hear'>You hear a swoosh!</span>", null, COMBAT_MESSAGE_RANGE, null, \
								user, "<span class='warning'>Your [atk_verb] misses [target]!</span>")
			log_combat(user, target, "attempted to punch")
			return FALSE


		var/armor_block = target.run_armor_check(affecting, MELEE)
		playsound(target.loc, user.dna.species.attack_sound_override || attack_sound, 25, 1, -1)
		if(tail_attack)
			target.visible_message(span_danger("[user] бьёт [target] хвостом!"), \
				span_userdanger("[user] бьёт вас хвостом!"), null, COMBAT_MESSAGE_RANGE, null, \
				user, span_danger("Вы бьёте [target] хвостом!"))
		else
			target.visible_message("<span class='danger'>[user] [atk_verb]ed [target]!</span>", \
						"<span class='userdanger'>[user] [atk_verb]ed you!</span>", null, COMBAT_MESSAGE_RANGE, null, \
						user, "<span class='danger'>You [atk_verb]ed [target]!</span>")

		target.set_last_attacker(user)
		user.dna.species.spec_unarmedattacked(user, target)

		// BLUEMOON ADD START - если урона ниже минимального наносимого для расы, то он не наносится
		var/min_damage_threshold = minimal_damage_threshold
		if(HAS_TRAIT(target, TRAIT_TOUGHT)) // проверка на трейт стойкости
			min_damage_threshold = max(min_damage_threshold, TRAIT_TOUGHT_DAMAGE)
		if(min_damage_threshold && damage <= min_damage_threshold)
			damage = 0
			if(HAS_TRAIT(target, TRAIT_ROBOTIC_ORGANISM))
				target.visible_message(span_warning("Корпус [target] слишком прочный, удар не повредил его!"), span_notice("Корпус нивелирует наносимые повреждения."))
			else
				target.visible_message("Кожа [target] слишком прочная, удар не повредил её!", span_notice("Кожа даже не повреждается от наносимых повреждений."))
		damage *= get_size(user) // в зависимости от размера персонажа, урон становится больше, или меньше
		// BLUEMOON ADD END

		if(user.limb_destroyer)
			target.dismembering_strike(user, affecting.body_zone)

		if(atk_verb == ATTACK_EFFECT_KICK)//kicks deal 1.5x raw damage + 0.5x stamina damage
			target.apply_damage(damage*1.5, attack_type, affecting, armor_block, wound_bonus = punchwoundbonus)
			target.apply_damage(damage*0.5, STAMINA, affecting, armor_block)
			log_combat(user, target, "kicked")
		else // Bluemoon EDIT: Both versions of a hand strike use the same sharpness and wound rules.
			var/sharpness = attacker_species.get_unarmed_attack_sharpness(user, atk_verb)
			var/bare_wound_bonus = sharpness ? attacker_species.punch_bare_wound_bonus : 0
			var/punch_damage_type = sharpness ? attacker_species.attack_type : attack_type
			var/mauler = HAS_TRAIT(user, TRAIT_MAULER)
			target.apply_damage(mauler ? damage * 1.2 : damage, punch_damage_type, affecting, armor_block, wound_bonus = punchwoundbonus, bare_wound_bonus = bare_wound_bonus, sharpness = sharpness)
			if(!mauler)
				target.apply_damage(damage * 2, STAMINA, affecting, armor_block)
			log_combat(user, target, mauler ? "punched (mauler)" : "punched")

		if((target.stat != DEAD) && damage >= user.dna.species.punchstunthreshold)
			if((punchedstam > 50) && prob(punchedstam*0.5)) //If our punch victim has been hit above the threshold, and they have more than 50 stamina damage, roll for stun, probability of 1% per 2 stamina damage

				target.visible_message("<span class='danger'>[user] knocks [target] down!</span>", \
								"<span class='userdanger'>You're knocked down by [user]!</span>",
								"<span class='hear'>You hear aggressive shuffling followed by a loud thud!</span>", COMBAT_MESSAGE_RANGE, null,
								user, "<span class='danger'>You knock [target] down!</span>")

				var/knockdown_duration = 40 + (punchedstam + (punchedbrute*0.5))*0.8 - armor_block
				target.DefaultCombatKnockdown(knockdown_duration)
				target.forcesay(GLOB.hit_appends)
				log_combat(user, target, "got a stun punch with their previous punch")

				if(HAS_TRAIT(user, TRAIT_KI_VAMPIRE) && !HAS_TRAIT(target, TRAIT_NOBREATH) && (punchedbrute < 100)) //If we're a ki vampire we also sap them of lifeforce, but only if they're not too beat up. Also living organics only.
					user.adjustBruteLoss(-5)
					user.adjustFireLoss(-5)
					user.adjustStaminaLoss(-20)

					target.adjustCloneLoss(10)
					target.adjustBruteLoss(10)

		else if(!(target.mobility_flags & MOBILITY_STAND))
			target.forcesay(GLOB.hit_appends)

/datum/species/proc/get_unarmed_attack_sharpness(mob/living/carbon/human/user, attack_verb) // Bluemoon ADD
	return SHARP_NONE

/datum/species/proc/spec_unarmedattacked(mob/living/carbon/human/user, mob/living/carbon/human/target)
	return

/datum/species/proc/disarm(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	// CITADEL EDIT slap mouthy gits and booty
	var/aim_for_mouth = user.zone_selected == "mouth"
	var/target_on_help = target.a_intent == INTENT_HELP
	var/target_aiming_for_mouth = target.zone_selected == "mouth"
	var/target_restrained = target.restrained()
	var/same_dir = (target.dir & user.dir)
	var/aim_for_groin  = user.zone_selected == "groin"
	var/target_aiming_for_groin = target.zone_selected == "groin"

	if(target.check_martial_melee_block()) //END EDIT
		target.visible_message(span_warning("[target] blocks [user]'s disarm attempt!"), target = user, \
			target_message = span_warning("[target] blocks your disarm attempt!"))
		return FALSE
	if(IS_STAMCRIT(user))
		to_chat(user, span_warning("You're too exhausted!"))
		return FALSE

	else if(aim_for_mouth && ( target_on_help || target_restrained || target_aiming_for_mouth))
		if(!user.UseStaminaBuffer(3, warn = TRUE))
			return
		playsound(target.loc, 'sound/weapons/slap.ogg', 50, 1, -1)

		target.visible_message(\
			span_danger("\The [user] slaps [user == target ? "[user.p_them()]self" : "\the [target]"] in the face!"),\
			span_notice("[user] slaps you in the face!"),\
			"You hear a slap.", target = user, target_message = span_notice("You slap [user == target ? "yourself" : "\the [target]"] in the face!"))
		user.do_attack_animation(target, ATTACK_EFFECT_FACE_SLAP)
		if (!HAS_TRAIT(target, TRAIT_PERMABONER))
			stop_wagging_tail(target)
		return FALSE
	else if(aim_for_groin && (target == user || target.lying || same_dir) && (target_on_help || target_restrained || target_aiming_for_groin))
		if(target.client?.prefs.cit_toggles & NO_ASS_SLAP)
			to_chat(user, span_warning("По какой-то причине вы не можете сделать это с [target].")) // BLUEMOON EDIT, было 	to_chat(user,"A force stays your hand, preventing you from slapping \the [target]'s ass!")
			to_chat(user, span_warning(span_small("Игрок отключил механическую возможность шлепать себя. Попробуйте отыгрывать это через действия."))) // BLUEMOON ADD
			return FALSE
		if(!user.UseStaminaBuffer(3, warn = TRUE))
			return FALSE

		playsound(target.loc, 'sound/weapons/slap.ogg', 50, 1, -1)
		user.do_attack_animation(target, ATTACK_EFFECT_ASS_SLAP)
		// BLUEMOON EDIT START - бронируем задницы
		if(HAS_TRAIT(target, TRAIT_STEEL_ASS))
			if(prob(25))
				var/obj/item/bodypart/bodypart = user.get_active_hand()
				if(istype(bodypart))
					var/datum/wound/blunt/moderate/moderate_wound = new
					moderate_wound.apply_wound(bodypart)
			user.adjustStaminaLoss(75)
			user.Stun(3 SECONDS)
			user.visible_message(\
				span_danger("\The [user] slaps \the [target]'s ass, but their hand bounces off like they hit metal!"),\
				span_danger("You slap [user == target ? "your" : "\the [target]'s"] ass, but feel an intense amount of pain as you realise their buns are harder than steel!"),\
				"You hear a slap."
			)
			var/list/ouchies = list(
				'modular_splurt/sound/effects/pan0.ogg',
				'modular_splurt/sound/effects/pan1.ogg'
			)
			playsound(target.loc, pick(ouchies), 15, 1, -1)
			if(!isrobotic(user))
				user.emote("scream")
			return FALSE
		// BLUEMOON EDIT END
		if(iscatperson(target))
			target.emote(pick("nya","meow"))
		//SPLURT ADDITION START
		if(HAS_TRAIT(target, TRAIT_JIGGLY_ASS))
			if(!COOLDOWN_FINISHED(src, ass))
				if(user == target)
					to_chat(user, span_alert("Твоя сочная задница все еще [pick("пульсирует","покачивается","трясётся","хлопает","колеблется")] после хорошего удара!"))
				else
					to_chat(user, span_alert("Сочной задница [target] все еще [pick("пульсирует","покачивается","трясётся","хлопает","колеблется")] после хорошего удара!"))
			else
				COOLDOWN_START(src, ass, 5 SECONDS)
				if(user == target)
					playsound(target.loc, 'sound/weapons/slap.ogg', 50, FALSE, -1) // deep bassy butt
					user.adjustStaminaLoss(25)
					user.visible_message(
						span_notice("[user] шлёпает по своей сочной заднице!"),
						span_lewd("Вы шлёпнули по своей сочной заднице! Она [pick("пульсирует","покачивается","трясётся","хлопает","колеблется","трясётся")] после хорошего удара и мешает вам стоять ровно!"),
					)
					return
				else
					SEND_SIGNAL(user, COMSIG_ADD_MOOD_EVENT, "ass", /datum/mood_event/butt_slap)
					SEND_SIGNAL(target, COMSIG_ADD_MOOD_EVENT, "ass", /datum/mood_event/butt_slapped)
					playsound(target.loc, 'sound/weapons/slap.ogg', 50, FALSE, -1) // deep bassy butt
					target.adjustStaminaLoss(25)
					user.visible_message(
						span_notice("[user] шлёпает по сочной заднице [target]!"),
						target = target,
						target_message = span_lewd("[user] шлёпает по сочной заднице [target]! Она [pick("пульсирует","покачивается","трясётся","хлопает","колеблется","трясётся")] после хорошего удара и мешает вам стоять ровно!"))
				return FALSE
		//SPLURT ADDITION END
		// BLUEMOON EDIT START || It's easy to get aroused, but it's hard to cum.
		if(ishuman(target) && HAS_TRAIT(target, TRAIT_MASO) && target.has_dna() && prob(40))
			target.adjust_arousal(20,"masochism", maso = TRUE)
			target.handle_post_sex(NORMAL_LUST, null, null)
		// BLUEMOON EDIT END
		if (!HAS_TRAIT(target, TRAIT_PERMABONER))
			stop_wagging_tail(target)
		// playsound(target.loc, 'sound/weapons/slap.ogg', 50, 1, -1) // BLUEMOON REMOVAL - это дубль звука сверху (почему он вообще существует?)
		target.visible_message(\
			span_danger("\The [user] slaps [user == target ? "[user.p_their()] own" : "\the [target]'s"] ass!"),\
			span_notice("[user] slaps your ass!"),\
			"You hear a slap.", target = user, target_message = span_notice("You slap [user == target ? "your own" : "\the [target]'s"] ass!"))

		return FALSE

	else
		user.do_attack_animation(target, ATTACK_EFFECT_DISARM)

		if(!user.UseStaminaBuffer(1, warn = TRUE))
			return

		if(attacker_style && attacker_style.disarm_act(user,target))
			return TRUE

		if(target.w_uniform)
			target.w_uniform.add_fingerprint(user)
		//skyrat edit
		else if(target.w_underwear)
			target.w_underwear.add_fingerprint(user)
		else if(target.w_socks)
			target.w_socks.add_fingerprint(user)
		else if(target.w_shirt)
			target.w_shirt.add_fingerprint(user)
		else if(target.w_top)
			target.w_top.add_fingerprint(user)
		//
		//var/randomized_zone = ran_zone(user.zone_selected) CIT CHANGE - comments out to prevent compiling errors
		SEND_SIGNAL(target, COMSIG_HUMAN_DISARM_HIT, user, user.zone_selected)
		if(target.pulling == user)
			target.visible_message("<span class='warning'>[user] wrestles out of [target]'s grip!</span>", \
				"<span class='warning'>[user] wrestles out of your grip!</span>", target = user, \
				target_message = "<span class='warning'>You wrestle out of [target]'s grip!</span>")
			target.stop_pulling()
			playsound(target, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
			log_combat(user, target, "disarmed out of grab from")
			return
		var/randn = rand(1, 100)
		if(!CHECK_MOBILITY(user, MOBILITY_STAND)) //CITADEL CHANGE
			randn += 100 //CITADEL CHANGE - No kosher disarming if you're resting
		if(user.pulling == target)
			randn -= 20 //If you have the time to get someone in a grab, you should have a greater chance at snatching the thing in their hand. Will be made completely obsolete by the grab rework but i've got a poor track record for releasing big projects on time so w/e i guess
		if(HAS_TRAIT(user, TRAIT_PUGILIST))
			randn -= 25 //if you are a pugilist, you're slapping that item from them pretty reliably
		if(HAS_TRAIT(target, TRAIT_PUGILIST))
			randn += 25 //meanwhile, pugilists are less likely to get disarmed

		if(randn <= 35)//CIT CHANGE - changes this back to a 35% chance to accomodate for the above being commented out in favor of right-click pushing
			var/obj/item/I = null
			if(target.pulling)
				target.visible_message("<span class='warning'>[user] has broken [target]'s grip on [target.pulling]!</span>", \
					"<span class='warning'>[user] has broken your grip on [target.pulling]!</span>", target = user, \
					target_message = "<span class='warning'>You have broken [target]'s grip on [target.pulling]!</span>")
				target.stop_pulling()
			else
				I = target.get_active_held_item()
				if(target.dropItemToGround(I))
					target.visible_message("<span class='danger'>[user] has disarmed [target]!</span>", \
						"<span class='userdanger'>[user] has disarmed you!</span>", null, COMBAT_MESSAGE_RANGE, null, \
						user, "<span class='danger'>You have disarmed [target]!</span>")
				else
					I = null
			playsound(target, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
			log_combat(user, target, "disarmed", "[I ? " removing \the [I]" : ""]")
			return


		playsound(target, 'sound/weapons/punchmiss.ogg', 25, 1, -1)
		target.visible_message("<span class='danger'>[user] attempted to disarm [target]!</span>", \
						"<span class='userdanger'>[user] attemped to disarm [target]!</span>", null, COMBAT_MESSAGE_RANGE, null, \
						user, "<span class='danger'>You attempted to disarm [target]!</span>")
		log_combat(user, target, "attempted to disarm")


/datum/species/proc/spec_hitby(atom/movable/AM, mob/living/carbon/human/H)
	return

/datum/species/proc/spec_attack_hand(mob/living/carbon/human/M, mob/living/carbon/human/H, datum/martial_art/attacker_style, act_intent, attackchain_flags)
	if(!istype(M))
		return
	CHECK_DNA_AND_SPECIES(M)
	CHECK_DNA_AND_SPECIES(H)

	if(!istype(M)) //sanity check for drones.
		return
	if(M.mind)
		attacker_style = M.mind.martial_art
		if(attacker_style?.pacifism_check && HAS_TRAIT(M, TRAIT_PACIFISM)) // most martial arts are quite harmful, alas.
			attacker_style = null
	switch(act_intent)
		if("help")
			help(M, H, attacker_style)

		if("grab")
			grab(M, H, attacker_style)

		if("harm")
			harm(M, H, attacker_style, attackchain_flags)

		if("disarm")
			disarm(M, H, attacker_style)

/datum/species/proc/spec_attacked_by(obj/item/I, mob/living/user, obj/item/bodypart/affecting, intent, mob/living/carbon/human/H, attackchain_flags = NONE, damage_multiplier = 1)
	var/totitemdamage = H.pre_attacked_by(I, user) * damage_multiplier

	if(!affecting) //Something went wrong. Maybe the limb is missing?
		affecting = H.get_bodypart(BODY_ZONE_CHEST) //If the limb is missing, or something went terribly wrong, just hit the chest instead

	// Allows you to put in item-specific reactions based on species
	if(user != H)
		var/list/block_return = list()
		if(H.mob_run_block(I, totitemdamage, "the [I.name]", ((attackchain_flags & ATTACK_IS_PARRY_COUNTERATTACK)? ATTACK_TYPE_PARRY_COUNTERATTACK : NONE) | ATTACK_TYPE_MELEE, I.armour_penetration, user, affecting.body_zone, block_return) & BLOCK_SUCCESS)
			return FALSE
		totitemdamage = block_calculate_resultant_damage(totitemdamage, block_return)
	if(H.check_martial_melee_block())
		H.visible_message("<span class='warning'>[H] blocks [I]!</span>")
		return FALSE

	var/hit_area

	hit_area = affecting.name
	var/def_zone = affecting.body_zone

	// BLUEMOON ADD START - если урона ниже минимального наносимого для расы, то он не наносится
	var/armor_block = 0
	var/min_damage_threshold = minimal_damage_threshold
	if(HAS_TRAIT(H, TRAIT_TOUGHT)) // проверка на трейт стойкости
		min_damage_threshold = max(min_damage_threshold, TRAIT_TOUGHT_DAMAGE)
	if(min_damage_threshold && totitemdamage <= min_damage_threshold)
		totitemdamage = 0
		if(HAS_TRAIT(H, TRAIT_ROBOTIC_ORGANISM))
			H.visible_message(span_warning("Корпус [H] слишком прочный, удар не повредил его!"), span_notice("Корпус нивелирует наносимые повреждения."))
		else
			H.visible_message("Кожа [H] слишком прочная, удар не повредил её!", span_notice("Кожа даже не повреждается от наносимых повреждений."))
	else
	// BLUEMOON ADD END
		armor_block = H.run_armor_check(affecting, MELEE, "<span class='notice'>Your armor has protected your [hit_area].</span>", "<span class='notice'>Your armor has softened a hit to your [hit_area].</span>",I.armour_penetration) // BLUEMOON CHANGES - var/armor_block перенесён выше
		armor_block = min(90,armor_block) //cap damage reduction at 90%

	var/Iforce = I.force //to avoid runtimes on the forcesay checks at the bottom. Some items might delete themselves if you drop them. (stunning yourself, ninja swords)
	var/Iwound_bonus = I.wound_bonus


	// this way, you can't wound with a surgical tool on help intent if they have a surgery active and are laying down, so a misclick with a circular saw on the wrong limb doesn't bleed them dry (they still get hit tho)
	if((I.item_flags & SURGICAL_TOOL) && user.a_intent == INTENT_HELP && (H.mobility_flags & ~MOBILITY_STAND) && (LAZYLEN(H.surgeries) > 0))
		Iwound_bonus = CANT_WOUND

	var/weakness = H.check_weakness(I, user)
	apply_damage(totitemdamage * weakness, I.damtype, affecting.limb_slot_id || def_zone, armor_block, H, wound_bonus = Iwound_bonus, bare_wound_bonus = I.bare_wound_bonus, sharpness = I.get_sharpness(), can_dismember = I.can_dismember())


	H.send_item_attack_message(I, user, hit_area, affecting, totitemdamage)

	I.do_stagger_action(H, user, totitemdamage)

	if(!totitemdamage)
		return !!Iforce // Удар мог попасть, даже если цель поглотила весь урон.

	// Humans use species_attacked_by instead of /carbon/attacked_by — still need TG-style spray/trails from attack_effects.
	if(I.damtype == BRUTE && I.force)
		H.attack_effects(totitemdamage * weakness, def_zone, I, user)

	var/bloody = 0
	if(((I.damtype == BRUTE) && I.force && prob(25 + (I.force * 2))))
		if(affecting.is_organic_limb(FALSE))
			I.add_mob_blood(H)	//Make the weapon bloody, not the person.
			if(prob(I.force * 2))	//blood spatter!
				bloody = 1
				if(get_dist(user, H) <= 1)	//people with TK won't get smeared with blood
					user.add_mob_blood(H)

		// Амортизаторы шлема защищают голову. Сам мозг может находиться в другой части тела.
		var/blunt_hit = armor_block < 50 && !I.get_sharpness() && (def_zone != BODY_ZONE_HEAD || !HAS_TRAIT(H, TRAIT_HEAD_INJURY_BLOCKED))
		if(blunt_hit && H.has_brain_in_bodypart(affecting.limb_slot_id))
			if(prob(I.force))
				if(HAS_TRAIT(H, TRAIT_ROBOTIC_ORGANISM))
					H.adjustToxLoss(5, toxins_type = TOX_SYSCORRUPT)
				else
					H.adjustOrganLoss(ORGAN_SLOT_BRAIN, 20)
				if(H.stat == CONSCIOUS)
					H.visible_message(span_danger("[H] теряет ориентацию от удара!"), span_userdanger("Удар оглушает вас!"))
					H.confused = max(H.confused, 20)
					H.adjust_blurriness(10)
				if(prob(10))
					H.gain_trauma(/datum/brain_trauma/mild/concussion)
			else
				H.adjustOrganLoss(ORGAN_SLOT_BRAIN, I.force * 0.2)

		switch(def_zone)
			if(BODY_ZONE_HEAD)
				if(blunt_hit)
					if(H.mind == null)
						return TRUE
					if(H.mind.has_antag_datum(/datum/antagonist/rev))
						if(H.stat == CONSCIOUS && H != user && prob(I.force + ((100 - H.health) * 0.5))) // rev deconversion through blunt trauma.
							var/datum/antagonist/rev/rev = H.mind.has_antag_datum(/datum/antagonist/rev)
							if(rev)
								rev.remove_revolutionary(FALSE, user)

				if(bloody)	//Apply blood
					if(H.wear_mask)
						H.wear_mask.add_mob_blood(H)
						H.update_inv_wear_mask()
					if(H.head)
						H.head.add_mob_blood(H)
						H.update_inv_head()
					if(H.glasses && prob(33))
						H.glasses.add_mob_blood(H)
						H.update_inv_glasses()

			if(BODY_ZONE_CHEST)
				if(H.stat == CONSCIOUS && blunt_hit)
					if(prob(I.force))
						H.visible_message("<span class='danger'>[H] has been knocked down!</span>", \
									"<span class='userdanger'>[H] has been knocked down!</span>")
						H.apply_effect(60, EFFECT_KNOCKDOWN, armor_block)
					//skyrat edit
					if(H.w_underwear)
						H.w_underwear.add_mob_blood(H)
						H.update_inv_w_underwear()
					if(H.w_socks)
						H.w_socks.add_mob_blood(H)
						H.update_inv_w_socks()
					if(H.w_shirt)
						H.w_shirt.add_mob_blood(H)
						H.update_inv_w_shirt()
					if(H.w_top)
						H.w_top.add_mob_blood(H)
						H.update_inv_w_top()
					//

				if(bloody)
					if(H.wear_suit)
						H.wear_suit.add_mob_blood(H)
						H.update_inv_wear_suit()
					var/obj/item/mod/control/mod = H.is_wearing_mod()
					if(H.w_uniform && !(H.wear_suit?.flags_inv & HIDEJUMPSUIT) && !mod?.all_parts_deployed())
						H.w_uniform.add_mob_blood(H)
						H.update_inv_w_uniform()

		if(Iforce > 10 || Iforce >= 5 && prob(33))
			H.forcesay(GLOB.hit_appends)	//forcesay checks stat already.
	return TRUE

/datum/species/proc/alt_spec_attack_hand(mob/living/carbon/human/M, mob/living/carbon/human/H, datum/martial_art/attacker_style)
	if(!istype(M))
		return TRUE
	CHECK_DNA_AND_SPECIES(M)
	CHECK_DNA_AND_SPECIES(H)
	if(!M.CheckActionCooldown())
		return
	M.DelayNextAction(CLICK_CD_MELEE)

	if(!istype(M)) //sanity check for drones.
		return TRUE
	if(M.mind)
		attacker_style = M.mind.martial_art
	if((M != H) && M.a_intent != INTENT_HELP && (H.mob_run_block(M, 0, "[M]", ATTACK_TYPE_UNARMED, 0, M, M.zone_selected, null) & BLOCK_SUCCESS))
		log_combat(M, H, "attempted to touch")
		H.visible_message("<span class='warning'>[M] attempted to touch [H]!</span>", \
			"<span class='warning'>[M] attempted to touch you!</span>", target = M, \
			target_message = "<span class='warning'>You attempted to touch [H]!</span>")
		return TRUE
	if(M == H)
		althelp(M, H, attacker_style)
		return TRUE
	switch(M.a_intent)
		if(INTENT_DISARM)
			altdisarm(M, H, attacker_style)
			return TRUE
	return FALSE

/datum/species/proc/althelp(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	if(user == target && istype(user))
		if(IS_STAMCRIT(user))
			to_chat(user, "<span class='warning'>You're too exhausted for that.</span>")
			return
		if(user.IsKnockdown() || user.IsParalyzed() || user.IsStun())
			to_chat(user, "<span class='warning'>You can't seem to force yourself up right now!</span>")
			return
		if(CHECK_MOBILITY(user, MOBILITY_STAND))
			to_chat(user, "<span class='notice'>You can only force yourself up if you're on the ground.</span>")
			return
		// BLUEMOON ADD START
		var/shove_up_stamina_cost = MAX_STAMINA_HEALTH * CONFIG_GET(number/percent_stamina_cost_shove_up)
		shove_up_stamina_cost *= max(0.25, 1 + ((user.mob_weight - MOB_WEIGHT_NORMAL) * 0.5))
		// BLUEMOON ADD END
		if(!user.UseStaminaBuffer(shove_up_stamina_cost, TRUE)) // BLUEMOON CHANGES
			return
		user.visible_message("<span class='notice'>[user] forces [p_them()]self up to [ru_ego()] feet!</span>", "<span class='notice'>You force yourself up to your feet!</span>")
		user.set_resting(FALSE, TRUE)
		playsound(user, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)

/datum/species/proc/altdisarm(mob/living/carbon/human/user, mob/living/carbon/human/target, datum/martial_art/attacker_style)
	if(IS_STAMCRIT(user))
		to_chat(user, "<span class='warning'>You're too exhausted.</span>")
		return FALSE
	if(target.check_martial_melee_block())
		target.visible_message("<span class='warning'>[target] blocks [user]'s shoving attempt!</span>", \
			"<span class='warning'>You block [user]'s shoving attempt!</span>", target = user, \
			target_message = "<span class='warning'>[target] blocks your shoving attempt!</span>")
		return FALSE
	if(attacker_style && attacker_style.disarm_act(user,target))
		return TRUE
	// BLUEMOON ADDITION AHEAD
	if(target.mob_weight > MOB_WEIGHT_HEAVY) // Большие персонажей могут сбивать с ног только другие большие персонажи (и халк)
		if(user.mob_weight < MOB_WEIGHT_HEAVY_SUPER)
			if(!user.dna.check_mutation(HULK))
				to_chat(user, span_warning("Слишком много весит!"))
				return
	// BLUEMOON ADDITION END
	if(!CHECK_MOBILITY(user, MOBILITY_STAND))
		return FALSE
	else
		if(user == target)
			return
		if(!user.UseStaminaBuffer(4, warn = TRUE))
			return
		user.do_attack_animation(target, ATTACK_EFFECT_DISARM)
		playsound(target, 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)

		if(target.w_uniform)
			target.w_uniform.add_fingerprint(user)
		//skyrat edit
		else if(target.w_shirt)
			target.w_shirt.add_fingerprint(user)
		else if(target.w_top)
			target.w_top.add_fingerprint(user)
		else if(target.w_socks)
			target.w_socks.add_fingerprint(user)
		else if(target.w_underwear)
			target.w_underwear.add_fingerprint(user)
		//
		SEND_SIGNAL(target, COMSIG_HUMAN_DISARM_HIT, user, user.zone_selected)

		if(CHECK_MOBILITY(target, MOBILITY_STAND))
			target.adjustStaminaLoss(5 + user.dna.species.disarm_bonus) // BLUEMOON EDIT - xenohybrids_improvements - добавлено "+ disarm_bonus"
		else
			target.adjustStaminaLoss((IS_STAMCRIT(target)? 2 : 10) + user.dna.species.disarm_bonus) // BLUEMOON EDIT - xenohybrids_improvements - добавлено "+ disarm_bonus"

		if(target.is_shove_knockdown_blocked())
			return

		var/turf/target_oldturf = target.loc
		var/shove_dir = get_dir(user.loc, target_oldturf)
		var/turf/target_shove_turf = get_step(target.loc, shove_dir)
		var/mob/living/carbon/human/target_collateral_human
		var/shove_blocked = FALSE //Used to check if a shove is blocked so that if it is knockdown logic can be applied
		var/targetatrest = !CHECK_MOBILITY(target, MOBILITY_STAND)

		//Thank you based whoneedsspace
		target_collateral_human = locate(/mob/living/carbon/human) in target_shove_turf.contents
		if(target_collateral_human && CHECK_MOBILITY(target_collateral_human, MOBILITY_STAND))
			shove_blocked = TRUE
		else
			target_collateral_human = null
			target.Move(target_shove_turf, shove_dir)
			if(get_turf(target) == target_oldturf)
				shove_blocked = TRUE

		var/append_message = ""
		if(shove_blocked && !target.buckled)
			var/directional_blocked = !target.Adjacent(target_shove_turf)
			if((directional_blocked || !(target_collateral_human || target_shove_turf.shove_act(target, user))) && !targetatrest)
				target.DefaultCombatKnockdown(SHOVE_KNOCKDOWN_SOLID)
				target.visible_message("<span class='danger'>[user.name] shoves [target.name], knocking them down!</span>",
					"<span class='danger'>[user.name] shoves you, knocking you down!</span>", null, COMBAT_MESSAGE_RANGE, null,
					user, "<span class='danger'>You shove [target.name], knocking them down!</span>")
				log_combat(user, target, "shoved", "knocking them down")
			else if(target_collateral_human && !targetatrest)
				target.DefaultCombatKnockdown(SHOVE_KNOCKDOWN_HUMAN)
				target_collateral_human.DefaultCombatKnockdown(SHOVE_KNOCKDOWN_COLLATERAL)
				target.visible_message("<span class='danger'>[user.name] shoves [target.name] into [target_collateral_human.name]!</span>",
					"<span class='danger'>[user.name] shoves you into [target_collateral_human.name]!</span>", null, COMBAT_MESSAGE_RANGE, null,
					user, "<span class='danger'>You shove [target.name] into [target_collateral_human.name]!</span>")
				append_message += ", into [target_collateral_human.name]"

		else
			target.visible_message("<span class='danger'>[user.name] shoves [target.name]!</span>",
				"<span class='danger'>[user.name] shoves you!</span>", null, COMBAT_MESSAGE_RANGE, null,
				user, "<span class='danger'>You shove [target.name]!</span>")
		var/obj/item/target_held_item = target.get_active_held_item()
		if(!target.has_status_effect(STATUS_EFFECT_OFF_BALANCE))
			if(target_held_item)
				if(!HAS_TRAIT(target_held_item, TRAIT_NODROP))
					target.visible_message("<span class='danger'>[target.name]'s grip on \the [target_held_item] loosens!</span>",
						"<span class='danger'>Your grip on \the [target_held_item] loosens!</span>", null, COMBAT_MESSAGE_RANGE)
					append_message += ", loosening their grip on [target_held_item]"
				else
					append_message += ", but couldn't loose their grip on [target_held_item]"
		else if(target.has_status_effect(STATUS_EFFECT_OFF_BALANCE))
			if(target_held_item)
				if(shove_blocked)
					if (target.buckled)
						return
					else if(target.dropItemToGround(target_held_item))
						target.visible_message("<span class='danger'>[target.name] drops \the [target_held_item]!!</span>",
							"<span class='danger'>You drop \the [target_held_item]!!</span>", null, COMBAT_MESSAGE_RANGE)
						append_message += ", causing them to drop [target_held_item]"
		target.ShoveOffBalance(SHOVE_OFFBALANCE_DURATION + user.dna.species.disarm_bonus) // BLUEMOON EDIT - xenohybrids_improvements - добавлено "+ disarm_bonus"
		log_combat(user, target, "shoved", append_message)

/datum/species/proc/apply_damage(damage, damagetype = BRUTE, def_zone = null, blocked, mob/living/carbon/human/H, forced = FALSE, spread_damage = FALSE, wound_bonus = 0, bare_wound_bonus = 0, sharpness = SHARP_NONE, can_dismember = TRUE)
	// BLUEMOON EDIT START - sanity check
	if(!H)
		return
	// BLUEMOON EDIT END
	SEND_SIGNAL(H, COMSIG_MOB_APPLY_DAMAGE, damage, damagetype, def_zone, wound_bonus, bare_wound_bonus, sharpness) // make sure putting wound_bonus here doesn't screw up other signals or uses for this signal
	var/hit_percent = (100-(blocked+armor))/100
	hit_percent = (hit_percent * (100-H.physiology.damage_resistance))/100
	if(!forced && hit_percent <= 0)
		return FALSE

	var/obj/item/bodypart/BP = null
	if(!spread_damage)
		if(isbodypart(def_zone))
			if(damagetype == STAMINA && istype(def_zone, /obj/item/bodypart/head))
				BP = H.get_bodypart(check_zone(BODY_ZONE_CHEST))
			else
				BP = def_zone
		else
			if(!def_zone)
				def_zone = ran_zone(def_zone)
			if(damagetype == STAMINA && def_zone == BODY_ZONE_HEAD)
				def_zone = BODY_ZONE_CHEST
			BP = H.get_bodypart(check_zone(def_zone))
		if(!BP)
			if(def_zone == BODY_ZONE_TAIL) // Bluemoon ADD: A missing tail must not redirect the blow to another limb.
				return FALSE
			BP = H.bodyparts[1]

	switch(damagetype)
		if(BRUTE)
			H.damageoverlaytemp = 20
			// BLUEMOON EDIT START
			var/damage_amount = forced ? damage : damage * hit_percent * brutemod * H.physiology.brute_mod * H.physiology.heretic_ascension_mod
			// Да, проверка специально написана, до проверки на прочную кожу
			if(HAS_TRAIT(H, TRAIT_MASO))
				if(!(H.IsSleeping() || H.stat >= UNCONSCIOUS || H.IsUnconscious())) // BLUEMOON ADD - персонаж не спит, не без сознания и не мертв
					INVOKE_ASYNC(H, TYPE_PROC_REF(/mob/living/carbon/human, handle_post_sex), min(damage_amount, HIGH_LUST), null, null)
			// BLUEMOON EDIT END
			if(!forced && damage > 0 && HAS_TRAIT(H, TRAIT_TOUGHT) && damage <= TRAIT_TOUGHT_DAMAGE) // проверка на трейт стойкости
				apply_damage(damage, damagetype = STAMINA)
				return
			if(BP)
				if(BP.receive_damage(damage_amount, 0, wound_bonus = wound_bonus, bare_wound_bonus = bare_wound_bonus, sharpness = sharpness, can_dismember = can_dismember))
					H.update_damage_overlays()
			//BLUEMOON EDIT START
			else//no bodypart, we deal damage with a more general method.
				H.adjustBruteLoss(damage_amount)
			//BLUEMOON EDIT END
		if(BURN)
			H.damageoverlaytemp = 20
			var/damage_amount = forced ? damage : damage * hit_percent * burnmod * H.physiology.burn_mod * H.physiology.heretic_ascension_mod
			var/burn_before = H.getFireLoss()
			if(BP)
				if(BP.receive_damage(0, damage_amount, wound_bonus = wound_bonus, bare_wound_bonus = bare_wound_bonus, sharpness = sharpness, can_dismember = can_dismember))
					H.update_damage_overlays()
			else
				H.adjustFireLoss(damage_amount)
			H.burn_blood(H.getFireLoss() - burn_before)
		if(TOX)
			var/damage_amount = forced ? damage : damage * hit_percent * H.physiology.tox_mod
			return !!H.adjustToxLoss(damage_amount, forced = forced)
		if(OXY)
			var/damage_amount = forced ? damage : damage * hit_percent * H.physiology.oxy_mod
			H.adjustOxyLoss(damage_amount)
		if(CLONE)
			var/damage_amount = forced ? damage : damage * hit_percent * H.physiology.clone_mod
			H.adjustCloneLoss(damage_amount)
		if(STAMINA)
			var/damage_amount = forced ? damage : damage * hit_percent * H.physiology.stamina_mod * H.physiology.heretic_stamina_mod
			if(BP)
				if(damage > 0 ? BP.receive_damage(0, 0, damage_amount) : BP.heal_damage(0, 0, abs(damage * hit_percent * H.physiology.stamina_mod * H.physiology.heretic_stamina_mod), only_robotic = FALSE, only_organic = FALSE))
					H.update_stamina()
			else
				H.adjustStaminaLoss(damage_amount)
		if(BRAIN)
			var/damage_amount = forced ? damage : damage * hit_percent * H.physiology.brain_mod
			H.adjustOrganLoss(ORGAN_SLOT_BRAIN, damage_amount)
		if(LUST_DAMAGE)
			var/damage_amount = forced ? damage : damage * hit_percent * H.get_lust_tolerance() / 100
			INVOKE_ASYNC(H, TYPE_PROC_REF(/mob/living/carbon/human, handle_post_sex), damage_amount, null, null)
	return TRUE

/datum/species/proc/on_hit(obj/item/projectile/P, mob/living/carbon/human/H)
	// called when hit by a projectile
	switch(P.type)
		if(/obj/item/projectile/energy/floramut) // overwritten by plants/pods
			H.show_message("<span class='notice'>The radiation beam dissipates harmlessly through your body.</span>")
		if(/obj/item/projectile/energy/florayield)
			H.show_message("<span class='notice'>The radiation beam dissipates harmlessly through your body.</span>")
		if(/obj/item/projectile/energy/florarevolution)
			H.show_message("<span class='notice'>The radiation beam dissipates harmlessly through your body.</span>")

/datum/species/proc/bullet_act(obj/item/projectile/P, mob/living/carbon/human/H)
	// called before a projectile hit
	return
