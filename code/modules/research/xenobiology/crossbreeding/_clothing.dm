/*
Slimecrossing Armor
	Armor added by the slimecrossing system.
	Collected here for clarity.
*/

//Rebreather mask - Chilling Blue
/obj/item/clothing/mask/nobreath
	name = "rebreather mask"
	desc = "Прозрачная полумаска из голубоватой слизи. Позволяет обходиться без воздуха, пока закрывает рот."
	icon_state = "slime"
	item_state = "slime"
	body_parts_covered = NONE
	w_class = WEIGHT_CLASS_SMALL
	gas_transfer_coefficient = 0
	permeability_coefficient = 0.5
	flags_cover = MASKCOVERSMOUTH
	visor_flags_cover = MASKCOVERSMOUTH
	resistance_flags = NONE
	actions_types = list(/datum/action/item_action/adjust)
	mutantrace_variation = STYLE_MUZZLE

/obj/item/clothing/mask/nobreath/attack_self(mob/user)
	adjustmask(user)

/obj/item/clothing/mask/nobreath/AltClick(mob/user)
	. = ..()
	if(. || loc != user || !user.canUseTopic(src, BE_CLOSE, ismonkey(user)))
		return
	return adjustmask(user)

/obj/item/clothing/mask/nobreath/adjustmask(mob/living/user)
	. = ..()
	if(!.)
		return
	var/mob/living/carbon/wearer = astype(loc, /mob/living/carbon)
	if(wearer?.wear_mask == src)
		set_rebreathing(wearer, !mask_adjusted)

/obj/item/clothing/mask/nobreath/equipped(mob/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_MASK && !mask_adjusted && iscarbon(user))
		set_rebreathing(user, TRUE)

/obj/item/clothing/mask/nobreath/dropped(mob/user)
	. = ..()
	if(iscarbon(user))
		set_rebreathing(user, FALSE)

/obj/item/clothing/mask/nobreath/proc/set_rebreathing(mob/living/carbon/user, enabled)
	var/trait_source = "breathmask_[REF(src)]"
	if(enabled)
		ADD_TRAIT(user, TRAIT_NOBREATH, trait_source)
		user.failed_last_breath = FALSE
		user.clear_alert("not_enough_oxy")
		user.apply_status_effect(/datum/status_effect/rebreathing)
	else if(HAS_TRAIT_FROM(user, TRAIT_NOBREATH, trait_source))
		REMOVE_TRAIT(user, TRAIT_NOBREATH, trait_source)
		user.remove_status_effect(/datum/status_effect/rebreathing)

/obj/item/clothing/glasses/prism_glasses
	name = "prism glasses"
	desc = "Линзы словно слегка светятся и отражают свет ослепительными переливами."
	icon = 'icons/obj/slimecrossing.dmi'
	icon_state = "prismglasses"
	actions_types = list(/datum/action/item_action/change_prism_colour, /datum/action/item_action/place_light_prism)
	var/glasses_color = "#FFFFFF"

/obj/item/clothing/glasses/prism_glasses/item_action_slot_check(slot)
	if(slot == ITEM_SLOT_EYES)
		return TRUE

/obj/structure/light_prism
	name = "light prism"
	desc = "Сияющий кристалл полутвердого света. Выглядит хрупким."
	icon = 'icons/obj/slimecrossing.dmi'
	icon_state = "lightprism"
	density = FALSE
	anchored = TRUE
	max_integrity = 10

/obj/structure/light_prism/Initialize(mapload, var/newcolor)
	. = ..()
	color = newcolor
	light_color = newcolor
	set_light(5)

/obj/structure/light_prism/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	to_chat(user, "<span class='notice'>You dispel [src]</span>")
	qdel(src)

/datum/action/item_action/change_prism_colour
	name = "Adjust Prismatic Lens"
	icon_icon = 'icons/obj/slimecrossing.dmi'
	button_icon_state = "prismcolor"

/datum/action/item_action/change_prism_colour/Trigger()
	if(!IsAvailable())
		return
	var/obj/item/clothing/glasses/prism_glasses/glasses = target
	var/new_color = tgui_input_color(owner, "Choose the lens color:", "Color change",glasses.glasses_color)
	if(!new_color)
		return
	glasses.glasses_color = new_color

/datum/action/item_action/place_light_prism
	name = "Fabricate Light Prism"
	icon_icon = 'icons/obj/slimecrossing.dmi'
	button_icon_state = "lightprism"

