/datum/exoplanet_biome
	var/name
	var/biome_id = "snow"
	var/display_name = "Снежный планетоид"
	var/atmosphere = FROZEN_ATMOS

	var/area_type = /area/planet

	// Порода, водоёмы и растительность поверхности.
	var/deep_rock_type = /turf/closed/mineral/snowmountain/cavern
	var/shallow_rock_type = /turf/closed/mineral/snowmountain

	var/river_type = /turf/open/floor/plating/ice/smooth
	var/beach_type = /turf/open/floor/plating/asteroid/snow

	var/plains_type = /turf/open/floor/plating/asteroid/snow
	var/list/plains_decoration = list(/obj/structure/flora/tree/pine = 1)

	var/jungle_type = /turf/open/floor/plating/asteroid/snow
	var/list/jungle_decoration = list(/obj/structure/flora/tree/pine = 1)
	var/plains_decoration_chance = 2
	var/jungle_decoration_chance = 8

// Профили общие для всех контрактов и не содержат состояния отдельной миссии.
/proc/pick_exoplanet_biome()
	var/static/list/biomes = list(
		new /datum/exoplanet_biome/desert(),
		new /datum/exoplanet_biome/snow(),
		new /datum/exoplanet_biome/lavaland(),
		new /datum/exoplanet_biome/lush(),
	)
	return pick(biomes)

/datum/exoplanet_biome/snow
	name = "snow"

/datum/exoplanet_biome/desert
	name = "desert"
	area_type = /area/planet/desert
	biome_id = "desert"
	display_name = "Пустынный планетоид"
	atmosphere = OPENTURF_DEFAULT_ATMOS
	deep_rock_type = /turf/closed/mineral/random/exoplanet_desert
	shallow_rock_type = /turf/closed/mineral/random/exoplanet_desert
	river_type = /turf/open/floor/plating/beach/sand/exoplanet
	beach_type = /turf/open/floor/plating/beach/sand/exoplanet
	plains_type = /turf/open/floor/plating/beach/sand/exoplanet
	plains_decoration = list(/obj/structure/flora/rock/pile = 1)
	jungle_type = /turf/open/floor/plating/beach/sand/exoplanet
	jungle_decoration = list(/obj/structure/flora/rock/pile = 4, /obj/structure/flora/tree/dead = 1)
	plains_decoration_chance = 0.5
	jungle_decoration_chance = 1

/turf/open/floor/plating/beach/sand/exoplanet
	desc = "Сухой песок покрывает поверхность планетоида."
	planetary_atmos = TRUE

/turf/closed/mineral/random/exoplanet_desert
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	turf_type = /turf/open/floor/plating/beach/sand/exoplanet
	baseturfs = /turf/open/floor/plating/beach/sand/exoplanet

/area/planet
	icon_state = "Unknown Planet"
	has_gravity = STANDARD_GRAVITY
	flags_1 = NONE
	sound_environment = SOUND_AREA_LAVALAND
	always_unpowered = TRUE
	//poweralm = FALSE
	power_environ = FALSE
	power_equip = FALSE
	power_light = FALSE
	requires_power = TRUE
	dynamic_lighting = DYNAMIC_LIGHTING_DISABLED
	outdoors = TRUE
	luminosity = 1

/area/planet/desert
