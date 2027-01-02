
#define DUALWIELD_PENALTY_EXTRA_MULTIPLIER 1.4
#define FIRING_PIN_REMOVAL_DELAY 50

/obj/item/gun
	name = "gun"
	desc = "It's a gun. It's pretty terrible, though."
	icon = 'icons/obj/guns/projectile.dmi'
	icon_state = "detective"
	item_state = "gun"
	flags_1 =  CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	custom_materials = list(/datum/material/iron=2000)
	w_class = WEIGHT_CLASS_NORMAL
	throwforce = 5
	throw_speed = 3
	throw_range = 5
	force = 5
	item_flags = NEEDS_PERMIT
	attack_verb = list("struck", "hit", "bashed")
	attack_speed = CLICK_CD_RANGE
	var/ranged_attack_speed = CLICK_CD_RANGE
	var/melee_attack_speed = CLICK_CD_MELEE

	var/gun_flags = GUN_SMOKE_PARTICLES
	var/fire_sound = "gunshot"
	var/fire_sound_volume = 50
	var/empty_chamber_sound = "gun_dry_fire"
	var/suppressed = null					//whether or not a message is displayed when fired
	var/can_suppress = FALSE
	var/can_unsuppress = TRUE
	var/recoil = 0						//boom boom shake the room
	/// Сила отбрасывания цели при выстреле в упор, в тайлах
	var/pb_knockback = 0
	var/clumsy_check = TRUE
	var/obj/item/ammo_casing/chambered = null
	trigger_guard = TRIGGER_GUARD_NORMAL	//trigger guard on the weapon, hulks can't fire them with their big meaty fingers
	var/sawn_desc = null				//description change if weapon is sawn-off
	var/sawn_off = FALSE
	var/firing_burst = 0 //Prevent the weapon from firing again while already firing

	/// can we be put into a turret
	var/can_turret = TRUE
	/// can we be put in a circuit
	var/can_circuit = TRUE
	/// can we be put in an emitter
	var/can_emitter = TRUE

	/// Weapon is burst fire if this is above 1
	var/burst_size = 1
	/// The time between shots in burst.
	var/burst_shot_delay = 3
	/// The time between firing actions, this means between bursts if this is burst weapon. The reason this is 0 is because you are still, by default, limited by clickdelay.
	var/fire_delay = 2 // BLUEMOON EDIT - was 0 (фикс для слишком высокой скорострельности части оружия и отсутвия КД на клики у автоматического режима огня)
	/// Last world.time this was fired
	var/last_fire = 0
	/// Currently firing, whether or not it's a burst or not.
	var/firing = FALSE
	/// Used in gun-in-mouth execution/suicide and similar, while TRUE nothing should work on this like firing or modification and so on and so forth.
	var/busy_action = FALSE
	var/weapon_weight = WEAPON_LIGHT	//used for inaccuracy and wielding requirements/penalties
	var/spread = 0						//Spread induced by the gun itself.
	var/burst_spread = 0				//Spread induced by the gun itself during burst fire per iteration. Only checked if spread is 0.
	var/randomspread = 1				//Set to 0 for shotguns. This is used for weapons that don't fire all their bullets at once.
	var/inaccuracy_modifier = 1
	var/semicd = 0 //cooldown handler
	var/dual_wield_spread = 110 //additional spread when dual wielding

	lefthand_file = 'icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/guns_righthand.dmi'

	var/obj/item/firing_pin/pin = /obj/item/firing_pin //standard firing pin for most guns
	var/no_pin_required = FALSE //whether the gun can be fired without a pin

	var/obj/item/flashlight/seclite/gun_light
	var/can_flashlight = FALSE
	var/gunlight_state = "flight"
	var/obj/item/kitchen/knife/bayonet
	var/mutable_appearance/knife_overlay
	var/can_bayonet = FALSE
	//SPLURT EDIT ADD
	var/bayonet_diagonal = FALSE
	//SPKURT EDIT ADD END
	var/datum/action/item_action/toggle_gunlight/alight
	var/mutable_appearance/flashlight_overlay

	var/ammo_x_offset = 0 //used for positioning ammo count overlay on sprite
	var/ammo_y_offset = 0
	var/flight_x_offset = 0
	var/flight_y_offset = 0
	var/knife_x_offset = 0
	var/knife_y_offset = 0

	//Zooming
	var/zoomable = FALSE //whether the gun generates a Zoom action on creation
	var/zoomed = FALSE //Zoom toggle
	var/scope_range = 2
	var/datum/action/item_action/toggle_scope_zoom/azoom

	//Firemodes
	var/datum/action/item_action/toggle_firemode/firemode_action
	/// Current fire selection, can choose between burst, single, and full auto.
	var/fire_select = SELECT_SEMI_AUTOMATIC
	var/fire_select_index = 1
	/// What modes does this weapon have? Put SELECT_FULLY_AUTOMATIC in here to enable fully automatic behaviours.
	var/list/fire_select_modes = list(SELECT_SEMI_AUTOMATIC)
	/// if i`1t has an icon for a selector switch indicating current firemode.
	var/selector_switch_icon = FALSE

	var/dualwield_spread_mult = 1		//dualwield spread multiplier

	/// Just 'slightly' snowflakey way to modify projectile damage for projectiles fired from this gun.
	var/projectile_damage_multiplier = 1

	/// Множитель урона по симпл-мобам без разума (ИИ); не применяется к симпл-мобам, занятым игроками
	var/projectile_simple_mob_damage_multiplier = 1

	/// directional recoil multiplier
	var/dir_recoil_amp = 10

	var/can_shoot_yourself = TRUE
	var/mouth_shot_time_multiplier = 1

/obj/item/gun/ui_action_click(mob/user, action)
	if(istype(action, /datum/action/item_action/toggle_firemode))
		fire_select()
	else if(istype(action, /datum/action/item_action/toggle_scope_zoom))
		zoom(user, user.dir)
	else if(istype(action, alight))
		toggle_gunlight()
	else
		..()

/obj/item/gun/Initialize(mapload)
	. = ..()
	if(pin)
		pin = new pin(src)
		pin.gun = src

	if(gun_light)
		alight = new(src)

	if(zoomable)
		azoom = new (src)
		AddComponent(/datum/component/scope, range_modifier = scope_range, category = "scope_gun", severity = 1)

	if(burst_size > 1 && !(SELECT_BURST_SHOT in fire_select_modes))
		fire_select_modes.Add(SELECT_BURST_SHOT)
	else if(burst_size <= 1 && (SELECT_BURST_SHOT in fire_select_modes))
		fire_select_modes.Remove(SELECT_BURST_SHOT)

	burst_size = 1

	sort_list(fire_select_modes, GLOBAL_PROC_REF(cmp_numeric_asc))

	if(fire_select_modes.len > 1)
		firemode_action = new(src)
		firemode_action.button_icon_state = "fireselect_[fire_select]"
		firemode_action.UpdateButtons()

/obj/item/gun/ComponentInitialize()
	. = ..()
	if(SELECT_FULLY_AUTOMATIC in fire_select_modes)
		AddComponent(/datum/component/automatic_fire, fire_delay)

