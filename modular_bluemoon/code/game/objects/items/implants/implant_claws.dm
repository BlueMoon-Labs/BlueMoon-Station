#define NATURAL_CLAW_FORCE 11
#define NATURAL_CLAW_WOUND_BONUS CANT_WOUND
#define NATURAL_CLAW_BARE_WOUND_BONUS CANT_WOUND
#define RAZOR_CLAW_FORCE 15
#define RAZOR_CLAW_WOUND_BONUS 5
#define RAZOR_CLAW_BARE_WOUND_BONUS 5

// Общий тип для врождённых и имплантированных когтей.
/obj/item/kitchen/knife/claws
	name = "Claws"
	desc = "Выдвижные когти с боевым и точным режимами."
	icon = 'modular_bluemoon/icons/mob/actions/razorclaws.dmi'
	icon_state = "wolverine"
	item_state = "wolverine"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/items/razorclaws_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/items/razorclaws_righthand.dmi'
	flags_1 = NONE
	force = NATURAL_CLAW_FORCE
	attack_verb = list("slashed", "sliced", "cut", "clawed", "ripped")
	sharpness = SHARP_EDGED
	armor_type = /datum/armor/fireproof_and_acidproof_misc
	wound_bonus = NATURAL_CLAW_WOUND_BONUS
	bare_wound_bonus = NATURAL_CLAW_BARE_WOUND_BONUS
	toolspeed = 1

	var/knife_mode = TRUE
	var/knife_force = NATURAL_CLAW_FORCE
	var/knife_wound_bonus = NATURAL_CLAW_WOUND_BONUS
	var/knife_bare_wound_bonus = NATURAL_CLAW_BARE_WOUND_BONUS

/obj/item/kitchen/knife/claws/ComponentInitialize()
	. = ..()
	AddElement(/datum/element/ambidextria_attack, /obj/item/kitchen/knife/claws)

/obj/item/kitchen/knife/claws/attack_self(mob/user)
	knife_mode = !knife_mode
	tool_behaviour = knife_mode ? TOOL_KNIFE : TOOL_WIRECUTTER
	icon_state = knife_mode ? initial(icon_state) : "precision_[initial(icon_state)]"
	item_state = knife_mode ? initial(item_state) : "precision_[initial(item_state)]"

	if(ismob(loc))
		var/mob/holder = loc
		holder.update_inv_hands()

/obj/item/kitchen/knife/claws/attackby(obj/item/weapon, mob/user, params)
	if(!istype(weapon, /obj/item/sharpener))
		return ..()

	var/obj/item/sharpener/whetstone = weapon
	if(whetstone.used)
		to_chat(user, span_warning("Точильный камень слишком изношен для повторного использования!"))
		return TRUE

	if(knife_force > initial(knife_force))
		to_chat(user, span_warning("[capitalize(src.name)] уже затачивались ранее. Дальнейшая заточка невозможна!"))
		return TRUE

	if(knife_force >= whetstone.max)
		to_chat(user, span_warning("[capitalize(src.name)] слишком мощные для дальнейшей заточки!"))
		return TRUE

	knife_force = clamp(knife_force + whetstone.increment, 0, whetstone.max)
	knife_wound_bonus += whetstone.increment
	knife_bare_wound_bonus += whetstone.increment
	armour_penetration = max(armour_penetration, MELEE_AP_COMBAT)

	if(knife_mode)
		force = knife_force
		wound_bonus = knife_wound_bonus
		bare_wound_bonus = knife_bare_wound_bonus

	name = "[whetstone.prefix] [initial(name)]"
	desc += "\n\n" + span_warning("После заточки когти стали ещё опаснее.")

	user.visible_message(
		span_notice("[user] затачивает [src] с помощью [whetstone]!"),
		span_notice("Вы затачиваете [src], делая их намного более смертоносными, чем раньше.")
	)

	playsound(src, 'sound/items/unsheath.ogg', 25, TRUE)

	whetstone.name = "worn out [initial(whetstone.name)]"
	whetstone.desc = "[initial(whetstone.desc)] Теперь камень изношен."
	whetstone.used = 1
	whetstone.update_icon()

	return TRUE

