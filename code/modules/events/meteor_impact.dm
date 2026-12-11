/datum/round_event_control/meteor_impact
	name = "Meteor Impact"
	description = "Крупный метеорит взрывается на подлёте к случайной зоне отдела."
	typepath = /datum/round_event/meteor_impact
	category = EVENT_CATEGORY_SPACE
	severity = DIRECTOR_SEVERITY_MAJOR
	family = "meteors"
	weight = 4
	min_players = 40
	max_occurrences = 1
	earliest_start = 60 MINUTES
	admin_setup = list(/datum/event_admin_setup/set_location/meteor_impact)

/datum/round_event_control/meteor_impact/can_fire(datum/director_signals/signals)
	return ..() && length(meteor_impact_areas())

/datum/round_event_control/meteor_impact/lavaland
	name = "Meteor Impact: Lavaland"
	description = "Аномальный метеорит превращает зону отдела в базальтовую пустошь с рудными жилами и тендрилями."
	typepath = /datum/round_event/meteor_impact/lavaland
	weight = 3
	earliest_start = 75 MINUTES

/datum/round_event_control/meteor_impact/clown
	name = "Meteor Impact: Clown"
	description = "Клоунский метеорит покрывает комнату пищащим полом, банановой кожурой и хонклингами."
	typepath = /datum/round_event/meteor_impact/clown
	severity = DIRECTOR_SEVERITY_MODERATE
	weight = 3

/datum/round_event_control/meteor_impact/ice
	name = "Meteor Impact: Ice"
	description = "Ледяной метеорит охлаждает комнату и покрывает её снегом и скользким льдом."
	typepath = /datum/round_event/meteor_impact/ice
	severity = DIRECTOR_SEVERITY_MODERATE
	weight = 3

/datum/round_event_control/meteor_impact/overgrown
	name = "Meteor Impact: Overgrown"
	description = "Поросший растениями метеорит превращает комнату в лужайку с кустами и семенами."
	typepath = /datum/round_event/meteor_impact/overgrown
	severity = DIRECTOR_SEVERITY_MODERATE
	weight = 3

/// Target occupied station departments, rather than space, ruins, shuttles or maintenance.
/proc/meteor_impact_areas()
	var/static/list/departments = typecacheof(list(/area/cargo, /area/engineering, /area/medical, /area/science, /area/security, /area/service))
	var/list/areas = list()
	for(var/area/candidate as anything in GLOB.sortedAreas)
		if(!departments[candidate.type] || !(candidate.type in GLOB.the_station_areas) || !(candidate.area_flags & VALID_TERRITORY))
			continue
		var/floor_count = 0
		for(var/turf/floor in candidate)
			if(!isfloorturf(floor) || !is_station_level(floor.z) || floor.is_blocked_turf(exclude_mobs = TRUE))
				continue
			if(++floor_count >= 12)
				areas += candidate
				break
	return areas

/datum/round_event/meteor_impact
	announce_when = 0
	start_when = 20
	end_when = 23
	var/turf/impact_turf
	var/area/impact_area
	var/turf/special_spot
	var/obj/effect/department_meteor/visual
	var/meteor_adjective = "крупный"
	var/meteor_color = LIGHT_COLOR_LAVA
	var/meteor_sound = 'sound/effects/meteorimpact.ogg'
	/// Non-null for variants that replace room floors while preserving walls and equipment.
	var/themed_floor
	var/impacted = FALSE

/datum/round_event/meteor_impact/lavaland
	meteor_adjective = "аномальный"
	meteor_color = "#c179ff"

/datum/round_event/meteor_impact/clown
	meteor_adjective = "клоунский"
	meteor_color = "#ffd84a"
	meteor_sound = 'sound/items/bikehorn.ogg'
	themed_floor = /turf/open/floor/mineral/bananium/meteor

/datum/round_event/meteor_impact/ice
	meteor_adjective = "ледяной"
	meteor_color = "#80dfff"
	themed_floor = /turf/open/floor/plating/ice/meteor

/datum/round_event/meteor_impact/overgrown
	meteor_adjective = "поросший растениями"
	meteor_color = "#80dd65"
	themed_floor = /turf/open/floor/grass/meteor

