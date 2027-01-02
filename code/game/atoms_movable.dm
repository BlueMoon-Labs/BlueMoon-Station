/atom/movable
	layer = OBJ_LAYER
	glide_size = 8
	SET_APPEARANCE_FLAGS(TILE_BOUND | PIXEL_SCALE)
	var/last_move = null
	var/anchored = FALSE
	// Ниже - переменные, которые раньше стояли на /atom и потому лежали в каждом из полутора
	// миллионов турфов, где не значат ничего. Ни цены в вендомате, ни ИИ-контроллера у турфа
	// быть не может; компилятор проверяет это за нас - обращение к ним через /atom-типизированную
	// переменную теперь просто не собирается.
	///Price of an item in a vending machine, overriding the base vending machine price. Define in terms of paycheck defines as opposed to raw numbers.
	var/custom_price = 25
	///Price of an item in a vending machine, overriding the premium vending machine price. Define in terms of paycheck defines as opposed to raw numbers.
	var/custom_premium_price = 100
	///AI controller that controls this atom. type on init, then turned into an instance during runtime
	var/datum/ai_controller/ai_controller
	///all of this atom's HUD (med/sec, etc) images. Associative list of the form: list(hud category = hud image or images for that category).
	///most of the time hud category is associated with a single image, sometimes its associated with a list of images.
	///not every hud in this list is actually used.
	var/list/image/hud_list = null
	///HUD images that this atom can provide.
	var/list/hud_possible
	/// Атом-худы, в которых атом числится значком
	var/list/datum/atom_hud/hud_memberships
	/// Группа z, по которой худы раздают значки атома (get_hud_z_group). null - ещё не считали
	var/hud_z_group
	///Proximity monitor associated with this atom
	var/datum/proximity_monitor/proximity_monitor
	/// Датумы связных кластеров, в которые входит этот атом. Стоят на движимом, а не на /atom:
	/// членами кластера бывают только движимые (Refresh() перебирает contents турфа как
	/// /atom/movable и слушает COMSIG_MOVABLE_MOVED), а слот на каждом турфе мира стоит мегабайты.
	var/list/datum/merger/mergers
	/// Доля материалов, которую атом отдаёт при переплавке. Стоит на движимом: у турфа
	/// пользовательских материалов не бывает.
	var/material_modifier = 1
	//List of datums orbiting this atom
	var/datum/component/orbiter/orbiters
	///Reference to atom being orbited
	var/atom/movable/orbit_target
	var/datum/wires/wires = null
	/// Цвет рунчата, заданный вручную. Пусто у всего, кроме тех немногих, кому цвет назначают
	/// явно (модульная лазерная винтовка красит реплики по режиму): у остальных цвет выводится
	/// из имени и лежит в общем кэше GLOB.runechat_color_names.
	var/chat_color
	/// Lazylist of all images (hopefully attached to us) to update when we change z levels
	/// You will need to manage adding/removing from this yourself, but I'll do the updating for you
	var/list/image/update_on_z
	/// Lazylist of all overlays attached to us to update when we change z levels
	/// You will need to manage adding/removing from this yourself, but I'll do the updating for you
	/// Oh and note, if order of addition is important this WILL break that. so mind yourself
	var/list/image/update_overlays_on_z
	/// Плоскость и оверлеи остались от прошлого этажа: содержимое досчитывается, когда ляжет на турф.
	var/plane_offset_stale = FALSE
	/// Must /turf/Exit() consult this atom when something tries to leave its turf?
	/// Only border structures can actually refuse an exit, by overriding CheckExit()
	/// or Uncross(). Anything that gains such an override, or a component listening
	/// on COMSIG_MOVABLE_UNCROSS, has to set this - see /turf/Exit().
	var/blocks_exit_checks = TRUE
	var/move_resist = MOVE_RESIST_DEFAULT
	var/move_force = MOVE_FORCE_DEFAULT
	var/pull_force = PULL_FORCE_DEFAULT
	var/datum/thrownthing/throwing = null
	var/throw_speed = 2 //How many tiles to move per ds when being thrown. Float values are fully supported
	var/throw_range = 7
	var/mob/pulledby = null
	/// What language holder type to init as
	var/initial_language_holder = /datum/language_holder
	/// Holds all languages this mob can speak and understand
	VAR_PRIVATE/datum/language_holder/language_holder

	var/verb_say = "говорит"
	var/verb_ask = "спрашивает"
	var/verb_exclaim = "восклицает"
	var/verb_whisper = "шепчет"
	var/verb_sing = "поёт" // Skyrat edit
	var/verb_yell = "кричит"
	var/speech_span
	var/inertia_dir = 0
	var/atom/inertia_last_loc
	var/inertia_moving = 0
	var/inertia_next_move = 0
	var/inertia_move_delay = 5
	/// Things we can pass through while moving. If any of this matches the thing we're trying to pass's [pass_flags_self], then we can pass through.
	var/pass_flags = NONE
	/// If false makes CanPass call CanPassThrough on this type instead of using default behaviour
	var/generic_canpass = TRUE
	var/moving_diagonally = 0 //0: not doing a diagonal move. 1 and 2: doing the first/second step of the diagonal move
	var/atom/movable/moving_from_pull		//attempt to resume grab after moving instead of before.
	///Holds information about any movement loops currently running/waiting to run on the movable. Lazy, will be null if nothing's going on
	var/datum/movement_packet/move_packet
	/// String representing the spatial grid groups we want to be held in.
	/// acts as a key to the list of spatial grid contents types we exist in via SSspatial_grid.spatial_grid_categories.
	/// We do it like this to prevent people trying to mutate them and to save memory on holding the lists ourselves
	var/spatial_grid_key
	///каналы важного рекурсивного содержимого: канал -> список movables.
	///мы числимся в своих каналах сами и в каналах каждого вложенного loc,
	///поэтому шкаф со слышащим мобом внутри двигает моба по ячейкам грида
	var/list/important_recursive_contents
	var/list/acted_explosions	//for explosion dodging
	var/datum/forced_movement/force_moving = null	//handled soley by forced_movement.dm

	/**
	  * In case you have multiple types, you automatically use the most useful one.
	  * IE: Skating on ice, flippers on water, flying over chasm/space, etc.
	  * I reccomend you use the movetype_handler system and not modify this directly, especially for living mobs.
	  */
	var/movement_type = GROUND

	var/atom/movable/pulling
	var/grab_state = 0
	var/throwforce = 0
	var/datum/component/orbiter/orbiting
	/// Used for space ztransit stuff
	var/can_be_z_moved = TRUE
	/// Причина текущего перемещения по вертикали, CURRENTLY_Z_* из movement.dm; большее значение перебивает меньшее.
	var/currently_z_moving = FALSE

	/// Either FALSE, [EMISSIVE_BLOCK_GENERIC], or [EMISSIVE_BLOCK_UNIQUE]
	var/blocks_emissive = FALSE
	///Internal holder for emissive blocker object, do not use directly use blocks_emissive
	var/atom/movable/emissive_blocker/em_block

	/// Лэйзи-список оверлейных источников света, освещающих нас: компонент -> ранг люминосити.
	/// См. update_dynamic_luminosity() в movable_luminosity.dm.
	var/list/affected_dynamic_lights
	/// Самый яркий оверлейный свет на нас - наша текущая добавка к luminosity.
	var/affecting_dynamic_lumi = 0

	/// Should we use tooltips, if the thing does not have the code implemented `get_tooltip_data()`, it will default to examine(src)
	var/tooltips = FALSE
	/// How loudly we yell
	var/yell_power = 50
	/// last time we yelled
	var/last_yell = 0

	// Text-to-bark sounds
	var/sound/vocal_bark
	var/vocal_bark_id
	var/vocal_pitch = 1
	var/vocal_pitch_range = 0.2 //Actual pitch is (pitch - (vocal_pitch_range*0.5)) to (pitch + (vocal_pitch_range*0.5))
	var/vocal_volume = 70 //Baseline. This gets modified by yelling and other factors
	var/vocal_speed = 4 //Lower values are faster, higher values are slower

	var/vocal_current_bark //When barks are queued, this gets passed to the bark proc. If vocal_current_bark doesn't match the args passed to the bark proc (if passed at all), then the bark simply doesn't play. Basic curtailing of spam~

