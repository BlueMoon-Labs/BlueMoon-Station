/obj/item/crowbar/freeman
	name = "blood soaked crowbar"
	desc = "A heavy handed crowbar, it drips with blood."
	icon = 'modular_bluemoon/icons/obj/items_and_weapons.dmi'
	icon_state = "freeman_crowbar"
	force = 35
	throwforce = 45
	toolspeed = 0.1
	wound_bonus = 10
	hitsound = 'modular_bluemoon/sound/weapons/mesa/crowbar2.ogg'
	mob_throw_hit_sound = 'modular_bluemoon/sound/weapons/mesa/crowbar2.ogg'
	can_force_powered = TRUE

/obj/item/crowbar/freeman/ultimate
	name = "\improper Freeman's crowbar"
	desc = "A weapon wielded by an ancient physicist, the blood of hundreds seeps through this rod of iron and malice."
	force = 45

/obj/item/crowbar/freeman/ultimate/Initialize(mapload)
	. = ..()
	add_filter("rad_glow", 2, list("type" = "outline", "color" = "#fbff1479", "size" = 2))

/obj/item/wrench/shepard
	name = "Old wrench"
	desc = "Этот гаечный ключ довольно увесист и излучает... Своеобразную ауру.."
	icon = 'modular_bluemoon/icons/obj/items_and_weapons.dmi'
	icon_state = "shepard_wrench"
	item_state = "wrench_caravan"
	force = 40
	attack_speed = 20
	throwforce = 45
	toolspeed = 0.1
	wound_bonus = 10
	w_class = WEIGHT_CLASS_NORMAL
	hitsound = 'modular_bluemoon/sound/weapons/mesa/wrenchhit.ogg'

/*
 * Strange Axe - уникальный топор Чёрной Мезы
 */
/obj/item/fireaxe/strange_axe
	name = "strange axe"
	desc = "Это явно не то, что ты ожидал тут найти. Раньше он помогал бороться с пожаром... Теперь же - с ними"
	icon = 'modular_bluemoon/icons/obj/guns/projectile48x32.dmi'
	icon_state = "axe"
	item_state = "fireaxe_old0"
	unique_reskin = null
	force = 15
	throwforce = 30
	attack_speed = 12
	armour_penetration = MELEE_AP_ANTAGONIST
	w_class = WEIGHT_CLASS_BULKY
	slot_flags = ITEM_SLOT_BACK
	attack_verb = list("attacked", "chopped", "cleaved", "torn", "cut")
	hitsound = 'modular_bluemoon/sound/weapons/mesa/axehit.ogg'
	sharpness = SHARP_EDGED
	max_integrity = 200
	armor_type = /datum/armor/fireproof_tools_and_weapons
	resistance_flags = FIRE_PROOF
	wound_bonus = 15
	bare_wound_bonus = 20
	tool_behaviour = TOOL_CROWBAR
	can_force_powered = TRUE
	usesound = 'sound/items/crowbar.ogg'
	actions_types = list(/datum/action/item_action/strange_axe_friendly_fire, /datum/action/item_action/advanced/strange_axe_ult)
	var/friendly_fire_disabled = FALSE
	var/strange_axe_swing_sounded = FALSE
	var/strange_axe_last_swing = 0

/obj/item/fireaxe/strange_axe/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_TWOHANDED_WIELD, PROC_REF(strange_axe_wielded), override = TRUE)
	RegisterSignal(src, COMSIG_TWOHANDED_UNWIELD, PROC_REF(strange_axe_unwielded), override = TRUE)

/obj/item/fireaxe/strange_axe/ComponentInitialize()
	. = ..()
	var/datum/component/two_handed/TH = GetComponent(/datum/component/two_handed)
	if(TH)
		TH.force_unwielded = 15
		TH.force_wielded = 45
		TH.icon_wielded = "axe"

/obj/item/fireaxe/strange_axe/proc/strange_axe_wielded(obj/item/source, mob/user)
	wielded = TRUE
	item_state = "fireaxe_old1"

/obj/item/fireaxe/strange_axe/proc/strange_axe_unwielded(obj/item/source, mob/user)
	wielded = FALSE
	item_state = "fireaxe_old0"

/obj/item/fireaxe/strange_axe/update_icon_state()
	icon_state = "axe"

