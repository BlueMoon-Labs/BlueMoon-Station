/obj/machinery/vending/sexmachine
	name = "KinkMate"
	desc = "A vending machine for all your unmentionable desires."
	product_slogans = "Извращённый, хи-хи!;Сексуальный, мр!;Осмотри мой Внутренний Мир, большой мальчик!;Загляни в мою душу, милый!;Отругай меня!;Ах, какой брутал!;У тебя есть меч?;Я привяжу тебя к кровати!"
	icon = 'icons/obj/vending.dmi'
	icon_state = "sexnow"
	max_integrity = 500
	anchored = TRUE
	layer = OBJ_LAYER

/obj/machinery/vending/sexmachine/_try_interact(mob/living/user)
	playsound(src, 'sound/weapons/chainsawhit.ogg', 50, TRUE)
	// Раньше труп навсегда прятался в contents автомата (forceMove(src)): вечная ссылка
	// на моба игрока без пути наружу, в проде ловилась харддел-сканером. Теперь тело
	// удаляется целиком и без остатков: в гост-кафе после автомата не остаются мясо,
	// органы, головы и гибы для жуков, а brainmob головы не висит в списке мёртвых.
	if(HAS_TRAIT(user, TRAIT_ONELIFE))
		user.gib()
		return TRUE
	var/was_lying = user.lying
	if(user.stat != DEAD)
		user.death(TRUE)
	if(!was_lying)
		user.gib_animation()
	qdel(user)
	return TRUE
