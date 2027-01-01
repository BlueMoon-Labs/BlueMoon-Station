GLOBAL_VAR_INIT(floor_cluwnes, 0)

#define STAGE_HAUNT 1
#define STAGE_SPOOK 2
#define STAGE_TORMENT 3
#define STAGE_ATTACK 4
#define MANIFEST_DELAY 9
#define CLUWNE_THROW_RANGE 4

/mob/living/simple_animal/hostile/floor_cluwne
	name = "???"
	desc = "...."
	icon = 'icons/obj/clothing/masks.dmi'
	icon_state = "cluwne"
	icon_living = "cluwne"
	icon_gib = "clown_gib"
	maxHealth = 250
	health = 250
	speed = -1
	attack_verb_continuous = "attacks"
	attack_verb_simple = "attack"
	attack_sound = 'sound/items/bikehorn.ogg'
	del_on_death = TRUE
	pass_flags = PASSTABLE | PASSGRILLE | PASSMOB | LETPASSTHROW | PASSGLASS | PASSBLOB//it's practically a ghost when unmanifested (under the floor)
	loot = list(/obj/item/clothing/mask/gas/cluwne)
	wander = FALSE
	minimum_distance = 2
	move_to_delay = 1
	movement_type = FLYING
	environment_smash = FALSE
	lose_patience_timeout = FALSE
	pixel_y = 8
	pressure_resistance = 200
	minbodytemp = 0
	maxbodytemp = 1500
	atmos_requirements = list("min_oxy" = 0, "max_oxy" = 0, "min_tox" = 0, "max_tox" = 0, "min_co2" = 0, "max_co2" = 0, "min_n2" = 0, "max_n2" = 0)
	move_resist = INFINITY
	hud_type = /datum/hud/ghost
	hud_possible = list(ANTAG_HUD)

	var/mob/living/carbon/human/current_victim
	var/manifested = FALSE
	var/switch_stage = 60
	var/stage = STAGE_HAUNT
	var/interest = 0
	var/target_area
	var/invalid_area_typecache = list(/area/space, /area/lavaland, /area/centcom, /area/reebe, /area/shuttle/syndicate)
	var/eating = FALSE
	var/dontkill = FALSE //for if we just wanna curse a fucker
	var/obj/effect/dummy/floorcluwne_orbit/poi
	var/obj/effect/temp_visual/fcluwne_manifest/cluwnehole
	var/exposed = FALSE
	var/datum/weakref/dragged_victim
	var/dragged_victim_layer
	var/dragged_victim_invisibility
	var/dragged_victim_anchored
	var/datum/weakref/feast_client
	var/feast_client_color
	var/feast_timer
	var/attack_triggered_by_exposure = FALSE


/mob/living/simple_animal/hostile/floor_cluwne/Initialize(mapload)
	. = ..()
	access_card = new /obj/item/card/id(src)
	var/datum/job/captain/C = new /datum/job/captain
	access_card.access = C.get_access()
	invalid_area_typecache = typecacheof(invalid_area_typecache)
	Manifest()
	if(!current_victim)
		Acquire_Victim()
		if(QDELETED(src))
			return INITIALIZE_HINT_QDEL
	expose_on_uncovered_floor(loc)
	poi = new(src)
	notify_ghosts("Появился подплиточный клоун!!", source = src, action = NOTIFY_ATTACK, flashwindow = FALSE)

/mob/living/simple_animal/hostile/floor_cluwne/med_hud_set_health()
	return //we use a different hud

/mob/living/simple_animal/hostile/floor_cluwne/med_hud_set_status()
	return //we use a different hud

/mob/living/simple_animal/hostile/floor_cluwne/Destroy()
	release_dragged_victim()
	QDEL_NULL(poi)
	QDEL_NULL(cluwnehole)
	current_victim = null
	return ..()


/mob/living/simple_animal/hostile/floor_cluwne/attack_hand(mob/living/carbon/human/M)
	..()
	playsound(src.loc, 'sound/items/bikehorn.ogg', 50, 1)


