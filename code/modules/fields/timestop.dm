#define TIMESTOP_ILLUSION_RANGE 10
#define TIMESTOP_ILLUSION_MAX_ATOMS 1500
#define TIMESTOP_FROZEN_SIGHT (BLIND | SEE_SELF | SEE_TURFS)

/obj/effect/timestop
	anchored = TRUE
	name = "chronofield"
	desc = "ЗА ВАРУДО"
	icon = 'icons/effects/160x160.dmi'
	icon_state = "time"
	layer = FLY_LAYER
	pixel_x = -64
	pixel_y = -64
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/list/immune = list() // the one who creates the timestop is immune, which includes wizards and the dead slime you murdered to make this chronofield
	var/turf/target
	var/freezerange = 2
	var/duration = 140
	var/datum/proximity_monitor/advanced/timestop/chronofield
	alpha = 125
	var/check_anti_magic = FALSE
	var/check_holy = FALSE

/obj/effect/timestop/Initialize(mapload, radius, time, list/immune_atoms, start = TRUE)	//Immune atoms assoc list atom = TRUE
	. = ..()
	if(!isnull(time))
		duration = time
	if(!isnull(radius))
		freezerange = radius
	for(var/A in immune_atoms)
		immune[A] = TRUE
	for(var/mob/living/L in GLOB.player_list)
		if(locate(/obj/effect/proc_holder/spell/aoe_turf/timestop) in L.mind.spell_list) //People who can stop time are immune to its effects
			immune[L] = TRUE
	for(var/mob/living/simple_animal/hostile/guardian/G in GLOB.parasites)
		if(G.summoner && locate(/obj/effect/proc_holder/spell/aoe_turf/timestop) in G.summoner.mind.spell_list) //It would only make sense that a person's stand would also be immune.
			immune[G] = TRUE
	if(start)
		INVOKE_ASYNC(src, PROC_REF(timestop))

/obj/effect/timestop/Destroy()
	qdel(chronofield)
	playsound(src, 'sound/magic/timeparadox2.ogg', 75, TRUE, frequency = -1) //reverse!
	return ..()

/obj/effect/timestop/proc/timestop()
	target = get_turf(src)
	playsound(src, 'sound/magic/timeparadox2.ogg', 75, TRUE, -1)
	chronofield = make_field(/datum/proximity_monitor/advanced/timestop, list("current_range" = freezerange, "host" = src, "immune" = immune, "check_anti_magic" = check_anti_magic, "check_holy" = check_holy))
	QDEL_IN(src, duration)

/obj/effect/timestop/magic
	check_anti_magic = TRUE

/obj/effect/timestop/sepia
	duration = 5 SECONDS
	check_anti_magic = TRUE

// Взрыв не должен снять заморозку до обработки остальных целей на клетке.
/obj/effect/timestop/sepia/ex_act(severity, target, origin)
	return

/obj/effect/timestop/sepia/wave_ex_act(power, datum/wave_explosion/explosion, dir)
	return power

/datum/movespeed_modifier/sepia_field
	multiplicative_slowdown = 2

/datum/proximity_monitor/advanced/timestop
	name = "chronofield"
	setup_field_turfs = TRUE
	field_shape = FIELD_SHAPE_RADIUS_SQUARE
	requires_processing = TRUE
	var/list/immune = list()
	var/list/frozen_things = list()
	var/list/frozen_mobs = list() //cached separately for processing
	var/list/frozen_structures = list() //Also machinery, and only frozen aestethically
	var/list/frozen_turfs = list() //Only aesthetically
	var/check_anti_magic = FALSE
	var/check_holy = FALSE

	var/static/list/global_frozen_atoms = list()
	var/list/slowed_mobs

/datum/proximity_monitor/advanced/timestop/Destroy()
	unfreeze_all()
	return ..()

/datum/proximity_monitor/advanced/timestop/field_turf_crossed(atom/movable/AM)
	freeze_atom(AM)

