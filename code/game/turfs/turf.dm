GLOBAL_LIST_EMPTY(station_turfs)

/// Any floor or wall. What makes up the station and the rest of the map.
/turf
	icon = 'icons/turf/floors.dmi'
	flags_1 = CAN_BE_DIRTY_1
	// Без VIS_INHERIT_PLANE: он схлопывал содержимое нижнего этажа на плоскость контейнера, ломая порядок слоёв и свет.
	vis_flags = VIS_INHERIT_ID // Important for interaction with and visualization of openspace.
	luminosity = 1

	/// Битовая укладка булевых свойств турфа, см. TURF_* в code/__DEFINES/turf_flags.dm.
	/// Одиннадцать отдельных переменных стоили по 6.4 МБ адресного пространства каждая.
	var/turf_flags = TURF_FLAGS_DEFAULT

	// baseturfs can be either a list or a single turf type.
	// In class definition like here it should always be a single type.
	// A list will be created in initialization that figures out the baseturf's baseturf etc.
	// In the case of a list it is sorted from bottom layer to top.
	// This shouldn't be modified directly, use the helper procs.
	var/list/baseturfs = /turf/baseturf_bottom

	var/initial_temperature = T20C
	/// Heat stored in the turf frame itself (walls, windows, solid plating).
	/// Carried by the superconduction pass in LINDA_turf_tile.dm; open turfs
	/// keep their authoritative temperature in the air mixture instead.
	var/temperature = T20C
	var/to_be_destroyed = 0 //Used for fire, if a melting temperature was reached, it will be destroyed
	var/max_fire_temperature_sustained = 0 //The max temperature of the fire which it was subjected to

	var/blocks_air = FALSE

	var/list/image/blueprint_data //for the station blueprints, images of objects eg: pipes

	var/explosion_level = 0	//for preventing explosion dodging
	var/explosion_id = 0


	var/bullet_bounce_sound = 'sound/weapons/bulletremove.ogg' //sound played when a shell casing is ejected ontop of the turf.
							//IE if the turf is supposed to be water, set TRUE.


	///the holodeck can load onto this turf if TRUE

	/// If there's a tile over a basic floor that can be ripped out

	///ухо спатиал-грида, назначенное на этот турф текущим запросом
	///get_hearers_in_view(); живёт только внутри одного вызова
	var/mob/oranges_ear/assigned_oranges_ear

	var/rcd_memory

/turf/vv_edit_var(var_name, new_value)
	var/static/list/banned_edits = list("x", "y", "z")
	if(var_name in banned_edits)
		return FALSE
	. = ..()

/**
 * Turf Initialize
 *
 * Doesn't call parent, see [/atom/proc/Initialize]
 */
/turf/Initialize(mapload)
	SHOULD_CALL_PARENT(FALSE)
	if(flags_1 & INITIALIZED_1)
		stack_trace("Warning: [src]([type]) initialized multiple times!")
	flags_1 |= INITIALIZED_1

	// Турф нижнего этажа стопки живёт на смещённых плоскостях, чтобы его собирал свой набор plane master'ов.
	var/max_plane_offset = SSmapping.max_plane_offset
	if(max_plane_offset)
		var/plane_offset = GET_Z_PLANE_OFFSET(z)
		if(plane_offset)
			var/true_plane = SSmapping.plane_offset_to_true?["[plane]"]
			if(isnull(true_plane))
				true_plane = plane
			SET_PLANE_W_SCALAR(src, true_plane, plane_offset)

	// by default, vis_contents is inherited from the turf that was here before
	if(length(vis_contents))
		vis_contents.Cut()

	if(color) // is this being used? This is here because parent isn't being called
		add_atom_colour(color, FIXED_COLOUR_PRIORITY)

	// BYOND платит за каждую ЗАПИСАННУЮ переменную инстанса независимо от того, равно ли
	// записанное значение типовому дефолту (замерено: ~16 Б на слот, ступенями по четыре).
	// У /turf оба дефолта - T20C, то есть на подавляющем большинстве турфов эта запись
	// покупала слот под значение, которое там и так стояло.
	if(temperature != initial_temperature)
		temperature = initial_temperature
	if(islist(baseturfs))
		if(!length(baseturfs))
			assemble_baseturfs()
	else
		var/turf/initial_target = baseturfs
		if(!initial_target || initial(initial_target.baseturfs) != initial_target)
			assemble_baseturfs()

	if(length(contents))
		levelupdate()
	if(smooth)
		queue_smooth(src)

	if(GLOB.cameranet && length(GLOB.cameranet.chunks))
		visibilityChanged()

	if(length(contents))
		//Снимок: Entered() у дыры роняет группу целиком и правит contents по ходу.
		for(var/atom/movable/AM as anything in contents.Copy())
			Entered(AM)

	var/area/A = loc
	if(TURF_NEEDS_OWN_FULLBRIGHT(src, A))
		update_fullbright_overlay(A)

	if(turf_flags & TURF_REQUIRES_ACTIVATION)
		CALCULATE_ADJACENT_TURFS(src)

	if (light_power && light_range)
		update_light()

	// Уведомляем вертикальных соседей о новом турфе: для этого достаточно
	// прямого поиска по таблице связок, без вызова get_turf_above/below.
	var/list/z_above = SSmapping.z_level_above
	if(z_above && z <= length(z_above))
		var/above_z = z_above[z]
		if(above_z)
			var/turf/T = locate(x, y, above_z)
			if(T)
				T.multiz_turf_new(src, DOWN)
	var/list/z_below = SSmapping.z_level_below
	if(z_below && z <= length(z_below))
		var/below_z = z_below[z]
		if(below_z)
			var/turf/T = locate(x, y, below_z)
			if(T)
				T.multiz_turf_new(src, UP)


	if (opacity)
		lighting_flags |= TURF_HAS_OPAQUE_ATOM

	// apply materials properly from the default custom_materials value
	if(length(custom_materials))
		set_custom_materials(custom_materials)

	ComponentInitialize()
	if(isopenturf(src))
		var/turf/open/O = src
		__auxtools_update_turf_temp_info(isspaceturf(get_z_base_turf()) && !O.planetary_atmos)
	else
		update_air_ref(-1)
		__auxtools_update_turf_temp_info(isspaceturf(get_z_base_turf()))

	return INITIALIZE_HINT_NORMAL