/obj/item/kitchen/knife/claws/suicide_act(mob/user)
	user.visible_message(span_suicide("[user] разрезает [user.ru_ego()] горло с помощью [src]! Похоже, [user.p_theyre()] пытается совершить самоубийство."))
	return BRUTELOSS

// ============================================================================
// НАТУРАЛЬНЫЕ КОГТИ (для квирка)
// ============================================================================

/obj/item/kitchen/knife/claws/natural
	name = "Retractable claws"
	desc = "У вас есть острые когти, они втягиваются и вытягиваются на ваших кончиках пальцев с помощью ваших же мышц. Довольно опасные если еще и заточить их."
	icon_state = "claw"
	item_state = "claw"

/obj/item/kitchen/knife/claws/natural/attack_self(mob/user)
	..()
	to_chat(user, span_notice(knife_mode ? "Вы выпускаете когти для боя." : "Вы втягиваете когти для более точной работы."))

// ============================================================================
// ИМПЛАНТ ВЕРСИЯ
// ============================================================================

/obj/item/kitchen/knife/claws/razor
	name = "Implanted razor claws"
	desc = "Набор острых втягивающихся когтей, встроенных в кончики пальцев, пять обоюдоострых лезвий гарантированно превратят людей в фарш. Способны переключаться в 'Точный' режим, действуя как кусачки."
	flags_1 = CONDUCT_1
	force = RAZOR_CLAW_FORCE
	w_class = WEIGHT_CLASS_HUGE
	wound_bonus = RAZOR_CLAW_WOUND_BONUS
	bare_wound_bonus = RAZOR_CLAW_BARE_WOUND_BONUS
	item_flags = NEEDS_PERMIT
	knife_force = RAZOR_CLAW_FORCE
	knife_wound_bonus = RAZOR_CLAW_WOUND_BONUS
	knife_bare_wound_bonus = RAZOR_CLAW_BARE_WOUND_BONUS

	var/cutter_force = 5
	var/cutter_wound_bonus = 0
	var/cutter_bare_wound_bonus = 0
	var/emag_force = 25

/obj/item/kitchen/knife/claws/razor/attack_self(mob/user)
	if(obj_flags & EMAGGED)
		to_chat(user, span_warning("Защитные протоколы взломаны. Режим резки проводов недоступен!"))
		return

	playsound(get_turf(user), 'sound/items/change_drill.ogg', 50, TRUE)

	if(knife_mode)
		force = cutter_force
		wound_bonus = cutter_wound_bonus
		bare_wound_bonus = cutter_bare_wound_bonus
		sharpness = SHARP_NONE
		hitsound = 'sound/items/wirecutter.ogg'
		attack_verb = list("pinched", "nipped")
	else
		force = knife_force
		wound_bonus = knife_wound_bonus
		bare_wound_bonus = knife_bare_wound_bonus
		sharpness = initial(sharpness)
		hitsound = initial(hitsound)
		attack_verb = initial(attack_verb)

	..()
	to_chat(user, span_notice(knife_mode ? "Вы переключаете [src] в боевой режим." : "Вы переключаете [src] в точный режим для резки проводов."))

/obj/item/kitchen/knife/claws/razor/attackby(obj/item/weapon, mob/user, params)
	if((obj_flags & EMAGGED) && istype(weapon, /obj/item/sharpener))
		to_chat(user, span_warning("Протоколы безопасности уже взломаны!"))
		return TRUE
	return ..()

/obj/item/kitchen/knife/claws/razor/emag_act()
	. = ..()
	if(obj_flags & EMAGGED)
		return

	obj_flags |= EMAGGED
	knife_mode = TRUE
	tool_behaviour = TOOL_KNIFE
	knife_force = emag_force
	force = emag_force
	knife_wound_bonus = 15
	wound_bonus = 15
	knife_bare_wound_bonus = 15
	bare_wound_bonus = 15
	armour_penetration = MELEE_AP_COMBAT

	icon_state = "wolverine_emag"
	item_state = "wolverine_emag"

	name = "Перегруженные [initial(name)]"
	desc = "[initial(desc)] " + span_warning("Они потрескивают от опасной энергии!")

	var/mob/user = usr
	if(user)
		to_chat(user, span_warning("Вы перегружаете [src]! Защитные ограничители отключены!"))
		log_admin("[key_name(user)] emagged [src] at [AREACOORD(src)]")

	if(ismob(loc))
		var/mob/holder = loc
		holder.update_inv_hands()

