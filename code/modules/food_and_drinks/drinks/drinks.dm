////////////////////////////////////////////////////////////////////////////////
/// Drinks.
////////////////////////////////////////////////////////////////////////////////
/obj/item/reagent_containers/food/drinks
	name = "drink"
	desc = "вкусный"
	icon = 'icons/obj/drinks.dmi'
	icon_state = null
	lefthand_file = 'icons/mob/inhands/misc/food_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/food_righthand.dmi'
	reagent_flags = OPENCONTAINER|DUNKABLE
	reagent_value = DEFAULT_REAGENTS_VALUE
	var/gulp_size = 5 //Максимум выпиваемый из-за количества реагентов
	possible_transfer_amounts = list(5,10,15,20,25,30,50)
	volume = 50
	resistance_flags = NONE
	var/isGlass = TRUE //Whether the 'bottle' is made of glass or not so that milk cartons dont shatter when someone gets hit by it
	var/beingChugged = FALSE //We don't want people downing 100u super fast with drinking glasses

/obj/item/reagent_containers/food/drinks/on_reagent_change(changetype)
	gulp_size = max(round(reagents.total_volume / 5), 5)

/obj/item/reagent_containers/food/drinks/attack(mob/living/M, mob/user, def_zone)
	if(!reagents || !reagents.total_volume)
		to_chat(user, "<span class='warning'><b>[src]</b> is empty!</span>")
		return

	if(!canconsume(M, user))
		return

	if (!is_drainable())
		to_chat(user, "<span class='warning'><b>[src]</b>'s lid hasn't been opened!</span>")
		return

	var/gulp_amount = gulp_size
	if(user == M && ishuman(M))
		var/mob/living/carbon/human/H = M
		gulp_amount = H.self_gulp_size
	if(M == user)
		if(user.zone_selected == BODY_ZONE_PRECISE_MOUTH && !beingChugged)
			beingChugged = TRUE
			user.visible_message("<span class='notice'>[user] starts chugging [src].</span>", \
				"<span class='notice'>You start chugging [src].</span>")
			if(!do_mob(user, M))
				beingChugged = FALSE
				return
			if(!reagents || !reagents.total_volume)
				beingChugged = FALSE
				return
			gulp_amount = 50
			user.visible_message("<span class='notice'>[user] chugs [src].</span>", \
				"<span class='notice'>You chug [src].</span>")
			beingChugged = FALSE
		else
			to_chat(user, "<span class='notice'>You swallow a gulp of [src].</span>")
	else
		M.visible_message("<span class='danger'><b>[user]</b> attempts to feed the contents of <b>[src]</b> to [M].</span>", "<span class='userdanger'><b>[user]</b> attempts to feed the contents of <b>[src]</b> to [M].</span>")
		if(!do_mob(user, M))
			return
		if(!reagents || !reagents.total_volume)
			return // The drink might be empty after the delay, such as by spam-feeding
		M.visible_message("<span class='danger'><b>[user]</b> feeds the contents of <b>[src]</b> to [M].</span>", "<span class='userdanger'><b>[user]</b> feeds the contents of <b>[src]</b> to [M].</span>")
		log_combat(user, M, "fed", reagents.log_list())

	econ_drink_consumed(src, M)
	var/fraction = min(gulp_amount/reagents.total_volume, 1)
	checkLiked(fraction, M)
	reagents.reaction(M, INGEST, fraction)
	reagents.trans_to(M, gulp_amount, log = TRUE)
	SEND_SIGNAL(src, COMSIG_GLASS_DRANK, M, user, gulp_amount)
	playsound(M.loc,'sound/items/drink.ogg', rand(10,50), 1)
	return TRUE

/obj/item/reagent_containers/food/drinks/CheckAttackCooldown(mob/user, atom/target)
	var/fast = HAS_TRAIT(user, TRAIT_VORACIOUS) && (user == target)
	return user.CheckActionCooldown(fast? CLICK_CD_RANGE : CLICK_CD_MELEE)

