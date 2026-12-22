//Fluff structures serve no purpose and exist only for enriching the environment. They can be destroyed with a wrench.

/obj/structure/fluff
	name = "fluff structure"
	desc = "Пушистее овцы. Этого не должно существовать."
	icon = 'icons/obj/stationobjs.dmi'
	icon_state = "minibar"
	anchored = TRUE
	density = FALSE
	opacity = 0
	var/deconstructible = TRUE

/obj/structure/fluff/attackby(obj/item/I, mob/living/user, params)
	if(I.tool_behaviour == TOOL_WRENCH && deconstructible)
		user.visible_message("<span class='notice'>[user] starts disassembling [src]...</span>", "<span class='notice'>You start disassembling [src]...</span>")
		I.play_tool_sound(src)
		if(I.use_tool(src, user, 50))
			user.visible_message("<span class='notice'>[user] disassembles [src]!</span>", "<span class='notice'>You break down [src] into scrap metal.</span>")
			playsound(user, 'sound/items/deconstruct.ogg', 50, 1)
			new/obj/item/stack/sheet/metal(drop_location())
			qdel(src)
		return
	..()

/obj/structure/fluff/empty_terrarium //Empty terrariums are created when a preserved terrarium in a lavaland seed vault is activated.
	name = "empty terrarium"
	desc = "Древняя машина, которая, судя по всему, использовалась для хранения растительных веществ. Его люк приоткрыт."
	icon = 'icons/obj/lavaland/spawners.dmi'
	icon_state = "terrarium_open"
	density = TRUE

/obj/structure/fluff/empty_sleeper //Empty sleepers are created by a good few ghost roles in lavaland.
	name = "empty sleeper"
	desc = "Открытое спальное место. Похоже, он ждал бы другого пациента, если бы не сломался."
	icon = 'icons/obj/machines/sleeper.dmi'
	icon_state = "sleeper-open"

/obj/structure/fluff/empty_sleeper/nanotrasen
	name = "broken hypersleep chamber"
	desc = "Камера гиперсна НаноТрейзен — эта выглядит сломанной. \
		Имеются открытые болты, которые можно легко разобрать с помощью гаечного ключа."
	icon_state = "sleeper-o"

/obj/structure/fluff/empty_sleeper/syndicate
	icon_state = "sleeper_s-open"

/obj/structure/fluff/empty_cryostasis_sleeper //Empty cryostasis sleepers are created when a malfunctioning cryostasis sleeper in a lavaland shelter is activated
	name = "empty cryostasis sleeper"
	desc = "Несмотря на то, что это спальное место удобно, оно больше никогда не будет функционировать иначе, как кровать."
	icon = 'icons/obj/lavaland/spawners.dmi'
	icon_state = "cryostasis_sleeper_open"

/obj/structure/fluff/broken_flooring
	name = "broken tiling"
	desc = "Сегмент сломанного пола."
	icon = 'icons/obj/brokentiling.dmi'
	icon_state = "corner"

/obj/structure/fluff/drake_statue //Ash drake status spawn on either side of the necropolis gate in lavaland.
	name = "drake statue"
	desc = "Высокая базальтовая скульптура гордого и царственного селезня. Его глаза — шесть светящихся драгоценных камней."
	icon = 'icons/effects/64x64.dmi'
	icon_state = "drake_statue"
	pixel_x = -16
	maptext_height = 64
	maptext_width = 64
	density = TRUE
	deconstructible = FALSE
	layer = EDGED_TURF_LAYER

/obj/structure/fluff/drake_statue/falling //A variety of statue in disrepair; parts are broken off and a gemstone is missing
	desc = "Высокая базальтовая скульптура селезня. По его поверхности побежали трещины, и некоторые его части отвалились."
	icon_state = "drake_statue_falling"

/obj/structure/fluff/lightpost
	name = "lightpost"
	desc = "Уютный фонарный столб, украшенный праздничным декором."
	icon = 'icons/obj/2x2.dmi'
	icon_state = "lightpost"
	deconstructible = FALSE
	layer = EDGED_TURF_LAYER

/obj/structure/fluff/lightpost/light
	desc = "Что больше всего очаровывает эдинцев, так это газовое освещение бульваров... Эти скромные ряды фонарей, сияющие чистотой и белизной, производят чудесное впечатление на улицах Новой Эдины. Украшен веселым нарядом, гармонирующим с праздничным настроением города."
	light_power = 0.8
	light_range = 10
	light_color = "#ffeeab"
	light_flags = LIGHT_NO_RANGE_CAP // статичный уличный фонарь: дальность выше базового капа

/obj/structure/fluff/bus
	name = "bus"
	desc = "ИДИ В ШКОЛУ. ПРОЧИТАЙТЕ КНИГУ."
	icon = 'icons/obj/bus.dmi'
	density = TRUE
	anchored = TRUE
	deconstructible = FALSE

/obj/structure/fluff/bus/dense
	name = "bus"
	icon_state = "backwall"

