/obj/item/light_cycle_baton
	name = "Light Cycle Baton"
	desc = "Компактный жезл со световыми дорожками. Активируйте его в руке, чтобы развернуть светоцикл прямо под собой."
	icon = 'modular_bluemoon/fluffs/icons/light_cycle/light_cycle_baton.dmi'
	icon_state = "light_cycle_baton"
	item_state = "light_cycle_baton"
	lefthand_file = 'modular_bluemoon/fluffs/icons/light_cycle/light_cycle_baton.dmi'
	righthand_file = 'modular_bluemoon/fluffs/icons/light_cycle/light_cycle_baton.dmi'
	w_class = WEIGHT_CLASS_SMALL
	max_integrity = /obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle::max_integrity
	resistance_flags = /obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle::resistance_flags
	var/overdrive = FALSE
	var/glow_enabled = TRUE
	var/stripe_color = COLOR_RED
	var/list/stripe_tint

/obj/item/light_cycle_baton/Initialize(mapload, new_color = COLOR_RED, lit = TRUE)
	. = ..()
	stripe_color = new_color
	glow_enabled = lit
	update_appearance(UPDATE_ICON)

/obj/item/light_cycle_baton/examine(mob/user)
	. = ..()
	. += span_notice("В сложенном виде светоцикл восстанавливает прочность.")
	. += span_notice("<b>Ctrl-клик</b>, чтобы [glow_enabled ? "выключить" : "включить"] подсветку.")
	. += span_notice("<b>Alt-клик</b> для смены цвета полос жезла и светоцикла.")

/obj/item/light_cycle_baton/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, attack_dir, armour_penetration = 0)
	. = ..()
	if(. && !QDELETED(src))
		START_PROCESSING(SSobj, src)

/obj/item/light_cycle_baton/proc/can_configure(mob/user)
	return isliving(user) && user.client && get_atom_on_turf(src, /mob) == user && user.canUseTopic(src, BE_CLOSE, NO_DEXTERY, NO_TK, check_resting = FALSE)

/obj/item/light_cycle_baton/CtrlClick(mob/user)
	if(isturf(loc))
		return ..()
	if(!can_configure(user))
		return FALSE
	glow_enabled = !glow_enabled
	update_baton()
	to_chat(user, span_notice("Вы [glow_enabled ? "включаете" : "выключаете"] подсветку жезла и светоцикла."))
	return TRUE

/obj/item/light_cycle_baton/AltClick(mob/user)
	if(!can_configure(user))
		return ..()
	var/choice = tgui_input_color(user, "Чтобы вернуть исходную палитру, выберите [COLOR_RED].", "Цвет полос светоцикла", stripe_color)
	if(!choice || QDELETED(src) || QDELETED(user) || !can_configure(user) || choice == stripe_color)
		return FALSE
	stripe_color = choice
	update_baton()
	return TRUE

/obj/item/light_cycle_baton/proc/update_baton()
	update_appearance(UPDATE_ICON)
	var/mob/holder = astype(loc, /mob)
	if(holder?.is_holding(src))
		holder.update_inv_hands()
	else
		update_slot_icon()

/obj/item/light_cycle_baton/update_icon_state()
	. = ..()
	icon_state = glow_enabled ? initial(icon_state) : "[initial(icon_state)]_off"
	item_state = icon_state
	stripe_tint = build_circuit_tint(stripe_color)

/obj/item/light_cycle_baton/update_overlays()
	. = ..()
	if(stripe_tint)
		. += mutable_appearance(icon, icon_state, color = stripe_tint)
	if(glow_enabled)
		. += emissive_appearance(icon, "[icon_state]_emissive", offset_spokesman = src)

// Оба хвата находятся в одном DMI. Нечётные индексы рук соответствуют левой руке.
/obj/item/light_cycle_baton/build_worn_icon(default_layer = 0, default_icon_file = null, isinhands = FALSE, femaleuniform = NO_FEMALE_UNIFORM, override_state, style_flags = NONE, use_mob_overlay_icon = TRUE, alpha_mask)
	if(isinhands && !override_state)
		var/mob/holder = astype(loc, /mob)
		var/hand_index = holder?.get_held_index_of_item(src)
		override_state = "[item_state]_[hand_index && !(hand_index % 2) ? "right" : "left"]"
	return ..(default_layer, default_icon_file, isinhands, femaleuniform, override_state, style_flags, use_mob_overlay_icon, alpha_mask)

