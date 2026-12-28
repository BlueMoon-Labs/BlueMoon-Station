#define AUTOFIRE_MOUSEUP 0
#define AUTOFIRE_MOUSEDOWN 1

/datum/component/automatic_fire
	var/client/clicker
	var/mob/living/shooter
	var/atom/target
	var/turf/target_loc //For dealing with locking on targets due to BYOND engine limitations (the mouse input only happening when mouse moves).
	var/autofire_stat = AUTOFIRE_STAT_IDLE
	var/mouse_parameters
	var/autofire_shot_delay = 0.3 SECONDS //Time between individual shots.
	var/mouse_status = AUTOFIRE_MOUSEUP //This seems hacky but there can be two MouseDown() without a MouseUp() in between if the user holds click and uses alt+tab, printscreen or similar.
	var/vertical_fire = FALSE
	var/track_shift = FALSE

	COOLDOWN_DECLARE(next_shot_cd)

/datum/component/automatic_fire/Initialize(_autofire_shot_delay)
	. = ..()
	if(!isgun(parent))
		return COMPONENT_INCOMPATIBLE
	var/obj/item/gun = parent
	RegisterSignal(parent, COMSIG_ITEM_EQUIPPED, PROC_REF(wake_up))
	RegisterSignal(parent, COMSIG_GUN_AUTOFIRE_SELECTED, PROC_REF(wake_up))
	RegisterSignal(parent, list(COMSIG_PARENT_PREQDELETED, COMSIG_ITEM_DROPPED, COMSIG_GUN_AUTOFIRE_DESELECTED), PROC_REF(autofire_off))
	if(_autofire_shot_delay)
		autofire_shot_delay = _autofire_shot_delay
	if(ismob(gun.loc))
		var/mob/user = gun.loc
		wake_up(src, user)


/datum/component/automatic_fire/Destroy()
	UnregisterSignal(parent, list(COMSIG_PARENT_PREQDELETED, COMSIG_ITEM_DROPPED, COMSIG_GUN_AUTOFIRE_DESELECTED))
	autofire_off()
	return ..()

/datum/component/automatic_fire/process(delta_time)
	if(!(autofire_stat & AUTOFIRE_STAT_FIRING))
		STOP_PROCESSING(SSprojectiles, src)
		return

	if(!COOLDOWN_FINISHED(src, next_shot_cd))
		return

	process_shot()

/datum/component/automatic_fire/proc/wake_up(datum/source, mob/user, slot)
	SIGNAL_HANDLER

	if(autofire_stat & (AUTOFIRE_STAT_ALERT))
		return //We've updated the firemode. No need for more.
	if(autofire_stat & AUTOFIRE_STAT_FIRING)
		stop_autofiring() //Let's stop shooting to avoid issues.
		return

	var/obj/item/gun/G = parent

	if(iscarbon(user))
		var/mob/living/carbon/shooter = user
		//автоогонь живёт на клиентских MouseDown/MouseUp: ИИ-обезьяне с автоматом
		//вешать его некуда, а прежний код уходил в autofire_on с null-клиентом
		if(shooter.client && shooter.is_holding(parent) && G.fire_select == SELECT_FULLY_AUTOMATIC)
			autofire_on(shooter.client)
		else
			autofire_off()

// There is a gun and there is a user wielding it. The component now waits for the mouse click.
/datum/component/automatic_fire/proc/autofire_on(client/usercli)
	SIGNAL_HANDLER
	if(autofire_stat & (AUTOFIRE_STAT_ALERT|AUTOFIRE_STAT_FIRING))
		return
	if(!usercli?.mob)
		return //без клиента компонент застревал в ALERT с null-стрелком
	autofire_stat = AUTOFIRE_STAT_ALERT
	clicker = usercli
	shooter = clicker.mob
	RegisterSignal(clicker, COMSIG_CLIENT_MOUSEDOWN, PROC_REF(on_mouse_down))
	RegisterSignal(shooter, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(autofire_off))
	if(!QDELETED(shooter))
		UnregisterSignal(shooter, COMSIG_MOB_CLIENT_LOGIN)
	parent.RegisterSignal(src, COMSIG_AUTOFIRE_ONMOUSEDOWN, TYPE_PROC_REF(/obj/item/gun, autofire_bypass_check))
	parent.RegisterSignal(parent, COMSIG_AUTOFIRE_SHOT, TYPE_PROC_REF(/obj/item/gun, do_autofire))


