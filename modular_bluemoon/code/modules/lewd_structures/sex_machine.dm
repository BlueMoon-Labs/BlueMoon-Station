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
	// qdel удаляет всё содержимое моба, поэтому до удаления выпускаем проглоченных
	// и выбрасываем предметы из рук, как это делал прежний gib().
	var/mob/living/carbon/carbon_user = astype(user, /mob/living/carbon)
	if(carbon_user)
		var/atom/drop_target = carbon_user.drop_location()
		for(var/atom/movable/swallowed as anything in carbon_user.stomach_contents.Copy())
			carbon_user.remove_from_stomach(swallowed)
			swallowed.forceMove(drop_target)
	user.drop_all_held_items()
	qdel(user)
	return TRUE
