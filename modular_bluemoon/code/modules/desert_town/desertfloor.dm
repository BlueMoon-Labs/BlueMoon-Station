// В desertfloor.dmi и temple.dmi нет спрайтов повреждения. Сохраняем текущий
// вариант покрытия, но оставляем родителю установку флагов broken/burnt.
/turf/open/floor/rogue/break_tile()
	var/previous_icon_state = icon_state
	. = ..()
	icon_state = previous_icon_state

/turf/open/floor/rogue/burn_tile()
	var/previous_icon_state = icon_state
	. = ..()
	icon_state = previous_icon_state

/turf/open/floor/rogue/dunes
	name = "sand"
	desc = "It's coarse and rough, and it gets everywhere."
	icon = 'modular_bluemoon/icons/obj/desert_town/desertfloor.dmi'
	icon_state = "dune1"
	footstep = FOOTSTEP_SAND
	barefootstep = FOOTSTEP_SAND
	clawfootstep = FOOTSTEP_SAND

/turf/open/floor/rogue/dunes/Initialize(mapload)
	. = ..()
	dir = pick(GLOB.cardinals)
	icon_state = "dune[rand(1, 16)]"

/turf/open/floor/rogue/sandbrick
	name = "sandbrick floor"
	icon = 'modular_bluemoon/icons/obj/desert_town/desertfloor.dmi'
	icon_state = "sand-brick1"

/turf/open/floor/rogue/sandbrick/Initialize(mapload)
	. = ..()
	dir = pick(GLOB.cardinals)
	icon_state = "sand-brick[rand(1, 4)]"

/turf/open/floor/rogue/citybrick
	name = "city brick floor"
	icon = 'modular_bluemoon/icons/obj/desert_town/desertfloor.dmi'
	icon_state = "city-brick1"

/turf/open/floor/rogue/citybrick/Initialize(mapload)
	. = ..()
	dir = pick(GLOB.cardinals)

/turf/open/floor/rogue/citybrick/citybrick1
	icon_state = "city-brick1-1"

/turf/open/floor/rogue/citybrick/citybrick1/Initialize(mapload)
	. = ..()
	icon_state = "city-brick1-[rand(1, 4)]"

/turf/open/floor/rogue/citybrick/citybrick2
	icon_state = "city-brick2-1"

/turf/open/floor/rogue/citybrick/citybrick2/Initialize(mapload)
	. = ..()
	icon_state = "city-brick2-[rand(1, 5)]"

/turf/open/floor/rogue/citybrick/citybrick3
	icon_state = "city-brick3-1"

/turf/open/floor/rogue/citybrick/citybrick4
	icon_state = "city-brick4-1"

/turf/open/floor/rogue/citybrick/citybrick4/Initialize(mapload)
	. = ..()
	icon_state = "city-brick4-[rand(1, 2)]"

/turf/open/floor/rogue/citybrick/citybrick5
	icon_state = "city-brick5-1"

/turf/open/floor/rogue/citybrick/citybrick5/Initialize(mapload)
	. = ..()
	icon_state = "city-brick5-[rand(1, 2)]"

/turf/open/floor/rogue/citybrick/citybrick6
	icon_state = "city-brick6-1"

/turf/open/floor/rogue/citybrick/citybrick6/Initialize(mapload)
	. = ..()
	icon_state = "city-brick6-[rand(1, 2)]"

/turf/open/floor/rogue/lightpath
	name = "light sandy path"
	icon = 'modular_bluemoon/icons/obj/desert_town/desertfloor.dmi'
	icon_state = "light-path1"
	footstep = FOOTSTEP_SAND

/turf/open/floor/rogue/lightpath/Initialize(mapload)
	. = ..()
	dir = pick(GLOB.cardinals)
	icon_state = "light-path[rand(1, 8)]"

/turf/open/floor/rogue/darkpath
	name = "dark sandy path"
	icon = 'modular_bluemoon/icons/obj/desert_town/desertfloor.dmi'
	icon_state = "dark-path1"
	footstep = FOOTSTEP_SAND

