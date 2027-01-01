/turf/open/space
	icon = 'icons/turf/space.dmi'
	icon_state = "0"
	name = "\proper space"
	turf_flags = NONE

	initial_temperature = TCMB
	// Собственная температура турфа тоже обязана быть космической. Обычным турфам
	// её выставляет /turf/Initialize() из initial_temperature, но у космоса свой
	// Initialize без вызова родителя - значение по умолчанию (T20C) оставалось
	// навсегда. Пока /turf/return_temperature() был пустой заглушкой эпохи
	// auxmos, этого никто не видел; с живым проком тёплый вар начали читать
	// get_temperature() мобов (isspaceturf-ветка) и теплообмен - "космос тёплый",
	// слаймы и фауна перестали замерзать в открытом космосе.
	temperature = TCMB
	thermal_conductivity = 0
	heat_capacity = 700000
	wave_explosion_multiply = EXPLOSION_DAMPEN_SPACE
	wave_explosion_block = EXPLOSION_BLOCK_SPACE

	var/destination_z
	var/destination_x
	var/destination_y

	var/static/datum/gas_mixture/immutable/space/space_gas
	plane = PLANE_SPACE
	layer = SPACE_LAYER
	light_power = STARLIGHT_POWER_NIGHT
	light_color = COLOR_STARLIGHT
	light_height = LIGHTING_HEIGHT_SPACE
	bullet_bounce_sound = null

	vis_flags = VIS_INHERIT_ID	//when this be added to vis_contents of something it be associated with something on clicking, important for visualisation of turf in openspace and interraction with openspace that show you turf.

/turf/open/space/basic/New()	//Do not convert to Initialize
	//This is used to optimize the map loader
	return

/**
 * Space Initialize
 *
 * Doesn't call parent, see [/atom/proc/Initialize]
 */
/turf/open/space/Initialize(mapload)
	SHOULD_CALL_PARENT(FALSE)
	icon_state = SPACE_ICON_STATE
	if(!space_gas)
		space_gas = new
	air = space_gas
	// Fresh mapload space has never been registered with SSair. Removing every
	// default space turf from both atmos lists here used to do two no-op list
	// searches almost a million times during world startup. Keep the existing
	// runtime path unchanged; ChangeTurf may initialize a turf after SSair is live.
	if(!mapload)
		update_air_ref(0)
	if(length(vis_contents))
		vis_contents.Cut() //removes inherited overlays
	if(GLOB.cameranet && length(GLOB.cameranet.chunks))
		visibilityChanged()

	if(flags_1 & INITIALIZED_1)
		stack_trace("Warning: [src]([type]) initialized multiple times!")
	flags_1 |= INITIALIZED_1

	// У космоса свой Initialize без вызова родителя, смещение плоскостей приходится повторять здесь.
	if(SSmapping.max_plane_offset)
		var/plane_offset = GET_Z_PLANE_OFFSET(z)
		if(plane_offset)
			SET_PLANE_W_SCALAR(src, PLANE_TO_TRUE(plane), plane_offset)

	// if (length(smoothing_groups))
	// 	sortTim(smoothing_groups) //In case it's not properly ordered, let's avoid duplicate entries with the same values.
	// 	SET_BITFLAG_LIST(smoothing_groups)
	// if (length(canSmoothWith))
	// 	sortTim(canSmoothWith)
	// 	if(canSmoothWith[length(canSmoothWith)] > MAX_S_TURF) //If the last element is higher than the maximum turf-only value, then it must scan turf contents for smoothing targets.
	// 		smoothing_flags |= SMOOTH_OBJ
	// 	SET_BITFLAG_LIST(canSmoothWith)

	var/area/A = loc
	if(TURF_NEEDS_OWN_FULLBRIGHT(src, A))
		update_fullbright_overlay(A)

	if (light_power && light_range)
		update_light()

	if (opacity)
		lighting_flags |= TURF_HAS_OPAQUE_ATOM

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

	//На загрузке карты связки ещё не построены, и весь уровень разом получит прозрачность от SSmapping.apply_transparent_space().
	var/list/z_list = SSmapping.z_list
	if(z_list && z >= 1 && z <= length(z_list))
		var/datum/space_level/level = z_list[z]
		if(level && level.traits[ZTRAIT_TRANSPARENT_SPACE])
			make_space_transparent()

	return INITIALIZE_HINT_NORMAL