/turf/proc/__auxtools_update_turf_temp_info()

/turf/return_temperature()
	return temperature

/turf/proc/set_temperature(new_temperature)
	temperature = new_temperature

/turf/proc/Initalize_Atmos(times_fired)
	CALCULATE_ADJACENT_TURFS(src)

/turf/HandleTurfChange(turf/T)
	for(var/obj/effect/decal/decal in src)
		decal.HandleTurfChange(T)
	for(var/obj/structure/transport/linear/transport_module in src)
		transport_module.HandleTurfChange(T)
	if(!(turf_flags & TURF_INTACT) && isopenturf(src))
		for(var/mob/living/simple_animal/hostile/floor_cluwne/cluwne in src)
			cluwne.expose_on_uncovered_floor(src)

/turf/Destroy(force)
	. = QDEL_HINT_IWILLGC
	var/is_changeturf = turf_flags & TURF_CHANGING
	if(!is_changeturf)
		stack_trace("Incorrect turf deletion")
	turf_flags &= ~TURF_CHANGING
	var/turf/T = SSmapping.get_turf_above(src)
	if(T)
		T.multiz_turf_del(src, DOWN)
	T = SSmapping.get_turf_below(src)
	if(T)
		T.multiz_turf_del(src, UP)
	if(force || !is_changeturf)
		if(lighting_object)
			qdel(lighting_object, force = TRUE)
	if(force)
		..()
		//this will completely wipe turf state
		// Use /turf/open/space, not world.turf (/turf/open/space/basic): /basic
		// has an empty New() without ..() that deliberately skips Initialize for
		// map loader performance, which leaves the replacement turf with null
		// air and unregistered from auxmos. The preceding /turf/open/Destroy
		// already deregistered us from auxmos via update_air_ref(-1), so without
		// a proper Initialize on the replacement, adjacent turfs end up with
		// stale adjacency and auxmos can panic on the orphaned slot (surfacing
		// as an empty "uncaught runtime error:" via /world/Error with null E).
		var/turf/B = new /turf/open/space(src)
		for(var/A in B.contents)
			qdel(A)
		return
	// Skip during ChangeTurf for non-opaque turfs — the new turf's Initialize() handles it.
	// Opaque turfs (walls) must still notify cameranet: updateVisibility() early-returns
	// for non-opaque atoms, so the new turf's Initialize won't trigger the camera update.
	if(!is_changeturf || opacity)
		visibilityChanged()
	QDEL_LIST(blueprint_data)
	flags_1 &= ~INITIALIZED_1
	turf_flags &= ~TURF_REQUIRES_ACTIVATION
	..()

	if(!is_changeturf)
		vis_contents.Cut()

/turf/on_attack_hand(mob/user)
	user.Move_Pulled(src)

/turf/proc/multiz_turf_del(turf/T, dir)
	SEND_SIGNAL(src, COMSIG_TURF_MULTIZ_DEL, T, dir)

/turf/proc/multiz_turf_new(turf/T, dir)
	SEND_SIGNAL(src, COMSIG_TURF_MULTIZ_NEW, T, dir)

/turf/proc/shows_level_below()
	var/turf/our_turf = src
	return HAS_TRAIT(our_turf, TURF_Z_TRANSPARENT_TRAIT)

/turf/proc/zfall_if_on_turf(atom/movable/movable)
	if(QDELETED(movable) || movable.loc != src)
		return
	zFall(movable)

/**
 * Check whether the specified turf is blocked by something dense inside it with respect to a specific atom.
 *
 * Returns truthy value TURF_BLOCKED_TURF_DENSE if the turf is blocked because the turf itself is dense.
 * Returns truthy value TURF_BLOCKED_CONTENT_DENSE if one of the turf's contents is dense and would block
 * a source atom's movement.
 * Returns falsey value TURF_NOT_BLOCKED if the turf is not blocked.
 *
 * Arguments:
 * * exclude_mobs - If TRUE, ignores dense mobs on the turf.
 * * source_atom - If this is not null, will check whether any contents on the turf can block this atom specifically. Also ignores itself on the turf.
 * * ignore_atoms - Check will ignore any atoms in this list. Useful to prevent an atom from blocking itself on the turf.
 */
