/obj/item/gps
	name = "global positioning system"
	desc = "Помогаем заблудившимся космонавтам найти путь через планеты с 2016 года."
	icon = 'icons/obj/telescience.dmi'
	icon_state = "gps-c"
	w_class = WEIGHT_CLASS_SMALL
	slot_flags = ITEM_SLOT_BELT
	obj_flags = UNIQUE_RENAME
	var/gpstag = "COM0"
	var/emp_proof = FALSE
	var/starton = TRUE
	var/gps_component = /datum/component/gps/item

/obj/item/gps/Initialize(mapload)
	. = ..()
	AddComponent(gps_component, gpstag, emp_proof, starton)

/obj/item/gps/attack_self(mob/user)
	if(HAS_TRAIT(user, TRAIT_CHUNKYFINGERS))
		balloon_alert(user, "Кнопки слишком маленькие для твоих пальцев!")
		return
	. = ..()

/obj/item/gps/off
	starton = FALSE

/obj/item/gps/embed_gps
	name = "Tracking bug"
	desc = "Грубо обрезанная, маленькая версия обычного ГПС с очень слабой батарейкой и слоем клея на множестве сторон."
	gpstag = "TRAC"
	icon_state = "gps-trac"
	embedding = list("pain_mult" = 0, "embed_chance" = 100, "fall_chance" = 0, "embed_chance_turf_mod" = 15)
	item_flags = DROPDEL
	var/lifespan = 5 MINUTES
	var/beep_timer

/obj/item/gps/embed_gps/proc/set_gpstag(mob/living/target)
	gpstag += "_[target.name]"

/obj/item/gps/embed_gps/isEmbedHarmless()
	return TRUE

/obj/item/gps/embed_gps/Initialize(mapload)
	if(iscarbon(loc))
		set_gpstag(loc)
	. = ..()
	if(. == INITIALIZE_HINT_QDEL || . == INITIALIZE_HINT_QDEL_FORCE)
		return

	start_beeping()
	QDEL_IN(src, lifespan)

/obj/item/gps/embed_gps/proc/start_beeping()
	beep_timer = addtimer(CALLBACK(src, PROC_REF(beep_loop)), 15 SECONDS, TIMER_STOPPABLE)

/obj/item/gps/embed_gps/proc/beep_loop()
	if(QDELETED(src))
		return

	playsound(src, 'sound/machines/signal.ogg', 30, FALSE, 0)

	beep_timer = addtimer(CALLBACK(src, PROC_REF(beep_loop)), 15 SECONDS, TIMER_STOPPABLE)

/obj/item/gps/embed_gps/Destroy()
	. = ..()
	if(beep_timer)
		deltimer(beep_timer)
		beep_timer = null

/obj/item/gps/science
	icon_state = "gps-s"
	gpstag = "SCI0"

/obj/item/gps/science/off
	starton = FALSE

/obj/item/gps/engineering
	icon_state = "gps-e"
	gpstag = "ENG0"

/obj/item/gps/engineering/off
	starton = FALSE

/obj/item/gps/medical
	icon_state = "gps-med"
	gpstag = "MED0"

/obj/item/gps/medical/off
	starton = FALSE

/obj/item/gps/mining
	icon_state = "gps-m"
	gpstag = "MINE0"
	desc = "Система позиционирования, полезная для спасения застрявших или раненых шахтеров, постоянно держащая ее при себе во время добычи, может просто спасти вам жизнь."

/obj/item/gps/mining/off
	starton = FALSE

/obj/item/gps/cyborg
	icon_state = "gps-b"
	gpstag = "BORG0"
	desc = "Система внутреннего позиционирования шахтерского киборга. Используется в качестве маяка для восстановления поврежденных активов киборгов или инструмента совместной работы для горнодобывающих команд."

/obj/item/gps/cyborg/Initialize(mapload)
	. = ..()
	ADD_TRAIT(src, TRAIT_NODROP, CYBORG_ITEM_TRAIT)

/obj/item/gps/internal
	icon_state = null
	item_flags = ABSTRACT
	gpstag = "Eerie Signal"
	desc = "Немедленно сообщите кодировщику."
	invisibility = INVISIBILITY_MAXIMUM
	var/obj/item/implant/gps/implant

/obj/item/gps/internal/Initialize(mapload, obj/item/implant/gps/_implant)
	. = ..()
	implant = _implant

/obj/item/gps/internal/Destroy()
	if(implant?.imp_in)
		qdel(implant)
	else
		return ..()

/obj/item/gps/internal/mining
	icon_state = "gps-m"
	gpstag = "MINER"
	desc = "Система позиционирования, полезная для спасения застрявших или раненых шахтеров, постоянно держащая ее при себе во время добычи, может просто спасти вам жизнь."

/obj/item/gps/internal/base
	gpstag = "NT_AUX"
	desc = "Сигнал самонаведения с шахтерской базы НаноТрейзен."

/obj/item/gps/visible_debug
	name = "visible GPS"
	gpstag = "ADMIN"
	desc = "Этот GPS-модуль, созданный администратором, оставляет видимыми координаты \
		на любой территории, над которой он проходит, для отладки. Особенно пригодится \
		для разметки области вокруг краев перехода."
	var/list/turf/tagged

/obj/item/gps/visible_debug/Initialize(mapload)
	. = ..()
	tagged = list()
	START_PROCESSING(SSfastprocess, src)

/obj/item/gps/visible_debug/process()
	var/turf/T = get_turf(src)
	if(T)
		// I assume it's faster to color,tag and OR the turf in, rather
		// then checking if its there
		T.color = RANDOM_COLOUR
		T.maptext = MAPTEXT("[T.x],[T.y],[T.z]")
		tagged |= T

/obj/item/gps/visible_debug/proc/clear()
	while(tagged.len)
		var/turf/T = pop(tagged)
		T.color = initial(T.color)
		T.maptext = initial(T.maptext)

/obj/item/gps/visible_debug/Destroy()
	if(tagged)
		clear()
	tagged = null
	STOP_PROCESSING(SSfastprocess, src)
	. = ..()