/obj/item/reagent_containers/food/drinks/afterattack(obj/target, mob/user , proximity)
	. = ..()
	if(!proximity)
		return

	if(target.is_refillable() && is_drainable()) //Something like a glass. Player probably wants to transfer TO it.
		if(!reagents.total_volume)
			to_chat(user, "<span class='warning'><b>[src]</b> is empty.</span>")
			return

		if(target.reagents.holder_full())
			to_chat(user, "<span class='warning'><b>[target]</b> is full.</span>")
			return

		var/refill = reagents.get_master_reagent_id()
		var/trans = src.reagents.trans_to(target, amount_per_transfer_from_this, log = TRUE)
		if(trans)
			econ_note_pour(target, user)
		to_chat(user, "<span class='notice'>You transfer [trans] units of the solution to <b>[target]</b>.</span>")

		if(iscyborg(user)) //Cyborg modules that include drinks automatically refill themselves, but drain the borg's cell
			var/mob/living/silicon/robot/bro = user
			bro.cell.use(30)
			addtimer(CALLBACK(reagents, TYPE_PROC_REF(/datum/reagents, add_reagent), refill, trans), 600)

	else if(target.is_drainable()) //A dispenser. Transfer FROM it TO us.
		if (!is_refillable())
			to_chat(user, "<span class='warning'><b>[src]</b> tab isn't open!</span>")
			return

		if(!target.reagents.total_volume)
			to_chat(user, "<span class='warning'><b>[target]</b> is empty.</span>")
			return

		if(reagents.holder_full())
			to_chat(user, "<span class='warning'><b>[src]</b> is full.</span>")
			return

		var/trans = target.reagents.trans_to(src, amount_per_transfer_from_this, log = TRUE)
		if(trans)
			econ_note_pour(src, user)
		to_chat(user, "<span class='notice'>You fill <b>[src]</b> with [trans] units of the contents of <b>[target]</b>.</span>")

	else if(reagents.total_volume && is_drainable() && spillable)
		if(user.a_intent == INTENT_HARM)
			user.visible_message("<span class='danger'>[user] pours the contents of [src] onto [target]!</span>", \
								"<span class='notice'>You pour the contents of [src] onto [target].</span>")
			reagents.reaction(target, TOUCH)
			var/turf/splash_turf = get_turf(target)
			if(splash_turf && !istype(target, /obj/machinery/hydroponics))
				playsound(splash_turf, 'sound/effects/slosh.ogg', 25, TRUE)
				var/image/splash_animation = image('modular_splurt/icons/effects/effects.dmi', splash_turf, "splash_hydroponics")
				splash_animation.color = mix_color_from_reagents(reagents.reagent_list)
				splash_turf.flick_overlay_view(splash_animation, 1.1 SECONDS)
			if(isturf(target))
				var/turf/target_turf = target
				if(target_turf.can_liquid_spill_on_hit())
					var/datum/reagents/spill_copy = new(reagents.maximum_volume)
					reagents.trans_to(spill_copy, reagents.total_volume, log = "reagentcontainer-drinks pour spill")
					addtimer(CALLBACK(target_turf, TYPE_PROC_REF(/atom, add_liquid_from_reagents), spill_copy), 1 SECONDS)
			reagents.clear_reagents()

// /obj/item/reagent_containers/food/drinks/attackby(obj/item/I, mob/user, params)
// 	var/hotness = I.get_temperature()
// 	if(hotness && reagents)
// 		reagents.expose_temperature(hotness)
// 		to_chat(user, "<span class='notice'>You heat [name] with [I]!</span>")
// 	..()

/obj/item/reagent_containers/food/drinks/throw_impact(atom/hit_atom, datum/thrownthing/throwingdatum)
	. = ..()
	if(!.) //if the bottle wasn't caught
		smash(hit_atom, throwingdatum?.thrower, TRUE)

/obj/item/reagent_containers/food/drinks/proc/smash(atom/target, mob/thrower, ranged = FALSE)
	if(!isGlass && !istype(src, /obj/item/reagent_containers/food/drinks/bottle)) //I don't like this but I also don't want to rework drink container hierarchy
		return
	if(QDELING(src) || (ranged && !target))
		return
	if(bartender_check(target) && ranged)
		return
	var/obj/item/broken_bottle/B = new (loc)
	B.icon_state = icon_state
	var/icon/I = new('icons/obj/drinks.dmi', src.icon_state)
	I.Blend(B.broken_outline, ICON_OVERLAY, rand(5), 1)
	I.SwapColor(rgb(255, 0, 220, 255), rgb(0, 0, 0, 0))
	B.icon = I
	B.name = "broken [name]"
	if(ranged)
		var/matrix/M = matrix(B.transform)
		M.Turn(rand(-170, 170))
		B.transform = M
		B.pixel_x = rand(-12, 12)
		B.pixel_y = rand(-12, 12)
	if(isGlass)
		playsound(src, "shatter", 70, 1)
		if(prob(33))
			new/obj/item/shard(drop_location())
	else
		B.force = 0
		B.throwforce = 0
		B.desc = "Коробка с нижней половиной лопнула. Могу подарить тебе вырезку из бумаги."
	transfer_fingerprints_to(B)
	qdel(src)

