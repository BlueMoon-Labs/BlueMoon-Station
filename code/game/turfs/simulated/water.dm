/turf/open/water
	gender = PLURAL
	name = "water"
	desc = "Мелководье."
	icon = 'icons/turf/floors.dmi'
	icon_state = "riverwater_motion"
	baseturfs = /turf/open/chasm/lavaland
	initial_gas_mix = LAVALAND_DEFAULT_ATMOS
	planetary_atmos = TRUE
	slowdown = 1
	turf_flags = TURF_FLAGS_DEFAULT | TURF_BULLET_SIZZLE
	bullet_bounce_sound = null //needs a splashing sound one day.

	footstep = FOOTSTEP_WATER
	barefootstep = FOOTSTEP_WATER
	clawfootstep = FOOTSTEP_WATER
	heavyfootstep = FOOTSTEP_WATER

	// Прозрачность маски погружения.
	var/immerse_overlay_alpha = 180
	// Состояние иконки маски погружения.
	var/immerse_overlay = "immerse"
	// Элемент погружения уже добавлен этому турфу.
	var/immerse_added = FALSE

/turf/open/water/ComponentInitialize()
	. = ..()
	if(!immerse_added)
		RegisterSignal(src, COMSIG_ATOM_CREATED, PROC_REF(on_atom_created))

/turf/open/water/Destroy()
	UnregisterSignal(src, COMSIG_ATOM_CREATED)
	return ..()

/turf/open/water/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	make_immersed(arrived)

/turf/open/water/proc/on_atom_created(datum/source, atom/created_atom)
	SIGNAL_HANDLER
	if(!ismovable(created_atom) || QDELETED(created_atom))
		return
	make_immersed(created_atom)

// Лениво подключает элемент погружения при первом подходящем содержимом.
/turf/open/water/proc/make_immersed(atom/movable/triggering_atom)
	if(immerse_added || QDELETED(triggering_atom) || is_type_in_typecache(triggering_atom, GLOB.immerse_ignored_movable))
		return FALSE
	immerse_added = TRUE
	UnregisterSignal(src, COMSIG_ATOM_CREATED)
	AddElement(/datum/element/immerse, immerse_overlay, immerse_overlay_alpha)
	return TRUE

/turf/open/water/safe
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	planetary_atmos = FALSE

/turf/open/water/safe/electric
	name = "electric water"
	baseturfs = /turf/open/water/safe/electric
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	color = COLOR_TEAL
	light_range = 2
	light_color = COLOR_TEAL

/turf/open/water/safe/electric/Entered(atom/movable/arrived, atom/old_loc, list/atom/old_locs)
	. = ..()
	if(isliving(arrived))
		var/mob/living/unlucky_mob = arrived
		unlucky_mob.Stun(1.5 SECONDS)
		unlucky_mob.Knockdown(10 SECONDS)
		unlucky_mob.adjustFireLoss(15)
		var/datum/effect_system/lightning_spread/s = new /datum/effect_system/lightning_spread
		s.set_up(5, 1, unlucky_mob.loc)
		s.start()
		unlucky_mob.visible_message(span_danger("[unlucky_mob.name] is shocked by [src]!"), \
		span_userdanger("You feel a powerful shock course through your body!"), \
		span_hear("You hear a heavy electrical crack!"))

/turf/open/water/safe/cooling_luiquid
	name = "cooling luqid"
	desc = "Переохлажденная жидкость для охлаждения ядерного реактора: от одного взгляда на нее по спине пробегает холодок"
	baseturfs = /turf/open/water/safe/cooling_luiquid
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	initial_temperature = TCMB
	temperature = TCMB
	thermal_conductivity = 0
	heat_capacity = 700000
	color = LIGHT_COLOR_DARK_BLUE
	light_range = 2
	light_color = LIGHT_COLOR_DARK_BLUE
