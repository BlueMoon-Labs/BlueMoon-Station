//// ERP Vendiga (👁,‿,👁)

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

/mob/living/proc/grant_wendigo_abilities()
	ADD_TRAIT(src, TRAIT_STRONG_GRABBER, WENDIGO_TRAIT)
	AddSpell(new /obj/effect/proc_holder/spell/targeted/smoke/lesser/wendigo(null))
	AddSpell(new /obj/effect/proc_holder/spell/targeted/wendigo_shackles(null))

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
	var/turf/T = src.loc
	if(istype(T))
		var/light_amount = T.get_lumcount()

		if(light_amount < 0.3)
			//src.alpha = max(0, src.alpha - 55)
			animate(src, alpha = 0, time = 10)
		else
			//src.alpha = min(255, src.alpha + 55)
			animate(src, alpha = 255, time = 30)