/// Быстрый путь Initialize(TRUE) для точного типа /turf/open/space/basic.
/// Таких турфов на старте ~850 тыс.: полный Initialize тратит на каждый
/// десяток проверок и строковую интерполяцию SPACE_ICON_STATE.
/turf/open/space/proc/initialize_basic_map_turf()
	var/static/list/space_icon_states = list("0", "1", "2", "3", "4", "5", "6", "7", "8", "9", "10", "11", "12", "13", "14", "15", "16", "17", "18", "19", "20", "21", "22", "23", "24")
	if(flags_1 & INITIALIZED_1)
		stack_trace("Warning: [src]([type]) initialized multiple times!")
	flags_1 |= INITIALIZED_1

	var/icon_index = ((x + y) ^ ~(x * y) + z) % 25
	if(icon_index < 0)
		icon_index += 25
	icon_state = space_icon_states[icon_index + 1]

	if(!space_gas)
		space_gas = new
	air = space_gas

	if(GLOB.cameranet && length(GLOB.cameranet.chunks))
		visibilityChanged()

	var/static/list/z_cache = list()
	if(z > length(z_cache))
		z_cache.len = z
	var/list/z_data = z_cache[z]
	if(!z_data)
		var/cached_offset = SSmapping.max_plane_offset ? (GET_Z_PLANE_OFFSET(z) || 0) : 0
		var/cached_plane = cached_offset ? GET_NEW_PLANE(PLANE_SPACE, cached_offset) : PLANE_SPACE
		var/cached_transparent = FALSE
		var/list/z_list = SSmapping.z_list
		if(z_list && z >= 1 && z <= length(z_list))
			var/datum/space_level/level = z_list[z]
			if(level && level.traits[ZTRAIT_TRANSPARENT_SPACE])
				cached_transparent = TRUE
		z_data = list(cached_offset, cached_plane, cached_transparent)
		z_cache[z] = z_data
	var/plane_offset = z_data[1]
	// Точный /turf/open/space/basic на картах не переопределяет plane/opacity/
	// light_* (проверено по всем DMM): дефолты типа применять не нужно.
	if(plane_offset)
		plane = z_data[2]

	var/area/A = loc
	if(A.dynamic_lighting ? !(turf_flags & TURF_DYNAMIC_LIGHTING) : (SSmapping.max_plane_offset && plane_offset))
		update_fullbright_overlay(A)

	if(z_data[3])
		make_space_transparent()

	return INITIALIZE_HINT_NORMAL

/turf/open/space/shows_level_below()
	if(..())
		return TRUE
	return !!SSmapping.level_trait(z, ZTRAIT_TRANSPARENT_SPACE)

/// Вешает прозрачность на космос через /datum/element/turf_z_transparency. TRUE, если она встала этим вызовом.
/turf/open/space/proc/make_space_transparent()
	var/turf/our_turf = src
	if(HAS_TRAIT(our_turf, TURF_Z_TRANSPARENT_TRAIT))
		return FALSE
	if(!GET_TURF_BELOW(src))
		return FALSE
	//Стейта "transparent" в space.dmi нет: несуществующий стейт BYOND не рисует, а звёзды уезжают в подложку.
	icon_state = "transparent"
	add_starfield_underlay()
	AddElement(/datum/element/turf_z_transparency, FALSE)
	return TRUE

/// Звёзды на PLANE_SPACE под картинкой этажа снизу: закрывают черноту там, куда сжатый нижний этаж не достаёт.
/turf/open/space/proc/add_starfield_underlay()
	//Прозрачного космоса на верхних этажах станции десятки тысяч турфов, а вариантов подложки - стейт на этаж.
	var/static/alist/starfields = alist()
	var/state = SPACE_ICON_STATE
	var/key = "[icon]|[state]|[GET_TURF_PLANE_OFFSET(src)]"
	var/mutable_appearance/starfield = starfields[key]
	if(!starfield)
		starfield = mutable_appearance(icon, state, layer = TURF_LAYER - 0.02)
		SET_PLANE_EXPLICIT(starfield, PLANE_SPACE, src)
		starfield.appearance_flags = RESET_ALPHA | RESET_COLOR
		starfields[key] = starfield
	underlays += starfield

//ATTACK GHOST IGNORING PARENT RETURN VALUE
/turf/open/space/attack_ghost(mob/dead/observer/user)
	if(destination_z)
		var/turf/T = locate(destination_x, destination_y, destination_z)
		user.forceMove(T)

/turf/open/space/Initalize_Atmos(times_fired)
	return

/turf/open/space/TakeTemperature(temp)

/turf/open/space/RemoveLattice()
	return

/turf/open/space/AfterChange()
	..()
	atmos_overlay_types = null
	// Оверлей снят в обход update_visuals(), значит и его ключ мемо больше не
	// описывает состояние турфа - иначе гейт вернёт "уже посчитано" на пустоте.
	atmos_visual_rev = -1

