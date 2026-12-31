//// ERP Vendiga (👁,‿,👁)

#define WENDIGO_SHADOW_LIGHT_LIMIT 0.3
#define WENDIGO_HEAL_FRACTION_PER_SECOND 0.01
#define WENDIGO_REBIRTH_DELAY (1 MINUTES)

/mob/living/simple_animal/wendigo
	name = "wendigo"
	desc = "A mythological man-eating legendary creature, you probably aren't going to survive this."
	show_erp_profile = TRUE
	health = 2500
	maxHealth = 2500
	icon_state = "wendigo_noblood"
	icon_living = "wendigo_noblood"
	icon_dead = "wendigo_dead"
	icon = 'icons/mob/icemoon/64x64megafauna.dmi'
	attack_verb_continuous = "claws"
	attack_verb_simple = "claw"
	attack_sound = 'sound/magic/demon_attack1.ogg'
	weather_immunities = list(TRAIT_SNOWSTORM_IMMUNE) // to ADD: Trait lewd summon
	speak_emote = list("roars")
	melee_damage_lower = 10
	melee_damage_upper = 20
	obj_damage = 20
	pixel_x = -16
	loot = list(/obj/item/wendigo_blood)
	vore_active = TRUE
	blood_volume = BLOOD_VOLUME_NORMAL
	deathmessage = "falls, shaking the ground around it"
	deathsound = 'sound/effects/gravhit.ogg'
	melee_damage_type = STAMINA
	hud_type = /datum/hud/living/simple_animal/wendigo
	possible_a_intents = list(INTENT_HELP, INTENT_DISARM, INTENT_GRAB, INTENT_HARM)
	/// Saves the turf the megafauna was created at (spawns exit portal here)
	var/turf/starting
	/// Range for wendigo stomping when it moves
	var/stomp_range = 1
	/// Stores directions the mob is moving, then calls that a move has fully ended when these directions are removed in moved
	var/stored_move_dirs = 0
	/// If the wendigo is allowed to move
	var/can_move = TRUE
	var/shadow_hidden = FALSE

/datum/hud/living/simple_animal/wendigo/New(mob/living/owner)
	..()
	action_intent = new /atom/movable/screen/act_intent/segmented(null, src)
	action_intent.icon = ui_style_modular(ui_style)
	action_intent.update_icon()
	static_inventory += action_intent

/mob/living/simple_animal/wendigo/Initialize(mapload) // абилки-активки
	. = ..()
	AddSpell(new /obj/effect/proc_holder/spell/targeted/night_vision/qareen(null))
	AddSpell(new /obj/effect/proc_holder/spell/targeted/telepathy/qareen(null))
	grant_wendigo_abilities()
	START_PROCESSING(SSobj, src)

/mob/living/simple_animal/wendigo/Destroy()
	STOP_PROCESSING(SSobj, src)
	return ..()

/mob/living/proc/grant_wendigo_abilities()
	ADD_TRAIT(src, TRAIT_STRONG_GRABBER, WENDIGO_TRAIT)
	AddSpell(new /obj/effect/proc_holder/spell/targeted/smoke/lesser/wendigo(null))
	AddSpell(new /obj/effect/proc_holder/spell/targeted/wendigo_shackles(null))
	RegisterSignal(src, COMSIG_MOB_STATCHANGE, PROC_REF(on_wendigo_stat_change))

// После возрождения старое тело остаётся на месте гибели и больше не проверяет освещение.
/mob/living/proc/on_wendigo_stat_change(mob/living/source, new_stat, old_stat)
	SIGNAL_HANDLER
	if(new_stat == DEAD)
		STOP_PROCESSING(SSobj, src)
		animate(src, alpha = 255, time = 1 SECONDS)
	else if(old_stat == DEAD)
		START_PROCESSING(SSobj, src)