/obj/item/gun/Destroy()
	if(isobj(pin))
		if(QDELING(pin))
			pin = null
		else
			QDEL_NULL(pin)
	if(gun_light)
		if(QDELING(gun_light))
			gun_light = null
		else
			QDEL_NULL(gun_light)
	if(bayonet)
		if(QDELING(bayonet))
			bayonet = null
		else
			QDEL_NULL(bayonet)
	if(chambered)
		if(QDELING(chambered))
			chambered = null
		else
			QDEL_NULL(chambered)
	if(alight)
		if(QDELING(alight))
			alight = null
		else
			QDEL_NULL(alight)
	if(azoom)
		if(QDELING(azoom))
			azoom = null
		else
			QDEL_NULL(azoom)
	if(firemode_action)
		if(QDELING(firemode_action))
			firemode_action = null
		else
			QDEL_NULL(firemode_action)
	if(isatom(suppressed))
		var/atom/suppressed_atom = suppressed
		if(QDELING(suppressed_atom))
			suppressed = null
		else
			QDEL_NULL(suppressed_atom)
			suppressed = null
	return ..()

/obj/item/gun/examine(mob/user)
	. = ..()
	if(!no_pin_required)
		if(pin)
			. += span_info("Внутри установлен \a <b>[pin]</b>.")
			if(pin.permanent)
				. += span_info("[pin] впаян в [src] намертво: его не извлечь ни инструментами, ни взломом.")
			else if(pin.emag_removeable && !(obj_flags & EMAGGED))
				. += span_info("Похоже, что [pin] невозможно извлечь, не взломав электронику оружия.")
			else
				. += span_info("Похоже, что [pin] может быть извлечён с помощью <b>инструментов</b>.")
		else
			. += span_warning("<b>Внутри нет бойка-пина, из-за чего стрельба невозможна.</b>")

	if(gun_light)
		. += "Фонарик \a [gun_light] [can_flashlight ? "" : "намертво"] прицеплен."
		if(can_flashlight) //if it has a light and this is false, the light is permanent.
			. += "<span class='info'>Похоже, что [gun_light] можно <b>отвинтить</b> from [src].</span>"
	else if(can_flashlight)
		. += "It has a mounting point for a <b>seclite</b>."

	if(bayonet)
		. += "Штык \a [bayonet] [can_bayonet ? "" : "намертво"] примкнут."
		if(can_bayonet) //if it has a bayonet and this is false, the bayonet is permanent.
			. += "<span class='info'>Похоже, что [bayonet] можно <b>отвинтить</b> от [src].</span>"
	else if(can_bayonet)
		. += "Видно крепление для <b>штыка</b>."

/obj/item/gun/proc/fire_select()
	var/mob/living/carbon/human/user = usr

	var/max_mode = fire_select_modes.len

	if(max_mode <= 1)
		to_chat(user, "<span class='warning'>У [src] нет переключения режимов огня!</span>")
		return

	fire_select_index = 1 + fire_select_index % max_mode //Magic math to cycle through this shit!

	fire_select = fire_select_modes[fire_select_index]

	switch(fire_select)
		if(SELECT_SEMI_AUTOMATIC)
			burst_size = 1
			fire_delay = initial(fire_delay) // BLUEMOON ADD - ранее был ноль. При смене режима у всех пушек в одиночке задержка между выстрелами была ноль
			SEND_SIGNAL(src, COMSIG_GUN_AUTOFIRE_DESELECTED, user)
			to_chat(user, "<span class='notice'>Вы сменили режим огня [src] на полуавтоматический.</span>")
		if(SELECT_BURST_SHOT)
			burst_size = initial(burst_size)
			fire_delay = initial(fire_delay)
			SEND_SIGNAL(src, COMSIG_GUN_AUTOFIRE_DESELECTED, user)
			to_chat(user, "<span class='notice'>Вы сменили режим огня [src] на очередями по [burst_size].</span>")
		if(SELECT_FULLY_AUTOMATIC)
			burst_size = 1
			fire_delay = initial(fire_delay) // BLUEMOON ADD - чиним отсутствие КД на скорость стрельбы у целой кучи оружия без SELECT_BURST_FIRE
			SEND_SIGNAL(src, COMSIG_GUN_AUTOFIRE_SELECTED, user)
			to_chat(user, "<span class='notice'>Вы сменили режим огня [src] на автоматический.</span>")

	playsound(user, 'sound/weapons/empty.ogg', 100, TRUE)
	update_appearance()
	firemode_action.button_icon_state = "fireselect_[fire_select]"
	firemode_action.UpdateButtons()
	return TRUE

/obj/item/gun/equipped(mob/living/user, slot)
	. = ..()
	if(zoomed && user.get_active_held_item() != src)
		zoom(user, user.dir, FALSE) //we can only stay zoomed in if it's in our hands	//yeah and we only unzoom if we're actually zoomed using the gun!!

//called after the gun has successfully fired its chambered ammo.
/obj/item/gun/proc/process_chamber(mob/living/user)
	return FALSE

//check if there's enough ammo/energy/whatever to shoot one time
//i.e if clicking would make it shoot
/obj/item/gun/proc/can_shoot()
	return TRUE

/obj/item/gun/proc/shoot_with_empty_chamber(mob/living/user as mob|obj)
	to_chat(user, "<span class='danger'>*щёлк*</span>")
	playsound(src, empty_chamber_sound, 30, TRUE)
	balloon_alert(user, "Щёлк!")

/obj/item/gun/proc/shoot_live_shot(mob/living/user, pointblank = FALSE, mob/pbtarget, message = 1, stam_cost = 0)
	if(recoil && !zoomed)
		directional_recoil(user, recoil*dir_recoil_amp, Get_Angle(user, pbtarget))

	if(stam_cost) //CIT CHANGE - makes gun recoil cause staminaloss
		var/safe_cost = clamp(stam_cost, 0, user.stamina_buffer)*(firing && burst_size >= 2 ? 1/burst_size : 1)
		user.UseStaminaBuffer(safe_cost)

	if(suppressed)
		playsound(user, fire_sound, 10, TRUE, ignore_walls = FALSE, extrarange = SILENCED_SOUND_EXTRARANGE, falloff_distance = 0)
	else
		playsound(user, fire_sound, fire_sound_volume, TRUE)
		//громкий выстрел игрока поднимает AI-мобов поблизости на разведку точки;
		//глушитель честно скрывает, пальба самих мобов шум не рассылает
		if(user?.client)
			ai_broadcast_noise(get_turf(user), AI_NOISE_GUNSHOT_RANGE, user)
		if(message)
			if(pointblank)
				user.visible_message("<span class='danger'>[user] стреляет из [src] в упор по [pbtarget]!</span>", null, null, COMBAT_MESSAGE_RANGE)
			else
				user.visible_message("<span class='danger'>[user] стреляет из [src]!</span>", null, null, COMBAT_MESSAGE_RANGE)

	if(pointblank && isliving(pbtarget))
		apply_pointblank_knockback(pbtarget, user)

	muzzle_smoke_fx(user, pbtarget)

