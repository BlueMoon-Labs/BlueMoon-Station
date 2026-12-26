#define SHOWCASE_CONSTRUCTED 1
#define SHOWCASE_SCREWDRIVERED 2

/*Completely generic structures for use by mappers to create fake objects, i.e. display rooms*/
/obj/structure/showcase
	name = "showcase"
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "showcase_1"
	desc = "Стенд с прикрученным к нему пустым телом киборга."
	density = TRUE
	anchored = TRUE
	var/deconstruction_state = SHOWCASE_CONSTRUCTED

/obj/structure/showcase/fakeid
	name = "\improper CentCom identification console"
	desc = "Можно использовать для изменения ID-карт."
	icon = 'icons/obj/computer.dmi'
	icon_state = "computer"

/obj/structure/showcase/fakeid/Initialize(mapload)
	. = ..()
	add_overlay("id")
	add_overlay("id_key")

/obj/structure/showcase/fakesec
	name = "\improper CentCom security records"
	desc = "Используется для просмотра и редактирования досье сотрудников в базе службы безопасности."
	icon = 'icons/obj/computer.dmi'
	icon_state = "computer"

/obj/structure/showcase/fakesec/Initialize(mapload)
	. = ..()
	add_overlay("security")
	add_overlay("security_key")

/obj/structure/showcase/horrific_experiment
	name = "horrific experiment"
	desc = "Что-то вроде капсулы, наполненной кровью и внутренностями. Вы готовы поклясться, что её содержимое шевелится..."
	icon = 'icons/obj/machines/cloning.dmi'
	icon_state = "pod_g"

/obj/structure/showcase/machinery/oldpod
	name = "damaged cryogenic pod"
	desc = "Поврежденная криогенная капсула, давно затерянная во времени вместе со своим бывшим обитателем..."
	icon = 'icons/obj/machines/sleeper.dmi'
	icon_state = "sleeper-open"

/obj/structure/showcase/machinery/oldpod/used
	name = "opened cryogenic pod"
	desc = "Криогенная капсула, которая недавно освободила своего обитателя. Модуль выглядит нефункциональным."

/obj/structure/showcase/cyborg/old
	name = "Cyborg Statue"
	desc = "Старый деактивированный киборг. Если раньше он активно использовался для защиты от злоумышленников, то теперь он просто запугивает их своим холодным, стальным взглядом."
	icon = 'icons/mob/robots.dmi'
	icon_state = "robot_old"
	density = FALSE

/obj/structure/showcase/mecha/marauder
	name = "combat mech exhibit"
	desc = "Стенд с прикрученным к нему старым пустым боевым мехом корпорации НаноТрейзен. Описан как основная боевая единица для защиты интересов корпорации и её сотрудников."
	icon = 'icons/mecha/mecha.dmi'
	icon_state = "marauder"

/obj/structure/showcase/mecha/ripley
	name = "construction mech exhibit"
	desc = "Стенд с прикрученным к нему списанным строительным мехом. Захваты рассчитаны на 9300PSI. Кажется, он разваливается."
	icon = 'icons/mecha/mecha.dmi'
	icon_state = "firefighter"

/obj/structure/showcase/machinery/implanter
	name = "Nanotrasen automated mindshield implanter exhibit"
	desc = "Хлипкий макет стандартного автомата НаноТрейзен для установки имплантов защиты разума. Благодаря фиксирующим ремням и роботизированному хирургическому инъектору риск повреждения мозга и других серьёзных медицинских осложнений теперь ниже на величину до 60%!"
	icon = 'icons/obj/machines/implantchair.dmi'
	icon_state = "implantchair"

/obj/structure/showcase/machinery/microwave
	name = "Nanotrasen-brand microwave"
	desc = "Знаменитая микроволновая печь марки «НаноТрейзен» — многофункциональный прибор для приготовления пищи, необходимый на каждой станции! Кажется, эта просто нарисована на картонной коробке."
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "map_icon"

/obj/structure/showcase/machinery/cloning_pod
	name = "cloning pod exhibit"
	desc = "Таблички рассказывают, как подобные капсулы для клонирования гарантируют, что каждый сотрудник НаноТрейзен сможет полностью выполнить свои контракты даже в маловероятном случае катастрофической гибели. Остаётся надеяться, что не все они сделаны из картона, как эта капсула."
	icon = 'icons/obj/machines/cloning.dmi'
	icon_state = "pod_0"

/obj/structure/showcase/perfect_employee
	name = "'Perfect Man' employee exhibit"
	desc = "Стенд с прикрученной к нему моделью идеального сотрудника НаноТрейзен. Таблички сообщают, что он основательно усовершенствован генной инженерией и беспощадно предан корпорации."

/obj/structure/showcase/machinery/tv
	name = "Nanotrasen corporate newsfeed"
	desc = "Немного потрепанный телевизор. Различные рекламные ролики НаноТрейзен крутятся по кругу под веселую мелодию."
	icon = 'icons/obj/computer.dmi'
	icon_state = "television"

/obj/structure/showcase/machinery/signal_decrypter
	name = "subsystem signal decrypter"
	desc = "Странная машина, которая предположительно используется для улавливания и расшифровки волновых сигналов."
	icon = 'icons/obj/machines/telecomms.dmi'
	icon_state = "processor"



//Deconstructing
//Showcases can be any sprite, so it makes sense that they can't be constructed.
//However if a player wants to move an existing showcase or remove one, this is for that.

/obj/structure/showcase/attackby(obj/item/W, mob/user)
	if(W.tool_behaviour == TOOL_SCREWDRIVER && !anchored)
		if(deconstruction_state == SHOWCASE_SCREWDRIVERED)
			to_chat(user, "<span class='notice'>You screw the screws back into the showcase.</span>")
			W.play_tool_sound(src, 100)
			deconstruction_state = SHOWCASE_CONSTRUCTED
		else if (deconstruction_state == SHOWCASE_CONSTRUCTED)
			to_chat(user, "<span class='notice'>You unscrew the screws.</span>")
			W.play_tool_sound(src, 100)
			deconstruction_state = SHOWCASE_SCREWDRIVERED

	if(W.tool_behaviour == TOOL_CROWBAR && deconstruction_state == SHOWCASE_SCREWDRIVERED)
		if(W.use_tool(src, user, 20, volume=100))
			to_chat(user, "<span class='notice'>You start to crowbar the showcase apart...</span>")
			new /obj/item/stack/sheet/metal(drop_location(), 4)
			qdel(src)

	if(deconstruction_state == SHOWCASE_CONSTRUCTED && default_unfasten_wrench(user, W))
		return

//Feedback is given in examine because showcases can basically have any sprite assigned to them

/obj/structure/showcase/examine(mob/user)
	. = ..()
	switch(deconstruction_state)
		if(SHOWCASE_CONSTRUCTED)
			. += "The showcase is fully constructed."
		if(SHOWCASE_SCREWDRIVERED)
			. += "The showcase has its screws loosened."
		else
			. += "If you see this, something is wrong."
