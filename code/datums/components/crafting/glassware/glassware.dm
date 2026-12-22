//This file is for glass working types of things!

/obj/item/glasswork
	name = "this is a bug!"
	desc = "Ой-ой, программисты натворили чертовски плохо! Свяжитесь с местной кодовой обезьяной и расскажите им об этом!"
	icon = 'icons/obj/glassworks.dmi'
	w_class = WEIGHT_CLASS_SMALL
	force = 1
	throw_speed = 1
	throw_range = 3
	tool_behaviour = null

/obj/item/glasswork/glasskit
	name = "glasswork tools"
	desc = "Набор большинства инструментов, которые вам понадобятся для придания стеклу более сложных форм, придания ему формы и придания ему более совершенных форм."
	icon_state = "glass_tools"
	tool_behaviour = TOOL_GLASS_CUT //Cutting takes 20 ticks

/obj/item/glasswork/blowing_rod
	name = "glassblowing rod"
	desc = "Полый металлический стержень, предназначенный для выдувания стекла."
	icon_state = "blowing_rods_unused"
	tool_behaviour = TOOL_BLOW //Rods take 5 ticks

/obj/item/glasswork/glass_base //Welding takes 30 ticks
	name = "glass fodder sheet"
	desc = "Лист стекла, отложенный для обработки стекла."
	icon_state = "glass_base"
	var/next_step = null
	var/rod = /obj/item/glasswork/blowing_rod

/obj/item/tea_plate
	name = "tea saucer"
	desc = "Полированная тарелка для чайной чашки. Как причудливо!"
	icon = 'icons/obj/glass_ware.dmi'
	icon_state = "tea_plate"

/obj/item/tea_cup
	name = "tea cup"
	desc = "Стеклянная чашка для чая!"
	icon = 'icons/obj/glass_ware.dmi'
	icon_state = "tea_cup"

//////////////////////Chem Disk/////////////////////
//Two Steps                                       //
//Sells for 300 cr, takes 10 glass shets          //
//Useful for chem spliting                        //
////////////////////////////////////////////////////

/obj/item/glasswork/glass_base/dish
	name = "glass fodder sheet (dish)"
	desc = "Набор стеклянных листов, предназначенных для обработки стекла. Этот вариант идеально подходит для небольшой стеклянной тарелки. Его необходимо разрезать с помощью инструментов для обработки стекла."
	next_step = /obj/item/glasswork/glass_base/dish_part1