/atom/movable/Initialize(mapload)
	. = ..()
	// Созданное на нижнем этаже стопки обязано сразу встать на смещённые плоскости.
	// От истинной плоскости: компонент из ComponentInitialize() мог уже переставить атом на этаж (stationloving).
	if(SSmapping.max_plane_offset)
		var/true_plane = SSmapping.plane_offset_to_true?["[plane]"]
		if(isnull(true_plane))
			true_plane = plane
		SET_PLANE_IMPLICIT(src, true_plane)
	if(length(GLOB.antag_training_z))
		var/turf/spot = get_turf(src)
		if(spot && GLOB.antag_training_z[spot.z])
			register_training_atom()
	switch(blocks_emissive)
		if(EMISSIVE_BLOCK_GENERIC)
			var/mutable_appearance/gen_emissive_blocker = mutable_appearance(icon, icon_state, plane = EMISSIVE_PLANE, alpha = src.alpha)
			//На чужой плоскости блокер рисуется чёрным силуэтом предмета.
			SET_PLANE_EXPLICIT(gen_emissive_blocker, EMISSIVE_PLANE, src)
			gen_emissive_blocker.color = GLOB.em_block_color
			gen_emissive_blocker.dir = dir
			gen_emissive_blocker.appearance_flags |= appearance_flags
			add_overlay(list(gen_emissive_blocker))
			// Этот же блокер кладёт update_overlays(); без записи в managed_overlays
			// первый update_appearance() добавит вторую копию вместо замены.
			var/blocker_appearance = gen_emissive_blocker.appearance
			if(isnull(managed_overlays))
				managed_overlays = blocker_appearance
			else if(islist(managed_overlays))
				managed_overlays += blocker_appearance
			else
				managed_overlays = list(managed_overlays, blocker_appearance)
		if(EMISSIVE_BLOCK_UNIQUE)
			render_target = ref(src)
			em_block = new(src, render_target)
			add_vis_on_floor(em_block)
	switch(light_system)
		if(OVERLAY_LIGHT)
			AddComponent(/datum/component/overlay_lighting)
		if(OVERLAY_LIGHT_DIRECTIONAL)
			AddComponent(/datum/component/overlay_lighting, is_directional = TRUE)
		if(OVERLAY_LIGHT_BEAM)
			AddComponent(/datum/component/overlay_lighting, is_directional = TRUE, is_beam = TRUE)

	//центральная регистрация слышащих в спатиал-гриде: у нас слышимость
	//задаётся флагом HEAR_1, а не вызовами become_hearing_sensitive по месту.
	//если тип выставляет флаг динамически после Initialize - он обязан сам
	//позвать become_hearing_sensitive() (см. passworddoor, cellphone)
	if(flags_1 & HEAR_1)
		become_hearing_sensitive(INNATE_TRAIT)


/atom/movable/Destroy(force)
	if(training_origin)
		var/datum/antag_training_arena/origin = training_origin.resolve()
		if(origin)
			origin.created_atoms -= weak_reference
		training_origin = null
	//вычищаем свои ссылки из ячеек грида; записи в important_recursive_contents
	//вложенных locs вычистит Exited при moveToNullspace ниже
	if(spatial_grid_key)
		SSspatial_grid.force_remove_from_grid(src)

	if(alternate_appearances)
		var/list/aa_snapshot = alternate_appearances
		alternate_appearances = null
		for(var/K in aa_snapshot)
			var/datum/atom_hud/alternate_appearance/AA = aa_snapshot[K]
			AA.remove_from_hud(src)

	QDEL_NULL(proximity_monitor)
	//контроллер на предмете (одержимые вещи) иначе живёт в ai_controllers_by_zlevel и держит нас в pawn
	QDEL_NULL(ai_controller)
	orbiters = null // The component is attached to us normaly and will be deleted elsewhere
	QDEL_NULL(language_holder)
	if(em_block)
		vis_contents -= em_block
		QDEL_NULL(em_block)
	// Break hidden render pipeline references (render_target/render_source can keep movables harddeling).
	render_target = null
	render_source = null

	unbuckle_all_mobs(force = TRUE)

	if(loc)
		//Restore air flow if we were blocking it (movables with ATMOS_PASS_PROC will need to do this manually if necessary)
		if(((CanAtmosPass == ATMOS_PASS_DENSITY && density) || CanAtmosPass == ATMOS_PASS_NO) && isturf(loc))
			CanAtmosPass = ATMOS_PASS_YES
			air_update_turf(TRUE)
		loc.handle_atom_del(src)

	// if(opacity)
	// 	RemoveElement(/datum/element/light_blocking)

	invisibility = INVISIBILITY_ABSTRACT

	if(inertia_dir)
		inertia_dir = 0
		inertia_last_loc = null
		SSspacedrift.processing -= src

	if(pulledby)
		pulledby.stop_pulling()

	if(pulling)
		stop_pulling()

	if(orbiting)
		orbiting.end_orbit(src)
		orbiting = null

	QDEL_NULL(move_packet)

	if(length(GLOB.transformation_animation_objects) && (src in GLOB.transformation_animation_objects))
		drop_transformation_animation()

	. = ..()

	//We add ourselves to this list, best to clear it out
	// LAZYCLEARLIST(area_sensitive_contents)

	for(var/movable_content in contents)
		qdel(movable_content)

	moveToNullspace()

	//только после moveToNullspace: Exited чистил записи о нас в контейнерах
	//по этому списку
	LAZYNULL(important_recursive_contents)

	vis_locs = null //clears this atom out of all viscontents
	vis_contents.Cut()

/atom/movable/proc/update_emissive_block()
	if(blocks_emissive != EMISSIVE_BLOCK_GENERIC)
		return
	var/mutable_appearance/gen_emissive_blocker = mutable_appearance(icon, icon_state, plane = EMISSIVE_PLANE, alpha = src.alpha)
	SET_PLANE_EXPLICIT(gen_emissive_blocker, EMISSIVE_PLANE, src)
	gen_emissive_blocker.color = GLOB.em_block_color
	gen_emissive_blocker.dir = dir
	gen_emissive_blocker.appearance_flags |= appearance_flags
	return gen_emissive_blocker