// В одной руке спрайт как у energized fire axe (fireaxe_old0/1) - состояния из axes_*hand.dmi.
/obj/item/fireaxe/strange_axe/get_clamped_volume()
	return min(..(), 65)
/obj/item/fireaxe/strange_axe/proc/can_damage_target(mob/living/M)
	if(!friendly_fire_disabled)
		return TRUE
	return istype(M, /mob/living/simple_animal)

// Три тайла перед носителем: целевой + два соседних в конусе направления удара.
/obj/item/fireaxe/strange_axe/proc/front_dirs(dir)
	switch(dir)
		if(NORTH)
			return list(NORTH, NORTHEAST, NORTHWEST)
		if(SOUTH)
			return list(SOUTH, SOUTHEAST, SOUTHWEST)
		if(EAST)
			return list(EAST, NORTHEAST, SOUTHEAST)
		if(WEST)
			return list(WEST, NORTHWEST, SOUTHWEST)
		if(NORTHEAST)
			return list(NORTHEAST, NORTH, EAST)
		if(NORTHWEST)
			return list(NORTHWEST, NORTH, WEST)
		if(SOUTHEAST)
			return list(SOUTHEAST, SOUTH, EAST)
		if(SOUTHWEST)
			return list(SOUTHWEST, SOUTH, WEST)
	return list(dir)

/obj/item/fireaxe/strange_axe/melee_attack_chain(mob/user, atom/target, params, attackchain_flags, damage_multiplier = 1)
	strange_axe_swing_sounded = FALSE
	return ..(user, target, params, attackchain_flags, damage_multiplier)

// Собственный троттлинг замаха: глобальный clickdelay может быть отмотан назад
// (FlushCurrentAction копирует last_action_immediate в last_action, а non-immediate
// записи вроде выстрелов или кнопок действий рассинхронизируют буферы), поэтому
// топор сам следит за временем последнего удара и не полагается только на него.
/obj/item/fireaxe/strange_axe/pre_attack(atom/A, mob/living/user, params, attackchain_flags, damage_multiplier)
	var/cooldown = attack_speed
	if(!clickdelay_mod_bypass)
		cooldown = cooldown * user.GetActionCooldownMod() + user.GetActionCooldownAdjust()
	if(world.time < strange_axe_last_swing + cooldown)
		return STOP_ATTACK_PROC_CHAIN
	var/result = ..()
	if(!(result & STOP_ATTACK_PROC_CHAIN))
		strange_axe_last_swing = world.time
	return result

// Удар двумя руками по simple mob: +20 к урону (аналог simple_mob_damage_multiplier у стволов).
/obj/item/fireaxe/strange_axe/proc/simple_mob_damage_mult(mob/living/M)
	if(wielded && force > 0 && istype(M, /mob/living/simple_animal))
		return (force + 20) / force
	return 1

/obj/item/fireaxe/strange_axe/attack(mob/living/M, mob/living/user, attackchain_flags = NONE, damage_multiplier = 1)
	if(friendly_fire_disabled && !can_damage_target(M))
		if(!UseStaminaBufferStandard(user, STAM_COST_ATTACK_MOB_MULT, null, TRUE))
			return DISCARD_LAST_ACTION
		playsound(loc, 'sound/weapons/punchmiss.ogg', get_clamped_volume(), 1, -1)
		user.do_attack_animation(M, ATTACK_EFFECT_DISARM)
		strange_axe_swing_sounded = TRUE
		return
	var/result = ..(M, user, attackchain_flags, damage_multiplier * simple_mob_damage_mult(M))
	if(result != DISCARD_LAST_ACTION && force && hitsound && !HAS_TRAIT(user, TRAIT_PACIFISM))
		strange_axe_swing_sounded = TRUE
	return result

// Взмах выглядит как shove: используем спрайт эффекта disarm вместо анимации предмета.
/obj/item/fireaxe/strange_axe/animate_attack(atom/movable/attacker, atom/attacked_atom, animation_type)
	if(!attacker)
		return
	attacker.do_item_attack_animation(attacked_atom, ATTACK_EFFECT_DISARM)