// Запоминаем клетку одноразового спавнера до его удаления.
/obj/effect/mob_spawn/qareen/special(mob/M)
	. = ..()
	if(M.type != /mob/living/carbon/wendigo && M.type != /mob/living/carbon/wendigo/man && M.type != /mob/living/simple_animal/wendigo)
		return
	if(M.mind?.current != M || !istype(get_area(src), /area/horny_antags/qareen))
		return
	M.mind.AddComponent(/datum/component/wendigo_rebirth, get_turf(src))
	to_chat(M, span_notice("В темноте вы восстанавливаете здоровье. Через минуту после смерти вы возродитесь в комнате ЕРП-антагонистов."))

// Таймер принадлежит разуму, чтобы уничтожение тела не прерывало возрождение.
/datum/component/wendigo_rebirth
	dupe_mode = COMPONENT_DUPE_UNIQUE
	var/turf/home
	var/rebirth_timer
	var/mob/living/reforming_body

/datum/component/wendigo_rebirth/Initialize(turf/home)
	var/datum/mind/owner = parent
	if(!istype(owner) || !owner.current)
		return COMPONENT_INCOMPATIBLE
	src.home = home

/datum/component/wendigo_rebirth/RegisterWithParent()
	var/datum/mind/owner = parent
	RegisterSignal(owner, COMSIG_MIND_TRANSFER, PROC_REF(on_transfer))
	RegisterSignal(owner.current, COMSIG_MOB_STATCHANGE, PROC_REF(on_stat_change))

/datum/component/wendigo_rebirth/proc/on_transfer(datum/mind/source, mob/living/new_body, mob/living/old_body)
	SIGNAL_HANDLER
	if(!reforming_body || new_body != reforming_body)
		qdel(src)
		return
	if(old_body)
		UnregisterSignal(old_body, COMSIG_MOB_STATCHANGE)
	RegisterSignal(new_body, COMSIG_MOB_STATCHANGE, PROC_REF(on_stat_change))

/datum/component/wendigo_rebirth/proc/on_stat_change(mob/living/source, new_stat, old_stat)
	SIGNAL_HANDLER
	if(old_stat == DEAD && rebirth_timer)
		deltimer(rebirth_timer)
		rebirth_timer = null
	if(new_stat != DEAD || rebirth_timer || QDELETED(source) || source.mind != parent || source.suiciding || source.hellbound || !source.owns_soul())
		return
	var/datum/callback/return_to_spawn = CALLBACK(src, PROC_REF(rebirth), WEAKREF(source), source.type, source.real_name, \
		source.gender, source.has_penis, source.has_balls, source.has_vagina, source.has_breasts)
	rebirth_timer = addtimer(return_to_spawn, WENDIGO_REBIRTH_DELAY, TIMER_STOPPABLE)
	to_chat(source, span_notice("Через минуту вы возродитесь в комнате ЕРП-антагонистов. Снаряжение в новое тело не переносится."))

/datum/component/wendigo_rebirth/proc/can_spawn_on(turf/tile)
	return isopenturf(tile) && !isgroundlessturf(tile) && !tile.is_blocked_turf(exclude_mobs = TRUE) && !(locate(/obj/effect/custom_portal) in tile)

/datum/component/wendigo_rebirth/proc/find_spawn_turf()
	var/area/horny_antags/qareen/room = get_area(home)
	if(!istype(room))
		return
	if(can_spawn_on(home))
		return home
	for(var/turf/open/tile in room)
		if(tile.z == home.z && can_spawn_on(tile))
			return tile