/obj/item/gun/proc/apply_pointblank_knockback(mob/living/victim, mob/living/user)
	if(pb_knockback <= 0 || QDELETED(victim) || !isturf(victim.loc))
		return
	var/obj/item/ammo_casing/casing = chambered
	// Отбрасывают только дробовые патроны с несколькими пулями, одиночные слаги не откидывают
	if(!casing || casing.pellets <= 1)
		return
	var/knockback_dir = user ? get_dir(user, victim) : 0
	if(!knockback_dir)
		knockback_dir = user?.dir || victim.dir
	if(!knockback_dir)
		return
	var/atom/throw_target = get_edge_target_turf(victim, knockback_dir)
	if(!throw_target)
		return
	RegisterSignal(victim, COMSIG_MOVABLE_IMPACT, PROC_REF(on_pointblank_wall_impact))
	if(!victim.safe_throw_at(throw_target, pb_knockback, 2))
		UnregisterSignal(victim, COMSIG_MOVABLE_IMPACT)

/obj/item/gun/proc/on_pointblank_wall_impact(mob/living/source, atom/hit_atom, datum/thrownthing/throwingdatum)
	SIGNAL_HANDLER
	UnregisterSignal(source, COMSIG_MOVABLE_IMPACT)
	if(!QDELETED(source) && hit_atom?.density && isturf(hit_atom))
		source.Stun(1 SECONDS)

/obj/item/gun/proc/muzzle_smoke_fx(mob/living/user, mob/pbtarget)
	if(!(gun_flags & GUN_SMOKE_PARTICLES))
		return
	var/smoke_angle
	if(pbtarget)
		smoke_angle = Get_Angle(user || src, pbtarget)
	else
		smoke_angle = dir2angle(user?.dir || src.dir)
	var/turf/smoke_turf = get_turf(src)
	if(smoke_turf)
		var/obj/effect/firing_smoke/smoke = new(smoke_turf)
		smoke.particles.velocity = list(sin(smoke_angle) * 40, cos(smoke_angle) * 40, 0)
		// Visible powder sparks spraying from the muzzle, offset toward the target.
		var/muzzle_px = clamp(16 + sin(smoke_angle) * 10, 4, BOUNCE_SPARK_TILE_X - 4)
		var/muzzle_py = clamp(16 - cos(smoke_angle) * 10, 4, BOUNCE_SPARK_TILE_Y - 4)
		new /obj/effect/bullet_spark_burst(smoke_turf, smoke_angle, muzzle_px, muzzle_py, TRUE)

/obj/item/gun/emp_act(severity)
	. = ..()
	if(!(. & EMP_PROTECT_CONTENTS))
		for(var/obj/O in contents)
			O.emp_act(severity)

/obj/item/gun/attack(mob/living/M, mob/user)
	. = ..()
	if(!(. & DISCARD_LAST_ACTION))
		user.DelayNextAction(melee_attack_speed)

/obj/item/gun/attack_obj(obj/O, mob/user)
	. = ..()
	if(!(. & DISCARD_LAST_ACTION))
		user.DelayNextAction(melee_attack_speed)

/obj/item/gun
	var/hole = CUM_TARGET_VAGINA

/obj/item/gun/CtrlShiftClick(mob/living/carbon/human/user as mob)
	hole = hole == CUM_TARGET_VAGINA ? CUM_TARGET_ANUS : CUM_TARGET_VAGINA
	to_chat(user, span_notice("Я целюсь в... [hole]."))

/obj/item/gun/afterattack(atom/target, mob/living/user, flag, params)
	. = ..()
	if(!CheckAttackCooldown(user, target, TRUE))
		return
	var/vertical_shot = istype(user) && target && target.z != user.z && istype(src, /obj/item/gun/ballistic)
	if(vertical_shot && (!user.vertical_fire_click(params2list(params)) || user.vertical_fire_target(target) != target))
		return
	if(zoomable && target && !vertical_shot)
		var/datum/component/scope/scope = GetComponent(/datum/component/scope)
		if(scope?.tracker)
			var/turf/scope_turf = scope.get_target_turf()
			if(scope_turf)
				target = scope.get_target(scope_turf)
				params = null
				flag = FALSE
	if (user.zone_selected == BODY_ZONE_PRECISE_GROIN && user.a_intent == INTENT_HELP)
		do_eblya(target, user)
	process_afterattack(target, user, flag, params)

/obj/item/gun/proc/do_eblya(mob/living/target, mob/living/user)
	// Похабный русский револьвер намеренно зовёт родительский afterattack с null-целью,
	// чтобы ствол не выстрелил в собеседника - сюда мы после этого приходим без цели
	if(isnull(target))
		return
	var/message = ""
	var/lust_amt = 0
	var/mob/living/living_target = target
	if(!user.canUseTopic(target, BE_CLOSE))
		return
	user.DelayNextAction(CLICK_CD_MELEE)
	if(ishuman(living_target) && (living_target?.client?.prefs?.toggles & VERB_CONSENT))
		if(user.zone_selected == BODY_ZONE_PRECISE_GROIN)
			switch(hole)
				if(CUM_TARGET_VAGINA)
					if(living_target.has_vagina() == HAS_EXPOSED_GENITAL)
						message = (user == living_target) ? pick("крепко обхватывает '\the [src]' и начинает пихать это прямо в свою киску.", "запихивает '\the [src]' в свою киску", "постанывает и садится на '\the [src]'.") : pick("трахает <b>[target]</b> прямо в киску с помощью '\the [src]'.", "засовывает '\the [src]' прямо в киску <b>[target]</b>.")
						lust_amt = NORMAL_LUST
				if(CUM_TARGET_ANUS)
					if(living_target.has_anus() == HAS_EXPOSED_GENITAL)
						message = (user == living_target) ? pick("крепко обхватывает '\the [src]' и начинает пихать это прямо в свою попку.","запихивает '\the [src]' прямо в свою собственную попку.", "постанывает и садится на '\the [src]'.") : pick("трахает <b>[target]</b> прямо в попку '\the [src]'.", "активно суёт '\the [src]' прямо в попку <b>[target]</b>.")
						lust_amt = NORMAL_LUST
	if(message)
		user.visible_message(span_lewd("<b>[user]</b> [message]"))
		living_target.handle_post_sex(lust_amt, null, user)

		switch (hole)
			if (CUM_TARGET_VAGINA)
				user.client?.plug13.send_emote(PLUG13_EMOTE_VAGINA, min(lust_amt*3, 100), PLUG13_DURATION_NORMAL)
			if (CUM_TARGET_ANUS)
				user.client?.plug13.send_emote(PLUG13_EMOTE_ANUS, min(lust_amt*3, 100), PLUG13_DURATION_NORMAL)

		playsound(loc, pick('modular_sand/sound/interactions/bang4.ogg',
							'modular_sand/sound/interactions/bang5.ogg',
							'modular_sand/sound/interactions/bang6.ogg'), 70, 1, -1)
		target.try_play_interaction_effect()

/obj/item/gun/CheckAttackCooldown(mob/user, atom/target, shooting = FALSE)
	return user.CheckActionCooldown(shooting? ranged_attack_speed : attack_speed, clickdelay_from_next_action, clickdelay_mod_bypass, clickdelay_ignores_next_action)

