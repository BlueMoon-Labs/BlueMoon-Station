//This file is for crafting using a lens!

/obj/item/glasswork/glass_base/lens
	name = "optical lens"
	desc = "Стеклянная линза. Сама по себе бесполезна, но пригодится при изготовлении чего-нибудь, требующего фокусировки."
	icon = 'icons/obj/glass_ware.dmi'
	icon_state = "glass_optics"

//Laser pointers - 2600
/obj/item/glasswork/glass_base/laserpointer_shell
	name = "laser pointer assembly"
	desc = "Пустой корпус лазерной указки. Не хватает конденсатора."
	icon_state = "laser_case"
	icon = 'icons/obj/glass_ware.dmi'
	next_step = /obj/item/glasswork/glass_base/laserpointer_shell_1

/obj/item/glasswork/glass_base/laserpointer_shell/attackby(obj/item/I, mob/user, params)
	..()
	if(istype(I, /obj/item/stock_parts/capacitor))
		new next_step(user.loc)
		qdel(src)
		qdel(I)

/obj/item/glasswork/glass_base/laserpointer_shell_1
	name = "powered laser pointer assembly"
	desc = "Корпус лазерной указки с конденсатором внутри. У него отсутствует линза."
	icon_state = "laser_wire"
	icon_state = "laser_case"
	next_step = /obj/item/glasswork/glass_base/laserpointer_shell_2

/obj/item/glasswork/glass_base/laserpointer_shell_1/attackby(obj/item/I, mob/user, params)
	..()
	if(istype(I, /obj/item/glasswork/glass_base/lens))
		new next_step(user.loc)
		qdel(src)
		qdel(I)

/obj/item/glasswork/glass_base/laserpointer_shell_2
	name = "near-complete laser pointer assembly"
	desc = "Корпус лазерной указки с конденсатором и линзой внутри. Осталось закрепить всё винтами."
	icon_state = "laser_wire"
	icon_state = "laser_case"
	next_step = /obj/item/laser_pointer/blue/handmade

/obj/item/glasswork/glass_base/laserpointer_shell_2/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_SCREWDRIVER)
		if(do_after(user,260, target = src))
			new next_step(user.loc)
			qdel(src)

//NERD SHIT - 5000

/obj/item/glasswork/glass_base/glasses_frame
	name = "glasses frame"
	desc = "Пара очков без линз. Хотя, возможно, вы могли бы добавить их сами."
	icon = 'icons/obj/glass_ware.dmi'
	icon_state = "frames"
	next_step = /obj/item/glasswork/glass_base/glasses_frame_1

/obj/item/glasswork/glass_base/glasses_frame/attackby(obj/item/I, mob/user, params)
	..()
	if(istype(I, /obj/item/glasswork/glass_base/lens))
		if(do_after(user,60, target = src))
			new next_step(user.loc)
			qdel(src)
			qdel(I)

/obj/item/glasswork/glass_base/glasses_frame_1
	name = "glasses frame"
	desc = "Небрежно собранные очки с одной линзой. Впрочем, вторую вы наверняка сможете вставить самостоятельно."
	icon = 'icons/obj/glass_ware.dmi'
	icon_state = "frames_1"
	next_step = /obj/item/glasswork/glass_base/glasses_frame_2

/obj/item/glasswork/glass_base/glasses_frame_1/attackby(obj/item/I, mob/user, params)
	..()
	if(istype(I, /obj/item/glasswork/glass_base/lens))
		if(do_after(user,60, target = src))
			new next_step(user.loc)
			qdel(src)
			qdel(I)

/obj/item/glasswork/glass_base/glasses_frame_2
	name = "glasses frame"
	desc = "Наспех собранные, ещё не подогнанные очки с двумя целыми линзами. Подгоните их отвёрткой."
	icon = 'icons/obj/glass_ware.dmi'
	icon_state = "frames_2"
	next_step = /obj/item/glasswork/glasses

/obj/item/glasswork/glass_base/glasses_frame_2/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_SCREWDRIVER)
		if(do_after(user,180, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glasses
	name = "handmade glasses"
	desc = "Плохо собранные очки, явно изготовленные кем-то без малейшего опыта. Заляпанные, уродливые и даже не подходят вам по размеру. Впрочем, возможно, за них что-нибудь дадут."
	icon = 'icons/obj/glass_ware.dmi'
	icon_state = "frames_2"
