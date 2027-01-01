// Баланс езды и столкновений адаптирован из /tg/station, ревизия ef0a4616bc974cdd5b6eb056de9d5aeeebe3b09f.
#define SKATEBOARD_WALK_SLOWDOWN 0.6
#define SKATEBOARD_CRASH_STAMINA_MULTIPLIER 6
#define SKATEBOARD_CRASH_STAMINA_THRESHOLD 100

/obj/vehicle/ridden/scooter
	name = "scooter"
	desc = "A fun way to get around."
	icon_state = "scooter"
	// У транспорта с сиденьем высоту уже задают смещения компонента езды.
	var/adjust_rider_height = TRUE

/obj/vehicle/ridden/scooter/Initialize(mapload)
	. = ..()
	var/datum/component/riding/D = LoadComponent(/datum/component/riding)
	D.set_riding_offsets(RIDING_OFFSET_ALL, list(TEXT_NORTH = list(0), TEXT_SOUTH = list(-2), TEXT_EAST = list(0), TEXT_WEST = list( 2)))


/obj/vehicle/ridden/scooter/wrench_act(mob/living/user, obj/item/I)
	to_chat(user, "<span class='notice'>Вы начинаете снимать руль...</span>")
	if(I.use_tool(src, user, 40, volume=50))
		var/obj/vehicle/ridden/scooter/skateboard/S = new(drop_location())
		new /obj/item/stack/rods(drop_location(), 2)
		to_chat(user, "<span class='notice'>Вы снимаете руль с '[src]'.</span>")
		if(has_buckled_mobs())
			var/mob/living/carbon/H = buckled_mobs[1]
			unbuckle_mob(H)
			S.buckle_mob(H)
		qdel(src)
	return TRUE

/obj/vehicle/ridden/scooter/Moved()
	. = ..()
	if(!adjust_rider_height)
		return
	for(var/m in buckled_mobs)
		var/mob/living/buckled_mob = m
		if(buckled_mob.get_num_supporting_limbs(FALSE) > 0)
			buckled_mob.pixel_y = 5
		else
			buckled_mob.pixel_y = -4

/obj/vehicle/ridden/scooter/buckle_mob(mob/living/M, force = 0, check_loc = 1)
	if(!istype(M))
		return FALSE
	if(M.get_num_supporting_limbs() < 2 && M.get_num_arms() <= 0)
		to_chat(M, span_warning("Ваше тело не позволяет ездить на [src]."))
		return FALSE
	. = ..()

/obj/vehicle/ridden/scooter/skateboard
	name = "improvised skateboard"
	desc = "An unfinished scooter which can only barely be called a skateboard. It's still rideable, but probably unsafe. Looks like you'll need to add a few rods to make handlebars."
	icon_state = "skateboard"
	density = FALSE
	arms_required = 0
	var/datum/effect_system/spark_spread/sparks
	///Whether the board is currently grinding
	var/grinding = FALSE
	///Stores the time of the last crash plus a short cooldown, affects availability and outcome of certain actions
	var/next_crash
	///Stores the default icon state
	var/board_icon = "skateboard"
	///The handheld item counterpart for the board
	var/board_item_type = /obj/item/melee/skateboard
	///Stamina drain multiplier
	var/instability = 10
	// Базовая задержка движения до улучшений и безопасного режима.
	var/board_move_delay = 1.5
	// Ходьба замедляет доску, но защищает от столкновений.
	var/can_slow_down = TRUE
	var/can_ollie = TRUE
	var/spin_on_rebound = TRUE

/obj/vehicle/ridden/scooter/skateboard/Initialize(mapload)
	. = ..()
	var/datum/component/riding/D = LoadComponent(/datum/component/riding)
	configure_board_speed(D)
	D.set_vehicle_dir_layer(SOUTH, ABOVE_MOB_LAYER)
	D.set_vehicle_dir_layer(NORTH, OBJ_LAYER)
	D.set_vehicle_dir_layer(EAST, OBJ_LAYER)
	D.set_vehicle_dir_layer(WEST, OBJ_LAYER)
	if(can_ollie)
		sparks = new
		sparks.set_up(1, 0, src)
		sparks.attach(src)

/obj/vehicle/ridden/scooter/skateboard/proc/configure_board_speed(datum/component/riding/ride)
	ride.vehicle_move_delay = board_move_delay
	ride.walk_move_delay = can_slow_down ? SKATEBOARD_WALK_SLOWDOWN : 0