/obj/item/reagent_containers/food/drinks/MouseDrop(atom/over, atom/src_location, atom/over_location, src_control, over_control, params)
	var/mob/user = usr
	. = ..()
	if (!istype(src_location) || !istype(over_location))
		return
	if (!user || user.incapacitated() || !user.Adjacent(src))
		return
	if (!(locate(/obj/structure/table) in src_location) || !(locate(/obj/structure/table) in over_location))
		return

	//Are we an expert slider?
	var/datum/action/innate/D = get_action_of_type(user, /datum/action/innate/drink_fling)
	if(!D?.active)
		if (!src_location.Adjacent(over_location)) // Regular users can only do short slides.
			return
		if (prob(10))
			user.visible_message("<span class='warning'>\The <b>[user]</b> tries to slide \the <b>[src]</b> down the table, but fails miserably.</span>", "<span class='warning'>You <b>fail</b> to slide \the <b>[src]</b> down the table!</span>")
			smash(over_location, user, FALSE)
			return
		user.visible_message("<span class='notice'>\The <b>[user]</b> slides \the <b>[src]</b> down the table.</span>", "<span class='notice'>You slide \the <b>[src]</b> down the table!</span>")
		forceMove(over_location)
		return
	var/distance = MANHATTAN_DISTANCE(over_location, src)
	if (distance >= 8 || distance == 0) // More than a full screen to go, or trying to slide to the same tile
		return

	// Geometrically checking if we're on a straight line.
	var/datum/vector/V = atoms2vector(src, over_location)
	var/datum/vector/V_norm = V.duplicate()
	V_norm.normalize()
	if (!V_norm.is_integer())
		return // Only a cardinal vector (north, south, east, west) can pass this test

	// Checks if there's tables on the path.
	var/turf/dest = get_translated_turf(V)
	var/turf/temp_turf = src_location

	do
		temp_turf = temp_turf.get_translated_turf(V_norm)
		if (!locate(/obj/structure/table) in temp_turf)
			var/datum/vector/V2 = atoms2vector(src, temp_turf)
			vector_translate(V2, 0.1 SECONDS)
			user.visible_message("<span class='warning'>\The <b>[user]</b> slides \the <b>[src]</b> down the table... and straight into the ground!</span>", "<span class='warning'>You slide \the <b>[src]</b> down the table, and straight into the ground!</span>")
			smash(over_location, user, FALSE)
			return
	while (temp_turf != dest)

	vector_translate(V, 0.1 SECONDS)
	user.visible_message("<span class='notice'>\The <b>[user]</b> expertly slides \the <b>[src]</b> down the table.</span>", "<span class='notice'>You slide \the <b>[src]</b> down the table. What a pro.</span>")
	return

/obj/item/reagent_containers/food/drinks/bullet_act(obj/item/projectile/P)
	if((isGlass || istype(src, /obj/item/reagent_containers/food/drinks/bottle)) && !QDELING(src) && !QDELETED(src))
		var/obj/item/broken_bottle/B = new (loc)
		B.icon_state = icon_state
		var/icon/I = new('icons/obj/drinks.dmi', src.icon_state)
		I.Blend(B.broken_outline, ICON_OVERLAY, rand(5), 1)
		I.SwapColor(rgb(255, 0, 220, 255), rgb(0, 0, 0, 0))
		B.icon = I
		B.name = "broken [name]"
		var/matrix/M = matrix(B.transform)
		M.Turn(rand(-170, 170))
		B.transform = M
		B.pixel_x = rand(-12, 12)
		B.pixel_y = rand(-12, 12)
		playsound(src, "shatter", 70, 1)
		if(prob(33))
			new/obj/item/shard(drop_location())
		obj_integrity = 1
		qdel(src)
	return ..()

////////////////////////////////////////////////////////////////////////////////
/// Drinks. END
////////////////////////////////////////////////////////////////////////////////