/datum/component/wendigo_rebirth/proc/rebirth(datum/weakref/body_ref, body_type, real_name, gender, has_penis, has_balls, has_vagina, has_breasts)
	rebirth_timer = null
	var/datum/mind/owner = parent
	var/mob/living/body = body_ref.resolve()
	if(owner.current != body || owner.soulOwner != owner)
		return
	if(body && (body.stat != DEAD || body.mind != owner || body.suiciding || body.hellbound))
		return
	var/mob/dead/observer/ghost
	if(!body?.client)
		ghost = owner.get_ghost()
		if(!ghost?.client)
			return
	var/turf/destination = find_spawn_turf()
	if(!destination)
		to_chat(ghost || body, span_warning("В комнате ЕРП-антагонистов нет места для возрождения."))
		return
	// У вендиго нет мозга для обычной реанимации. Новое тело также не переносит вещи на ЦК.
	var/mob/living/reborn = new body_type(destination)
	reborn.real_name = real_name
	reborn.gender = gender
	reborn.has_penis = has_penis
	reborn.has_balls = has_balls
	reborn.has_vagina = has_vagina
	reborn.has_breasts = has_breasts
	if(istype(reborn, /mob/living/simple_animal/wendigo))
		var/mob/living/simple_animal/wendigo/beast = reborn
		beast.loot = null // Кровь вендиго выпадает только при первой смерти.
	reforming_body = reborn
	owner.transfer_to(reborn)
	reforming_body = null
	if(owner.current != reborn)
		qdel(reborn)
		return
	if(!reborn.client && !QDELETED(ghost) && ghost.mind == owner)
		ghost.reenter_corpse()
	to_chat(reborn, span_notice("Тени вновь обретают плоть. Вы вернулись в комнату ЕРП-антагонистов."))

/obj/effect/proc_holder/spell/targeted/wendigo_shackles
	name = "Теневые оковы"
	desc = "Крепко схватите цель и удерживайте её на месте 3 секунды. Тени свяжут ей руки и ненадолго лишат голоса. Перезарядка: 45 секунд."
	action_icon_state = "wendigo_shackles"
	panel = "Способности вендиго"
	charge_max = 45 SECONDS
	clothes_req = NONE
	player_lock = FALSE
	mobs_whitelist = list(/mob/living/carbon/wendigo, /mob/living/simple_animal/wendigo)
	mobs_blacklist = list(/mob/living/carbon/wendigo/kitsune)

/obj/effect/proc_holder/spell/targeted/wendigo_shackles/Initialize(mapload)
	. = ..()
	still_recharging_msg = span_notice("Теневые оковы ещё перезаряжаются.")

/obj/effect/proc_holder/spell/targeted/wendigo_shackles/can_target(atom/target, mob/user, silent = FALSE)
	var/mob/living/carbon/victim = target
	if(QDELETED(src) || QDELETED(user) || !user.client || user.incapacitated())
		return FALSE
	if(!istype(victim) || QDELETED(victim) || victim == user || victim.stat == DEAD || victim.handcuffed)
		return FALSE
	if(user.pulling != victim || victim.pulledby != user || user.grab_state < GRAB_AGGRESSIVE)
		return FALSE
	if(!isturf(user.loc) || !isturf(victim.loc) || !user.Adjacent(victim))
		return FALSE
	return victim.canBeHandcuffed() && (victim.get_num_arms(FALSE) >= 2 || victim.get_arm_ignore())

/obj/effect/proc_holder/spell/targeted/wendigo_shackles/choose_targets(mob/user = usr)
	var/mob/living/carbon/victim = astype(user.pulling, /mob/living/carbon)
	if(!can_target(victim, user) || (victim in user.do_afters))
		to_chat(user, span_warning("Сначала крепко схватите живую цель, которой можно связать руки."))
		revert_cast(user)
		return
	playsound(user, 'sound/weapons/cablecuff.ogg', 30, TRUE, -2)
	victim.visible_message(span_danger("[user] оплетает запястья [victim] тенями!"), span_userdanger("[user] оплетает ваши запястья тенями!"))
	var/completed = do_mob(user, victim, 3 SECONDS, extra_checks = CALLBACK(src, PROC_REF(can_target), victim, user, TRUE))
	if(QDELETED(src))
		return
	if(!completed || !can_target(victim, user) || !can_cast(user, skipcharge = TRUE, silent = TRUE))
		if(!QDELETED(user))
			to_chat(user, span_warning("Вам не удалось сомкнуть теневые оковы."))
		revert_cast(user)
		return
	perform(list(victim), user = user)