/// Resolve the target after admin setup, including for False Alarm's announce(TRUE).
/datum/round_event/meteor_impact/proc/find_target()
	if(special_spot)
		if(!isfloorturf(special_spot) || !is_station_level(special_spot.z))
			return FALSE
		impact_turf = special_spot
		impact_area = get_area(impact_turf)
		return TRUE
	var/list/areas = meteor_impact_areas()
	if(!length(areas))
		return FALSE
	impact_area = pick(areas)
	var/list/floors = list()
	for(var/turf/floor in impact_area)
		if(isfloorturf(floor) && is_station_level(floor.z) && !floor.is_blocked_turf(exclude_mobs = TRUE))
			floors += floor
	if(!length(floors))
		return FALSE
	impact_turf = pick(floors)
	return TRUE

/datum/round_event/meteor_impact/announce(fake)
	if(!find_target())
		return
	var/time_to_impact = round((end_when - activeFor) * SSdirector.wait / 10)
	priority_announce("Обнаружен [meteor_adjective] метеорит на траектории столкновения с зоной [impact_area.name]. Ожидаемый удар через [time_to_impact] секунд. Немедленно покиньте опасную зону!", "ВНИМАНИЕ: МЕТЕОРИТ", "meteors", has_important_message = TRUE)
	if(!fake)
		SSmarket?.station_event("meteors")

/datum/round_event/meteor_impact/start()
	if(!impact_turf && !find_target())
		end_when = activeFor
		return
	// The room may have been destroyed or moved aboard a shuttle after the warning.
	if(!isfloorturf(impact_turf) || !is_station_level(impact_turf.z) || get_area(impact_turf) != impact_area)
		message_admins("Meteor Impact cancelled: its announced target is no longer valid.")
		impact_turf = null
		end_when = activeFor
		return
	visual = new(impact_turf, (end_when - start_when) * SSdirector.wait, meteor_color, meteor_sound)
	message_admins("Meteor Impact ([meteor_adjective]) approaching [impact_area.name][ADMIN_JMP(impact_turf)].")
	announce_to_ghosts(visual)

/datum/round_event/meteor_impact/end()
	if(!impact_turf || QDELETED(visual) || impacted)
		return
	if(!is_station_level(impact_turf.z) || get_area(impact_turf) != impact_area)
		QDEL_NULL(visual)
		return
	impacted = TRUE
	// Detonate while the sprite is still approaching, one tile short of the target.
	var/obj/effect/temp_visual/explosion/flash = new(impact_turf)
	flash.plane = HIGH_GAME_PLANE
	flash.layer = ABOVE_FLY_LAYER
	flash.pixel_y -= world.icon_size
	flash.transform = matrix() * 3
	QDEL_NULL(visual)
	impact()

/datum/round_event/meteor_impact/proc/impact()
	if(themed_floor)
		generate_explosion_sounds(impact_turf, 5)
		playsound(impact_turf, meteor_sound, 100, TRUE)
		var/list/floors = transform_room_floors()
		populate_room(floors)
		return
	explosion(impact_turf, 2, 5, 8, 10, flame_range = 3)

/// Copy the room's tiles before changing turfs; avoid iterator invalidation during replacement.
/datum/round_event/meteor_impact/proc/transform_room_floors()
	var/list/candidates = list()
	for(var/turf/target in impact_area)
		if(target.z == impact_turf.z && isfloorturf(target))
			candidates += target
	var/list/floors = list()
	for(var/turf/target as anything in candidates)
		var/turf/open/floor/new_floor = target.TerraformTurf(themed_floor, target.get_z_base_turf(), flags = CHANGETURF_INHERIT_AIR)
		if(istype(new_floor, themed_floor))
			floors += new_floor
		CHECK_TICK
	return floors

/datum/round_event/meteor_impact/proc/populate_room(list/floors)
	return

/// Each payload uses a tile at most once and never spawns into a player or dense furniture.
/datum/round_event/meteor_impact/proc/place_payload(list/candidates, payload_type, amount)
	var/list/spawned = list()
	while(amount > 0 && length(candidates))
		var/turf/target = pick_n_take(candidates)
		var/mob/living/occupant = locate() in target
		if(occupant || target.is_blocked_turf())
			continue
		spawned += new payload_type(target)
		amount--
	return spawned

/datum/round_event/meteor_impact/clown/populate_room(list/floors)
	var/list/candidates = floors.Copy()
	place_payload(candidates, /mob/living/simple_animal/hostile/retaliate/clown/honkling, 3)
	place_payload(candidates, /obj/item/grown/bananapeel, 8)
	place_payload(candidates, /obj/item/bikehorn, 2)
	place_payload(candidates, /obj/item/stack/ore/bananium, 4)

