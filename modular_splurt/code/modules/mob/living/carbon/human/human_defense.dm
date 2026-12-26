/mob/living/carbon/human/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	. = ..()
	if(.) //To allow surgery to return properly.
		return
	if(iswendigo(user) || istype(user, /mob/living/simple_animal/wendigo))
		var/mob/living/M = user
		switch(act_intent)
			if (INTENT_HARM)
				var/damage = rand(1, 9)
				var/turf/T = get_turf(user)
				if(T.get_lumcount() < 0.2)
					damage += rand(4,10)
				if (prob(90))
					playsound(loc, "punch", 25, 1, -1)
					visible_message("<span class='danger'>[M] has punched [src]!</span>", \
							"<span class='userdanger'>[M] has punched [src]!</span>", null, COMBAT_MESSAGE_RANGE)
					var/obj/item/bodypart/affecting = get_bodypart(ran_zone(M.zone_selected))
					apply_damage(damage, BRUTE, affecting)
					log_combat(M, src, "attacked")
					M.do_attack_animation(src, ATTACK_EFFECT_PUNCH)
				else
					playsound(loc, 'sound/weapons/punchmiss.ogg', 25, 1, -1)
					visible_message("<span class='danger'>[M] has attempted to punch [src]!</span>", \
						"<span class='userdanger'>[M] has attempted to punch [src]!</span>", null, COMBAT_MESSAGE_RANGE)
			if(INTENT_GRAB)
				grabbedby(M)
			if(INTENT_HELP)
				if(M == src && check_self_for_injuries())
					return
				help_shake_act(M)
			if (INTENT_DISARM)
				if(!istype(M, /mob/living/carbon/wendigo/kitsune))
					return wendigo_shove(M)
				if (!lying)
					M.do_attack_animation(src, ATTACK_EFFECT_DISARM)
					if (prob(5))
						Unconscious(40)
						playsound(loc, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
						log_combat(M, src, "pushed")
						visible_message("<span class='danger'>[M] has pushed down [src]!</span>", \
							"<span class='userdanger'>[M] has pushed down [src]!</span>")
					else
						if (prob(50))
							dropItemToGround(get_active_held_item())
							playsound(loc, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
							visible_message("<span class='danger'>[M] has disarmed [src]!</span>", \
							"<span class='userdanger'>[M] has disarmed [src]!</span>", null, COMBAT_MESSAGE_RANGE)
						else
							playsound(loc, 'sound/weapons/punchmiss.ogg', 25, 1, -1)
							visible_message("<span class='danger'>[M] has attempted to disarm [src]!</span>",\
								"<span class='userdanger'>[M] has attempted to disarm [src]!</span>", null, COMBAT_MESSAGE_RANGE)

// Сила толчка базового ксеноморфа: до модификаторов это 25 урона по выносливости.
#define WENDIGO_SHOVE_POWER 100

/mob/living/carbon/human/proc/wendigo_shove(mob/living/attacker)
	if(lying || stat == DEAD || !(status_flags & CANKNOCKDOWN) || !(status_flags & CANPUSH))
		return
	if(HAS_TRAIT(src, TRAIT_PUSHIMMUNE) || is_shove_knockdown_blocked())
		return
	attacker.do_attack_animation(src, ATTACK_EFFECT_WENDIGO_SHOVE)
	playsound(src, 'sound/weapons/thudswoosh.ogg', 50, TRUE, -1)
	DefaultCombatKnockdown(WENDIGO_SHOVE_POWER, knocktofloor = TRUE)
	if(!resting)
		return
	log_combat(attacker, src, "сбил с ног")
	visible_message(span_danger("[attacker] сбивает [src] с ног!"), span_userdanger("[attacker] сбивает вас с ног!"), \
		null, COMBAT_MESSAGE_RANGE, null, attacker, span_danger("Вы сбиваете [src] с ног!"))

#undef WENDIGO_SHOVE_POWER