/// Двигает атом и всё, что едет с ним, на соседний по z турф. Достаточно передать либо target, либо dir.
/// moving_movs - готовая группа переезда; zFall() собирает её один раз на всё падение.
/atom/movable/proc/zMove(dir, turf/target, z_move_flags = ZMOVE_FLIGHT_FLAGS, list/moving_movs)
	if(!target)
		target = can_z_move(dir, get_turf(src), null, z_move_flags)
		if(!target)
			set_currently_z_moving(FALSE, TRUE)
			return FALSE

	if(!moving_movs)
		moving_movs = get_z_move_affected(z_move_flags)

	for(var/atom/movable/movable as anything in moving_movs)
		if(QDELETED(movable))
			continue
		// Пишем поле напрямую: /mob/set_currently_z_moving перенаправляет запись на buckle-цель,
		// а forceMove() отстёгивает - флаг встал бы на одном атоме, а снялся с другого.
		movable.currently_z_moving = currently_z_moving || CURRENTLY_Z_MOVING_GENERIC
		movable.forceMove(target)
		movable.currently_z_moving = FALSE
	// forceMove() во время z-переезда пристёгивание не трогает: сиденье, оставшееся на старом этаже, отстёгиваем здесь.
	for(var/atom/movable/moved_mov as anything in moving_movs)
		if(QDELETED(moved_mov) || !isliving(moved_mov))
			continue
		var/mob/living/moved_mob = moved_mov
		if(moved_mob.buckled && moved_mob.buckled.loc != moved_mob.loc)
			moved_mob.buckled.unbuckle_mob(moved_mob, force = TRUE)
	// Захваты рвём после переезда всей группы, иначе конга-линия распадётся на первом участнике.
	if(z_move_flags & ZMOVE_CHECK_PULLS)
		for(var/atom/movable/moved_mov as anything in moving_movs)
			if(QDELETED(moved_mov))
				continue
			if(z_move_flags & ZMOVE_CHECK_PULLEDBY && moved_mov.pulledby && (moved_mov.z != moved_mov.pulledby.z || get_dist(moved_mov, moved_mov.pulledby) > 1))
				moved_mov.pulledby.stop_pulling()
			if(z_move_flags & ZMOVE_CHECK_PULLING)
				moved_mov.check_pulling()
	return TRUE

/atom/movable/proc/get_z_move_affected(z_move_flags)
	. = list(src)
	if(buckled_mobs)
		. |= buckled_mobs
	if(!(z_move_flags & ZMOVE_INCLUDE_PULLED))
		return
	var/list/chain_heads = list()
	if(pulling)
		chain_heads += pulling
	for(var/mob/living/buckled as anything in buckled_mobs)
		if(buckled.pulling)
			chain_heads += buckled.pulling
	// Обход цепочки захватов итеративный и с отметками: взаимный pulling достижим
	// обычным путём, и рекурсия на нём зацикливается.
	var/list/chain_seen = list()
	for(var/atom/movable/chain_head as anything in chain_heads)
		var/atom/movable/next_link = chain_head
		while(next_link && !chain_seen[next_link])
			chain_seen[next_link] = TRUE
			. |= next_link
			if(next_link.buckled_mobs)
				. |= next_link.buckled_mobs
			if(isliving(next_link))
				var/mob/living/link_mob = next_link
				var/atom/movable/seat = link_mob.buckled
				// Незакреплённое сиденье едет вместе с пассажиром, от прикрученного его отстегнёт zMove().
				if(seat && !seat.anchored)
					. |= seat
					if(seat.buckled_mobs)
						. |= seat.buckled_mobs
			next_link = next_link.pulling

/atom/movable/proc/set_currently_z_moving(new_z_moving_value, forced = FALSE)
	if(forced)
		currently_z_moving = new_z_moving_value
		return TRUE
	var/old_z_moving_value = currently_z_moving
	currently_z_moving = max(currently_z_moving, new_z_moving_value)
	return currently_z_moving > old_z_moving_value

/// Возвращает годный для перемещения соседний по вертикали турф. Заякоренность проверяет zPassOut() турфа, а не этот прок.
/atom/movable/proc/can_z_move(direction, turf/start, turf/destination, z_move_flags = ZMOVE_FLIGHT_FLAGS, mob/living/rider)
	SHOULD_CALL_PARENT(TRUE)
	if(!start)
		start = get_turf(src)
		if(!start)
			return FALSE
	if(!direction)
		if(!destination)
			return FALSE
		direction = get_dir_multiz(start, destination)
	if(direction != UP && direction != DOWN)
		return FALSE
	if(!destination)
		destination = get_step_multiz(start, direction)
		if(!destination)
			if(z_move_flags & ZMOVE_FEEDBACK)
				to_chat(rider || src, "<span class='warning'>В той стороне ничего нет!</span>")
			return FALSE
	if(SEND_SIGNAL(src, COMSIG_CAN_Z_MOVE, start, destination) & COMPONENT_CANT_Z_MOVE)
		return FALSE
	if(z_move_flags & ZMOVE_FALL_CHECKS && (throwing || (movement_type & (FLYING|FLOATING)) || !has_gravity(start) || HAS_TRAIT(src, TRAIT_JUMPING)))
		return FALSE
	if(z_move_flags & ZMOVE_CAN_FLY_CHECKS && !(movement_type & (FLYING|FLOATING)) && has_gravity(start))
		if(z_move_flags & ZMOVE_FEEDBACK)
			if(rider)
				to_chat(rider, "<span class='warning'>[src] не умеет летать.</span>")
			else
				to_chat(src, "<span class='warning'>Вы не умеете летать.</span>")
		return FALSE
	if(!(z_move_flags & ZMOVE_IGNORE_OBSTACLES) && !(start.zPassOut(src, direction, destination) && destination.zPassIn(src, direction, start)))
		if(z_move_flags & ZMOVE_FEEDBACK)
			to_chat(rider || src, "<span class='warning'>Туда не пройти!</span>")
		return FALSE
	return destination //used by some child types checks and zMove()

/atom/movable/update_overlays()
	var/list/overlays = ..()
	var/emissive_block = update_emissive_block()
	if(emissive_block)
		// Emissive block should always go at the beginning of the list
		overlays.Insert(1, emissive_block)
	return overlays

/// Приземление после падения по z. impact_flags - ZIMPACT_* из signals.dm.
/atom/movable/proc/onZImpact(turf/impacted_turf, levels, impact_flags = NONE)
	SHOULD_CALL_PARENT(TRUE)
	if(!(impact_flags & ZIMPACT_NO_MESSAGE))
		visible_message("<span class='danger'>[src] врезается в [impacted_turf]!</span>", \
						"<span class='userdanger'>Вы врезаетесь в [impacted_turf]!</span>")
	if(!(impact_flags & ZIMPACT_NO_SPIN))
		INVOKE_ASYNC(src, PROC_REF(SpinAnimation), 5, 2)
	SEND_SIGNAL(src, COMSIG_ATOM_ON_Z_IMPACT, impacted_turf, levels)
	return TRUE

/atom/movable/vv_edit_var(var_name, var_value, massedit)
	var/static/list/banned_edits = list("step_x" = TRUE, "step_y" = TRUE, "step_size" = TRUE, "bounds" = TRUE)
	var/static/list/careful_edits = list("bound_x" = TRUE, "bound_y" = TRUE, "bound_width" = TRUE, "bound_height" = TRUE)
	if(banned_edits[var_name])
		return FALSE	//PLEASE no.
	if((careful_edits[var_name]) && (var_value % world.icon_size) != 0)
		return FALSE

	switch(var_name)
		// Конус света стоит на движимом, а не на /atom, поэтому и правится он здесь.
		if(NAMEOF(src, light_cone_angle))
			set_light(l_cone_angle = var_value)
			datum_flags |= DF_VAR_EDITED
			return TRUE
		if(NAMEOF(src, light_cone_dir))
			set_light(l_cone_dir = var_value)
			datum_flags |= DF_VAR_EDITED
			return TRUE
		if(NAMEOF(src, x))
			var/turf/T = locate(var_value, y, z)
			if(T)
				admin_teleport(T, !massedit)
				return TRUE
			return FALSE
		if(NAMEOF(src, y))
			var/turf/T = locate(x, var_value, z)
			if(T)
				admin_teleport(T, !massedit)
				return TRUE
			return FALSE
		if(NAMEOF(src, z))
			var/turf/T = locate(x, y, var_value)
			if(T)
				admin_teleport(T, !massedit)
				return TRUE
			return FALSE
		if(NAMEOF(src, loc))
			if(isatom(var_value) || isnull(var_value))
				admin_teleport(var_value, !massedit)
				return TRUE
			return FALSE
		if(NAMEOF(src, anchored))
			set_anchored(var_value)
			. = TRUE
		if(NAMEOF(src, pulledby))
			set_pulledby(var_value)
			. = TRUE
		if(NAMEOF(src, glide_size))
			set_glide_size(var_value)
			. = TRUE
		if(NAMEOF(src, vocal_bark))
			if(isfile(var_value))
				vocal_bark = sound(var_value) //bark() expects vocal_bark to already be a sound datum, for performance reasons. adminbus QoL!
			. = TRUE

	if(!isnull(.))
		datum_flags |= DF_VAR_EDITED
		return

	return ..()

