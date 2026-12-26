/obj/structure/urinal/shit
	name = "shit-stained urinal (Legendary object)"
	desc = "Боже мой, что, черт возьми, здесь произошло?! Вашим глазам предстает сцена абсолютного ужаса. Острый запах разложения и запущенности пропитывает воздух, атакуя ваши чувства и угрожая завладеть вашей душой. Внутри вас нарастает первобытный крик отвращения, но вы подавляете его, потому что вам придется выдержать это мерзкое зрелище, чтобы стать свидетелем гротескных последствий. Писсуар, когда-то символ утилитарной простоты, теперь стоит перед вами как памятник темнейшим глубинам человеческой развращенности. Его фарфоровая поверхность, когда-то чистая и безупречная, теперь напоминает кошмарный холст, на котором злонамеренный художник обрушил свою хаотичную ярость. Коричневые полосы, словно зловещие мазки кисти, портят некогда белый холст, образуя гротескное абстрактное искусство грязи. Содержимое этого проклятого сосуда бросает вызов всякой рациональности и вызывает вопрос: как мог возникнуть такой нечестивый беспорядок? Было ли это следствием неуправляемой орды безудержно пьяных гуляк, беспечно и беспощадно осквернившей это священное место? Или, возможно, результат какой-то демонической силы, которая выбрала это обыденное приспособление в качестве поля битвы для космического столкновения экскрементальных масштабов? Брызги и пятна говорят о непостижимом бедствии, как будто злобный торнадо фекалий прорвался через это крошечное фарфоровое святилище. При одном только виде этого у вас по спине пробегает дрожь, и вы начинаете сомневаться в сути человеческой порядочности. О, бесчеловечность! Это не просто писсуар, а свидетельство падения самой цивилизации! Как будто все ужасы мира были сконцентрированы в этом единственном в своём роде, тошнотворном зрелище, отвратительном символе упадка нашего общества. Вы покинете это жалкое место, но призрачный образ заляпанного дерьмом писсуара навсегда останется в вашей памяти, как непреходящее напоминание о хрупкости порядка и ужасающем хаосе, скрывающемся под поверхностью нашей цивилизации. Пусть эта мерзость послужит нам уроком, чтобы не затеряться в бездне нашего собственного разложения."
	icon = 'modular_splurt/icons/obj/structures/bathroom.dmi'
	icon_state = "shit_urinal"

/obj/structure/urinal/shit/Initialize()
	. = ..()
	QDEL_NULL(hiddenitem)

/obj/structure/urinal/shit/examine(mob/user)
	. = ..()
	if(iscarbon(user) && prob(5))
		var/mob/living/carbon/C = user
		C.vomit()

/obj/structure/urinal/shit/attackby(obj/item/I, mob/living/user, params)
	. = COMPONENT_NO_AFTERATTACK
	if(!ishuman(user))
		return ..()
	var/mob/living/carbon/human/H = user
	if(istype(I, /obj/item/soap))
		if(!istype(H.gloves, /obj/item/clothing/gloves/color/latex))
			to_chat(H, "<span class='warning'>No! No fucking way I'm touching this shit without at LEAST latex gloves!</span>")
			return
		if(!istype(H.get_inactive_held_item(), /obj/item/storage/bag/trash))
			to_chat(H, "<span class='warning'>I'd.. need a trashbag or similar to stash all this shit.</span>")
			return

		H.visible_message("<span class='notice'>[H] starts cleaning \the [src]![prob(0.1) ? " All for free.." : ""]</span>", "<span class='notice'>You start.. scooping all the shit into the trash bag.. Eugh.</span>")
		if(!do_after(H, 130, target = src))
			H.visible_message("<span class='notice'>[H] gives up!</span>", "<span class='warning'>Fuck this shit.</span>")
			return
		H.visible_message(span_notice("[H] finishes cleaning \the [src]!"), span_notice("You're finally done. Thank fuck."))
		var /obj/structure/urinal/cleaned = new /obj/structure/urinal(loc, dir, TRUE)
		cleaned.pixel_y = src.pixel_y
		cleaned.pixel_x = src.pixel_x
		qdel(src)
		return
	return ..()

/obj/structure/urinal/shit/screwdriver_act(mob/living/user, obj/item/I)
	return FALSE

/obj/structure/curtain
	icon_state = "curtain_open"

/obj/structure/curtain/goliath
	name = "goliath curtain"
	desc = "Потому что дикарям тоже нужно уединение."
	icon = 'modular_splurt/icons/obj/structures/bathroom.dmi'
	icon_state = "goliath_curtain_open"
	color = null //Default color, didn't bother hardcoding other colors, mappers can and should easily change it.
	alpha = 200 //Mappers can also just set this to 255 if they want curtains that can't be seen through <- No longer necessary unless you don't want to see through it no matter what.
	layer = SIGN_LAYER
	anchored = TRUE
	max_integrity = 125.

/obj/structure/curtain/update_icon_state()
	. = ..()
	if(!open)
		icon_state = replacetext(initial(icon_state), "open", "closed")
	else
		icon_state = initial(icon_state)