/obj/vehicle/ridden/scooter/skateboard/examine(mob/user)
	. = ..()
	if(can_slow_down)
		. += span_notice("В режиме ходьбы вы едете медленнее и можете безопасно упираться в препятствия.")

/obj/vehicle/ridden/scooter/skateboard/Destroy()
	if(sparks)
		QDEL_NULL(sparks)
	. = ..()

/obj/vehicle/ridden/scooter/skateboard/relaymove()
	if (grinding || world.time < next_crash)
		return FALSE
	return ..()

/obj/vehicle/ridden/scooter/skateboard/generate_actions()
	. = ..()
	if(can_ollie)
		initialize_controller_action_type(/datum/action/vehicle/ridden/scooter/skateboard/ollie, VEHICLE_CONTROL_DRIVE)

/obj/vehicle/ridden/scooter/skateboard/post_buckle_mob(mob/living/M)//allows skateboards to be non-dense but still allows 2 skateboarders to collide with each other
	density = TRUE
	return ..()

/obj/vehicle/ridden/scooter/skateboard/post_unbuckle_mob(mob/living/M)
	if(!has_buckled_mobs())
		density = FALSE
	return ..()

/obj/vehicle/ridden/scooter/skateboard/proc/can_crash(mob/living/rider)
	return world.time >= next_crash && !(can_slow_down && rider.m_intent == MOVE_INTENT_WALK)

/obj/vehicle/ridden/scooter/skateboard/proc/play_crash_effects()
	playsound(src, 'sound/effects/bang.ogg', 40, TRUE)

/obj/vehicle/ridden/scooter/skateboard/Bump(atom/A)
	. = ..()
	if(QDELETED(src) || !A?.density || !has_buckled_mobs())
		return
	var/mob/living/rider = buckled_mobs[1]
	if(!can_crash(rider))
		return

	next_crash = world.time + 1 SECONDS
	rider.adjustStaminaLoss(instability * SKATEBOARD_CRASH_STAMINA_MULTIPLIER)
	play_crash_effects()
	if(!iscarbon(rider) || rider.getStaminaLoss() >= SKATEBOARD_CRASH_STAMINA_THRESHOLD || grinding || iscarbon(A))
		var/atom/throw_target = get_edge_target_turf(rider, pick(GLOB.cardinals))
		unbuckle_mob(rider)
		rider.throw_at(throw_target, 3, 2)
		var/head_slot = rider.get_item_by_slot(ITEM_SLOT_HEAD)
		if(!head_slot || !(istype(head_slot, /obj/item/clothing/head/helmet) || istype(head_slot, /obj/item/clothing/head/hardhat)))
			rider.adjustOrganLoss(ORGAN_SLOT_BRAIN, 5)
			rider.updatehealth()
		visible_message(span_danger("[src] врезается в [A], посылая [rider] в полёт!"))
		rider.Knockdown(8 SECONDS)
		if(iscarbon(A))
			var/mob/living/carbon/victim = A
			victim.Knockdown(grinding ? 8 SECONDS : 4 SECONDS)
	else
		var/backdir = turn(dir, 180)
		vehicle_move(backdir)
		if(spin_on_rebound)
			rider.spin(4, 1)

///Moves the vehicle forward and if it lands on a table, repeats
/obj/vehicle/ridden/scooter/skateboard/proc/grind()
	if(!can_ollie)
		return
	vehicle_move(dir)
	if(has_buckled_mobs() && locate(/obj/structure/table) in loc.contents)
		var/mob/living/L = buckled_mobs[1]
		L.adjustStaminaLoss(instability*0.5)
		if (L.getStaminaLoss() >= 100)
			playsound(src, 'sound/effects/bang.ogg', 20, TRUE)
			unbuckle_mob(L)
			var/atom/throw_target = get_edge_target_turf(src, pick(GLOB.cardinals))
			L.throw_at(throw_target, 2, 2)
			visible_message("<span class='danger'>[L] теряет [L.ru_ego()] положение на транспорте под собой и падает!</span>")
			L.Knockdown(40)
			grinding = FALSE
			icon_state = board_icon
			return
		else
			playsound(src, 'sound/vehicles/skateboard_roll.ogg', 50, TRUE)
			if(prob (25))
				sparks.start() //the most radical way to start plasma fires
			addtimer(CALLBACK(src, PROC_REF(grind)), 2)
			return
	else
		grinding = FALSE
		icon_state = board_icon

