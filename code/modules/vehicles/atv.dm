
/obj/vehicle/ridden/atv
	name = "all-terrain vehicle"
	desc = "Вездеход, созданный для легкого перемещения по пересеченной местности. Одна из немногих технологий старой Земли, которая до сих пор актуальна на большинстве планетарных аванпостов."
	icon_state = "atv"
	key_type = /obj/item/key
	var/static/mutable_appearance/atvcover

/obj/vehicle/ridden/atv/Initialize(mapload)
	. = ..()
	var/datum/component/riding/D = LoadComponent(/datum/component/riding)
	D.vehicle_move_delay = 0.8
	D.set_riding_offsets(RIDING_OFFSET_ALL, list(TEXT_NORTH = list(0, 4), TEXT_SOUTH = list(0, 4), TEXT_EAST = list(0, 4), TEXT_WEST = list( 0, 4)))
	D.set_vehicle_dir_layer(SOUTH, ABOVE_MOB_LAYER)
	D.set_vehicle_dir_layer(NORTH, OBJ_LAYER)
	D.set_vehicle_dir_layer(EAST, OBJ_LAYER)
	D.set_vehicle_dir_layer(WEST, OBJ_LAYER)

/obj/vehicle/ridden/atv/post_buckle_mob(mob/living/M)
	add_overlay(atvcover)
	return ..()

/obj/vehicle/ridden/atv/post_unbuckle_mob(mob/living/M)
	if(!has_buckled_mobs())
		cut_overlay(atvcover)
	return ..()

//TURRETS!
/obj/vehicle/ridden/atv/turret
	var/obj/machinery/porta_turret/syndicate/vehicle_turret/turret = null

/obj/machinery/porta_turret/syndicate/vehicle_turret
	name = "mounted turret"
	scan_range = 7
	density = FALSE

/obj/vehicle/ridden/atv/turret/Initialize(mapload)
	. = ..()
	turret = new(loc)
	turret.base = src

/obj/vehicle/ridden/atv/turret/Moved()
	. = ..()
	if(!turret)
		return
	var/turf/our_turf = get_turf(src)
	if(!our_turf)
		return
	turret.forceMove(our_turf)
	switch(dir)
		if(NORTH)
			turret.pixel_x = 0
			turret.pixel_y = 4
			turret.layer = ABOVE_MOB_LAYER
		if(EAST)
			turret.pixel_x = -12
			turret.pixel_y = 4
			turret.layer = OBJ_LAYER
		if(SOUTH)
			turret.pixel_x = 0
			turret.pixel_y = 4
			turret.layer = OBJ_LAYER
		if(WEST)
			turret.pixel_x = 12
			turret.pixel_y = 4
			turret.layer = OBJ_LAYER

/obj/vehicle/ridden/atv/snowmobile
	name = "snowmobile"
	desc = "гусеничная машина, предназначенная для использования по снегу, однако похоже, что ей будет трудно передвигаться в другом месте."
	icon_state = "snowmobile"

/obj/vehicle/ridden/atv/snowmobile/Moved()
	. = ..()
	var/static/list/snow_typecache = typecacheof(list(/turf/open/floor/plating/asteroid/snow/icemoon, /turf/open/floor/plating/snowed/smoothed/icemoon, /turf/open/floor/plating/snowed, /turf/open/floor/plating/asteroid/snow))
	var/datum/component/riding/E = LoadComponent(/datum/component/riding)
	if(snow_typecache[loc.type])
		E.vehicle_move_delay = 1
	else
		E.vehicle_move_delay = 2

/obj/vehicle/ridden/atv/snowmobile/snowcurity
	name = "security snowmobile"
	desc = "для тех случаев, когда вы хотите выглядеть еще большим инструментом, чем езда на секвее."
	icon_state = "snowcurity"
	key_type = /obj/item/key/security
