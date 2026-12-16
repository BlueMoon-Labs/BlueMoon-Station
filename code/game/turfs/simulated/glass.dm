/turf/open/floor/glass
	name = "Glass floor"
	desc = "Прозрачный стеклянный пол: сквозь него видны коммуникации под полом, а кромка мягко светится."
	icon = 'icons/turf/floors/glass.dmi'
	icon_state = "floor_glass"
	baseturfs = /turf/open/openspace
	// Стекло не считается целым полом: трубы и кабели под ним остаются видимыми.
	turf_flags = TURF_FLAGS_FLOOR & ~TURF_INTACT
	smooth = SMOOTH_MORE
	canSmoothWith = list(/turf/open/floor/glass, /turf/open/floor/glass/reinforced)
	footstep = FOOTSTEP_PLATING
	barefootstep = FOOTSTEP_HARD_BAREFOOT
	clawfootstep = FOOTSTEP_HARD_CLAW
	heavyfootstep = FOOTSTEP_GENERIC_HEAVY
	floor_tile = /obj/item/stack/sheet/glass
	// Свет исходит от самого турфа: его не гасит «Великая тьма» кошмара.
	light_range = 2
	light_power = 0.8
	light_color = LIGHT_COLOR_CYAN

// /turf/open/floor/glass/setup_broken_states()
// 	return list("glass-damaged1", "glass-damaged2", "glass-damaged3")


/turf/open/floor/glass/Initialize(mapload)
	icon_state = "" //Prevent the normal icon from appearing behind the smooth overlays
	..()
	return INITIALIZE_HINT_LATELOAD

/turf/open/floor/glass/LateInitialize()
	. = ..()
	AddElement(/datum/element/turf_z_transparency, TRUE)

/// n(omegalul)
/turf/open/floor/glass/crowbar_act(mob/living/user, obj/item/I)
	return TRUE

/turf/open/floor/glass/wrench_act(mob/living/user, obj/item/I)
	to_chat(user, "<span class='notice'>You begin removing glass...</span>")
	if(I.use_tool(src, user, 30, volume=80))
		if(!istype(src, /turf/open/floor/glass))
			return TRUE
		if(floor_tile)
			new floor_tile(src, 1)
		ScrapeAway(flags = CHANGETURF_INHERIT_AIR)
	return TRUE

/turf/open/floor/glass/reinforced
	name = "Reinforced glass floor"
	desc = "Усиленный стеклянный пол с сеткой из прутьев: сквозь него видны коммуникации, а сам он мягко светится."
	icon = 'icons/turf/floors/reinf_glass.dmi'
	icon_state = "floor_glass"
	base_icon_state = "reinf_glass"
	floor_tile = /obj/item/stack/sheet/rglass

// /turf/open/floor/glass/reinforced/setup_broken_states()
// 	return list("reinf_glass-damaged1", "reinf_glass-damaged2", "reinf_glass-damaged3")

/turf/open/floor/glass/reinforced/wrench_act(mob/living/user, obj/item/I)
	to_chat(user, "<span class='notice'>You begin removing reinforced glass...</span>")
	if(I.use_tool(src, user, 30, volume=80))
		if(!istype(src, /turf/open/floor/glass/reinforced))
			return TRUE
		if(floor_tile)
			new floor_tile(src, 1)
		ScrapeAway(flags = CHANGETURF_INHERIT_AIR)
	return TRUE