/turf/proc/is_blocked_turf(exclude_mobs = FALSE, source_atom = null, list/ignore_atoms, type_list = FALSE)
	if(density)
		return TRUE

	for(var/atom/movable/movable_content as anything in contents)
		// We don't want to block ourselves
		if((movable_content == source_atom))
			continue
		// don't consider ignored atoms or their types
		if(length(ignore_atoms))
			if(!type_list && (movable_content in ignore_atoms))
				continue
			else if(type_list && is_type_in_list(movable_content, ignore_atoms))
				continue

		// If the thing is dense AND we're including mobs or the thing isn't a mob AND if there's a source atom and
		// it cannot pass through the thing on the turf,  we consider the turf blocked.
		if(movable_content.density && (!exclude_mobs || !ismob(movable_content)))
			if(source_atom && movable_content.CanPass(source_atom, get_dir(src, source_atom)))
				continue
			return TRUE
	return FALSE

/**
 * Checks whether the specified turf is blocked by something dense inside it, but ignores anything with the climbable trait
 *
 * Works similar to is_blocked_turf(), but ignores climbables and has less options. Primarily added for jaunting checks
 */
/turf/proc/is_blocked_turf_ignore_climbable()
	if(density)
		return TRUE

	for(var/atom/movable/atom_content as anything in contents)
		if(atom_content.density && !(atom_content.flags_1 & ON_BORDER_1) && !HAS_TRAIT(atom_content, TRAIT_CLIMBABLE))
			return TRUE
	return FALSE

//zPassIn doesn't necessarily pass an atom!
//direction is direction of travel of air
/turf/proc/zPassIn(atom/movable/A, direction, turf/source)
	return FALSE

//direction is direction of travel of air
/turf/proc/zPassOut(atom/movable/A, direction, turf/destination)
	return FALSE

//direction is direction of travel of air
/turf/proc/zAirIn(direction, turf/source)
	return FALSE

//direction is direction of travel of air
/turf/proc/zAirOut(direction, turf/source)
	return FALSE

/// Приземление: зовётся на каждый пролетевший этаж и может остановить падение. Флаги FALL_* в movement.dm.
/turf/proc/zImpact(atom/movable/falling, levels = 1, turf/prev_turf, flags = NONE, list/falling_movables)
	if(QDELETED(falling))
		return FALSE
	//Тот же состав группы, что уехал вниз в zFall(), иначе буксируемый долетит без приземления.
	if(!falling_movables)
		falling_movables = falling.get_z_move_affected(ZMOVE_INCLUDE_PULLED)
	var/list/falling_mov_names = list()
	for(var/atom/movable/falling_mov as anything in falling_movables)
		falling_mov_names += falling_mov.name
	for(var/atom/thing as anything in contents)
		flags |= thing.intercept_zImpact(falling_movables, levels)
		if(flags & FALL_STOP_INTERCEPTING)
			break
	if(prev_turf && !(flags & FALL_NO_MESSAGE))
		for(var/mov_name in falling_mov_names)
			prev_turf.visible_message("<span class='danger'>[mov_name] проваливается сквозь [prev_turf]!</span>")
	if(!(flags & FALL_INTERCEPTED) && zFall(falling, levels + 1, falling_movables = falling_movables))
		return FALSE
	for(var/atom/movable/falling_mov as anything in falling_movables)
		//Стак сливается с нижним прямо в forceMove и удаляется: дальше его двигать нельзя.
		if(QDELETED(falling_mov))
			continue
		if(!(flags & FALL_RETAIN_PULL) && falling_mov.pulling && !(falling_mov.pulling in falling_movables))
			falling_mov.stop_pulling()
		if(!(flags & FALL_INTERCEPTED))
			falling_mov.onZImpact(src, levels)
		if(!QDELETED(falling_mov) && falling_mov.pulledby && (falling_mov.z != falling_mov.pulledby.z || get_dist(falling_mov, falling_mov.pulledby) > 1))
			falling_mov.pulledby.stop_pulling()
	return TRUE

