/obj/machinery/vending/sexmachine
	name = "KinkMate"
	desc = "Торговый автомат для всех ваших желаний, о которых не принято говорить вслух."
	product_slogans = "Извращённый, хи-хи!;Сексуальный, мр!;Осмотри мой Внутренний Мир, большой мальчик!;Загляни в мою душу, милый!;Отругай меня!;Ах, какой брутал!;У тебя есть меч?;Я привяжу тебя к кровати!"
	icon = 'icons/obj/vending.dmi'
	icon_state = "sexnow"
	max_integrity = 500
	anchored = TRUE
	layer = OBJ_LAYER

/obj/machinery/vending/sexmachine/_try_interact(mob/living/user)
	playsound(src, 'sound/weapons/chainsawhit.ogg', 50, TRUE)
	// Раньше труп навсегда прятался в contents автомата (forceMove(src)): вечная ссылка
	// на моба игрока без пути наружу, в проде ловилась харддел-сканером. Обычный gib
	// делает то же самое зрелищнее и не оставляет автомату ничего держать.
	user.gib()
	return TRUE
