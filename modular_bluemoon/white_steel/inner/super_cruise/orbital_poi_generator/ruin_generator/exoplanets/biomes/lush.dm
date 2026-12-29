/datum/exoplanet_biome/lush
	name = "Lush"
	area_type = /area/planet/forest
	biome_id = "forest"
	display_name = "Лесной планетоид"
	atmosphere = OPENTURF_DEFAULT_ATMOS
	deep_rock_type = /turf/closed/mineral/random/exoplanet_forest
	shallow_rock_type = /turf/closed/mineral/random/exoplanet_forest
	river_type = /turf/open/water/jungle/default_atmos
	beach_type = /turf/open/floor/plating/beach/sand/exoplanet
	plains_type = /turf/open/floor/grass/exoplanet
	plains_decoration = list(/obj/structure/flora/ausbushes/fullgrass = 3, /obj/structure/flora/ausbushes/ppflowers = 1, /obj/structure/flora/tree/pine = 1)
	jungle_type = /turf/open/floor/grass/exoplanet
	jungle_decoration = list(/obj/structure/flora/tree/pine = 5, /obj/structure/flora/bush = 2, /obj/structure/flora/ausbushes/fullgrass = 1)

/turf/open/floor/grass/exoplanet
	desc = "Густая зелёная трава лесного планетоида."
	baseturfs = /turf/open/floor/grass/exoplanet
	planetary_atmos = TRUE

/turf/closed/mineral/random/exoplanet_forest
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	turf_type = /turf/open/floor/grass/exoplanet
	baseturfs = /turf/open/floor/grass/exoplanet

/area/planet/forest
