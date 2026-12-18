/obj/machinery/dryer
	name = "hand dryer"
	desc = "The Breath Of Lizards-3000, an experimental dryer."
	icon = 'modular_bluemoon/icons/bitrunning/dryer.dmi'
	icon_state = "dryer"
	density = FALSE
	anchored = TRUE
	var/busy = FALSE

/obj/machinery/dryer/attack_hand(mob/user)
	if(iscyborg(user) || isAI(user))
		return
	if(!can_interact(user))
		return
	if(busy)
		to_chat(user, span_warning("Someone's already drying here."))
		return
	to_chat(user, span_notice("You start drying your hands."))
	playsound(src, 'modular_bluemoon/sound/bitrunning/drying.ogg', 50)
	add_fingerprint(user)
	busy = TRUE
	if(do_after(user, 4 SECONDS, src))
		busy = FALSE
		user.visible_message("[user] dried their hands using \the [src].")
	else
		busy = FALSE

// Грибы Ancient Milsim: в референсе это отдельные пути, в базе —
// существующие lavaland-грибы, поэтому даём совместимые подтипы.
/obj/structure/flora/mushroom
	parent_type = /obj/structure/flora/ash/leaf_shroom
	name = "mushrooms"
	desc = "A cluster of small mushrooms."

/obj/structure/flora/mushroom/blue
	parent_type = /obj/structure/flora/ash/cap_shroom
	name = "blue mushrooms"
	color = "#7fb8ff"

/obj/structure/flora/mushroom/green
	parent_type = /obj/structure/flora/ash/stem_shroom
	name = "green mushrooms"
	color = "#8bd17c"

/obj/structure/flora/tree/mushroom/blue/reverse
	parent_type = /obj/structure/flora/tree/mushroom
	name = "blue giant mushroom"
	color = "#7fb8ff"

/obj/structure/flora/tree/mushroom/green
	parent_type = /obj/structure/flora/tree/mushroom
	name = "green giant mushroom"
	color = "#8bd17c"

/obj/structure/flora/tree/stump
	parent_type = /obj/structure/flora/stump

/obj/structure/flora/tree/jungle/style_random
	parent_type = /obj/structure/flora/tree/jungle

/obj/structure/flora/tree/jungle/small/style_random
	parent_type = /obj/structure/flora/tree/jungle/small

/obj/structure/flora/bush/flowers_br/style_random
	parent_type = /obj/structure/flora/ausbushes/brflowers

/obj/structure/flora/bush/ferny/style_random
	parent_type = /obj/structure/flora/ausbushes/fernybush