/mob/living/simple_animal/hostile/floor_cluwne/CanPass(atom/A, turf/target)
	return TRUE


/mob/living/simple_animal/hostile/floor_cluwne/Moved(atom/OldLoc, Dir, Forced = FALSE)
	. = ..()
	if(!exposed && loc != OldLoc)
		expose_on_uncovered_floor(loc)

/mob/living/simple_animal/hostile/floor_cluwne/proc/expose_on_uncovered_floor(turf/floor_turf)
	if(exposed || !current_victim || QDELETED(src) || !isopenturf(floor_turf) || (floor_turf.turf_flags & TURF_INTACT))
		return
	exposed = TRUE
	attack_triggered_by_exposure = stage != STAGE_ATTACK
	if(!dontkill)
		stage = STAGE_ATTACK
	Appear()

/mob/living/simple_animal/hostile/floor_cluwne/Life()
	do_jitter_animation(1000)
	pixel_y = 8

	var/area/A = get_area(src.loc)
	if(is_type_in_typecache(A, invalid_area_typecache) || !is_station_level(z))
		var/area = pick(GLOB.teleportlocs)
		var/area/tp = GLOB.teleportlocs[area]
		forceMove(pick(get_area_turfs(tp.type)))

	if(!current_victim)
		Acquire_Victim()
		if(QDELETED(src))
			return

	if(stage && !manifested && !eating)
		INVOKE_ASYNC(src, PROC_REF(On_Stage))

	if(stage == STAGE_ATTACK)
		playsound(src, 'sound/misc/cluwne_breathing.ogg', 75, 1)

	if(eating)
		return

	var/turf/T = get_turf(current_victim)
	A = get_area(T)
	if(prob(5))//checks roughly every 20 ticks
		if(current_victim.stat == DEAD || current_victim.dna.check_mutation(CLUWNEMUT) || is_type_in_typecache(A, invalid_area_typecache) || !is_station_level(current_victim.z))
			if(!Found_You())
				Acquire_Victim()
				if(QDELETED(src))
					return

	if(!exposed && get_dist(src, current_victim) > 9 && !manifested && !is_type_in_typecache(A, invalid_area_typecache))
		do_teleport(src, T)

	interest++
	if((exposed || interest >= switch_stage * 4) && !dontkill)
		stage = STAGE_ATTACK

	else if(interest >= switch_stage * 2)
		stage = STAGE_TORMENT

	else if(interest >= switch_stage)
		stage = STAGE_SPOOK

	else if(interest < switch_stage)
		stage = STAGE_HAUNT

	..()

/mob/living/simple_animal/hostile/floor_cluwne/CanAttack(atom/the_target)//you will not escape
	return TRUE


//Атаки нет и на адаптере: убийство ведёт сценарий Life()/On_Stage().
/mob/living/simple_animal/hostile/floor_cluwne/AttackingTarget()
	return


//Жертва неотменяема: пустой LoseTarget гасит и зеркалирование очистки цели
//адаптером - контроллер не может "потерять" жертву сценария.
/mob/living/simple_animal/hostile/floor_cluwne/LoseTarget()
	return


/mob/living/simple_animal/hostile/floor_cluwne/electrocute_act(shock_damage, source, siemens_coeff = 1, flags = NONE)//prevents runtimes with machine fuckery
	return FALSE

/mob/living/simple_animal/hostile/floor_cluwne/proc/Found_You()
	for(var/obj/structure/closet/hiding_spot in orange(7,src))
		if(current_victim.loc == hiding_spot)
			hiding_spot.bust_open()
			if(!attack_triggered_by_exposure)
				current_victim.Paralyze(40)
			to_chat(current_victim, "<span class='warning'>...edih t'nac uoY</span>")
			return TRUE
	return FALSE