/// Роняет движимое со всем, что на нём, на этаж ниже и зовёт zImpact(). При отрицательной гравитации низ находится сверху.
/turf/proc/zFall(atom/movable/falling, levels = 1, force = FALSE, falling_from_move = FALSE, list/falling_movables)
	if(QDELETED(falling))
		return FALSE
	var/direction = DOWN
	if(falling.has_gravity(src) <= NEGATIVE_GRAVITY)
		direction = UP
	var/turf/target = get_step_multiz(src, direction)
	//Флаг падения ставит вызывающий (Enter/Entered у openspace), поэтому любой ранний отказ обязан его снять.
	if(!target)
		falling.set_currently_z_moving(FALSE, TRUE)
		return FALSE
	var/is_living = isliving(falling)
	if(!is_living && !isobj(falling))
		falling.set_currently_z_moving(FALSE, TRUE)
		return FALSE
	if(is_living)
		var/mob/living/falling_living = falling
		if(falling_living.buckled)
			falling = falling_living.buckled
	if(!falling_from_move && falling.currently_z_moving)
		return FALSE
	if(!force && !falling.can_z_move(direction, src, target, ZMOVE_FALL_FLAGS))
		falling.set_currently_z_moving(FALSE, TRUE)
		return FALSE

	// Чтобы Entered() на целевом турфе не запустил падение повторно. Снимается в zMove().
	falling.set_currently_z_moving(CURRENTLY_Z_FALLING)
	//Состав группы не меняется между этажами: forceMove под currently_z_moving захваты не рвёт.
	if(!falling_movables)
		falling_movables = falling.get_z_move_affected(ZMOVE_INCLUDE_PULLED)
	falling.zMove(null, target, ZMOVE_CHECK_PULLEDBY|ZMOVE_INCLUDE_PULLED, falling_movables)
	target.zImpact(falling, levels, src, falling_movables = falling_movables)

	return TRUE

/turf/proc/handleRCL(obj/item/rcl/C, mob/user)
	if(C.loaded)
		for(var/obj/structure/cable/LC in src)
			if(!LC.d1 || !LC.d2)
				LC.handlecable(C, user)
				return
		C.loaded.place_turf(src, user)
		if(C.wiring_gui_menu)
			C.wiringGuiUpdate(user)
		C.is_empty(user)

/turf/attackby(obj/item/C, mob/user, params)
	if(..())
		return TRUE
	if(can_lay_cable() && istype(C, /obj/item/stack/cable_coil))
		var/obj/item/stack/cable_coil/coil = C
		for(var/obj/structure/cable/LC in src)
			if(!LC.d1 || !LC.d2)
				LC.attackby(C,user)
				return
		coil.place_turf(src, user)
		return TRUE

	else if(istype(C, /obj/item/rcl))
		handleRCL(C, user)

	return FALSE

//There's a lot of QDELETED() calls here if someone can figure out how to optimize this but not runtime when something gets deleted by a Bump/CanPass/Cross call, lemme know or go ahead and fix this mess - kevinz000
// Test if a movable can enter this turf. Send no_side_effects = TRUE to prevent bumping.
/turf/Enter(atom/movable/mover, atom/oldloc, no_side_effects = FALSE) // BLUEMOON EDIT
	// Do not call ..()
	// Byond's default turf/Enter() doesn't have the behaviour we want with Bump()
	// By default byond will call Bump() on the first dense object in contents
	// Here's hoping it doesn't stay like this for years before we finish conversion to step_
	var/atom/firstbump
	var/canPassSelf = CanPass(mover, src)
	if(canPassSelf || (mover.movement_type & PHASING))
		for(var/i in contents)
			if(QDELETED(mover))
				return FALSE		//We were deleted, do not attempt to proceed with movement.
			if(i == mover || i == mover.loc) // Multi tile objects and moving out of other objects
				continue
			var/atom/movable/thing = i
			if(!thing.Cross(mover))
				// MODULAR_JUICY-ADD
				if(no_side_effects)
					return FALSE
				// MODULAR_JUICY-ADD
				if(QDELETED(mover))		//Mover deleted from Cross/CanPass, do not proceed.
					return FALSE
				if((mover.movement_type & PHASING))
					mover.Bump(thing)
					continue
				else
					if(!firstbump || ((thing.layer > firstbump.layer || thing.flags_1 & ON_BORDER_1) && !(firstbump.flags_1 & ON_BORDER_1)))
						firstbump = thing
	if(QDELETED(mover))					//Mover deleted from Cross/CanPass/Bump, do not proceed.
		return FALSE
	if(!canPassSelf)	//Even if mover is unstoppable they need to bump us.
		firstbump = src
	if(firstbump)
		mover.Bump(firstbump)
		if(QDELETED(mover) || mover.loc != oldloc)
			return FALSE
		return (mover.movement_type & PHASING)
	return TRUE

/turf/Exit(atom/movable/mover, atom/newloc)
	. = ..()
	if(!. || QDELETED(mover))
		return FALSE
	// Only atoms that declare blocks_exit_checks can refuse an exit. Skipping the
	// rest matters because this loop used to run Uncross() on every single thing
	// standing in the turf - 553k calls in 78 seconds of a crowded round.
	for(var/atom/movable/thing as anything in contents)
		if(thing == mover || !thing.blocks_exit_checks)
			continue
		if(!thing.Uncross(mover, newloc))
			if(thing.flags_1 & ON_BORDER_1)
				mover.Bump(thing)
			if(!(mover.movement_type & PHASING))
				return FALSE
		if(QDELETED(mover))
			return FALSE		//We were deleted.

