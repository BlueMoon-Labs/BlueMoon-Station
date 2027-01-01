/turf/open/floor/plating/smooth
	name = "grass patch"
	desc = "Вы не можете сказать, настоящая ли это трава или просто дешевая пластиковая имитация."
	icon = 'modular_splurt/icons/turf/smooth/_smooth.dmi'
	icon_state = "grass"
	base_icon_state = "grass"
	flags_1 = NONE
	bullet_bounce_sound = null
	footstep = FOOTSTEP_GRASS
	barefootstep = FOOTSTEP_GRASS
	clawfootstep = FOOTSTEP_GRASS
	heavyfootstep = FOOTSTEP_GENERIC_HEAVY
	turf_flags = TURF_FLAGS_FLOOR & ~(TURF_INTACT | TURF_TILED_DIRT)
	smooth = SMOOTH_MORE|SMOOTH_BORDER
	// Раньше список ехал через smoothing_groups, а Initialize() перекладывал его в
	// canSmoothWith. Переменная smoothing_groups при этом стояла на каждом атоме мира ради
	// трёх типов турфов; список задаётся прямо здесь, результат тот же.
	canSmoothWith = list(/turf/closed/indestructible)
	layer = 2.1
	attachment_holes = FALSE
	var/smooth_icon = 'modular_splurt/icons/turf/smooth/grass.dmi'
	var/smooth_offset = 8

/turf/open/floor/plating/smooth/Initialize()
	var/matrix/M = new
	M.Translate(-smooth_offset, -smooth_offset)
	transform = M
	icon = smooth_icon
	. = ..()

/turf/open/floor/plating/smooth/grass
	name = "grass patch"
	desc = "Пышная трава джунглей."
	icon_state = "grass"
	base_icon_state = "grass"
	footstep = FOOTSTEP_GRASS
	barefootstep = FOOTSTEP_GRASS
	clawfootstep = FOOTSTEP_GRASS
	heavyfootstep = FOOTSTEP_GENERIC_HEAVY
	layer = 2.1
	smooth_icon = 'modular_splurt/icons/turf/smooth/grass.dmi'
	canSmoothWith = list(/turf/open/floor/plating/smooth/grass, /turf/closed/indestructible)
	smooth_offset = 8

/turf/open/floor/plating/smooth/dirt
	name = "dirt"
	desc = "При ближайшем рассмотрении это все равно грязь."
	icon_state = "dirt"
	base_icon_state = "dirt"
	footstep = FOOTSTEP_SAND
	barefootstep = FOOTSTEP_SAND
	clawfootstep = FOOTSTEP_SAND
	heavyfootstep = FOOTSTEP_GENERIC_HEAVY
	layer = 2.09
	smooth_icon = 'modular_splurt/icons/turf/smooth/dirt.dmi'
	canSmoothWith = list(/turf/open/floor/plating/smooth/dirt, /turf/closed/indestructible)
	smooth_offset = 6

/turf/open/floor/plating/smooth/grass/lavaland_jungle
	baseturfs = /turf/open/lava/smooth/lava_land_surface
	color = "#dbd1b4"
	initial_gas_mix = LAVALAND_DEFAULT_ATMOS
	planetary_atmos = TRUE

/turf/open/floor/plating/smooth/dirt/lavaland_jungle
	baseturfs = /turf/open/lava/smooth/lava_land_surface
	color = "#615c59"
	initial_gas_mix = LAVALAND_DEFAULT_ATMOS
	planetary_atmos = TRUE

/turf/open/water/lavaland_jungle
	baseturfs = /turf/open/lava/smooth/lava_land_surface
	icon = 'modular_splurt/icons/turf/water.dmi'
	icon_state = "shallow"
	base_icon_state = "shallow"
	color = "#648363"
	slowdown = 3