/obj/item/gun/proc/process_afterattack(atom/target, mob/living/user, flag, params)
	if(!target)
		return
	if(firing)
		return
	var/stamloss = user.getStaminaLoss()
	if(flag) //It's adjacent, is the user, or is on the user's person
		if(target in user.contents) //can't shoot stuff inside us.
			return
		if(!ismob(target) || (user.a_intent == INTENT_HARM && user.zone_selected != BODY_ZONE_PRECISE_MOUTH)) //melee attack
			return
		if(target == user)
			if(!can_shoot_yourself)
				return
			if((user.a_intent != INTENT_DISARM) && !(user.zone_selected == BODY_ZONE_PRECISE_MOUTH || (user.zone_selected == BODY_ZONE_PRECISE_GROIN && user.a_intent != INTENT_HELP))) //so we can't shoot ourselves (unless mouth selected or disarm intent) // BLUEMOON EDIT add BODY_ZONE_PRECISE_GROIN
				return
		if(iscarbon(target))
			var/mob/living/carbon/C = target
			for(var/i in C.all_wounds)
				var/datum/wound/W = i
				if(W.try_treating(src, user))
					return // another coward cured!

	if(istype(user))//Check if the user can use the gun, if the user isn't alive(turrets) assume it can.
		var/mob/living/L = user
		if(!can_trigger_gun(L))
			return

	if(!can_shoot()) //Just because you can pull the trigger doesn't mean it can shoot.
		shoot_with_empty_chamber(user)
		return

	if(flag)
		if(user.zone_selected == BODY_ZONE_PRECISE_MOUTH)
			handle_suicide(user, target, params)
			return
		// BLUEMOON ADD START
		if(user.zone_selected == BODY_ZONE_PRECISE_GROIN)
			if(user.a_intent != INTENT_HELP)
				shoot_balls(user, target)
			return
		// BLUEMOON ADD END

	//Exclude lasertag guns from the TRAIT_CLUMSY check.
	if(clumsy_check)
		if(istype(user))
			if (HAS_TRAIT(user, TRAIT_CLUMSY) && prob(40))
				to_chat(user, "<span class='userdanger'>Вы подстрелили себя в ногу из [src]!</span>")
				var/shot_leg = pick(BODY_ZONE_L_LEG, BODY_ZONE_R_LEG)
				process_fire(user, user, FALSE, params, shot_leg)
				user.dropItemToGround(src, TRUE)
				return

	if (!(HAS_TRAIT(user, TRAIT_AKIMBO)))
		if(weapon_weight == WEAPON_HEAVY && user.get_inactive_held_item())
			to_chat(user, "<span class='userdanger'>Вам нужно обе руки для стрельбы из [src]!</span>")
			return
	if(HAS_TRAIT(user, TRAIT_DOUBLE_TAP))
		user.SetNextAction(CLICK_CD_RAPID)
	else
		user.DelayNextAction()

	//DUAL (or more!) WIELDING
	var/bonus_spread = 0
	var/loop_counter = 0

	if(user)
		bonus_spread = getinaccuracy(user, bonus_spread, stamloss) //CIT CHANGE - adds bonus spread while not aiming
	if(ishuman(user) && user.a_intent == INTENT_HARM && weapon_weight <= WEAPON_LIGHT && !HAS_TRAIT(user, TRAIT_MOD_NO_AKIMBO))
		var/mob/living/carbon/human/H = user
		for(var/obj/item/gun/G in H.held_items)
			if(G == src || G.weapon_weight >= WEAPON_MEDIUM)
				continue
			if(target.z != user.z && istype(src, /obj/item/gun/ballistic) && !istype(G, /obj/item/gun/ballistic))
				continue
			if(G.can_trigger_gun(user) && G.can_shoot())
				if (HAS_TRAIT(H, TRAIT_AKIMBO))
					bonus_spread = 20
				else
					bonus_spread += G.dual_wield_spread * G.dualwield_spread_mult
				loop_counter++
				var/stam_cost = G.getstamcost(user)
				addtimer(CALLBACK(G, TYPE_PROC_REF(/obj/item/gun, fire_offhand), target, user, params, bonus_spread, stam_cost, target.z != user.z), loop_counter)
	var/stam_cost = getstamcost(user)
	process_fire(target, user, TRUE, params, null, bonus_spread, stam_cost)

// За время задержки стрелок или цель могут сменить этаж. Не превращаем выстрел через проём в обычный.
/obj/item/gun/proc/fire_offhand(atom/target, mob/living/user, params, bonus_spread, stam_cost, vertical_shot)
	if(vertical_shot && (QDELETED(user) || QDELETED(target) || target.z == user.z || !user.is_holding(src)))
		return
	return process_fire(target, user, TRUE, params, null, bonus_spread, stam_cost)

/obj/item/gun/can_trigger_gun(mob/living/user)
	. = ..()
	if(!.)
		return
	if(!handle_pins(user))
		return FALSE
	if(HAS_TRAIT(user, TRAIT_PACIFISM) && chambered?.harmful) // If the user has the pacifist trait, then they won't be able to fire [src] if the round chambered inside of [src] is lethal.
		to_chat(user, "<span class='notice'> [src] заряжен летальными боеприпасами! Вы не хотите рисковать навредить кому-либо...</span>")
		return FALSE

/obj/item/gun/CheckAttackCooldown(mob/user, atom/target)
	if((user.a_intent == INTENT_HARM) && user.Adjacent(target))		//melee
		return user.CheckActionCooldown(CLICK_CD_MELEE)
	return user.CheckActionCooldown(get_clickcd())

/obj/item/gun/proc/get_clickcd()
	return isnull(chambered?.click_cooldown_override)? CLICK_CD_RANGE : chambered.click_cooldown_override

/obj/item/gun/GetEstimatedAttackSpeed()
	return get_clickcd()

/obj/item/gun/proc/handle_pins(mob/living/user)
	if(no_pin_required)
		return TRUE
	if(pin)
		if(pin.pin_auth(user) || (pin.obj_flags & EMAGGED))
			return TRUE
		else
			pin.auth_fail(user)
			return FALSE
	else
		to_chat(user, "<span class='warning'>Спусковой крючок [src] не поддаётся. У оружия нет бойка-пина для стрельбы!</span>")
	return FALSE

/obj/item/gun/emag_act(mob/user)
	if(obj_flags & EMAGGED)
		return
	log_admin("[key_name(usr)] emagged [src] at [AREACOORD(src)]")
	obj_flags |= EMAGGED
	to_chat(user, span_notice("Взламываю защиту оружия [src]..."))
	return TRUE

/obj/item/gun/proc/recharge_newshot()
	return

/obj/item/gun/proc/on_cooldown()
	return busy_action || firing || ((last_fire + fire_delay) > world.time)