/datum/round_event/meteor_impact/ice/populate_room(list/floors)
	for(var/turf/open/floor/target as anything in floors)
		// A finite cold snap; these turfs do not regenerate planetary air or cold plasma.
		if(target.air)
			target.air.set_temperature(min(target.air.return_temperature(), 260))
			target.air_update_turf(FALSE, FALSE)
	var/list/candidates = floors.Copy()
	place_payload(candidates, /obj/item/stack/sheet/mineral/snow, 8)
	place_payload(candidates, /obj/structure/flora/rock/icy, 4)

/datum/round_event/meteor_impact/overgrown/populate_room(list/floors)
	var/list/candidates = floors.Copy()
	place_payload(candidates, /obj/structure/flora/grass/green, 8)
	place_payload(candidates, /obj/structure/flora/bush, 4)
	place_payload(candidates, /obj/item/seeds/sunflower, 2)
	place_payload(candidates, /obj/item/seeds/apple, 2)

/datum/round_event/meteor_impact/kill()
	QDEL_NULL(visual)
	return ..()

/datum/event_admin_setup/set_location/meteor_impact
	input_text = "Направить метеорит в зону на вашей текущей позиции?"

/datum/event_admin_setup/set_location/meteor_impact/apply_to_event(datum/round_event/meteor_impact/event)
	event.special_spot = chosen_turf
	var/log_message = "[key_name_admin(usr)] aimed a meteor impact at [event.special_spot ? AREACOORD(event.special_spot) : "a random department"]."
	message_admins(log_message)
	log_admin(log_message)

/// Animation only: the meteor must not ram every wall between its starting point and target.
/obj/effect/department_meteor
	name = "приближающийся метеорит"
	desc = "Огромная раскалённая глыба. Лучше уйти с её пути!"
	icon = 'icons/obj/meteor.dmi'
	icon_state = "large"
	plane = HIGH_GAME_PLANE
	layer = ABOVE_FLY_LAYER
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT
	var/obj/effect/department_meteor_shadow/shadow
	var/cleanup_timer

/obj/effect/department_meteor/Initialize(mapload, flight_time = 6 SECONDS, meteor_color = LIGHT_COLOR_LAVA, approach_sound = 'sound/effects/meteorimpact.ogg')
	. = ..()
	color = meteor_color
	set_light(4, 3, meteor_color)
	pixel_x = -8 * world.icon_size
	pixel_y = -18 * world.icon_size
	transform = matrix() * 3
	shadow = new(loc)
	shadow.pixel_x = pixel_x
	shadow.pixel_y = pixel_y + 3 * world.icon_size
	var/matrix/shadow_shape = matrix()
	shadow_shape.Scale(2, 0.75)
	shadow.transform = shadow_shape
	animate(shadow, pixel_x = 0, pixel_y = 0, alpha = 160, time = flight_time, easing = QUAD_EASING | EASE_IN)
	animate(src, pixel_x = 0, pixel_y = -world.icon_size, time = flight_time, easing = QUAD_EASING | EASE_IN)
	playsound(src, approach_sound, 75, TRUE)
	// Fallback for visuals created outside a round event.
	cleanup_timer = QDEL_IN_STOPPABLE(src, flight_time + 10 SECONDS)

/obj/effect/department_meteor/Destroy()
	if(cleanup_timer)
		deltimer(cleanup_timer)
		cleanup_timer = null
	QDEL_NULL(shadow)
	return ..()

/obj/effect/department_meteor_shadow
	name = "тень метеорита"
	icon = 'icons/obj/meteor.dmi'
	icon_state = "large"
	plane = FLOOR_PLANE
	layer = ABOVE_NORMAL_TURF_LAYER
	color = "#000000"
	alpha = 60
	anchored = TRUE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/// Painted steel squeaks like bananium, without turning every room tile into rare metal.
/turf/open/floor/mineral/bananium/meteor
	name = "пищащий цирковой пол"
	desc = "Яркое покрытие на обычной стали. Каждый шаг сопровождается писком."
	floor_tile = /obj/item/stack/tile/plasteel
	baseturfs = /turf/open/space

/turf/open/floor/plating/ice/meteor
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	initial_temperature = 260
	temperature = 260
	planetary_atmos = FALSE
	baseturfs = /turf/open/space

/turf/open/floor/grass/meteor
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	planetary_atmos = FALSE
	baseturfs = /turf/open/space

