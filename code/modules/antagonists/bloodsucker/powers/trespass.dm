

/datum/action/cooldown/bloodsucker/targeted/trespass
	name = "Trespass"
	desc = "Станьте туманом и продвиньтесь на две плитки в одном направлении, игнорируя все препятствия, кроме стен. Полезно для того, чтобы проскакивать мимо дверей и баррикад."
	button_icon_state = "power_tres"
	bloodcost = 30
	cooldown_time = 180
	amToggle = FALSE
	//target_range = 2

	bloodsucker_can_buy = TRUE
	must_be_capacitated = FALSE
	can_be_immobilized = TRUE

	var/turf/target_turf		// We need to decide where we're going based on where we clicked. It's not actually the tile we clicked.

/datum/action/cooldown/bloodsucker/targeted/trespass/CheckCanUse(display_error)
	. = ..()
	if(!.)
		return
	if(owner.mob_transforming || !get_turf(owner))
		return FALSE

	return TRUE


/datum/action/cooldown/bloodsucker/targeted/trespass/CheckValidTarget(atom/A)
	// Can't target my tile
	if(A == get_turf(owner) || get_turf(A) == get_turf(owner))
		return FALSE

	return TRUE //  All we care about is destination. Anything you click is fine.


/datum/action/cooldown/bloodsucker/targeted/trespass/CheckCanTarget(atom/A, display_error)
	// NOTE: Do NOT use ..()! We don't want to check distance or anything.

	// Get clicked tile
	var/final_turf = isturf(A) ? A : get_turf(A)

	// Are either tiles WALLS?
	var/turf/from_turf = get_turf(owner)
	var/this_dir // = get_dir(from_turf, target_turf)
	for(var/i=1 to 2)
		// Keep Prev Direction if we've reached final turf
		if(from_turf != final_turf)
			this_dir = get_dir(from_turf, final_turf) // Recalculate dir so we don't overshoot on a diagonal.
		from_turf = get_step(from_turf, this_dir)
		// ERROR! Wall!
		if(iswallturf(from_turf))
			if (display_error)
				var/wallwarning = (i == 1) ? "на вашем пути" : "в пункте назначения"
				to_chat(owner, "<span class='warning'>Стена находится [wallwarning] и мешает вам.</span>")
			return FALSE
	// Done
	target_turf = from_turf

	return TRUE


/datum/action/cooldown/bloodsucker/targeted/trespass/FireTargetedPower(atom/A)
	// set waitfor = FALSE   <---- DONT DO THIS!We WANT this power to hold up ClickWithPower(), so that we can unlock the power when it's done.

	// Find target turf, at or below Atom
	var/mob/living/carbon/user = owner
	var/activation_revision = owner_revision
	var/turf/my_turf = get_turf(owner)

	user.visible_message("<span class='warning'>[user] превращается в облако тумана!</span>", \
					 	 "<span class='notice'>Вы растворяетесь в бесформенном тумане.</span>")


	// Effect Origin
	playsound(get_turf(owner), 'sound/magic/summon_karp.ogg', 60, 1)
	var/datum/effect_system/steam_spread/puff = new /datum/effect_system/steam_spread/()
	puff.effect_type = /obj/effect/particle_effect/smoke/vampsmoke
	puff.set_up(3, 0, my_turf)
	puff.start()

	var/mist_delay = max(5, 20 - level_current * 2.5) // Level up and do this faster.

	// Freeze Me
	user.Stun(mist_delay, ignore_canstun = TRUE)
	var/previous_density = user.density
	user.density = FALSE
	var/invis_was = user.invisibility
	user.invisibility = INVISIBILITY_MAXIMUM

	// LOSE CUFFS

	// Wait...
	sleep(mist_delay / 2)
	if(QDELETED(user))
		return
	if(activation_revision != owner_revision)
		user.density = previous_density
		user.invisibility = invis_was
		return

	// Move & Freeze
	if(isturf(target_turf))
		do_teleport(user, target_turf, no_effects=TRUE, channel = TELEPORT_CHANNEL_QUANTUM) // in teleport.dm?
	user.Stun(mist_delay / 2, ignore_canstun = TRUE)

	// Wait...
	sleep(mist_delay / 2)
	if(QDELETED(user))
		return
	user.density = previous_density
	user.invisibility = invis_was
	if(activation_revision != owner_revision)
		return

	// Un-Hide & Freeze
	user.dir = get_dir(my_turf, target_turf)
	user.Stun(mist_delay / 2, ignore_canstun = TRUE)

	// Effect Destination
	playsound(get_turf(owner), 'sound/magic/summon_karp.ogg', 60, 1)
	puff = new /datum/effect_system/steam_spread/()
	puff.effect_type = /obj/effect/particle_effect/smoke/vampsmoke
	puff.set_up(3, 0, target_turf)
	puff.start()
