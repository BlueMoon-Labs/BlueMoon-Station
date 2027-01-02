#define NATURAL_CLAW_FORCE 11
#define NATURAL_CLAW_MIN_FORCE 6
#define NATURAL_CLAW_DULL_OBJECT_CHANCE 30
#define NATURAL_CLAW_DULL_DRESSED_CARBON_CHANCE 25
#define NATURAL_CLAW_DULL_NAKED_CHANCE 0
#define NATURAL_CLAW_DULL_THICK_SUIT_CHANCE 50
#define NATURAL_CLAW_DULL_SIMPLE_MOB_CHANCE 0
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
	set_knife_mode(!knife_mode)

/obj/item/kitchen/knife/claws/proc/set_knife_mode(new_knife_mode)
	knife_mode = new_knife_mode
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
	if(knife_wound_bonus != CANT_WOUND)
		knife_wound_bonus += whetstone.increment
	if(knife_bare_wound_bonus != CANT_WOUND)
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

	var/dullness = 0
	var/being_filed = FALSE

/obj/item/kitchen/knife/claws/natural/ComponentInitialize()
	. = ..()
	RegisterSignal(src, COMSIG_ITEM_MELEE_IMPACT, PROC_REF(on_melee_impact))
	RegisterSignal(src, COMSIG_ITEM_SHARPEN_ACT, PROC_REF(on_whetstone_sharpen))

/obj/item/kitchen/knife/claws/natural/Destroy()
	if(is_fully_dull())
		var/mob/living/carbon/owner = get_claw_owner()
		owner?.update_dull_claws_mood()
	return ..()

/obj/item/kitchen/knife/claws/natural/examine(mob/user)
	. = ..()
	var/wear_range = force + dullness - NATURAL_CLAW_MIN_FORCE
	var/dullness_percent = is_fully_dull() ? 100 : round(100 * dullness / wear_range)
	. += span_boldwarning("Степень затупления когтей: [dullness_percent]%.")

/obj/item/kitchen/knife/claws/natural/attack_self(mob/user)
	if(knife_mode && is_fully_dull())
		to_chat(user, span_warning("Когти слишком тупые, чтобы переключиться в режим кусачек."))
		return
	..()
	to_chat(user, span_notice(knife_mode ? "Вы выпускаете когти для боя." : "Вы втягиваете когти для более точной работы."))

/obj/item/kitchen/knife/claws/natural/attackby(obj/item/weapon, mob/user, params)
	if(!istype(weapon, /obj/item/sharpener))
		return ..()

	var/previous_knife_force = knife_force
	var/was_fully_dull = is_fully_dull()
	. = ..()
	if(knife_force != previous_knife_force)
		wound_bonus = knife_wound_bonus
		bare_wound_bonus = knife_bare_wound_bonus
		restore_claw_sharpness(was_fully_dull)

/obj/item/kitchen/knife/claws/natural/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(iscarbon(user) && is_fully_dull() && !HAS_TRAIT_FROM(src, TRAIT_NODROP, IMPLANT_NODROP))
		var/mob/living/carbon/holder = user
		holder.update_dull_claws_mood()

/obj/item/kitchen/knife/claws/natural/dropped(mob/user, silent = FALSE)
	. = ..()
	if(iscarbon(user) && is_fully_dull() && !HAS_TRAIT_FROM(src, TRAIT_NODROP, IMPLANT_NODROP))
		var/mob/living/carbon/holder = user
		holder.update_dull_claws_mood()

/obj/item/kitchen/knife/claws/natural/proc/is_fully_dull()
	return force <= NATURAL_CLAW_MIN_FORCE

/obj/item/kitchen/knife/claws/natural/proc/get_claw_owner()
	if(iscarbon(loc))
		return loc
	var/obj/item/organ/cyberimp/arm/claws/implant = loc
	if(istype(implant))
		return implant.owner

/obj/item/kitchen/knife/claws/natural/proc/change_dullness(amount)
	var/previous_force = force
	force = max(NATURAL_CLAW_MIN_FORCE, force - amount)
	dullness = max(0, dullness + previous_force - force)
	update_dull_claw_state(previous_force <= NATURAL_CLAW_MIN_FORCE)

