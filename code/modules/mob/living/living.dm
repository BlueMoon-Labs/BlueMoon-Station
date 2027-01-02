/mob/living/Initialize(mapload)
	. = ..()
	var/static/next_life_stagger_phase = 0
	life_stagger_phase = next_life_stagger_phase
	// Mix higher bits into the default periodic bucket so work selected by the
	// outer far-Life throttle does not stay permanently synchronized with it.
	life_periodic_phase = next_life_stagger_phase ^ (next_life_stagger_phase >> 2)
	next_life_stagger_phase++
	if(unique_name)
		name = "[name] ([rand(1, 1000)])"
		real_name = name
	var/datum/atom_hud/data/human/medical/advanced/medhud = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
	medhud.add_to_hud(src)
	for(var/datum/atom_hud/data/diagnostic/diag_hud in GLOB.all_huds)
		diag_hud.add_to_hud(src)
	faction += "[REF(src)]"
	stamina_buffer = INFINITY
	UpdateStaminaBuffer()
	GLOB.mob_living_list += src
	if(stat != DEAD)
		become_ai_targetable()

/// Called by subtypes at the end of their own Initialize().
/mob/living/proc/init_unconscious_appearance()
	return

/mob/living/proc/add_generic_humanoid_static_appearance()
	var/image/static_image = image('icons/effects/effects.dmi', src, "static")
	static_image.override = TRUE
	static_image.name = "unknown humanoid"
	var/datum/atom_hud/alternate_appearance/basic/unconscious_obscurity/AA = add_alt_appearance(/datum/atom_hud/alternate_appearance/basic/unconscious_obscurity, "[REF(src)]_unconscious", static_image, NONE)
	if(AA)
		for(var/mob/living/viewer as anything in GLOB.mob_living_list)
			if(viewer.stat == UNCONSCIOUS && viewer != src)
				AA.add_hud_to(viewer)

/mob/living/proc/update_unconscious_visibility(old_stat, new_stat)
	if(new_stat == UNCONSCIOUS && old_stat != UNCONSCIOUS)
		ADD_TRAIT(src, TRAIT_BLOCK_SECHUD, "unconscious_obscurity")
		ADD_TRAIT(src, TRAIT_BLOCK_MEDHUD, "unconscious_obscurity")
		ADD_TRAIT(src, TRAIT_PROSOPAGNOSIA, "unconscious_obscurity")
		if(client)
			var/list/images_to_remove = list()
			for(var/datum/atom_hud/H as anything in GLOB.all_huds)
				if(H.hudusers[src] && (istype(H, /datum/atom_hud/data/human/security) || istype(H, /datum/atom_hud/data/human/medical) || istype(H, /datum/atom_hud/data/diagnostic)))
					H.collect_hud_images_for(src, images_to_remove, check_visibility = FALSE, z_group = HUD_Z_GROUP_ANY)
			if(length(images_to_remove))
				client.images -= images_to_remove
		for(var/datum/atom_hud/alternate_appearance/basic/unconscious_obscurity/AA in GLOB.active_alternate_appearances)
			if(AA.target == src)
				continue
			AA.add_hud_to(src)
	else if(old_stat == UNCONSCIOUS && new_stat != UNCONSCIOUS)
		REMOVE_TRAIT(src, TRAIT_BLOCK_SECHUD, "unconscious_obscurity")
		REMOVE_TRAIT(src, TRAIT_BLOCK_MEDHUD, "unconscious_obscurity")
		REMOVE_TRAIT(src, TRAIT_PROSOPAGNOSIA, "unconscious_obscurity")
		for(var/datum/atom_hud/alternate_appearance/basic/unconscious_obscurity/AA in GLOB.active_alternate_appearances)
			AA.remove_hud_from(src, TRUE)
		// При обмороке снимаются только изображения; членство и число источников худа сохраняются.
		refresh_hud_view_group()
		reload_huds()

/mob/living/prepare_huds()
	..()
	prepare_data_huds()

/// Removes or restores med/sec/diag atom HUDs (floating icons) for admin invisimin stealth.
/mob/living/proc/update_invisimin_data_huds(invisible)
	if(invisible)
		remove_from_all_data_huds()
	else
		if(ishuman(src))
			var/mob/living/carbon/human/H = src
			H.prepare_data_huds()
		else
			var/datum/atom_hud/data/human/medical/advanced/medhud = GLOB.huds[DATA_HUD_MEDICAL_ADVANCED]
			medhud.add_to_hud(src)
			for(var/datum/atom_hud/data/diagnostic/diag_hud in GLOB.all_huds)
				diag_hud.add_to_hud(src)
			prepare_data_huds()

/mob/living/proc/prepare_data_huds()
	med_hud_set_health()
	med_hud_set_status()

/mob/living/Destroy()
	life_function_bindings = null
	QDEL_NULL(life_request)
	QDEL_NULL(nested_life_request)
	end_parry_sequence()
	stop_active_blocking()
	if(LAZYLEN(status_effects))
		// qdel() и be_replaced() вычёркивают эффект из status_effects - обходим копию
		for(var/datum/status_effect/S as anything in status_effects.Copy())
			if(S.on_remove_on_mob_delete) //the status effect calls on_remove when its mob is deleted
				qdel(S)
			else
				S.be_replaced()
	if(ranged_ability)
		ranged_ability.remove_ranged_ability(src)
	if(buckled)
		buckled.unbuckle_mob(src,force=1)
	QDEL_LIST_ASSOC_VAL(ability_actions)
	QDEL_LIST(abilities)
	// Снятие последнего импланта обнуляет список владельца через LAZYREMOVE.
	var/list/owned_implants = implants
	implants = null
	QDEL_LIST(owned_implants)
	QDEL_NULL(vorePanel)
	QDEL_LIST(roundstart_quirks)
	QDEL_LIST(surgeries)
	// Из data-худов моба уже вынул их обработчик COMSIG_PARENT_QDELETING
	QDEL_NULL(ai_controller)
	GLOB.mob_living_list -= src
	GLOB.ssd_mob_list -= src
	// Лейтджойнером бывает и ИИ, и борг - поэтому здесь, а не в human/Destroy
	GLOB.latejoiners -= src
	SSmobs.currentrun -= src
	QDEL_LIST(diseases)
	return ..()

/mob/living/onZImpact(turf/impacted_turf, levels, impact_flags = NONE)
	if(!isgroundlessturf(impacted_turf))
		impact_flags |= ZImpactDamage(impacted_turf, levels)
	return ..()

/// Урон от падения. Возвращает флаги ZIMPACT_*: ими onZImpact() решает, показывать ли сообщение и крутить ли моба.
/mob/living/proc/ZImpactDamage(turf/impacted_turf, levels)
	SHOULD_CALL_PARENT(TRUE)
	. = SEND_SIGNAL(src, COMSIG_LIVING_Z_IMPACT, levels, impacted_turf)
	if(. & ZIMPACT_CANCEL_DAMAGE)
		return .
	//LIQUIDS ADD - landing in liquids softens the fall
	if(impacted_turf.liquids && impacted_turf.liquids.liquid_state >= LIQUID_STATE_WAIST)
		Knockdown(2 SECONDS)
		return . | ZIMPACT_NO_MESSAGE | ZIMPACT_NO_SPIN
	visible_message("<span class='danger'>[src] врезается в [impacted_turf] с тошнотворным звуком!</span>", \
					"<span class='userdanger'>Вы врезаетесь в [impacted_turf] с тошнотворным звуком!</span>")
	adjustBruteLoss((levels * 5) ** 1.5)
	DefaultCombatKnockdown(levels * 50)
	return . | ZIMPACT_NO_MESSAGE


/mob/living/proc/OpenCraftingMenu()
	return

//Generic Bump(). Override MobBump() and ObjBump() instead of this.
/mob/living/Bump(atom/A)
	if(..()) //we are thrown onto something
		return
	if(buckled || now_pushing)
		return
	if(ismob(A))
		var/mob/M = A
		if(MobBump(M))
			return
	if(isobj(A))
		var/obj/O = A
		if(ObjBump(O))
			return
	if(ismovable(A))
		var/atom/movable/AM = A
		if(PushAM(AM, move_force))
			return

/mob/living/Bumped(atom/movable/AM)
	..()
	last_bumped = world.time

