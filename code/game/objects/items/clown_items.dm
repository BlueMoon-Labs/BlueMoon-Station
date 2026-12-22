/* Clown Items
 * Contains:
 *		Soap
 *		Bike Horns
 *		Air Horns
 *		Canned Laughter
 */

/*
 * Soap
 */

/obj/item/soap
	name = "soap"
	desc = "Дешевый кусок мыла. Не пахнет."
	gender = PLURAL
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "soap"
	lefthand_file = 'icons/mob/inhands/equipment/custodial_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/custodial_righthand.dmi'
	w_class = WEIGHT_CLASS_TINY
	item_flags = NOBLUDGEON
	throwforce = 0
	throw_speed = 3
	throw_range = 7
	grind_results = list(/datum/reagent/lye = 10)
	var/cleanspeed = 50 //slower than mop
	var/foam_bubbles = 3 // сколько пузырей пены появляется вокруг намыливаемой куклы
	force_string = "robust... against germs"

/obj/item/soap/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/slippery, 80)

// BLUEMOON ADD START - дополнительное описание
/obj/item/soap/examine(user, distance)
	. = ..()
	. += span_info("Мылом можно в том числе убирать надписи с частей тела, оставленные ручкой, и оттирать лак с ногтей, если намыливать руку.") // рассказываем о механиках через описания
// BLUEMOON ADD END

/obj/item/soap/nanotrasen
	desc = "Кусок мыла марки НаноТрейзен. Пахнет плазмой."
	icon_state = "soapnt"

/obj/item/soap/homemade
	desc = "Домашнее мыло. Пахнет... ну...."
	icon_state = "soapgibs"
	cleanspeed = 45 // a little faster to reward chemists for going to the effort

/obj/item/soap/deluxe
	desc = "Роскошный кусок мыла марки Waffle Co. Запах высококлассной роскоши."
	icon_state = "soapdeluxe"
	cleanspeed = 40 //same speed as mop because deluxe -- captain gets one of these

/obj/item/soap/syndie
	desc = "Ненадежный кусок мыла, изготовленный из сильных химических веществ, которые быстрее растворяют кровь."
	icon_state = "soapsyndie"
	cleanspeed = 10 //much faster than mop so it is useful for traitors who want to clean crime scenes

/obj/item/soap/shampoo
	name = "shampoo"
	desc = "Бутылка шампуня. Намыливает волосы куда пышнее обычного мыла — вокруг головы поднимается целый облачный венок из пены и пузырей."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle"
	color = "#bfe3ff"
	cleanspeed = 35
	foam_bubbles = 6

/obj/item/soap/shower_gel
	name = "shower gel"
	desc = "Бутылка геля для душа. Мягко очищает кожу и даёт густую приятную пену при мытье под душем."
	icon = 'icons/obj/chemical.dmi'
	icon_state = "bottle"
	color = "#ffd9ec"
	cleanspeed = 32
	foam_bubbles = 5

/obj/item/bath_whisk
	name = "bath whisk"
	desc = "Веник из берёзовых ветвей для парной. Попарьте им человека — поднимется жаркий пар, кожа покраснеет, а настроение заметно улучшится."
	icon = 'modular_bluemoon/icons/obj/bath_whisk.dmi'
	icon_state = "bath_whisk"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/bath_whisk_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/bath_whisk_righthand.dmi'
	w_class = WEIGHT_CLASS_NORMAL
	force = 5
	throwforce = 5
	attack_verb_continuous = list("хлещет веником", "похлопывает веником")
	attack_verb_simple = list("хлещет веником", "похлопывает веником")
	resistance_flags = FLAMMABLE

/obj/item/bath_whisk/attack(mob/living/carbon/target, mob/living/carbon/user)
	if(!ishuman(target))
		return ..()
	target.visible_message(span_notice("[user] начинает хлестать [target] банным веником, поднимая пар!"), span_notice("[user] начинает хлестать вас банным веником! Пар так и валит..."))
	for(var/i in 1 to 3)
		new /obj/effect/particle_effect/steam(get_turf(target))
	if(do_after(user, 3 SECONDS, target))
		SEND_SIGNAL(target, COMSIG_ADD_MOOD_EVENT, "bath_whisk", /datum/mood_event/bath_whisk)
		target.visible_message(span_notice("[user] заканчивает парить [target] банным веником."), span_notice("После банного веника тепло и бодро!"))
	return TRUE

