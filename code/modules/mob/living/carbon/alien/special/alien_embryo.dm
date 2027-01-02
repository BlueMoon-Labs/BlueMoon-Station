// This is to replace the previous datum/disease/alien_embryo for slightly improved handling and maintainability
// It functions almost identically (see code/datums/diseases/alien_embryo.dm)
/obj/item/organ/body_egg/alien_embryo
	name = "alien embryo"
	icon = 'icons/mob/alien.dmi'
	icon_state = "larva0_dead"
	food_reagents = list(/datum/reagent/consumable/nutriment = 5, /datum/reagent/toxin/acid = 10)
	var/stage = 0
	var/bursting = FALSE

/obj/item/organ/body_egg/alien_embryo/on_find(mob/living/finder)
	..()
	if(stage < 4)
		to_chat(finder, "It's small and weak, barely the size of a foetus.")
	else
		to_chat(finder, "It's grown quite large, and writhes slightly as you look at it.")
		if(prob(10))
			AttemptGrow(0)

/obj/item/organ/body_egg/alien_embryo/on_life()
	. = ..()
	if(!owner)
		return
	switch(stage)
		if(2, 3)
			if(prob(2))
				owner.emote("sneeze")
			if(prob(2))
				owner.emote("cough")
			if(prob(2))
				to_chat(owner, "<span class='danger'>Your throat feels sore.</span>")
			if(prob(2))
				to_chat(owner, "<span class='danger'>Mucous runs down the back of your throat.</span>")
		if(4)
			if(prob(2))
				owner.emote("sneeze")
			if(prob(2))
				owner.emote("cough")
			if(prob(4))
				to_chat(owner, "<span class='danger'>Your muscles ache.</span>")
				if(prob(20))
					owner.take_bodypart_damage(1)
			if(prob(4))
				to_chat(owner, "<span class='danger'>Your stomach hurts.</span>")
				if(prob(20))
					owner.adjustToxLoss(1)
		if(5)
			to_chat(owner, "<span class='danger'>You feel something tearing its way out of your stomach...</span>")
			owner.adjustToxLoss(10)

/obj/item/organ/body_egg/alien_embryo/egg_process()
	if(stage < 5 && prob(3))
		stage++
		INVOKE_ASYNC(src, PROC_REF(RefreshInfectionImage))

	if(stage == 5 && prob(50))
		for(var/datum/surgery/S in owner.surgeries)
			if(S.location == zone && S.operated_limb_id == installed_limb_id(owner) && S.has_current_target() && S.status >= 1 && S.status <= length(S.steps) && ispath(S.steps[S.status], /datum/surgery_step/manipulate_organs))
				INVOKE_ASYNC(src, PROC_REF(AttemptGrow), 0)
				return
		INVOKE_ASYNC(src, PROC_REF(AttemptGrow))



/obj/item/organ/body_egg/alien_embryo/proc/AttemptGrow(var/kill_on_sucess=TRUE)
	var/mob/living/carbon/host = owner
	if(!installed_in(host) || bursting)
		return

	bursting = TRUE
	if(host.training_origin)
		antag_training_burst(kill_on_sucess)
		return

	var/list/candidates = pollGhostCandidates("Хотите сыграть за личинку ксеноморфа, которая вырвется из [host]?", ROLE_ALIEN, null, ROLE_ALIEN, 100, POLL_IGNORE_ALIEN_LARVA)

	if(QDELETED(src))
		return
	if(!installed_in(host))
		bursting = FALSE
		return

	if(!length(candidates))
		bursting = FALSE
		stage = 4
		return

	return burst_from_host(host, pick(candidates), kill_on_sucess)

// После выбора игрока личинка появляется один раз; пересадка яйца отменяет вред прежнему носителю.
/obj/item/organ/body_egg/alien_embryo/proc/burst_from_host(mob/living/carbon/host, mob/dead/observer/ghost, kill_on_success)
	if(!installed_in(host) || QDELETED(ghost))
		if(!QDELETED(src))
			bursting = FALSE
		return
	var/turf/xeno_location = get_turf(host)
	if(!xeno_location)
		bursting = FALSE
		return
	bursting = TRUE
	var/mutable_appearance/overlay = mutable_appearance('icons/mob/alien.dmi', "burst_lie")
	host.add_overlay(overlay)
	var/mob/living/carbon/alien/larva/new_xeno = new(xeno_location)
	if(!QDELETED(new_xeno))
		ghost.transfer_ckey(new_xeno, FALSE)
		if(!QDELETED(new_xeno))
			SEND_SOUND(new_xeno, sound('sound/voice/hiss5.ogg', 0, 0, 0, 100))
			new_xeno.Paralyze(6)
			if(!QDELETED(new_xeno))
				new_xeno.mob_transforming = TRUE
				new_xeno.invisibility = INVISIBILITY_MAXIMUM
				sleep(6)

	// Очистка анимации обязательна и после удаления яйца либо исходного тела.
	if(!QDELETED(host))
		host.cut_overlay(overlay)
	if(!QDELETED(new_xeno))
		new_xeno.mob_transforming = FALSE
		new_xeno.invisibility = 0
		new_xeno.SetParalyzed(0)
	if(QDELETED(src))
		return new_xeno
	if(QDELETED(new_xeno) || !installed_in(host))
		// Уже созданная личинка расходует яйцо, даже если за время анимации его пересадили.
		qdel(src)
		return new_xeno

	if(kill_on_success)
		new_xeno.visible_message(span_danger("[new_xeno] вырывается из [host]!"), span_userdanger("Вы вырываетесь из тела своего прежнего носителя, [host]."), span_italics("Вы слышите треск разрываемой плоти!"))
		if(installed_in(host))
			host.apply_damage(rand(100, 300), BRUTE, zone, FALSE)
			if(installed_in(host))
				var/obj/item/bodypart/chest = host.get_bodypart(zone)
				chest?.drop_organs(host)
				if(!QDELETED(host))
					host.death(FALSE)
	else
		new_xeno.visible_message(span_danger("[new_xeno] выползает из [host]!"), span_userdanger("Вы покидаете тело своего прежнего носителя, [host]."))
		if(installed_in(host))
			host.adjustBruteLoss(40)
	qdel(src)
	return new_xeno


/*----------------------------------------
Proc: AddInfectionImages(C)
Des: Adds the infection image to all aliens for this embryo
----------------------------------------*/
/obj/item/organ/body_egg/alien_embryo/AddInfectionImages(mob/living/carbon/C)
	C ||= owner
	for(var/mob/living/carbon/alien/alien in GLOB.player_list)
		if(alien.client && alien.training_origin == C?.training_origin)
			var/I = image('icons/mob/alien.dmi', loc = C, icon_state = "infected[stage]")
			alien.client.images += I

/*----------------------------------------
Proc: RemoveInfectionImage(C)
Des: Removes all images from the mob infected by this embryo
----------------------------------------*/
/obj/item/organ/body_egg/alien_embryo/RemoveInfectionImages(mob/living/carbon/C)
	for(var/mob/living/carbon/alien/alien in GLOB.player_list)
		if(alien.client)
			for(var/image/I in alien.client.images)
				var/searchfor = "infected"
				if(I.loc == owner && findtext(I.icon_state, searchfor, 1, length(searchfor) + 1))
					qdel(I)
