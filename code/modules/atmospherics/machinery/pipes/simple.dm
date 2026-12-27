// Simple Pipe
// The regular pipe you see everywhere, including bent ones.

/obj/machinery/atmospherics/pipe/simple
	icon = 'icons/obj/atmospherics/pipes/simple.dmi'
	icon_state = "pipe11-3"

	name = "pipe"
	desc = "Метр отрезка обыкновенной трубы."

	dir = SOUTH
	initialize_directions = SOUTH|NORTH
	pipe_flags = PIPING_CARDINAL_AUTONORMALIZE

	device_type = BINARY

	construction_type = /obj/item/pipe/binary/bendable
	pipe_state = "simple"

#define MAINTENANCE_STEAM_CHANCE 5
#define MAINTENANCE_STEAM_RANGE 5
#define MAINTENANCE_STEAM_COOLDOWN (8 SECONDS)
#define MAINTENANCE_STEAM_DELAY rand(2 MINUTES, 5 MINUTES)

/obj/machinery/atmospherics/pipe/simple/Initialize(mapload)
	. = ..()
	if(!mapload || device_type != BINARY || !(dir in GLOB.cardinals))
		return
	if(prob(MAINTENANCE_STEAM_CHANCE) && istype(get_base_area(src), /area/maintenance))
		addtimer(CALLBACK(src, PROC_REF(try_maintenance_steam)), MAINTENANCE_STEAM_DELAY)

/obj/machinery/atmospherics/pipe/simple/proc/try_maintenance_steam()
	// Общая пауза не даёт соседним трубам зашипеть одновременно даже на границе зон.
	var/static/next_release = 0
	if(!isturf(loc) || !istype(get_base_area(src), /area/maintenance))
		return
	addtimer(CALLBACK(src, PROC_REF(try_maintenance_steam)), MAINTENANCE_STEAM_DELAY)
	if(world.time < next_release || invisibility || !(dir in GLOB.cardinals) || QDELETED(parent) || !nodes[1] || !nodes[2])
		return
	if(!length(get_hearers_in_view(MAINTENANCE_STEAM_RANGE, src, SPATIAL_GRID_CONTENTS_TYPE_CLIENTS, FALSE)))
		return
	next_release = world.time + MAINTENANCE_STEAM_COOLDOWN
	// Декоративный пар не меняет состав и давление газа в сети.
	new /obj/effect/temp_visual/maintenance_steam(loc, dir, piping_layer)
	playsound(src, 'sound/machines/hiss.ogg', 15, TRUE, MAINTENANCE_STEAM_RANGE - SOUND_RANGE, ignore_walls = FALSE, local_only = TRUE)

#undef MAINTENANCE_STEAM_CHANCE
#undef MAINTENANCE_STEAM_RANGE
#undef MAINTENANCE_STEAM_COOLDOWN
#undef MAINTENANCE_STEAM_DELAY

/obj/effect/temp_visual/maintenance_steam
	name = "steam"
	icon_state = "smoke"
	alpha = 110
	duration = 1.2 SECONDS
	randomdir = FALSE

/obj/effect/temp_visual/maintenance_steam/Initialize(mapload, pipe_dir, pipe_layer)
	. = ..()
	setDir(pipe_dir)
	PIPING_LAYER_SHIFT(src, pipe_layer)
	transform = matrix() * 0.2
	animate(src, pixel_x = pixel_x + rand(-4, 4), pixel_y = pixel_y + 14, transform = matrix() * 0.65, alpha = 0, time = duration)

/obj/machinery/atmospherics/pipe/simple/SetInitDirections()
	if(dir in GLOB.diagonals)
		initialize_directions = dir
		return
	switch(dir)
		if(NORTH, SOUTH)
			initialize_directions = SOUTH|NORTH
		if(EAST, WEST)
			initialize_directions = EAST|WEST

/obj/machinery/atmospherics/pipe/simple/update_icon()
	. = ..()
	icon_state = "pipe[nodes[1] ? "1" : "0"][nodes[2] ? "1" : "0"]-[piping_layer]"
	update_layer()
	update_alpha()