/// Station-compatible volcanic ground: no infinite planetary atmosphere or lava baseturf.
/turf/open/floor/plating/asteroid/basalt/meteor
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	baseturfs = /turf/open/space
	planetary_atmos = FALSE

/turf/closed/mineral/meteor
	name = "богатая рудная порода"
	turf_type = /turf/open/floor/plating/asteroid/basalt/meteor
	baseturfs = /turf/open/floor/plating/asteroid/basalt/meteor
	initial_gas_mix = OPENTURF_DEFAULT_ATMOS
	stops_meteors = TRUE
	var/static/list/meteor_ores = list(/obj/item/stack/ore/iron = 30, /obj/item/stack/ore/silver = 20,
		/obj/item/stack/ore/gold = 20, /obj/item/stack/ore/titanium = 20, /obj/item/stack/ore/uranium = 10,
		/obj/item/stack/ore/diamond = 10, /obj/item/stack/ore/plasma = 10, /obj/item/stack/ore/bluespace_crystal = 5)

/turf/closed/mineral/meteor/Initialize(mapload)
	. = ..()
	Change_Ore(pickweight(meteor_ores))
	mineralAmt = rand(4, 7)

/turf/closed/mineral/meteor/gets_drilled(user, give_exp = FALSE)
	. = ..()
	// The base implementation passes a null scrape amount, which leaves this fork's rock intact.
	if(istype(src, /turf/closed/mineral/meteor))
		ScrapeAway(flags = CHANGETURF_INHERIT_AIR)

/datum/round_event/meteor_impact/lavaland/impact()
	generate_explosion_sounds(impact_turf, 8)
	playsound(impact_turf, 'sound/effects/meteorimpact.ogg', 100, TRUE)
	// Local reactions avoid an asynchronous blast destroying freshly generated terrain and tendrils.
	for(var/mob/living/victim in range(2, impact_turf))
		if(get_area(victim) == impact_area)
			victim.ex_act(EXPLODE_HEAVY)
	terraform_area()

/// Bound the transformation to the announced room and floor; neighboring departments stay intact.
/datum/round_event/meteor_impact/lavaland/proc/terraform_area()
	var/list/new_floors = list()
	var/list/affected_turfs = list()
	for(var/turf/room_turf in impact_area)
		affected_turfs += room_turf
	for(var/turf/old_turf as anything in affected_turfs)
		if(old_turf.z != impact_turf.z || (!isfloorturf(old_turf) && !iswallturf(old_turf)))
			continue
		var/make_rock = iswallturf(old_turf)
		if(can_place_rock(old_turf))
			make_rock ||= prob(20)
		else
			make_rock = FALSE
		var/base_turf = old_turf.get_z_base_turf()
		if(make_rock)
			old_turf.TerraformTurf(/turf/closed/mineral/meteor, list(base_turf, /turf/open/floor/plating/asteroid/basalt/meteor), flags = CHANGETURF_INHERIT_AIR)
		else
			var/turf/new_floor = old_turf.TerraformTurf(/turf/open/floor/plating/asteroid/basalt/meteor, base_turf, flags = CHANGETURF_INHERIT_AIR)
			if(istype(new_floor, /turf/open/floor/plating/asteroid/basalt/meteor))
				new_floors += new_floor
		CHECK_TICK
	spawn_tendrils(new_floors)

/// Do not wall living players, machinery, furniture or dropped items into a mineral deposit.
/datum/round_event/meteor_impact/lavaland/proc/can_place_rock(turf/target)
	for(var/atom/movable/occupant in target)
		if(isliving(occupant) || istype(occupant, /obj/machinery) || istype(occupant, /obj/structure) || istype(occupant, /obj/item))
			return FALSE
	return TRUE

/datum/round_event/meteor_impact/lavaland/proc/spawn_tendrils(list/floors)
	var/tendrils_left = clamp(round(length(floors) / 40), 1, 3)
	var/list/spawned = list()
	var/list/candidates = floors.Copy()
	while(tendrils_left && length(candidates))
		var/turf/target = pick_n_take(candidates)
		if(target.is_blocked_turf())
			continue
		var/too_close = FALSE
		for(var/obj/structure/spawner/lavaland/tendril as anything in spawned)
			if(get_dist(tendril, target) < 4)
				too_close = TRUE
				break
		if(too_close)
			continue
		var/tendril_type = pick(/obj/structure/spawner/lavaland, /obj/structure/spawner/lavaland/goliath, /obj/structure/spawner/lavaland/legion)
		spawned += new tendril_type(target)
		tendrils_left--