/obj/vehicle/ridden/scooter/skateboard/MouseDrop(atom/over_object)
	. = ..()
	if(!board_item_type)
		return
	var/mob/living/carbon/M = usr
	if(!istype(M) || M.incapacitated() || !Adjacent(M))
		return
	if(has_buckled_mobs() && over_object == M)
		to_chat(M, "<span class='warning'>Вы не можете поднять его, когда на нем кто-то сидит.</span>")
		return
	if(over_object == M)
		var/obj/item/melee/skateboard/board = new board_item_type(get_turf(M))
		var/datum/component/riding/riding = GetComponent(/datum/component/riding)
		board.board_move_delay = riding.vehicle_move_delay
		board.speed_potion_move_delay = riding.speed_potion_move_delay
		if(obj_flags & SPEED_POTION_EFFECT)
			board.obj_flags |= SPEED_POTION_EFFECT
			board.add_atom_colour(atom_colours?[FIXED_COLOUR_PRIORITY], FIXED_COLOUR_PRIORITY)
		M.put_in_hands(board)
		qdel(src)

/obj/vehicle/ridden/scooter/skateboard/pro
	name = "skateboard"
	desc = "A RaDSTORMz brand professional skateboard. Looks a lot more stable than the average board."
	icon_state = "skateboard2"
	board_icon = "skateboard2"
	board_item_type = /obj/item/melee/skateboard/pro
	instability = 6
	board_move_delay = 1

/obj/vehicle/ridden/scooter/skateboard/hoverboard
	name = "hoverboard"
	desc = "A blast from the past, so retro!"
	board_item_type = /obj/item/melee/skateboard/hoverboard
	instability = 3
	icon_state = "hoverboard_red"
	board_icon = "hoverboard_red"
	board_move_delay = 1

/obj/vehicle/ridden/scooter/skateboard/hoverboard/screwdriver_act(mob/living/user, obj/item/I)
	return FALSE

/obj/vehicle/ridden/scooter/skateboard/hoverboard/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/rods))
		return
	else
		return ..()

/obj/vehicle/ridden/scooter/skateboard/hoverboard/admin
	name = "\improper Board Of Directors"
	desc = "The engineering complexity of a spaceship concentrated inside of a board. Just as expensive, too."
	board_item_type = /obj/item/melee/skateboard/hoverboard/admin
	instability = -6
	icon_state = "hoverboard_nt"
	board_icon = "hoverboard_nt"

// Длительность трека в секундах для синхронизации новых слушателей.
#define FLYING_CARPET_MUSIC_LENGTH 49.388844

/obj/vehicle/ridden/scooter/skateboard/hoverboard/flying_carpet
	name = "flying carpet"
	desc = "Ковёр с золотистым узором. Плавно парит над полом, когда на нём едут."
	icon_state = "flying_carpet"
	board_icon = "flying_carpet"
	layer = OBJ_LAYER
	board_item_type = /obj/item/melee/skateboard/hoverboard/flying_carpet
	var/music_channel
	var/music_update_timer
	var/music_start_time
	// Слабые ссылки на клиентов и последняя отправленная громкость для каждого.
	var/list/music_listeners
	var/music_enabled = FALSE

/obj/vehicle/ridden/scooter/skateboard/hoverboard/flying_carpet/Initialize(mapload)
	. = ..()
	var/datum/component/riding/riding = GetComponent(/datum/component/riding)
	riding.set_vehicle_dir_layer(SOUTH, OBJ_LAYER)
	riding.set_riding_offsets(RIDING_OFFSET_ALL, list(TEXT_NORTH = list(0), TEXT_SOUTH = list(0), TEXT_EAST = list(0), TEXT_WEST = list(2)))

/obj/vehicle/ridden/scooter/skateboard/hoverboard/flying_carpet/Destroy()
	stop_carpet_music()
	return ..()

/obj/vehicle/ridden/scooter/skateboard/hoverboard/flying_carpet/generate_actions()
	. = ..()
	initialize_controller_action_type(/datum/action/vehicle/ridden/scooter/skateboard/toggle_carpet_music, VEHICLE_CONTROL_DRIVE)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/flying_carpet/post_buckle_mob(mob/living/M)
	. = ..()
	if(M.buckled != src)
		return
	for(var/atom/movable/riding_atom in list(src, M))
		animate(riding_atom, pixel_z = 4, time = 1 SECONDS, loop = -1, easing = SINE_EASING, flags = ANIMATION_RELATIVE, tag = "flying_carpet")
		animate(pixel_z = -4, time = 1 SECONDS, easing = SINE_EASING, flags = ANIMATION_RELATIVE)
	RegisterSignal(M, COMSIG_MOB_CLIENT_LOGIN, PROC_REF(start_carpet_music))
	RegisterSignal(M, COMSIG_MOB_CLIENT_LOGOUT, PROC_REF(stop_carpet_music))
	if(M.client)
		start_carpet_music()