//Called when we bump onto a mob
/mob/living/proc/MobBump(mob/M)
	SEND_SIGNAL(src, COMSIG_LIVING_MOB_BUMP, M)
	//Even if we don't push/swap places, we "touched" them, so spread fire
	spreadFire(M)

	if(now_pushing)
		return TRUE

	//Allied AI mobs neither shove nor swap: a cleanly failed step goes to the is_mob_only_blocked_step queue
	if(ai_controller && !client && isliving(M))
		var/mob/living/allied_ai = M
		if(allied_ai.ai_controller && !allied_ai.client && faction_check_mob(allied_ai))
			return TRUE

	var/they_can_move = TRUE

	if(isliving(M))
		var/mob/living/L = M
		they_can_move = CHECK_MOBILITY(L, MOBILITY_MOVE)
		//Also spread diseases
		for(var/thing in diseases)
			var/datum/disease/D = thing
			if(D.spread_flags & DISEASE_SPREAD_CONTACT_SKIN)
				L.ContactContractDisease(D)

		for(var/thing in L.diseases)
			var/datum/disease/D = thing
			if(D.spread_flags & DISEASE_SPREAD_CONTACT_SKIN)
				ContactContractDisease(D)

		//Should stop you pushing a restrained person out of the way
		if(L.pulledby && L.pulledby != src && L.restrained())
			if(!(world.time % 3))
				to_chat(src, span_warning("[L] is restrained, you cannot push past."))
			return TRUE

		if(L.pulling)
			if(ismob(L.pulling))
				var/mob/P = L.pulling
				if(P.restrained())
					if(!(world.time % 3))
						to_chat(src, span_warning("[L] is restraining [P], you cannot push past."))
					return TRUE

	//CIT CHANGES START HERE - makes it so resting stops you from moving through standing folks or over prone bodies without a short delay
		if(!CHECK_MOBILITY(src, MOBILITY_STAND))
			var/origtargetloc = L.loc
			if(!pulledby)
				if(combat_flags & COMBAT_FLAG_ATTEMPTING_CRAWL)
					return TRUE
				if(IS_STAMCRIT(src))
					to_chat(src, "<span class='warning'>You're too exhausted to crawl [(CHECK_MOBILITY(L, MOBILITY_STAND)) ? "under": "over"] [L].</span>")
					return TRUE
				combat_flags |= COMBAT_FLAG_ATTEMPTING_CRAWL
				visible_message("<span class='notice'>[src] is attempting to crawl [(CHECK_MOBILITY(L, MOBILITY_STAND)) ? "under" : "over"] [L].</span>",
					"<span class='notice'>You are now attempting to crawl [(CHECK_MOBILITY(L, MOBILITY_STAND)) ? "under": "over"] [L].</span>",
					target = L, target_message = "<span class='notice'>[src] is attempting to crawl [(CHECK_MOBILITY(L, MOBILITY_STAND)) ? "under" : "over"] you.</span>")
				if(!do_after(src, CRAWLUNDER_DELAY, target = src) || CHECK_MOBILITY(src, MOBILITY_STAND))
					combat_flags &= ~(COMBAT_FLAG_ATTEMPTING_CRAWL)
					return TRUE
			var/src_passmob = (pass_flags & PASSMOB)
			pass_flags |= PASSMOB
			Move(origtargetloc)
			if(!src_passmob)
				pass_flags &= ~PASSMOB
			combat_flags &= ~(COMBAT_FLAG_ATTEMPTING_CRAWL)
			return TRUE
	//END OF CIT CHANGES

	if(moving_diagonally)//no mob swap during diagonal moves.
		return TRUE

	//handle micro bumping on help intent
	if(a_intent == INTENT_HELP)
		if(handle_micro_bump_helping(M))
			return TRUE

	// BLUEMOON ADDITION AHEAD - нельзя поменяться местами со сверхтяжёлым персонажем
	if(M.mob_weight > MOB_WEIGHT_HEAVY)
		return TRUE
	// BLUEMOON ADDITION END

	if(!M.buckled && !M.has_buckled_mobs() && !HAS_TRAIT(M, TRAIT_NOMOBSWAP) && !HAS_TRAIT(src, TRAIT_NOMOBSWAP))
		var/mob_swap = FALSE
		var/too_strong = (M.move_resist > move_force) //can't swap with immovable objects unless they help us
		if(!they_can_move) //we have to physically move them
			if(!too_strong)
				mob_swap = TRUE
		else
			//You can swap with the person you are dragging on grab intent, and restrained people in most cases
			if(M.pulledby == src && !too_strong)
				mob_swap = TRUE
			//restrained people act if they were on 'help' intent to prevent a person being pulled from being separated from their puller
			else if((M.restrained() || M.a_intent == INTENT_HELP) && (restrained() || a_intent == INTENT_HELP))
				mob_swap = TRUE
		if(mob_swap)
			//switch our position with M
			if(loc && !loc.Adjacent(M.loc))
				return TRUE
			now_pushing = TRUE
			var/oldloc = loc
			var/oldMloc = M.loc


			var/M_passmob = (M.pass_flags & PASSMOB) // we give PASSMOB to both mobs to avoid bumping other mobs during swap.
			var/src_passmob = (pass_flags & PASSMOB)
			M.pass_flags |= PASSMOB
			pass_flags |= PASSMOB

			var/move_failed = FALSE
			if(!M.Move(oldloc) || !Move(oldMloc))
				M.forceMove(oldMloc)
				forceMove(oldloc)
				move_failed = TRUE
			if(!src_passmob)
				pass_flags &= ~PASSMOB
			if(!M_passmob)
				M.pass_flags &= ~PASSMOB

			now_pushing = FALSE

			if(!move_failed)
				return TRUE

	//okay, so we didn't switch. but should we push?
	//not if he's not CANPUSH of course
	if(!(M.status_flags & CANPUSH))
		return TRUE
	if(handle_micro_bump_other(M))
		return TRUE
	if(isliving(M))
		var/mob/living/L = M
		if(HAS_TRAIT(L, TRAIT_PUSHIMMUNE) || HAS_TRAIT(L, TRAIT_NOMOBSWAP))
			return TRUE
	if(M.a_intent != INTENT_HELP)
		//If they're a human, and they're not in help intent, block pushing
		if(ishuman(M))
			return TRUE
		//if they are a cyborg, and they're alive and not in help intent, block pushing
		if(iscyborg(M) && M.stat != DEAD)
			return TRUE
	//anti-riot equipment is also anti-push
	for(var/obj/item/I in M.held_items)
		if(!istype(M, /obj/item/clothing))
			if(prob(I.block_chance*2))
				return TRUE

/mob/living/get_photo_description(see_ghosts)
	var/list/holding = list()
	for(var/obj/item/held_item in held_items)
		holding += "[held_item]"
	. = "На снимке также видно: [src]."
	if(health < maxHealth * 0.75)
		. += " Заметны следы ранений."
	if(length(holding))
		. += " В руках — [english_list(holding)]."

//Called when we bump onto an obj
/mob/living/proc/ObjBump(obj/O)
	return

//Called when we want to push an atom/movable
/mob/living/proc/PushAM(atom/movable/AM, force = move_force)
	if(now_pushing)
		return TRUE
	if(moving_diagonally)// no pushing during diagonal moves.
		return TRUE
	if(!client && (mob_size < MOB_SIZE_SMALL))
		return
	now_pushing = TRUE
	SEND_SIGNAL(src, COMSIG_LIVING_PUSHING_MOVABLE, AM)
	var/dir_to_target = get_dir(src, AM)
	// Same turf, e.g. a directional window on our tile: push the way we face
	if(!dir_to_target)
		dir_to_target = dir

	var/push_anchored = FALSE

	// Sandstorm change - stop breaking structures for no raisin!!
	var/mob/living/simple_animal/hostile/angry_fella = src
	if(client || (istype(angry_fella) && angry_fella.target))
		if((AM.move_resist * MOVE_FORCE_CRUSH_RATIO) <= force)
			if(move_crush(AM, move_force, dir_to_target))
				push_anchored = TRUE
		if((AM.move_resist * MOVE_FORCE_FORCEPUSH_RATIO) <= force) //trigger move_crush and/or force_push regardless of if we can push it normally
			if(force_push(AM, move_force, dir_to_target, push_anchored))
				push_anchored = TRUE
	//

	if(ismob(AM))
		var/mob/mob_to_push = AM
		var/atom/movable/mob_buckle = mob_to_push.buckled
		// If we can't pull them because of what they're buckled to, make sure we can push the thing they're buckled to instead.
		// If neither are true, we're not pushing anymore.
		if(mob_buckle && (mob_buckle.buckle_prevents_pull || (force < (mob_buckle.move_resist * MOVE_FORCE_PUSH_RATIO))))
			now_pushing = FALSE
			return
	if((AM.anchored && !push_anchored) || (force < (AM.move_resist * MOVE_FORCE_PUSH_RATIO)))
		now_pushing = FALSE
		return
	if(istype(AM, /obj/structure/window))
		var/obj/structure/window/W = AM
		if(W.fulltile)
			for(var/obj/structure/window/win in get_step(W, dir_to_target))
				now_pushing = FALSE
				return
	if(pulling == AM)
		stop_pulling()
	var/current_dir
	if(isliving(AM))
		current_dir = AM.dir
	if(AM.Move(get_step(AM.loc, dir_to_target), dir_to_target, glide_size))
		AM.add_fingerprint(src)
		Move(get_step(loc, dir_to_target), dir_to_target)
	if(current_dir)
		AM.setDir(current_dir)
	now_pushing = FALSE

// i wish to have a "friendly chat" with whoever made three tail variables instead of one
/mob/proc/has_tail()
	return FALSE

/mob/living/carbon/human/has_tail()
	if(!dna || !dna.species)
		return ..()
	// BLUEMOON CHANGE учитываем хвосты наг и features вместа species
	var/list/F = dna.features // Фичурсы в которых хранятся настоящие хвосты персонажа
	var/list/M = dna.species.mutant_bodyparts // Мутант_бодипарты в которых хранится какой хвост из фичурсов мы используем
	for(var/tail in list("mam_tail", "tail_lizard", "taur", "xenotail"))
		if(M[tail] && F[tail] && (F[tail] != "None")) // простите, я специально
			return TRUE
	return	FALSE
	// BLUEMOON CHANGE END