/mob/living/simple_animal/hostile/floor_cluwne/proc/Acquire_Victim(specific)
	var/mob/living/carbon/human/H
	var/area/A

	if(specific)
		H = specific
		A = get_area(H.loc)
		if(H.stat != DEAD && H.has_dna() && !H.dna.check_mutation(CLUWNEMUT) && !is_type_in_typecache(A, invalid_area_typecache) && is_station_level(H.z))
			current_victim = H
			interest = 0
			attack_triggered_by_exposure = exposed
			stage = exposed && !dontkill ? STAGE_ATTACK : STAGE_HAUNT
			return target = current_victim
		else
			message_admins("Floor cluwne's target: [specific] has failed the check and the floor cluwne will be deleted.")
			qdel(src)
			return

	if(length(GLOB.player_list))
		for(var/I in 1 to 10)
			H = pick(GLOB.player_list)//so the check is fair
			A = get_area(H)
			if(H && ishuman(H) && H.stat != DEAD && H != current_victim && H.has_dna() && !H.dna.check_mutation(CLUWNEMUT) && !is_type_in_typecache(A, invalid_area_typecache) && is_station_level(H.z))
				current_victim = H
				interest = 0
				attack_triggered_by_exposure = exposed
				stage = exposed && !dontkill ? STAGE_ATTACK : STAGE_HAUNT
				return target = current_victim

	message_admins("Floor Cluwne was deleted due to a lack of valid targets, if this was a manually targeted instance please re-evaluate your choice.")
	qdel(src)

/mob/living/simple_animal/hostile/floor_cluwne/proc/Manifest()
	if(manifested)
		mobility_flags &= ~MOBILITY_MOVE
		update_mobility()
		if(!exposed)
			cluwnehole = new(src.loc)
			addtimer(CALLBACK(src, PROC_REF(Appear)), MANIFEST_DELAY, TIMER_DELETE_ME)
	else
		mobility_flags |= MOBILITY_MOVE
		update_mobility()
		QDEL_NULL(cluwnehole)
		if(!exposed)
			layer = GAME_PLANE
			invisibility = INVISIBILITY_OBSERVER
			density = FALSE


/mob/living/simple_animal/hostile/floor_cluwne/proc/end_brief_appearance()
	if(!manifested && !exposed)
		Manifest()

/mob/living/simple_animal/hostile/floor_cluwne/proc/Appear()//handled in a seperate proc so floor cluwne doesn't appear before the animation finishes
	layer = LYING_MOB_LAYER
	invisibility = FALSE
	density = TRUE

/mob/living/simple_animal/hostile/floor_cluwne/proc/Reset_View(screens, colour, mob/living/carbon/human/H)
	if(screens)
		for(var/whole_screen in screens)
			animate(whole_screen, transform = matrix(), time = 5, easing = QUAD_EASING)
	if(colour && H)
		H.client.color = colour

/mob/living/simple_animal/hostile/floor_cluwne/proc/throw_items_at_victim(mob/living/carbon/human/victim, multiple = FALSE)
	var/turf/cluwne_turf = loc
	if(!istype(cluwne_turf) || cluwne_turf.opacity || !isturf(victim.loc) || victim.z != z || get_dist(src, victim) > vision_range)
		return FALSE

	var/list/visible_atoms = view(vision_range, cluwne_turf)
	if(!(victim in visible_atoms))
		return FALSE

	// Предмет должен быть виден и клоуну, и жертве, в пределах дальности броска.
	. = FALSE
	for(var/obj/item/item in oview(CLUWNE_THROW_RANGE, victim))
		if(item.anchored || item.throwing || !isturf(item.loc) || !(item in visible_atoms))
			continue
		if(item.throw_at(victim, CLUWNE_THROW_RANGE, 3))
			. = TRUE
			if(!multiple)
				break