#undef NATURAL_CLAW_FORCE
#undef NATURAL_CLAW_WOUND_BONUS
#undef NATURAL_CLAW_BARE_WOUND_BONUS
#undef RAZOR_CLAW_FORCE
#undef RAZOR_CLAW_WOUND_BONUS
#undef RAZOR_CLAW_BARE_WOUND_BONUS





// ============================================================================
//								 ИМПЛАНТЫ
// ============================================================================

/obj/item/organ/cyberimp/arm/razor_claws
	name = "Claws implant"
	desc = "Набор из двух пар острых когтей, созданных из лёгких сплавов. Когда хочешь стать тем самым героем из старых фильмов."
	icon = 'modular_bluemoon/icons/mob/actions/razorclaws.dmi'
	icon_state = "wolverine"
	zone = BODY_ZONE_R_ARM
	holder = /obj/item/kitchen/knife/claws/razor
	// Однорукий имплант: сам по себе не забирает оба слота рук.
	// Редактор персонажа ставит пару — /razor_claws и /razor_claws/left.
	occupies_both_arms = FALSE

/obj/item/organ/cyberimp/arm/razor_claws/ExtendPlaySound(obj/item/I)
	. = ..()
	if(obj_flags & EMAGGED)
		playsound(get_turf(owner), 'sound/items/unsheath.ogg', 100, TRUE)
		playsound(get_turf(owner), 'sound/machines/warning-buzzer.ogg', 35, TRUE)
	else
		playsound(get_turf(owner), 'sound/items/unsheath.ogg', 100, TRUE)

/obj/item/organ/cyberimp/arm/razor_claws/RetractPLaySound()
	// Громкие звуки если имплант взломан
	if(obj_flags & EMAGGED)
		playsound(get_turf(owner), 'sound/items/sheath.ogg', 75, TRUE)
	else
		playsound(get_turf(owner), 'sound/items/sheath.ogg', 50, TRUE)
	return ..()

/obj/item/organ/cyberimp/arm/razor_claws/emag_act()
	. = ..()
	if(obj_flags & EMAGGED)
		return

	obj_flags |= EMAGGED

	for(var/obj/item/I in items_list)
		I.emag_act()

	var/mob/user = usr
	if(user)
		to_chat(user, "<span class='warning'>Вы взламываете [src]! Теперь имплант работает на максимальной мощности и издаёт громкие звуки!</span>")
		log_admin("[key_name(user)] emagged [src] at [AREACOORD(src)]")
		playsound(get_turf(user), 'sound/machines/warning-buzzer.ogg', 50, TRUE)

/obj/item/organ/cyberimp/arm/razor_claws/left
	zone = BODY_ZONE_L_ARM

// ============================================================================
// ИМПЛАНТЫ ДЛЯ КВИРКА (используют натуральные когти)
// ============================================================================

/obj/item/organ/cyberimp/arm/claws
	name = "Retractable claws"
	desc = "У вас есть острые когти, они втягиваются и вытягиваются на ваших кончиках пальцев с помощью ваших же мышц."
	icon = 'modular_bluemoon/icons/mob/actions/razorclaws.dmi'
	icon_state = "claw"
	status = ORGAN_ORGANIC
	organ_flags = NONE
	zone = BODY_ZONE_R_ARM
	holder = /obj/item/kitchen/knife/claws/natural
	// Как и боевые когти, органические однорукие: квирк ставит отдельно левую и правую руки.
	occupies_both_arms = FALSE

/obj/item/organ/cyberimp/arm/claws/emp_act(severity)
	return

// Тихий органический звук вместо механического
/obj/item/organ/cyberimp/arm/claws/ExtendPlaySound(obj/item/I)
	playsound(get_turf(owner), 'sound/items/unsheath.ogg', 5, TRUE)

// Тихий органический звук вместо механического
/obj/item/organ/cyberimp/arm/claws/RetractPLaySound()
	playsound(get_turf(owner), 'sound/items/sheath.ogg', 5, TRUE)

/obj/item/organ/cyberimp/arm/claws/left
	zone = BODY_ZONE_L_ARM