/mob/living/start_pulling(atom/movable/AM, state, force = pull_force, supress_message = FALSE)
	if(!AM || !src)
		return FALSE
	// ASSERT(ismovable(AM), "[src] attempted to pull [AM ? "[AM], a nonmovable atom" : "a null object"]")
	if(!(AM.can_be_pulled(src, state, force)))
		return FALSE
	if(throwing || !(mobility_flags & MOBILITY_PULL))
		return FALSE
	var/mob/living/prospective_target = AM // BLUEMOON ADD - щит/стойка блокирует перетаскивание
	if(isliving(prospective_target) && prospective_target.can_block_grab_attempt(src))
		return FALSE

	AM.add_fingerprint(src)

	// If we're pulling something then drop what we're currently pulling and pull this instead.
	if(pulling)
		// Are we trying to pull something we are already pulling? Then just stop here, no need to continue.
		if(AM == pulling)
			return FALSE
		stop_pulling()

	changeNext_move(CLICK_CD_GRABBING)

	if(AM.pulledby)
		if(!supress_message)
			AM.pulledby.visible_message("<span class='danger'>[src] has pulled [AM] from [AM.pulledby]'s grip.</span>",
				"<span class='danger'>[src] has pulled [AM] from your grip.</span>", target = src,
				target_message = "<span class='danger'>You have pulled [AM] from [AM.pulledby]'s grip.</span>")
		log_combat(AM, AM.pulledby, "pulled from", src)
		AM.pulledby.stop_pulling() //an object can't be pulled by two mobs at once.

	pulling = AM
	AM.pulledby = src
	if(!supress_message)
		playsound(src.loc, 'sound/weapons/thudswoosh.ogg', 50, 1, -1)
	update_pull_hud_icon()

	if(ismob(AM))
		var/mob/M = AM

		log_combat(src, M, "grabbed", addition="passive grab")
		if(!supress_message && !(iscarbon(AM) && HAS_TRAIT(src, TRAIT_STRONG_GRABBER)))
			if((zone_selected == BODY_ZONE_PRECISE_GROIN) && has_tail() && M.has_tail())
				visible_message("<span class='warning'>[src] оборачивает свой хвост с хвостом [M], утягивая [M.ru_ego()] за собой!</span>", "Вы обернулись хвостиками с [M], утягивая [M.ru_ego()] за собой!", ignored_mobs = M)
				M.show_message("<span class='warning'>[src] обернул[ru_a()] [ru_ego()] хвост с вашим, утягивая за собой!</span>", MSG_VISUAL, "<span class='warning'>Вы чувствуете как <b>что-то</b> окольцовывается вокруг вашего хвоста, утягивая за собой!</span>")

			else // BLUEMOON CHANGES
				visible_message("<span class='warning'>[src] has grabbed [M][(zone_selected == "l_arm" || zone_selected == "r_arm")? " by [M.ru_ego()] hands":" passively"]! [M.mob_weight > MOB_WEIGHT_NORMAL ? "Looks heavy." : ""]</span>",
					"<span class='warning'>You have grabbed [M][(zone_selected == "l_arm" || zone_selected == "r_arm")? " by [M.ru_ego()] hands":" passively"]! [M.mob_weight > MOB_WEIGHT_NORMAL ? "It is hard to pull heavy weight!" : ""]</span>", target = M,
					target_message = "<span class='warning'>[src] has grabbed you[(zone_selected == "l_arm" || zone_selected == "r_arm")? " by your hands":" passively"]!</span>")
		if(!iscarbon(src))
			M.LAssailant = null
		else
			M.LAssailant = WEAKREF(usr)
		if(isliving(M))
			var/mob/living/L = M
			//Share diseases that are spread by touch
			for(var/thing in diseases)
				var/datum/disease/D = thing
				if(D.spread_flags & DISEASE_SPREAD_CONTACT_SKIN)
					L.ContactContractDisease(D)

			for(var/thing in L.diseases)
				var/datum/disease/D = thing
				if(D.spread_flags & DISEASE_SPREAD_CONTACT_SKIN)
					ContactContractDisease(D)

			if(iscarbon(L))
				var/mob/living/carbon/C = L
				if(HAS_TRAIT(src, TRAIT_STRONG_GRABBER))
					C.grippedby(src)
					if(!supress_message && pulling == C && grab_state == GRAB_AGGRESSIVE && HAS_TRAIT_FROM(src, TRAIT_STRONG_GRABBER, WENDIGO_TRAIT))
						do_item_attack_animation(C, ATTACK_EFFECT_WENDIGO_GRIP)

			update_pull_movespeed()

		set_pull_offsets(M, state)

/mob/living/proc/set_pull_offsets(mob/living/M, grab_state = GRAB_PASSIVE)
	if(M.buckled || SEND_SIGNAL(M, COMSIG_COMBAT_MODE_CHECK, COMBAT_MODE_ACTIVE))
		return //don't make them change direction or offset them if they're buckled into something or in combat mode.
	var/offset = 0
	switch(grab_state)
		if(GRAB_PASSIVE)
			offset = GRAB_PIXEL_SHIFT_PASSIVE
		if(GRAB_AGGRESSIVE)
			offset = GRAB_PIXEL_SHIFT_AGGRESSIVE
		if(GRAB_NECK)
			offset = GRAB_PIXEL_SHIFT_NECK
		if(GRAB_KILL)
			offset = GRAB_PIXEL_SHIFT_NECK
	// На одной клетке направления нет: прежний dir оставлял тело сдвинутым к месту, где тянущий был раньше
	var/dir_filter = get_dir(M, src)
	if(dir_filter)
		M.setDir(dir_filter)
	update_pull_layer(M)
	if(ISDIAGONALDIR(dir_filter))
		dir_filter = EWCOMPONENT(dir_filter)
	// От исходного смещения спрайта: у крупных мобов оно ненулевое
	var/target_x = M.get_standard_pixel_x_offset()
	var/target_y = M.get_standard_pixel_y_offset()
	switch(dir_filter)
		if(NORTH)
			target_y += offset
		if(SOUTH)
			target_y -= offset
		if(EAST)
			if(offset && M.lying == 270)
				M.lying = 90
				M.update_transform(FALSE) //force a transformation update, otherwise it'll take a few ticks for update_mobility() to do so
				M.lying_prev = M.lying
			target_x += offset
		if(WEST)
			if(offset && M.lying == 90)
				M.lying = 270
				M.update_transform(FALSE)
				M.lying_prev = M.lying
			target_x -= offset
	if(target_x != M.pixel_x || target_y != M.pixel_y)
		animate(M, pixel_x = target_x, pixel_y = target_y, time = 3, flags = ANIMATION_PARALLEL)

/// Сдвинутый к тянущему спрайт перекрывает его: тот, кто южнее, рисуется поверх. Сбоку и на одной клетке тащимый под тянущим.
/// Дальше по цепочке слой каждого считается от нового слоя предыдущего.
/mob/living/proc/update_pull_layer(mob/living/M)
	var/mob/living/puller = src
	var/list/chain = list(src)
	while(isliving(M) && !(M in chain))
		chain += M
		var/base = M.get_unshifted_layer()
		var/target = base
		// Лежачий и так под стоящими, ручной сдвиг слоя тоже не трогаем
		if(base == puller.get_unshifted_layer())
			target = puller.layer + ((get_dir(M, puller) & NORTH) ? PULL_LAYER_STEP : -PULL_LAYER_STEP)
		if(M.layer == target)
			return
		M.pull_layer_base = base
		M.pull_layer_applied = target
		M.layer = target
		puller = M
		M = M.pulling

/mob/living/proc/get_unshifted_layer()
	return (!isnull(pull_layer_applied) && layer == pull_layer_applied) ? pull_layer_base : layer

/mob/living/proc/reset_pull_layer()
	if(!isnull(pull_layer_applied) && layer == pull_layer_applied)
		layer = pull_layer_base
	pull_layer_base = null
	pull_layer_applied = null
	if(isliving(pulling))
		update_pull_layer(pulling)

/mob/living/proc/reset_pull_offsets(mob/living/M, override)
	if(isliving(M))
		M.reset_pull_layer()
	if(!override && M.buckled)
		return
	animate(M, pixel_x = M.get_standard_pixel_x_offset(), pixel_y = M.get_standard_pixel_y_offset(), time = 3, flags = ANIMATION_PARALLEL)

//mob verbs are a lot faster than object verbs
//for more info on why this is not atom/pull, see examinate() in mob.dm
/mob/living/verb/pulled(atom/movable/AM as mob|obj in oview(1))
	set name = "Pull"
	set category = "Object"

	if(istype(AM) && Adjacent(AM))
		start_pulling(AM)
	else
		stop_pulling()

/mob/living/stop_pulling()
	if(ismob(pulling))
		reset_pull_offsets(pulling)
	..()
	update_pull_movespeed()
	update_pull_hud_icon()
	SEND_SIGNAL(src, COMSIG_LIVING_STOPPED_PULLING)

/mob/living/verb/stop_pulling1()
	set name = "Stop Pulling"
	set category = "IC"
	stop_pulling()

//same as above
/mob/living/pointed(atom/A as mob|obj|turf in fov_view())
	if(incapacitated())
		return FALSE
	if(HAS_TRAIT(src, TRAIT_DEATHCOMA))
		return FALSE
	if(!..())
		return FALSE
	visible_message("<b>[src]</b> показывает на [A].", "<span class='notice'>Вы показываете на [A].</span>")
	return TRUE

/mob/living/verb/succumb()
	set name = "Succumb"
	set category = "IC"
	if(src.has_status_effect(/datum/status_effect/chem/enthrall))
		var/datum/status_effect/chem/enthrall/E = src.has_status_effect(/datum/status_effect/chem/enthrall)
		if(E.phase < 3)
			if(HAS_TRAIT(src, TRAIT_MINDSHIELD))
				to_chat(src, "<span class='notice'>Your mindshield prevents your mind from giving in!</span>")
			else if(src.mind.assigned_role in GLOB.command_positions)
				to_chat(src, "<span class='notice'>Your dedication to your department prevents you from giving in!</span>")
			else
				E.enthrallTally += 20
				to_chat(src, "<span class='notice'>You give into [E.master]'s influence.</span>")
	if (InCritical())
		log_message("Has succumbed to death while in [InFullCritical() ? "hard":"soft"] critical with [round(health, 0.1)] points of health!", LOG_ATTACK)
		adjustOxyLoss(health - HEALTH_THRESHOLD_DEAD)
		updatehealth()
		to_chat(src, "<span class='notice'>You have given up life and succumbed to death.</span>")
		visible_message(span_boldnotice("Кажется, [src] [gender == MALE ? "сдался" : "сдалась"].")) // BLUEMOON - SUCCUMB_MESSAGE - ADD
		death()

/mob/living/incapacitated(ignore_restraints = FALSE, ignore_grab = FALSE, check_immobilized = FALSE, ignore_stasis = FALSE)
	if(stat || IsUnconscious() || IsStun() || IsParalyzed() || (combat_flags & COMBAT_FLAG_HARD_STAMCRIT) || (check_immobilized && IsImmobilized()) || (!ignore_restraints && restrained(ignore_grab)) || (!ignore_stasis && IS_IN_STASIS(src)))
		return TRUE

