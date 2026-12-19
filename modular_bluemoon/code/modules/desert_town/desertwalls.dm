/turf/closed/wall/mineral/rogue/sandstone
	name = "sandstone wall"
	desc = "A wall of smooth, unyielding sandstone."
	icon = 'modular_bluemoon/icons/obj/desert_town/sandstone.dmi'
	icon_state = "sand-stone"
	smooth = SMOOTH_MORE
	baseturfs = /turf/open/floor/rogue/citybrick
	sheet_type = /obj/item/stack/sheet/mineral/sandstone
	hardness = 3

/turf/closed/wall/mineral/rogue/sandbrick
	name = "sandbrick wall"
	desc = "A wall of smooth, unyielding bricks."
	icon = 'modular_bluemoon/icons/obj/desert_town/sandbrick_wall.dmi'
	icon_state = "sandbrick"
	smooth = SMOOTH_MORE
	baseturfs = /turf/open/floor/rogue/darkpath
	sheet_type = /obj/item/stack/sheet/mineral/sandstone
	hardness = 3

/turf/closed/mineral/rogue/sandstone
	name = "sandstone"
	desc = "Dusty, sand-blasted rock."
	icon = 'modular_bluemoon/icons/obj/desert_town/rock.dmi'
	icon_state = "wallformed"
	smooth = SMOOTH_TRUE
	smooth_icon = 'modular_bluemoon/icons/obj/desert_town/rock.dmi'
	canSmoothWith = list(/turf/closed/mineral/rogue/sandstone)
	turf_type = /turf/open/floor/rogue/naturalstone/sandstone
	baseturfs = /turf/open/floor/rogue/naturalstone/sandstone

/turf/closed/mineral/rogue/sandstone/Initialize(mapload)
	. = ..()
	// The default mineral sprite is oversized; the imported rock uses 32x32 tiles.
	transform = null

/turf/closed/mineral/rogue/bedrock
	parent_type = /turf/closed/indestructible/rock
	name = "sandstone"

/turf/closed/mineral/rogue/bedrock/sandstone
	icon = 'modular_bluemoon/icons/obj/desert_town/rock.dmi'
	icon_state = "bedrock"

/turf/closed/mineral/rogue/bedrock/sandbrick
	icon = 'modular_bluemoon/icons/obj/desert_town/sandstone.dmi'
	icon_state = "sand-stone"
