//The effect when you wrap a dead body in gift wrap
/obj/effect/spresent
	name = "strange present"
	desc = "Это... подарок?"
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "strangepresent"
	density = TRUE
	anchored = FALSE

/obj/effect/beam
	name = "beam"
	var/def_zone
	pass_flags = PASSTABLE

/obj/effect/beam/singularity_act()
	return

/obj/effect/beam/singularity_pull()
	return

/obj/effect/spawner
	name = "object spawner"

/obj/effect/list_container
	name = "list container"

/obj/effect/list_container/mobl
	name = "mobl"
	var/master = null

	var/list/container = list(  )

/obj/effect/overlay/thermite
	name = "thermite"
	desc = "Выглядит горячим."
	icon = 'icons/effects/fire.dmi'
	icon_state = "2" //what?
	anchored = TRUE
	opacity = TRUE
	density = TRUE
	layer = FLY_LAYER

//Makes a tile fully lit no matter what
/obj/effect/fullbright
	icon = 'icons/effects/alphacolors.dmi'
	icon_state = "white"
	plane = LIGHTING_PLANE
	layer = LIGHTING_LAYER
	blend_mode = BLEND_ADD

/// Засветка турфа по смещению плоскости его этажа; индекс = смещение + 1.
GLOBAL_LIST_EMPTY(fullbright_turf_overlays)

/proc/fullbright_turf_overlay(turf/target)
	var/offset = GET_TURF_PLANE_OFFSET(target)
	var/list/cache = GLOB.fullbright_turf_overlays
	if(length(cache) <= offset)
		cache.len = offset + 1
	var/mutable_appearance/glow = cache[offset + 1]
	if(!glow)
		glow = mutable_appearance('icons/effects/alphacolors.dmi', "white", LIGHTING_LAYER, GET_NEW_PLANE(LIGHTING_PLANE, offset), blend_mode = BLEND_ADD)
		cache[offset + 1] = glow
	return glow

/obj/effect/abstract/marker
	name = "marker"
	icon = 'icons/effects/effects.dmi'
	anchored = TRUE
	icon_state = "wave3"
	layer = RIPPLE_LAYER

/obj/effect/abstract/marker/Initialize(mapload)
	. = ..()
	GLOB.all_abstract_markers += src

/obj/effect/abstract/marker/Destroy()
	GLOB.all_abstract_markers -= src
	. = ..()

/obj/effect/abstract/marker/at
	name = "active turf marker"


/obj/effect/dummy/lighting_obj
	name = "lighting fx obj"
	desc = "Сообщите программисту, если вы видите это."
	icon_state = "nothing"
	// Оверлейный свет: вспышки висят на движущихся мобах, корнер-систему не трогаем
	light_system = OVERLAY_LIGHT
	light_color = "#FFFFFF"
	light_range = MINIMUM_USEFUL_LIGHT_RANGE
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/obj/effect/dummy/lighting_obj/Initialize(mapload, _color, _range, _power, _duration)
	. = ..()
	set_light_color(_color ? _color : light_color)
	set_light_range(isnull(_range) ? light_range : _range)
	set_light_power(isnull(_power) ? light_power : _power)
	if(_duration)
		QDEL_IN(src, _duration)

/obj/effect/dummy/lighting_obj/moblight
	name = "mob lighting fx"

/obj/effect/dummy/lighting_obj/moblight/Initialize(mapload, _color, _range, _power, _duration)
	. = ..()
	if(!ismob(loc))
		return INITIALIZE_HINT_QDEL

// Карты используют путь без /fluff/, поэтому псевдоним ведёт на настоящий тип.
/obj/structure/broken_flooring
	parent_type = /obj/structure/fluff/broken_flooring

MAPPING_DIRECTIONAL_HELPERS(/obj/structure/broken_flooring/corner, 0)
MAPPING_DIRECTIONAL_HELPERS(/obj/structure/broken_flooring/corner/always_floorplane, 0)
MAPPING_DIRECTIONAL_HELPERS(/obj/structure/broken_flooring/pile, 0)
MAPPING_DIRECTIONAL_HELPERS(/obj/structure/broken_flooring/side, 0)
MAPPING_DIRECTIONAL_HELPERS(/obj/structure/broken_flooring/singular, 0)
MAPPING_DIRECTIONAL_HELPERS(/obj/structure/broken_flooring/singular/always_floorplane, 0)