/obj/item/fireaxe/strange_axe/afterattack(atom/target, mob/user, proximity_flag, click_parameters)
	. = ..()
	if(!proximity_flag || !ismob(user) || QDELETED(user) || QDELETED(src))
		return
	// Расширенный удар на 3 тайла работает только с топором в обеих руках.
	if(!wielded)
		return
	var/turf/user_turf = get_turf(user)
	if(!user_turf)
		return
	var/dir = get_dir(user, target)
	if(!dir)
		dir = user.dir
	if(!dir)
		dir = NORTH
	var/hit_any = FALSE
	for(var/d in front_dirs(dir))
		var/turf/T = get_turf(get_step(user_turf, d))
		if(!T)
			continue
		for(var/mob/living/M in T)
			if(QDELETED(M) || M == target || M == user)
				continue
			if(!can_damage_target(M))
				continue
			M.set_last_attacker(user)
			if(M.attacked_by(src, user, NONE, simple_mob_damage_mult(M)))
				hit_any = TRUE
	if(hit_any && !strange_axe_swing_sounded && hitsound)
		playsound(loc, hitsound, get_clamped_volume(), 1, -1)
	strange_axe_swing_sounded = FALSE

/obj/item/fireaxe/strange_axe/ui_action_click(mob/user, actiontype)
	if(!user)
		return ..()
	if(istype(actiontype, /datum/action/item_action/strange_axe_friendly_fire))
		var/datum/action/item_action/strange_axe_friendly_fire/friendly_action = actiontype
		friendly_fire_disabled = !friendly_fire_disabled
		friendly_action.UpdateButtons()
		to_chat(user, "<span class='notice'>Дружественный огонь [friendly_fire_disabled ? "отключён" : "включён"]. Неразумные цели остаются уязвимыми.</span>")
		playsound(user, 'sound/weapons/empty.ogg', 50, 1)
		return TRUE
	if(istype(actiontype, /datum/action/item_action/advanced/strange_axe_ult))
		var/datum/action/item_action/advanced/strange_axe_ult/ult_action = actiontype
		if(ult_action.IsAvailable(show_message = TRUE))
			ult_action.use_action()
			strange_axe_ult(user)
		return TRUE
	return ..()

// «Крутануть колесо сансары»: раскрутиться и отшвырнуть всё живое в радиусе 1 тайла.
/obj/item/fireaxe/strange_axe/proc/strange_axe_ult(mob/user)
	var/turf/user_turf = get_turf(user)
	if(!user_turf)
		return
	if(isliving(user))
		user.spin(6, 1)
	playsound(user_turf, 'sound/magic/tail_swing.ogg', 80, 1, -1)
	var/list/mobs = list()
	for(var/turf/T in view(1, user))
		if(!T)
			continue
		for(var/mob/living/M in T)
			if(QDELETED(M) || M == user)
				continue
			if(!can_damage_target(M))
				continue
			mobs += M
	var/hit_any = FALSE
	for(var/mob/living/M in mobs)
		if(QDELETED(M))
			continue
		var/throw_dir = get_dir(user, get_step_away(M, user))
		var/turf/throw_target = get_edge_target_turf(user, throw_dir)
		if(!M.anchored)
			M.throw_at(throw_target, 5, 1, user)
		if(isliving(M) && !M.anchored)
			M.Paralyze(3 SECONDS)
		M.set_last_attacker(user)
		if(M.attacked_by(src, user, NONE, 2))
			hit_any = TRUE
	if(hit_any && hitsound)
		playsound(loc, hitsound, get_clamped_volume(), 1, -1)

/datum/action/item_action/strange_axe_friendly_fire
	name = "отключить дружественный огонь"
	desc = "позволяет рубить не разумные цели без риска навредить другим"
	icon_icon = 'modular_bluemoon/icons/obj/guns/projectile.dmi'
	button_icon_state = "axe_skill1"
	required_mobility_flags = NONE
	check_flags = AB_CHECK_RESTRAINED|AB_CHECK_STUN|AB_CHECK_CONSCIOUS

/datum/action/item_action/advanced/strange_axe_ult
	name = "Крутануть колесо сансары"
	desc = "Раскрутитесь со всей скорости и порубите всё живое вокруг"
	charge_type = ADV_ACTION_TYPE_RECHARGE
	charge_max = 10 SECONDS
	starts_charged = TRUE
	icon_icon = 'modular_bluemoon/icons/obj/guns/projectile.dmi'
	button_icon_state = "axe_ult"
	required_mobility_flags = NONE
	check_flags = AB_CHECK_RESTRAINED|AB_CHECK_STUN|AB_CHECK_LYING|AB_CHECK_CONSCIOUS