/turf/open/space/Assimilate_Air()
	return

//IT SHOULD RETURN NULL YOU MONKEY, WHY IN TARNATION WHAT THE FUCKING FUCK
/turf/open/space/remove_air(amount)
	return null

/turf/open/space/remove_air_ratio(amount)
	return null

/turf/open/space/proc/update_starlight()
	if(!CONFIG_GET(flag/starlight))
		return
	for(var/t in RANGE_TURFS(1,src)) //RANGE_TURFS is in code\__HELPERS\game.dm
		if(isspaceturf(t))
			continue
		var/use_color = GLOB.current_starlight_color || light_color
		var/use_power = GLOB.current_starlight_power || light_power
		if(light_range != 3 || light_power != use_power || light_color != use_color)
			set_light(l_range = 3, l_power = use_power, l_color = use_color)
		// Турф, пересозданный в обход ChangeTurf (загрузчик карт), теряет отметку, но может уже стоять в списке.
		if(!(lighting_flags & TURF_STARLIT))
			lighting_flags |= TURF_STARLIT
			GLOB.starlight |= src
		return
	if(lighting_flags & TURF_STARLIT)
		lighting_flags &= ~TURF_STARLIT
		GLOB.starlight -= src
	if(light_range)
		set_light(l_range = 0)

/// Ставит клетку в очередь старлайта SSlighting, если её там ещё нет.
/turf/open/space/proc/queue_starlight()
	if(lighting_flags & TURF_STARLIGHT_QUEUED)
		return
	lighting_flags |= TURF_STARLIGHT_QUEUED
	GLOB.lighting_starlight_queue += src

/turf/open/space/attack_paw(mob/user)
	return attack_hand(user)

/turf/open/space/proc/CanBuildHere()
	return TRUE

/turf/open/space/handle_slip()
	return // no lube bullshit, this is space

/turf/open/space/attackby(obj/item/C, mob/user, params)
	..()
	if(!CanBuildHere())
		return
	if(istype(C, /obj/item/stack/rods))
		var/obj/item/stack/rods/R = C
		var/obj/structure/lattice/L = locate(/obj/structure/lattice, src)
		var/obj/structure/lattice/catwalk/W = locate(/obj/structure/lattice/catwalk, src)
		if(W)
			to_chat(user, "<span class='warning'>There is already a catwalk here!</span>")
			return
		if(L)
			if(R.use(1))
				qdel(L)
				to_chat(user, "<span class='notice'>You construct a catwalk.</span>")
				playsound(src, 'sound/weapons/genhit.ogg', 50, TRUE)
				new/obj/structure/lattice/catwalk(src)
			else
				to_chat(user, "<span class='warning'>You need two rods to build a catwalk!</span>")
			return
		if(!HasAdjacentSupport())
			user.balloon_alert(user, "Не за что крепить! Нужна опора!")
			return
		if(R.use(1))
			to_chat(user, "<span class='notice'>You construct a lattice.</span>")
			playsound(src, 'sound/weapons/genhit.ogg', 50, TRUE)
			ReplaceWithLattice()
		else
			to_chat(user, "<span class='warning'>You need one rod to build a lattice.</span>")
		return
	if(istype(C, /obj/item/stack/tile/plasteel))
		var/obj/structure/lattice/L = locate(/obj/structure/lattice, src)
		if(L)
			var/obj/item/stack/tile/plasteel/S = C
			if(S.use(1))
				qdel(L)
				playsound(src, 'sound/weapons/genhit.ogg', 50, TRUE)
				to_chat(user, "<span class='notice'>You build a floor.</span>")
				PlaceOnTop(/turf/open/floor/plating, flags = CHANGETURF_INHERIT_AIR)
			else
				to_chat(user, "<span class='warning'>You need one floor tile to build a floor!</span>")
		else
			to_chat(user, "<span class='warning'>The plating is going to need some support! Place metal rods first.</span>")