/obj/item/reagent_containers/food/drinks/trophy
	name = "pewter cup"
	desc = "Каждый получает трофей."
	icon_state = "pewter_cup"
	w_class = WEIGHT_CLASS_TINY
	force = 1
	throwforce = 1
	amount_per_transfer_from_this = 5
	custom_materials = list(/datum/material/iron=100)
	possible_transfer_amounts = list()
	volume = 5
	flags_1 = CONDUCT_1
	spillable = TRUE
	resistance_flags = FIRE_PROOF
	isGlass = FALSE

/obj/item/reagent_containers/food/drinks/trophy/gold_cup
	name = "gold cup"
	desc = "Ты победитель!"
	icon_state = "golden_cup"
	w_class = WEIGHT_CLASS_BULKY
	force = 14
	throwforce = 10
	amount_per_transfer_from_this = 20
	custom_materials = list(/datum/material/gold=1000)
	volume = 150

/obj/item/reagent_containers/food/drinks/trophy/silver_cup
	name = "silver cup"
	desc = "Лучший неудачник!"
	icon_state = "silver_cup"
	w_class = WEIGHT_CLASS_NORMAL
	force = 10
	throwforce = 8
	amount_per_transfer_from_this = 15
	custom_materials = list(/datum/material/silver=800)
	volume = 100

/obj/item/reagent_containers/food/drinks/trophy/bronze_cup
	name = "bronze cup"
	desc = "По крайней мере, вы в рейтинге!"
	icon_state = "bronze_cup"
	w_class = WEIGHT_CLASS_SMALL
	force = 5
	throwforce = 4
	amount_per_transfer_from_this = 10
	custom_materials = list(/datum/material/iron=400)
	volume = 25

///////////////////////////////////////////////Drinks/////////////////////////////////////////
//Notes by Darem: Drinks are simply containers that start preloaded. Unlike condiments, the contents can be ingested directly
//	rather then having to add it to something else first. They should only contain liquids. They have a default container size of 50.
//	Formatting is the same as food.

/obj/item/reagent_containers/food/drinks/coffee
	name = "robust coffee"
	desc = "Будьте осторожны: напиток, который вы собираетесь попробовать, очень горячий."
	icon = 'icons/obj/drinks.dmi'
	icon_state = "coffee"
	list_reagents = list(/datum/reagent/consumable/coffee = 30)
	spillable = TRUE
	resistance_flags = FREEZE_PROOF
	isGlass = FALSE
	foodtype = BREAKFAST

/obj/item/reagent_containers/cup/glass/coffee/no_lid
	icon_state = "coffee_empty"
	list_reagents = null

//Used by MREs
/obj/item/reagent_containers/food/drinks/coffee/type2
	name = "\improper Coffee, instant (type 2)"
	desc = "Кофе, высушенный феном в гранулированный порошок. В этот пакет входит самонагревающаяся вода для вашего питательного удовольствия."
	icon = 'icons/obj/food/containers.dmi'
	icon_state = "condi_cornoil"

/obj/item/reagent_containers/food/drinks/ice
	name = "ice cup"
	desc = "Осторожно, холодный лед, не жевать."
	custom_price = PRICE_CHEAP_AS_FREE
	icon_state = "coffee"
	list_reagents = list(/datum/reagent/consumable/ice = 30)
	spillable = TRUE
	isGlass = FALSE

/obj/item/reagent_containers/food/drinks/ice/sustanance
	custom_price = PRICE_FREE

/obj/item/reagent_containers/food/drinks/mug/ // parent type is literally just so empty mug sprites are a thing
	name = "mug"
	desc = "Напиток подается в стильной кружке."
	icon_state = "tea_empty"
	item_state = "coffee"
	spillable = TRUE

/obj/item/reagent_containers/food/drinks/mug/on_reagent_change(changetype)
	cut_overlays()
	if(reagents.total_volume)
		var/mutable_appearance/MA = mutable_appearance(icon,"mugoverlay")
		MA.color = mix_color_from_reagents(reagents.reagent_list)
		add_overlay(MA)

/obj/item/reagent_containers/food/drinks/mug/tea
	name = "Duke Purple tea"
	icon_state = "tea_cup_purple"
	desc = "Оскорбление Герцога Пурпурного — это оскорбление Космической Королевы! Любой порядочный джентльмен будет с тобой драться, если ты испортишь этот чай."
	list_reagents = list(/datum/reagent/consumable/tea/red/purple = 30)

