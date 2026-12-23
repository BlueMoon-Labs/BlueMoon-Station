// Buffs
/obj/item/crowbar/red
	desc = "Лом кроваво-красной окраски. Он выглядит довольно прочным и имеет более острые края, чем обычный лом."
	toolspeed = 0.9

//////////////////////////////////////////////

// Перенос с оффов ТГ (Скайратов) Т2 инструментов для учёных от nopeingeneer и доделано мною.
/obj/item/crowbar/power/science
	name = "hybrid cutters"
	desc = "Этот инструмент похож на гидравлические спасательные ножницы и сочетает в себе функции лома и кусачек, но лишён гидравлического привода, необходимого для взлома дверей."
	icon = 'modular_bluemoon/phenyamomota/icon/obj/tools.dmi'
	icon_state = "jaws_sci_pry"
	item_state = "jaws_sci"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/equipment/tools_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/equipment/tools_righthand.dmi'
	toolspeed = 0.5
	can_force_powered = FALSE

/obj/item/crowbar/power/science/attack_self(mob/user)
	playsound(get_turf(user), 'sound/items/change_jaws.ogg', 50, 1)
	var/obj/item/wirecutters/power/science/cutjaws = new /obj/item/wirecutters/power/science(drop_location())
	cutjaws.name = name
	to_chat(user, "<span class='notice'>You attach the cutting jaws to [src].</span>")
	qdel(src)
	user.put_in_active_hand(cutjaws)

//////////////////////////////////////////////