/turf/open/space/Entered(atom/movable/A)
	..()
	if ((!(A) || src != A.loc))
		return

	if(destination_z && destination_x && destination_y && !(A.pulledby || !A.can_be_z_moved))
		var/tx = destination_x
		var/ty = destination_y
		var/arrival_z = space_transit_floor(A, z, SSmapping.get_connected_levels(z), destination_z, SSmapping.get_connected_levels(destination_z))
		var/turf/DT = locate(tx, ty, arrival_z)
		var/itercount = 0
		while(DT.density || istype(DT.loc,/area/shuttle)) // Extend towards the center of the map, trying to look for a better place to arrive
			if (itercount++ >= 100)
				log_game("SPACE Z-TRANSIT ERROR: Could not find a safe place to land [A] within 100 iterations.")
				break
			if (tx < 128)
				tx++
			else
				tx--
			if (ty < 128)
				ty++
			else
				ty--
			DT = locate(tx, ty, arrival_z)

		var/atom/movable/pulling = A.pulling
		var/atom/movable/puller = A
		// Перенос через край - продолжение того же полёта, а не новый шаг. Без флага вложенный
		// forceMove приходит в Moved() с нулевым направлением, а нулевое направление в
		// newtonian_move означает "остановись" - обработчик дрейфа глох на каждой смене уровня.
		// Флаг обязательно возвращаем на место: раньше он оставался взведённым навсегда, Moved()
		// после этого больше никогда не звал newtonian_move, и полёт выглядел так, будто
		// стабилизация включена намертво (баг-репорт 29.07.2026).
		var/was_inertia_moving = A.inertia_moving
		A.inertia_moving = TRUE
		A.forceMove(DT)
		A.inertia_moving = was_inertia_moving

		while (pulling != null)
			var/next_pulling = pulling.pulling
			if(next_pulling == pulling)
				break		// no loops

			var/turf/T = get_step(puller.loc, turn(puller.dir, 180))
			pulling.can_be_z_moved = FALSE
			pulling.forceMove(T)
			puller.start_pulling(pulling)
			pulling.can_be_z_moved = TRUE

			puller = pulling
			pulling = next_pulling

		//now we're on the new z_level, proceed the space drifting
		stoplag()//Let a diagonal move finish, if necessary
		A.newtonian_move(A.inertia_dir)


/turf/open/space/Exited(atom/movable/AM, atom/OldLoc)
	. = ..()
	var/turf/old = get_turf(OldLoc)
	if(!isspaceturf(old) && ismob(AM))
		var/mob/M = AM
		M.refresh_gravity()

/turf/open/space/MakeSlippery(wet_setting, min_wet_time, wet_time_to_add, max_wet_time, permanent)
	return

/turf/open/space/singularity_act()
	return

/turf/open/space/can_have_cabling()
	if(locate(/obj/structure/lattice/catwalk, src))
		return TRUE
	return FALSE

/turf/open/space/is_transition_turf()
	if(destination_x || destination_y || destination_z)
		return TRUE

/// В невесомости вертикаль открыта в обе стороны: односторонние правила /turf/open запирали бы её наглухо.
/turf/open/space/zPassIn(atom/movable/movable, direction, turf/source)
	if(direction != UP && direction != DOWN)
		return FALSE
	if(has_gravity(src))
		return ..()

	var/blocker_flag = (direction == DOWN) ? BLOCK_Z_IN_DOWN : BLOCK_Z_IN_UP
	for(var/obj/blocker in contents)
		if(blocker.obj_flags & blocker_flag)
			return FALSE
	return TRUE

/turf/open/space/zPassOut(atom/movable/movable, direction, turf/destination)
	if(direction != UP && direction != DOWN)
		return FALSE
	if(has_gravity(src))
		return ..()
	if(movable?.anchored)
		return FALSE

	var/blocker_flag = (direction == DOWN) ? BLOCK_Z_OUT_DOWN : BLOCK_Z_OUT_UP
	for(var/obj/blocker in contents)
		if(blocker.obj_flags & blocker_flag)
			return FALSE
	return TRUE

/turf/open/space/acid_act(acidpwr, acid_volume)
	return FALSE

/turf/open/space/get_smooth_underlay_icon(mutable_appearance/underlay_appearance, turf/asking_turf, adjacency_dir)
	underlay_appearance.icon = 'icons/turf/space.dmi'
	underlay_appearance.icon_state = SPACE_ICON_STATE
	underlay_appearance.plane = PLANE_SPACE
	return TRUE


/turf/open/space/rcd_vals(mob/user, obj/item/construction/rcd/the_rcd)
	if(!CanBuildHere())
		return FALSE

	switch(the_rcd.mode)
		if(RCD_FLOORWALL)
			var/obj/structure/lattice/L = locate(/obj/structure/lattice, src)
			if(L)
				return list("mode" = RCD_FLOORWALL, "delay" = 0, "cost" = 1)
			else
				return list("mode" = RCD_FLOORWALL, "delay" = 0, "cost" = 3)
	return FALSE

/turf/open/space/rcd_act(mob/user, obj/item/construction/rcd/the_rcd, passed_mode)
	switch(passed_mode)
		if(RCD_FLOORWALL)
			to_chat(user, span_notice("Вы строите пол."))
			PlaceOnTop(/turf/open/floor/plating, flags = CHANGETURF_INHERIT_AIR)
			return TRUE
	return FALSE