/obj/item/reagent_containers/food/drinks/mug/tea/red
	name = "Dutchess Red tea"
	icon_state = "tea_cup_red"
	desc = "Персональная смесь листьев красного чая и горячей воды от Duchess Red. Прекрасное дополнение к любому блюду."
	list_reagents = list(/datum/reagent/consumable/tea/red = 30)

/obj/item/reagent_containers/food/drinks/mug/tea/green
	name = "Prince Green tea"
	icon_state = "tea_cup_green"
	desc = "Заварка чая принца Грина. Время от времени смесь может меняться, но принц Грин ее придерживается!"
	list_reagents = list(/datum/reagent/consumable/tea/green = 30)

/obj/item/reagent_containers/food/drinks/mug/tea/forest
	name = "Royal Forest tea"
	icon_state = "tea_cup_forest"
	desc = "Чай подойдет любому сладкоежке, например Royal Forest."
	list_reagents = list(/datum/reagent/consumable/tea/forest = 30)

/obj/item/reagent_containers/food/drinks/mug/tea/mush
	name = "Rebel Mush tea"
	icon_state = "tea_cup_mush"
	desc = "Rebel Mush — галлюциногенный чай, помогающий людям обрести свою внутреннюю сущность."
	list_reagents = list(/datum/reagent/consumable/tea/mush = 30)


/obj/item/reagent_containers/food/drinks/mug/coco
	name = "Dutch hot coco"
	desc = "Сделано в космосе, Южная Америка."
	icon_state = "coco"
	list_reagents = list(/datum/reagent/consumable/hot_coco = 30, /datum/reagent/consumable/sugar = 5)
	foodtype = SUGAR
	resistance_flags = FREEZE_PROOF
	custom_price = PRICE_ALMOST_CHEAP

/obj/item/reagent_containers/food/drinks/dry_ramen
	name = "cup ramen"
	desc = "Просто добавьте 10 мл воды, самонагревается! Вкус, который напоминает школьные годы."
	icon_state = "ramen"
	list_reagents = list(/datum/reagent/consumable/dry_ramen = 30)
	foodtype = GRAIN
	isGlass = FALSE
	custom_price = PRICE_PRETTY_CHEAP

/obj/item/reagent_containers/food/drinks/beer
	name = "space beer"
	desc = "Пиво. В космосе."
	icon_state = "beer"
	list_reagents = list(/datum/reagent/consumable/ethanol/beer = 30)
	spillable = FALSE //BlueMoon Edit
	reagent_flags = NONE //BlueMoon Edit
	foodtype = GRAIN | ALCOHOL
	custom_price = PRICE_PRETTY_CHEAP

/obj/item/reagent_containers/food/drinks/beer/attack_self(mob/user) //BlueMoon Edit
    if(!is_drainable())
        to_chat(user, "Вы открываете '\the <b>[src]</b>' с тихим, особо приятным хлопком.") //Ahhhhhhhh
        reagents.reagents_holder_flags |= OPENCONTAINER
        playsound(src, "can_open", 100, 1)
        spillable = TRUE
        return
    return ..() //BlueMoon Edit

/obj/item/reagent_containers/food/drinks/beer/almost_empty
	list_reagents = list(/datum/reagent/consumable/ethanol/beer = 1)

/obj/item/reagent_containers/food/drinks/beer/light
	name = "Carp Lite"
	desc = "Сварено на \"Чистой родниковой воде с ледяного астероида\"."
	list_reagents = list(/datum/reagent/consumable/ethanol/beer/light = 30)

/obj/item/reagent_containers/food/drinks/ale
	name = "Magm-Ale"
	desc = "Настоящий напиток Дорфа."
	icon_state = "alebottle"
	item_state = "beer"
	list_reagents = list(/datum/reagent/consumable/ethanol/ale = 30)
	foodtype = GRAIN | ALCOHOL

/obj/item/reagent_containers/food/drinks/sillycup
	name = "paper cup"
	desc = "Бумажный стаканчик для воды."
	icon_state = "water_cup_e"
	possible_transfer_amounts = list()
	volume = 10
	spillable = TRUE
	isGlass = FALSE

/obj/item/reagent_containers/food/drinks/sillycup/on_reagent_change(changetype)
	if(reagents.total_volume)
		icon_state = "water_cup"
	else
		icon_state = "water_cup_e"