/datum/proximity_monitor/advanced/timestop/proc/freeze_atom(atom/movable/A)
	if(immune[A] || global_frozen_atoms[A] || !istype(A))
		return FALSE
	if(ismob(A))
		var/mob/M = A
		if(HAS_TRAIT(M, TRAIT_TIME_STOP_IMMUNE))
			return FALSE
		if(M.anti_magic_check(check_anti_magic, check_holy))
			if(LAZYFIND(slowed_mobs, M))
				stop_slowing(M)
			immune[A] = TRUE
			return FALSE
	var/frozen = TRUE
	if(isliving(A))
		if(istype(host, /obj/effect/timestop/sepia) && (HAS_TRAIT(A, TRAIT_HERETIC_ASCENDED) || astype(A, /mob/living/carbon/true_devil)?.ascended))
			slow_mob(A)
			return FALSE
		if(LAZYFIND(slowed_mobs, A))
			stop_slowing(A)
		freeze_mob(A)
	else if(istype(A, /obj/item/projectile))
		freeze_projectile(A)
	else if(istype(A, /obj/vehicle/sealed/mecha))
		freeze_mecha(A)
	else if((ismachinery(A) && !istype(A, /obj/machinery/light)) || isstructure(A)) //Special exception for light fixtures since recoloring causes them to change light
		freeze_structure(A)
	else
		frozen = FALSE
	if(A.throwing)
		freeze_throwing(A)
		frozen = TRUE
	if(!frozen)
		return

	frozen_things[A] = A.move_resist
	A.move_resist = INFINITY
	global_frozen_atoms[A] = src
	into_the_negative_zone(A)
	RegisterSignal(A, COMSIG_MOVABLE_PRE_MOVE, PROC_REF(unfreeze_atom))
	RegisterSignal(A, COMSIG_ITEM_PICKUP, PROC_REF(unfreeze_atom))

	return TRUE

/datum/proximity_monitor/advanced/timestop/proc/unfreeze_all()
	for(var/mob/living/victim as anything in slowed_mobs)
		stop_slowing(victim)
	for(var/i in frozen_things)
		unfreeze_atom(i)
	for(var/T in frozen_turfs)
		unfreeze_turf(T)

/datum/proximity_monitor/advanced/timestop/proc/unfreeze_atom(atom/movable/A)
	SIGNAL_HANDLER

	if(A.throwing)
		unfreeze_throwing(A)
	if(isliving(A))
		unfreeze_mob(A)
	else if(istype(A, /obj/item/projectile))
		unfreeze_projectile(A)
	else if(istype(A, /obj/vehicle/sealed/mecha))
		unfreeze_mecha(A)

	UnregisterSignal(A, COMSIG_MOVABLE_PRE_MOVE)
	UnregisterSignal(A, COMSIG_ITEM_PICKUP)
	escape_the_negative_zone(A)
	A.move_resist = frozen_things[A]
	frozen_things -= A
	global_frozen_atoms -= A


/datum/proximity_monitor/advanced/timestop/proc/freeze_mecha(obj/vehicle/sealed/mecha/M)
	M.completely_disabled = TRUE

/datum/proximity_monitor/advanced/timestop/proc/unfreeze_mecha(obj/vehicle/sealed/mecha/M)
	M.completely_disabled = FALSE


/datum/proximity_monitor/advanced/timestop/proc/freeze_throwing(atom/movable/AM)
	var/datum/thrownthing/T = AM.throwing
	T.paused = TRUE

/datum/proximity_monitor/advanced/timestop/proc/unfreeze_throwing(atom/movable/AM)
	var/datum/thrownthing/T = AM.throwing
	if(T)
		T.paused = FALSE

/datum/proximity_monitor/advanced/timestop/proc/freeze_turf(turf/T)
	into_the_negative_zone(T)
	frozen_turfs += T

/datum/proximity_monitor/advanced/timestop/proc/unfreeze_turf(turf/T)
	escape_the_negative_zone(T)

/datum/proximity_monitor/advanced/timestop/proc/freeze_structure(obj/O)
	into_the_negative_zone(O)
	frozen_structures += O

/datum/proximity_monitor/advanced/timestop/proc/unfreeze_structure(obj/O)
	escape_the_negative_zone(O)

/datum/proximity_monitor/advanced/timestop/process()
	for(var/i in frozen_mobs)
		var/mob/living/m = i
		m.Stun(20, ignore_canstun = TRUE)

/datum/proximity_monitor/advanced/timestop/setup_field_turf(turf/T)
	for(var/i in T.contents)
		freeze_atom(i)
	freeze_turf(T)
	return ..()

/datum/proximity_monitor/advanced/timestop
	/// Замороженный моб -> картинки, выданные его клиенту
	var/list/mirage_images_by_mob = list()
	/// Моб, которому показали застывший мир -> list(sight, версия HUD) до заморозки
	var/list/hidden_view_by_mob = list()

/datum/proximity_monitor/advanced/timestop/proc/freeze_projectile(obj/item/projectile/P)
	P.paused = TRUE

/datum/proximity_monitor/advanced/timestop/proc/unfreeze_projectile(obj/item/projectile/P)
	P.paused = FALSE