/obj/item/glasswork/glass_base/dish/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_GLASS_CUT)
		if(do_after(user,20, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glass_base/dish_part1
	name = "half glass fodder sheet (dish)"
	desc = "Лист стекла, разрезанный пополам. Похоже, его еще нужно сократить."
	icon_state = "glass_base_half"
	next_step = /obj/item/reagent_containers/glass/beaker/glass_dish

/obj/item/glasswork/glass_base/dish_part1/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_GLASS_CUT)
		if(do_after(user,20, target = src))
			new next_step(user.loc)
			qdel(src)

//////////////////////Lens//////////////////////////
//Six Steps                                       //
//Sells for 1600 cr, takes 15 glass shets         //
//Useful for selling and later crafting           //
////////////////////////////////////////////////////

/obj/item/glasswork/glass_base/glass_lens
	name = "glass fodder sheet (lens)"
	desc = "Набор стеклянных листов, предназначенных для обработки стекла. Этот идеально подходит для стеклянной линзы. Его необходимо разрезать с помощью инструментов для обработки стекла."
	next_step = /obj/item/glasswork/glass_base/glass_lens_part1

/obj/item/glasswork/glass_base/glass_lens/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_GLASS_CUT)
		if(do_after(user,20, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glass_base/glass_lens_part1
	name = "half glass fodder sheet (lens)"
	desc = "Разрезанное стекло готово к нагреву чем-то очень горячим."
	icon_state = "glass_base_half"
	next_step = /obj/item/glasswork/glass_base/glass_lens_part2

/obj/item/glasswork/glass_base/glass_lens_part1/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_WELDER)
		if(do_after(user,30, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glass_base/glass_lens_part2
	name = "heated half glass fodder sheet (lens)"
	desc = "Хрустальное стекло, которое уже однажды было нагрето и готово к повторному нагреву."
	icon_state = "glass_base_heat"
	next_step = /obj/item/glasswork/glass_base/glass_lens_part3

/obj/item/glasswork/glass_base/glass_lens_part2/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_WELDER)
		if(do_after(user,30, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glass_base/glass_lens_part3
	name = "heated glass blob (lens)"
	desc = "Разрезанное стекло, нагретое до состояния капли. Его необходимо прикрепить к стеклодувному стержню."
	icon_state = "glass_base_molding"
	next_step = /obj/item/glasswork/glass_base/glass_lens_part4

/obj/item/glasswork/glass_base/glass_lens_part3/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_BLOW)
		if(do_after(user,5, target = src))
			new next_step(user.loc)
			qdel(src)
			qdel(I)

/obj/item/glasswork/glass_base/glass_lens_part4
	name = "glassblowing rod (lens)"
	desc = "Полый металлический стержень, предназначенный для выдувания стекла. На конце есть капля фигурного стекла, которую нужно отрезать с помощью инструментов для обработки стекла."
	icon_state = "blowing_rods_inuse"
	next_step = /obj/item/glasswork/glass_base/glass_lens_part5

/obj/item/glasswork/glass_base/glass_lens_part4/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_GLASS_CUT)
		if(do_after(user,20, target = src))
			new next_step(user.loc)
			new rod(user.loc, 1)
			qdel(src)

/obj/item/glasswork/glass_base/glass_lens_part5
	name = "unpolished glass (lens)"
	desc = "Неполированная стеклянная линза. Его необходимо отполировать сухой тканью."
	icon = 'icons/obj/glass_ware.dmi'
	icon_state = "glass_optics"
	next_step = /obj/item/glasswork/glass_base/glass_lens_part6

/obj/item/glasswork/glass_base/glass_lens_part5/attackby(obj/item/I, mob/user, params)
	..()
	if(istype(I, /obj/item/stack/sheet/cloth))
		if(do_after(user,10, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glass_base/glass_lens_part6
	name = "unrefined glass (lens)"
	desc = "Полированная стеклянная линза. Его необходимо отшлифовать песчаником."
	icon = 'icons/obj/glass_ware.dmi'
	icon_state = "glass_optics"
	next_step = /obj/item/glasswork/glass_base/lens

/obj/item/glasswork/glass_base/glass_lens_part6/attackby(obj/item/I, mob/user, params)
	..()
	if(istype(I, /obj/item/stack/sheet/mineral/sandstone))
		new next_step(user.loc)
		qdel(src)

//////////////////////Spouty Flask//////////////////
//Four Steps                                      //
//Sells for 1200 cr, takes 20 glass shets         //
//Useful for selling and chemical things          //
////////////////////////////////////////////////////

/obj/item/glasswork/glass_base/spouty
	name = "Glass fodder sheet (spout)"
	desc = "Набор стеклянных листов, предназначенных для обработки стекла. Этот вариант идеально подходит для колбы с носиком. Его необходимо разрезать с помощью инструментов для обработки стекла."
	next_step = /obj/item/glasswork/glass_base/spouty_part2

/obj/item/glasswork/glass_base/spouty/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_GLASS_CUT)
		if(do_after(user,20, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glass_base/spouty_part2
	name = "glass fodder sheet (spout)"
	desc = "Разрезанное стекло готово к нагреву чем-то очень горячим."
	icon_state = "glass_base_half"
	next_step = /obj/item/glasswork/glass_base/spouty_part3

/obj/item/glasswork/glass_base/spouty_part2/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_WELDER)
		if(do_after(user,30, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glass_base/spouty_part3
	name = "heated glass blob (spout)"
	desc = "Разрезанное стекло, нагретое до состояния капли. Его необходимо прикрепить к стеклодувному стержню."
	icon_state = "glass_base_molding"
	next_step = /obj/item/glasswork/glass_base/spouty_part4

/obj/item/glasswork/glass_base/spouty_part3/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_BLOW)
		if(do_after(user,5, target = src))
			new next_step(user.loc)
			qdel(src)
			qdel(I)

/obj/item/glasswork/glass_base/spouty_part4
	name = "glassblowing rod (spout)"
	desc = "Полый металлический стержень, предназначенный для выдувания стекла. На конце есть капля фигурного стекла, которую нужно отрезать с помощью инструментов для обработки стекла."
	icon_state = "blowing_rods_inuse"
	next_step = /obj/item/reagent_containers/glass/beaker/flask/spouty

/obj/item/glasswork/glass_base/spouty_part4/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_GLASS_CUT)
		if(do_after(user,20, target = src))
			new next_step(user.loc)
			new rod(user.loc, 1)
			qdel(src)

//////////////////////Small Bulb Flask//////////////
//Two Steps                                       //
//Sells for 600 cr, takes 5 glass shets           //
//Useful for selling and chemical things          //
////////////////////////////////////////////////////

/obj/item/glasswork/glass_base/flask_small
	name = "glass fodder sheet (small flask)"
	desc = "Набор стеклянных листов, предназначенных для обработки стекла. Этот идеально подходит для небольшой колбы. Его нужно нагреть чем-нибудь очень горячим."
	next_step = /obj/item/glasswork/glass_base/flask_small_part1

/obj/item/glasswork/glass_base/flask_small/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_WELDER)
		if(do_after(user,30, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glass_base/flask_small_part1
	name = "heated glass blob (small flask)"
	desc = "Стекло, нагретое до состояния капли. Его необходимо прикрепить к стеклодувному стержню."
	icon_state = "glass_base_molding"
	next_step = /obj/item/glasswork/glass_base/flask_small_part2

/obj/item/glasswork/glass_base/flask_small_part1/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_BLOW)
		if(do_after(user,5, target = src))
			new next_step(user.loc)
			qdel(src)
			qdel(I)

/obj/item/glasswork/glass_base/flask_small_part2
	name = "glassblowing rod (small flask)"
	desc = "Полый металлический стержень, предназначенный для выдувания стекла. На конце есть капля фигурного стекла, которую нужно отрезать с помощью инструментов для обработки стекла."
	icon_state = "blowing_rods_inuse"
	next_step = /obj/item/reagent_containers/glass/beaker/flask

/obj/item/glasswork/glass_base/flask_small_part2/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_GLASS_CUT)
		if(do_after(user,20, target = src))
			new next_step(user.loc)
			new rod(user.loc, 1)
			qdel(src)

//////////////////////Large Bulb Flask//////////////
//Two Steps                                       //
//Sells for 1000 cr, takes 15 glass shets         //
//Useful for selling and chemical things          //
////////////////////////////////////////////////////

/obj/item/glasswork/glass_base/flask_large
	name = "glass fodder sheet (large flask)"
	desc = "Набор стеклянных листов, предназначенных для обработки стекла. Этот вариант идеально подходит для большой колбы. Его нужно нагреть чем-нибудь очень горячим."
	next_step = /obj/item/glasswork/glass_base/flask_large_part1

/obj/item/glasswork/glass_base/flask_large/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_WELDER)
		if(do_after(user,30, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glass_base/flask_large_part1
	name = "heated glass blob (large flask)"
	desc = "Стекло, нагретое до состояния капли. Его необходимо прикрепить к стеклодувному стержню."
	icon_state = "glass_base_molding"
	next_step = /obj/item/glasswork/glass_base/flask_large_part2

/obj/item/glasswork/glass_base/flask_large_part1/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_BLOW)
		if(do_after(user,5, target = src))
			new next_step(user.loc)
			qdel(src)
			qdel(I)

/obj/item/glasswork/glass_base/flask_large_part2
	name = "glassblowing rod (small flask)"
	desc = "Полый металлический стержень, предназначенный для выдувания стекла. На конце есть капля фигурного стекла, которую нужно отрезать с помощью инструментов для обработки стекла."
	icon_state = "blowing_rods_inuse"
	next_step = /obj/item/reagent_containers/glass/beaker/flask/large

/obj/item/glasswork/glass_base/flask_large_part2/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_GLASS_CUT)
		if(do_after(user,20, target = src))
			new next_step(user.loc)
			new rod(user.loc, 1)
			return qdel(src)

//////////////////////Tea Plates////////////////////
//Three Steps                                     //
//Sells for 1000 cr, takes 5 glass shets          //
//Useful for selling and chemical things          //
////////////////////////////////////////////////////

/obj/item/glasswork/glass_base/tea_plate
	name = "glass fodder sheet (tea saucer)"
	desc = "Набор стеклянных листов, предназначенных для обработки стекла. Это идеальное блюдце для чая. Его нужно нагреть чем-нибудь очень горячим."
	next_step = /obj/item/glasswork/glass_base/tea_plate1

/obj/item/glasswork/glass_base/tea_plate/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_WELDER)
		if(do_after(user,30, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glass_base/tea_plate1
	name = "heated glass blob (tea saucer)"
	desc = "Стекло, нагретое до состояния капли. Его необходимо прикрепить к стеклодувному стержню."
	icon_state = "glass_base_molding"
	next_step = /obj/item/glasswork/glass_base/tea_plate2

/obj/item/glasswork/glass_base/tea_plate1/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_BLOW)
		if(do_after(user,5, target = src))
			new next_step(user.loc)
			qdel(src)
			qdel(I)

/obj/item/glasswork/glass_base/tea_plate2
	name = "glassblowing rod (tea saucer)"
	desc = "Полый металлический стержень, предназначенный для выдувания стекла. На конце есть капля фигурного стекла, которую нужно отрезать с помощью инструментов для обработки стекла."
	icon_state = "blowing_rods_inuse"
	next_step = /obj/item/glasswork/glass_base/tea_plate3

/obj/item/glasswork/glass_base/tea_plate2/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_GLASS_CUT)
		if(do_after(user,20, target = src))
			new next_step(user.loc)
			new rod(user.loc, 1)
			qdel(src)

/obj/item/glasswork/glass_base/tea_plate3
	name = "unpolished glass saucer (tea saucer)"
	desc = "Неполированное стеклянное блюдце. Его необходимо отполировать сухой тканью."
	icon_state = "glass_base_half"
	next_step = /obj/item/tea_plate

/obj/item/glasswork/glass_base/tea_plate3/attackby(obj/item/I, mob/user, params)
	..()
	if(istype(I, /obj/item/stack/sheet/cloth))
		if(do_after(user,10, target = src))
			new next_step(user.loc)
			qdel(src)

//////////////////////Tea Cup///////////////////////
//Four Steps                                      //
//Sells for 1600 cr, takes 6 glass shets          //
//Useful for selling and chemical things          //
////////////////////////////////////////////////////

/obj/item/glasswork/glass_base/tea_cup
	name = "glass fodder sheet (tea cup)"
	desc = "Набор стеклянных листов, предназначенных для обработки стекла. Этот вариант идеален для чашки чая. Его нужно нагреть чем-нибудь очень горячим."
	next_step = /obj/item/glasswork/glass_base/tea_cup1

/obj/item/glasswork/glass_base/tea_cup/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_WELDER)
		if(do_after(user,30, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glass_base/tea_cup1
	name = "heated glass blob (tea cup)"
	desc = "Стекло, нагретое до состояния капли. Его необходимо прикрепить к стеклодувному стержню."
	icon_state = "glass_base_molding"
	next_step = /obj/item/glasswork/glass_base/tea_cup2

/obj/item/glasswork/glass_base/tea_cup1/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_BLOW)
		if(do_after(user,5, target = src))
			new next_step(user.loc)
			qdel(src)
			qdel(I)

/obj/item/glasswork/glass_base/tea_cup2
	name = "glassblowing rod (tea cup)"
	desc = "Полый металлический стержень, предназначенный для выдувания стекла. На конце есть капля фигурного стекла, которую нужно отрезать с помощью инструментов для обработки стекла."
	icon_state = "blowing_rods_inuse"
	next_step = /obj/item/glasswork/glass_base/tea_cup3

/obj/item/glasswork/glass_base/tea_cup2/attackby(obj/item/I, mob/user, params)
	..()
	if(I.tool_behaviour == TOOL_GLASS_CUT)
		if(do_after(user,20, target = src))
			new next_step(user.loc)
			new rod(user.loc, 1)
			qdel(src)

/obj/item/glasswork/glass_base/tea_cup3
	name = "unpolished glass cup (tea cup)"
	desc = "Неполированная стеклянная чашка. Его необходимо отполировать сухой тканью."
	icon_state = "glass_base_half"
	next_step = /obj/item/glasswork/glass_base/tea_cup4

/obj/item/glasswork/glass_base/tea_cup3/attackby(obj/item/I, mob/user, params)
	..()
	if(istype(I, /obj/item/stack/sheet/cloth))
		if(do_after(user,10, target = src))
			new next_step(user.loc)
			qdel(src)

/obj/item/glasswork/glass_base/tea_cup4
	name = "polished glass cup (tea cup)"
	desc = "Полированная стеклянная чашка. Для формирования ручки потребуется дополнительное стекло."
	icon_state = "glass_base_half"
	next_step = /obj/item/tea_cup

/obj/item/glasswork/glass_base/tea_cup4/attackby(obj/item/I, mob/user, params)
	..()
	if(istype(I, /obj/item/stack/sheet/glass))
		if(do_after(user,10, target = src))
			new next_step(user.loc)
			qdel(src)