/obj/item/light_cycle_baton/worn_overlays(isinhands = FALSE, icon_file, used_state, style_flags = NONE)
	. = ..()
	if(!isinhands)
		return
	if(stripe_tint)
		. += mutable_appearance(icon_file, used_state, color = stripe_tint)
	if(glow_enabled)
		. += emissive_appearance(icon_file, "[used_state]_emissive", offset_spokesman = src)

/obj/item/light_cycle_baton/onTransitZ(old_z, new_z)
	. = ..()
	if(!glow_enabled || !SSmapping.max_plane_offset || !new_z || !ismob(loc))
		return
	if(old_z && GET_Z_PLANE_OFFSET(old_z) == GET_Z_PLANE_OFFSET(new_z))
		return
	var/mob/holder = loc
	if(holder.is_holding(src))
		holder.update_inv_hands()

// Сюда попадаем из attack_self после штатной проверки сигнала активации предмета.
/obj/item/light_cycle_baton/interact(mob/user)
	. = ..()
	var/mob/living/driver = user
	if(!istype(driver) || loc != driver || driver.get_active_held_item() != src || !driver.canUseTopic(src))
		return
	var/turf/spot = driver.loc
	if(!istype(spot) || driver.buckled || spot.is_blocked_turf(ignore_atoms = list(driver)))
		to_chat(driver, span_warning("Чтобы развернуть светоцикл, встаньте на свободную клетку."))
		return
	var/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/cycle = new(spot, stripe_color, glow_enabled)
	if(!driver.transferItemToLoc(src, cycle, animated = FALSE))
		qdel(cycle)
		return
	var/datum/component/riding/ride = cycle.GetComponent(/datum/component/riding)
	cycle.setDir(ride.move_dir_for_riding_sprite(driver.dir))
	cycle.obj_integrity = obj_integrity
	cycle.set_overdrive(overdrive)
	transfer_fingerprints_to(cycle)
	// Родитель может высадить водителя даже после успешного buckle_mob.
	if(!cycle.user_buckle_mob(driver, driver) || driver.buckled != cycle)
		driver.put_in_hands(src)
		qdel(cycle)
		return
	cycle.start_transformation()
	qdel(src)

#define LIGHT_CYCLE_SOUND_INTERVAL (0.3 SECONDS)
#define LIGHT_CYCLE_STOP_DELAY (0.4 SECONDS)
#define LIGHT_CYCLE_SOUND_RANGE 7
#define LIGHT_CYCLE_IDLE_RANGE 3

/datum/looping_sound/light_cycle
	mid_sounds = 'modular_bluemoon/fluffs/sound/light_cycle/stay.ogg'
	mid_length = LIGHT_CYCLE_SOUND_INTERVAL
	volume = 30
	var/channel
	var/list/listeners
	var/current_clip
	var/clip_length
	COOLDOWN_DECLARE(motion)

/datum/looping_sound/light_cycle/proc/on_step()
	COOLDOWN_START(src, motion, LIGHT_CYCLE_STOP_DELAY)
	if(!timerid)
		start()
	else if(current_clip == mid_sounds)
		sound_loop()

/datum/looping_sound/light_cycle/on_start()
	channel = SSsounds.reserve_sound_channel(src)
	if(channel)
		return ..()

/datum/looping_sound/light_cycle/get_sound(starttime, _mid_sounds)
	if(!COOLDOWN_TIMELEFT(src, motion))
		clip_length = 5.042 SECONDS
		return mid_sounds
	var/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/cycle = parent
	if(cycle.overdrive)
		clip_length = 7.691 SECONDS
		return 'modular_bluemoon/fluffs/sound/light_cycle/move_fast.ogg'
	clip_length = 6.967 SECONDS
	return 'modular_bluemoon/fluffs/sound/light_cycle/move.ogg'

/datum/looping_sound/light_cycle/play(soundfile, volume_override)
	var/turf/origin = get_turf(parent)
	if(!origin)
		update_listeners(null)
		return
	if(current_clip != soundfile)
		update_listeners(null)
		current_clip = soundfile
	var/idle = soundfile == mid_sounds
	var/hearing_range = idle ? LIGHT_CYCLE_IDLE_RANGE : LIGHT_CYCLE_SOUND_RANGE
	var/list/nearby = get_hearers_in_view(hearing_range, origin, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS)
	if(!length(nearby))
		update_listeners(null)
		return
	// Конечный фрагмент на отдельном канале. Пока он играет, меняем только
	// положение и громкость, чтобы проезжающий мимо двигатель не звучал издалека.
	var/list/current = list()
	var/sound/engine = sound(soundfile)
	var/now = REALTIMEOFDAY
	for(var/mob/listener in nearby)
		if(!listener.client || !listener.can_hear() || isnewplayer(listener))
			continue
		var/datum/weakref/listener_ref = WEAKREF(listener.client)
		var/restart_at = listeners?[listener_ref]
		if(restart_at > now + mid_length / 2)
			engine.status = SOUND_UPDATE
		else
			engine.status = 0
			restart_at = now + clip_length
		// На max_distance громкость уже нулевая. Третий тайл должен оставаться слышимым.
		if(listener.playsound_local(origin, soundfile, volume, FALSE, channel = channel, S = engine, max_distance = idle ? hearing_range + 1 : hearing_range, distance_multiplier = 1))
			current[listener_ref] = restart_at
	update_listeners(current)