/obj/effect/proc_holder/spell/targeted/wendigo_shackles/cast(list/targets, mob/user = usr)
	var/mob/living/carbon/victim = LAZYACCESS(targets, 1)
	if(!can_target(victim, user) || !victim.apply_shadow_shackles(user))
		revert_cast(user)

/obj/effect/proc_holder/spell/targeted/smoke/lesser/wendigo
	name = "Теневой побег"
	desc = "Вы отпускаете свою цель, вырываетесь из захвата и окутываете себя безвредным дымом. В течение 3 секунд вы быстрее двигаетесь по земле и вас нельзя схватить. Перезарядка: 45 секунд."
	action_icon_state = "wendigo_escape"
	panel = "Способности вендиго"
	charge_max = 45 SECONDS
	player_lock = FALSE
	mobs_whitelist = list(/mob/living/carbon/wendigo, /mob/living/simple_animal/wendigo)

/obj/effect/proc_holder/spell/targeted/smoke/lesser/wendigo/Initialize(mapload)
	. = ..()
	still_recharging_msg = span_notice("Теневой побег ещё перезаряжается.")

/obj/effect/proc_holder/spell/targeted/smoke/lesser/wendigo/can_cast(mob/user = usr, skipcharge = FALSE, silent = FALSE)
	if(!..())
		return FALSE
	var/mob/living/caster = user
	if(!istype(caster) || !isturf(caster.loc) || caster.buckled || caster.incapacitated(ignore_grab = TRUE))
		if(!silent)
			to_chat(user, span_warning("Сейчас вы не можете совершить теневой побег."))
		return FALSE
	return TRUE

/obj/effect/proc_holder/spell/targeted/smoke/lesser/wendigo/cast(list/targets, mob/living/user = usr)
	if(user.pulling)
		user.stop_pulling()
	user.pulledby?.stop_pulling()
	user.apply_status_effect(/datum/status_effect/wendigo_escape)
	to_chat(user, span_notice("Вас окутывает дым. У вас есть 3 секунды, чтобы оторваться от преследователей!"))

/datum/status_effect/wendigo_escape
	id = "wendigo_escape"
	duration = 3 SECONDS
	tick_interval = -1
	alert_type = null
	on_remove_on_mob_delete = TRUE

/datum/status_effect/wendigo_escape/on_apply()
	if(!..())
		return FALSE
	ADD_TRAIT(owner, TRAIT_UNPULLABLE, src)
	owner.add_movespeed_modifier(/datum/movespeed_modifier/wendigo_escape)
	RegisterSignal(owner, list(COMSIG_MOB_DEATH, COMSIG_MOB_CLIENT_LOGOUT), PROC_REF(end_escape))
	return TRUE

/datum/status_effect/wendigo_escape/proc/end_escape()
	SIGNAL_HANDLER
	qdel(src)

/datum/status_effect/wendigo_escape/on_remove()
	REMOVE_TRAIT(owner, TRAIT_UNPULLABLE, src)
	owner.remove_movespeed_modifier(/datum/movespeed_modifier/wendigo_escape)
	return ..()

/datum/movespeed_modifier/wendigo_escape
	multiplicative_slowdown = -0.5
	blacklisted_movetypes = FLYING|FLOATING

/mob/living/simple_animal/wendigo/verb/switch_gender()
	set name = "Switch Gender"
	set desc = "Allows you to set your gender."
	set category = "Wendigo"

	if(stat != CONSCIOUS)
		to_chat(usr, span_warning("You cannot toggle your gender while unconcious!"))
		return

	var/choice = tgui_alert(usr, "Select Gender.", "Gender", list("Both", "Male", "Female", "None"))

	switch(choice)
		if("Both")
			has_penis = TRUE
			has_balls = TRUE
			has_vagina = TRUE
			gender = PLURAL
		if("Male")
			has_penis = TRUE
			has_balls = TRUE
			has_vagina = FALSE
			gender = MALE
		if("Female")
			has_penis = FALSE
			has_balls = FALSE
			has_vagina = TRUE
			gender = FEMALE
		if("None")
			has_penis = FALSE
			has_balls = FALSE
			has_vagina = FALSE
			gender = NEUTER