/datum/component/automatic_fire/proc/autofire_off(datum/source)
	SIGNAL_HANDLER
	if(autofire_stat & (AUTOFIRE_STAT_IDLE))
		return
	if(autofire_stat & AUTOFIRE_STAT_FIRING)
		stop_autofiring()

	autofire_stat = AUTOFIRE_STAT_IDLE

	if(!QDELETED(clicker))
		clicker.click_intercept_time = 0 // Allow immediate clicks when switching away from full auto
		UnregisterSignal(clicker, list(COMSIG_CLIENT_MOUSEDOWN, COMSIG_CLIENT_MOUSEUP, COMSIG_CLIENT_MOUSEDRAG))
	mouse_status = AUTOFIRE_MOUSEUP //In regards to the component there's no click anymore to care about.
	clicker = null
	RegisterSignal(shooter, COMSIG_MOB_CLIENT_LOGIN, PROC_REF(on_client_login))
	if(!QDELETED(shooter))
		UnregisterSignal(shooter, COMSIG_MOB_CLIENT_LOGOUT)
	shooter = null
	parent.UnregisterSignal(parent, COMSIG_AUTOFIRE_SHOT)
	parent.UnregisterSignal(src, COMSIG_AUTOFIRE_ONMOUSEDOWN)

/datum/component/automatic_fire/proc/on_client_login(mob/source)
	SIGNAL_HANDLER
	if(!source.client)
		return
	if(source.is_holding(parent))
		autofire_on(source.client)

/datum/component/automatic_fire/proc/on_mouse_down(client/source, atom/_target, turf/location, control, params)
	SIGNAL_HANDLER_DOES_SLEEP
	var/list/modifiers = params2list(params)
	if(LAZYACCESS(modifiers, CTRL_CLICK))
		return
	if(LAZYACCESS(modifiers, MIDDLE_CLICK))
		return
	if(LAZYACCESS(modifiers, ALT_CLICK))
		return
	if(source.mob.throw_mode)
		return
	if(!isturf(source.mob.loc)) //No firing inside lockers and stuff.
		return
	var/vertical_click = modifiers[SHIFT_CLICK] && modifiers[RIGHT_CLICK]
	if((modifiers[SHIFT_CLICK] || modifiers[RIGHT_CLICK]) && (!vertical_click || !shooter.looking_vertically))
		return
	if(!vertical_click && get_dist(source.mob, _target) < 2) //Adjacent clicking.
		return

	if(isnull(location)) //Clicking on a screen object.
		if(!istype(_target, /atom/movable/screen/click_catcher))
			return //If we click and drag on our worn backpack, for example, we want it to open instead.
		_target = params2turf(modifiers["screen-loc"], get_turf(source.eye), source)
		if(!_target)
			CRASH("Failed to get the turf under clickcatcher")

	if(vertical_click)
		if(!shooter.vertical_fire_click(_target, modifiers) || shooter.active_context_menu || shooter.click_intercept || source.click_intercept || _target.IsObscured())
			return
	else if(shooter.looking_vertically && _target.z != shooter.z && istype(parent, /obj/item/gun/ballistic))
		return
	if(SEND_SIGNAL(src, COMSIG_AUTOFIRE_ONMOUSEDOWN, source, _target, location, control, params) & COMPONENT_AUTOFIRE_ONMOUSEDOWN_BYPASS)
		return

	source.click_intercept_time = world.time //From this point onwards Click() will no longer be triggered.

	if(autofire_stat & (AUTOFIRE_STAT_IDLE))
		CRASH("on_mouse_down() called with [autofire_stat] autofire_stat")
	if(autofire_stat & AUTOFIRE_STAT_FIRING)
		stop_autofiring() //This can happen if we click and hold and then alt+tab, printscreen or other such action. MouseUp won't be called then and it will keep autofiring.

	target = _target
	target_loc = get_turf(target)
	mouse_parameters = params
	vertical_fire = vertical_click
	// При клиентском макросе Shift сервер получает модификатор только вместе с событиями мыши.
	track_shift = vertical_fire && ("Shift" in source.keys_held)
	start_autofiring()


