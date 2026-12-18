#define VOIDWALKER_DASH_RANGE 40

/datum/action/cooldown/voidwalker
	icon_icon = 'modular_bluemoon/icons/mob/actions/actions_voidwalker.dmi'
	background_icon_state = "bg_spell"
	check_flags = AB_CHECK_ALIVE | AB_CHECK_CONSCIOUS
	click_to_activate = TRUE

/datum/action/cooldown/voidwalker/IsAvailable()
	return ..() && istype(owner, /mob/living/simple_animal/voidwalker) && isturf(owner.loc)

/datum/action/cooldown/voidwalker/unsettle
	name = "Тревожный взгляд"
	desc = "Смотрите на живую цель 6 секунд, оставаясь в её поле зрения: парализует на 2 секунды и наносит 80 урона выносливости. Бой прерывает взгляд."
	button_icon_state = "unsettle"
	cooldown_time = 12 SECONDS
	var/staring = FALSE

/datum/action/cooldown/voidwalker/unsettle/Activate(atom/target)
	if(staring || !isliving(target) || !check_stare(target, -1))
		return FALSE
	var/mob/living/simple_animal/voidwalker/walker = owner
	var/serial = walker.combat_serial
	staring = TRUE
	var/success = do_after(owner, 6 SECONDS, target, timed_action_flags = IGNORE_TARGET_LOC_CHANGE | IGNORE_USER_LOC_CHANGE, extra_checks = CALLBACK(src, PROC_REF(check_stare), target, serial))
	staring = FALSE
	if(!success || !check_stare(target, serial))
		return FALSE
	var/mob/living/victim = target
	victim.Paralyze(2 SECONDS)
	victim.adjustStaminaLoss(80)
	if(iscarbon(victim))
		var/mob/living/carbon/carbon = victim
		carbon.slurring = max(carbon.slurring, 10)
	victim.emote("scream")
	walker.reveal()
	StartCooldown()
	return TRUE

/datum/action/cooldown/voidwalker/unsettle/proc/check_stare(mob/living/victim, serial)
	var/mob/living/simple_animal/voidwalker/walker = owner
	return !QDELETED(victim) && !QDELETED(walker) && !walker.stat && victim.stat != DEAD && !victim.is_blind() && get_dist(walker, victim) <= 9 && (walker in view(victim)) && (serial == -1 || serial == walker.combat_serial)

/datum/action/cooldown/voidwalker/dash
	name = "Космический рывок"
	button_icon_state = "dash"
	cooldown_time = 8 SECONDS
	var/dashing = FALSE

/datum/action/cooldown/voidwalker/dash/New(Target)
	desc = "Быстро пролетите до [VOIDWALKER_DASH_RANGE] клеток к выбранному участку космоса. Препятствия останавливают рывок."
	return ..()

/datum/action/cooldown/voidwalker/dash/Activate(atom/target)
	var/turf/destination = get_turf(target)
	if(dashing || !isspaceturf(destination) || destination.z != owner.z || get_dist(owner, destination) > VOIDWALKER_DASH_RANGE || destination == get_turf(owner))
		return FALSE
	var/mob/living/simple_animal/voidwalker/walker = owner
	dashing = TRUE
	StartCooldown()
	walker.reveal()
	var/list/hit = list()
	for(var/i in 1 to VOIDWALKER_DASH_RANGE)
		if(QDELETED(walker) || walker.stat || !isturf(walker.loc) || get_turf(walker) == destination)
			break
		var/turf/next = get_step(walker, get_dir(walker, destination))
		if(!next || !next.CanPass(walker, next))
			break
		var/blocked = FALSE
		for(var/obj/obstacle in next)
			if(!obstacle.CanPass(walker, next))
				blocked = TRUE
				break
		if(blocked)
			break
		var/turf/previous = get_turf(walker)
		step_towards(walker, destination)
		if(QDELETED(walker) || !isturf(walker.loc) || get_turf(walker) == previous)
			break
		for(var/mob/living/victim in walker.loc)
			if(victim == walker || (victim in hit))
				continue
			hit += victim
			victim.apply_status_effect(/datum/status_effect/void_chomped)
			victim.apply_damage(20, BRUTE)
			victim.Knockdown(2 SECONDS)
			log_combat(walker, victim, "charged into")
		sleep(world.tick_lag)
	dashing = FALSE
	return TRUE

/datum/action/cooldown/voidwalker/telepathy
	name = "Голос космоса"
	desc = "Передайте мысль живому существу в поле зрения."
	button_icon_state = "telepathy"
	cooldown_time = 2 SECONDS

/datum/action/cooldown/voidwalker/telepathy/Activate(atom/target)
	if(!isliving(target) || !(target in view(owner)))
		return FALSE
	var/message = stripped_input(owner, "Какую мысль передать [target]?", name, max_length = MAX_MESSAGE_LEN)
	if(!message || !IsAvailable() || QDELETED(target) || !(target in view(owner)))
		return FALSE
	to_chat(target, span_notice("В вашей голове звучит голос из пустоты: <b>[message]</b>"))
	to_chat(owner, span_notice("Вы передаёте [target]: <b>[message]</b>"))
	log_directed_talk(owner, target, message, LOG_SAY, "voidwalker telepathy")
	StartCooldown()
	return TRUE

/datum/action/cooldown/voidwalker/dive
	name = "Нырнуть в пустоту"
	desc = "Из космоса или следа туманности уйдите под обшивку станции. Выйти можно только в космос или через след туманности."
	button_icon_state = "dash"
	click_to_activate = FALSE
	cooldown_time = 3 SECONDS