/mob/living/canUseStorage()
	if (get_num_arms() <= 0)
		return FALSE
	return TRUE

/mob/living/proc/InCritical()
	return (health <= crit_threshold && (stat == SOFT_CRIT || stat == UNCONSCIOUS))

/mob/living/proc/InFullCritical()
	return (health <= HEALTH_THRESHOLD_FULLCRIT && stat == UNCONSCIOUS)

//This proc is used for mobs which are affected by pressure to calculate the amount of pressure that actually
//affects them once clothing is factored in. ~Errorage
/mob/living/proc/calculate_affecting_pressure(pressure)
	return pressure


/mob/living/proc/adjustBodyTemp(actual, desired, incrementboost)
	var/temperature = actual
	var/difference = abs(actual-desired)	//get difference
	var/increments = difference/10 //find how many increments apart they are
	var/change = increments*incrementboost	// Get the amount to change by (x per increment)

	// Too cold
	if(actual < desired)
		temperature += change
		if(actual > desired)
			temperature = desired
	// Too hot
	if(actual > desired)
		temperature -= change
		if(actual < desired)
			temperature = desired
	return temperature



/mob/living/proc/getMaxHealth()
	return maxHealth

/mob/living/proc/setMaxHealth(newMaxHealth)
	maxHealth = newMaxHealth

// MOB PROCS //END

/mob/living/proc/mob_sleep()
	set name = "Sleep"
	set category = "IC"

	// BLUEMOON ADD START - невозможно уснуть, пока тебя оперируют
	if(surgeries.len)
		to_chat(src, "<span class='danger'>На мне хотят провести операцию, я не могу заставить себя уснуть!</span>")
		return
	// BLUEMOON ADD END
	if(IsSleeping())
		to_chat(src, "<span class='notice'>You are already sleeping.</span>")
		return
	else
		if(tgui_alert(src, "Вы уверены, что хотите немного поспать?", "Сон", list("Да", "Нет")) == "Да" && !QDELETED(src))
			SetSleeping(400) //Short nap
			voluntary_sleep_until = world.time + 400

/mob/proc/get_contents()

/*CIT CHANGE - comments out lay_down proc to be modified in modular_citadel
/mob/living/proc/lay_down()
	set name = "Rest"
	set category = "IC"

	resting = !resting
	to_chat(src, "<span class='notice'>You are now [resting ? "resting" : "getting up"].</span>")
	update_canmove()
*/

//Recursive function to find everything a mob is holding. Really shitty proc tbh.
/mob/living/get_contents()
	var/list/ret = list()
	ret |= contents						//add our contents
	for(var/i in ret.Copy())			//iterate storage objects
		var/atom/A = i
		SEND_SIGNAL(A, COMSIG_TRY_STORAGE_RETURN_INVENTORY, ret)
	for(var/obj/item/folder/F in ret.Copy())		//very snowflakey-ly iterate folders
		ret |= F.contents
	return ret

// Living mobs use can_inject() to make sure that the mob is not syringe-proof in general.
/mob/living/proc/can_inject(mob/user, error_msg, target_zone, penetrate_thick = FALSE, bypass_immunity = FALSE)
	return TRUE

// Syringe-specific gate. Non-human mobs don't have human clothing layers, so this is a
// thin wrapper around can_inject() that only converts pierce_level to penetrate_thick.
/mob/living/proc/can_inject_syringe(mob/user, error_msg, target_zone, pierce_level = SYRINGE_PIERCE_NONE)
	return can_inject(user, error_msg, target_zone, pierce_level >= SYRINGE_PIERCE_ALL)

/mob/living/is_injectable(allowmobs = TRUE)
	return (allowmobs && reagents && can_inject())

/mob/living/is_drawable(allowmobs = TRUE)
	return (allowmobs && reagents && can_inject())

/mob/living/proc/get_organ_target()
	var/mob/shooter = src
	var/t = shooter.zone_selected
	if ((t in list( BODY_ZONE_PRECISE_EYES, BODY_ZONE_PRECISE_MOUTH )))
		t = BODY_ZONE_HEAD
	var/def_zone = ran_zone(t)
	return def_zone


/mob/living/proc/updatehealth()
	if(status_flags & GODMODE)
		return
	health = maxHealth - getOxyLoss() - getToxLoss() - getFireLoss() - getBruteLoss() - getCloneLoss()
	staminaloss = getStaminaLoss()
	update_stat()
	med_hud_set_health()
	med_hud_set_status()
	update_health_hud()

/mob/living/update_health_hud()
	var/severity = 0
	var/healthpercent = (health/maxHealth) * 100
	if(hud_used?.healthdoll) //to really put you in the boots of a simplemob
		var/atom/movable/screen/healthdoll/living/livingdoll = hud_used.healthdoll
		switch(healthpercent)
			if(100 to INFINITY)
				livingdoll.icon_state = "living0"
			if(80 to 100)
				livingdoll.icon_state = "living1"
				severity = 1
			if(60 to 80)
				livingdoll.icon_state = "living2"
				severity = 2
			if(40 to 60)
				livingdoll.icon_state = "living3"
				severity = 3
			if(20 to 40)
				livingdoll.icon_state = "living4"
				severity = 4
			if(1 to 20)
				livingdoll.icon_state = "living5"
				severity = 5
			else
				livingdoll.icon_state = "living6"
				severity = 6
		if(!livingdoll.filtered)
			livingdoll.filtered = TRUE
			var/icon/mob_mask = icon(icon, icon_state)
			if(mob_mask.Height() > world.icon_size || mob_mask.Width() > world.icon_size)
				var/health_doll_icon_state = health_doll_icon ? health_doll_icon : "megasprite"
				mob_mask = icon('icons/mob/screen_gen.dmi', health_doll_icon_state) //swap to something generic if they have no special doll
			UNLINT(livingdoll.filters += filter(type="alpha", icon = mob_mask))
			livingdoll.filters += filter(type="drop_shadow", size = -1)
	if(severity > 0)
		overlay_fullscreen("brute", /atom/movable/screen/fullscreen/scaled/brute, severity)
	else
		clear_fullscreen("brute")

//Proc used to resuscitate a mob, for full_heal see fully_heal()
/mob/living/proc/revive(full_heal = FALSE, admin_revive = FALSE, excess_healing = 0, post_revive_effects = FALSE, medical_revive = FALSE)
	if(stat == DEAD && medical_revive && !can_be_medically_revived())
		return FALSE
	var/datum/mind/patient_mind = mind
	SEND_SIGNAL(src, COMSIG_LIVING_REVIVE, full_heal, admin_revive)
	if(QDELETED(src) || (medical_revive && stat == DEAD && (mind != patient_mind || !can_be_medically_revived())))
		return FALSE
	if(excess_healing)
		adjustOxyLoss(-excess_healing, updating_health = FALSE)
		adjustToxLoss(-excess_healing, updating_health = FALSE, forced = TRUE) //slime friendly
		updatehealth()
	if(full_heal)
		fully_heal(admin_revive)
	if(QDELETED(src) || (medical_revive && stat == DEAD && (mind != patient_mind || !can_be_medically_revived())))
		return FALSE
	if(stat == DEAD && can_be_revived())
		REMOVE_TRAIT(src, TRAIT_VITALITY_MATRIX_CONSUMED, "vitality_matrix")
		remove_from_dead_mob_list()
		add_to_alive_mob_list()
		suiciding = 0
		set_stat(UNCONSCIOUS) //the mob starts unconscious,
		if(!eye_blind)
			blind_eyes(1)
		updatehealth() //then we check if the mob should wake up.
		update_mobility()
		update_sight()
		clear_alert("not_enough_oxy")
		reload_fullscreen()
		if(post_revive_effects) // Эффект вспышки, спутанности и помутнённого зрения после возвращения с того света
			adjust_blurriness(20)
			Dizzy(20)
			flash_act(override_blindness_check = 1, override_protection = 1, visual = 1, duration = rand(12, 15))
		. = TRUE
		if(excess_healing)
			INVOKE_ASYNC(src, PROC_REF(emote), "gasp")
			log_combat(src, src, "revived")
		if(mind)
			for(var/S in mind.spell_list)
				var/obj/effect/proc_holder/spell/spell = S
				spell.UpdateButton()

		// Play a local revive sound for the revived mob with a small chance
		if(prob(5))
			SEND_SOUND(src, 'modular_bluemoon/sound/effects/re-zero.ogg')

//proc used to remove all immobilisation effects + reset stamina
/mob/living/proc/remove_CC(should_update_mobility = TRUE)
	SetAllImmobility(0, FALSE)
	setStaminaLoss(0)
	SetUnconscious(0, FALSE)
	if(should_update_mobility)
		update_mobility()

//proc used to completely heal a mob.
/mob/living/proc/fully_heal(admin_revive = FALSE)
	restore_blood()
	setToxLoss(0, 0) //zero as second argument not automatically call updatehealth().
	setOxyLoss(0, 0)
	setCloneLoss(0, 0)
	setStaminaLoss(0, 0)
	SetUnconscious(0, FALSE)
	set_disgust(0)
	SetAllImmobility(0, FALSE)
	SetSleeping(0, FALSE)
	radiation = 0
	set_nutrition(NUTRITION_LEVEL_FED + 50)
	set_thirst(THIRST_LEVEL_BIT_THIRSTY + 50)
	bodytemperature = BODYTEMP_NORMAL
	set_blindness(0)
	set_blurriness(0)
	cure_nearsighted()
	cure_blind()
	cure_husk()
	if(admin_revive)
		cure_fakedeath(/datum/reagent/toxin/zombiepowder)
	hallucination = 0
	heal_overall_damage(INFINITY, INFINITY, INFINITY, FALSE, FALSE, FALSE, forced = admin_revive) // Лечим органические и роботизированные конечности; здоровье пересчитаем после полного восстановления.
	ExtinguishMob()
	fire_stacks = 0
	confused = 0
	update_mobility()
	// Пересчёт обязателен и без повреждений конечностей: OXY, TOX и CLONE обнулены без обновления.
	updatehealth()