/mob/living/simple_animal/hostile/floor_cluwne/proc/On_Stage()
	var/mob/living/carbon/human/H = current_victim
	if(manifested || eating || QDELETED(H))
		return
	switch(stage)

		if(STAGE_HAUNT)

			if(prob(5))
				H.blur_eyes(1)

			if(prob(5))
				H.playsound_local(src,'sound/voice/cluwnelaugh2_reversed.ogg', 1)

			if(prob(5))
				H.playsound_local(src,'sound/misc/bikehorn_creepy.ogg', 5)

			if(prob(3) && throw_items_at_victim(H))
				to_chat(H, span_warning("Кто это бросил?"))

		if(STAGE_SPOOK)

			if(prob(4))
				var/turf/T = get_turf(H)
				T.handle_slip(H, 20)
				to_chat(H, "<span class='warning'>The floor shifts underneath you!</span>")

			if(prob(5))
				H.playsound_local(src,'sound/voice/cluwnelaugh2.ogg', 2)

			if(prob(5))
				H.playsound_local(src,'sound/voice/cluwnelaugh2_reversed.ogg', 2)

			if(prob(5))
				H.playsound_local(src,'sound/misc/bikehorn_creepy.ogg', 10)
				to_chat(H, "<i>knoh</i>")

			if(prob(5) && throw_items_at_victim(H))
				to_chat(H, span_warning("Кто это бросил?"))

			if(prob(2))
				to_chat(H, "<i>yalp ot tnaw I</i>")
				Appear()
				addtimer(CALLBACK(src, PROC_REF(end_brief_appearance)), 1, TIMER_DELETE_ME)

		if(STAGE_TORMENT)

			if(prob(5))
				var/turf/T = get_turf(H)
				T.handle_slip(H, 20)
				to_chat(H, "<span class='warning'>The floor shifts underneath you!</span>")

			if(prob(3))
				playsound(src,pick('sound/spookoween/scary_horn.ogg', 'sound/spookoween/scary_horn2.ogg', 'sound/spookoween/scary_horn3.ogg'), 30, 1)

			if(prob(3))
				playsound(src,'sound/voice/cluwnelaugh1.ogg', 30, 1)

			if(prob(3))
				playsound(src,'sound/voice/cluwnelaugh2_reversed.ogg', 30, 1)

			if(prob(5))
				playsound(src,'sound/misc/bikehorn_creepy.ogg', 30, 1)

			if(prob(4) && throw_items_at_victim(H, multiple = TRUE))
				to_chat(H, span_warning("Какого чёрта?!"))

			if(prob(2))
				to_chat(H, "<span class='warning'>Something feels very wrong...</span>")
				H.playsound_local(src,'sound/hallucinations/behind_you1.ogg', 25)
				H.flash_act()

			if(prob(2))
				to_chat(H, "<i>!?REHTOMKNOH eht esiarp uoy oD</i>")
				to_chat(H, "<span class='warning'>Something grabs your foot!</span>")
				H.playsound_local(src,'sound/hallucinations/i_see_you1.ogg', 25)
				H.Stun(20)

			if(prob(3))
				to_chat(H, "<i>KNOH ?od nottub siht seod tahW</i>")
				for(var/turf/open/O in RANGE_TURFS(6, src))
					O.MakeSlippery(TURF_WET_WATER, 10)
					playsound(src, 'sound/effects/meteorimpact.ogg', 30, 1)

			if(prob(1))
				to_chat(H, "<span class='userdanger'>WHAT THE FUCK IS THAT?!</span>")
				to_chat(H, "<i>.KNOH !nuf hcum os si uoy htiw gniyalP .KNOH KNOH KNOH</i>")
				H.playsound_local(src,'sound/hallucinations/im_here1.ogg', 25)
				H.reagents.add_reagent(/datum/reagent/toxin/mindbreaker, 3)
				H.reagents.add_reagent(/datum/reagent/consumable/laughter, 5)
				H.reagents.add_reagent(/datum/reagent/mercury, 3)
				Appear()
				addtimer(CALLBACK(src, PROC_REF(end_brief_appearance)), 2, TIMER_DELETE_ME)
				for(var/obj/machinery/light/L in range(8, H))
					L.flicker()


		if(STAGE_ATTACK)
			if(dontkill)
				stage = STAGE_TORMENT
				return
			// Вскрытого клоуна можно перехватить: к жертве он добирается пешком.
			if(exposed && (H.z != z || get_dist(src, H) > vision_range || !(get_turf(H) in view(vision_range, src))))
				return
			Found_You()
			if(!exposed)
				for(var/I in getline(src,H))
					var/turf/T = I
					if(T.density)
						forceMove(H.loc)
					for(var/obj/structure/O in T)
						if(O.density || istype(O, /obj/machinery/door/airlock))
							forceMove(H.loc)
			eating = TRUE
			to_chat(H, span_userdanger("Вы чувствуете, как пол смыкается вокруг ваших ног!"))
			if(!attack_triggered_by_exposure)
				H.Paralyze(300)
			INVOKE_ASYNC(H, TYPE_PROC_REF(/mob, emote), "realagony")
			H.adjustBruteLoss(60)
			manifested = TRUE
			Manifest()
			addtimer(CALLBACK(src, PROC_REF(Grab), H), 50, TIMER_DELETE_ME)
			if(!attack_triggered_by_exposure)
				for(var/turf/open/O in RANGE_TURFS(6, src))
					O.MakeSlippery(TURF_WET_LUBE, 20)
			playsound(src, 'sound/effects/meteorimpact.ogg', 30, 1)