/turf/Entered(atom/movable/AM)
	..()
	if(explosion_level && AM.ex_check(explosion_id))
		AM.ex_act(EXPLOSION_SEVERITY_FOR(AM, explosion_level))

	// If an opaque movable atom moves around we need to potentially update visibility.
	// During bulk operations (shuttle moves), skip — batch recalc handles it after.
	if(!GLOB.lighting_defer_active)
		if(AM.opacity)
			lighting_flags |= TURF_HAS_OPAQUE_ATOM // Make sure to do this before reconsider_lights(), incase we're on instant updates. Guaranteed to be on in this case.
			reconsider_lights()
		// Non-opaque atoms with shadow_weight still cast partial contact shadows (incremental — no contents scan)
		else if(AM.shadow_weight > 0)
			adjust_shadow_weight(AM.shadow_weight)


/turf/open/Entered(atom/movable/AM)
	..()
	//Вошедший мог не пережить вход: /turf/Entered добивает его ex_act()`ом, пока турф
	//держит explosion_level (взрыв ещё идёт). Ронять труп на этаж ниже нельзя - doMove
	//отказывает qdel-нутому и пишет стектрейс (раунд 10137: тубы, прутья, кабель,
	//листы металла и рамки камер, разлетевшиеся взрывом над опенспейсом)
	if(QDELETED(AM))
		return
	//melting
	if(isobj(AM) && air && air.return_temperature() > T0C)
		var/obj/O = AM
		if(O.obj_flags & FROZEN)
			O.make_unfrozen()

/turf/proc/is_plasteel_floor()
	return FALSE

// A proc in case it needs to be recreated or badmins want to change the baseturfs
/turf/proc/assemble_baseturfs(turf/fake_baseturf_type)
	var/static/list/created_baseturf_lists = list()
	var/turf/current_target
	if(fake_baseturf_type)
		if(length(fake_baseturf_type)) // We were given a list, just apply it and move on
			baseturfs = fake_baseturf_type
			return
		current_target = fake_baseturf_type
	else
		if(length(baseturfs))
			return // No replacement baseturf has been given and the current baseturfs value is already a list/assembled
		if(!baseturfs)
			current_target = initial(baseturfs) || type // This should never happen but just in case...
			stack_trace("baseturfs var was null for [type]. Failsafe activated and it has been given a new baseturfs value of [current_target].")
		else
			// Однослойный baseturf уже собран: не тратим lookup в created_baseturf_lists на каждый турф.
			if(!islist(baseturfs))
				var/turf/initial_target = baseturfs
				if(initial(initial_target.baseturfs) == initial_target)
					return baseturfs
			current_target = baseturfs

	// If we've made the output before we don't need to regenerate it
	if(created_baseturf_lists[current_target])
		var/list/premade_baseturfs = created_baseturf_lists[current_target]
		if(length(premade_baseturfs))
			baseturfs = premade_baseturfs.Copy()
		else if(baseturfs != premade_baseturfs)
			baseturfs = premade_baseturfs
		return baseturfs

	var/turf/next_target = initial(current_target.baseturfs)
	//Most things only have 1 baseturf so this loop won't run in most cases
	if(current_target == next_target)
		// та же экономия слота, что и с temperature: обычно current_target уже равен
		// типовому дефолту baseturfs, и запись покупала слот впустую
		if(baseturfs != current_target)
			baseturfs = current_target
		created_baseturf_lists[current_target] = current_target
		return current_target
	var/list/new_baseturfs = list(current_target)
	for(var/i=0;current_target != next_target;i++)
		if(i > 100)
			// A baseturfs list over 100 members long is silly
			// Because of how this is all structured it will only runtime/message once per type
			stack_trace("A turf <[type]> created a baseturfs list over 100 members long. This is most likely an infinite loop.")
			message_admins("A turf <[type]> created a baseturfs list over 100 members long. This is most likely an infinite loop.")
			break
		new_baseturfs.Insert(1, next_target)
		current_target = next_target
		next_target = initial(current_target.baseturfs)

	baseturfs = new_baseturfs
	created_baseturf_lists[new_baseturfs[new_baseturfs.len]] = new_baseturfs.Copy()
	return new_baseturfs

/turf/proc/levelupdate()
	if(!length(contents))
		return
	for(var/obj/O in src)
		if(O.flags_1 & INITIALIZED_1)
			// SEND_SIGNAL(O, COMSIG_OBJ_HIDE, intact)
			O.hide(turf_flags & TURF_INTACT)

// override for space turfs, since they should never hide anything
/turf/open/space/levelupdate()
	return

// Removes all signs of lattice on the pos of the turf -Donkieyo
/turf/proc/RemoveLattice()
	var/obj/structure/lattice/L = locate(/obj/structure/lattice, src)
	if(L && (L.flags_1 & INITIALIZED_1))
		qdel(L)

/turf/proc/phase_damage_creatures(damage,mob/U = null)//>Ninja Code. Hurts and knocks out creatures on this turf //NINJACODE
	for(var/mob/living/M in src)
		if(M==U)
			continue//Will not harm U. Since null != M, can be excluded to kill everyone.
		M.adjustBruteLoss(damage)
		M.Unconscious(damage * 4)
	for(var/obj/vehicle/sealed/mecha/M in src)
		M.take_damage(damage*2, BRUTE, MELEE, 1)

/turf/proc/Bless()
	new /obj/effect/blessing(src)