/obj/item/gun/proc/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, stam_cost = 0)
	if(user && !CHECK_MOBILITY(user, MOBILITY_USE))
		return FALSE
	if(zoomable && !(istype(src, /obj/item/gun/ballistic) && user && target && target.z != user.z))
		var/datum/component/scope/scope = GetComponent(/datum/component/scope)
		if(scope?.tracker)
			var/turf/scope_turf = scope.get_target_turf()
			if(scope_turf)
				target = scope.get_target(scope_turf)
				params = null
	add_fingerprint(user)

	if(on_cooldown())
		return
	if(SEND_SIGNAL(src, COMSIG_GUN_TRY_FIRE, user, target) & COMPONENT_CANCEL_GUN_FIRE)
		return FALSE
	if(user && HAS_TRAIT(user, TRAIT_HERETIC_LUNATIC))
		bonus_spread += HERETIC_MOON_LUNATIC_SPREAD
	var/fired_type = chambered?.BB?.type
	firing = TRUE
	. = do_fire(target, user, message, params, zone_override, bonus_spread, stam_cost)
	firing = FALSE
	last_fire = world.time
	if(.)
		SEND_GLOBAL_SIGNAL(COMSIG_GLOB_GUN_FIRED, src, user, target, fired_type)

	if(user)
		user.update_inv_hands()
		SEND_SIGNAL(user, COMSIG_LIVING_GUN_PROCESS_FIRE, target, params, zone_override, bonus_spread, stam_cost)

/obj/item/gun/proc/do_fire(atom/target, mob/living/user, message = TRUE, params, zone_override = "", bonus_spread = 0, stam_cost = 0)
	var/sprd = 0
	var/randomized_gun_spread = 0
	var/rand_spr = rand()
	if(spread)
		randomized_gun_spread = rand(0, spread)
	else if(burst_size > 1 && burst_spread)
		randomized_gun_spread = rand(0, burst_spread)
	var/randomized_bonus_spread = get_mod_spread(user, bonus_spread, randomized_gun_spread)

	var/vertical_shot = user && target && target.z != user.z && istype(src, /obj/item/gun/ballistic)
	if(burst_size > 1)
		var/first_shot = do_burst_shot(user, target, message, params, zone_override, sprd, randomized_gun_spread, randomized_bonus_spread, rand_spr, 1)
		if(vertical_shot && !first_shot)
			return FALSE
		for(var/i in 2 to burst_size)
			sleep(burst_shot_delay)
			if(QDELETED(src) || !firing || (vertical_shot && (QDELETED(user) || QDELETED(target) || target.z == user.z)))
				break
			do_burst_shot(user, target, message, params, zone_override, sprd, randomized_gun_spread, randomized_bonus_spread, rand_spr, i, stam_cost)
	else
		if(chambered)
			sprd = round((rand() - 0.5) * DUALWIELD_PENALTY_EXTRA_MULTIPLIER * (randomized_gun_spread + randomized_bonus_spread))
			before_firing(target,user)
			if(!chambered.fire_casing(target, user, params, , suppressed, zone_override, sprd, src))
				if(vertical_shot && chambered?.BB)
					balloon_alert(user, "нет прохода для выстрела")
				else
					shoot_with_empty_chamber(user)
				return
			else
				shoot_live_shot(user, in_range(user, target), target, message, stam_cost)
				//Self-consuming guns (DROPDEL enchanted rifles) delete themselves
				//inside shoot_live_shot. Re-chambering afterwards force-moves a
				//fresh casing into a qdeleted gun, which then can never soft-GC.
				if(QDELETED(src))
					return TRUE
		else
			shoot_with_empty_chamber(user)
			return
		process_chamber(user)
		update_icon()

	SSblackbox.record_feedback("tally", "gun_fired", 1, type)
	return TRUE

/obj/item/gun/proc/do_burst_shot(mob/living/user, atom/target, message = TRUE, params=null, zone_override = "", sprd = 0, randomized_gun_spread = 0, randomized_bonus_spread = 0, rand_spr = 0, iteration = 0, stam_cost = 0)
	if(!user || !firing || !CHECK_MOBILITY(user, MOBILITY_USE))
		firing = FALSE
		return FALSE
	if(!issilicon(user))
		if(iteration > 1 && !(user.is_holding(src))) //for burst firing
			firing = FALSE
			return FALSE
	if(chambered && chambered.BB)
		if(HAS_TRAIT(user, TRAIT_PACIFISM)) // If the user has the pacifist trait, then they won't be able to fire [src] if the round chambered inside of [src] is lethal.
			if(chambered.harmful) // Is the bullet chambered harmful?
				to_chat(user, "<span class='notice'> [src] заряжен летальными боеприпасами! Вы не хотите рисковать навредить кому-либо...</span>")
				return
		if(randomspread)
			sprd = round((rand() - 0.5) * DUALWIELD_PENALTY_EXTRA_MULTIPLIER * (randomized_gun_spread + randomized_bonus_spread), 1)
		else //Smart spread
			sprd = round((((rand_spr/burst_size) * iteration) - (0.5 + (rand_spr * 0.25))) * (randomized_gun_spread + randomized_bonus_spread), 1)
		before_firing(target,user)
		if(!chambered.fire_casing(target, user, params, ,suppressed, zone_override, sprd, src))
			if(target && target.z != user.z && istype(src, /obj/item/gun/ballistic) && chambered?.BB)
				balloon_alert(user, "нет прохода для выстрела")
			else
				shoot_with_empty_chamber(user)
			firing = FALSE
			return FALSE
		else
			shoot_live_shot(user, in_range(user, target), target, message, stam_cost)
			if (iteration >= burst_size)
				firing = FALSE
			//см. do_fire: самоуничтожающееся оружие не дочамберивает патрон
			if(QDELETED(src))
				return TRUE
	else
		shoot_with_empty_chamber(user)
		firing = FALSE
		return FALSE
	process_chamber(user)
	update_icon()
	return TRUE

/obj/item/gun/attack(mob/living/M, mob/user)
	if(user.a_intent == INTENT_HARM) //Flogging
		if(bayonet)
			M.attackby(bayonet, user)
			return
		else
			return ..()

/obj/item/gun/attack_obj(obj/O, mob/user)
	if(user.a_intent == INTENT_HARM)
		if(bayonet)
			return O.attackby(bayonet, user)
	return ..()

/obj/item/gun/attackby(obj/item/I, mob/user, params)
	if(user.a_intent == INTENT_HARM)
		return ..()
	else if(istype(I, /obj/item/flashlight/seclite))
		if(!can_flashlight)
			return ..()
		var/obj/item/flashlight/seclite/S = I
		if(!gun_light)
			if(!user.transferItemToLoc(I, src))
				return
			to_chat(user, "<span class='notice'>Вы примкнули [S] в подходящий паз на [src].</span>")
			if(S.on)
				set_light(0)
			set_gun_light(S)
			update_gunlight(user)
			alight = new(src)
			if(loc == user)
				alight.Grant(user)
	else if(istype(I, /obj/item/kitchen/knife))
		var/obj/item/kitchen/knife/K = I
		if(!can_bayonet || !K.bayonet || bayonet) //ensure the gun has an attachment point available, and that the knife is compatible with it.
			return ..()
		if(!user.transferItemToLoc(I, src))
			return
		to_chat(user, "<span class='notice'>Вы примкнули [K] на штыковой наконечник [src].</span>")
		bayonet = K
		update_icon()
	else
		return ..()

