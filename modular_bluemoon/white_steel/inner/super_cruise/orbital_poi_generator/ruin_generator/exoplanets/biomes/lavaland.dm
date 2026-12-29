/datum/exoplanet_biome/lavaland
	name = "lavaland"
	biome_id = "lavaland"
	display_name = "Вулканический планетоид"
	atmosphere = LAVALAND_DEFAULT_ATMOS

	area_type = /area/planet/lavaland

	// Породы и лава используют те же турфы, что и поверхность лаваленда.
	deep_rock_type = /turf/closed/mineral/random/volcanic
	shallow_rock_type = /turf/closed/mineral/random/volcanic

	river_type = /turf/open/lava/smooth/lava_land_surface
	beach_type = /turf/open/floor/plating/asteroid/basalt/lava_land_surface

	plains_type = /turf/open/floor/plating/asteroid/basalt/lava_land_surface
	// Врагов создаёт сложность контракта, а не декорации биома.
	plains_decoration = list(/obj/structure/flora/ash/leaf_shroom = 2, /obj/structure/flora/ash/cap_shroom = 2, /obj/structure/flora/ash/stem_shroom = 2, /obj/structure/flora/ash/cacti = 1, /obj/structure/flora/ash/tall_shroom = 2)

	jungle_type = /turf/open/floor/plating/asteroid/basalt/lava_land_surface
	jungle_decoration = list(/obj/structure/flora/ash/tall_shroom = 2, /obj/structure/flora/ash/cacti = 1, /obj/structure/flora/rock/pile = 2)
	// Повышенный уровень лавы и крупный масштаб шума создают обширные озёра.
	terrain_noise_scale = 85
	river_height = 0.45
	beach_height = 0.5

/area/planet/lavaland
	icon_state = "Unknown Planet"