/obj/item/kitchen/knife/claws/natural/proc/restore_claw_sharpness(was_fully_dull)
	dullness = 0
	force = knife_force
	update_dull_claw_state(was_fully_dull)

/obj/item/kitchen/knife/claws/natural/proc/update_dull_claw_state(was_fully_dull)
	var/fully_dull = is_fully_dull()
	if(was_fully_dull == fully_dull)
		return
	if(fully_dull && !knife_mode)
		set_knife_mode(TRUE)
	var/mob/living/carbon/owner = get_claw_owner()
	owner?.update_dull_claws_mood()

/obj/item/kitchen/knife/claws/natural/proc/on_melee_impact(datum/source, atom/target, mob/living/user)
	SIGNAL_HANDLER
	if(is_fully_dull())
		return

	var/dull_chance
	if(iscarbon(target))
		var/mob/living/carbon/C = target
		var/obj/item/clothing/suit = astype(C.get_item_by_slot(ITEM_SLOT_OCLOTHING))
		if(suit && (suit.clothing_flags & THICKMATERIAL))
			dull_chance = NATURAL_CLAW_DULL_THICK_SUIT_CHANCE
		else if(suit || C.get_item_by_slot(ITEM_SLOT_ICLOTHING))
			dull_chance = NATURAL_CLAW_DULL_DRESSED_CARBON_CHANCE
		else
			dull_chance = NATURAL_CLAW_DULL_NAKED_CHANCE
	else if(isanimal(target))
		dull_chance = NATURAL_CLAW_DULL_SIMPLE_MOB_CHANCE
	else
		dull_chance = NATURAL_CLAW_DULL_OBJECT_CHANCE

	if(dull_chance && prob(dull_chance))
		var/was_cutting = !knife_mode
		change_dullness(1)
		if(was_cutting && knife_mode)
			to_chat(user, span_boldwarning("Ваши когти слишком затупились!"))
		else
			to_chat(user, span_warning("Ваши когти затупились!"))

/obj/item/kitchen/knife/claws/natural/proc/on_whetstone_sharpen(datum/source, amount, maximum)
	SIGNAL_HANDLER
	if(knife_force > initial(knife_force))
		return COMPONENT_BLOCK_SHARPEN_ALREADY
	if(knife_force >= maximum)
		return COMPONENT_BLOCK_SHARPEN_MAXED
	knife_force = min(knife_force + amount, maximum)
	restore_claw_sharpness(is_fully_dull())
	return COMPONENT_BLOCK_SHARPEN_APPLIED

/obj/item/kitchen/knife/claws/natural/proc/can_be_filed(obj/item/nail_file/file, mob/user, started_with_client)
	if(QDELETED(src) || QDELETED(file) || QDELETED(user) || (started_with_client && !user.client))
		return FALSE
	if(user.get_active_held_item() != file || user.incapacitated())
		return FALSE
	if(ismob(loc))
		var/mob/holder = loc
		return holder.is_holding(src) && (holder == user || holder.Adjacent(user))
	return isturf(loc) && Adjacent(user)

/obj/item/kitchen/knife/claws/natural/proc/file_claws(obj/item/nail_file/file, mob/user)
	var/started_with_client = !!user?.client
	if(!can_be_filed(file, user, started_with_client))
		return
	if(being_filed)
		to_chat(user, span_warning("Эти когти уже подпиливают."))
		return
	if(!dullness)
		to_chat(user, span_notice("Эти когти уже полностью заточены."))
		return

	being_filed = TRUE
	to_chat(user, span_notice("Вы начинаете подпиливать когти."))
	var/datum/callback/checks = CALLBACK(src, PROC_REF(can_be_filed), file, user, started_with_client)
	while(dullness && do_after(user, 1 SECONDS, src, extra_checks = checks, progress_loc = user) && can_be_filed(file, user, started_with_client))
		if(dullness)
			change_dullness(-min(1, dullness))
	qdel(checks)
	if(QDELETED(src))
		return
	being_filed = FALSE
	if(!dullness && !QDELETED(user))
		to_chat(user, span_notice("Когти снова полностью заточены."))