/obj/item/reagent_containers/food/drinks/sillycup/smallcarton
	name = "small carton"
	desc = "Небольшая картонная коробка, предназначенная для хранения напитков."
	icon_state = "juicebox"
	volume = 15 //I figure if you have to craft these it should at least be slightly better than something you can get for free from a watercooler

/obj/item/reagent_containers/food/drinks/sillycup/smallcarton/on_reagent_change(changetype)
	if (reagents.reagent_list.len)
		switch(reagents.get_master_reagent_id())
			if("orangejuice")
				icon_state = "orangebox"
				name = "orange juice box"
				desc = "Отличный источник витаминов. Будьте здоровы!"
				foodtype = FRUIT | BREAKFAST
			if("milk")
				icon_state = "milkbox"
				name = "carton of milk"
				desc = "Отличный источник кальция для растущих исследователей космоса."
				foodtype = DAIRY | BREAKFAST
			if("applejuice")
				icon_state = "juicebox"
				name = "apple juice box"
				desc = "Сладкий яблочный сок. Не опаздывайте в школу!"
				foodtype = FRUIT | BREAKFAST
			if("grapejuice")
				icon_state = "grapebox"
				name = "grape juice box"
				desc = "Вкусный виноградный сок в забавной маленькой баночке. Безалкогольный!"
				foodtype = FRUIT | BREAKFAST
			if(/datum/reagent/consumable/pineapplejuice)
				icon_state = "pineapplebox"
				name = "pineapple juice box"
				desc = "Зачем вам вообще это нужно?"
				foodtype = FRUIT | PINEAPPLE
			if("chocolate_milk")
				icon_state = "chocolatebox"
				name = "carton of chocolate milk"
				desc = "Молоко для крутых деток!"
				foodtype = SUGAR | BREAKFAST
			if("eggnog")
				icon_state = "nog2"
				name = "carton of eggnog"
				desc = "Чтобы насладиться самым чудесным временем года."
				foodtype = MEAT
	else
		icon_state = "juicebox"
		name = "small carton"
		desc = "Небольшая картонная коробка, предназначенная для хранения напитков."


//////////////////////////drinkingglass and shaker/////////////////////////////////////////////////////////////////////////////////////
//Note by Darem: This code handles the mixing of drinks. New drinks go in three places: In Chemistry-Reagents.dm (for the drink
//	itself), in Chemistry-Recipes.dm (for the reaction that changes the components into the drink), and here (for the drinking glass
//	icon states.

/obj/item/reagent_containers/food/drinks/shaker
	name = "shaker"
	desc = "Металлический шейкер для смешивания напитков."
	icon_state = "shaker"
	custom_materials = list(/datum/material/iron=1500)
	amount_per_transfer_from_this = 10
	possible_transfer_amounts = list(5,10,15,20,25,30,40,50,60,120) // BLUEMOON CHANGE подгоняем под большую банку
	volume = 120 // BLUEMOON CHANGE подгоняем под большую банку
	isGlass = FALSE

/obj/item/reagent_containers/food/drinks/flask
	name = "flask"
	desc = "Каждый хороший космонавт знает, что куда бы они ни пошли, полезно взять с собой пару пинт виски."
	icon_state = "flask"
	custom_materials = list(/datum/material/iron=250)
	volume = 60
	isGlass = FALSE
	custom_price = PRICE_ABOVE_NORMAL

/obj/item/reagent_containers/food/drinks/flask/gold
	name = "captain's flask"
	desc = "Золотая фляжка, принадлежавшая капитану."
	icon_state = "flask_gold"
	custom_materials = list(/datum/material/gold=500)

/obj/item/reagent_containers/food/drinks/flask/det
	name = "detective's flask"
	desc = "Единственный настоящий друг детектива."
	icon_state = "detflask"
	list_reagents = list(/datum/reagent/consumable/ethanol/whiskey = 30)

/obj/item/reagent_containers/food/drinks/britcup
	name = "cup"
	desc = "Чашка с изображением британского флага."
	icon_state = "britcup"
	volume = 30
	spillable = TRUE

//////////////////////////soda_cans////////////////////////////////////////////////////
//These are in their own group to be used as IED's in /obj/item/grenade/ghettobomb.dm//

