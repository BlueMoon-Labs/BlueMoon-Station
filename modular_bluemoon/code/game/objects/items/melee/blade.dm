/obj/item/melee/rabbit_blade
	name = "high-frequency combat blade"
	desc = "Высокочастотный боевой клинок, созданный для борьбы с аномалиями и другими угрозами в корпорации «Лоботомия» и на ее окраинах."
	icon_state = "rabbitblade"
	icon = 'modular_bluemoon/icons/obj/items_and_weapons.dmi'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/weapons_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/weapons_righthand.dmi'
	force = 35
	throwforce = 24
	hitsound = 'sound/weapons/bladeslice.ogg'
	attack_verb_continuous = list("stabs", "slices")
	attack_verb_simple = list("stab", "slice")

/obj/item/melee/rabbit_blade/command
	name = "R-corp command sabre"
	desc = "Более прочный клинок для наземного командира."
	icon_state = "rcorp_sabre"
	force = 50
