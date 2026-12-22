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
	desc = "Вы можете использовать это для изменения идентификаторов."
	icon = 'icons/obj/computer.dmi'
	icon_state = "computer"

/obj/structure/showcase/fakeid/Initialize(mapload)
	. = ..()
	add_overlay("id")
	add_overlay("id_key")

/obj/structure/showcase/fakesec
	name = "\improper CentCom security records"
	desc = "Используется для просмотра и редактирования записей безопасности персонала."
	icon = 'icons/obj/computer.dmi'
	icon_state = "computer"

/obj/structure/showcase/fakesec/Initialize(mapload)
	. = ..()
	add_overlay("security")
	add_overlay("security_key")

/obj/structure/showcase/horrific_experiment
	name = "horrific experiment"
	desc = "Что-то вроде капсулы, наполненной кровью и внутренностями. Клянешься, ты видишь, как оно движется..."
	icon = 'icons/obj/machines/cloning.dmi'
	icon_state = "pod_g"

/obj/structure/showcase/machinery/oldpod
	name = "damaged cryogenic pod"
	desc = "Поврежденная криогенная капсула, давно потерянная во времени, включая ее бывшего обитателя..."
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
	desc = "Стенд с прикрученным к нему пустым старым боевым роботом корпорации «НаноТрейзен». Его описывают как главное подразделение, используемое для защиты корпоративных интересов и сотрудников."
	icon = 'icons/mecha/mecha.dmi'
	icon_state = "marauder"

/obj/structure/showcase/mecha/ripley
	name = "construction mech exhibit"
	desc = "Стенд с прикрученным к нему отставным строительным механизмом. Зажимы рассчитаны на давление 9300 фунтов на квадратный дюйм. Кажется, оно разваливается."
	icon = 'icons/mecha/mecha.dmi'
	icon_state = "firefighter"

/obj/structure/showcase/machinery/implanter
	name = "Nanotrasen automated mindshield implanter exhibit"
	desc = "Хлипкая модель стандартной автоматической машины для имплантации ментального щита НаноТрейзен. Благодаря ремням безопасности и роботизированному хирургическому инъектору вероятность повреждения головного мозга и других серьезных медицинских аномалий теперь снижается на 60 %!"
	icon = 'icons/obj/machines/implantchair.dmi'
	icon_state = "implantchair"

/obj/structure/showcase/machinery/microwave
	name = "Nanotrasen-brand microwave"
	desc = "Знаменитая микроволновая печь марки «НаноТрейзен» — многофункциональный прибор для приготовления пищи, необходимый на каждой станции! Кажется, этот рисунок нарисован на картонной коробке."
	icon = 'icons/obj/kitchen.dmi'
	icon_state = "map_icon"

/obj/structure/showcase/machinery/cloning_pod
	name = "cloning pod exhibit"
	desc = "Знаки описывают, как подобные капсулы для клонирования гарантируют, что каждый сотрудник НаноТрейзен сможет полностью выполнить свои контракты, даже в маловероятном случае его катастрофической смерти. Надеюсь, они не все сделаны из картона, как этот."
	icon = 'icons/obj/machines/cloning.dmi'
	icon_state = "pod_0"

/obj/structure/showcase/perfect_employee
	name = "'Perfect Man' employee exhibit"
	desc = "Стенд с прикрученной к нему моделью идеального Сотрудника НаноТрейзен. Признаки указывают на то, что он создан с помощью генной инженерии и безжалостно предан."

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