/obj/item/soap/suicide_act(mob/user)
	user.say(";FFFFFFFFFFFFFFFFUUUUUUUDGE!!", forced="soap suicide")
	user.visible_message("<span class='suicide'>[user] lifts [src] to [user.ru_ego()] mouth and gnaws on it furiously, producing a thick froth! [user.ru_who(TRUE)]'ll never get that BB gun now!</span>")
	new /obj/effect/particle_effect/foam(loc)
	return (TOXLOSS)

// BLUEMOON ADD START - введено мытье отдельных частей тела, чтобы смывать с них надписи
/obj/item/soap/proc/clean_human(mob/living/carbon/human/target, mob/living/user, tongue)
	var/scrub_zone = user.zone_selected
	var/target_limb = zone2body_parts_covered_complicated(scrub_zone)
	if(!target_limb)
		to_chat(user, span_warning("Вы должны выбрать часть тела чтобы её намыть!"))
		return FALSE

	var/list/items_on_target = list()
	items_on_target = target.get_equipped_items()
	var/scrub_nails = !tongue && can_scrub_nail_polish(target, scrub_zone)

	for(var/A in items_on_target)
		var/obj/item/worn_clothes = A
		if(worn_clothes.body_parts_covered & target_limb)
			if(scrub_nails)
				return scrub_nail_polish(target, user, scrub_zone)
			to_chat(user, span_warning("Часть тела, что вы пытались намылить на [target], сейчас закрыта одеждой."))
			return FALSE

	if(!tongue)
		spawn_soap_foam(target, 6 SECONDS, foam_bubbles)

	var/try_to_clean_genitals = FALSE
	switch(user.zone_selected)
		if(BODY_ZONE_PRECISE_MOUTH)
			if(!tongue)
				target.visible_message(span_warning("[user] начинает намывать рот [target] при помощи [src.name]!"), span_danger("[user] начинает намывать ваш рот при помощи [src.name]! ЭТО УЖАСНО!"))
			else
				target.visible_message(span_warning("[user] начинает вылизать губы [target]!"), span_lewd("[user] начинает вылизывать ваши губы! ЭТо... странно?"))
			if(!do_after(user, 4 SECONDS, target))
				return FALSE
			if(!tongue)
				target.visible_message(span_notice("[user] заканчивает намыливать рот [target] при помощи [src.name]!"), span_danger("[user] заканчивает намыливать ваш рот при помощи [src.name]! ЭТО УЖАСНО!"))
			else
				target.visible_message(span_notice("[user] заканчивает вылизывать губы [target]!"), span_lewd("[user] заканчивает вылизывать ваши губы!"))
			target.lip_style = null //removes lipstick
			target.update_body()
			return TRUE
		if(BODY_ZONE_PRECISE_EYES)
			target_limb = BODY_ZONE_HEAD
		if(BODY_ZONE_PRECISE_GROIN, BODY_ZONE_CHEST) // технически, у моба нет органа таза на момент написания
			target_limb = BODY_ZONE_CHEST
			try_to_clean_genitals = TRUE
		else
			target_limb = user.zone_selected

	var/obj/item/bodypart/affected = target.get_bodypart(target_limb)

	if(try_to_clean_genitals)
		if(user.zone_selected == BODY_ZONE_PRECISE_GROIN) // механически, моется не таз, а грудь
			target.visible_message(span_lewd("[user] начинает намывать пах [target] [tongue ? "своим языком" : "при помощи [name]"], беря в учёт и чужие гениталии."), span_lewd("[user] начинает намывать ваш пах при помощи [tongue ? "языка" : name]... И заодно ваши гениталии."))
		else
			target.visible_message(span_lewd("[user] начинает намывать туловище [target] [tongue ? "своим языком" : "при помощи [name]"], беря в учёт и интимные части тела."), span_lewd("[user] начинает намывать вашу грудь [tongue ? "своим языком" : "при помощи [name]"]... Как и заодно интимные части тела."))
	else
		target.visible_message(span_notice("[user] начинает намывать [affected.ru_name_y] [target] [tongue ? "своим языком" : "при помощи [name]"]!"), span_notice("[user] начинает намывать вашу [affected.ru_name_y] [tongue ? "своим языком" : "при помощи [name]"]!"))

	if(do_after(user, 4 SECONDS, target))
		target.remove_atom_colour(WASHABLE_COLOUR_PRIORITY)
		target.clean_blood()
		target.clear_fingerprints()
		SEND_SIGNAL(target, COMSIG_COMPONENT_CLEAN_ACT, CLEAN_MEDIUM)
		target.wash_cream()
		target.wash_cum()
		if(affected)
			affected.writtentext = ""
		if(scrub_nails && can_scrub_nail_polish(target, scrub_zone) && target.remove_nail_polish())
			target.visible_message(span_notice("[user] оттирает лак с ногтей [target]."), span_notice("С ваших ногтей оттёрт лак."))
		if(try_to_clean_genitals)
			for(var/obj/item/organ/genital/G in target.internal_organs)
				if(G.writtentext && G.is_exposed() && G.zone == user.zone_selected)
					G.writtentext = ""
			if(user.zone_selected == BODY_ZONE_PRECISE_GROIN)
				target.visible_message(span_lewd("[user] вымывает пах [target]!... беря в учёт и чужие гениталии."), span_lewd("[user] вымывает ваш пах, беря в учёт и гениталии."))
			else
				target.visible_message(span_lewd("[user] вымывает туловище [target]!... беря в учёт и интимные части тела."), span_lewd("[user] вымывает ваше туловище, беря в учёт и интимные части тела."))
		else if(user.zone_selected == BODY_ZONE_HEAD && tongue)
			user.visible_message(span_warning("[user] нежно облизывает лицо [target]!"), span_notice("Вы нежно облизываете лицо [target]!"))
		else
			target.visible_message(span_notice("[user] вымывает [affected.ru_name_y] [target]!"), span_notice("[user] вымывает вашу [affected.ru_name_y]!"))
		return TRUE
	return FALSE