/obj/structure/fluff/bus/passable
	name = "bus"
	icon_state = "frontwalltop"
	density = FALSE
	layer = ABOVE_ALL_MOB_LAYER //except for the stairs tile, which should be set to OBJ_LAYER aka 3.


/obj/structure/fluff/bus/passable/seat
	name = "seat"
	desc = "Пристегнитесь! ...Что значит нет ремней безопасности?!"
	icon_state = "backseat"
	pixel_y = 17
	layer = OBJ_LAYER


/obj/structure/fluff/bus/passable/seat/driver
	name = "driver's seat"
	desc = "Космический Иисус — мой второй пилот."
	icon_state = "driverseat"

/obj/structure/fluff/bus/passable/seat/driver/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	playsound(src, 'sound/items/carhorn.ogg', 50, 1)
	. = ..()

/obj/structure/fluff/paper
	name = "dense lining of papers"
	desc = "Подложка бумаги разбросана по нижней части стены."
	icon = 'icons/obj/fluff.dmi'
	icon_state = "paper"
	deconstructible = FALSE

/obj/structure/fluff/paper/corner
	icon_state = "papercorner"

/obj/structure/fluff/paper/stack
	name = "dense stack of papers"
	desc = "Стопка разных бумаг, на каждой странице разбросаны детские каракули."
	icon_state = "paperstack"


/obj/structure/fluff/divine
	name = "Miracle"
	icon = 'icons/obj/hand_of_god_structures.dmi'
	anchored = TRUE
	density = TRUE

/obj/structure/fluff/divine/nexus
	name = "nexus"
	desc = "Оно привязывает божество к этому миру. Он излучает необычную ауру. Он выглядит хорошо защищенным от взрывного удара."
	icon_state = "nexus"

/obj/structure/fluff/divine/conduit
	name = "conduit"
	desc = "Это позволяет божеству расширить свое влияние.  Их силы столь же мощны как вблизи трубопровода, так и в связке."
	icon_state = "conduit"

/obj/structure/fluff/divine/convertaltar
	name = "conversion altar"
	desc = "Алтарь, посвященный божеству."
	icon_state = "convertaltar"
	density = FALSE
	can_buckle = 1

/obj/structure/fluff/divine/powerpylon
	name = "power pylon"
	desc = "Пилон, увеличивающий способность божества влиять на мир."
	icon_state = "powerpylon"
	can_buckle = 1

/obj/structure/fluff/divine/defensepylon
	name = "defense pylon"
	desc = "Пилон, которому дано благословение выдерживать множество ударов и стрелять мощными стрелами в неверующих. Бог может переключить его."
	icon_state = "defensepylon"

/obj/structure/fluff/divine/shrine
	name = "shrine"
	desc = "Храм, посвященный божеству."
	icon_state = "shrine"

/obj/structure/fluff/fokoff_sign
	name = "crude sign"
	desc = "Грубо сделанная вывеска со словами «фок оф», написанными какой-то красной краской."
	icon = 'icons/obj/fluff.dmi'
	icon_state = "fokof"

/obj/structure/fluff/snowlegion
	name = "snowlegion"
	desc = "Похоже, тот странный ребенок с плюшевым тигром снова был здесь."
	icon = 'icons/obj/fluff.dmi'
	icon_state = "snowlegion"
	anchored = TRUE
	deconstructible = FALSE

/obj/structure/fluff/big_chain
	name = "giant chain"
	desc = "Высокое звено цепей, ведущее к потолку."
	icon = 'icons/effects/32x96.dmi'
	icon_state = "chain"
	layer = ABOVE_OBJ_LAYER
	anchored = TRUE
	density = TRUE
	deconstructible = FALSE

/obj/structure/fluff/railing
	name = "railing"
	desc = "Простые перила, предназначенные для защиты таких идиотов, как ты, от падения."
	icon = 'icons/obj/fluff.dmi'
	icon_state = "railing"
	density = TRUE
	anchored = TRUE
	deconstructible = FALSE

/obj/structure/fluff/railing/corner
	icon_state = "railing_corner"
	density = FALSE

/obj/structure/fluff/beach_towel
	name = "beach towel"
	desc = "Полотенце, украшенное различными пляжными мотивами."
	icon = 'icons/obj/fluff.dmi'
	icon_state = "railing"
	density = FALSE
	anchored = TRUE
	deconstructible = FALSE

/obj/structure/fluff/beach_umbrella
	name = "beach umbrella"
	desc = "Необычный зонтик, предназначенный для защиты от солнца посетителей пляжа."
	icon = 'icons/obj/fluff.dmi'
	icon_state = "brella"
	density = FALSE
	anchored = TRUE
	deconstructible = FALSE

/obj/structure/fluff/beach_umbrella/security
	icon_state = "hos_brella"

/obj/structure/fluff/beach_umbrella/science
	icon_state = "rd_brella"

/obj/structure/fluff/beach_umbrella/engine
	icon_state = "ce_brella"

/obj/structure/fluff/beach_umbrella/cap
	icon_state = "cap_brella"

/obj/structure/fluff/beach_umbrella/syndi
	icon_state = "syndi_brella"