//Dakka-dakka
/datum/component/automatic_fire/proc/start_autofiring()
	if(autofire_stat == AUTOFIRE_STAT_FIRING)
		return //Already pew-pewing.
	autofire_stat = AUTOFIRE_STAT_FIRING

	clicker.mouse_override_icon = 'icons/effects/mouse_pointers/weapon_pointer.dmi'
	clicker.mouse_pointer_icon = clicker.mouse_override_icon

	if(mouse_status == AUTOFIRE_MOUSEUP) //See mouse_status definition for the reason for this.
		RegisterSignal(clicker, COMSIG_CLIENT_MOUSEUP, PROC_REF(on_mouse_up))
		mouse_status = AUTOFIRE_MOUSEDOWN

	RegisterSignal(shooter, COMSIG_MOB_SWAP_HANDS, PROC_REF(stop_autofiring))

	if(isgun(parent))
		var/obj/item/gun/shoota = parent
		if(!shoota.on_autofire_start(shooter)) //This is needed because the minigun has a do_after before firing and signals are async.
			stop_autofiring()
			return
	if(autofire_stat != AUTOFIRE_STAT_FIRING)
		return //Things may have changed while on_autofire_start() was being processed, due to do_after's sleep.

	if(!process_shot()) //First shot is processed instantly.
		return //If it fails, such as when the gun is empty, then there's no need to schedule a second shot.

	START_PROCESSING(SSprojectiles, src)
	RegisterSignal(clicker, COMSIG_CLIENT_MOUSEDRAG, PROC_REF(on_mouse_drag))


/datum/component/automatic_fire/proc/on_mouse_up(datum/source, atom/object, turf/location, control, params)
	SIGNAL_HANDLER
	UnregisterSignal(clicker, COMSIG_CLIENT_MOUSEUP)
	mouse_status = AUTOFIRE_MOUSEUP
	if(autofire_stat == AUTOFIRE_STAT_FIRING)
		stop_autofiring()
	return COMPONENT_CLIENT_MOUSEUP_INTERCEPT


/datum/component/automatic_fire/proc/stop_autofiring(datum/source, atom/object, turf/location, control, params)
	SIGNAL_HANDLER
	switch(autofire_stat)
		if(AUTOFIRE_STAT_IDLE, AUTOFIRE_STAT_ALERT)
			return
	STOP_PROCESSING(SSprojectiles, src)
	autofire_stat = AUTOFIRE_STAT_ALERT
	if(clicker)
		clicker.click_intercept_time = 0 // Allow immediate clicks (e.g. right-click to switch weapon mode) after releasing full auto
		clicker.mouse_override_icon = null
		clicker.mouse_pointer_icon = clicker.mouse_override_icon
		UnregisterSignal(clicker, COMSIG_CLIENT_MOUSEDRAG)
	if(!QDELETED(shooter))
		UnregisterSignal(shooter, COMSIG_MOB_SWAP_HANDS)
	target = null
	target_loc = null
	mouse_parameters = null
	vertical_fire = FALSE
	track_shift = FALSE

/datum/component/automatic_fire/proc/on_mouse_drag(client/source, atom/src_object, atom/over_object, turf/src_location, turf/over_location, src_control, over_control, params)
	SIGNAL_HANDLER
	if(isnull(over_location)) //This happens when the mouse is over an inventory or screen object, or on entering deep darkness, for example.
		var/list/modifiers = params2list(params)
		var/new_target = params2turf(modifiers["screen-loc"], get_turf(source.eye), source)
		mouse_parameters = params
		if(!new_target)
			if(QDELETED(target)) //No new target acquired, and old one was deleted, get us out of here.
				stop_autofiring()
				CRASH("on_mouse_drag failed to get the turf under screen object [over_object.type]. Old target was incidentally QDELETED.")
			target = get_turf(target) //If previous target wasn't a turf, let's turn it into one to avoid locking onto a potentially moving target.
			target_loc = target
			CRASH("on_mouse_drag failed to get the turf under screen object [over_object.type]")
		target = new_target
		target_loc = new_target
		return
	target = over_object
	target_loc = get_turf(over_object)
	mouse_parameters = params