/turf/storage_contents_dump_act(datum/component/storage/src_object, mob/user)
	. = ..()
	if(.)
		return
	if(length(src_object.contents()))
		to_chat(usr, "<span class='notice'>You start dumping out the contents...</span>")
		if(!do_after(usr,20,target=src_object.parent))
			return FALSE

	var/list/things = src_object.contents()
	var/datum/progressbar/progress = new(user, things.len, src)
	while (do_after(usr, 1 SECONDS, src, NONE, FALSE, CALLBACK(src_object, TYPE_PROC_REF(/datum/component/storage, mass_remove_from_storage), src, things, progress, TRUE, user)))
		stoplag(1)
	progress.end_progress()

	return TRUE

//////////////////////////////
//Distance procs
//////////////////////////////

//Distance associates with all directions movement
/turf/proc/Distance(var/turf/T)
	return get_dist(src,T)

//  This Distance proc assumes that only cardinal movement is
//  possible. It results in more efficient (CPU-wise) pathing
//  for bots and anything else that only moves in cardinal dirs.
/turf/proc/Distance_cardinal(turf/T)
	if(!src || !T)
		return FALSE
	return abs(x - T.x) + abs(y - T.y)

////////////////////////////////////////////////////

/turf/singularity_act()
	if(in_virtual_safe_zone(src))
		return 0
	if(turf_flags & TURF_INTACT)
		for(var/obj/O in contents) //this is for deleting things like wires contained in the turf
			if(O.level != 1)
				continue
			if(O.invisibility == INVISIBILITY_MAXIMUM)
				O.singularity_act()
	ScrapeAway(flags = CHANGETURF_INHERIT_AIR)
	return(2)

/turf/proc/can_have_cabling()
	return TRUE

/turf/proc/can_lay_cable()
	return can_have_cabling() & !(turf_flags & TURF_INTACT)

/turf/proc/visibilityChanged()
	var/datum/cameranet/camnet = GLOB.cameranet
	// Чанки камер создаются лениво глазами ИИ; до первого такого запроса
	// обновлять нечего, а вызов на каждый турф старта стоил десятки секунд.
	if(!camnet || !length(camnet.chunks))
		return
	camnet.updateVisibility(src)
	// Обычно за статику отвечает сама сеть камер, но турф мог быть только что
	// пересоздан (ChangeTurf) - перевешиваем образ статики на новый турф.
	var/datum/camerachunk/chunk = camnet.chunkGenerated(x, y, z)
	if(chunk)
		chunk.reattach_static(src)

/turf/proc/burn_tile()

/turf/proc/is_shielded()

/turf/contents_explosion(severity, target, origin)
	var/affecting_level
	if(severity == 1)
		affecting_level = 1
	else if(is_shielded())
		affecting_level = 3
	else if(turf_flags & TURF_INTACT)
		affecting_level = 2
	else
		affecting_level = 1

	for(var/V in contents)
		var/atom/A = V
		if(!QDELETED(A) && A.level >= affecting_level)
			if(ismovable(A))
				var/atom/movable/AM = A
				if(!AM.ex_check(explosion_id))
					continue
			A.ex_act(EXPLOSION_SEVERITY_FOR(A, severity), target, origin)
			CHECK_TICK

/turf/wave_ex_act(power, datum/wave_explosion/explosion, dir)
	if(in_virtual_safe_zone(src))
		return power
	. = ..()
	var/affecting_level
	if(is_shielded())
		affecting_level = 3
	else if(turf_flags & TURF_INTACT)
		affecting_level = 2
	else
		affecting_level = 1
	for(var/atom/A as anything in contents)
		if(. <= 0)
			return FALSE
		if(QDELETED(A) || A.level < affecting_level)
			continue
		. = A.wave_explode(., explosion, dir)

/turf/narsie_act(force, ignore_mobs, probability = 20)
	. = (prob(probability) || force)
	for(var/I in src)
		var/atom/A = I
		if(ignore_mobs && ismob(A))
			continue
		if(ismob(A) || .)
			A.narsie_act()

/turf/ratvar_act(force, ignore_mobs, probability = 40)
	. = (prob(probability) || force)
	for(var/I in src)
		var/atom/A = I
		if(ignore_mobs && ismob(A))
			continue
		if(ismob(A) || .)
			A.ratvar_act()

//called on /datum/species/proc/altdisarm()
/turf/shove_act(mob/living/target, mob/living/user, pre_act = FALSE)
	var/list/possibilities
	for(var/obj/O in contents)
		if((O.obj_flags & SHOVABLE_ONTO))
			LAZYADD(possibilities, O)
		else if(!O.CanPass(target, src))
			return FALSE
	if(possibilities)
		var/obj/O = pick(possibilities)
		return O.shove_act(target, user)
	return FALSE

/turf/proc/get_smooth_underlay_icon(mutable_appearance/underlay_appearance, turf/asking_turf, adjacency_dir)
	underlay_appearance.icon = icon
	underlay_appearance.icon_state = icon_state
	underlay_appearance.dir = adjacency_dir
	return TRUE

/turf/proc/add_blueprints(atom/movable/AM)
	var/image/I = new
	I.appearance = AM.appearance
	I.appearance_flags = RESET_COLOR|RESET_ALPHA|RESET_TRANSFORM
	I.loc = src
	I.setDir(AM.dir)
	I.alpha = 128
	LAZYADD(blueprint_data, I)