/mob/living/simple_animal/hostile/floor_cluwne/proc/Grab(mob/living/carbon/human/H)
	if(!QDELETED(H) && H == current_victim && H.z == z)
		to_chat(H, span_userdanger("Холодная рука в перчатке хватает вас за лодыжку!"))
		for(var/I in 1 to get_dist(src, H))
			if(!do_after(src, 5, target = H) || H != current_victim)
				break
			step_towards(H, src)
			playsound(H, pick('sound/effects/bodyscrape-01.ogg', 'sound/effects/bodyscrape-02.ogg'), 20, 1, -4)
			if(prob(40))
				H.emote("realagony")
			else if(prob(25))
				H.say(pick("ПОМОГИТЕ!!", "ОНО МЕНЯ СХВАТИЛО!!", "НЕ ДАЙТЕ ЕМУ МЕНЯ УТАЩИТЬ!!", ";МЕНЯ УБИВАЮТ!!", "ЧЁРТ ВОЗЬМИ!!"))
				playsound(src, pick('sound/voice/cluwnelaugh1.ogg', 'sound/voice/cluwnelaugh2.ogg', 'sound/voice/cluwnelaugh3.ogg'), 50, 1)

		if(!QDELETED(src) && !QDELETED(H) && H == current_victim && H.z == z && get_dist(src, H) <= 1)
			visible_message(span_danger("[src] пытается утащить [H] под пол!"))
			if(do_after(src, 50, target = H) && eating && H == current_victim)
				drag_victim_under_floor(H)

	if(QDELETED(src))
		return
	eating = !!dragged_victim
	manifested = FALSE
	Manifest()

/mob/living/simple_animal/hostile/floor_cluwne/proc/drag_victim_under_floor(mob/living/carbon/human/victim)
	if(victim.invisibility >= INVISIBILITY_OBSERVER)
		return
	dragged_victim = WEAKREF(victim)
	dragged_victim_layer = victim.layer
	dragged_victim_invisibility = victim.invisibility
	dragged_victim_anchored = victim.anchored
	RegisterSignal(victim, COMSIG_MOB_LOGOUT, PROC_REF(on_dragged_victim_logout))

	victim.become_blind(REF(src))
	ADD_TRAIT(victim, TRAIT_LIVING_NO_DENSITY, REF(src))
	victim.layer = GAME_PLANE
	victim.invisibility = INVISIBILITY_OBSERVER
	victim.anchored = TRUE
	feast_timer = addtimer(CALLBACK(src, PROC_REF(Kill)), 100, TIMER_STOPPABLE | TIMER_DELETE_ME)
	visible_message(span_danger("[src] утаскивает [victim] под пол!"))
	to_chat(victim, span_userdanger("[src] утаскивает вас под пол!"))