/turf/open/space/ReplaceWithLattice()
	var/dest_x = destination_x
	var/dest_y = destination_y
	var/dest_z = destination_z
	..()
	// На уровне с грунтом в базовом турфе ScrapeAway уже превратил src в грунт, а у него этих переменных нет.
	if(!isspaceturf(src))
		return
	destination_x = dest_x
	destination_y = dest_y
	destination_z = dest_z

/turf/open/space/get_yelling_resistance(power)
	return INFINITY				// no sound through space for crying out loud

/turf/open/space/transparent
	baseturfs = /turf/open/space/transparent/openspace
	/// Показывать ли базовый турф z-уровня подложкой, когда снизу нет уровня.
	var/show_bottom_level = TRUE

/turf/open/space/transparent/Initialize(mapload) // handle plane and layer here so that they don't cover other obs/turfs in Dream Maker
	..()
	icon_state = "transparent"

	return INITIALIZE_HINT_LATELOAD

/turf/open/space/transparent/LateInitialize()
	. = ..()
	AddElement(/datum/element/turf_z_transparency, show_bottom_level)

//Элемент уже висит с LateInitialize, второй Attach задвоил бы vis_contents и подложки.
/turf/open/space/transparent/make_space_transparent()
	return FALSE

/turf/open/space/transparent/openspace
	name = "open space"
	desc = "Смотрите под ноги!"
	icon_state = "transparent"
	baseturfs = /turf/open/space/transparent/openspace
	CanAtmosPassVertical = ATMOS_PASS_YES
	show_bottom_level = FALSE //No bottom level for openspace.
	//mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/turf/open/space/transparent/openspace/Initialize(mapload) // handle plane and layer here so that they don't cover other obs/turfs in Dream Maker
	. = ..()

	ADD_TRAIT(src, TURF_Z_OPENSPACE_TRAIT, TURF_TRAIT)
	icon_state = "transparent"

/turf/open/space/transparent/openspace/LateInitialize()
	. = ..()
	//AddElement мог откатить турф в пол, а ссылка на турф адресует координату: src здесь уже может быть полом.
	if(istype(src, /turf/open/space/transparent/openspace))
		RegisterSignal(src, COMSIG_ATOM_CREATED, PROC_REF(on_atom_created))

// Общего предка с /turf/open/openspace нет, поэтому хуки падения повторяются здесь.
/turf/open/space/transparent/openspace/Enter(atom/movable/mover, atom/oldloc, no_side_effects = FALSE)
	. = ..()
	if(. && !no_side_effects && oldloc == mover.loc)
		mover.set_currently_z_moving(CURRENTLY_Z_FALLING_FROM_MOVE)

/turf/open/space/transparent/openspace/Entered(atom/movable/AM)
	. = ..()
	//Родительский Entered() умеет спать на переносе через край z: движимого на турфе может уже не быть.
	if(QDELETED(AM) || AM.loc != src)
		return
	if(AM.set_currently_z_moving(CURRENTLY_Z_FALLING))
		zFall(AM, falling_from_move = TRUE)

/turf/open/space/transparent/openspace/proc/on_atom_created(datum/source, atom/created_atom)
	SIGNAL_HANDLER
	if((!isobj(created_atom) && !isliving(created_atom)) || SSatoms.initialized != INITIALIZATION_INNEW_REGULAR)
		return
	addtimer(CALLBACK(src, PROC_REF(zfall_if_on_turf), created_atom), 0)

/turf/open/space/transparent/openspace/zAirIn()
	return TRUE

/turf/open/space/transparent/openspace/zAirOut()
	return TRUE

/turf/open/space/transparent/openspace/zPassIn(atom/movable/A, direction, turf/source)
	if(direction == DOWN)
		for(var/obj/O in contents)
			if(O.obj_flags & BLOCK_Z_IN_DOWN)
				return FALSE
		return TRUE
	if(direction == UP)
		for(var/obj/O in contents)
			if(O.obj_flags & BLOCK_Z_IN_UP)
				return FALSE
		return TRUE
	return FALSE

/turf/open/space/transparent/openspace/zPassOut(atom/movable/A, direction, turf/destination)
	if(A.anchored)
		return FALSE
	if(direction == DOWN)
		for(var/obj/O in contents)
			if(O.obj_flags & BLOCK_Z_OUT_DOWN)
				return FALSE
		return TRUE
	if(direction == UP)
		for(var/obj/O in contents)
			if(O.obj_flags & BLOCK_Z_OUT_UP)
				return FALSE
		return TRUE
	return FALSE
