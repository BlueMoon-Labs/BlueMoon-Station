/// Suppress fauna during terrain tests; exercise the real conversion code.
/datum/round_event/meteor_impact/lavaland/unit_test
	var/list/converted_floors

/datum/round_event/meteor_impact/lavaland/unit_test/spawn_tendrils(list/floors)
	converted_floors = floors

/area/meteor_impact_unit_test
	area_flags = NONE
	requires_power = FALSE

/datum/unit_test/meteor_impact_terrain/Run()
	var/turf/center = run_loc_floor_bottom_left
	var/turf/rock = get_step(center, NORTH)
	var/turf/outside = get_step(center, EAST)
	var/turf/hole = get_step(rock, EAST)
	var/turf/protected = get_step(rock, NORTH)
	var/area/original_area = get_area(center)
	var/area/meteor_impact_unit_test/room = new
	room.contents.Add(center, rock, hole, protected)
	rock.ChangeTurf(/turf/closed/wall)
	hole.ChangeTurf(/turf/open/space)
	protected.ChangeTurf(/turf/closed/indestructible)
	var/mob/living/carbon/human/occupant = allocate(/mob/living/carbon/human, center)
	var/datum/round_event/meteor_impact/lavaland/unit_test/event = new(FALSE)
	event.impact_turf = center
	event.impact_area = room
	event.terraform_area()
	var/center_converted = istype(center, /turf/open/floor/plating/asteroid/basalt/meteor)
	var/rock_converted = istype(rock, /turf/closed/mineral/meteor)
	var/outside_unchanged = istype(outside, /turf/open/floor/plasteel)
	var/hole_unchanged = isspaceturf(hole)
	var/protected_unchanged = istype(protected, /turf/closed/indestructible)
	var/turf/closed/mineral/meteor/ore_wall = rock
	var/ore_amount = ore_wall.mineralAmt
	var/ore_type = ore_wall.mineralType
	ore_wall.gets_drilled()
	var/mined_to_basalt = istype(rock, /turf/open/floor/plating/asteroid/basalt/meteor)
	var/turf/open/floor/mined_floor = rock
	var/planetary = mined_floor.planetary_atmos
	var/on_same_turf = get_turf(occupant) == center
	var/bottom_turf = center.get_z_base_turf()
	center.ScrapeAway()
	var/removed_to_base = center.type == bottom_turf

	event.kill()
	qdel(event)
	original_area.contents.Add(center, rock, hole, protected)
	qdel(room, force = TRUE)

	TEST_ASSERT(center_converted && on_same_turf, "An occupied floor must become basalt without trapping or deleting its occupant")
	TEST_ASSERT(rock_converted && ore_type && ore_amount >= 4, "Room walls must become rich mineral deposits")
	TEST_ASSERT(outside_unchanged, "A neighboring room must not be converted")
	TEST_ASSERT(hole_unchanged && protected_unchanged, "Conversion must preserve space and indestructible tiles")
	TEST_ASSERT(mined_to_basalt && !planetary, "Mining meteor rock must leave station basalt without planetary atmosphere")
	TEST_ASSERT(removed_to_base, "Removing basalt must expose the map's base, without leaving a self-regenerating volcanic floor")

/// Deleting or cancelling the flight must also remove its shadow.
/datum/unit_test/meteor_impact_visual_cleanup/Run()
	var/datum/round_event/meteor_impact/event = new(FALSE)
	event.visual = allocate(/obj/effect/department_meteor, run_loc_floor_bottom_left, 6 SECONDS, TRUE)
	var/obj/effect/department_meteor/meteor = event.visual
	var/obj/effect/department_meteor_shadow/shadow = meteor.shadow
	TEST_ASSERT_NOTNULL(shadow, "An approaching meteor must cast a shadow")
	TEST_ASSERT_EQUAL(meteor.plane, HIGH_GAME_PLANE, "The approaching meteor must render above the room")
	TEST_ASSERT(meteor.pixel_y < 0, "The meteor must approach from below the target")
	event.kill()
	qdel(event)
	TEST_ASSERT(QDELETED(meteor) && QDELETED(shadow), "Cancelling the event must remove the meteor and its shadow")

/// Admin targeting must be resolved after New(), without creating a meteor during a false alarm.
/datum/unit_test/meteor_impact_admin_target/Run()
	var/turf/target = run_loc_floor_bottom_left
	var/datum/space_level/level = SSmapping.get_level(target.z)
	var/list/old_traits = level.traits
	level.traits = old_traits.Copy()
	level.traits[ZTRAIT_STATION] = TRUE
	var/datum/round_event/meteor_impact/event = new(FALSE)
	event.special_spot = target
	var/resolved = event.find_target()
	var/correct_target = event.impact_turf == target && event.impact_area == get_area(target)
	var/no_visual = isnull(event.visual)
	level.traits[ZTRAIT_STATION] = FALSE
	var/away_accepted = event.find_target()
	level.traits = old_traits
	event.kill()
	qdel(event)
	TEST_ASSERT(resolved && correct_target, "An admin-selected location must be used after event creation")
	TEST_ASSERT(no_visual, "Resolving a fake announcement's target must not launch a meteor")
	TEST_ASSERT(!away_accepted, "A location outside station levels must not be accepted")

/// Station tendrils expose space; mining tendrils retain their usual chasm.
/datum/unit_test/meteor_tendril_collapse/Run()
	var/turf/center = locate(run_loc_floor_bottom_left.x + 2, run_loc_floor_bottom_left.y + 2, run_loc_floor_bottom_left.z)
	var/datum/space_level/level = SSmapping.get_level(center.z)
	var/list/old_traits = level.traits
	level.traits = old_traits.Copy()
	level.traits[ZTRAIT_STATION] = TRUE
	level.traits[ZTRAIT_BASETURF] = /turf/open/space
	var/obj/effect/collapse/station_collapse = allocate(/obj/effect/collapse, center)
	station_collapse.collapse()
	var/station_is_space = isspaceturf(center)
	center.ChangeTurf(/turf/open/floor/plasteel)
	level.traits[ZTRAIT_STATION] = FALSE
	var/obj/effect/collapse/mining_collapse = allocate(/obj/effect/collapse, center)
	mining_collapse.collapse()
	var/mining_is_chasm = istype(center, /turf/open/chasm/lavaland)
	level.traits = old_traits
	TEST_ASSERT(station_is_space, "Destroyed station tendrils must leave space rather than a lavaland chasm")
	TEST_ASSERT(mining_is_chasm, "Destroyed mining tendrils must still leave their normal lavaland chasm")
