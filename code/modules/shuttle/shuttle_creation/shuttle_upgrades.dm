/obj/item/shuttle_route_optimisation
	name = "Route Optimisation Upgrade"
	desc = "Устанавливается в консоль управления самодельным шаттлом для расчёта более эффективных маршрутов."
	icon = 'icons/obj/module.dmi'
	icon_state = "shuttledisk"
	force = 0
	throwforce = 0
	throw_speed = 1
	throw_range = 7
	density = FALSE
	anchored = FALSE
	item_flags = NOBLUDGEON
	var/upgrade_amount = 0.8

/obj/item/shuttle_route_optimisation/hyperlane
	name = "Bluespace Hyperlane Calculator"
	desc = "Устанавливается в консоль управления самодельным шаттлом для движения по блюспейс-гиперлиниям, повышая его эффективность."
	icon_state = "shuttledisk_better"
	upgrade_amount = 0.6

/obj/item/shuttle_route_optimisation/void
	name = "Voidspace Route Calculator"
	desc = "Устанавливается в консоль управления самодельным шаттлом для переходов через пустотное пространство, делая перелёты почти мгновенными."
	icon_state = "shuttledisk_void"
	upgrade_amount = 0.2

/obj/item/shuttle_route_optimisation/attack_obj(obj/O, mob/living/user)
	. = ..()
	if(!istype(O, /obj/machinery/computer))
		return
	if(!istype(O, /obj/machinery/computer/custom_shuttle))
		to_chat(user, "<span class='warning'>This upgrade only works on a custom shuttle flight console.</span>")
		return
	if (!user.transferItemToLoc(src, get_turf(O)))
		return
	var/obj/machinery/computer/custom_shuttle/link_comp = O
	link_comp.distance_multiplier = clamp(link_comp.distance_multiplier, 0, upgrade_amount)
	playsound(src, 'sound/machines/terminal_insert_disc.ogg', 50, 0)
	to_chat(usr, "<span class='notice'>You insert the disk into the flight computer, allowing for routes to be [upgrade_amount]x the original distance.</span>")