/atom/movable/proc/start_pulling(atom/movable/AM, state, force = move_force, supress_message = FALSE)
	if(QDELETED(AM))
		return FALSE
	if(ismob(src) && src.GetComponent(/datum/component/virtual_entity) && is_protected_bitrunning_objective(AM, src))
		return FALSE
	if(!(AM.can_be_pulled(src, state, force)))
		return FALSE

	// If we're pulling something then drop what we're currently pulling and pull this instead.
	if(pulling)
		if(state == 0)
			stop_pulling()
			return FALSE
		// Are we trying to pull something we are already pulling? Then enter grab cycle and end.
		if(AM == pulling)
			setGrabState(state)
			if(istype(AM,/mob/living))
				var/mob/living/AMob = AM
				AMob.grabbedby(src)
			return TRUE
		stop_pulling()

	// SEND_SIGNAL(src, COMSIG_ATOM_START_PULL, AM, state, force)

	if(AM.pulledby)
		log_combat(AM, AM.pulledby, "pulled from", src)
		AM.pulledby.stop_pulling() //an object can't be pulled by two mobs at once.
	pulling = AM
	AM.set_pulledby(src)
	setGrabState(state)
	if(ismob(AM))
		var/mob/M = AM
		log_combat(src, M, "grabbed", addition="passive grab")
		if(!supress_message)
			M.visible_message("<span class='warning'>[src] grabs [M] passively.</span>", \
				"<span class='danger'>[src] grabs you passively.</span>")
	return TRUE

/atom/movable/proc/stop_pulling()
	if(!pulling)
		return
	pulling.set_pulledby(null)
	var/mob/living/ex_pulled = pulling
	setGrabState(GRAB_PASSIVE)
	pulling = null
	if(isliving(ex_pulled))
		var/mob/living/L = ex_pulled
		L.update_mobility()// mob gets up if it was lyng down in a chokehold

///Reports the event of the change in value of the pulledby variable.
/atom/movable/proc/set_pulledby(new_pulledby)
	if(new_pulledby == pulledby)
		return FALSE //null signals there was a change, be sure to return FALSE if none happened here.
	. = pulledby
	pulledby = new_pulledby

/atom/movable/proc/Move_Pulled(atom/A)
	if(!pulling)
		return FALSE
	if(pulling.anchored || pulling.move_resist > move_force || !pulling.Adjacent(src))
		stop_pulling()
		return FALSE
	if(isliving(pulling))
		var/mob/living/L = pulling
		if(L.buckled && L.buckled.buckle_prevents_pull) //if they're buckled to something that disallows pulling, prevent it
			stop_pulling()
			return FALSE
	if(A == loc && pulling.density)
		return FALSE
	var/move_dir = get_dir(pulling.loc, A)
	if(!Process_Spacemove(move_dir))
		return FALSE
	pulling.Move(get_step(pulling.loc, move_dir), move_dir, glide_size)
	return TRUE

/**
 * Recursively set glide size for atom's pulled things
 */
/atom/movable/proc/recursive_pulled_glidesize_update()
	var/list/ran = list()
	var/atom/movable/updating = pulling
	while(updating)
		if(ran[updating])
			return
		updating.set_glide_size(glide_size, FALSE)
		ran[updating] = TRUE
		updating = updating.pulling

/atom/movable/proc/check_pulling()
	if(pulling)
		var/atom/movable/pullee = pulling
		if(pullee && get_dist(src, pullee) > 1)
			stop_pulling()
			return
		if(!isturf(loc))
			stop_pulling()
			return
		if(pullee && !isturf(pullee.loc) && pullee.loc != loc) //to be removed once all code that changes an object's loc uses forceMove().
			log_game("DEBUG:[src]'s pull on [pullee] wasn't broken despite [pullee] being in [pullee.loc]. Pull stopped manually.")
			stop_pulling()
			return
		if(pulling.anchored || pulling.move_resist > move_force)
			stop_pulling()
			return
	if(pulledby && moving_diagonally != FIRST_DIAG_STEP && get_dist(src, pulledby) > 1)		//separated from our puller and not in the middle of a diagonal move.
		pulledby.stop_pulling()

/atom/movable/proc/set_glide_size(target = 8, recursively_set = TRUE)
#ifdef SMOOTH_MOVEMENT
	// Cap the upper bound: fast space drift feeds glide via the unclamped MOVEMENT_ADJUSTED_GLIDE_SIZE, and under MC lag the
	// inflated visual_delay makes the sprite slide past one tile per render -> "teleport" look. Don't raise the floor: 0 means an instant move.
	target = max(0, min(target, MAX_GLIDE_SIZE))
	if(glide_size == target)
		return
	SEND_SIGNAL(src, COMSIG_MOVABLE_UPDATE_GLIDE_SIZE, target)
	glide_size = target
	for(var/mob/buckled_mob as anything in buckled_mobs)
		buckled_mob.set_glide_size(target)
	if(recursively_set)
		recursive_pulled_glidesize_update()
#endif

///Sets the anchored var and returns if it was sucessfully changed or not.
/atom/movable/proc/set_anchored(anchorvalue)
	SHOULD_CALL_PARENT(TRUE)
	if(anchored == anchorvalue)
		return
	. = anchored
	anchored = anchorvalue
	SEND_SIGNAL(src, COMSIG_OBJ_SETANCHORED, anchorvalue)
	// SEND_SIGNAL(src, COMSIG_MOVABLE_SET_ANCHORED, anchorvalue)

/atom/movable/proc/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	set waitfor = FALSE
	var/hitpush = TRUE
	var/impact_signal = SEND_SIGNAL(src, COMSIG_MOVABLE_IMPACT, hit_atom, throwingdatum)
	if(impact_signal & COMPONENT_MOVABLE_IMPACT_FLIP_HITPUSH)
		hitpush = FALSE // hacky, tie this to something else or a proper workaround later

	if(!(impact_signal && (impact_signal & COMPONENT_MOVABLE_IMPACT_NEVERMIND))) // in case a signal interceptor broke or deleted the thing before we could process our hit
		return hit_atom.hitby(src, throwingdatum=throwingdatum, hitpush=hitpush)

/atom/movable/hitby(atom/movable/hitting_atom, skipcatch, hitpush = TRUE, blocked, datum/thrownthing/throwingdatum)
	if(!anchored && hitpush && (!throwingdatum || (throwingdatum.force >= (move_resist * MOVE_FORCE_PUSH_RATIO))))
		step(src, hitting_atom.dir)
	return ..()

/atom/movable/proc/safe_throw_at(atom/target, range, speed, mob/thrower, spin = TRUE, diagonals_first = FALSE, datum/callback/callback, force = MOVE_FORCE_STRONG, gentle = FALSE)
	if((force < (move_resist * MOVE_FORCE_THROW_RATIO)) || (move_resist == INFINITY))
		return
	return throw_at(target, range, speed, thrower, spin, diagonals_first, callback, force, gentle)