/// открывашка


/mob/living/simple_animal/wendigo/UnarmedAttack(atom/A, proximity, intent = a_intent, flags = NONE)
	if(isliving(A) && intent != INTENT_HARM)
		if(intent == INTENT_HELP)
			if(A != src)
				visible_message(span_notice("[src] ласково трётся о [A]."), span_notice("Вы ласково трётесь о [A]."))
			return
		if(ishuman(A))
			return A.attack_hand(src, intent, flags)
		if(intent == INTENT_GRAB)
			start_pulling(A)
		return
	if(istype(A, /obj/machinery/door/airlock))
		var/obj/machinery/door/airlock/B = A
		try_open_airlock(B)
	else
		..()


/mob/living/simple_animal/wendigo/proc/try_open_airlock(obj/machinery/door/airlock/D)
	if(D.operating)
		return
	if(D.welded)
		to_chat(src, "<span class='warning'>The door is welded.</span>")
	else if(D.locked)
		to_chat(src, "<span class='warning'>The door is bolted.</span>")
	else if(D.allowed(src))
		if(D.density)
			D.open(TRUE)
		else
			D.close(TRUE)
		return TRUE
	else
		visible_message("<span class='danger'>[src] forces the door!</span>")
		playsound(src.loc, "sparks", 100, TRUE, SHORT_RANGE_SOUND_EXTRARANGE)
		if(D.density)
			D.open(TRUE)
		else
			D.close(TRUE)
		return TRUE

/mob/living/simple_animal/wendigo/ObjBump(obj/O)
	if(istype(O, /obj/machinery/door/airlock))
		var/obj/machinery/door/airlock/L = O
		if(L.density) // must check density here, to avoid rapid bumping of an airlock that is in the process of opening, instantly forcing it closed
			return try_open_airlock(L)
	if(istype(O, /obj/machinery/door/firedoor))
		var/obj/machinery/door/firedoor/F = O
		if(F.density && !F.welded)
			F.open()
			return 1
	. = ..()

//// невидимость в тени (-(-_-(-_(-_(-_-)_-)-_-)_-)_-)-)

/mob/living/simple_animal/wendigo/process(delta_time)
	if(isturf(loc))
		shadow_hidden = process_wendigo_shadow(loc, shadow_hidden, delta_time)

/mob/living/proc/process_wendigo_shadow(turf/location, was_hidden, delta_time)
	if(!location)
		return was_hidden
	var/in_shadow = location.get_lumcount() < WENDIGO_SHADOW_LIGHT_LIMIT
	if(in_shadow != was_hidden || (in_shadow && alpha == 255))
		animate(src, alpha = in_shadow ? 0 : 255, time = in_shadow ? 1 SECONDS : 3 SECONDS)
	if(!in_shadow || stat == DEAD || health >= maxHealth || istype(src, /mob/living/carbon/wendigo/kitsune) || HAS_TRAIT(src, TRAIT_NONATURALHEAL))
		return in_shadow
	var/healing = maxHealth * WENDIGO_HEAL_FRACTION_PER_SECOND * delta_time
	// У четвероногого вендиго весь урон хранится как физический. У двуногих остаток лечения идёт на ожоги.
	var/brute_healing = min(getBruteLoss(), healing)
	heal_overall_damage(brute_healing, healing - brute_healing)
	return in_shadow

#undef WENDIGO_SHADOW_LIGHT_LIMIT
#undef WENDIGO_HEAL_FRACTION_PER_SECOND
#undef WENDIGO_REBIRTH_DELAY