/turf/proc/add_blueprints_preround(atom/movable/AM)
	if(!SSticker.HasRoundStarted())
		add_blueprints(AM)

/turf/proc/is_transition_turf()
	return

/turf/acid_act(acidpwr, acid_volume)
	if(in_virtual_safe_zone(src))
		return 0
	. = 1
	var/acid_type = /obj/effect/acid
	if(acidpwr >= 200) //alien acid power
		acid_type = /obj/effect/acid/alien
	var/has_acid_effect = FALSE
	for(var/obj/O in src)
		if((turf_flags & TURF_INTACT) && O.level == 1) //hidden under the floor
			continue
		if(istype(O, acid_type))
			var/obj/effect/acid/A = O
			A.acid_level = min(A.level + acid_volume * acidpwr, 12000)//capping acid level to limit power of the acid
			has_acid_effect = 1
			continue
		O.acid_act(acidpwr, acid_volume)
	if(!has_acid_effect)
		new acid_type(src, acidpwr, acid_volume)

/turf/proc/acid_melt()
	return

/turf/handle_fall(mob/faller, forced)
	SEND_SIGNAL(src, COMSIG_TURF_MOB_FALL, faller) //LIQUIDS ADD
	faller.lying = pick(90, 270)
	if(!forced)
		return
	if(has_gravity(src))
		playsound(src, "bodyfall", 50, TRUE)
	faller.drop_all_held_items()

/turf/proc/photograph(limit=20)
	var/image/I = new()
	I.add_overlay(src)
	for(var/V in contents)
		var/atom/A = V
		if(A.invisibility)
			continue
		I.add_overlay(A)
		if(limit)
			limit--
		else
			return I
	return I

/turf/AllowDrop()
	return TRUE

/turf/proc/add_vomit_floor(mob/living/M, toxvomit = NONE, purge_ratio = 0.1)

	var/obj/effect/decal/cleanable/vomit/V = new /obj/effect/decal/cleanable/vomit(src, M.get_static_viruses())
	// При слиянии декалей выбираем лужу того же типа, чтобы не затронуть следы Пустотника или засохшую рвоту.
	if(QDELETED(V))
		for(var/obj/effect/decal/cleanable/vomit/pool in src)
			if(pool.type == /obj/effect/decal/cleanable/vomit && !QDELETED(pool))
				V = pool
				break
	if(QDELETED(V))
		return
	if(toxvomit == VOMIT_NEBULA)
		V.icon_state = "vomitnebula_[rand(1, 4)]"
	else if(toxvomit == VOMIT_PURPLE)
		V.icon_state = "vomitpurp_[rand(1, 4)]"
	else if (toxvomit == VOMIT_TOXIC)
		V.icon_state = "vomittox_[rand(1, 4)]"
	else if (toxvomit == VOMIT_NANITE)
		V.name = "metallic slurry"
		V.desc = "A puddle of metallic slurry that looks vaguely like very fine sand. It almost seems like it's moving..."
		V.icon_state = "vomitnanite_[rand(1, 4)]"
	if (purge_ratio && iscarbon(M))
		clear_reagents_to_vomit_pool(M, V, purge_ratio)

/proc/clear_reagents_to_vomit_pool(mob/living/carbon/M, obj/effect/decal/cleanable/vomit/V, purge_ratio = 0.1)
	for(var/datum/reagent/consumable/R in M.reagents.reagent_list)                //clears the stomach of anything that might be digested as food
		if(R.nutriment_factor > 0)
			M.reagents.del_reagent(R.type)
	var/chemicals_lost = M.reagents.total_volume * purge_ratio
	M.reagents.trans_to(V, chemicals_lost)

//Whatever happens after high temperature fire dies out or thermite reaction works.
//Should return new turf
/turf/proc/Melt()
	return ScrapeAway(flags = CHANGETURF_INHERIT_AIR)

/turf/proc/get_yelling_resistance(power)
	. = 0
	// don't bother checking fulltile, we don't need accuracy
	var/obj/window = locate(/obj/structure/window) in src
	if(!window)
		window = locate(/obj/machinery/door/window) in src
	if(window)
		. += 4		// windows are minimally resistant
	// if there's more than one someone fucked up as that shouldn't happen
	var/obj/machinery/door/D = locate() in src
	if(D?.density)
		. += D.opacity? 29 : 19			// glass doors are slightly more resistant to screaming

/**
 * Returns adjacent turfs to this turf that are reachable, in all cardinal directions
 *
 * Arguments:
 * * caller: The movable, if one exists, being used for mobility checks to see what tiles it can reach
 * * ID: An ID card that decides if we can gain access to doors that would otherwise block a turf
 * * simulated_only: Do we only worry about turfs with simulated atmos, most notably things that aren't space?
*/
/turf/proc/reachableAdjacentTurfs(caller, ID, simulated_only)
	var/static/space_type_cache = typecacheof(/turf/open/space)
	. = list()

	for(var/iter_dir in GLOB.cardinals)
		var/turf/turf_to_check = get_step(src,iter_dir)
		if(!turf_to_check || (simulated_only && space_type_cache[turf_to_check.type]))
			continue
		if(turf_to_check.density || LinkBlockedWithAccess(turf_to_check, caller, ID))
			continue
		. += turf_to_check