/obj/item/reagent_containers/food/drinks/soda_cans
	name = "soda can"
	lefthand_file = 'icons/mob/inhands/misc/food_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/misc/food_righthand.dmi'
	reagent_flags = NONE
	spillable = FALSE
	isGlass = FALSE
	custom_price = PRICE_CHEAP_AS_FREE

/obj/item/reagent_containers/food/drinks/soda_cans/suicide_act(mob/living/carbon/user)
	user.visible_message("<span class='suicide'><b>[user]</b> is trying to eat \the <b>[src]</b>! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	var/obj/item/trash/can/crushed_can = new /obj/item/trash/can(user.loc)
	crushed_can.icon_state = icon_state
	qdel(src)
	return BRUTELOSS

/obj/item/reagent_containers/food/drinks/soda_cans/attack(mob/M, mob/user)
	if(M == user && !src.reagents.total_volume && user.a_intent == INTENT_HARM && user.zone_selected == BODY_ZONE_HEAD)
		user.visible_message("<span class='warning'><b>[user]</b> давит банку '<b>[src]</b>' об свою голову. Круто!</span>", "<span class='notice'>Вы раздавили банку с '<b>[src]</b>' об свою голову. Круто!</span>")
		playsound(user.loc,'sound/weapons/pierce.ogg', rand(10,50), 1)
		var/obj/item/trash/can/crushed_can = new /obj/item/trash/can(user.loc)
		crushed_can.icon_state = icon_state
		M.dropItemToGround(src)
		M.put_in_active_hand(crushed_can)
		return qdel(src)
	..()

/obj/item/reagent_containers/food/drinks/soda_cans/attack_self(mob/user)
	if(!is_drainable())
		to_chat(user, "Вы открываете \the <b>[src]</b>, дёргая за ключ-кольцо.") //Ahhhhhhhh
		reagents.reagents_holder_flags |= OPENCONTAINER
		playsound(src, "can_open", 50, 1)
		spillable = TRUE
		return
	return ..()

/obj/item/reagent_containers/food/drinks/soda_cans/cola
	name = "Space Cola"
	desc = "Кола. в космосе."
	icon_state = "cola"
	list_reagents = list(/datum/reagent/consumable/space_cola = 30)
	foodtype = SUGAR

/obj/item/reagent_containers/food/drinks/soda_cans/tonic
	name = "T-Borg's tonic water"
	desc = "Хинин имеет странный вкус, но, по крайней мере, он убережет от космической малярии."
	icon_state = "tonic"
	list_reagents = list(/datum/reagent/consumable/tonic = 50)

/obj/item/reagent_containers/food/drinks/soda_cans/sodawater
	name = "soda water"
	desc = "Банка газированной воды. Почему бы не сделать скотч с содовой?"
	icon_state = "sodawater"
	list_reagents = list(/datum/reagent/consumable/sodawater = 50)

/obj/item/reagent_containers/food/drinks/soda_cans/lemon_lime
	name = "orange soda"
	desc = "Вы хотели ОРАНЖЕВЫЙ. Это дало вам Лимонно-лаймовый."
	icon_state = "lemon-lime"
	list_reagents = list(/datum/reagent/consumable/lemon_lime = 30)
	foodtype = FRUIT

/obj/item/reagent_containers/food/drinks/soda_cans/lemon_lime/Initialize(mapload)
	. = ..()
	name = "lemon-lime soda"

/obj/item/reagent_containers/food/drinks/soda_cans/sol_dry
	name = "Sol Dry"
	desc = "Возможно, это поможет вашему животику почувствовать себя лучше. Может быть, нет."
	icon_state = "ginger_ale"
	list_reagents = list(/datum/reagent/consumable/sol_dry = 30)
	foodtype = SUGAR

/obj/item/reagent_containers/food/drinks/soda_cans/space_up
	name = "Space-Up!"
	desc = "Во рту вкус пробоины корпуса."
	icon_state = "space-up"
	list_reagents = list(/datum/reagent/consumable/space_up = 30)
	foodtype = SUGAR | JUNKFOOD

/obj/item/reagent_containers/food/drinks/soda_cans/starkist
	name = "Star-kist"
	desc = "Вкус звезды в жидком виде. И немного тунца...?"
	icon_state = "starkist"
	list_reagents = list(/datum/reagent/consumable/space_cola = 15, /datum/reagent/consumable/orangejuice = 15)
	foodtype = SUGAR | FRUIT | JUNKFOOD

/obj/item/reagent_containers/food/drinks/soda_cans/space_mountain_wind
	name = "Space Mountain Wind"
	desc = "Дует сквозь тебя, как космический ветер."
	icon_state = "space_mountain_wind"
	list_reagents = list(/datum/reagent/consumable/spacemountainwind = 30)
	foodtype = SUGAR | JUNKFOOD

/obj/item/reagent_containers/food/drinks/soda_cans/thirteenloko
	name = "Thirteen Loko"
	desc = "Директор по маркетингу сообщил членам экипажа, что употребление «Тринадцати Локо» может привести к судорогам, слепоте, опьянению или даже смерти. Пожалуйста, пейте ответственно."
	icon_state = "thirteen_loko"
	list_reagents = list(/datum/reagent/consumable/ethanol/thirteenloko = 30)
	foodtype = SUGAR | JUNKFOOD

/obj/item/reagent_containers/food/drinks/soda_cans/dr_gibb
	name = "Dr. Gibb"
	desc = "Восхитительная смесь 42 различных вкусов."
	icon_state = "dr_gibb"
	list_reagents = list(/datum/reagent/consumable/dr_gibb = 30)
	foodtype = SUGAR | JUNKFOOD

/obj/item/reagent_containers/food/drinks/soda_cans/pwr_game
	name = "Pwr Game"
	desc = "Единственный напиток с PWR, которого жаждут настоящие геймеры."
	icon_state = "purple_can"
	list_reagents = list(/datum/reagent/consumable/pwr_game = 30)

/obj/item/reagent_containers/food/drinks/soda_cans/shamblers
	name = "Shambler's juice"
	desc = "~Налей мне немного сока этого шарлатана!~"
	icon_state = "shamblers"
	list_reagents = list(/datum/reagent/consumable/shamblers = 30)
	foodtype = SUGAR | JUNKFOOD

/obj/item/reagent_containers/food/drinks/soda_cans/buzz_fuzz
	name = "Buzz Fuzz"
	desc = "Родственный напиток сока Шамблера! В нем используется настоящий мед, что делает его напитком мечты сладкоежек. Слоган гласит: «Улей вкуса», а также есть надпись о том, насколько он вызывает привыкание."
	icon_state = "honeysoda_can"
	list_reagents = list(/datum/reagent/consumable/buzz_fuzz = 30)
	foodtype = SUGAR | JUNKFOOD

/obj/item/reagent_containers/food/drinks/soda_cans/grey_bull
	name = "Grey Bull"
	desc = "Серый Бык, он дает тебе перчатки!"
	icon_state = "energy_drink"
	list_reagents = list(/datum/reagent/consumable/grey_bull = 20)
	foodtype = SUGAR | JUNKFOOD

/obj/item/reagent_containers/food/drinks/soda_cans/air
	name = "canned air"
	desc = "Дефицита воздуха нет. Не пейте."
	icon_state = "air"
	list_reagents = list(/datum/reagent/nitrogen = 24, /datum/reagent/oxygen = 6)

/obj/item/reagent_containers/food/drinks/soda_cans/monkey_energy
	name = "Monkey Energy"
	desc = "Развяжите обезьяну!"
	icon_state = "monkey_energy"
	list_reagents = list(/datum/reagent/consumable/monkey_energy = 50)
	foodtype = SUGAR | JUNKFOOD

/obj/item/reagent_containers/food/drinks/dwarf_mug //dwarf family heirloom (just a cup that always has the manly dorf icon!)
	name = "ale mug"
	desc = "Старая испачканная кружка, используемая для наполнения дварфийским элем."
	icon_state = "manlydorfglass"
	isGlass = FALSE //it's a wooden mug!

/obj/item/reagent_containers/food/drinks/coffee_cup
	name = "Coffee Cup"
	desc = "Пластиковый кофейный стаканчик, изготовленный методом термоформования. Теоретически можно использовать для других горячих напитков, если вы любите приключения."
	icon = 'icons/obj/drinks.dmi'
	icon_state = "coffee_cup_e"
	base_icon_state = "coffee_cup"
	possible_transfer_amounts = list(10)
	volume = 30
	spillable = TRUE
	isGlass = FALSE

/obj/item/reagent_containers/food/drinks/coffee_cup/update_icon_state()
	icon_state = reagents.total_volume ? base_icon_state : "[base_icon_state]_e"
	return ..()
