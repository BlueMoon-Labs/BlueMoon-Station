/obj/structure/table/templestoneslab
	name = "stone slab"
	desc = ""
	icon = 'modular_bluemoon/icons/obj/desert_town/temple_objects.dmi'
	icon_state = "slab_1"
	max_integrity = 400
	smooth = SMOOTH_FALSE

/obj/structure/table/templestoneslab/slab2
	icon_state = "slab_2"

/obj/structure/table/templestoneslab/slab3
	icon_state = "slab_3"

/obj/structure/table/templestoneslab/slab4
	icon_state = "slab_4"

/obj/structure/table/templestoneslab/slab5
	icon_state = "slab_5"

/obj/structure/fluff/templedebris
	name = "temple debris"
	desc = "The destroyed remains of some old stone object."
	icon = 'modular_bluemoon/icons/obj/desert_town/temple_objects.dmi'
	icon_state = "debris_1"

/obj/structure/fluff/templedebris/pillar
	name = "ruined pillar"
	desc = "The destroyed remains of a pillar."
	icon_state = "pillar_1"

/obj/structure/fluff/templedebris/pillar2
	name = "ruined pillar"
	desc = "The destroyed remains of a pillar."
	icon_state = "pillar_2"

/obj/structure/fluff/templedebris/pillar3
	name = "ruined pillar"
	desc = "The destroyed remains of a pillar."
	icon_state = "pillar_3"

/obj/structure/fluff/templedebris/pillar4
	name = "ruined pillar"
	desc = "The destroyed remains of a pillar."
	icon_state = "pillar_4"

/obj/structure/fluff/templedebris/debris
	name = "ruined pillar"
	desc = "The destroyed remains of a pillar."
	icon_state = "debris_1"

/obj/structure/fluff/templedebris/debris2
	name = "ruined pillar"
	desc = "The destroyed remains of a pillar."
	icon_state = "debris_2"

/obj/structure/fluff/templedebris/debris3
	name = "rocky debris"
	desc = "The destroyed remains of some old stone object."
	icon_state = "debris_3"

/obj/structure/fluff/templedebris/debris4
	name = "rocky debris"
	desc = "The destroyed remains of some old stone object."
	icon_state = "debris_4"

/obj/structure/fluff/templedebris/debris5
	name = "rocky debris"
	desc = "The destroyed remains of some old stone object."
	icon_state = "debris_5"

/obj/structure/fluff/templedebris/ruinedslab
	name = "cracked slab"
	desc = "A stone slab now ruined and broken."
	icon_state = "slab_6"

/obj/structure/fluff/templedebris/ruinedslab2
	name = "cracked slab"
	desc = "A stone slab now ruined and broken."
	icon_state = "slab_7"

/obj/structure/fluff/templedebris/bricks
	name = "pile of bricks"
	desc = "A pile of old stone bricks."
	icon_state = "smallbricks_1"

/obj/structure/fluff/templedebris/bricks2
	name = "pile of bricks"
	desc = "A pile of old stone bricks."
	icon_state = "smallbricks_2"

/obj/structure/fluff/templedebris/bricks3
	name = "pile of bricks"
	desc = "A pile of old stone bricks."
	icon_state = "smallbricks_3"

/obj/structure/flora/roguegrass/bush/desert
	name = "saigahorn"
	desc = ""
	icon = 'modular_bluemoon/icons/obj/desert_town/flora.dmi'
	icon_state = "saigahorn1"

/obj/structure/flora/roguegrass/bush/desert/Initialize(mapload)
	. = ..()
	icon_state = "saigahorn[rand(1, 3)]"

/obj/structure/flora/roguegrass/bush/desertshrub
	name = "treelet"
	desc = "A rounded bush-like tree or perhaps tree-like bush native to Zybantium."
	icon = 'modular_bluemoon/icons/obj/desert_town/flora.dmi'
	icon_state = "bushshrub1"
	max_integrity = 100

/obj/structure/flora/roguegrass/bush/desertshrub/Initialize(mapload)
	. = ..()
	icon_state = "bushshrub[rand(1, 2)]"

/obj/structure/stairs/desert
	name = "sand stairs"
	icon = 'modular_bluemoon/icons/obj/desert_town/sandstairs.dmi'
	icon_state = "sandstairs"
	max_integrity = 600

/obj/structure/stairs/desert/update_icon_state()
	// The imported sprite has one state for both ends of the stairs.
	icon_state = "sandstairs"

/obj/structure/flora/roguegrass/desertgrass
	name = "desert grass"
	desc = "Dry grass struggling to survive in the arid climate."
	icon = 'modular_bluemoon/icons/obj/desert_town/flora.dmi'
	icon_state = "desertgrass1"

/obj/structure/flora/roguegrass/desertgrass/Initialize(mapload)
	. = ..()
	icon_state = "desertgrass[rand(1, 5)]"