/datum/component/automatic_fire/proc/process_shot()
	if(autofire_stat != AUTOFIRE_STAT_FIRING)
		return
	if(QDELETED(target) || get_turf(target) != target_loc) //Target moved or got destroyed since we last aimed.
		target = target_loc //So we keep firing on the emptied tile until we move our mouse and find a new target.
	if(vertical_fire)
		if(!clicker || clicker.mob != shooter || !target || target.z != shooter.looking_holder?.z || shooter.get_active_held_item() != parent)
			stop_autofiring()
			return FALSE
		if("Shift" in clicker.keys_held)
			track_shift = TRUE
		else if(track_shift)
			stop_autofiring()
			return FALSE
	else if(shooter.looking_vertically && target?.z != shooter.z && istype(parent, /obj/item/gun/ballistic))
		stop_autofiring()
		return FALSE
	else if(get_dist(shooter, target) <= 0)
		target = get_step(shooter, shooter.dir) //Shoot in the direction faced if the mouse is on the same tile as we are.
		target_loc = target
	if(shooter.incapacitated() || !CHECK_MOBILITY(shooter, MOBILITY_USE))
		if(vertical_fire)
			stop_autofiring()
		return FALSE
	else if(!in_view_range(shooter, target))
		stop_autofiring() //Elvis has left the building.
		return FALSE
	shooter.face_atom(target)
	COOLDOWN_START(src, next_shot_cd, autofire_shot_delay)
	if(SEND_SIGNAL(parent, COMSIG_AUTOFIRE_SHOT, target, shooter, mouse_parameters) & COMPONENT_AUTOFIRE_SHOT_SUCCESS)
		return TRUE
	stop_autofiring()
	return FALSE

// Gun procs.
/obj/item/gun/proc/on_autofire_start(mob/living/shooter)
	if(!can_shoot(shooter) || !can_trigger_gun(shooter) || semicd)
		return FALSE
	var/obj/item/bodypart/other_hand = shooter.has_hand_for_held_index(shooter.get_inactive_hand_index())
	if (!(HAS_TRAIT(shooter, TRAIT_AKIMBO)))
		if(weapon_weight == WEAPON_HEAVY && (shooter.get_inactive_held_item() || !other_hand))
			to_chat(shooter, "<span class='warning'>Для стрельбы из [src] нужны обе руки!</span>")
			return FALSE
	return TRUE


/obj/item/gun/proc/autofire_bypass_check(datum/source, client/clicker, atom/target, turf/location, control, params)
	SIGNAL_HANDLER
	if(clicker.mob.get_active_held_item() != src)
		return COMPONENT_AUTOFIRE_ONMOUSEDOWN_BYPASS


/obj/item/gun/proc/do_autofire(datum/source, atom/target, mob/living/shooter, params)
	SIGNAL_HANDLER_DOES_SLEEP
	if(!can_shoot())
		shoot_with_empty_chamber(shooter)
		return NONE
	var/obj/item/gun/akimbo_gun = shooter.get_inactive_held_item()
	var/bonus_spread = 0
	var/vertical_shot = target && target.z != shooter.z && istype(src, /obj/item/gun/ballistic)
	if(vertical_shot && !istype(akimbo_gun, /obj/item/gun/ballistic))
		akimbo_gun = null
	if(istype(akimbo_gun) && weapon_weight < WEAPON_MEDIUM && shooter.a_intent == INTENT_HARM && !HAS_TRAIT(shooter, TRAIT_MOD_NO_AKIMBO))
		if(akimbo_gun.weapon_weight < WEAPON_MEDIUM && akimbo_gun.can_trigger_gun(shooter))
			if(HAS_TRAIT(shooter, TRAIT_AKIMBO))
				bonus_spread = 20
			else
				bonus_spread = dual_wield_spread
			addtimer(CALLBACK(akimbo_gun, TYPE_PROC_REF(/obj/item/gun, fire_offhand), target, shooter, params, bonus_spread, 0, vertical_shot), 1)
	var/success = process_fire(target, shooter, TRUE, params, null, bonus_spread)
	if(vertical_shot && !success)
		return NONE
	return COMPONENT_AUTOFIRE_SHOT_SUCCESS //All is well, we can continue shooting.
#undef AUTOFIRE_MOUSEUP
#undef AUTOFIRE_MOUSEDOWN