///If this returns FALSE then callback will not be called.
/atom/movable/proc/throw_at(atom/target, range, speed, mob/thrower, spin = TRUE, diagonals_first = FALSE, datum/callback/callback, force = MOVE_FORCE_STRONG, gentle = FALSE, quickstart = TRUE)
	. = FALSE

	if(QDELETED(src))
		return

	if (!target || speed <= 0)
		return

	if(SEND_SIGNAL(src, COMSIG_MOVABLE_PRE_THROW, args) & COMPONENT_CANCEL_THROW)
		return

	if (pulledby)
		pulledby.stop_pulling()

	//They are moving! Wouldn't it be cool if we calculated their momentum and added it to the throw?
	if (thrower && thrower.last_move && thrower.client && thrower.client.move_delay >= world.time + world.tick_lag*2)
		var/user_momentum = thrower.movement_delay() //cached_multiplicative_slowdown
		if (!user_momentum) //no movement_delay, this means they move once per byond tick, lets calculate from that instead.
			user_momentum = world.tick_lag

		user_momentum = 1 / user_momentum // convert from ds to the tiles per ds that throw_at uses.

		if (get_dir(thrower, target) & last_move)
			user_momentum = user_momentum //basically a noop, but needed
		else if (get_dir(target, thrower) & last_move)
			user_momentum = -user_momentum //we are moving away from the target, lets slowdown the throw accordingly
		else
			user_momentum = 0


		if (user_momentum)
			//first lets add that momentum to range.
			range *= (user_momentum / speed) + 1
			//then lets add it to speed
			speed += user_momentum
			if (speed <= 0)
				return//no throw speed, the user was moving too fast.

	. = TRUE // No failure conditions past this point.

	var/target_zone
	if(QDELETED(thrower))
		thrower = null //Let's not pass a qdeleting reference if any.
	else
		target_zone = thrower.zone_selected

	var/datum/thrownthing/TT = new(src, target, get_dir(src, target), range, speed, thrower, diagonals_first, force, gentle, callback, target_zone)

	var/dist_x = abs(target.x - src.x)
	var/dist_y = abs(target.y - src.y)
	var/dx = (target.x > src.x) ? EAST : WEST
	var/dy = (target.y > src.y) ? NORTH : SOUTH

	if (dist_x == dist_y)
		TT.pure_diagonal = 1

	else if(dist_x <= dist_y)
		var/olddist_x = dist_x
		var/olddx = dx
		dist_x = dist_y
		dist_y = olddist_x
		dx = dy
		dy = olddx
	TT.dist_x = dist_x
	TT.dist_y = dist_y
	TT.dx = dx
	TT.dy = dy
	TT.diagonal_error = dist_x/2 - dist_y
	TT.start_time = world.time

	if(pulledby)
		pulledby.stop_pulling()

	throwing = TT
	if(spin)
		SpinAnimation(5, 1)

	SEND_SIGNAL(src, COMSIG_MOVABLE_POST_THROW, TT, spin)
	SSthrowing.processing[src] = TT
	if (SSthrowing.state == SS_PAUSED && length(SSthrowing.currentrun))
		SSthrowing.currentrun[src] = TT
	if (quickstart)
		TT.tick()

/atom/movable/proc/force_pushed(atom/movable/pusher, force = MOVE_FORCE_DEFAULT, direction)
	return FALSE

/atom/movable/proc/force_push(atom/movable/AM, force = move_force, direction, silent = FALSE)
	. = AM.force_pushed(src, force, direction)
	if(!silent && .)
		visible_message("<span class='warning'>[src] forcefully pushes against [AM]!</span>", "<span class='warning'>You forcefully push against [AM]!</span>")

/atom/movable/proc/move_crush(atom/movable/AM, force = move_force, direction, silent = FALSE)
	. = AM.move_crushed(src, force, direction)
	if(!silent && .)
		visible_message("<span class='danger'>[src] crushes past [AM]!</span>", "<span class='danger'>You crush [AM]!</span>")

/atom/movable/proc/move_crushed(atom/movable/pusher, force = MOVE_FORCE_DEFAULT, direction)
	return FALSE

/atom/movable/CanAllowThrough(atom/movable/mover, turf/target)
	. = ..()
	if(mover in buckled_mobs)
		return TRUE

/// Returns true or false to allow src to move through the blocker, mover has final say
/atom/movable/proc/CanPassThrough(atom/blocker, turf/target, blocker_opinion)
	SHOULD_CALL_PARENT(TRUE)
	return blocker_opinion

/// called when this atom is removed from a storage item, which is passed on as S. The loc variable is already set to the new destination before this is called.
/atom/movable/proc/on_exit_storage(datum/component/storage/concrete/S) // rename S to master_storage
	// SEND_SIGNAL(src, COMSIG_STORAGE_EXITED, master_storage)

/// called when this atom is added into a storage item, which is passed on as S. The loc variable is already set to the storage item.
/atom/movable/proc/on_enter_storage(datum/component/storage/concrete/S)
	// SEND_SIGNAL(src, COMSIG_STORAGE_ENTERED, master_storage)

/atom/movable/proc/get_spacemove_backup()
	var/atom/movable/dense_object_backup
	for(var/A in orange(1, get_turf(src)))
		if(isarea(A))
			continue
		else if(isturf(A))
			var/turf/turf = A
			if(!turf.density)
				continue
			return turf
		else
			var/atom/movable/AM = A
			if(!AM.CanPass(src) || AM.density)
				if(AM.anchored)
					return AM
				dense_object_backup = AM
				break
	. = dense_object_backup

//called when a mob resists while inside a container that is itself inside something.
/atom/movable/proc/relay_container_resist(mob/living/user, obj/O)
	return


/atom/movable/proc/do_attack_animation(atom/attacked_atom, visual_effect_icon, obj/item/used_item, no_effect, fov_effect = TRUE, item_animation_override = null)
	if(!no_effect && (visual_effect_icon || used_item))
		do_item_attack_animation(attacked_atom, visual_effect_icon, used_item, animation_type = item_animation_override)

	if(attacked_atom == src)
		return //don't do an animation if attacking self
	var/pixel_x_diff = 0
	var/pixel_y_diff = 0
	var/turn_dir = 1

	var/direction = get_dir(src, attacked_atom)
	if(direction & NORTH)
		pixel_y_diff = 8
		turn_dir = prob(50) ? -1 : 1
	else if(direction & SOUTH)
		pixel_y_diff = -8
		turn_dir = prob(50) ? -1 : 1

	if(direction & EAST)
		pixel_x_diff = 8
	else if(direction & WEST)
		pixel_x_diff = -8
		turn_dir = -1
	if(fov_effect)
		play_fov_effect(attacked_atom, 5, "attack")

	var/matrix/initial_transform = matrix(transform)
	var/matrix/rotated_transform = transform.Turn(15 * turn_dir)
	animate(src, pixel_x = pixel_x + pixel_x_diff, pixel_y = pixel_y + pixel_y_diff, transform=rotated_transform, time = 1, easing=BACK_EASING|EASE_IN, flags = ANIMATION_PARALLEL)
	animate(pixel_x = pixel_x - pixel_x_diff, pixel_y = pixel_y - pixel_y_diff, transform=initial_transform, time = 2, easing=SINE_EASING, flags = ANIMATION_PARALLEL)

/atom/movable/proc/do_item_attack_animation(atom/attacked_atom, visual_effect_icon, obj/item/used_item, animation_type)
	if(!visual_effect_icon)
		if(used_item)
			used_item.animate_attack(src, attacked_atom, animation_type)
		return

	var/image/attack_image = image(icon = 'icons/effects/effects.dmi', icon_state = visual_effect_icon)
	attack_image.plane = attacked_atom.plane + 1
	attack_image.transform *= 0.4
	attack_image.appearance_flags = APPEARANCE_UI
	var/atom/movable/flick_visual/attack = attacked_atom.flick_overlay_view(attack_image, 1 SECONDS)
	var/matrix/copy_transform = new(transform)
	animate(attack, alpha = 175, transform = copy_transform.Scale(0.75), time = 0.3 SECONDS)
	animate(time = 0.1 SECONDS)
	animate(alpha = 0, time = 0.3 SECONDS, easing = CIRCULAR_EASING|EASE_OUT)