/mob/living/carbon/proc/update_dull_claws_mood()
	if(QDELETED(src))
		return
	for(var/obj/item/organ/cyberimp/arm/claws/module in internal_organs)
		if(!QDELETED(module) && module.has_dull_claws())
			SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "dull_claws", /datum/mood_event/dull_claws)
			return
	for(var/obj/item/kitchen/knife/claws/natural/claws in held_items)
		if(!QDELETED(claws) && claws.is_fully_dull())
			SEND_SIGNAL(src, COMSIG_ADD_MOOD_EVENT, "dull_claws", /datum/mood_event/dull_claws)
			return
	SEND_SIGNAL(src, COMSIG_CLEAR_MOOD_EVENT, "dull_claws")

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
#undef NATURAL_CLAW_MIN_FORCE
#undef NATURAL_CLAW_DULL_OBJECT_CHANCE
#undef NATURAL_CLAW_DULL_DRESSED_CARBON_CHANCE
#undef NATURAL_CLAW_DULL_NAKED_CHANCE
#undef NATURAL_CLAW_DULL_THICK_SUIT_CHANCE
#undef NATURAL_CLAW_DULL_SIMPLE_MOB_CHANCE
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

/datum/body_modification/organ_cyberimp_arm_razor_claws
	item_type = /obj/item/organ/cyberimp/arm/razor_claws
	implant = list("id" = "razor_claws", "label" = "Выдвижные когти", "desc" = "Пара выдвижных когтей из лёгкого сплава: при выборе в редакторе имплант получают обе руки.", "cost" = 3, "path" = /obj/item/organ/cyberimp/arm/razor_claws, "additional_items" = list(/obj/item/organ/cyberimp/arm/razor_claws/left), "slots" = list(ORGAN_SLOT_LEFT_ARM_AUG = BODY_ZONE_L_ARM, ORGAN_SLOT_RIGHT_ARM_AUG = BODY_ZONE_R_ARM))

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

/obj/item/organ/cyberimp/arm/claws/Insert(mob/living/carbon/M, special = FALSE, drop_if_replaced = TRUE)
	. = ..()
	if(owner && owner == M && has_dull_claws())
		M.update_dull_claws_mood()

/obj/item/organ/cyberimp/arm/claws/Remove(special = FALSE)
	var/mob/living/carbon/previous_owner = owner
	. = ..()
	previous_owner?.update_dull_claws_mood()

/obj/item/organ/cyberimp/arm/claws/proc/has_dull_claws()
	for(var/obj/item/kitchen/knife/claws/natural/claws in items_list)
		if(!QDELETED(claws) && claws.is_fully_dull())
			return TRUE
	return FALSE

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

// ============================================================================
// 							Пилочка для ногтей
// ============================================================================

/obj/item/nail_file
	name = "nail file"
	desc = "Пилка для заточки когтей. Держите свои коготочки в порядке."
	icon = 'icons/obj/nail_file.dmi'
	icon_state = "purple"
	w_class = WEIGHT_CLASS_TINY
	item_flags = NOBLUDGEON
	custom_materials = list(/datum/material/iron = 30)

/obj/item/nail_file/Initialize(mapload)
	icon_state = pick(cached_icon_states(icon))
	return ..()

/obj/item/nail_file/attack_self(mob/user)
	var/obj/item/kitchen/knife/claws/natural/claws = user.get_inactive_held_item()
	if(!istype(claws))
		to_chat(user, span_notice("Выпустите когти на другой руке, чтобы подпилить их."))
		return
	claws.file_claws(src, user)

/obj/item/nail_file/pre_attack(atom/A, mob/living/user, params, attackchain_flags, damage_multiplier)
	var/obj/item/kitchen/knife/claws/natural/claws = A
	if(!istype(claws))
		return ..()
	claws.file_claws(src, user)
	return STOP_ATTACK_PROC_CHAIN