/// Лак оттирается мылом по руке, если кисть открыта, даже когда рукав закрывает саму руку.
/obj/item/soap/proc/can_scrub_nail_polish(mob/living/carbon/human/target, zone)
	if(!target.nail_style || !target.get_bodypart(zone))
		return FALSE
	switch(zone)
		if(BODY_ZONE_L_ARM)
			return !target.nail_polish_hands_covered(HAND_LEFT)
		if(BODY_ZONE_R_ARM)
			return !target.nail_polish_hands_covered(HAND_RIGHT)
	return FALSE

/obj/item/soap/proc/scrub_nail_polish(mob/living/carbon/human/target, mob/living/user, zone)
	target.visible_message(span_notice("[user] начинает оттирать лак с ногтей [target] при помощи [name]."), span_notice("[user] начинает оттирать лак с ваших ногтей при помощи [name]."))
	if(!do_after(user, NAIL_POLISH_SCRUB_TIME, target))
		return FALSE
	if(!can_scrub_nail_polish(target, zone) || !target.remove_nail_polish())
		return FALSE
	target.visible_message(span_notice("[user] оттирает лак с ногтей [target]."), span_notice("С ваших ногтей оттёрт лак."))
	return TRUE
// BLUEMOON ADD END

/obj/item/soap/afterattack(atom/target, mob/user, proximity)
	. = ..()
	if(!proximity || !check_allowed_items(target, target_self = TRUE))
		return
	//I couldn't feasibly  fix the overlay bugs caused by cleaning items we are wearing.
	//So this is a workaround. This also makes more sense from an IC standpoint. ~Carn
	if(user.client && ((target in user.client.screen) && !user.is_holding(target)))
		to_chat(user, "<span class='warning'>You need to take that [target.name] off before cleaning it!</span>")
	else if(istype(target, /obj/effect/decal/cleanable))
		user.visible_message("[user] begins to scrub \the [target.name] out with [src].", "<span class='warning'>You begin to scrub \the [target.name] out with [src]...</span>")
		if(do_after(user, src.cleanspeed, target = target))
			to_chat(user, "<span class='notice'>You scrub \the [target.name] out.</span>")
			qdel(target)
			econ_note_cleaning(user)
	else if(ishuman(target))
		clean_human(target, user)
	else if(istype(target, /obj/structure/window))
		user.visible_message("[user] begins to clean \the [target.name] with [src]...", "<span class='notice'>You begin to clean \the [target.name] with [src]...</span>")
		if(do_after(user, src.cleanspeed, target = target))
			to_chat(user, "<span class='notice'>You clean \the [target.name].</span>")
			target.remove_atom_colour(WASHABLE_COLOUR_PRIORITY)
			target.set_opacity(initial(target.opacity))
			target.clear_fingerprints()
	else
		user.visible_message("[user] begins to clean \the [target.name] with [src]...", "<span class='notice'>You begin to clean \the [target.name] with [src]...</span>")
		if(do_after(user, src.cleanspeed, target = target))
			to_chat(user, "<span class='notice'>You clean \the [target.name].</span>")
			var/obj/effect/decal/cleanable/C = locate() in target
			if(C)
				econ_note_cleaning(user)
			qdel(C)
			target.remove_atom_colour(WASHABLE_COLOUR_PRIORITY)
			target.clean_blood()
			target.clear_fingerprints()
			SEND_SIGNAL(target, COMSIG_COMPONENT_CLEAN_ACT, CLEAN_MEDIUM)
			target.wash_cream()
			target.wash_cum() //sandstorm edit
	return


