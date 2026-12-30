
//	* MEZMERIZE
//		LOVE:		Target falls in love with you. Being harmed directly causes them harm if they see it?
//		STAY:		Target will do everything they can to stand in the same place.
//		FOLLOW:		Target follows you, spouting random phrases from their history (or maybe Polly's or NPC's vocab?)
//		ATTACK:		Target finds a nearby non-Bloodsucker victim to attack.

/datum/action/cooldown/bloodsucker/targeted/mesmerize
	name = "Mesmerize"
	desc = "Властвуйте над разумом смертного, который может видеть ваши глаза."
	button_icon_state = "power_mez"
	bloodcost = 50
	cooldown_time = 450
	target_range = 2
	power_activates_immediately = TRUE
	message_Trigger = "Кого ты собираешься подчинить своей воле?"
	must_be_capacitated = TRUE
	bloodsucker_can_buy = TRUE
	var/success
	var/datum/weakref/watched_target
	var/datum/weakref/user_windup_effect
	var/datum/weakref/target_windup_effect
	var/windup_timer

/datum/action/cooldown/bloodsucker/targeted/mesmerize/CheckCanUse(display_error)
	. = ..()
	if(!.)
		return
	if(!owner.getorganslot(ORGAN_SLOT_EYES))
		if (display_error)
			to_chat(owner, "<span class='warning'>У вас нет глаз, которыми можно было бы загипнотизировать.</span>")
		return FALSE
	// Check: Eyes covered?
	var/mob/living/L = owner
	if(istype(L) && L.is_eyes_covered() || !isturf(owner.loc))
		if(display_error)
			to_chat(owner, "<span class='warning'>Ваши глаза скрыты от посторонних взглядов.</span>")
		return FALSE
	return TRUE

/datum/action/cooldown/bloodsucker/targeted/mesmerize/CheckValidTarget(atom/A)
	return iscarbon(A)

/datum/action/cooldown/bloodsucker/targeted/mesmerize/CheckCanTarget(atom/A,display_error)
	// Check: Self
	if(A == owner)
		return FALSE
	var/mob/living/carbon/target = A // We already know it's carbon due to CheckValidTarget()

	// Bloodsucker
	if(target.mind && target.mind.has_antag_datum(ANTAG_DATUM_BLOODSUCKER))
		if (display_error)
			to_chat(owner, "<span class='warning'>Кровососы имеют иммунитет к [src].</span>")
		return FALSE
	// Dead/Unconscious
	if(target.stat > CONSCIOUS)
		if (display_error)
			to_chat(owner, "<span class='warning'>Ваша жертва [(target.stat == DEAD || HAS_TRAIT(target, TRAIT_FAKEDEATH))?"мертва":"без сознания"].</span>")
		return FALSE
	// Check: Target has eyes?
	if(!target.getorganslot(ORGAN_SLOT_EYES))
		if (display_error)
			to_chat(owner, "<span class='warning'>[target.ru_who(TRUE)] не имеет глаз!</span>")
		return FALSE
	// Check: Target blind?
	if(target.eye_blind > 0)
		if (display_error)
			to_chat(owner, "<span class='warning'>Глаза жертвы остекленели. [target.ru_who(TRUE)] не может вас воспринимать.</span>")
		return FALSE
	// Check: Target See Me? (behind wall)
	if(!(owner in target.fov_view()))
		// Sub-Check: GET CLOSER
		//if (!(owner in range(target_range, get_turf(target)))
		//	if (display_error)
		//		to_chat(owner, "<span class='warning'>You're too far from your victim.</span>")
		if(display_error)
			to_chat(owner, "<span class='warning'>Вы слишком далеко от взгляда жертвы.</span>")
		return FALSE

	if(target.has_status_effect(STATUS_EFFECT_MESMERIZE)) // ignores facing once the windup has started
		return TRUE

	// Check: Facing target?
	if(!is_A_facing_B(owner,target))	// in unsorted.dm
		if (display_error)
			to_chat(owner, "<span class='warning'>Вы должны смотреть в сторону своей жертвы.</span>")
		return FALSE
	// Check: Target facing me?
	if (CHECK_MOBILITY(target, MOBILITY_STAND) && !is_A_facing_B(target,owner))
		if(display_error)
			to_chat(owner, "<span class='warning'>Ваша жертва должна смотреть в вашу сторону, чтобы видеть ваши глаза.</span>")
		return FALSE
	return TRUE