/datum/looping_sound/light_cycle/proc/update_listeners(list/current)
	for(var/datum/weakref/listener_ref as anything in listeners)
		if(current?[listener_ref])
			continue
		var/client/listener = listener_ref.resolve()
		if(listener)
			SEND_SOUND(listener, sound(null, channel = channel))
	listeners = current

/datum/looping_sound/light_cycle/on_stop()
	update_listeners(null)
	COOLDOWN_RESET(src, motion)
	current_clip = null
	SSsounds.free_sound_channel(channel)
	channel = null
	return ..()

#undef LIGHT_CYCLE_SOUND_INTERVAL
#undef LIGHT_CYCLE_STOP_DELAY
#undef LIGHT_CYCLE_SOUND_RANGE
#undef LIGHT_CYCLE_IDLE_RANGE

// Десять кадров DMI по одной десятой секунды.
#define LIGHT_CYCLE_TRANSFORM_TIME (1 SECONDS)
#define LIGHT_CYCLE_SEAT_HEIGHT 8
#define LIGHT_CYCLE_NAGA_OFFSET 5
#define LIGHT_CYCLE_FELINE_OFFSET 6
#define LIGHT_CYCLE_WIDE_OFFSET 4
// Между двумя посадками выбираем ближайшую по росту. На середине берём длинную раму.
#define LIGHT_CYCLE_NAGA_WIDE 1.1
#define LIGHT_CYCLE_FELINE_WIDE 1.2
#define LIGHT_CYCLE_LIGHT_PROJECTILE_LIMIT 30
#define LIGHT_CYCLE_THROW_DEFLECTION 20
#define LIGHT_CYCLE_GLITCH_TIME (0.5 SECONDS)
#define LIGHT_CYCLE_TRAIL_HOLD (0.3 SECONDS)
#define LIGHT_CYCLE_TRAIL_FADE (0.3 SECONDS)
#define LIGHT_CYCLE_TRAIL_DURATION (LIGHT_CYCLE_TRAIL_HOLD + LIGHT_CYCLE_TRAIL_FADE)
#define LIGHT_CYCLE_TRAIL_TURN_OFFSET 8
// Смещения оси заднего колеса от центра кадра в пикселях.
#define LIGHT_CYCLE_AXLE_X 22
#define LIGHT_CYCLE_NAGA_AXLE_X 29
#define LIGHT_CYCLE_FELINE_AXLE_X 35
#define LIGHT_CYCLE_AXLE_Y 10

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle
	name = "Light Cycle"
	desc = "Светоцикл! Имеет адаптивную форму и крутой дизайн."
	icon = 'modular_bluemoon/fluffs/icons/light_cycle/light_cycle.dmi'
	icon_state = "light_cycle"
	layer = OBJ_LAYER
	pixel_x = -32
	max_integrity = /mob/living/simple_animal/hostile/asteroid/ice_whelp::maxHealth // Прямо с донатных животных копируем
	resistance_flags = LAVA_PROOF | FIRE_PROOF | FREEZE_PROOF
	buckle_prevents_pull = TRUE
	adjust_rider_height = FALSE
	board_item_type = null
	can_slow_down = FALSE
	can_ollie = FALSE
	spin_on_rebound = FALSE
	var/chassis_state
	var/cycle_animation
	var/transform_timer
	var/overdrive = FALSE
	var/glow_enabled = TRUE
	var/stripe_color = COLOR_RED
	var/list/stripe_tint
	var/list/trail_tint
	var/rear_axle_x = LIGHT_CYCLE_AXLE_X
	var/obj/effect/overlay/light_cycle_trail/trail_head
	var/obj/effect/overlay/light_cycle_trail/trail_end
	var/datum/looping_sound/light_cycle/engine_sound
	COOLDOWN_DECLARE(trail_lifetime)
	COOLDOWN_DECLARE(hit_glitch)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/Initialize(mapload, new_color = COLOR_RED, lit = TRUE)
	. = ..()
	engine_sound = new(src, TRUE)
	chassis_state = initial(icon_state)
	glow_enabled = lit
	var/datum/component/riding/ride = GetComponent(/datum/component/riding)
	for(var/direction in GLOB.cardinals)
		ride.set_vehicle_dir_offsets(direction, initial(pixel_x), 0)
		ride.set_vehicle_dir_layer(direction, OBJ_LAYER)
	set_stripe_color(new_color)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/Destroy()
	QDEL_NULL(engine_sound)
	clear_trail()
	return ..()

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/examine(mob/user)
	. = ..()
	. += span_notice("<b>Alt-клик</b> сидя на светоцикле, сложит его в жезл.")
	. += span_notice("<b>Ctrl-кликом</b> сидя на светоцикле [glow_enabled ? "выключает" : "включает"] подсветку.")

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/proc/can_configure(mob/user)
	return !QDELETED(user) && user.client && user.buckled == src && is_driver(user) && !transform_timer && world.time >= next_crash

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/on_attack_hand(mob/living/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(has_buckled_mobs())
		return TRUE
	return ..()

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/CtrlClick(mob/user)
	if(!is_driver(user))
		return ..()
	if(!can_configure(user) || !user.canUseTopic(src, BE_CLOSE, NO_DEXTERY, NO_TK, check_resting = FALSE))
		return FALSE
	glow_enabled = !glow_enabled
	refresh_trail()
	update_appearance(UPDATE_ICON)
	to_chat(user, span_notice("Вы [glow_enabled ? "включаете" : "выключаете"] подсветку светоцикла."))
	return TRUE

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/proc/set_stripe_color(new_color)
	stripe_color = new_color
	stripe_tint = build_circuit_tint(stripe_color)
	trail_tint = build_circuit_tint(stripe_color, preserve_alpha = TRUE)
	refresh_trail()
	update_appearance(UPDATE_ICON)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/generate_actions()
	. = ..()
	initialize_controller_action_type(/datum/action/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/overdrive, VEHICLE_CONTROL_DRIVE)
	initialize_controller_action_type(/datum/action/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/stripes, VEHICLE_CONTROL_DRIVE)

/datum/action/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle
	icon_icon = 'modular_bluemoon/fluffs/icons/light_cycle/light_cycle_baton.dmi'

/datum/action/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/Destroy()
	vehicle_target = null
	vehicle_ridden_target = null
	return ..()

/datum/action/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/Trigger(trigger_flags)
	if(!..())
		return FALSE
	var/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/cycle = vehicle_ridden_target
	return istype(cycle) && !QDELETED(cycle) && cycle.can_configure(owner)

/datum/action/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/stripes
	name = "Цвет полос светоцикла"
	desc = "Изменить цвет полос, светового следа и жезла."
	button_icon_state = "light_cycle_color"

/datum/action/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/stripes/Trigger(trigger_flags)
	if(!..())
		return FALSE
	var/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/cycle = vehicle_ridden_target
	var/mob/driver = owner
	var/choice = tgui_input_color(driver, "Чтобы вернуть исходную палитру, выберите [COLOR_RED].", "Цвет полос светоцикла", cycle.stripe_color)
	if(!choice || QDELETED(src) || QDELETED(cycle) || owner != driver || vehicle_ridden_target != cycle)
		return FALSE
	if(!cycle.can_configure(driver) || !IsAvailable() || choice == cycle.stripe_color)
		return FALSE
	cycle.set_stripe_color(choice)
	return TRUE

/datum/action/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/overdrive
	name = "Light Cycle Overdrive"
	desc = "Переключить светоцикл между обычной и быстрой ездой. На высокой скорости удар отнимает выносливость. При её нехватке или наезде на человека вы слетите со светоцикла."
	button_icon_state = "light_cycle_speed"

/datum/action/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/overdrive/Grant(mob/grant_to)
	var/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/cycle = vehicle_ridden_target
	button_icon_state = cycle?.overdrive ? "light_cycle_speed_on" : initial(button_icon_state)
	return ..()

/datum/action/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/overdrive/Trigger(trigger_flags)
	if(!..())
		return FALSE
	var/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/cycle = vehicle_ridden_target
	cycle.set_overdrive(!cycle.overdrive)
	button_icon_state = cycle.overdrive ? "light_cycle_speed_on" : initial(button_icon_state)
	UpdateButtons()
	to_chat(owner, span_notice(cycle.overdrive ? "Включён быстрый режим." : "Включён обычный режим."))
	return TRUE

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/proc/set_overdrive(enabled)
	if(overdrive == enabled)
		return
	overdrive = enabled
	if(engine_sound.loop_started && COOLDOWN_TIMELEFT(engine_sound, motion))
		engine_sound.sound_loop()
	configure_board_speed(GetComponent(/datum/component/riding))
	if(!enabled)
		clear_trail()
	update_appearance(UPDATE_ICON)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/configure_board_speed(datum/component/riding/ride)
	. = ..()
	// В обычном режиме ограничиваем скорость бегом. В ускоренном оставляем скорость ховерборда.
	if(!overdrive)
		ride.vehicle_move_delay = max(ride.vehicle_move_delay, CONFIG_GET(number/movedelay/run_delay))

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/driver_move(mob/user, direction)
	// Два внутренних шага по диагонали оставляют одну секцию. При неудаче loc не меняется.
	var/turf/previous = loc
	. = ..()
	if(QDELETED(src) || transform_timer || previous == loc || !has_buckled_mobs())
		return
	if(!isturf(previous) || !isturf(loc) || previous.z != z || get_dist(previous, src) != 1)
		clear_trail()
		return
	engine_sound.on_step()
	if(overdrive)
		extend_trail(previous)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/can_crash(mob/living/rider)
	return overdrive && ..()

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/play_crash_effects()
	// После удара на первом подшаге диагонали отменяем попытку объехать препятствие сбоку.
	if(moving_diagonally == FIRST_DIAG_STEP)
		moving_diagonally = 0
	clear_trail()
	// При ударе во время превращения его таймер не должен сложить светоцикл под водителем.
	if(transform_timer)
		deltimer(transform_timer)
	play_cycle_animation("crash", LIGHT_CYCLE_GLITCH_TIME)
	play_attack_sound(0)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/play_attack_sound(damage_amount, damage_type = BRUTE, damage_flag = 0)
	playsound(src, pick(
		'modular_bluemoon/fluffs/sound/light_cycle/hit_1.ogg',
		'modular_bluemoon/fluffs/sound/light_cycle/hit_2.ogg',
		'modular_bluemoon/fluffs/sound/light_cycle/hit_3.ogg',
		'modular_bluemoon/fluffs/sound/light_cycle/hit_4.ogg',
	), 40, FALSE)

// Секции существуют только в vis_contents. Они не входят в содержимое тайлов и не вызывают пересечения.
/obj/effect/overlay/light_cycle_trail
	name = "light trail"
	icon = 'modular_bluemoon/fluffs/icons/light_cycle/light_cycle_trail.dmi'
	icon_state = "light_cycle_trail"
	layer = BELOW_OBJ_LAYER
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	anchored = TRUE
	density = FALSE
	var/mutable_appearance/trail_glow

/obj/effect/overlay/light_cycle_trail/end
	icon_state = "light_cycle_trail_end"

/obj/effect/overlay/light_cycle_trail/proc/apply_style(obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/cycle)
	color = cycle.trail_tint
	// Стена указывает на ускорение даже без подсветки. Переключаем только маску свечения.
	if(cycle.glow_enabled && !trail_glow)
		trail_glow = emissive_appearance(icon, "[icon_state]_emissive", offset_spokesman = cycle)
		add_floor_overlay(trail_glow)
	else if(!cycle.glow_enabled && trail_glow)
		LAZYREMOVE(update_overlays_on_z, trail_glow)
		cut_overlay(trail_glow)
		trail_glow = null

/obj/effect/overlay/light_cycle_trail/proc/show_segment(direction, offset_x, offset_y)
	if(dir != direction)
		setDir(direction)
	pixel_x = offset_x
	pixel_y = offset_y
	fade_segment(LIGHT_CYCLE_TRAIL_DURATION)

/obj/effect/overlay/light_cycle_trail/proc/fade_segment(remaining)
	var/fade_time = min(remaining, LIGHT_CYCLE_TRAIL_FADE)
	animate(src, alpha = round(255 * fade_time / LIGHT_CYCLE_TRAIL_FADE), time = 0, flags = ANIMATION_END_NOW)
	if(remaining > fade_time)
		animate(time = remaining - fade_time)
	animate(alpha = 0, time = fade_time)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/proc/refresh_trail()
	if(!trail_head)
		return
	// После клиентской анимации секции остаются в vis_contents. Не возвращаем их при перекраске.
	var/remaining = COOLDOWN_TIMELEFT(src, trail_lifetime)
	if(!remaining)
		clear_trail()
		return
	trail_head.apply_style(src)
	trail_head.fade_segment(remaining)
	if(trail_end)
		trail_end.apply_style(src)
		trail_end.fade_segment(remaining)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/proc/extend_trail(turf/previous)
	var/direction = get_dir(previous, src)
	var/previous_direction = trail_head?.dir
	if(!trail_head)
		trail_head = new(null)
		trail_head.apply_style(src)
		add_vis_on_floor(trail_head)
	// Начало полосы лежит в центре холста 96×96. Привязываем его к заднему колесу рамы 96×32.
	var/dx = previous.x - x
	var/dy = previous.y - y
	var/offset_x = 0
	var/offset_y = -world.icon_size
	if(dir == EAST || dir == WEST)
		offset_x = dx * rear_axle_x
	else
		offset_y += dy * LIGHT_CYCLE_AXLE_Y
	trail_head.show_segment(direction, offset_x, offset_y)
	// После остановки или разворота начинаем с одной секции. На повороте дальняя сохраняет прежний курс.
	if(previous_direction && previous_direction != REVERSE_DIR(direction) && COOLDOWN_TIMELEFT(src, trail_lifetime))
		if(!trail_end)
			trail_end = new /obj/effect/overlay/light_cycle_trail/end(null)
			trail_end.apply_style(src)
			add_vis_on_floor(trail_end)
		var/joint_y = offset_y + dy * world.icon_size
		// Только на повороте соединяем узкую проекцию с дальним краем широкой.
		if(!dx && (previous_direction & (EAST | WEST)))
			joint_y -= dy * LIGHT_CYCLE_TRAIL_TURN_OFFSET
		else if(dx && !(previous_direction & (EAST | WEST)))
			joint_y += (previous_direction == NORTH ? 1 : -1) * LIGHT_CYCLE_TRAIL_TURN_OFFSET
		trail_end.show_segment(previous_direction, offset_x + dx * world.icon_size, joint_y)
	else if(trail_end)
		QDEL_NULL(trail_end)
	COOLDOWN_START(src, trail_lifetime, LIGHT_CYCLE_TRAIL_DURATION)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/proc/clear_trail()
	QDEL_NULL(trail_end)
	QDEL_NULL(trail_head)
	COOLDOWN_RESET(src, trail_lifetime)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/AltClick(mob/user)
	if(!is_driver(user))
		return ..()
	if(can_fold(user))
		clear_trail()
		start_transformation(user)
	return TRUE

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/proc/can_fold(mob/living/driver)
	if(!can_configure(driver) || !driver.canUseTopic(src, BE_CLOSE))
		return FALSE
	for(var/index in driver.get_empty_held_indexes())
		if(driver.has_hand_for_held_index(index))
			return TRUE
	to_chat(driver, span_warning("Освободите руку, чтобы забрать жезл."))
	return FALSE

// Общая анимация подогнана под контур каждой рамы. При складывании кадры идут в обратном порядке.
/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/proc/start_transformation(mob/living/folding_driver)
	play_cycle_animation(folding_driver ? "fold" : "deploy", LIGHT_CYCLE_TRANSFORM_TIME, folding_driver)
	playsound(src, folding_driver ? 'modular_bluemoon/fluffs/sound/light_cycle/off.ogg' : 'modular_bluemoon/fluffs/sound/light_cycle/on.ogg', 40, FALSE)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/proc/play_cycle_animation(animation, duration, mob/living/folding_driver)
	engine_sound.stop()
	cycle_animation = animation
	update_appearance(UPDATE_ICON)
	transform_timer = addtimer(CALLBACK(src, PROC_REF(finish_transformation), folding_driver), duration, TIMER_STOPPABLE)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/proc/finish_transformation(mob/living/folding_driver)
	transform_timer = null
	cycle_animation = null
	if(!folding_driver || !can_fold(folding_driver) || !unbuckle_mob(folding_driver))
		engine_sound.start()
		update_appearance(UPDATE_ICON)
		return
	var/obj/item/light_cycle_baton/baton = new(src, stripe_color, glow_enabled)
	baton.obj_integrity = obj_integrity
	if(baton.obj_integrity < baton.max_integrity)
		START_PROCESSING(SSobj, baton)
	baton.overdrive = overdrive
	transfer_fingerprints_to(baton)
	folding_driver.put_in_hands(baton)
	qdel(src)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/post_buckle_mob(mob/living/M)
	. = ..()
	// Родитель может сразу высадить водителя без опорных конечностей.
	if(M.buckled != src)
		return
	move_force = MOVE_FORCE_STRONG
	move_resist = MOVE_FORCE_STRONG
	pull_force = MOVE_FORCE_STRONG
	pulledby?.check_pulling()
	if(datum_flags & DF_ISPROCESSING)
		STOP_PROCESSING(SSobj, src)
	var/side_offset = 0
	var/chassis_icon
	chassis_state = initial(icon_state)
	rear_axle_x = initial(rear_axle_x)
	if(ishuman(M))
		var/mob/living/carbon/human/driver = M
		if(driver.dna?.species && driver.have_tauric_body())
			var/datum/sprite_accessory/taur/body = GLOB.taur_list[driver.dna.features["taur"]]
			switch(body?.taur_mode)
				if(STYLE_SNEK_TAURIC)
					chassis_icon = 'modular_bluemoon/fluffs/icons/light_cycle/light_cycle_naga.dmi'
					chassis_state = "light_cycle_naga"
					side_offset = LIGHT_CYCLE_NAGA_OFFSET
					if(get_size(driver) >= LIGHT_CYCLE_NAGA_WIDE)
						chassis_icon = 'modular_bluemoon/fluffs/icons/light_cycle/light_cycle_naga_120.dmi'
						chassis_state = "light_cycle_naga_120"
						rear_axle_x = LIGHT_CYCLE_NAGA_AXLE_X
						side_offset += LIGHT_CYCLE_WIDE_OFFSET
				if(STYLE_PAW_TAURIC, STYLE_HOOF_TAURIC)
					chassis_icon = 'modular_bluemoon/fluffs/icons/light_cycle/light_cycle_feline.dmi'
					chassis_state = "light_cycle_feline"
					side_offset = LIGHT_CYCLE_FELINE_OFFSET
					if(get_size(driver) >= LIGHT_CYCLE_FELINE_WIDE)
						chassis_icon = 'modular_bluemoon/fluffs/icons/light_cycle/light_cycle_feline_140.dmi'
						chassis_state = "light_cycle_feline_140"
						rear_axle_x = LIGHT_CYCLE_FELINE_AXLE_X
						side_offset += LIGHT_CYCLE_WIDE_OFFSET

	// Сигнал посадки применит новые смещения сразу после этого вызова.
	var/datum/component/riding/ride = GetComponent(/datum/component/riding)
	ride.set_riding_offsets(RIDING_OFFSET_ALL, list(
		TEXT_NORTH = list(0, LIGHT_CYCLE_SEAT_HEIGHT),
		TEXT_SOUTH = list(0, LIGHT_CYCLE_SEAT_HEIGHT),
		TEXT_EAST = list(side_offset, LIGHT_CYCLE_SEAT_HEIGHT),
		TEXT_WEST = list(-side_offset, LIGHT_CYCLE_SEAT_HEIGHT)
	))
	ADD_TRAIT(M, TRAIT_ASHSTORM_IMMUNE, REF(src))
	ADD_TRAIT(M, TRAIT_LAVA_IMMUNE, REF(src))
	icon = chassis_icon || initial(icon)
	update_appearance(UPDATE_ICON)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/post_unbuckle_mob(mob/living/M)
	. = ..()
	REMOVE_TRAIT(M, TRAIT_ASHSTORM_IMMUNE, REF(src))
	REMOVE_TRAIT(M, TRAIT_LAVA_IMMUNE, REF(src))
	if(QDELETED(src))
		return
	move_force = initial(move_force)
	move_resist = initial(move_resist)
	pull_force = initial(pull_force)
	clear_trail()
	COOLDOWN_RESET(engine_sound, motion)
	if(!has_buckled_mobs() && obj_integrity < max_integrity)
		START_PROCESSING(SSobj, src)
	// Высадка отменяет превращение, но при падении водителя доигрываем анимацию удара.
	if(transform_timer && cycle_animation != "crash")
		deltimer(transform_timer)
		return finish_transformation()
	// Сохраняем последнюю форму корпуса до следующей успешной посадки.
	update_appearance(UPDATE_ICON)

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/update_icon_state()
	. = ..()
	// Превращения и удар общие для обоих режимов. Кадры движения выбирает BYOND.
	if(cycle_animation)
		icon_state = "[chassis_state]_[cycle_animation]"
	else if(COOLDOWN_TIMELEFT(src, hit_glitch))
		icon_state = "[chassis_state]_crash"
	else if(!glow_enabled)
		icon_state = "[chassis_state]_off"
	else
		icon_state = overdrive ? "[chassis_state]_overdrive" : chassis_state

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/update_overlays()
	. = ..()
	if(stripe_tint)
		. += mutable_appearance(icon, icon_state, color = stripe_tint)
	if(glow_enabled)
		. += emissive_appearance(icon, "[icon_state]_emissive", offset_spokesman = src)
	if(!has_buckled_mobs())
		return
	var/mutable_appearance/front = mutable_appearance(icon, "[icon_state]_front", ABOVE_MOB_LAYER)
	if(stripe_tint)
		front.add_circuit_tint(stripe_tint)
	. += front
	if(glow_enabled)
		. += emissive_appearance(icon, "[icon_state]_front_emissive", ABOVE_MOB_LAYER, offset_spokesman = src)

// Как у астероидной фауны, мелкие брошенные предметы отскакивают от корпуса.
/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/hitby(atom/movable/hit_by, skipcatch, hitpush, blocked, datum/thrownthing/throwingdatum)
	if(isitem(hit_by) && hit_by.throwforce <= LIGHT_CYCLE_THROW_DEFLECTION)
		visible_message(span_notice("[hit_by] отскакивает от корпуса [src]."))
		return
	return ..()

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/take_damage(damage_amount, damage_type = BRUTE, damage_flag = 0, sound_effect = 1, attack_dir, armour_penetration = 0)
	// Снижаем урон слабых выстрелов только по корпусу, не меняя снаряд и урон водителю.
	if(damage_type != BRUTE && damage_amount < LIGHT_CYCLE_LIGHT_PROJECTILE_LIMIT)
		switch(damage_flag)
			if(BULLET, LASER, ENERGY)
				damage_amount /= 3
	. = ..(damage_amount, damage_type, damage_flag, sound_effect, attack_dir, armour_penetration)
	if(!. || QDELETED(src))
		return
	if(!has_buckled_mobs())
		START_PROCESSING(SSobj, src)
	if(transform_timer || COOLDOWN_TIMELEFT(src, hit_glitch))
		return
	COOLDOWN_START(src, hit_glitch, LIGHT_CYCLE_GLITCH_TIME)
	update_appearance(UPDATE_ICON)
	addtimer(CALLBACK(src, TYPE_PROC_REF(/atom, update_appearance), UPDATE_ICON), LIGHT_CYCLE_GLITCH_TIME)

// Жезл и пустой светоцикл восстанавливаются раз в две секунды, как ледяной щенок.
#define LIGHT_CYCLE_REPAIR_FRACTION 0.025

/obj/item/light_cycle_baton/process()
	obj_integrity = min(max_integrity, obj_integrity + max_integrity * LIGHT_CYCLE_REPAIR_FRACTION)
	if(obj_integrity >= max_integrity)
		return PROCESS_KILL

/obj/vehicle/ridden/scooter/skateboard/hoverboard/light_cycle/process()
	if(has_buckled_mobs())
		return PROCESS_KILL
	obj_integrity = min(max_integrity, obj_integrity + max_integrity * LIGHT_CYCLE_REPAIR_FRACTION)
	if(obj_integrity >= max_integrity)
		return PROCESS_KILL

#undef LIGHT_CYCLE_REPAIR_FRACTION
#undef LIGHT_CYCLE_TRANSFORM_TIME
#undef LIGHT_CYCLE_SEAT_HEIGHT
#undef LIGHT_CYCLE_NAGA_OFFSET
#undef LIGHT_CYCLE_FELINE_OFFSET
#undef LIGHT_CYCLE_WIDE_OFFSET
#undef LIGHT_CYCLE_NAGA_WIDE
#undef LIGHT_CYCLE_FELINE_WIDE
#undef LIGHT_CYCLE_LIGHT_PROJECTILE_LIMIT
#undef LIGHT_CYCLE_THROW_DEFLECTION
#undef LIGHT_CYCLE_GLITCH_TIME
#undef LIGHT_CYCLE_TRAIL_HOLD
#undef LIGHT_CYCLE_TRAIL_FADE
#undef LIGHT_CYCLE_TRAIL_DURATION
#undef LIGHT_CYCLE_TRAIL_TURN_OFFSET
#undef LIGHT_CYCLE_AXLE_X
#undef LIGHT_CYCLE_NAGA_AXLE_X
#undef LIGHT_CYCLE_FELINE_AXLE_X
#undef LIGHT_CYCLE_AXLE_Y
