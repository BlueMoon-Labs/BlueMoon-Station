/*	Balls, Bones, and Bountiful Fun
//
//	Includes:-
//		1) Fluff Content, lines 12 - 131
//
//			1) Tennis balls, lines 39 - 99
//			2) Chew bones, lines 101 - 138
//			3) Frisbee, lines 140 - 166
*/

/obj/item/toy/fluff
	name = "Fluff Item"
	desc = "Вы не должны этого видеть."
	icon = 'icons/obj/barkbox_fluff.dmi'
	icon_state = "poly_tennis"
	item_state = "poly_tennis"
	lefthand_file = 'icons/mob/inhands/fluff_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/fluff_righthand.dmi'
	mob_overlay_icon = 'icons/mob/mouthfluff.dmi'
	slot_flags = ITEM_SLOT_HEAD | ITEM_SLOT_MASK | ITEM_SLOT_NECK | ITEM_SLOT_EARS | ITEM_SLOT_WRISTS
	var/poly_states = 0
	var/poly_colors = list()

/obj/item/toy/fluff/alt_pre_attack(atom/A, mob/living/user, params)	//checks if it can do right click memes
	altafterattack(A, user, TRUE, params)
	return TRUE

/obj/item/toy/fluff/altafterattack(atom/target, mob/living/carbon/user, proximity_flag, click_parameters)	//does right click memes
	if(istype(user))
		user.visible_message("<span class='notice'>[user] waggles [src] at [target].</span>", "<span class='notice'>You waggle [src] at [target].</span>")
	return TRUE

/obj/item/toy/fluff/ComponentInitialize()
	. = ..()
	if(!poly_states)
		return
	AddElement(/datum/element/polychromic, poly_colors, poly_states, _flags = POLYCHROMIC_ACTION)

/obj/item/toy/fluff/tennis_poly
	name = "polychromic tennis ball"
	desc = "Полихромный теннисный мяч. На полуоторванной бирке написано: ПРЕДУПРЕЖДЕНИЕ! Разумеется, это ничего не значит. Верно?"
	throw_range = 14
	w_class = WEIGHT_CLASS_SMALL
	poly_states = 2
	poly_colors = list("#CCFF00", "#FFFFFF")

/obj/item/toy/fluff/tennis_poly/equipped(mob/user, slot, initial)
	. = ..()
	if (!(slot & (ITEM_SLOT_MASK | ITEM_SLOT_WRISTS | ITEM_SLOT_EARS | ITEM_SLOT_HEAD | ITEM_SLOT_NECK)))
		return

	ADD_TRAIT(user, TRAIT_TONGUELESS_SPEECH, CLOTHING_TRAIT)
	RegisterSignal(src, COMSIG_MOB_ITEM_DROPPING, PROC_REF(unequipping))

/obj/item/toy/fluff/tennis_poly/proc/unequipping()
	SIGNAL_HANDLER

	UnregisterSignal(src, COMSIG_MOB_ITEM_DROPPING)

	var/mob/living/carbon/human/owner = src.loc

	if (!istype(owner) || (owner.wear_mask != src && owner.wrists != src && owner.ears != src && owner.head != src && owner.wear_neck != src))
		return FALSE

	REMOVE_TRAIT(owner, TRAIT_TONGUELESS_SPEECH, CLOTHING_TRAIT)

/obj/item/toy/fluff/tennis_poly/red
	poly_colors = list("#FF4C00", "#FFFFFF")

/obj/item/toy/fluff/tennis_poly/yellow
	poly_colors = list("#FFCC00", "#FFFFFF")

/obj/item/toy/fluff/tennis_poly/green
	poly_colors = list("#99FF00", "#FFFFFF")

/obj/item/toy/fluff/tennis_poly/cyan
	poly_colors = list("#00FFB2", "#FFFFFF")

/obj/item/toy/fluff/tennis_poly/blue
	poly_colors = list("#007FFF", "#FFFFFF")

/obj/item/toy/fluff/tennis_poly/purple
	poly_colors = list("#CC00FF", "#FFFFFF")

/obj/item/toy/fluff/tennis_poly/tri
	name = "tricolor-polychromic tennis ball"
	desc = "Трехцветный полихромный теннисный мяч. Втройне шокирующий!"
	icon_state = "tripoly_tennis"
	item_state = "tripoly_tennis"
	poly_states = 3
	poly_colors = list("#FFFFFF", "#FFFFFF", "#FFFFFF")

/obj/item/toy/fluff/tennis_poly/tri/squeak
	name = "tricolor-polychromic tennis sphere"
	desc = "Трехцветный полихромный теннисный мяч. Кажется, что этот издает писк при нажатии."
	actions_types = list(/datum/action/item_action/squeeze)

