/**
  * # Ninja Hood
  *
  * Space ninja's hood.  Provides armor and blocks AI tracking.
  *
  * A hood that only exists as a part of space ninja's starting kit.  Provides armor equal of space ninja's suit and disallows an AI to track the wearer.
  *
  */
/obj/item/clothing/head/helmet/space/space_ninja
	desc = "То, что может показаться простой черной одеждой, на самом деле представляет собой сложнейший шлем из наноплетения. Стандартное снаряжение ниндзя."
	name = "ninja hood"
	icon_state = "s-ninja"
	item_state = "s-ninja_mask"
	armor_type = /datum/armor/ninja_gear
	resistance_flags = LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	blockTracking = TRUE//Roughly the only unique thing about this helmet.
	flags_inv = HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDEFACIALHAIR
	flags_cover = HEADCOVERSEYES // Рот закрывает маска, а не капюшон.

/obj/item/clothing/head/helmet/space/space_ninja/dropped(mob/user)
	. = ..()
	REMOVE_TRAIT(src, TRAIT_NODROP, NINJA_SUIT_TRAIT)