/*
 * Bike Horns
 */

/obj/item/bikehorn
	name = "bike horn"
	desc = "Звуковой сигнал от велосипеда."
	icon = 'icons/obj/items_and_weapons.dmi'
	icon_state = "bike_horn"
	item_state = "bike_horn"
	lefthand_file = 'icons/mob/inhands/equipment/horns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/equipment/horns_righthand.dmi'
	throwforce = 0
	hitsound = null //To prevent tap.ogg playing, as the item lacks of force
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 3
	throw_range = 7
	attack_verb = list("HONKED")
	var/moodlet = "honk" //used to define which kind of moodlet is added to the honked target
	var/list/honksounds = list('sound/items/bikehorn.ogg' = 1)

/obj/item/bikehorn/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/squeak, honksounds, 50)
	RegisterSignal(src, COMSIG_ITEM_ATTACK_SELF, PROC_REF(sound_false_note))

/obj/item/bikehorn/proc/sound_false_note(datum/source, mob/user)
	SIGNAL_HANDLER
	heretic_dance_false_note(get_turf(src))

/obj/item/bikehorn/attack(mob/living/carbon/M, mob/living/carbon/user)
	SEND_SIGNAL(M, COMSIG_ADD_MOOD_EVENT, moodlet, /datum/mood_event/honk)
	return ..()

/obj/item/bikehorn/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] solemnly points the horn at [user.ru_ego()] temple! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	playsound(src, pickweight(honksounds), 50, 1)
	return (BRUTELOSS)

//air horn
/obj/item/bikehorn/airhorn
	name = "air horn"
	desc = "Блин, сынок, где ты это нашел?"
	icon_state = "air_horn"
	honksounds = list('sound/items/airhorn2.ogg' = 1)

//golden bikehorn
/obj/item/bikehorn/golden
	name = "golden bike horn"
	desc = "Золотой? Очевидно, он сделан из банана! Сигнал!"
	icon_state = "gold_horn"
	item_state = "gold_horn"
	var/flip_cooldown = 0

/obj/item/bikehorn/golden/attack()
	if(flip_cooldown < world.time)
		flip_mobs()
	return ..()

/obj/item/bikehorn/golden/attack_self(mob/user)
	if(flip_cooldown < world.time)
		flip_mobs()
	..()

/obj/item/bikehorn/golden/proc/flip_mobs(mob/living/carbon/M, mob/user)
	var/turf/T = get_turf(src)
	for(M in ohearers(7, T))
		if(ishuman(M) && M.can_hear())
			var/mob/living/carbon/human/H = M
			if(istype(H.ears, /obj/item/clothing/ears/earmuffs))
				continue
		M.emote("flip")
	flip_cooldown = world.time + 7

/obj/item/bikehorn/silver
	name = "silver bike horn"
	desc = "Блестящий велосипедный рожок, изготовленный вручную в ремесленных мастерских Марса, с превосходной резиновой колбой, армированной кевларом, прикрепленной к полированному пластиковому язычковому рожку."
	attack_verb = list("elegantly HONKED")
	icon_state = "silverhorn"

/obj/item/bikehorn/bluespacehonker
	name = "bluespace bike horn"
	desc = "Обычный велосипедный гудок синего цвета с блюспейсовой пылью, удерживаемой в язычковом рожке, что позволяет глупо гудеть сквозь пространство и время, в вашем детстве."
	attack_verb = list("HONKED in bluespace", "HONKED", "quantumly HONKED")
	icon_state = "bluespacehonker"
	moodlet = "bshonk"

//canned laughter
/obj/item/reagent_containers/food/drinks/soda_cans/canned_laughter
	name = "Canned Laughter"
	desc = "Просто глядя на это, хочется хихикать."
	icon_state = "laughter"
	list_reagents = list(/datum/reagent/consumable/laughter = 50)