/// Common proc used by painting tools like spraycans and palettes that can access the entire 24 bits color space.
/obj/item/proc/pick_painting_tool_color(mob/user, default_color)
	var/chosen_color = tgui_input_color(user,"Pick new color", "[src]", default_color)
	if(!chosen_color || QDELETED(src) || IS_DEAD_OR_INCAP(user) || !user.is_holding(src))
		return
	set_painting_tool_color(chosen_color)

/obj/item/proc/set_painting_tool_color(chosen_color)
	SEND_SIGNAL(src, COMSIG_PAINTING_TOOL_SET_COLOR, chosen_color)

/**
 * Returns null if this object cannot be used to interact with physical writing mediums such as paper.
 * Returns a list of key attributes for this object interacting with paper otherwise.
 */
/obj/item/proc/get_writing_implement_details()
	return null

/atom/movable/vv_get_dropdown()
	. = ..()
	. += "<option value='?_src_=holder;[HrefToken()];adminplayerobservefollow=[REF(src)]'>Follow</option>"
	. += "<option value='?_src_=holder;[HrefToken()];admingetmovable=[REF(src)]'>Get</option>"

/atom/movable/proc/ex_check(ex_id)
	if(!ex_id)
		return TRUE
	LAZYINITLIST(acted_explosions)
	if(ex_id in acted_explosions)
		return FALSE
	acted_explosions += ex_id
	return TRUE

//TODO: Better floating
/atom/movable/proc/float(on, throw_override)
	if(throwing && !throw_override)
		return
	if(on && !(movement_type & FLOATING))
		animate(src, pixel_z = 2, time = 10, loop = -1, flags = ANIMATION_RELATIVE)
		animate(pixel_z = -4, time = 10, loop = -1, flags = ANIMATION_RELATIVE)
		setMovetype(movement_type | FLOATING)
	else if (!on && (movement_type & FLOATING))
		animate(src, pixel_z = initial(pixel_y), time = 10)
		setMovetype(movement_type & ~FLOATING)

/* 	Language procs
*	Unless you are doing something very specific, these are the ones you want to use.
*/

// Возвращает хранилище языков; при create = FALSE отсутствие хранилища не создаёт его заново.
/atom/movable/proc/get_language_holder(get_minds = TRUE, create = TRUE)
	RETURN_TYPE(/datum/language_holder)
	if(!language_holder && !create)
		return null
	if(QDELING(src))
		// Destroy() can still hand its holder on (a bot ejecting its pAI moves the mind languages).
		if(language_holder)
			return language_holder
		CRASH("get_language_holder() called on a QDELing atom, \
			this will try to re-instantiate the language holder that's about to be deleted, which is bad.")

	if(!language_holder)
		language_holder = new initial_language_holder(src)
	return language_holder

// Меняем хранилище один раз, до уведомления подписчиков о получении вида.
/atom/movable/proc/replace_species_languages(datum/species/form)
	var/datum/language_holder/previous = language_holder
	var/holder_type = form.species_language_holder
	var/datum/language_holder/replacement = new holder_type(src)
	if(!form.is_active_on(src) || language_holder != previous)
		qdel(replacement)
		return FALSE
	replacement.mark_species_sources()
	if(!QDELETED(previous))
		replacement.copy_independent_languages(previous)
	language_holder = replacement
	qdel(previous)
	return TRUE

/// Grants the supplied language and sets omnitongue true.
/atom/movable/proc/grant_language(language, language_flags = ALL, source = LANGUAGE_ATOM)
	return get_language_holder().grant_language(language, language_flags, source)

/// Grants every language.
/atom/movable/proc/grant_all_languages(language_flags = ALL, grant_omnitongue = TRUE, source = LANGUAGE_MIND)
	return get_language_holder().grant_all_languages(language_flags, grant_omnitongue, source)

/// Removes a single language.
/atom/movable/proc/remove_language(language, language_flags = ALL, source = LANGUAGE_ALL)
	if(QDELING(src))
		return
	if(!language_holder)
		return
	return language_holder.remove_language(language, language_flags, source)

/// Removes every language and sets omnitongue false.
/atom/movable/proc/remove_all_languages(source = LANGUAGE_ALL, remove_omnitongue = FALSE)
	return get_language_holder().remove_all_languages(source, remove_omnitongue)

/// Adds a language to the blocked language list. Use this over remove_language in cases where you will give languages back later.
/atom/movable/proc/add_blocked_language(language, source = LANGUAGE_ATOM)
	return get_language_holder().add_blocked_language(language, source)

/// Removes a language from the blocked language list.
/atom/movable/proc/remove_blocked_language(language, source = LANGUAGE_ATOM)
	if(QDELING(src))
		return
	if(!language_holder)
		return
	return language_holder.remove_blocked_language(language, source)

/// Checks if atom has the language. If spoken is true, only checks if atom can speak the language.
/atom/movable/proc/has_language(language, flags_to_check)
	return get_language_holder().has_language(language, flags_to_check)

/// Checks if atom can speak the language.
/atom/movable/proc/can_speak_language(language)
	return get_language_holder().can_speak_language(language)

/// Returns the result of tongue specific limitations on spoken languages.
/atom/movable/proc/could_speak_language(language)
	return TRUE

/// Returns selected language, if it can be spoken, or finds, sets and returns a new selected language if possible.
/atom/movable/proc/get_selected_language()
	if(QDELING(src))
		return
	return get_language_holder().get_selected_language()

/// Gets a random understood language, useful for hallucinations and such.
/atom/movable/proc/get_random_understood_language()
	return get_language_holder().get_random_understood_language()

/// Gets a random spoken language, useful for forced speech and such.
/atom/movable/proc/get_random_spoken_language()
	return get_language_holder().get_random_spoken_language()

/// Copies all languages into the supplied atom/language holder. Source should be overridden when you
/// do not want the language overwritten by later atom updates or want to avoid blocked languages.
/atom/movable/proc/copy_languages(datum/language_holder/from_holder, source_override)
	if(ismovable(from_holder))
		var/atom/movable/thing = from_holder
		from_holder = thing.get_language_holder()

	return get_language_holder().copy_languages(from_holder, source_override)

/// Sets the passed path as the active language
/// Returns the currently selected language if successful, if the language was not valid, returns null
/atom/movable/proc/set_active_language(language_path)
	var/datum/language_holder/our_holder = get_language_holder()
	our_holder.selected_language = language_path

	return our_holder.get_selected_language() // verifies its validity, returns it if successful.

/// Sets the vocal bark for the atom, using the bark's ID
/atom/movable/proc/set_bark(id)
	if(!id)
		return FALSE
	var/datum/bark/B = GLOB.bark_list[id]
	if(!B)
		return FALSE
	vocal_bark = sound(initial(B.soundpath))
	vocal_bark_id = id
	return vocal_bark

/* End language procs */


/atom/movable/proc/ConveyorMove(movedir)
	set waitfor = FALSE
	if(!anchored && has_gravity())
		step(src, movedir)

//Returns an atom's power cell, if it has one. Overload for individual items.
/atom/movable/proc/get_cell()
	return

/atom/movable/proc/can_be_pulled(user, grab_state, force)
	if(src == user || !isturf(loc))
		return FALSE
	if(anchored || throwing)
		return FALSE
	if(force < (move_resist * MOVE_FORCE_PULL_RATIO))
		return FALSE
	return TRUE

/**
 * Updates the grab state of the movable
 *
 * This exists to act as a hook for behaviour
 */
