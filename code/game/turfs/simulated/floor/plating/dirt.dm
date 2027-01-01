/turf/open/floor/plating/dirt
	gender = PLURAL
	name = "dirt"
	desc = "При ближайшем рассмотрении это все равно грязь."
	icon = 'icons/turf/floors.dmi'
	icon_state = "dirt"
	base_icon_state = "dirt"
	baseturfs = /turf/open/chasm/jungle
	initial_gas_mix = LAVALAND_DEFAULT_ATMOS
	planetary_atmos = TRUE
	attachment_holes = FALSE
	footstep = FOOTSTEP_SAND
	barefootstep = FOOTSTEP_SAND
	clawfootstep = FOOTSTEP_SAND
	heavyfootstep = FOOTSTEP_GENERIC_HEAVY
	turf_flags = TURF_FLAGS_FLOOR & ~(TURF_INTACT | TURF_TILED_DIRT)

/turf/open/floor/plating/dirt/dark
	icon_state = "greenerdirt"
	base_icon_state = "greenerdirt"

/turf/open/floor/plating/dirt/try_replace_tile(obj/item/stack/tile/T, mob/user, params)
	return

/turf/open/floor/plating/dirt/space
	baseturfs = /turf/baseturf_bottom
	planetary_atmos = FALSE
	desc = "При ближайшем рассмотрении под грязью обнаруживается металлическое покрытие."

/turf/open/floor/plating/dirt/space/airless
	initial_gas_mix = AIRLESS_ATMOS

/turf/open/floor/plating/dirt/station
	baseturfs = /turf/open/floor/plating
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	planetary_atmos = FALSE
	desc = "При ближайшем рассмотрении под грязью обнаруживается металлическое покрытие."