/datum/action/item_action/place_light_prism/Trigger()
	if(!IsAvailable())
		return
	var/obj/item/clothing/glasses/prism_glasses/glasses = target
	if(locate(/obj/structure/light_prism) in get_turf(owner))
		to_chat(owner, "<span class='warning'>There isn't enough ambient energy to fabricate another light prism here.</span>")
		return
	if(istype(glasses))
		if(!glasses.glasses_color)
			to_chat(owner, "<span class='warning'>The lens is oddly opaque...</span>")
			return
		to_chat(owner, "<span class='notice'>You channel nearby light into a glowing, ethereal prism.</span>")
		new /obj/structure/light_prism(get_turf(owner), glasses.glasses_color)

/obj/item/clothing/head/peaceflower
	name = "heroine bud"
	desc = "Цветок, вызывающий сильнейшую зависимость и наполненный магией умиротворения."
	icon = 'icons/obj/slimecrossing.dmi'
	icon_state = "peaceflower"
	item_state = "peaceflower"
	slot_flags = ITEM_SLOT_HEAD
	body_parts_covered = NONE
	dynamic_hair_suffix = ""
	force = 0
	throwforce = 0
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 1
	throw_range = 3

/obj/item/clothing/head/peaceflower/equipped(mob/living/carbon/human/user, slot)
	. = ..()
	if(slot == ITEM_SLOT_HEAD)
		ADD_TRAIT(user, TRAIT_PACIFISM, "peaceflower_[REF(src)]")

/obj/item/clothing/head/peaceflower/dropped(mob/living/carbon/human/user)
	..()
	REMOVE_TRAIT(user, TRAIT_PACIFISM, "peaceflower_[REF(src)]")

/obj/item/clothing/head/peaceflower/on_attack_hand(mob/user, act_intent = user.a_intent, unarmed_attack_flags)
	if(iscarbon(user))
		var/mob/living/carbon/C = user
		if(src == C.head)
			to_chat(user, "<span class='warning'>You feel at peace. <b style='color:pink'>Why would you want anything else?</b></span>")
			return
	return ..()

/obj/item/clothing/suit/armor/heavy/adamantine
	name = "adamantine armor"
	desc = "Массивные адамантиновые латы. В них тяжело двигаться даже с красным стабилизированным экстрактом."
	icon_state = "adamsuit"
	item_state = "adamsuit"
	flags_inv = NONE
	obj_flags = IMMUTABLE_SLOW
	slowdown = 0 // Штраф учитывается отдельно от общего замедления экипировки.
	armor_type = /datum/armor/adamantine
	mutantrace_variation = STYLE_DIGITIGRADE|STYLE_SNEK_TAURIC
	var/hit_reflect_chance = 10

/obj/item/clothing/suit/armor/heavy/adamantine/equipped(mob/user, slot, initial = FALSE)
	. = ..()
	if(slot != ITEM_SLOT_OCLOTHING)
		return
	user.add_movespeed_modifier(/datum/movespeed_modifier/adamantine_armor)
	// При удалении надетой брони dropped() пропускается, но сигнал снятия приходит.
	RegisterSignal(user, COMSIG_MOB_UNEQUIPPED_ITEM, PROC_REF(on_unequipped), override = TRUE)

/obj/item/clothing/suit/armor/heavy/adamantine/proc/on_unequipped(mob/user, obj/item/removed_item)
	SIGNAL_HANDLER
	if(removed_item != src)
		return
	UnregisterSignal(user, COMSIG_MOB_UNEQUIPPED_ITEM)
	user.remove_movespeed_modifier(/datum/movespeed_modifier/adamantine_armor)

/obj/item/clothing/suit/armor/heavy/adamantine/run_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return)
	if(is_energy_reflectable_projectile(object) && prob(hit_reflect_chance))
		return BLOCK_SUCCESS | BLOCK_REDIRECTED | BLOCK_SHOULD_REDIRECT | BLOCK_PHYSICAL_INTERNAL
	return ..()

/datum/movespeed_modifier/adamantine_armor
	flags = IGNORE_NOSLOW
	blacklisted_movetypes = FLOATING|FLYING
	priority = INFINITY
	multiplicative_slowdown = 1

// После спринта и прочих ускорений прибавляем вес лат как минимум к базовой задержке бега.
/datum/movespeed_modifier/adamantine_armor/apply_multiplicative(existing, mob/target)
	return max(existing, CONFIG_GET(number/movedelay/run_delay)) + multiplicative_slowdown

/obj/item/clothing/head/helmet/adamantine
	name = "adamantine helmet"
	desc = "Цельный адамантиновый шлем. Под гранёным забралом мерцает узкая полоска голубого света."
	icon_state = "adamhelm"
	item_state = "adamhelm"
	flags_inv = HIDEMASK|HIDEEARS|HIDEEYES|HIDEFACE|HIDEHAIR|HIDESNOUT
	flags_cover = HEADCOVERSEYES|HEADCOVERSMOUTH
	armor_type = /datum/armor/adamantine
	dog_fashion = null