/atom/movable/proc/setGrabState(newstate)
	if(newstate == grab_state)
		return
	// SEND_SIGNAL(src, COMSIG_MOVABLE_SET_GRAB_STATE, newstate)
	. = grab_state
	grab_state = newstate
	// switch(grab_state) // Current state.
	// 	if(GRAB_PASSIVE)
	// 		REMOVE_TRAIT(pulling, TRAIT_IMMOBILIZED, CHOKEHOLD_TRAIT)
	// 		REMOVE_TRAIT(pulling, TRAIT_HANDS_BLOCKED, CHOKEHOLD_TRAIT)
	// 		if(. >= GRAB_NECK) // Previous state was a a neck-grab or higher.
	// 			REMOVE_TRAIT(pulling, TRAIT_FLOORED, CHOKEHOLD_TRAIT)
	// 	if(GRAB_AGGRESSIVE)
	// 		if(. >= GRAB_NECK) // Grab got downgraded.
	// 			REMOVE_TRAIT(pulling, TRAIT_FLOORED, CHOKEHOLD_TRAIT)
	// 		else // Grab got upgraded from a passive one.
	// 			ADD_TRAIT(pulling, TRAIT_IMMOBILIZED, CHOKEHOLD_TRAIT)
	// 			ADD_TRAIT(pulling, TRAIT_HANDS_BLOCKED, CHOKEHOLD_TRAIT)
	// 	if(GRAB_NECK, GRAB_KILL)
	// 		if(. <= GRAB_AGGRESSIVE)
	// 			ADD_TRAIT(pulling, TRAIT_FLOORED, CHOKEHOLD_TRAIT)

/obj/item/proc/do_pickup_animation(atom/target, turf/source)
	set waitfor = FALSE
	if(!target)
		return
	if(source && !isturf(source))
		source = get_turf(source)
	if(!source)
		if(!istype(loc, /turf))
			return
		source = get_turf(loc)
	// image(icon = src) клонирует полную внешность вместе с underlays: оверлейный свет
	// обязан спрятать маску до снимка, иначе призрак подбора мигает дублем света.
	SEND_SIGNAL(src, COMSIG_ITEM_BEFORE_PICKUP_ANIMATION)
	var/image/I = image(icon = src, loc = source, layer = layer + 0.1)
	SET_PLANE_EXPLICIT(I, GAME_PLANE, source)
	I.transform *= 0.75
	I.appearance_flags = APPEARANCE_UI_IGNORE_ALPHA

	var/direction
	var/to_x = initial(target.pixel_x)
	var/to_y = initial(target.pixel_y)

	if(!QDELETED(source) && !QDELETED(target))
		direction = get_dir(source, target)
	if(direction & NORTH)
		to_y += 32
	else if(direction & SOUTH)
		to_y -= 32
	if(direction & EAST)
		to_x += 32
	else if(direction & WEST)
		to_x -= 32
	if(!direction)
		to_y += 16
		I.pixel_x += 6 * (prob(50) ? 1 : -1)

	var/atom/movable/flick_visual/visual = source.flick_overlay_view(I, 0.6 SECONDS)
	var/matrix/M = new
	M.Turn(pick(-30, 30))
	animate(visual, alpha = 175, pixel_x = to_x, pixel_y = to_y, time = 0.3 SECONDS, transform = M, easing = CUBIC_EASING)
	sleep(0.1 SECONDS)
	animate(visual, alpha = 0, transform = matrix(), time = 0.1 SECONDS, flags = ANIMATION_PARALLEL)


/**
 * Called when a movable changes z-levels.
 *
 * Arguments:
 * * old_turf - The previous turf they were on before.
 * * new_turf - The turf they have now entered.
 * * same_z_layer - If their old and new z levels are on the same level of plane offsets or not
 * * notify_contents - Whether or not to notify the movable's contents that their z-level has changed. NOTE, IF YOU SET THIS, YOU NEED TO MANUALLY SET PLANE OF THE CONTENTS LATER
 */
/// Переставляет себя на плоскости нового этажа стопки. По содержимому не спускается: его обходит onTransitZ().
/atom/movable/proc/update_plane_offset(old_z, new_z)
	var/new_offset = new_z ? GET_Z_PLANE_OFFSET(new_z) : 0
	if(!plane_offset_stale && (old_z ? GET_Z_PLANE_OFFSET(old_z) : 0) == new_offset)
		return
	if(plane_offset_stale)
		plane_offset_stale = FALSE
	set_plane_offset(new_offset)

/// Ставит атом, его оверлеи этажа и вис-детей с TRAIT_VIS_ON_CARRIER_FLOOR на плоскости этажа new_offset.
/atom/movable/proc/set_plane_offset(new_offset)
	SET_PLANE_W_SCALAR(src, PLANE_TO_TRUE(plane), new_offset)

	update_appearance()
	if(glow_overlay || exposure_overlay)
		update_bloom()

	if(update_on_z)
		for(var/image/update as anything in update_on_z)
			SET_PLANE_W_SCALAR(update, PLANE_TO_TRUE(update.plane), new_offset)
	if(update_overlays_on_z)
		cut_overlay(update_overlays_on_z)
		for(var/mutable_appearance/update as anything in update_overlays_on_z)
			SET_PLANE_W_SCALAR(update, PLANE_TO_TRUE(update.plane), new_offset)
		add_overlay(update_overlays_on_z)
	for(var/atom/movable/vis_child in vis_contents)
		if(HAS_TRAIT(vis_child, TRAIT_VIS_ON_CARRIER_FLOOR))
			vis_child.set_plane_offset(new_offset)

/// Показывает вис-ребёнка без своего loc на этаже носителя; при смене этажа носителя он переезжает следом.
/atom/movable/proc/add_vis_on_floor(atom/movable/child)
	ADD_TRAIT(child, TRAIT_VIS_ON_CARRIER_FLOOR, INNATE_TRAIT)
	vis_contents += child
	if(SSmapping.max_plane_offset)
		child.set_plane_offset(GET_TURF_PLANE_OFFSET(src))

/// Оверлей с явной плоскостью, который переезжает на этаж вместе с атомом без пересборки в update_overlays().
/atom/movable/proc/add_floor_overlay(mutable_appearance/overlay)
	LAZYADD(update_overlays_on_z, overlay)
	add_overlay(overlay)

/**
* A wrapper for setDir that should only be able to fail by living mobs.
*
* Called from [/atom/movable/proc/keyLoop], this exists to be overwritten by living mobs with a check to see if we're actually alive enough to change directions
*/
/atom/movable/proc/keybind_face_direction(direction)
	setDir(direction)

// ===== Спатиал-грид: важное рекурсивное содержимое (порт tg) =====
//
// movable из грид-канала (слышащий атом, моб с клиентом) числится в
// important_recursive_contents у себя и у каждого вложенного loc. Когда
// контейнер пересекает границу ячеек грида, он перекладывает содержимое
// своих каналов между ячейками (см. Moved в atoms_movement.dm).

/atom/movable/Exited(atom/movable/gone, atom/newLoc)
	. = ..()

	if(!LAZYLEN(gone.important_recursive_contents))
		return
	var/list/nested_locs = get_nested_locs(src) + src
	for(var/channel in gone.important_recursive_contents)
		for(var/atom/movable/location as anything in nested_locs)
			LAZYINITLIST(location.important_recursive_contents)
			var/list/recursive_contents = location.important_recursive_contents
			LAZYINITLIST(recursive_contents[channel])
			recursive_contents[channel] -= gone.important_recursive_contents[channel]
			//все важные recursive-каналы здесь также являются грид-каналами
			//с совпадающими строковыми ключами, поэтому
			//опустевший канал сразу снимает и грид-осведомлённость
			if(!length(recursive_contents[channel]))
				SSspatial_grid.remove_grid_awareness(location, channel)
			ASSOC_UNSETEMPTY(recursive_contents, channel)
			UNSETEMPTY(location.important_recursive_contents)