/obj/vehicle/ridden/scooter/skateboard/hoverboard/flying_carpet/post_unbuckle_mob(mob/living/M)
	var/datum/action/music_action = LAZYACCESSASSOC(occupant_actions, M, /datum/action/vehicle/ridden/scooter/skateboard/toggle_carpet_music)
	UnregisterSignal(M, list(COMSIG_MOB_CLIENT_LOGIN, COMSIG_MOB_CLIENT_LOGOUT))
	stop_carpet_music()
	animate(src, tag = "flying_carpet")
	animate(M, tag = "flying_carpet")
	. = ..()
	qdel(music_action)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/flying_carpet/proc/start_carpet_music()
	SIGNAL_HANDLER
	if(!music_enabled || music_channel)
		return
	music_channel = SSsounds.reserve_sound_channel(src)
	if(!music_channel)
		return
	music_start_time = REALTIMEOFDAY
	music_update_timer = addtimer(CALLBACK(src, PROC_REF(update_carpet_music)), 0.25 SECONDS, TIMER_STOPPABLE | TIMER_LOOP | TIMER_DELETE_ME)
	update_carpet_music()

/obj/vehicle/ridden/scooter/skateboard/hoverboard/flying_carpet/proc/stop_carpet_music()
	SIGNAL_HANDLER
	if(!music_channel)
		return
	deltimer(music_update_timer)
	music_update_timer = null
	for(var/datum/weakref/listener_ref as anything in music_listeners)
		stop_carpet_music_for(listener_ref)
	music_listeners = null
	SSsounds.free_sound_channel(music_channel)
	music_channel = null
	music_start_time = null

/obj/vehicle/ridden/scooter/skateboard/hoverboard/flying_carpet/proc/stop_carpet_music_for(datum/weakref/listener_ref)
	var/client/listener = listener_ref.resolve()
	if(listener)
		SEND_SOUND(listener, sound(null, repeat = FALSE, wait = FALSE, channel = music_channel))

/obj/vehicle/ridden/scooter/skateboard/hoverboard/flying_carpet/proc/update_carpet_music()
	if(!music_channel)
		return
	var/list/current_listeners
	var/sound/track
	for(var/mob/listener in get_hearers_in_view(3, src, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS))
		var/client/listener_client = listener.client
		var/datum/preferences/listener_prefs = listener_client?.prefs
		if(!(listener_prefs?.toggles & SOUND_INSTRUMENTS) || !listener.can_hear())
			continue
		var/volume = CEILING(listener_prefs.get_sound_volume("instruments") * 0.5, 1)
		if(volume <= 0)
			continue
		var/datum/weakref/listener_ref = WEAKREF(listener_client)
		var/previous_volume = music_listeners?[listener_ref]
		LAZYSET(current_listeners, listener_ref, volume)
		if(isnull(previous_volume))
			if(!track)
				track = sound('sound/vehicles/indian_meme_song.ogg', repeat = TRUE, wait = FALSE, channel = music_channel)
				var/elapsed_seconds = jukebox_catchup_seconds(music_start_time)
				track.offset = elapsed_seconds - FLOOR(elapsed_seconds, FLYING_CARPET_MUSIC_LENGTH)
			track.volume = volume
			SEND_SOUND(listener_client, track)
		else if(previous_volume != volume)
			listener.set_sound_channel_volume(music_channel, volume)
	for(var/datum/weakref/listener_ref as anything in music_listeners)
		if(!current_listeners?[listener_ref])
			stop_carpet_music_for(listener_ref)
	music_listeners = current_listeners

#undef FLYING_CARPET_MUSIC_LENGTH

//CONSTRUCTION
/obj/item/scooter_frame
	name = "scooter frame"
	desc = "A metal frame for building a scooter. Looks like you'll need to add some metal to make wheels."
	icon = 'icons/obj/vehicles.dmi'
	icon_state = "scooter_frame"
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/scooter_frame/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/sheet/metal))
		if(!I.tool_start_check(user, amount=5))
			return
		to_chat(user, "<span class='notice'>Вы начинаете добавлять колеса к '[src]'.</span>")
		if(I.use_tool(src, user, 80, volume=50, amount=5))
			to_chat(user, "<span class='notice'>Вы заканчиваете работать над колёсами для '[src]'.</span>")
			new /obj/vehicle/ridden/scooter/skateboard(user.loc)
			qdel(src)
	else
		return ..()

