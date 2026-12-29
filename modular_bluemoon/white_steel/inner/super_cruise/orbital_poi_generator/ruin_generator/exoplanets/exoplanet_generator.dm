#define EXOPLANET_NOISE_SCALE 65
#define EXOPLANET_RIVER_HEIGHT 0.25
#define EXOPLANET_BEACH_HEIGHT 0.32
#define EXOPLANET_MOUNTAIN_HEIGHT 0.7
#define EXOPLANET_DEEP_MOUNTAIN_HEIGHT 0.8
#define EXOPLANET_RUIN_CLEARANCE 3
#define EXOPLANET_LANDING_SIZE 40

/proc/generate_exoplanet(center_z, datum/exoplanet_biome/biome)
	if(!biome)
		biome = pick_exoplanet_biome()
	var/datum/space_level/space_level = SSmapping.get_level(center_z)
	space_level.generating = TRUE
	SSair.pause_z(center_z)
	try
		var/list/planet_turfs = _generate_exoplanet(center_z, biome)
		SSair.unpause_z(center_z, planet_turfs)
	catch(var/exception/e)
		message_admins("Не удалось сгенерировать планетоид!")
		log_runtime("Ошибка генерации планетоида: [e] в [e.file]:[e.line]")
		SSair.unpause_z(center_z)
	space_level.generating = FALSE

// Вызывается внутри генератора руины с уже приостановленной атмосферой.
// Возвращает только новые открытые турфы для общей инициализации атмосферы.
/proc/_generate_exoplanet(center_z, datum/exoplanet_biome/biome, list/blocked_turfs)
	var/seed = rand(0, 999999)
	var/vegetation_seed = rand(0, 999999)
	// Области принадлежат миру и переиспользуются: после зачистки не копятся пустые экземпляры.
	var/area/new_area = GLOB.areas_by_type[biome.area_type]
	if(!new_area)
		new_area = new biome.area_type
		new_area.setup(biome.display_name)
		new_area.always_unpowered = TRUE
	var/list/planet_turfs = list()
	var/min_x = world.maxx
	var/max_x = 1
	var/min_y = world.maxy
	var/max_y = 1
	for(var/coordinates in blocked_turfs)
		var/list/position = splittext(coordinates, "_")
		var/position_x = text2num(position[1])
		var/position_y = text2num(position[2])
		min_x = min(min_x, position_x)
		max_x = max(max_x, position_x)
		min_y = min(min_y, position_y)
		max_y = max(max_y, position_y)
		CHECK_TICK
	var/landing_center_y = round((min_y + max_y) / 2)
	for(var/turf/tile as anything in block(locate(1, 1, center_z), locate(world.maxx, world.maxy, center_z)))
		CHECK_TICK
		if(!isspaceturf(tile))
			// Под фундаментом здания остаётся грунт, а не космос или лава.
			tile.baseturfs = list(biome.plains_type)
			continue
		new_area.contents += tile
		// Проходы вокруг руины и примыкающая площадка свободны от лавы, скал и деревьев.
		var/near_ruin = length(blocked_turfs) && tile.x >= min_x - EXOPLANET_RUIN_CLEARANCE && tile.x <= max_x + EXOPLANET_RUIN_CLEARANCE && tile.y >= min_y - EXOPLANET_RUIN_CLEARANCE && tile.y <= max_y + EXOPLANET_RUIN_CLEARANCE
		var/landing_zone = length(blocked_turfs) && tile.x >= min_x - EXOPLANET_RUIN_CLEARANCE - EXOPLANET_LANDING_SIZE && tile.x < min_x - EXOPLANET_RUIN_CLEARANCE && abs(tile.y - landing_center_y) <= EXOPLANET_LANDING_SIZE / 2
		var/terrain_type = biome.plains_type
		var/list/decorations
		var/decoration_chance = 0
		if(!near_ruin && !landing_zone)
			var/height = text2num(rustg_noise_get_at_coordinates("[seed]", "[tile.x / EXOPLANET_NOISE_SCALE]", "[tile.y / EXOPLANET_NOISE_SCALE]"))
			if(height > EXOPLANET_DEEP_MOUNTAIN_HEIGHT)
				terrain_type = biome.deep_rock_type
			else if(height > EXOPLANET_MOUNTAIN_HEIGHT)
				terrain_type = biome.shallow_rock_type
			else if(height <= EXOPLANET_RIVER_HEIGHT)
				terrain_type = biome.river_type
			else if(height <= EXOPLANET_BEACH_HEIGHT)
				terrain_type = biome.beach_type
			else
				var/vegetation = text2num(rustg_noise_get_at_coordinates("[vegetation_seed]", "[tile.x / EXOPLANET_NOISE_SCALE]", "[tile.y / EXOPLANET_NOISE_SCALE]"))
				if(vegetation > 0.5)
					terrain_type = biome.jungle_type
					decorations = biome.jungle_decoration
					decoration_chance = biome.jungle_decoration_chance
				else
					decorations = biome.plains_decoration
					decoration_chance = biome.plains_decoration_chance
		var/turf/new_tile = tile.ChangeTurf(terrain_type, list(biome.plains_type), CHANGETURF_IGNORE_AIR)
		new_tile.initial_gas_mix = biome.atmosphere
		if(isopenturf(new_tile))
			var/turf/open/open_tile = new_tile
			open_tile.planetary_atmos = TRUE
			planet_turfs += open_tile
			if(length(decorations) && prob(decoration_chance))
				var/decoration_type = pickweight(decorations)
				if(ispath(decoration_type, /obj/structure/flora))
					new decoration_type(open_tile)
	new_area.update_areasize()
	new_area.reg_in_areas_in_z()
	return planet_turfs

#undef EXOPLANET_NOISE_SCALE
#undef EXOPLANET_RIVER_HEIGHT
#undef EXOPLANET_BEACH_HEIGHT
#undef EXOPLANET_MOUNTAIN_HEIGHT
#undef EXOPLANET_DEEP_MOUNTAIN_HEIGHT
#undef EXOPLANET_RUIN_CLEARANCE
#undef EXOPLANET_LANDING_SIZE