/datum/proximity_monitor/advanced/timestop/proc/slow_mob(mob/living/victim)
	if(LAZYFIND(slowed_mobs, victim))
		return
	LAZYADD(slowed_mobs, victim)
	ADD_TRAIT(victim, TRAIT_SEPIA_SLOWED, REF(src))
	victim.add_movespeed_modifier(/datum/movespeed_modifier/sepia_field)
	RegisterSignal(victim, COMSIG_MOVABLE_MOVED, PROC_REF(on_slowed_move))
	RegisterSignal(victim, list(COMSIG_PARENT_QDELETING, SIGNAL_TRAIT(TRAIT_TIME_STOP_IMMUNE)), PROC_REF(stop_slowing))

/datum/proximity_monitor/advanced/timestop/proc/on_slowed_move(mob/living/victim)
	SIGNAL_HANDLER
	if(!(victim.loc in field_turfs))
		stop_slowing(victim)

/datum/proximity_monitor/advanced/timestop/proc/stop_slowing(mob/living/victim)
	SIGNAL_HANDLER
	UnregisterSignal(victim, list(COMSIG_MOVABLE_MOVED, COMSIG_PARENT_QDELETING, SIGNAL_TRAIT(TRAIT_TIME_STOP_IMMUNE)))
	LAZYREMOVE(slowed_mobs, victim)
	REMOVE_TRAIT(victim, TRAIT_SEPIA_SLOWED, REF(src))
	// Пересекающиеся поля дают одно замедление до выхода из последнего поля.
	if(!QDELETED(victim) && !HAS_TRAIT(victim, TRAIT_SEPIA_SLOWED))
		victim.remove_movespeed_modifier(/datum/movespeed_modifier/sepia_field)

/datum/proximity_monitor/advanced/timestop/proc/freeze_mob(mob/living/L)
	frozen_mobs += L
	if(istype(host, /obj/effect/timestop/sepia))
		ADD_TRAIT(L, TRAIT_SEPIA_FROZEN, TIMESTOP_TRAIT)
	L.Stun(20, ignore_canstun = TRUE)
	ADD_TRAIT(L, TRAIT_MUTE, TIMESTOP_TRAIT)
	walk(L, 0) //stops them mid pathing even if they're stunimmune
	RegisterSignal(L, SIGNAL_TRAIT(TRAIT_TIME_STOP_IMMUNE), PROC_REF(unfreeze_atom))
	RegisterSignal(L, COMSIG_LIVING_DEATH, PROC_REF(on_frozen_death))
	RegisterSignal(L, COMSIG_MOB_LOGIN, PROC_REF(on_frozen_login))
	RegisterSignal(L, COMSIG_MOB_STATCHANGE, PROC_REF(on_frozen_stat_change))
	if(L.client && L.stat != DEAD)
		show_frozen_world(L)
	if(isanimal(L))
		var/mob/living/simple_animal/S = L
		S.toggle_ai(AI_OFF)
	if(ishostile(L))
		var/mob/living/simple_animal/hostile/H = L
		H.LoseTarget()

/datum/proximity_monitor/advanced/timestop/proc/set_timestop_image(image/timestop_effect, resize = 1, use_plane = FALSE)
	timestop_effect.pixel_x = -64
	timestop_effect.pixel_y = -64
	timestop_effect.transform = matrix().Scale(resize, resize)
	if(use_plane)
		SET_PLANE_EXPLICIT(timestop_effect, GRAVITY_PULSE_PLANE, timestop_effect.loc)

/datum/proximity_monitor/advanced/timestop/proc/unfreeze_mob(mob/living/L)
	L.AdjustStun(-20, ignore_canstun = TRUE)
	REMOVE_TRAIT(L, TRAIT_SEPIA_FROZEN, TIMESTOP_TRAIT)
	REMOVE_TRAIT(L, TRAIT_MUTE, TIMESTOP_TRAIT)
	UnregisterSignal(L, list(COMSIG_LIVING_DEATH, COMSIG_MOB_LOGIN, COMSIG_MOB_STATCHANGE, SIGNAL_TRAIT(TRAIT_TIME_STOP_IMMUNE)))
	restore_live_world(L)
	frozen_mobs -= L
	if(isanimal(L))
		var/mob/living/simple_animal/S = L
		S.toggle_ai(initial(S.AIStatus))