// Проверяет доступность сознания для медицинского оживления независимо от повреждений тела.
/mob/living/proc/can_be_medically_revived(require_player = TRUE)
	if(suiciding || hellbound || !owns_soul())
		return FALSE
	// Запрет клонирования после поглощения не запрещает восстановить и реанимировать тело.
	if(HAS_TRAIT_NOT_FROM(src, TRAIT_NOCLONE, CHANGELING_DRAIN))
		return FALSE
	if(client || is_antag_training_patient())
		return TRUE
	// Сохраняем штатное лечение животных-НПС, у которых никогда не было игрока.
	if(!mind && !ckey && (isanimal(src) || ismonkey(src)))
		return TRUE
	// Пустая оболочка ИИ не имеет собственной личности: её ремонтируют перед подключением ядра.
	if(!mind && !ckey && iscyborg(src))
		var/mob/living/silicon/robot/robot = src
		if(robot.shell && !robot.deployed)
			return TRUE
	if(!mind || mind.current != src)
		return FALSE
	var/mob/dead/observer/ghost = get_ghost(even_if_they_cant_reenter = TRUE)
	if(ghost && !ghost.can_reenter_corpse)
		return FALSE
	// Для диагностики отделяем временное отсутствие игрока от запрета возвращения.
	return !require_player || !!ghost?.client

// Проверяет, сможет ли восстановленное тело поддерживать жизнь.
/mob/living/proc/can_be_revived()
	. = 1
	if(health <= HEALTH_THRESHOLD_DEAD)
		return FALSE

/mob/living/proc/update_damage_overlays()
	return

/mob/living/Crossed(atom/movable/AM)
	. = ..()
	for(var/obj/item/worn in contents)
		if((worn.item_flags & IN_INVENTORY) && !(worn in held_items))
			SEND_SIGNAL(worn, COMSIG_ITEM_WEARERCROSSED, AM)

/mob/living/proc/makeTrail(turf/target_turf, turf/start, direction)
	if(!has_gravity() || !isturf(start) || !blood_volume)
		return
	var/blood_exists = locate(/obj/effect/decal/cleanable/trail_holder) in start

	var/trail_type = getTrail()
	if(!trail_type)
		return

	var/brute_ratio = round(getBruteLoss() / maxHealth, 0.1)
	if(blood_volume < max(BLOOD_VOLUME_NORMAL*(1 - brute_ratio * 0.25), 0))//don't leave trail if blood volume below a threshold
		return

	var/bleed_amount = bleedDragAmount()
	blood_volume = max(blood_volume - bleed_amount, 0) 					//that depends on our brute damage.
	if(bleed_amount < 0.1)
		return
	var/newdir = get_dir(target_turf, start)
	if(newdir != direction)
		newdir = newdir | direction
		if(newdir == (NORTH|SOUTH))
			newdir = NORTH
		else if(newdir == (EAST|WEST))
			newdir = EAST
	if((newdir in GLOB.cardinals) && (prob(50)))
		newdir = turn(get_dir(target_turf, start), 180)
	if(!blood_exists)
		new /obj/effect/decal/cleanable/trail_holder(start, get_static_viruses())

	for(var/obj/effect/decal/cleanable/trail_holder/TH in start)
		if((!(newdir in TH.existing_dirs) || trail_type == "trails_1" || trail_type == "trails_2") && TH.existing_dirs.len <= 16) //maximum amount of overlays is 16 (all light & heavy directions filled)
			TH.existing_dirs += newdir
			TH.add_overlay(image('icons/effects/blood.dmi', trail_type, dir = newdir))
			TH.transfer_mob_blood_dna(src)

/mob/living/carbon/human/makeTrail(turf/T)
	if((NOBLOOD in dna.species.species_traits) || !is_bleeding() || bleedsuppress)
		return
	..()

///Returns how much blood we're losing from being dragged a tile, from [mob/living/proc/makeTrail]
/mob/living/proc/bleedDragAmount()
	var/brute_ratio = round(getBruteLoss() / maxHealth, 0.1)
	return max(1, brute_ratio * 2)

/mob/living/carbon/bleedDragAmount()
	var/bleed_amount = 0
	for(var/i in all_wounds)
		var/datum/wound/iter_wound = i
		bleed_amount += iter_wound.drag_bleed_amount()
	return bleed_amount

/mob/living/proc/getTrail()
	if(getBruteLoss() < 300)
		return pick("ltrails_1", "ltrails_2")
	else
		return pick("trails_1", "trails_2")

/mob/living/experience_pressure_difference(pressure_difference, direction, pressure_resistance_prob_delta = 0)
	if(buckled)
		return
	if(client && client.move_delay >= world.time + world.tick_lag*2)
		pressure_resistance_prob_delta -= 30

	var/list/turfs_to_check = list()

	if(has_limbs)
		var/turf/T = get_step(src, angle2dir(dir2angle(direction)+90))
		if (T)
			turfs_to_check += T

		T = get_step(src, angle2dir(dir2angle(direction)-90))
		if(T)
			turfs_to_check += T

		for(var/t in turfs_to_check)
			T = t
			if(T.density)
				pressure_resistance_prob_delta -= 20
				continue
			for (var/atom/movable/AM in T)
				if (AM.density && AM.anchored)
					pressure_resistance_prob_delta -= 20
					break
	if(!force_moving)
		..(pressure_difference, direction, pressure_resistance_prob_delta)

/mob/living/can_resist()
	return CheckResistCooldown() && CHECK_MOBILITY(src, MOBILITY_RESIST)

/// Resist verb for attempting to get out of whatever is restraining your motion. Gives you resist clickdelay if do_resist() returns true.
/mob/living/verb/resist()
	set name = "Resist"
	set category = "IC"

	DEFAULT_QUEUE_OR_CALL_VERB(VERB_CALLBACK(src, PROC_REF(execute_resist)))

///Proc version of the resist verb so SSverb_manager can defer it under load.
/mob/living/proc/execute_resist()
	if(!can_resist())
		return

	if(do_resist())
		MarkResistTime()
		DelayNextAction(CLICK_CD_RESIST)

/// The actual proc for resisting. Return TRUE to give CLICK_CD_RESIST clickdelay.
/mob/living/proc/do_resist()
	set waitfor = FALSE			// some of these sleep.
	SEND_SIGNAL(src, COMSIG_LIVING_RESIST, src)
	//resisting grabs (as if it helps anyone...)
	// only works if you're not cuffed.
	if(!restrained(ignore_grab = TRUE) && pulledby)
		var/old_gs = pulledby.grab_state
		attempt_resist_grab(FALSE)
		// Return as we should only resist one thing at a time. Give clickdelay if the grab wasn't passive.
		return old_gs? TRUE : FALSE

	// unbuckling yourself. stops the chain if you try it.
	if(buckled)
		log_combat(src, buckled, "resisted buckle")
		return resist_buckle()

	// CIT CHANGE - climbing out of a gut.
	if(attempt_vr(src,"vore_process_resist",args))
		//Sure, give clickdelay for anti spam. shouldn't be combat voring anyways.
		return TRUE

	//Breaking out of a container (Locker, sleeper, cryo...)
	if(isobj(loc))
		var/obj/C = loc
		C.container_resist(src)
		// This shouldn't give clickdelays sometime (e.g. going out of a mech/unwelded and unlocked locker/disposals bin/etc) but there's so many overrides that I am not going to bother right now.
		return TRUE

	if(CHECK_MOBILITY(src, MOBILITY_MOVE))
		if(on_fire)
			resist_fire() //stop, drop, and roll
			// Give clickdelay
			return TRUE

	if(resting) //cit change - allows resisting out of resting
		resist_a_rest() // ditto
		// DO NOT GIVE CLCIKDELAY - resist_a_rest() handles spam prevention. Somewhat.
		return FALSE

	if(CHECK_MOBILITY(src, MOBILITY_USE) && resist_embedded()) //Citadel Change for embedded removal memes - requires being able to use items.
		// DO NOT GIVE DEFAULT CLICKDELAY - This is a combat action.
		DelayNextAction(CLICK_CD_MELEE)
		return FALSE

	resist_restraints() //trying to remove cuffs.
	// DO NOT GIVE CLICKDELAY
	return FALSE

/// Proc to resist a grab. moving_resist is TRUE if this began by someone attempting to move. Return FALSE if still grabbed/failed to break out. Use this instead of resist_grab() directly.
/mob/proc/attempt_resist_grab(moving_resist, forced, log = TRUE)
	if(!pulledby)	//not being grabbed
		return TRUE
	var/old_gs = pulledby.grab_state		//how strong the grab is
	var/old_pulled = pulledby
	var/success = do_resist_grab(moving_resist, forced)
	if(log)
		log_combat(src, old_pulled, "[success? "successfully broke free of" : "failed to resist"] a grab of strength [old_gs][moving_resist? " (moving)":""][forced? " (forced)":""]")
	return success

/*!
 * Proc that actually does the grab resisting. Return TRUE if successful. Does not check that a grab exists! Use attempt_resist_grab() instead of this in general!
 * Forced is if something other than the user mashing movement keys/pressing resist button did it, silent is if it makes messages (like "attempted to resist" and "broken free").
 * Forced does NOT force success!
 */
/mob/proc/do_resist_grab(moving_resist, forced, silent = FALSE)
	return FALSE

