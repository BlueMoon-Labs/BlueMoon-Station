

/datum/action/cooldown/bloodsucker/cloak
	name = "Cloak of Darkness"
	desc = "Растворитесь в тени и станьте невидимым для неопытного глаза. В ярко освещенных местах движение замедляется, и вы не сможете исчезнуть на глазах у смертных."
	button_icon_state = "power_cloak"
	bloodcost = 10
	cooldown_time = 100
	bloodsucker_can_buy = TRUE
	amToggle = TRUE
	warn_constant_cost = TRUE
	var/moveintent_was_run
	var/runintent
	var/walk_threshold = 0.4 // arbitrary number, to be changed. edit in last commit: this is fine after testing on box station for a bit
	var/lum

/datum/action/cooldown/bloodsucker/cloak/CheckCanUse(display_error)
	. = ..()
	if(!.)
		return
	// must have nobody around to see the cloak
	for(var/mob/living/M in fov_viewers(9, owner) - owner)
		to_chat(owner, "<span class='warning'>Вы можете раствориться в тени, только когда на вас не смотрят.</span>")
		return FALSE
	return TRUE

/datum/action/cooldown/bloodsucker/cloak/ActivatePower()
	var/datum/antagonist/bloodsucker/bloodsuckerdatum = owner.mind.has_antag_datum(ANTAG_DATUM_BLOODSUCKER)
	var/mob/living/user = owner

	moveintent_was_run = (user.m_intent == MOVE_INTENT_RUN)

	var/activation_revision = owner_revision
	while(activation_revision == owner_revision && !QDELETED(bloodsuckerdatum) && ContinueActive(user))
		// Pay Blood Toll (if awake)
		owner.alpha = max(35, owner.alpha - min(75, 10 + 5 * level_current))
		bloodsuckerdatum.AddBloodVolume(-0.2)

		runintent = (user.m_intent == MOVE_INTENT_RUN)
		var/turf/T = get_turf(user)
		lum = T.get_lumcount()

		if(istype(owner.loc))
			if(lum > walk_threshold)
				if(runintent)
					user.toggle_move_intent()
					ADD_TRAIT(user, TRAIT_NORUNNING, "cloak of darkness")

			if(lum < walk_threshold)
				if(!runintent)
					user.toggle_move_intent()
					REMOVE_TRAIT(user, TRAIT_NORUNNING, "cloak of darkness")

		sleep(5) // Check every few ticks

/datum/action/cooldown/bloodsucker/cloak/ContinueActive(mob/living/user, mob/living/target)
	if (!..())
		return FALSE
	if(user.stat == !CONSCIOUS) // Must be CONSCIOUS
		to_chat(owner, "<span class='warning'>Ваш плащ тьмы спал из-за того, что вы потеряли сознание! </span>")
		return FALSE
	return TRUE

/datum/action/cooldown/bloodsucker/cloak/DeactivatePower(mob/living/user = owner, mob/living/target)
	..()
	REMOVE_TRAIT(user, TRAIT_NORUNNING, "cloak of darkness")
	user.alpha = 255

	runintent = (user.m_intent == MOVE_INTENT_RUN)

	if(!runintent && moveintent_was_run)
		user.toggle_move_intent()