/// Сепия, слепота и скрытый HUD висят на самом мобе, а не на клиенте: снимать их надо, даже если клиент уже ушёл из тела (смерть, вторая личность)
/datum/proximity_monitor/advanced/timestop/proc/show_frozen_world(mob/living/L)
	if(!hidden_view_by_mob[L])
		hidden_view_by_mob[L] = list(L.sight, L.hud_used?.hud_version)
		L.add_client_colour(/datum/client_colour/sepia)
		RegisterSignal(L, COMSIG_MOB_UPDATE_SIGHT, PROC_REF(keep_frozen_sight))
	L.hud_used?.show_hud(HUD_STYLE_NOHUD)
	L.sight = TIMESTOP_FROZEN_SIGHT
	if(!L.client)
		return

	var/list/old_images = mirage_images_by_mob[L]
	if(old_images)
		L.client.images -= old_images
	var/list/images_to_add = build_illusion_images(oview(TIMESTOP_ILLUSION_RANGE, L.loc))
	var/image/fullview_timestop_effect = image(icon = 'icons/effects/160x160.dmi', icon_state = "time", loc = L.loc)
	var/image/timestop_effect_with_plane = image(icon = 'icons/effects/160x160.dmi', icon_state = "time", loc = L.loc)
	set_timestop_image(fullview_timestop_effect)
	set_timestop_image(timestop_effect_with_plane, resize = 3, use_plane = TRUE)
	images_to_add += fullview_timestop_effect
	images_to_add += timestop_effect_with_plane

	L.client.images += images_to_add
	mirage_images_by_mob[L] = images_to_add

/datum/proximity_monitor/advanced/timestop/proc/restore_live_world(mob/living/L)
	var/list/given_images = mirage_images_by_mob[L]
	mirage_images_by_mob -= L
	if(given_images && L.client)
		L.client.images -= given_images
	var/list/hidden_view = hidden_view_by_mob[L]
	hidden_view_by_mob -= L
	if(!hidden_view)
		return
	UnregisterSignal(L, COMSIG_MOB_UPDATE_SIGHT)
	if(QDELETED(L))
		return
	L.remove_client_colour(/datum/client_colour/sepia)
	// Что сменили за время заморозки (наркотик вернул HUD, вид пересчитал зрение), остаётся как есть
	if(L.sight == TIMESTOP_FROZEN_SIGHT)
		L.sight = hidden_view[1]
	L.update_sight()
	if(L.hud_used?.hud_version == HUD_STYLE_NOHUD)
		L.hud_used.show_hud(isnull(hidden_view[2]) ? HUD_STYLE_STANDARD : hidden_view[2])

/// Глаза и шлем пересчитывают зрение заново: застывший мир обязан остаться слепым
/datum/proximity_monitor/advanced/timestop/proc/keep_frozen_sight(mob/living/source)
	SIGNAL_HANDLER
	source.sight = TIMESTOP_FROZEN_SIGHT

/// Убитый в поле остаётся застывшим телом, но его клиент видит живой мир
/datum/proximity_monitor/advanced/timestop/proc/on_frozen_death(mob/living/source, gibbed)
	SIGNAL_HANDLER
	restore_live_world(source)

/// Вернувшийся из SSD, вторая личность или вошедший призрак застаёт поле как все замороженные
/datum/proximity_monitor/advanced/timestop/proc/on_frozen_login(mob/living/source)
	SIGNAL_HANDLER
	if(source.stat == DEAD)
		return
	show_frozen_world(source)

/// Оживлённый в поле (труп в нём лежал или умер уже замороженным) снова видит застывший мир
/datum/proximity_monitor/advanced/timestop/proc/on_frozen_stat_change(mob/living/source, new_stat, old_stat)
	SIGNAL_HANDLER
	if(old_stat != DEAD || new_stat == DEAD || !GET_CLIENT(source))
		return
	show_frozen_world(source)

/// Застывшие копии видимых атомов: клиент замороженного видит их вместо живого мира.
/datum/proximity_monitor/advanced/timestop/proc/build_illusion_images(list/candidates)
	var/list/illusion_images = list()
	for(var/atom/movable/movable_nearby in candidates)
		if(length(illusion_images) >= TIMESTOP_ILLUSION_MAX_ATOMS)
			break
		if(movable_nearby.invisibility)
			continue
		var/image/frozen_copy = image(loc = movable_nearby.loc)
		frozen_copy.appearance = movable_nearby.appearance
		illusion_images += frozen_copy
	return illusion_images

//you don't look quite right, is something the matter?
/datum/proximity_monitor/advanced/timestop/proc/into_the_negative_zone(atom/A)
	A.add_atom_colour(list(-1,0,0,0, 0,-1,0,0, 0,0,-1,0, 0,0,0,1, 1,1,1,0), TEMPORARY_COLOUR_PRIORITY)

//let's put some colour back into your cheeks
/datum/proximity_monitor/advanced/timestop/proc/escape_the_negative_zone(atom/A)
	A.remove_atom_colour(TEMPORARY_COLOUR_PRIORITY)

#undef TIMESTOP_ILLUSION_RANGE
#undef TIMESTOP_ILLUSION_MAX_ATOMS
#undef TIMESTOP_FROZEN_SIGHT
