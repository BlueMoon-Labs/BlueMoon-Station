//Added by Jack Rost
/obj/item/trash
	icon = 'icons/obj/janitor.dmi'
	lefthand_file = 'icons/mob/inhands/misc/food_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/food_righthand.dmi'
	desc = "Это мусор."
	w_class = WEIGHT_CLASS_TINY
	resistance_flags = FLAMMABLE

/obj/item/trash/Initialize(mapload)
	. = ..()
	AddElement(/datum/element/trash)
	if(isturf(loc))
		become_cleanbot_targetable()

/obj/item/trash/Destroy()
	lose_cleanbot_targetable()
	return ..()

/obj/item/trash/Moved(atom/old_loc, movement_dir, forced)
	. = ..()
	if(isturf(loc))
		become_cleanbot_targetable()
	else
		lose_cleanbot_targetable()

/obj/item/trash/raisins
	name = "\improper 4no raisins"
	icon = 'modular_bluemoon/icons/obj/janitor.dmi'
	icon_state= "4no_raisins"

/obj/item/trash/candy
	name = "candy"
	icon = 'modular_bluemoon/icons/obj/janitor.dmi'
	icon_state= "candy"

/obj/item/trash/cheesie
	name = "cheesie honkers"
	icon = 'modular_bluemoon/icons/obj/janitor.dmi'
	icon_state = "cheesie_honkers"

/obj/item/trash/chips
	name = "chips"
	icon = 'modular_bluemoon/icons/obj/janitor.dmi'
	icon_state = "chips"

/obj/item/trash/popcorn
	name = "popcorn"
	icon = 'modular_bluemoon/icons/obj/janitor.dmi'
	icon_state = "popcorn"

/obj/item/trash/sosjerky
	name = "\improper Scaredy's Private Reserve Beef Jerky"
	icon = 'modular_bluemoon/icons/obj/janitor.dmi'
	icon_state = "sosjerky"

/obj/item/trash/syndi_cakes
	name = "syndi-cakes"
	icon = 'modular_bluemoon/icons/obj/janitor.dmi'
	icon_state = "syndi_cakes"

/obj/item/trash/energybar
	name = "energybar wrapper"
	icon_state = "energybar"

/obj/item/trash/waffles
	name = "waffles tray"
	icon_state = "waffles"

/obj/item/trash/plate
	name = "plate"
	icon_state = "plate"
	resistance_flags = NONE

/obj/item/trash/plate/alt
	desc = "На дне ещё осталось немного соуса. К сожалению, это всё равно просто мусор..."
	icon_state = "plate1"

/obj/item/trash/pistachios
	name = "pistachios pack"
	icon = 'modular_bluemoon/icons/obj/janitor.dmi'
	icon_state = "pistachios_pack"

/obj/item/trash/semki
	name = "semki pack"
	icon = 'modular_bluemoon/icons/obj/janitor.dmi'
	icon_state = "semki_pack"

/obj/item/trash/tray
	name = "tray"
	icon_state = "tray"
	resistance_flags = NONE

/obj/item/trash/candle
	name = "candle"
	icon = 'icons/obj/candle.dmi'
	icon_state = "candle4"

/obj/item/trash/can
	name = "crushed can"
	icon_state = "cola"
	resistance_flags = NONE
	grind_results = list(/datum/reagent/aluminium = 10)

/obj/item/trash/boritos
	name = "boritos bag"
	icon_state = "boritos"
	grind_results = list(/datum/reagent/aluminium = 1) //from the mylar bag

/obj/item/trash/brancereal
	name = "cereal box"
	icon = 'modular_bluemoon/icons/obj/janitor.dmi'
	icon_state = "brancereal"