/obj/item/scooter_frame/wrench_act(mob/living/user, obj/item/I)
	to_chat(user, "<span class='notice'>Вы разбираете '[src]'.</span>")
	new /obj/item/stack/rods(drop_location(), 10)
	I.play_tool_sound(src)
	qdel(src)
	return TRUE

/obj/vehicle/ridden/scooter/skateboard/attackby(obj/item/I, mob/user, params)
	if(istype(I, /obj/item/stack/rods))
		if(!I.tool_start_check(user, amount=2))
			return
		to_chat(user, "<span class='notice'>Вы начинаете делать руль для '[src]'.</span>")
		if(I.use_tool(src, user, 25, volume=50, amount=2))
			to_chat(user, "<span class='notice'>Вы добавляете стержни к '[src]', таким образом создавая руль.</span>")
			var/obj/vehicle/ridden/scooter/S = new(loc)
			if(has_buckled_mobs())
				var/mob/living/carbon/H = buckled_mobs[1]
				unbuckle_mob(H)
				S.buckle_mob(H)
			qdel(src)
	else
		return ..()

/obj/vehicle/ridden/scooter/skateboard/screwdriver_act(mob/living/user, obj/item/I)
	if(..())
		return TRUE
	to_chat(user, "<span class='notice'>Используя отвёртку, вы снимаете колёса и разбираете '[src]'...</span>")
	if(I.use_tool(src, user, 20, volume=50))
		to_chat(user, "<span class='notice'>Вы раскладывате колеса с '[src]'.</span>")
		new /obj/item/stack/sheet/metal(drop_location(), 5)
		new /obj/item/scooter_frame(drop_location())
		if(has_buckled_mobs())
			var/mob/living/carbon/H = buckled_mobs[1]
			unbuckle_mob(H)
		qdel(src)
	return TRUE

/obj/vehicle/ridden/scooter/skateboard/wrench_act(mob/living/user, obj/item/I)
	return

//Wheelys
/obj/vehicle/ridden/scooter/wheelys
	name = "Wheely-Heels"
	desc = "Uses patented retractable wheel technology. Never sacrifice speed for style - not that this provides much of either."
	icon = null
	density = FALSE
	arms_required = 0

/obj/vehicle/ridden/scooter/wheelys/Initialize(mapload)
	. = ..()
	var/datum/component/riding/D = LoadComponent(/datum/component/riding)
	D.vehicle_move_delay = 1
	D.set_vehicle_dir_layer(SOUTH, ABOVE_MOB_LAYER)
	D.set_vehicle_dir_layer(NORTH, OBJ_LAYER)
	D.set_vehicle_dir_layer(EAST, OBJ_LAYER)
	D.set_vehicle_dir_layer(WEST, OBJ_LAYER)

/obj/vehicle/ridden/scooter/wheelys/post_unbuckle_mob(mob/living/M)
	if(!has_buckled_mobs())
		to_chat(M, "<span class='notice'>Вы возвращаете колеса Wheely-Heel на место..</span>")
		moveToNullspace()
	return ..()

/obj/vehicle/ridden/scooter/wheelys/post_buckle_mob(mob/living/M)
	to_chat(M, "<span class='notice'>Вы вытаскиваете колеса Wheely-Heel.</span>")
	return ..()

/obj/vehicle/ridden/scooter/wheelys/Bump(atom/A)
	. = ..()
	if(A.density && has_buckled_mobs())
		var/mob/living/H = buckled_mobs[1]
		var/atom/throw_target = get_edge_target_turf(H, pick(GLOB.cardinals))
		unbuckle_mob(H)
		H.throw_at(throw_target, 4, 3)
		H.DefaultCombatKnockdown(30)
		H.adjustStaminaLoss(30)
		var/head_slot = H.get_item_by_slot(ITEM_SLOT_HEAD)
		if(!head_slot || !(istype(head_slot,/obj/item/clothing/head/helmet) || istype(head_slot,/obj/item/clothing/head/hardhat)))
			H.adjustOrganLoss(ORGAN_SLOT_BRAIN, 1)
			H.updatehealth()
		visible_message("<span class='danger'>[src] врезается в [A], посылая [H] в полёт!</span>")
		playsound(src, 'sound/effects/bang.ogg', 50, 1)

#undef SKATEBOARD_WALK_SLOWDOWN
#undef SKATEBOARD_CRASH_STAMINA_MULTIPLIER
#undef SKATEBOARD_CRASH_STAMINA_THRESHOLD