/atom/movable/Entered(atom/movable/arrived, atom/oldLoc)
	. = ..()

	if(!LAZYLEN(arrived.important_recursive_contents))
		return
	var/list/nested_locs = get_nested_locs(src) + src
	for(var/channel in arrived.important_recursive_contents)
		for(var/atom/movable/location as anything in nested_locs)
			LAZYINITLIST(location.important_recursive_contents)
			var/list/recursive_contents = location.important_recursive_contents
			LAZYINITLIST(recursive_contents[channel])
			if(!length(recursive_contents[channel]))
				SSspatial_grid.add_grid_awareness(location, channel)
			recursive_contents[channel] |= arrived.important_recursive_contents[channel]

///стать слышащим: попасть в HEARING-канал ячейки грида и в
///important_recursive_contents всех вложенных locs
/atom/movable/proc/become_hearing_sensitive(trait_source = TRAIT_GENERIC)
	var/already_hearing_sensitive = HAS_TRAIT(src, TRAIT_HEARING_SENSITIVE)
	ADD_TRAIT(src, TRAIT_HEARING_SENSITIVE, trait_source)
	if(already_hearing_sensitive) //повторная регистрация продублирует нас в каналах
		return

	for(var/atom/movable/location as anything in get_nested_locs(src) + src)
		LAZYINITLIST(location.important_recursive_contents)
		var/list/recursive_contents = location.important_recursive_contents
		if(!length(recursive_contents[RECURSIVE_CONTENTS_HEARING_SENSITIVE]))
			SSspatial_grid.add_grid_awareness(location, SPATIAL_GRID_CONTENTS_TYPE_HEARING)
		recursive_contents[RECURSIVE_CONTENTS_HEARING_SENSITIVE] += list(src)

	var/turf/our_turf = get_turf(src)
	SSspatial_grid.add_grid_membership(src, our_turf, SPATIAL_GRID_CONTENTS_TYPE_HEARING)

/**
 * Перестать быть слышащим, если не осталось других источников трейта.
 *
 * * trait_source - источник трейта или ALL для принудительного снятия
 */
/atom/movable/proc/lose_hearing_sensitivity(trait_source = TRAIT_GENERIC)
	if(!HAS_TRAIT(src, TRAIT_HEARING_SENSITIVE))
		return
	REMOVE_TRAIT(src, TRAIT_HEARING_SENSITIVE, trait_source)
	if(HAS_TRAIT(src, TRAIT_HEARING_SENSITIVE))
		return

	var/turf/our_turf = get_turf(src)
	SSspatial_grid.remove_grid_membership(src, our_turf, SPATIAL_GRID_CONTENTS_TYPE_HEARING)

	for(var/atom/movable/location as anything in get_nested_locs(src) + src)
		var/list/recursive_contents = location.important_recursive_contents
		if(!recursive_contents)
			continue
		recursive_contents[RECURSIVE_CONTENTS_HEARING_SENSITIVE] -= src
		if(!length(recursive_contents[RECURSIVE_CONTENTS_HEARING_SENSITIVE]))
			SSspatial_grid.remove_grid_awareness(location, SPATIAL_GRID_CONTENTS_TYPE_HEARING)
		ASSOC_UNSETEMPTY(recursive_contents, RECURSIVE_CONTENTS_HEARING_SENSITIVE)
		UNSETEMPTY(location.important_recursive_contents)

///Register a cleanable/remains/ground-trash atom in the service-bot grid.
/atom/movable/proc/become_cleanbot_targetable()
	register_grid_target(SPATIAL_GRID_CONTENTS_TYPE_CLEANBOT_TARGETS)

// Контейнер при движении переносит цели вместе с собой.
/atom/movable/proc/register_grid_target(channel)
	if(important_recursive_contents && (src in important_recursive_contents[channel]))
		return

	for(var/atom/movable/movable_loc as anything in get_nested_locs(src) + src)
		LAZYINITLIST(movable_loc.important_recursive_contents)
		var/list/recursive_contents = movable_loc.important_recursive_contents
		if(!length(recursive_contents[channel]))
			SSspatial_grid.add_grid_awareness(movable_loc, channel)
		LAZYINITLIST(recursive_contents[channel])
		recursive_contents[channel] |= src

	SSspatial_grid.add_grid_membership(src, get_turf(src), channel)

///Remove a service-bot target from both its cell and nested-loc bookkeeping.
/atom/movable/proc/lose_cleanbot_targetable()
	unregister_grid_target(SPATIAL_GRID_CONTENTS_TYPE_CLEANBOT_TARGETS)

/atom/movable/proc/unregister_grid_target(channel)
	if(!important_recursive_contents || !(src in important_recursive_contents[channel]))
		return

	SSspatial_grid.remove_grid_membership(src, get_turf(src), channel)

	for(var/atom/movable/movable_loc as anything in get_nested_locs(src) + src)
		var/list/recursive_contents = movable_loc.important_recursive_contents
		if(!recursive_contents)
			continue
		recursive_contents[channel] -= src
		if(!length(recursive_contents[channel]))
			SSspatial_grid.remove_grid_awareness(movable_loc, channel)
		ASSOC_UNSETEMPTY(recursive_contents, channel)
		UNSETEMPTY(movable_loc.important_recursive_contents)

///при логине: прописать моба в CLIENTS-канал грида и вложенных locs
/mob/proc/enable_client_mobs_in_contents()
	//идемпотентно: повторный Login на том же мобе не должен дублировать записи
	if(important_recursive_contents && (src in important_recursive_contents[RECURSIVE_CONTENTS_CLIENT_MOBS]))
		return

	for(var/atom/movable/movable_loc as anything in get_nested_locs(src) + src)
		LAZYINITLIST(movable_loc.important_recursive_contents)
		var/list/recursive_contents = movable_loc.important_recursive_contents
		if(!length(recursive_contents[RECURSIVE_CONTENTS_CLIENT_MOBS]))
			SSspatial_grid.add_grid_awareness(movable_loc, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS)
		LAZYINITLIST(recursive_contents[RECURSIVE_CONTENTS_CLIENT_MOBS])
		recursive_contents[RECURSIVE_CONTENTS_CLIENT_MOBS] |= src

	var/turf/our_turf = get_turf(src)
	SSspatial_grid.add_grid_membership(src, our_turf, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS)

///при логауте: убрать моба из CLIENTS-канала грида и вложенных locs
/mob/proc/clear_important_client_contents()
	//Logout бывает и у мобов, которые в канал не попадали
	if(!important_recursive_contents || !(src in important_recursive_contents[RECURSIVE_CONTENTS_CLIENT_MOBS]))
		return

	var/turf/our_turf = get_turf(src)
	SSspatial_grid.remove_grid_membership(src, our_turf, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS)

	for(var/atom/movable/movable_loc as anything in get_nested_locs(src) + src)
		LAZYINITLIST(movable_loc.important_recursive_contents)
		var/list/recursive_contents = movable_loc.important_recursive_contents
		LAZYINITLIST(recursive_contents[RECURSIVE_CONTENTS_CLIENT_MOBS])
		recursive_contents[RECURSIVE_CONTENTS_CLIENT_MOBS] -= src
		if(!length(recursive_contents[RECURSIVE_CONTENTS_CLIENT_MOBS]))
			SSspatial_grid.remove_grid_awareness(movable_loc, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS)
		ASSOC_UNSETEMPTY(recursive_contents, RECURSIVE_CONTENTS_CLIENT_MOBS)
		UNSETEMPTY(movable_loc.important_recursive_contents)