/mob/living/simple_animal/hostile/floor_cluwne/proc/on_dragged_victim_logout(datum/source)
	SIGNAL_HANDLER
	release_dragged_victim()
	if(current_victim == source)
		current_victim = null
		target = null

/mob/living/simple_animal/hostile/floor_cluwne/proc/release_dragged_victim()
	deltimer(feast_timer)
	feast_timer = null
	var/mob/living/carbon/human/victim = dragged_victim?.resolve()
	dragged_victim = null
	eating = FALSE
	if(victim)
		UnregisterSignal(victim, COMSIG_MOB_LOGOUT)
		victim.cure_blind(REF(src))
		REMOVE_TRAIT(victim, TRAIT_LIVING_NO_DENSITY, REF(src))
		victim.layer = dragged_victim_layer
		victim.invisibility = dragged_victim_invisibility
		victim.anchored = dragged_victim_anchored

	var/client/affected_client = feast_client?.resolve()
	if(affected_client)
		animate(affected_client, color = feast_client_color, time = 20)
	feast_client = null
	feast_client_color = null

/mob/living/simple_animal/hostile/floor_cluwne/proc/Kill()
	feast_timer = null
	var/datum/weakref/victim_ref = dragged_victim
	var/mob/living/carbon/human/H = victim_ref?.resolve()
	if(!H || H != current_victim)
		release_dragged_victim()
		return
	if(!H.client)
		release_dragged_victim()
		Acquire_Victim()
		return
	playsound(H, 'sound/effects/cluwne_feast.ogg', 100, 0, -4)
	feast_client = WEAKREF(H.client)
	feast_client_color = H.client.color
	var/red_splash = list(1,0,0,0.8,0.2,0, 0.8,0,0.2,0.1,0,0)
	var/pure_red = list(0,0,0,0,0,0,0,0,0,1,0,0)
	H.client.color = pure_red
	animate(H.client,color = red_splash, time = 10, easing = SINE_EASING|EASE_OUT)
	for(var/turf/T in orange(H, 4))
		H.add_splatter_floor(T)
	var/finished = do_after(src, 50, target = H)
	if(QDELETED(src) || dragged_victim != victim_ref)
		return
	if(finished && H == current_victim)
		H.unequip_everything()//more runtime prevention
		if(prob(20))
			H.cluwneify()
			H.adjustBruteLoss(30)
			H.adjustOrganLoss(ORGAN_SLOT_BRAIN, 100, 100)
			H.blur_eyes(10)
		else
			H.adjustBruteLoss(200)
			H.death()

	qdel(src)

//manifestation animation
/obj/effect/temp_visual/fcluwne_manifest
	icon = 'icons/turf/floors.dmi'
	icon_state = "fcluwne_open"
	layer = TURF_LAYER
	duration = 600
	randomdir = FALSE

/obj/effect/temp_visual/fcluwne_manifest/Initialize(mapload)
	. = ..()
	playsound(src, 'sound/misc/floor_cluwne_emerge.ogg', 100, 1)
	flick("fcluwne_manifest",src)

/obj/effect/dummy/floorcluwne_orbit
	name = "floor cluwne"
	desc = "Если у вас есть это, сообщите программисту или администратору!"

/obj/effect/dummy/floorcluwne_orbit/Initialize(mapload)
	. = ..()
	GLOB.floor_cluwnes++
	name += " ([GLOB.floor_cluwnes])"
	GLOB.poi_list += src

/obj/effect/dummy/floorcluwne_orbit/Destroy()
	. = ..()
	GLOB.poi_list -= src

#undef STAGE_HAUNT
#undef STAGE_SPOOK
#undef STAGE_TORMENT
#undef STAGE_ATTACK
#undef MANIFEST_DELAY
#undef CLUWNE_THROW_RANGE