/datum/action/cooldown/bloodsucker/targeted/mesmerize/proc/ContinueTarget(atom/A)
	SIGNAL_HANDLER
	var/mob/living/carbon/target = A
	if(target != watched_target?.resolve())
		return
	var/mob/living/L = owner
	if(!L)
		stop_watching()
		return

	var/cancontinue = CheckCanTarget(target)
	if(!cancontinue)
		success = FALSE
		if(!windup_timer)
			target.remove_status_effect(STATUS_EFFECT_MESMERIZE)
			L.remove_status_effect(STATUS_EFFECT_MESMERIZE)
		DeactivatePower()
		DeactivateRangedAbility()
		StartCooldown()
		to_chat(L, "<span class='warning'>[target] ускользнул[target.ru_who()=="он" ? "" : "а"] от вашего взгляда!</span>")
		stop_watching()

/datum/action/cooldown/bloodsucker/targeted/mesmerize/proc/stop_watching()
	if(windup_timer)
		deltimer(windup_timer)
		windup_timer = null
		// Снимаем только эффекты этого замаха, не чужой гипноз и не завершённый транс.
		qdel(user_windup_effect?.resolve())
		qdel(target_windup_effect?.resolve())
		user_windup_effect = null
		target_windup_effect = null
	var/mob/living/carbon/target = watched_target?.resolve()
	if(target)
		UnregisterSignal(target, COMSIG_MOVABLE_MOVED)
	watched_target = null

/datum/action/cooldown/bloodsucker/targeted/mesmerize/Remove(mob/remove_from)
	success = FALSE
	stop_watching()
	return ..()

/datum/action/cooldown/bloodsucker/targeted/mesmerize/FireTargetedPower(atom/A)
	// set waitfor = FALSE   <---- DONT DO THIS!We WANT this power to hold up ClickWithPower(), so that we can unlock the power when it's done.
	var/mob/living/carbon/target = A
	var/mob/living/L = owner
	L.face_atom(A)
	if(!istype(target))
		return
	stop_watching()
	success = TRUE
	var/power_time = 138 + level_current * 12
	target_windup_effect = WEAKREF(target.apply_status_effect(STATUS_EFFECT_MESMERIZE, 3 SECONDS))
	user_windup_effect = WEAKREF(L.apply_status_effect(STATUS_EFFECT_MESMERIZE, 3 SECONDS))
	watched_target = WEAKREF(target)
	RegisterSignal(target, COMSIG_MOVABLE_MOVED, PROC_REF(ContinueTarget))
	windup_timer = addtimer(CALLBACK(src, PROC_REF(apply_effects), L, target, power_time, owner_revision), 6 SECONDS, TIMER_STOPPABLE)

/datum/action/cooldown/bloodsucker/targeted/mesmerize/proc/apply_effects(mob/living/aggressor, mob/living/carbon/victim, power_time, activation_revision = owner_revision)
	if(activation_revision != owner_revision || owner != aggressor)
		return
	if(QDELETED(aggressor) || QDELETED(victim) || watched_target?.resolve() != victim)
		stop_watching()
		return
	windup_timer = null
	user_windup_effect = null
	target_windup_effect = null
	var/mob/living/carbon/target = victim
	var/mob/living/L = aggressor
	if(!success)
		return
	PowerActivatedSuccessfully() // blood & cooldown only altered if power activated successfully - less "fuck you"-y
	target.apply_status_effect(STATUS_EFFECT_MESMERIZE, power_time)
	target.face_atom(L)
	target.Stun(power_time)
	to_chat(L, "<span class='mesmerize'>[target] застыл[target.ru_who() == "он"? "" : "а"] на месте от вашего гипнотического взгляда.</span>")
	target.DelayNextAction(power_time)
	spawn(power_time)
	if(istype(target) && success)
		if(istype(L) && target.stat == CONSCIOUS && (target in L.fov_view(10))) // They Woke Up! (Notice if within view)
			to_chat(L, "<span class='mesmerize'>[target] выш[target.ru_who() == "он"? "ел" : "ла"] из транса.</span>")

/datum/action/cooldown/bloodsucker/targeted/mesmerize/ContinueActive(mob/living/user, mob/living/target)
	return ..() && CheckCanUse() && CheckCanTarget(target)