/obj/item/toy/fluff/tennis_poly/tri/squeak/izzy 	//izzyinbox's donator item
	name = "Katlin's Ball"
	desc = "Теннисный мяч, повидавший немало любви, покрытый черно-белыми волосками и слюнями."
	poly_colors = list("#8FED56", "#51cfde", "#FFFFFF")

/obj/item/toy/fluff/tennis_poly/tri/squeak/rainbow
	name = "Pseudo-Euclidean Interdimensional Tennis Sphere"
	desc = "Теннисный мяч из другого плана существования. Действительно классно."
	icon_state = "tennis_rainbow"
	item_state = "tennis_rainbow"
	poly_states = 0
	actions_types = list(/datum/action/item_action/squeeze)

/obj/item/toy/fluff/tennis_poly/tri/squeak/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak)

/obj/item/toy/fluff/tennis_poly/tri/squeak/equipped(mob/user, slot, initial)
	. = ..()
	if (!(slot & (ITEM_SLOT_MASK | ITEM_SLOT_WRISTS | ITEM_SLOT_EARS | ITEM_SLOT_HEAD | ITEM_SLOT_NECK)))
		return

	do_squeak(user)
	RegisterSignal(user, COMSIG_MOB_SAY, PROC_REF(do_squeak))

/obj/item/toy/fluff/tennis_poly/tri/squeak/proc/do_squeak(mob/user)
	var/datum/component/squeak/squeaker = GetComponent(/datum/component/squeak)
	user.vocal_bark = sound(pickweight(squeaker.default_squeak_sounds))
	user.vocal_volume = squeaker.volume

/obj/item/toy/fluff/tennis_poly/tri/squeak/unequipping()
	. = ..()

	var/mob/living/carbon/human/owner = src.loc

	if (!istype(owner) || (owner.wear_mask != src && owner.wrists != src && owner.ears != src && owner.head != src && owner.wear_neck != src))
		return FALSE

	var/datum/bark/B = GLOB.bark_list[owner.vocal_bark_id]
	owner.vocal_bark = sound(initial(B.soundpath))
	owner.vocal_volume = initial(owner.vocal_volume)
	UnregisterSignal(owner, COMSIG_MOB_SAY)

/obj/item/toy/fluff/bone_poly
	name = "polychromic bone"
	desc = "Полихромная жевательная кость. Нет ничего лучше хорошей кости, которую можно жевать."
	icon_state = "poly_bone"
	item_state = "poly_bone"
	throw_range = 7
	w_class = WEIGHT_CLASS_SMALL
	poly_states = 1
	poly_colors = list("#FFFFFF")

/obj/item/toy/fluff/bone_poly/red
	poly_colors = list("#FF4C00")

/obj/item/toy/fluff/bone_poly/yellow
	poly_colors = list("#FFCC00")

/obj/item/toy/fluff/bone_poly/green
	poly_colors = list("#99FF00")

/obj/item/toy/fluff/bone_poly/cyan
	poly_colors = list("#00FFB2")

/obj/item/toy/fluff/bone_poly/blue
	poly_colors = list("#007FFF")

/obj/item/toy/fluff/bone_poly/purple
	poly_colors = list("#CC00FF")

/obj/item/toy/fluff/bone_poly/squeak
	name = "polychromic bone"
	desc = "Полихромная жевательная кость. При нажатии издает небольшой скрип."

/obj/item/toy/fluff/bone_poly/squeak/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/squeak)

/datum/action/item_action/squeeze
	name = "Squeak!"

/obj/item/toy/fluff/frisbee_poly
	name = "polychromic frisbee"
	desc = "Полихромное фрисби. Предупреждение: Может вызвать шок."
	icon_state = "poly_frisbee"
	item_state = "poly_frisbee"
	throw_range = 14
	w_class = WEIGHT_CLASS_NORMAL
	poly_states = 2
	poly_colors = list("#CCFF00", "#FFFFFF")

/obj/item/toy/fluff/frisbee_poly/red
	poly_colors = list("#FF4C00", "#FFFFFF")

/obj/item/toy/fluff/frisbee_poly/yellow
	poly_colors = list("#FFCC00", "#FFFFFF")

/obj/item/toy/fluff/frisbee_poly/green
	poly_colors = list("#99FF00", "#FFFFFF")

/obj/item/toy/fluff/frisbee_poly/cyan
	poly_colors = list("#00FFB2", "#FFFFFF")

/obj/item/toy/fluff/frisbee_poly/blue
	poly_colors = list("#007FFF", "#FFFFFF")

/obj/item/toy/fluff/frisbee_poly/purple
	poly_colors = list("#CC00FF", "#FFFFFF")