/turf/open/floor/rogue/darkpath/Initialize(mapload)
	. = ..()
	dir = pick(GLOB.cardinals)
	icon_state = "dark-path[rand(1, 8)]"

/obj/effect/decal/desertgrassedge
	name = ""
	desc = ""
	icon = 'modular_bluemoon/icons/obj/desert_town/desertfloor.dmi'
	icon_state = "desertgrassedge"
	mouse_opacity = MOUSE_OPACITY_TRANSPARENT

/turf/open/floor/rogue/desert_grass
	name = "desert grass"
	desc = "Grass, barely."
	icon = 'modular_bluemoon/icons/obj/desert_town/desertfloor.dmi'
	icon_state = "desertgrass"
	layer = MID_TURF_LAYER
	footstep = FOOTSTEP_GRASS

/turf/open/floor/rogue/desert_grass/Initialize(mapload)
	. = ..()
	dir = pick(GLOB.cardinals)

/turf/open/floor/rogue/desert_grass/nospawn

/turf/open/floor/rogue/dirt/desert
	name = "desert dirt"
	icon = 'modular_bluemoon/icons/obj/desert_town/desertfloor.dmi'
	icon_state = "dirt"

/turf/open/floor/rogue/dirt/desert/nospawn

/turf/open/floor/rogue/dirt/road/desert
	name = "desert road"
	icon = 'modular_bluemoon/icons/obj/desert_town/desertfloor.dmi'
	icon_state = "road"

/turf/open/floor/rogue/grass/desert
	name = "grass"
	icon = 'modular_bluemoon/icons/obj/desert_town/desertfloor.dmi'
	icon_state = "grass"
	footstep = FOOTSTEP_GRASS

/turf/open/floor/rogue/deserttile
	name = "desert tile"
	icon = 'modular_bluemoon/icons/obj/desert_town/desertfloor.dmi'
	icon_state = "tiledrab"

/turf/open/floor/rogue/naturalstone/sandstone
	parent_type = /turf/open/floor/plating
	name = "rough sandstone ground"
	desc = "Rough sandstone that's been exposed to the air either through erosion or the swing of a pickaxe. Dust wisps through the cracks."
	icon = 'modular_bluemoon/icons/obj/desert_town/desertfloor.dmi'
	icon_state = "digstone"
	base_icon_state = "digstone"

// Этот тип наследуется непосредственно от plating, а не от rogue.
/turf/open/floor/rogue/naturalstone/sandstone/break_tile()
	var/previous_icon_state = icon_state
	. = ..()
	icon_state = previous_icon_state

/turf/open/floor/rogue/naturalstone/sandstone/burn_tile()
	var/previous_icon_state = icon_state
	. = ..()
	icon_state = previous_icon_state

/turf/open/floor/rogue/deserttempletile
	name = "temple floor"
	icon = 'modular_bluemoon/icons/obj/desert_town/temple.dmi'
	icon_state = "temple_floor"

/turf/open/floor/rogue/deserttempletile/stair
	icon_state = "temple_stairs"

/turf/open/floor/rogue/deserttempletile/stairinside
	icon_state = "temple_stairs_inner"

/turf/open/floor/rogue/deserttempletile/stairoutside
	icon_state = "temple_stairs_outer"

/turf/open/floor/rogue/deserttempletile/stairend
	icon_state = "temple_stairs_end"

/turf/open/floor/rogue/deserttempletile/stairendflipped
	icon_state = "temple_stairs_end_flipped"

/turf/open/floor/rogue/deserttempletile/border
	icon_state = "temple_border"

/obj/effect/decal/deserttemplehole
	icon = 'modular_bluemoon/icons/obj/desert_town/temple.dmi'
	icon_state = "temp_floor_hole"
	anchored = TRUE

/obj/effect/decal/deserttempleedge
	icon = 'modular_bluemoon/icons/obj/desert_town/temple.dmi'
	icon_state = "temp_floor_edge"
	anchored = TRUE