/obj/item/gun/screwdriver_act(mob/living/user, obj/item/I)
	. = ..()
	if(.)
		return
	if(!user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return
	if((can_flashlight && gun_light) && (can_bayonet && bayonet)) //give them a choice instead of removing both
		var/list/possible_items = list(gun_light, bayonet)
		var/list/object_choices = list()
		for(var/obj/object in possible_items)
			object_choices += object
		var/obj/item/item_to_remove = tgui_input_list(user, "Выберите, что убрать", "Убрать аксессуар", object_choices)
		if(!item_to_remove || !user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
			return
		return remove_gun_attachment(user, I, item_to_remove)

	else if(gun_light && can_flashlight) //if it has a gun_light and can_flashlight is false, the flashlight is permanently attached.
		return remove_gun_attachment(user, I, gun_light, "unscrewed")

	else if(bayonet && can_bayonet) //if it has a bayonet, and the bayonet can be removed
		return remove_gun_attachment(user, I, bayonet, "unfix")

	else if(pin && user.is_holding(src))
		if(!pin.can_be_extracted(src, user))
			return TRUE
		user.visible_message(span_warning("[user] пытается извлечь [pin] из [src], используя [I]."),
		span_notice("Вы пытаетесь убрать [pin] из [src]. (Это займёт время, [DisplayTimeText(FIRING_PIN_REMOVAL_DELAY)].)"), null, 3)
		if(I.use_tool(src, user, FIRING_PIN_REMOVAL_DELAY, volume = 50))
			if(!pin) //check to see if the pin is still there, or we can spam messages by clicking multiple times during the tool delay
				return
			user.visible_message(span_notice("[pin] извлечён из [src] усилиями [user], разрушаясь в процессе."),
								span_warning("Вы вытащили [pin] при помощи [I], уничтожая его в процессе."), null, 3)
			QDEL_NULL(pin)
			return TRUE

/obj/item/gun/welder_act(mob/living/user, obj/item/I)
	. = ..()
	if(.)
		return
	if(!user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return
	if(pin && user.is_holding(src))
		if(!pin.can_be_extracted(src, user))
			return TRUE
		user.visible_message(span_warning("[user] пытается извлечь [pin] из [src], используя [I]."),
		span_notice("Вы пытаетесь убрать [pin] из [src]. (Это займёт время, [DisplayTimeText(FIRING_PIN_REMOVAL_DELAY)].)"), null, 3)
		if(I.use_tool(src, user, FIRING_PIN_REMOVAL_DELAY, 5, volume = 50))
			if(!pin) //check to see if the pin is still there, or we can spam messages by clicking multiple times during the tool delay
				return
			user.visible_message(span_notice("[pin] разъединён от [src] усилиями [user], плавясь в процессе."),
								span_warning("Вы разъединили [pin] и [src] при помощи [I], плавя его в процессе."), null, 3)
			QDEL_NULL(pin)
			return TRUE

/obj/item/gun/wirecutter_act(mob/living/user, obj/item/I)
	. = ..()
	if(.)
		return
	if(!user.canUseTopic(src, BE_CLOSE, FALSE, NO_TK))
		return
	if(pin && user.is_holding(src))
		if(!pin.can_be_extracted(src, user))
			return TRUE
		user.visible_message(span_warning("[user] пытается извлечь [pin] из [src], используя [I]."),
		span_notice("Вы пытаетесь убрать [pin] из [src]. (Это займёт время, [DisplayTimeText(FIRING_PIN_REMOVAL_DELAY)].)"), null, 3)
		if(I.use_tool(src, user, FIRING_PIN_REMOVAL_DELAY, volume = 50))
			if(!pin) //check to see if the pin is still there, or we can spam messages by clicking multiple times during the tool delay
				return
			user.visible_message(span_notice("[pin] вырван из [src] усилиями [user], кромсаясь в процессе."),
								span_warning("Вы вырвали [pin] из [src] при помощи [I], кромсая его в процессе."), null, 3)
			QDEL_NULL(pin)
			return TRUE

/obj/item/gun/proc/remove_gun_attachment(mob/living/user, obj/item/tool_item, obj/item/item_to_remove, removal_verb)
	if(tool_item)
		tool_item.play_tool_sound(src)
	to_chat(user, span_notice("Вы [removal_verb ? removal_verb : "убрали"] [item_to_remove] из [src]."))
	item_to_remove.forceMove(drop_location())

	if(Adjacent(user) && !issilicon(user))
		user.put_in_hands(item_to_remove)

	if(item_to_remove == bayonet)
		return clear_bayonet()
	else if(item_to_remove == gun_light)
		return clear_gunlight()

/obj/item/gun/proc/clear_bayonet()
	if(!bayonet)
		return
	bayonet = null
	update_appearance()
	return TRUE

/obj/item/gun/proc/clear_gunlight()
	if(!gun_light)
		return
	var/obj/item/flashlight/seclite/removed_light = gun_light
	set_gun_light(null)
	update_gunlight()
	removed_light.update_brightness()
	QDEL_NULL(alight)
	return TRUE

/**
 * Swaps the gun's seclight, dropping the old seclight if it has not been qdel'd.
 *
 * Returns the former gun_light that has now been replaced by this proc.
 * Arguments:
 * * new_light - The new light to attach to the weapon. Can be null, which will mean the old light is removed with no replacement.
 */
/obj/item/gun/proc/set_gun_light(obj/item/flashlight/seclite/new_light)
	// Doesn't look like this should ever happen? We're replacing our old light with our old light?
	if(gun_light == new_light)
		CRASH("Tried to set a new gun light when the old gun light was also the new gun light.")

	. = gun_light

	// If there's an old gun light that isn't being QDELETED, detatch and drop it to the floor.
	if(!QDELETED(gun_light))
		if(gun_light.loc == src)
			gun_light.forceMove(get_turf(src))

	// If there's a new gun light to be added, attach and move it to the gun.
	if(new_light)
		if(new_light.loc != src)
			new_light.forceMove(src)

	gun_light = new_light

/obj/item/gun/proc/toggle_gunlight()
	if(!gun_light)
		return

	var/mob/living/carbon/human/user = usr
	gun_light.on = !gun_light.on
	to_chat(user, "<span class='notice'>Вы [gun_light.on ? "включили":"выключили"] фонарик оружия.</span>")

	playsound(user, 'sound/weapons/empty.ogg', 100, 1)
	update_gunlight(user)
	return

/obj/item/gun/proc/update_gunlight(mob/user = null)
	if(gun_light)
		if(gun_light.on)
			set_light(gun_light.brightness_on, gun_light.flashlight_power, gun_light.light_color)
		else
			set_light(0)
	else
		set_light(0)
	update_icon()
	for(var/X in actions)
		var/datum/action/A = X
		A.UpdateButtons()

/obj/item/gun/proc/get_gunlight_overlay()
	if(!gun_light)
		return
	var/mutable_appearance/flashlight_overlay
	var/state = "[gunlight_state][gun_light.on? "_on":""]"	//Generic state.
	if(gun_light.icon_state in icon_states('icons/obj/guns/flashlights.dmi'))	//Snowflake state?
		state = gun_light.icon_state
	flashlight_overlay = mutable_appearance('icons/obj/guns/flashlights.dmi', state)
	flashlight_overlay.pixel_x = flight_x_offset
	flashlight_overlay.pixel_y = flight_y_offset
	return flashlight_overlay

/obj/item/gun/proc/get_bayonet_overlay()
	if(!bayonet)
		return
	var/mutable_appearance/knife_overlay
	var/state = "bayonet"							//Generic state.
	if(bayonet.icon_state in icon_states('icons/obj/guns/bayonets.dmi'))		//Snowflake state?
		state = bayonet.icon_state
	var/icon/bayonet_icons = 'icons/obj/guns/bayonets.dmi'
	if(bayonet_diagonal == TRUE )
		state = "bayonet_diagonal"
		bayonet_icons = 'modular_splurt/icons/obj/guns/bayonets.dmi'
	knife_overlay = mutable_appearance(bayonet_icons, state)
	knife_overlay.pixel_x = knife_x_offset
	knife_overlay.pixel_y = knife_y_offset
	return knife_overlay

/obj/item/gun/update_overlays()
	. = ..()
	if(gun_light)
		var/mutable_appearance/flashlight_overlay = get_gunlight_overlay()
		if(istype(flashlight_overlay))
			. += flashlight_overlay

	if(bayonet)
		var/mutable_appearance/knife_overlay = get_bayonet_overlay()
		if(istype(knife_overlay))
			. += knife_overlay

/obj/item/gun/item_action_slot_check(slot, mob/user, datum/action/A)
	if(istype(A, /datum/action/item_action/toggle_scope_zoom) && slot != ITEM_SLOT_HANDS)
		return FALSE
	return ..()

/obj/item/gun/proc/handle_suicide(mob/living/carbon/human/user, mob/living/carbon/human/target, params, bypass_timer, time_to_kill = 12 SECONDS)
	if(!ishuman(user) || !ishuman(target))
		return

	if(on_cooldown())
		return

	if(user == target)
		target.visible_message(span_warning("[user] приставил[user.ru_a()] [src] к своему рту, готов[user.ru_aya()] спустить курок..."), \
			span_userdanger("Вы приставили [src] к своему рту, готовые спустить курок..."))
	else
		target.visible_message(span_warning("[user] направляет [src] на голову [target] в готовности спустить курок..."), \
			span_userdanger("[user] направляет [src] на вашу голову, в готовности спустить курок..."))

	busy_action = TRUE

	if(!bypass_timer && (!do_mob(user, target, time_to_kill * mouth_shot_time_multiplier) || user.zone_selected != BODY_ZONE_PRECISE_MOUTH))
		if(user)
			if(user == target)
				user.visible_message(span_notice("[user] решил[user.ru_a()] не стрелять."))
			else if(target && target.Adjacent(user))
				target.visible_message(span_notice("[user] решил[user.ru_a()] пощадить жизнь [target]"), span_notice("[user] решил[user.ru_a()] пощадить вашу жизнь!"))
		busy_action = FALSE
		return

	busy_action = FALSE

	target.visible_message(span_warning("[user] спускает курок!"), span_userdanger("[user] спускает курок!"))

	playsound('sound/weapons/dink.ogg', 30, 1)

	return process_boosted_fire(target, user, 10, null, params, BODY_ZONE_HEAD, getstamcost(user))

/// Выстрел разогнанной пулей. Если курок не сработал (осечка, откат, заговор), пуля в патроннике
/// возвращает исходный урон: иначе разгон переживал отменённый выстрел и копился до следующего.
/obj/item/gun/proc/process_boosted_fire(atom/target, mob/living/user, damage_mult = 1, wound_bonus = null, params = null, zone_override = "", stam_cost = 0)
	var/obj/item/projectile/shot = chambered?.BB
	var/base_damage = shot?.damage
	var/base_wound_bonus = shot?.wound_bonus
	if(shot)
		shot.damage *= damage_mult
		if(!isnull(wound_bonus))
			shot.wound_bonus = wound_bonus
	. = process_fire(target, user, TRUE, params, zone_override, stam_cost = stam_cost)
	if(!. && !QDELETED(shot) && chambered?.BB == shot)
		shot.damage = base_damage
		shot.wound_bonus = base_wound_bonus

// BLUEMOON ADD START
/obj/item/gun/proc/shoot_balls(mob/living/carbon/human/user, mob/living/carbon/human/target)
	if(!ishuman(user) || !ishuman(target))
		return FALSE
	if(!(istype(src, /obj/item/gun/ballistic/shotgun) || istype(src, /obj/item/gun/ballistic/revolver/doublebarrel)) || on_cooldown())
		return FALSE
	var/obj/item/organ/genital/testicles/balls = target.getorganslot(ORGAN_SLOT_TESTICLES)
	if(!istype(balls) || !(balls.is_exposed() || balls.always_accessible))
		return FALSE

	if(user.client)
		var/client/user_cli = user.client
		if(user_cli.prefs.erppref == "No")
			return FALSE
		if(user_cli.prefs.extremeharm == "No")
			to_chat(user, span_warning("Стрелять по яйцам?... Слишком жестоко для меня..."))
			return FALSE
	if(target.client)
		var/client/target_cli = target.client
		if(target_cli.prefs.erppref == "No")
			return FALSE
		if(target_cli.prefs.extremeharm == "No")
			to_chat(user, span_warning("Стрелять по яйцам?... Слишком жестоко для [target.ru_nego()]..."))
			return FALSE
		/* Оставлено на игроков
		if(user != target && target_cli.prefs.nonconpref == "No")
			to_chat(user, span_warning("Стрелять по яйцам?... [capitalize(target.ru_who())] явно не хочет сексуального насилия..."))
			return FALSE
		*/

	if(user == target)
		target.visible_message(span_warning("[user] вдавливает дуло [src] к своим яйцам, в готовности спустить курок..."), \
			span_userdanger("Вы вдавливаете дуло [src] к своим яйцам, в готовности спустить курок..."))
	else
		target.visible_message(span_warning("[user] направляет [src] на яйца [target], в готовности спустить курок..."), \
			span_userdanger("[user] направляет [src] на ваши яйца, в готовности спустить курок..."))

	busy_action = TRUE

	if(!do_mob(user, target, 100) || user.zone_selected != BODY_ZONE_PRECISE_GROIN)
		if(user == target)
			user.visible_message(span_notice("[user] decided not to shoot."))
		else if(target && target.Adjacent(user))
			target.visible_message(span_notice("[user] has decided to spare [target] balls."), span_notice("[user] has decided to spare your balls!"))
		busy_action = FALSE
		return FALSE
	busy_action = FALSE
	target.visible_message(span_warning("[user] спускает курок!"), span_userdanger("[user] спускает курок!"))

	playsound('sound/weapons/dink.ogg', 30, 1)

	var/const/balls_explode_damage = 20
	var/obj/item/projectile/shot = chambered?.BB
	var/chambered_damage_type = shot?.damage_type
	var/chambered_damage = shot ? shot.damage * 3 : 0
	if(!process_boosted_fire(target, user, 3, CANT_WOUND, null, BODY_ZONE_PRECISE_GROIN, getstamcost(user)))
		return FALSE
	if(chambered_damage_type == BRUTE)
		target.emote("realagony")
		target.say("А-А-А-А-А-А!!!", forced = "shoot_balls")
		target.handle_post_sex(chambered_damage*100*(HAS_TRAIT(target, TRAIT_MASO) ? 1 : -1), organ = ORGAN_SLOT_TESTICLES)
		sleep(3)
		target.DefaultCombatKnockdown(300)
		target.Stun(20)
		target.Jitter(100)
		target.blind_eyes(20)
		target.dizziness += 50
		target.confused += 30
		target.stuttering += 30
		var/pain_message = "А-А-А-А-А-А!!! МОИ БУБЕНЦЫ!!!"
		if(chambered_damage > balls_explode_damage)
			pain_message = "А-А-А-А-А-А!!! МОИМ БУБЕНЦАМ КОНЕЦ!!!"
			balls.Remove()
			var/obj/effect/gibspawner/generic/Gibbis = new /obj/effect/gibspawner/generic(get_turf(target))
			Gibbis.gib_mob_type = /mob/living/carbon/human
			Gibbis.gib_mob_species = /datum/species/human
		to_chat(target, span_userdanger(pain_message))

	return TRUE
// BLUEMOON ADD END

/obj/item/gun/proc/unlock() //used in summon guns and as a convience for admins
	if(pin)
		qdel(pin)
	pin = new /obj/item/firing_pin

//Happens before the actual projectile creation
/obj/item/gun/proc/before_firing(atom/target,mob/user)
	return

/////////////
// ZOOMING //
/////////////

/datum/action/item_action/toggle_scope_zoom
	name = "Toggle Scope"
	icon_icon = 'icons/mob/actions/actions_items.dmi'
	button_icon_state = "sniper_zoom"

/datum/action/item_action/toggle_scope_zoom/IsAvailable(silent = FALSE)
	. = ..()
	if(!. && owner)
		var/obj/item/gun/G = target
		G.zoom(owner, owner.dir, FALSE)

/* BLUEMOON DELETE тригер прока zoom() происходит в ui_action_click
/datum/action/item_action/toggle_scope_zoom/Trigger()
	. = ..()
	if(.)
		var/obj/item/gun/G = target
		G.zoom(owner, owner.dir)
*/

/datum/action/item_action/toggle_scope_zoom/Remove(mob/living/L)
	var/obj/item/gun/G = target
	G.zoom(L, L.dir, FALSE)
	return ..()

//item_action/Destroy вычёркивает себя только из списка actions, а ствол держит свои
//экшены ещё и типизированными полями. Если экшен умрёт раньше ствола - ствол ушёл из
//инвентаря мимо dropped(), грант остался на мобе, моб удалился и QDEL_LAZYLIST(actions)
//добрался до экшена первым - живой ствол остаётся единственным держателем трупа
/datum/action/item_action/toggle_scope_zoom/Destroy()
	var/obj/item/gun/gun = target
	if(istype(gun) && gun.azoom == src)
		gun.azoom = null
	return ..()

/datum/action/item_action/toggle_gunlight/Destroy()
	var/obj/item/gun/gun = target
	if(istype(gun) && gun.alight == src)
		gun.alight = null
	return ..()

/datum/action/item_action/toggle_firemode/Destroy()
	var/obj/item/gun/gun = target
	if(istype(gun) && gun.firemode_action == src)
		gun.firemode_action = null
	return ..()

/obj/item/gun/proc/zoom(mob/living/user, direct, forced_zoom)
	if(!(user?.client))
		return

	if(user.get_active_held_item() != src && user.get_inactive_held_item() != src)
		if(zoomed)
			forced_zoom = FALSE
		else
			return

	if(!isnull(forced_zoom))
		if(zoomed == forced_zoom)
			return
		zoomed = forced_zoom
	else
		zoomed = !zoomed

	var/datum/component/scope/scope = GetComponent(/datum/component/scope)
	if(!scope)
		return

	if(zoomed)
		if(!scope.zoom(user))
			zoomed = FALSE
	else
		scope.stop_zooming(user)

/obj/item/gun/handle_atom_del(atom/A)
	if(A == pin)
		pin = null
	if(A == chambered)
		chambered = null
		update_icon()
	if(A == bayonet)
		clear_bayonet()
	if(A == gun_light)
		clear_gunlight()
	return ..()

/obj/item/gun/proc/getinaccuracy(mob/living/user, bonus_spread, stamloss)
	return FALSE		// Replacement TBD: Exponential curved aim instability system.

/*
	if(inaccuracy_modifier == 0)
		return bonus_spread
	var/base_inaccuracy = weapon_weight * 25 * inaccuracy_modifier
	var/aiming_delay = 0 //Otherwise aiming would be meaningless for slower guns such as sniper rifles and launchers.
	if(fire_delay)
		var/penalty = (last_fire + GUN_AIMING_TIME + fire_delay) - world.time
		if(penalty > 0) //Yet we only penalize users firing it multiple times in a haste. fire_delay isn't necessarily cumbersomeness.
			aiming_delay = penalty
	if(SEND_SIGNAL(user, COMSIG_COMBAT_MODE_CHECK, COMBAT_MODE_ACTIVE) || HAS_TRAIT(user, TRAIT_INSANE_AIM)) //To be removed in favor of something less tactless later.
		base_inaccuracy /= 1.5
	if(stamloss > STAMINA_NEAR_SOFTCRIT) //This can null out the above bonus.
		base_inaccuracy *= 1 + (stamloss - STAMINA_NEAR_SOFTCRIT)/(STAMINA_NEAR_CRIT - STAMINA_NEAR_SOFTCRIT)*0.5
	if(HAS_TRAIT(user, TRAIT_POOR_AIM)) //nice shootin' tex
		if(!HAS_TRAIT(user, TRAIT_INSANE_AIM))
			bonus_spread += 25
		else
			//you have both poor aim and insane aim, why?
			bonus_spread += rand(0,50)
	var/mult = max((GUN_AIMING_TIME + aiming_delay + user.last_click_move - world.time)/GUN_AIMING_TIME, -0.5) //Yes, there is a bonus for taking time aiming.
	if(mult < 0) //accurate weapons should provide a proper bonus with negative inaccuracy. the opposite is true too.
		mult *= 1/inaccuracy_modifier
	return max(bonus_spread + (base_inaccuracy * mult), 0) //no negative spread.
*/

/obj/item/gun/proc/getstamcost(mob/living/carbon/user)
	. = recoil
	if(user && !user.has_gravity())
		. = recoil*5

#undef FIRING_PIN_REMOVAL_DELAY
#undef DUALWIELD_PENALTY_EXTRA_MULTIPLIER

/obj/item/gun/proc/get_mod_spread(mob/living/user, bonus_spread, gun_spread)
	if(!user)
		return rand(0, bonus_spread)
	var/list/spread = list("min" = 0, "max" = bonus_spread)
	var/modified = SEND_SIGNAL(user, COMSIG_MOD_GUN_SPREAD, src, spread)
	var/result = rand(spread["min"], spread["max"])
	return modified & MOD_SHOOT_SPREAD_CHANGED ? max(-gun_spread, result) : result

/obj/item/gun/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()
	var/mob/living/thrower = throwingdatum?.thrower
	if(QDELETED(hit_atom) || !isliving(hit_atom) || !thrower || !HAS_TRAIT(thrower, TRAIT_MOD_TOSS_GUN))
		return
	var/mob/living/target = hit_atom
	target.Knockdown(0.5 SECONDS)
	target.apply_damage(max(w_class * MOD_TOSS_GUN_WEIGHT_DAMAGE - throwforce, MOD_TOSS_GUN_MIN_DAMAGE), BRUTE, thrower.zone_selected, wound_bonus = CANT_WOUND)