/mob/living/do_resist_grab(moving_resist, forced, silent = FALSE)
	. = ..()
	var/escchance
	if(HAS_TRAIT(src, TRAIT_GARROTED))
		escchance = 3
	else if(istype(mind, /datum/mind) && istype(mind.martial_art, /datum/martial_art) && mind.martial_art.can_use(src))
		escchance = mind.martial_art.resist_grab_chance
	else // Обычно БИ будет всегда и "базовому" уже выставлено 30, фейлчек для ТЕОРЕТИЧЕСКИХ случаев отсутствия
		escchance = 30
	if(pulledby.grab_state > GRAB_PASSIVE)
		if(CHECK_MOBILITY(src, MOBILITY_RESIST) && prob(escchance/pulledby.grab_state))
			pulledby.visible_message(span_danger("[src] вырывается из хватки [pulledby]!"),
				span_danger("[src] вырывается из вашей хватки!"), target = src,
				target_message = span_danger("Вы вырвались из хватки [pulledby]!"))
			pulledby.stop_pulling()
			return TRUE
		else if(moving_resist && client) //we resisted by trying to move // this is a horrible system and whoever thought using client instead of mob is okay is not an okay person
			client.move_delay = world.time + 20
		pulledby.visible_message(span_danger("[src] сопротивляется хватке [pulledby]!"),
			span_danger("[src] сопротивляется вашей хватке!"), target = src,
			target_message = span_danger("Вы сопротивляетесь хватке [pulledby]!"))
	else
		pulledby.stop_pulling()
		return TRUE

/mob/living/proc/resist_buckle()
	buckled?.user_unbuckle_mob(src,src)

/mob/living/proc/resist_fire()
	return

/mob/living/proc/resist_restraints()
	return

/mob/living/proc/get_visible_name()
	return name

/mob/living/update_gravity(has_gravity,override = 0)
	. = ..()
	update_gravity_inversion(has_gravity)
	if(!SSticker.HasRoundStarted())
		return
	if(has_gravity <= NEGATIVE_GRAVITY)
		throw_alert("gravity", /atom/movable/screen/alert/negative)
	else if(!has_gravity)
		throw_alert("gravity", /atom/movable/screen/alert/weightless)
	else if(has_gravity <= STANDARD_GRAVITY)
		clear_alert("gravity")
	else if(has_gravity >= GRAVITY_DAMAGE_TRESHOLD)
		throw_alert("gravity", /atom/movable/screen/alert/veryhighgravity)
	else
		throw_alert("gravity", /atom/movable/screen/alert/highgravity)
	if(!override && !is_flying())
		float(!has_gravity)

/mob/living/float(on)
	if(throwing)
		return
	var/fixed = 0
	if(anchored || (buckled && buckled.anchored))
		fixed = 1
	if(on && !(movement_type & FLOATING) && !fixed)
		animate(src, pixel_z = 2, time = 10, loop = -1, flags = ANIMATION_RELATIVE)
		animate(pixel_z = -4, time = 10, loop = -1, flags = ANIMATION_RELATIVE)
		setMovetype(movement_type | FLOATING)
	else if(((!on || fixed) && (movement_type & FLOATING)))
		animate(src, pixel_z = get_standard_pixel_y_offset(lying), time = 10)
		setMovetype(movement_type & ~FLOATING)

// The src mob is trying to strip an item from someone
// Override if a certain type of mob should be behave differently when stripping items (can't, for example)
/mob/living/stripPanelUnequip(obj/item/what, mob/who, where)
	if(HAS_TRAIT(what, TRAIT_NODROP))
		to_chat(src, "<span class='warning'>You can't remove \the [what.name], it appears to be stuck!</span>")
		return
	var/strip_mod = 1
	var/strip_silence = FALSE
	if(ishuman(src)) //carbon doesn't actually wear gloves
		var/mob/living/carbon/C = src
		var/obj/item/clothing/gloves/G = C.gloves
		if(istype(G))
			strip_mod = G.strip_mod
			strip_silence = G.strip_silence
	if(!strip_silence)
		who.visible_message("<span class='danger'>[src] tries to remove [who]'s [what.name].</span>", \
					"<span class='userdanger'>[src] tries to remove your [what.name].</span>", target = src,
					target_message = "<span class='danger'>You try to remove [who]'s [what.name].</span>")
		what.add_fingerprint(src)
		if(ishuman(who))
			var/mob/living/carbon/human/victim_human = who
			if(victim_human.key && !victim_human.client) // AKA braindead
				if(victim_human.stat <= SOFT_CRIT && LAZYLEN(victim_human.afk_thefts) <= AFK_THEFT_MAX_MESSAGES)
					var/list/new_entry = list(list(src.name, "tried unequipping your [what]", world.time))
					LAZYADD(victim_human.afk_thefts, new_entry)
	else
		to_chat(src,"<span class='notice'>You try to remove [who]'s [what.name].</span>")
		what.add_fingerprint(src)
	if(do_mob(src, who, round(what.strip_delay / strip_mod), timed_action_flags = IGNORE_HELD_ITEM))
		if(what && Adjacent(who))
			if(islist(where))
				var/list/L = where
				if(what == who.get_item_for_held_index(L[2]))
					if(who.dropItemToGround(what))
						if(!put_in_hands(what))
							what.forceMove(drop_location())
						log_combat(src, who, "stripped [what] off")
			if(what == who.get_item_by_slot(where))
				if(who.dropItemToGround(what))
					if(!can_hold_items() || !put_in_hands(what))
						what.forceMove(drop_location())
					log_combat(src, who, "stripped [what] off")

// The src mob is trying to place an item on someone
// Override if a certain mob should be behave differently when placing items (can't, for example)
/mob/living/stripPanelEquip(obj/item/what, mob/who, where)
	what = src.get_active_held_item()
	if(what && HAS_TRAIT(what, TRAIT_NODROP))
		to_chat(src, "<span class='warning'>You can't put \the [what.name] on [who], it's stuck to your hand!</span>")
		return
	if(what)
		var/list/where_list
		var/final_where

		if(islist(where))
			where_list = where
			final_where = where[1]
		else
			final_where = where

		if(!what.mob_can_equip(who, src, final_where, TRUE, TRUE))
			to_chat(src, "<span class='warning'>\The [what.name] doesn't fit in that place!</span>")
			return

		if(ishuman(who))
			var/mob/living/carbon/human/victim_human = who
			if(victim_human.key && !victim_human.client) // AKA braindead
				if(victim_human.stat <= SOFT_CRIT && LAZYLEN(victim_human.afk_thefts) <= AFK_THEFT_MAX_MESSAGES)
					var/list/new_entry = list(list(src.name, "tried equipping you with [what]", world.time))
					LAZYADD(victim_human.afk_thefts, new_entry)

		who.visible_message("<span class='notice'>[src] tries to put [what] on [who].</span>",
			"<span class='notice'>[src] tries to put [what] on you.</span>", target = src,
			target_message = "<span class='notice'>You try to put [what] on [who].</span>")
		if(do_mob(src, who, what.equip_delay_other))
			if(what && Adjacent(who) && what.mob_can_equip(who, src, final_where, TRUE, TRUE))
				if(temporarilyRemoveItemFromInventory(what))
					if(where_list)
						if(!who.put_in_hand(what, where_list[2]))
							what.forceMove(get_turf(who))
					else
						who.equip_to_slot(what, where, TRUE)

/mob/living/singularity_pull(S, current_size)
	..()
	if(move_resist == INFINITY)
		return
	if(current_size >= STAGE_FIVE) //your puny magboots/wings/whatever will not save you against five level singularity
		throw_at(S, 14, 3, src, TRUE)
	else if(!src.mob_negates_gravity())
		step_towards(src,S)

/// Helper proc that causes the mob to do a jittering animation by jitter_amount.
/mob/living/proc/do_jitter_animation(jitter_amount = 100)
	// Целая амплитуда: каждая новая пара pixel_w/pixel_z - запись в таблице аппирансов у каждого зрителя до конца сессии
	var/amplitude = round(min(4, (jitter_amount / 100) + 1))
	var/pixel_w_diff = rand(-amplitude, amplitude)
	var/pixel_z_diff = rand(-round(amplitude / 3), round(amplitude / 3))
	animate(src, pixel_w = pixel_w_diff, pixel_z = pixel_z_diff , time = 0.2 SECONDS, loop = 6, flags = ANIMATION_RELATIVE|ANIMATION_PARALLEL)
	animate(pixel_w = -pixel_w_diff , pixel_z = -pixel_z_diff , time = 0.2 SECONDS, flags = ANIMATION_RELATIVE)

/mob/living/proc/get_temperature(datum/gas_mixture/environment)
	var/loc_temp = environment ? environment.return_temperature() : T0C
	if(isobj(loc))
		var/obj/oloc = loc
		var/obj_temp = oloc.return_temperature()
		if(obj_temp != null)
			loc_temp = obj_temp
	else if(isspaceturf(get_turf(src)))
		var/turf/heat_turf = get_turf(src)
		loc_temp = heat_turf.return_temperature()
	return loc_temp

/mob/living/proc/get_standard_pixel_x_offset(lying = 0)
	return initial(pixel_x)

/mob/living/proc/get_standard_pixel_y_offset(lying = 0)
	return initial(pixel_y)

/mob/living/cancel_camera()
	..()
	cameraFollow = null

/mob/living/proc/can_track(mob/living/user)
	//basic fast checks go first. When overriding this proc, I recommend calling ..() at the end.
	var/turf/T = get_turf(src)
	if(!T)
		return FALSE
	if(is_centcom_level(T.z)) //dont detect mobs on centcom
		return FALSE
	if(is_away_level(T.z))
		return FALSE
	if(user != null && src == user)
		return FALSE
	if(invisibility || alpha == 0)//cloaked
		return FALSE
	if(digitalcamo || digitalinvis)
		return FALSE

	// Now, are they viewable by a camera? (This is last because it's the most intensive check)
	if(!near_camera(src))
		return FALSE

	return TRUE

//used in datum/reagents/reaction() proc
/mob/living/proc/get_permeability_protection(list/target_zones)
	return FALSE

