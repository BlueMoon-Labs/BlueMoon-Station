/obj/item/pipe_painter
	name = "pipe painter"
	icon = 'icons/obj/bureaucracy.dmi'
	icon_state = "labeler1"
	item_state = "flight"
	item_flags = NOBLUDGEON
	var/paint_color = "grey"

	custom_materials = list(/datum/material/iron=5000, /datum/material/glass=2000)

/obj/item/pipe_painter/afterattack(atom/A, mob/user, proximity_flag)
	. = ..()
	//Make sure we only paint adjacent items
	if(!proximity_flag)
		return

	if(!istype(A, /obj/machinery/atmospherics/pipe))
		return

	var/obj/machinery/atmospherics/pipe/P = A
	if(!P.paintable)
		to_chat(user, "<span class='warning'>\The [P] has no paint to speak of - it joins any colour as it is.</span>")
		return
	if(P.paint(GLOB.pipe_paint_colors[paint_color]))
		playsound(src, 'sound/machines/click.ogg', 50, 1)
		user.visible_message("<span class='notice'>[user] paints \the [P] [paint_color].</span>","<span class='notice'>You paint \the [P] [paint_color].</span>")

/obj/item/pipe_painter/attack_self(mob/user)
	var/new_color = tgui_input_list(usr, "Какой цвет вы хотите использовать?", "Покраска труб", GLOB.pipe_paint_colors)
	if(isnull(new_color) || QDELETED(src))
		return
	paint_color = new_color

/obj/item/pipe_painter/examine(mob/user)
	. = ..()
	. += "<span class='notice'>It is set to [paint_color].</span>"
