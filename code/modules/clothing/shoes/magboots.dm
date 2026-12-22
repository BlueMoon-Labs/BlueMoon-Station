/obj/item/clothing/shoes/magboots
	desc = "Магнитные ботинки, часто используемые во время выхода в открытый космос, чтобы гарантировать, что пользователь остается надежно прикрепленным к транспортному средству."
	name = "magboots"
	icon_state = "magboots0"
	var/magboot_state = "magboots"
	var/magpulse = 0
	var/slowdown_active = 2
	permeability_coefficient = 0.05
	actions_types = list(/datum/action/item_action/toggle)
	strip_delay = 70
	equip_delay_other = 70
	resistance_flags = FIRE_PROOF

/obj/item/clothing/shoes/magboots/verb/toggle()
	set name = "Toggle Magboots"
	set category = "Object"
	set src in usr
	if(!can_use(usr))
		return
	attack_self(usr)


/obj/item/clothing/shoes/magboots/attack_self(mob/user)
	if(magpulse)
		clothing_flags &= ~NOSLIP_ALL
		slowdown = SHOES_SLOWDOWN
	else
		clothing_flags |= NOSLIP_ALL
		slowdown = slowdown_active
	magpulse = !magpulse
	icon_state = "[magboot_state][magpulse]"
	to_chat(user, "<span class='notice'>You [magpulse ? "enable" : "disable"] the mag-pulse traction system.</span>")
	if(user)
		user.update_equipment_speed_mods()
		user.update_inv_shoes()	//so our mob-overlays update
		user.refresh_gravity()
	for(var/X in actions)
		var/datum/action/A = X
		A.UpdateButtons()

/obj/item/clothing/shoes/magboots/negates_gravity()
	return clothing_flags & NOSLIP_ALL

/mob/living/carbon/human/proc/has_active_magboots()
	var/obj/item/clothing/shoes/magboots/boots = astype(shoes, /obj/item/clothing/shoes/magboots)
	return boots?.magpulse

/obj/item/clothing/shoes/magboots/examine(mob/user)
	. = ..()
	. += "Its mag-pulse traction system appears to be [magpulse ? "enabled" : "disabled"]."


/obj/item/clothing/shoes/magboots/advance
	desc = "Усовершенствованные магнитные ботинки с меньшим магнитным притяжением, что снижает нагрузку на пользователя."
	name = "advanced magboots"
	icon_state = "advmag0"
	magboot_state = "advmag"
	slowdown_active = SHOES_SLOWDOWN
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF

/obj/item/clothing/shoes/magboots/advance/debug

/obj/item/clothing/shoes/magboots/advance/debug/Initialize(mapload)
	. = ..()
	var/mob/living/L = loc
	if(istype(L))
		attack_self(L)

/obj/item/clothing/shoes/magboots/paramedic
	desc = "Пара магических ботинок, раскрашенных в цвета, соответствующие экипировке техника скорой медицинской помощи."
	name = "paramedic magboots"
	icon_state = "para_magboots0"
	magboot_state = "para_magboots"

/obj/item/clothing/shoes/magboots/syndie
	desc = "Магнитные ботинки реверс-инжиниринга с сильным магнитным притяжением. Собственность Горлекс Мародеров."
	name = "blood-red magboots"
	icon_state = "syndiemag0"
	magboot_state = "syndiemag"
	slowdown_active = 1

/obj/item/clothing/shoes/magboots/syndie/advance //For the Syndicate Strike Team and Nuclear operative
	desc = "Магнитные ботинки, созданные методом реверс-инжиниринга, которые кажутся основанными на усовершенствованной модели, поскольку имеют меньшее магнитное притяжение. Собственность Горлекс Мародеров."
	name = "advanced blood-red magboots"
	icon_state = "advsyndiemag0"
	magboot_state = "advsyndiemag"
	slowdown_active = SHOES_SLOWDOWN

/obj/item/clothing/shoes/magboots/syndie/advance/Initialize(mapload)
	. = ..()
	var/mob/living/L = loc
	if(istype(L))
		attack_self(L)

/obj/item/clothing/shoes/magboots/crushing
	desc = "Обычные на вид магнитные ботинки, измененные таким образом, чтобы увеличить магнитное притяжение, способное раздавить все, что угодно под ногами."

/obj/item/clothing/shoes/magboots/crushing/proc/crush(mob/living/user)
	if (!isturf(user.loc) || !magpulse)
		return
	var/turf/T = user.loc
	for (var/mob/living/A in T)
		if (A != user && A.lying)
			A.adjustBruteLoss(rand(10,13))
			to_chat(A,"<span class='userdanger'>[user]'s magboots press down on you, crushing you!</span>")
			if(!HAS_TRAIT(A, TRAIT_ROBOTIC_ORGANISM)) // BLUEMOON ADD - роботы не кричат от боли
				A.emote("scream")

/obj/item/clothing/shoes/magboots/crushing/attack_self(mob/user)
	. = ..()
	if (magpulse)
		RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(crush))
	else
		UnregisterSignal(user,COMSIG_MOVABLE_MOVED)

/obj/item/clothing/shoes/magboots/crushing/equipped(mob/user,slot)
	. = ..()
	if (slot == ITEM_SLOT_FEET && magpulse)
		RegisterSignal(user, COMSIG_MOVABLE_MOVED, PROC_REF(crush))

/obj/item/clothing/shoes/magboots/crushing/dropped(mob/user)
	. = ..()
	UnregisterSignal(user,COMSIG_MOVABLE_MOVED)