/// Called when attempting to set fire to a turf
/turf/proc/IgniteTurf(power, fire_color="red")
	return FALSE

/// Returns adjacent turfs in cardinal directions that are reachable via atmos
/turf/proc/reachableAdjacentAtmosTurfs()
	return atmos_adjacent_turfs

/turf/closed/indestructible/fakedoor/engineering
	icon = 'icons/obj/doors/airlocks/station/engineering.dmi'

/turf/closed/indestructible/fakedoor/glass_airlock
	icon = 'icons/obj/doors/airlocks/external/external.dmi'
	opacity = FALSE

/turf/closed/indestructible/fakedoor/maintenance
	icon = 'icons/obj/doors/airlocks/hatch/maintenance.dmi'

/turf/closed/indestructible/reinforced
	parent_type = /turf/closed/indestructible/wall
	name = "reinforced wall"
	desc = "Огромный кусок усиленного металла, разделяющий помещения. Практически неуязвим для обычных методов разрушения."
	icon = 'icons/turf/walls/reinforced_wall.dmi'
	icon_state = "r_wall"
	canSmoothWith = list(
		/obj/structure/falsewall,
		/turf/closed/wall,
		/turf/closed/wall/r_wall,
		/turf/closed/indestructible/wall,
		/turf/closed/indestructible/reinforced,
	)

/turf/closed/wall/heretic_rust
	icon = 'icons/turf/walls/rusty_wall.dmi'
	icon_state = "wall"

/turf/open/floor/holofloor/beach/coast

/turf/open/floor/plating/heretic_rust
	icon_state = "plating_rust"

/turf/open/floor/wood/large

/turf/open/indestructible/dark
	icon_state = "darkfull"

/turf/open/indestructible/honk
	name = "bananium floor"
	icon_state = "bananium"
	footstep = null
	barefootstep = null
	clawfootstep = null
	heavyfootstep = null
	var/clown_step_sound = 'sound/effects/clownstep1.ogg'

/turf/open/indestructible/honk/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/slippery, 80)

/turf/open/indestructible/honk/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(ismob(arrived))
		playsound(src, clown_step_sound, 50, TRUE)

/turf/open/indestructible/light
	icon_state = "light_on-1"
	light_range = 3
	light_color = LIGHT_COLOR_CYAN
	light_on = TRUE

/turf/open/indestructible/meat
	icon_state = "darkfull"
	color = "#7a2f2f"
	footstep = FOOTSTEP_MEAT
	barefootstep = FOOTSTEP_MEAT
	clawfootstep = FOOTSTEP_MEAT
	heavyfootstep = FOOTSTEP_MEAT
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	baseturfs = /turf/open/indestructible/meat

/turf/open/indestructible/permalube
	parent_type = /turf/open/indestructible/honk

/turf/open/indestructible/white
	icon_state = "white"

/turf/open/indestructible/basalt
	name = "volcanic floor"
	icon = 'icons/turf/floors.dmi'
	icon_state = "basalt"
	base_icon_state = "basalt"
	footstep = FOOTSTEP_SAND
	barefootstep = FOOTSTEP_SAND
	clawfootstep = FOOTSTEP_SAND
	heavyfootstep = FOOTSTEP_GENERIC_HEAVY
	initial_gas_mix = LAVALAND_DEFAULT_ATMOS
	planetary_atmos = TRUE
	baseturfs = /turf/open/indestructible/basalt
	var/floor_variance = 15

/turf/open/indestructible/basalt/Initialize(mapload)
	. = ..()
	if(prob(floor_variance))
		icon_state = "[base_icon_state][rand(0,12)]"
	switch(icon_state)
		if("basalt1", "basalt2", "basalt3")
			set_light(2, 0.6, LIGHT_COLOR_LAVA)
		if("basalt5", "basalt9")
			set_light(1.4, 0.6, LIGHT_COLOR_LAVA)

/turf/open/indestructible/snow
	name = "snow"
	desc = "Выглядит холодным."
	icon = 'icons/turf/snow.dmi'
	icon_state = "snow"
	base_icon_state = "snow"
	footstep = FOOTSTEP_SAND
	barefootstep = FOOTSTEP_SAND
	clawfootstep = FOOTSTEP_SAND
	heavyfootstep = FOOTSTEP_GENERIC_HEAVY
	initial_gas_mix = ICEMOON_DEFAULT_ATMOS
	planetary_atmos = TRUE
	slowdown = 0
	bullet_bounce_sound = null
	flags_1 = NONE
	baseturfs = /turf/open/indestructible/snow

/turf/open/space/basic

/turf/open/water/beach
	name = "beach water"
	desc = "Заходите, здесь здорово!"
	icon = 'modular_bluemoon/icons/turf/floors/beach.dmi'
	icon_state = "water"
	base_icon_state = "water"
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	planetary_atmos = FALSE
	baseturfs = /turf/open/water/beach