/mob/living/proc/harvest(mob/living/user) //used for extra objects etc. in butchering
	return

/mob/living/canUseTopic(atom/movable/M, be_close=FALSE, no_dextery=FALSE, no_tk=FALSE, check_resting=FALSE, silent = FALSE)
	if(incapacitated())
		if(!silent)
			to_chat(src, "<span class='warning'>Вы не можете этого сделать в нынешнем состоянии!</span>")
		return FALSE
	if(be_close && !in_range(M, src))
		if(!silent)
			to_chat(src, "<span class='warning'>Вы слишком далеко!</span>")
		return FALSE
	if(!no_dextery && !IsAdvancedToolUser()) // BLUEMOON EDIT - раньше проверка была инвертирована и отсекала вообще всех без флага NO_DEXTERY
		if(!silent)
			to_chat(src, "<span class='warning'>У тебя не хватит ловкости, чтобы сделать это!</span>")
		return FALSE
	return TRUE

/mob/living/proc/can_use_guns(obj/item/G)//actually used for more than guns!
	if(G.trigger_guard != TRIGGER_GUARD_ALLOW_ALL && !IsAdvancedToolUser())
		to_chat(src, "<span class='warning'>У тебя не хватит ловкости, чтобы сделать это!</span>")
		return FALSE
	return TRUE

/mob/living/proc/update_stamina()
	return

/mob/living/carbon/alien/update_stamina()
	return

/mob/living/proc/owns_soul()
	if(mind)
		return mind.soulOwner == mind
	return TRUE

/mob/living/proc/return_soul()
	hellbound = 0
	if(mind)
		var/datum/antagonist/devil/devilInfo = mind.soulOwner.has_antag_datum(/datum/antagonist/devil)
		if(devilInfo)//Not sure how this could be null, but let's just try anyway.
			devilInfo.remove_soul(mind)
		mind.soulOwner = mind

/mob/living/proc/has_bane(banetype)
	var/datum/antagonist/devil/devilInfo = is_devil(src)
	return devilInfo && banetype == devilInfo.bane

/mob/living/proc/check_weakness(obj/item/weapon, mob/living/attacker)
	if(mind && mind.has_antag_datum(/datum/antagonist/devil))
		return check_devil_bane_multiplier(weapon, attacker)
	return TRUE

/mob/living/proc/check_acedia()
	if(mind && mind.has_objective(/datum/objective/sintouched/acedia))
		return TRUE
	return FALSE

/mob/living/throw_at(atom/target, range, speed, mob/thrower, spin=1, diagonals_first = 0, datum/callback/callback, force, gentle = FALSE, quickstart = TRUE)
	stop_pulling()
	. = ..()

/mob/living/proc/can_finish_polymorph(mob/living/destination)
	SHOULD_NOT_SLEEP(TRUE)
	return !QDELETED(src) && stat != DEAD && mob_transforming && !(status_flags & GODMODE) && !QDELETED(destination) && loc && destination.loc == loc

// Вызывается только после подтверждённого переноса личности.
/mob/living/proc/wabbajack_act(mob/living/new_mob)
	SHOULD_CALL_PARENT(TRUE)
	new_mob.name = real_name
	new_mob.real_name = real_name

	for(var/para in hasparasites())
		var/mob/living/simple_animal/hostile/guardian/G = para
		G.summoner = new_mob
		G.Recall()
		to_chat(G, "<span class='holoparasite'>Your summoner has changed form!</span>")

/mob/living/rad_act(amount)
	SHOULD_CALL_PARENT(TRUE)
	. = ..()

	if(QDELETED(src) || !amount || (amount < RAD_MOB_SKIN_PROTECTION) || HAS_TRAIT(src, TRAIT_RADIMMUNE))
		return
	if((SEND_SIGNAL(src, COMSIG_LIVING_RAD_ACT, amount) & COMPONENT_LIVING_RADIATION_HANDLED) || QDELETED(src))
		return

	amount -= RAD_BACKGROUND_RADIATION // This will always be at least 1 because of how skin protection is calculated

	var/blocked = getarmor(null, RAD)

	if(amount > RAD_BURN_THRESHOLD)
		apply_damage((amount-RAD_BURN_THRESHOLD)/RAD_BURN_THRESHOLD, BURN, null, blocked)

	apply_effect((amount*RAD_MOB_COEFFICIENT)/max(1, (radiation**2)*RAD_OVERDOSE_REDUCTION), EFFECT_IRRADIATE, blocked)

/mob/living/proc/fakefireextinguish()
	return

/mob/living/proc/fakefire()
	return



//Mobs on Fire
/mob/living/proc/IgniteMob()
	if(fire_stacks > 0 && !on_fire)
		on_fire = 1
		wake_life() //горящему мобу handle_fire нужен каждый фаер, бакет снимаем
		visible_message("<span class='warning'>[src] catches fire!</span>", \
						"<span class='userdanger'>Вы горите!</span>")
		new/obj/effect/dummy/lighting_obj/moblight/fire(src)
		throw_alert(FIRE, /atom/movable/screen/alert/fire)
		update_fire()
		SEND_SIGNAL(src, COMSIG_LIVING_IGNITED,src)
		return TRUE
	return FALSE

/mob/living/proc/ExtinguishMob()
	if(on_fire)
		on_fire = 0
		fire_stacks = 0
		for(var/obj/effect/dummy/lighting_obj/moblight/fire/F in src)
			qdel(F)
		clear_alert("fire")
		SEND_SIGNAL(src, COMSIG_CLEAR_MOOD_EVENT, "on_fire")
		SEND_SIGNAL(src, COMSIG_LIVING_EXTINGUISHED, src)
		update_fire()

/mob/living/proc/adjust_fire_stacks(add_fire_stacks) //Adjusting the amount of fire_stacks we have on person
	fire_stacks = clamp(fire_stacks + add_fire_stacks, -20, 20)
	if(on_fire && fire_stacks <= 0)
		ExtinguishMob()

//Share fire evenly between the two mobs
//Called in MobBump() and Crossed()
/mob/living/proc/spreadFire(mob/living/L)
	if(!istype(L))
		return
	var/L_old_on_fire = L.on_fire

	if(on_fire) //Only spread fire stacks if we're on fire
		fire_stacks /= 2
		L.fire_stacks += fire_stacks
		if(L.IgniteMob())
			log_game("[key_name(src)] bumped into [key_name(L)] and set them on fire")

	if(L_old_on_fire) //Only ignite us and gain their stacks if they were onfire before we bumped them
		L.fire_stacks /= 2
		fire_stacks += L.fire_stacks
		IgniteMob()

//Mobs on Fire end