/datum/action/cooldown/voidwalker/dive/Activate(atom/target)
	var/mob/living/simple_animal/voidwalker/walker = owner
	if(walker.enter_dive(get_turf(walker)))
		StartCooldown()
		return TRUE
	return FALSE

/mob/living/simple_animal/voidwalker/proc/enter_dive(atom/entry)
	if(!isturf(loc) || kidnapping || converting_wall || incapacitated())
		return FALSE
	var/turf/location = get_turf(entry)
	var/obj/effect/decal/cleanable/vomit/nebula/decal = locate() in location
	if(!Adjacent(entry) || (!isspaceturf(location) && !decal))
		to_chat(src, span_warning("Нырнуть можно только из космоса или через след туманности."))
		return FALSE
	if(!do_after(src, decal ? 1 SECONDS : 3 SECONDS, entry) || !isturf(loc))
		return FALSE
	location = get_turf(entry)
	decal = locate(/obj/effect/decal/cleanable/vomit/nebula) in location
	if(!Adjacent(entry) || (!isspaceturf(location) && !decal))
		return FALSE
	var/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/holder = new(location)
	drop_all_held_items()
	ADD_TRAIT(src, TRAIT_MAGICALLY_PHASED, REF(holder))
	forceMove(holder)
	if(decal)
		qdel(decal)
	return TRUE

/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker
	name = "cosmic shadow"
	movespeed = 1
	var/surfacing = FALSE
	var/image/position_image

/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/Entered(atom/movable/arrived, atom/old_loc)
	. = ..()
	if(!ismob(arrived))
		return
	var/mob/driver = arrived
	position_image = image('modular_bluemoon/icons/mob/simple/voidwalker.dmi', src, "voidwalker_stealthed")
	driver.client?.images |= position_image

/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/Exited(atom/movable/gone, direction)
	. = ..()
	REMOVE_TRAIT(gone, TRAIT_MAGICALLY_PHASED, REF(src))
	if(ismob(gone))
		var/mob/driver = gone
		driver.client?.images -= position_image
	if(!QDELETED(src))
		// Nullspace movement calls Exited before clearing the departing mob's loc.
		if(QDELETED(gone))
			QDEL_IN(src, 0)
		else
			qdel(src)

/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/Destroy()
	for(var/mob/driver in contents)
		REMOVE_TRAIT(driver, TRAIT_MAGICALLY_PHASED, REF(src))
		driver.client?.images -= position_image
	position_image = null
	return ..()

/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/relaymove(mob/user, direction)
	if(surfacing || movedelay > world.time)
		return
	var/turf/next = get_step(src, direction)
	if(!next)
		return
	if(isspaceturf(next) || (locate(/obj/effect/decal/cleanable/vomit/nebula) in next))
		INVOKE_ASYNC(src, PROC_REF(surface), user, next)
		return
	return ..()

/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/proc/surface(mob/user, turf/destination)
	if(surfacing || !can_surface(destination))
		return
	surfacing = TRUE
	if(do_after(user, 1 SECONDS, destination) && !QDELETED(src) && !QDELETED(user) && user.loc == src && can_surface(destination))
		if(user.forceMove(destination))
			return
	surfacing = FALSE

/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/proc/can_surface(turf/destination)
	return destination && !destination.density && !(destination.flags_1 & NOJAUNT_1) && (isspaceturf(destination) || (locate(/obj/effect/decal/cleanable/vomit/nebula) in destination))

/datum/action/cooldown/voidwalker/vomit_jump
	name = "Следы туманности"
	desc = "Находясь под станцией, перейдите к одному из следов, оставленных просветлёнными."
	button_icon_state = "telepathy"
	click_to_activate = FALSE
	cooldown_time = 3 SECONDS
	required_mobility_flags = NONE

/datum/action/cooldown/voidwalker/vomit_jump/IsAvailable()
	if(!owner || owner.stat || next_use_time > world.time || !istype(owner.loc, /obj/effect/dummy/phased_mob/spell_jaunt/voidwalker))
		return FALSE
	var/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/holder = owner.loc
	return !holder.surfacing

/datum/action/cooldown/voidwalker/vomit_jump/Activate(atom/target)
	if(!IsAvailable())
		return FALSE
	var/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker/holder = owner.loc
	var/list/choices = list()
	for(var/obj/effect/decal/cleanable/vomit/nebula/decal as anything in GLOB.nebula_vomits)
		if(is_station_level(decal.z))
			choices["[get_area(decal)] ([decal.x], [decal.y], [decal.z])"] = decal
	if(!length(choices))
		to_chat(owner, span_warning("На станции нет следов туманности."))
		return FALSE
	var/choice = tgui_input_list(owner, "Выберите след туманности", name, choices)
	var/obj/effect/decal/cleanable/vomit/nebula/destination = choices[choice]
	if(!IsAvailable() || QDELETED(holder) || owner.loc != holder || QDELETED(destination))
		return FALSE
	var/turf/exit = get_turf(destination)
	if(!holder.can_surface(exit) || !holder.forceMove(exit))
		return FALSE
	INVOKE_ASYNC(holder, TYPE_PROC_REF(/obj/effect/dummy/phased_mob/spell_jaunt/voidwalker, surface), owner, exit)
	StartCooldown()
	return TRUE

#undef VOIDWALKER_DASH_RANGE