// used by secbot and monkeys Crossed
/mob/living/proc/knockOver(var/mob/living/carbon/C)
	if(C.key) //save us from monkey hordes
		C.visible_message("<span class='warning'>[pick( \
						"[C] dives out of [src]'s way!", \
						"[C] stumbles over [src]!", \
						"[C] jumps out of [src]'s path!", \
						"[C] trips over [src] and falls!", \
						"[C] topples over [src]!", \
						"[C] leaps out of [src]'s way!")]</span>")
	C.DefaultCombatKnockdown(40)

/mob/living/ConveyorMove()
	if((movement_type & FLYING) && !stat)
		return
	..()

/mob/living/can_be_pulled()
	return ..() && !(buckled && buckled.buckle_prevents_pull) && !HAS_TRAIT(src, TRAIT_UNPULLABLE)

/mob/living/proc/AddAbility(obj/effect/proc_holder/A)
	abilities.Add(A)
	A.on_gain(src)
	if(A.has_action)
		A.action.Grant(src)

/mob/living/proc/RemoveAbility(obj/effect/proc_holder/A)
	abilities.Remove(A)
	A.on_lose(src)
	if(A.action)
		A.action.Remove(src)

/mob/living/proc/add_abilities_to_panel()
	var/list/L = list()
	for(var/obj/effect/proc_holder/A in abilities)
		L[++L.len] = list("[A.panel]",A.get_panel_text(),A.name,"[REF(A)]")
	return L

/mob/living/lingcheck(mob/speaker)
	if(speaker && speaker.training_origin != training_origin)
		return LINGHIVE_NONE
	if(mind)
		var/datum/antagonist/changeling/changeling = mind.has_antag_datum(/datum/antagonist/changeling)
		if(changeling)
			if(changeling.changeling_speak)
				return LINGHIVE_LING
			return LINGHIVE_OUTSIDER
	if(mind && mind.linglink)
		return LINGHIVE_LINK
	return LINGHIVE_NONE

/mob/living/MouseDrop(mob/over)
	. = ..()
	var/mob/living/user = usr
	if(!istype(over) || !istype(user))
		return
	if(!over.Adjacent(src) || (user != src) || !canUseTopic(over))
		return

/mob/living/proc/get_static_viruses() //used when creating blood and other infective objects
	if(!LAZYLEN(diseases))
		return
	var/list/datum/disease/result = list()
	for(var/datum/disease/D in diseases)
		var/static_virus = D.Copy()
		result += static_virus
	return result

/mob/living/reset_perspective(atom/A)
	if(..())
		update_sight()
		if(client.eye && client.eye != src)
			var/atom/AT = client.eye
			AT.get_remote_view_fullscreens(src)
		else
			clear_fullscreen("remote_view", 0)
		update_pipe_vision()

/mob/living/update_mouse_pointer()
	..()
	if (client && ranged_ability && ranged_ability.ranged_mousepointer)
		client.mouse_pointer_icon = ranged_ability.ranged_mousepointer

/mob/living/vv_edit_var(var_name, var_value)
	switch(var_name)
		if (NAMEOF(src, maxHealth))
			if (!isnum(var_value) || var_value <= 0)
				return FALSE
		if(NAMEOF(src, stat))
			if((stat == DEAD) && (var_value < DEAD))//Bringing the dead back to life
				remove_from_dead_mob_list()
				add_to_alive_mob_list()
			if((stat < DEAD) && (var_value == DEAD))//Kill he
				remove_from_alive_mob_list()
				add_to_dead_mob_list()
		if(NAMEOF(src, health)) //this doesn't work. gotta use procs instead.
			return FALSE
		if(NAMEOF(src, resize))
			update_size(var_value)
			return TRUE
		if(NAMEOF(src, size_multiplier))
			update_size(var_value)
			return TRUE
		if(NAMEOF(src, mob_weight)) //BLUEMOON ADD
			update_weight(var_value) //BLUEMOON ADD END
			return TRUE
	. = ..()
	switch(var_name)
		if(NAMEOF(src, eye_blind))
			set_blindness(var_value)
		if(NAMEOF(src, eye_blurry))
			set_blurriness(var_value)
		if(NAMEOF(src, maxHealth))
			updatehealth()
		if(NAMEOF(src, lighting_alpha))
			sync_lighting_plane_alpha()

/mob/living/proc/do_adrenaline(
			stamina_boost = 150,
			put_on_feet = TRUE,
			clamp_unconscious_to = 0,
			clamp_immobility_to = 0,
			reset_misc = TRUE,
			healing_chems = list(/datum/reagent/medicine/inaprovaline = 3, /datum/reagent/medicine/synaptizine = 10, /datum/reagent/medicine/regen_jelly = 10, /datum/reagent/medicine/stimulants = 10),
			message = "<span class='boldnotice'>You feel a surge of energy!</span>",
			stamina_buffer_boost = 0,				//restores stamina buffer rather than just health
			scale_stamina_loss_recovery,			//defaults to null. if this is set, restores loss * this stamina. make sure it's a fraction.
			stamina_loss_recovery_bypass = 0		//amount of stamina loss to ignore during calculation
		)
	to_chat(src, message)
	if(AmountSleeping() > clamp_unconscious_to)
		SetSleeping(clamp_unconscious_to)
	if(AmountUnconscious() > clamp_unconscious_to)
		SetUnconscious(clamp_unconscious_to)
	HealAllImmobilityUpTo(clamp_immobility_to)
	adjustStaminaLoss(min(0, -stamina_boost))
	RechargeStaminaBuffer(stamina_buffer_boost)		// this MUST GO AFTER ADJUSTSTAMINALOSS.
	if(scale_stamina_loss_recovery)
		adjustStaminaLoss(min(-((getStaminaLoss() - stamina_loss_recovery_bypass) * scale_stamina_loss_recovery), 0))
	if(put_on_feet)
		set_resting(FALSE, TRUE, FALSE)
	if(reset_misc)
		stuttering = 0
	updatehealth()
	update_stamina()
	update_mobility()
	if(healing_chems)
		reagents.add_reagent_list(healing_chems)

/mob/living/canface()
	return ..() && CHECK_MOBILITY(src, MOBILITY_MOVE)

/mob/living/proc/set_gender(ngender = NEUTER, silent = FALSE, update_icon = TRUE, forced = FALSE)
	if(forced || (!ckey || client?.prefs.cit_toggles & (ngender == FEMALE ? FORCED_FEM : FORCED_MASC)))
		gender = ngender
		return TRUE
	return FALSE

/mob/living/vv_get_header()
	. = ..()
	var/refid = REF(src)
	. += {"
		<br><font size='1'>[VV_HREF_TARGETREF_1V(refid, VV_HK_BASIC_EDIT, "[ckey || "no ckey"]", NAMEOF(src, ckey))] / [VV_HREF_TARGETREF_1V(refid, VV_HK_BASIC_EDIT, "[real_name || "no real name"]", NAMEOF(src, real_name))]</font>
		<br><font size='1'>
			BRUTE:<font size='1'><a href='?_src_=vars;[HrefToken()];mobToDamage=[refid];adjustDamage=brute' id='brute'>[getBruteLoss()]</a>
			FIRE:<font size='1'><a href='?_src_=vars;[HrefToken()];mobToDamage=[refid];adjustDamage=fire' id='fire'>[getFireLoss()]</a>
			TOXIN:<font size='1'><a href='?_src_=vars;[HrefToken()];mobToDamage=[refid];adjustDamage=toxin' id='toxin'>[getToxLoss()]</a>
			OXY:<font size='1'><a href='?_src_=vars;[HrefToken()];mobToDamage=[refid];adjustDamage=oxygen' id='oxygen'>[getOxyLoss()]</a>
			CLONE:<font size='1'><a href='?_src_=vars;[HrefToken()];mobToDamage=[refid];adjustDamage=clone' id='clone'>[getCloneLoss()]</a>
			BRAIN:<font size='1'><a href='?_src_=vars;[HrefToken()];mobToDamage=[refid];adjustDamage=brain' id='brain'>[getOrganLoss(ORGAN_SLOT_BRAIN)]</a>
			STAMINA:<font size='1'><a href='?_src_=vars;[HrefToken()];mobToDamage=[refid];adjustDamage=stamina' id='stamina'>[getStaminaLoss()]</a>
		</font>
	"}

/**
 * Called by strange_reagent, with the amount of healing the strange reagent is doing
 * It uses the healing amount on brute/fire damage, and then uses the excess healing for revive
 */
/mob/living/proc/do_strange_reagent_revival(healing_amount)
	if(!can_be_medically_revived())
		return
	var/brute_loss = getBruteLoss()
	if(brute_loss)
		var/brute_healing = min(healing_amount * 0.5, brute_loss) // 50% of the healing goes to brute
		setBruteLoss(round(brute_loss - brute_healing, DAMAGE_PRECISION), updating_health=FALSE, forced=TRUE)
		healing_amount = max(0, healing_amount - brute_healing)

	var/fire_loss = getFireLoss()
	if(fire_loss && healing_amount)
		var/fire_healing = min(healing_amount, fire_loss) // rest of the healing goes to fire
		setFireLoss(round(fire_loss - fire_healing, DAMAGE_PRECISION), updating_health=TRUE, forced=TRUE)
		healing_amount = max(0, healing_amount - fire_healing)

	if(revive(FALSE, FALSE, excess_healing=max(healing_amount, 0), medical_revive = TRUE))
		grab_ghost()
		mind?.forget_death(DEATH_FORGETFULNESS_REASON_STRANGE_REAGENT)
		mind?.revival_handle_memory("strange reagent")

/**
 * Called to give mob buff to surg. operations
 * Triggered at the end of the effect of sterilization from reagents.
 */
/mob/living/proc/sterilize(power, time)
	time = round(time)
	if(!isnum(time) || time < 1 SECONDS)
		return
	if(!isnum(power) || power <= 0)
		if(_sterilize_timer_id)
			deltimer(_sterilize_timer_id)
			_sterilize_timer_id = null
		desterilize()
		return

	power = ceil(power)

	// We dont want to prolong the effects by using a weak antiseptic
	if(power < sterilize_power)
		return

	// Only the maximum effect
	sterilize_power = max(sterilize_power, power)

	// Timer extension
	if(_sterilize_expire > world.time)
		_sterilize_expire += time
	else
		_sterilize_expire = world.time + time

	var/const/max_time = 12 MINUTES

	_sterilize_expire = min(_sterilize_expire, world.time + max_time)

	// Recreating timer
	if(_sterilize_timer_id)
		deltimer(_sterilize_timer_id)
		_sterilize_timer_id = null

	var/remaining = min(_sterilize_expire - world.time, max_time)
	if(remaining <= 0)
		desterilize()
		return

	_sterilize_timer_id = addtimer(CALLBACK(src, PROC_REF(desterilize)), remaining, TIMER_STOPPABLE)

/**
 * Called by _sterilize_timer_id
 * Triggered at the end of the effect of sterilization from reagents.
 */
/mob/living/proc/desterilize()
	sterilize_power = 0
	_sterilize_expire = 0
	_sterilize_timer_id = null

/**
 * Универсальный прок для проверки наличия боли
 * limb - Если боль нужно посчиать от отдельной конечности (Протезы не болят)
 */
/mob/proc/has_pain(obj/item/bodypart/limb)
	return PAIN_NO

/mob/living/has_pain(obj/item/bodypart/limb)
	// Через has_pain() идут все болевые реакции тела на лечение - трупу они не положены
	if(stat == DEAD)
		return PAIN_NO
	if(HAS_TRAIT(src, TRAIT_ROBOTIC_ORGANISM) || HAS_TRAIT(src, TRAIT_PAINKILLER))
		return PAIN_NO
	else if(HAS_TRAIT(src, TRAIT_BLUEMOON_HIGH_PAIN_THRESHOLD))
		return PAIN_LOW
	else if(reagents?.has_reagent(/datum/reagent/determination))
		return PAIN_MEDIUM

	return PAIN_FULL

/**
 * Прок для выбора эмоции боли
 * realagony - TRUE повышает "максимальную эмоцию" боли до realagony
 */
/mob/proc/get_pain_emote(pain_level, realagony = FALSE)
	if(!pain_level)
		return ""
	switch(pain_level)
		if(PAIN_FULL)
			return realagony ? "realagony" : pick("scream","pain")
		if(PAIN_MEDIUM) // Позже заменить на шипит от боли, кривится от боли
			return realagony ? "realagony" : pick("scream","pain")
		if(PAIN_LOW)
			return realagony ? pick("scream","pain") : "twitch"
		else
			return pick("scream","pain")

/**
 * Прок запускает эмоцию боли
 * pain_level - Уровень боли полученный из has_pain()
 * limb - Если не задан pain_level и боль нужно посчитать от отдельной конечности (Протезы не болят)
 * realagony - TRUE повышает "максимальную эмоцию" боли до realagony
 */
/mob/proc/pain_emote(pain_level = null, obj/item/bodypart/limb, realagony = FALSE)
	if(isnull(pain_level))
		pain_level = has_pain(limb)

	return emote(get_pain_emote(pain_level, realagony))
