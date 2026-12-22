//Vintorez

/obj/item/gun/ballistic/automatic/vss
	name = "\improper Vintovka Snayperskya Spetszyalnya"
	desc = "Оружие спецназа Российской Империи, предназначенное для использования с патронами калибра 9х39. Капиталисты и политики SolGov очень боятся этой штуки."
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/weapons/weapons.dmi'
	icon_state = "vintorez_scope"
	item_state = "vintorez_scope"
	lefthand_file = 'modular_bluemoon/kovac_shitcode/icons/mob/weapons/weapons_l.dmi'
	righthand_file = 'modular_bluemoon/kovac_shitcode/icons/mob/weapons/weapons_r.dmi'
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_BACK
	w_class = WEIGHT_CLASS_BULKY
	mag_type = /obj/item/ammo_box/magazine/vss_mag
	can_suppress = FALSE
	burst_size = 3
	fire_delay = 3
	inaccuracy_modifier = 0.5
	zoomable = TRUE
	scope_range = 3
	fire_sound = 'modular_bluemoon/kovac_shitcode/sound/weapons/vss_shoot.ogg'

/obj/item/gun/ballistic/automatic/vss/update_icon_state()
	if(magazine)
		icon_state = "vintorez_scope"
	else
		icon_state = "vintorez_scope_open"

/obj/item/ammo_box/magazine/vss_mag
	name = "\improper VSS magazine"
	desc = "Магазин ВСС на 20 патронов 9х39."
	icon_state = "75-8"
	ammo_type = /obj/item/ammo_casing/a9x39
	caliber = "9x39"
	max_ammo = 20

//Pecheneg
/obj/item/gun/ballistic/automatic/l6_saw/pkmp
	name = "\improper PKMP Machinegun"
	desc = "Модифицированный российский пулемет 7,12x82 мм, также известный как аналог L6 SAW."
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/weapons/weapons.dmi'
	icon_state = "pkmp"
	item_state = "pkmp"
	lefthand_file = 'modular_bluemoon/kovac_shitcode/icons/mob/weapons/weapons_l.dmi'
	righthand_file = 'modular_bluemoon/kovac_shitcode/icons/mob/weapons/weapons_r.dmi'
	fire_sound = 'modular_bluemoon/kovac_shitcode/sound/weapons/pkmp_shoot.ogg'
	pin = /obj/item/firing_pin

/obj/item/gun/ballistic/automatic/l6_saw/pkmp/update_icon_state()
	if(magazine)
		icon_state = "pkmp"
	else
		icon_state = "pkmp_open"

//RSH-12

/obj/item/ammo_box/magazine/internal/shot/com/rsh12
	name = "rsh-12 internal magazine"
	ammo_type = /obj/item/ammo_casing/shotgun/rubbershot
	max_ammo = 6

/obj/item/gun/ballistic/shotgun/automatic/rsh12
	name = "RSH-12"
	desc = "Современный полуавтоматический револьвер российского производства, предназначенный для использования с 12-м калибром."
	icon_state = "rsh12"
	item_state = "rsh12"
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/weapons/weapons.dmi'
	lefthand_file = 'modular_bluemoon/kovac_shitcode/icons/mob/weapons/weapons_l.dmi'
	righthand_file = 'modular_bluemoon/kovac_shitcode/icons/mob/weapons/weapons_r.dmi'
	fire_sound = 'modular_bluemoon/sound/weapons/rs12_boom.ogg'
	pumpsound = 'modular_bluemoon/sound/weapons/rs12_reload.ogg'
	var/dry_fire_sound  = 'modular_bluemoon/sound/weapons/rs12_empty.ogg' // осечка или нет боевого патрона
	var/last_round_sound = 'modular_bluemoon/sound/weapons/rs12_shot.ogg'  // звук последнего патрона
	var/shell_drop_sound = 'modular_bluemoon/sound/weapons/rs12_emptyshell.ogg' // звук падения гильзы
	fire_delay = 5
	recoil = 5
	spread = 3
	mag_type = /obj/item/ammo_box/magazine/internal/shot/com/rsh12
	w_class = WEIGHT_CLASS_NORMAL
	weapon_weight = WEAPON_MEDIUM

/obj/item/gun/ballistic/shotgun/automatic/rsh12/can_shoot()
	if(!chambered || !chambered.BB)  // Нет патрона или пустая гильза
		return FALSE
	return TRUE

/obj/item/gun/ballistic/shotgun/automatic/rsh12/shoot_with_empty_chamber(mob/living/user)
	playsound(user, dry_fire_sound, 50, 1)  // звук пустого выстрела
	to_chat(user, "<span class='warning'>*CLICK* Пусто!</span>")

/obj/item/gun/ballistic/shotgun/automatic/rsh12/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, stam_cost = 0)
	. = ..()
	if(. && magazine?.ammo_count() == 0 && !chambered?.BB)
		playsound(user, last_round_sound, 70, 1)  // Громче для последнего выстрела
		to_chat(user, "<span class='warning'>That was the last shot!</span>") // Звук падения гильзы с небольшой задержкой
	if(.)
		addtimer(CALLBACK(src, .proc/play_shell_drop, user), 2)

/obj/item/gun/ballistic/shotgun/automatic/rsh12/proc/play_shell_drop(mob/user)
	playsound(user, shell_drop_sound, 40, 1)

/obj/item/gun/ballistic/shotgun/automatic/rsh12/attackby(obj/item/A, mob/user, params)
	var/prev_count = magazine?.ammo_count()
	. = ..()
	// Проигрываем pumpsound если что-то было загружено
	if(magazine && magazine.ammo_count() > prev_count)
		playsound(user, pumpsound, 50, 1)

//HoS G22 pistol
/obj/item/gun/ballistic/automatic/pistol/g22
	name = "\improper G22 Mark. 1"
	desc = "Пистолет Корпуса морской пехоты Солнечной Федерации, пониженная версия для использования службой безопасности NT. Возможна установка увеличенных магазинов диаметром 10 мм."
	icon_state = "g22"
	item_state = "g22"
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/weapons/weapons.dmi'
	lefthand_file = 'modular_bluemoon/kovac_shitcode/icons/mob/weapons/weapons_l.dmi'
	righthand_file = 'modular_bluemoon/kovac_shitcode/icons/mob/weapons/weapons_r.dmi'
	mag_type = /obj/item/ammo_box/magazine/m10mm_large
	w_class = WEIGHT_CLASS_NORMAL
	can_suppress = FALSE
	burst_size = 4
	fire_delay = 3
	fire_select_modes = list(SELECT_SEMI_AUTOMATIC, SELECT_BURST_SHOT, SELECT_FULLY_AUTOMATIC)
	automatic_burst_overlay = TRUE
	spawnwithmagazine = FALSE
	fire_sound = 'modular_bluemoon/kovac_shitcode/sound/weapons/g22.ogg'
	can_flashlight = 1
	flight_x_offset = 18
	flight_y_offset = 14

/obj/item/gun/ballistic/automatic/pistol/g22/update_icon_state()
	icon_state = "[initial(icon_state)][chambered ? "" : "-e"]"


///
/obj/item/ammo_box/magazine/m10mm_large
	name = "enlarged pistol magazine (10mm)"
	desc = "Дополнительный магазин для боеприпасов."
	icon = 'icons/obj/ammo.dmi'
	icon_state = "c20r45-16"
	ammo_type = /obj/item/ammo_casing/c10mm
	caliber = "10mm"
	max_ammo = 21

/obj/item/ammo_box/magazine/m10mm_large/soporific
	name = "enlarged pistol magazine (10mm soporific)"
	desc = "Дополнительный магазин для боеприпасов. Заряжен патронами, которые вводят в цель различные вещества, вызывающие у нее сон."
	icon_state = "c20r46-16"
	ammo_type = /obj/item/ammo_casing/c10mm/soporific

/obj/item/ammo_box/magazine/m10mm_large/rubber
	name = "enlarged pistol magazine (10mm rubber)"
	desc = "Дополнительный магазин для боеприпасов. Заряжен патронами, которые вводят в цель различные вещества, вызывающие у нее сон."
	icon_state = "c20r47-16"
	ammo_type = /obj/item/ammo_casing/c10mm/rubber


/obj/item/ammo_box/magazine/m10mm_large/update_icon()
	..()
	icon_state = "c20r45-[round(ammo_count(),2)]"

/obj/item/ammo_box/magazine/m10mm_large/soporific/update_icon()
	..()
	icon_state = "c20r46-[round(ammo_count(),2)]"

/obj/item/ammo_box/magazine/m10mm_large/rubber/update_icon()
	..()
	icon_state = "c20r47-[round(ammo_count(),2)]"
///

/datum/design/m10mm_large
	name = "enlarged pistol magazine (10mm)"
	desc = "Дополнительный магазин для боеприпасов."
	id = "10mm_large"
	build_type = PROTOLATHE
	materials = list(/datum/material/iron = 10000)
	build_path = /obj/item/ammo_box/magazine/m10mm_large
	category = list("Ammo")
	departmental_flags = DEPARTMENTAL_FLAG_SECURITY
	min_security_level = SEC_LEVEL_AMBER

/datum/design/m10mm_large/soporific
	name = "enlarged pistol magazine (10mm soporific)"
	desc = "Дополнительный магазин для боеприпасов. Заряжен патронами, которые вводят в цель различные вещества, вызывающие сон."
	id = "10mm_large_soporific"
	materials = list(/datum/material/iron = 10000, /datum/material/glass=3000)
	build_path = /obj/item/ammo_box/magazine/m10mm_large/soporific

///

//Head of Security's new weapons beacon and stuff

/obj/item/storage/secure/briefcase/rsh12_box
	name = "\improper RSH-12 revolver box"
	desc = "Кейс для хранения тяжелого револьвера."

/obj/item/storage/secure/briefcase/rsh12_box/PopulateContents()
	new /obj/item/gun/ballistic/shotgun/automatic/rsh12(src)
	new /obj/item/ammo_box/shotgun/loaded/rubbershot(src)
	new /obj/item/ammo_box/shotgun/loaded/rubbershot(src)
	new /obj/item/ammo_box/shotgun/loaded/buckshot(src)

/obj/item/storage/secure/briefcase/g22_box
	name = "\improper G-22 pistol box"
	desc = "Кейс для хранения пистолета HoS."

/obj/item/storage/secure/briefcase/g22_box/PopulateContents()
	new /obj/item/gun/ballistic/automatic/pistol/g22(src)
	new /obj/item/ammo_box/magazine/m10mm_large(src)
	new /obj/item/ammo_box/magazine/m10mm_large(src)
	new /obj/item/ammo_box/magazine/m10mm_large(src)
	new /obj/item/ammo_box/magazine/m10mm_large/rubber(src)
	new /obj/item/ammo_box/magazine/m10mm_large/rubber(src)
	new /obj/item/ammo_box/magazine/m10mm_large/rubber(src)

/obj/item/choice_beacon/hos_new_weapon
	name = "personal weapon beacon"
	desc = "Используйте это, чтобы вызвать свое личное огнестрельное оружие, выданное главой службы безопасности!"

/obj/item/choice_beacon/hos_new_weapon/generate_display_names()
	var/static/list/hos_new_weapon = list("RSH-12 Revolver" = /obj/item/storage/secure/briefcase/rsh12_box,
		"G-22 Pistol" = /obj/item/storage/secure/briefcase/g22_box,
		"X-01 MultiPhase Energy Gun" = /obj/item/storage/secure/briefcase/hos/multiphase_box)
	if(!hos_new_weapon)
		hos_new_weapon = list()
		var/list/templist = typesof(/obj/item/storage/box/hero) //we have to convert type = name to name = type, how lovely!
		for(var/V in templist)
			var/atom/A = V
			hos_new_weapon[initial(A.name)] = A
	return hos_new_weapon


/// Sledgehammer
/obj/item/inteq_sledgehammer
	name = "sledgehammer"
	desc = "Просто обычный инженерный инструмент, не так ли?"
	icon_state = "sledgehammer"
	icon = 'modular_bluemoon/kovac_shitcode/icons/obj/weapons/weapons.dmi'
	lefthand_file = 'modular_bluemoon/kovac_shitcode/icons/mob/weapons/weapons_l.dmi'
	righthand_file = 'modular_bluemoon/kovac_shitcode/icons/mob/weapons/weapons_r.dmi'
	force = 10
	block_chance = 30
	throwforce = 5
	throw_speed = 2
	throw_range = 3
	wound_bonus = 30
	bare_wound_bonus = 30
	armour_penetration = MELEE_AP_EXCLUSIVE
	attack_speed = CLICK_CD_MELEE * 1.2
	w_class = WEIGHT_CLASS_BULKY
	item_flags = ITEM_CAN_PARRY | ITEM_CAN_BLOCK
	block_parry_data = /datum/block_parry_data/inteq_sledgehammer
	slot_flags = ITEM_SLOT_BACK
	attack_verb = list("smashed", "rammed", "slammed")
	hitsound = 'modular_bluemoon/kovac_shitcode/sound/weapons/sledge.ogg'
	var/swiping = FALSE
	var/wielded = FALSE // track wielded status on item

/obj/item/inteq_sledgehammer/Initialize(mapload)
	. = ..()
	RegisterSignal(src, COMSIG_TWOHANDED_WIELD, PROC_REF(on_wield))
	RegisterSignal(src, COMSIG_TWOHANDED_UNWIELD, PROC_REF(on_unwield))

/obj/item/inteq_sledgehammer/ComponentInitialize()
	. = ..()
	AddComponent(/datum/component/two_handed, force_unwielded=10, force_wielded=33, icon_wielded="sledgehammer1")

/// triggered on wield of two handed item
/obj/item/inteq_sledgehammer/proc/on_wield(obj/item/source, mob/user)
	wielded = TRUE

/// triggered on unwield of two handed item
/obj/item/inteq_sledgehammer/proc/on_unwield(obj/item/source, mob/user)
	wielded = FALSE

/obj/item/inteq_sledgehammer/update_icon_state()
	icon_state = "sledgehammer"

/obj/item/inteq_sledgehammer/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] is trying to literally smash himself with [src]! It looks like [user.p_theyre()] trying to commit suicide!</span>")
	if(iscarbon(user))
		var/mob/living/carbon/C = user
		var/obj/item/bodypart/BP = C.get_bodypart(BODY_ZONE_HEAD)
		if(BP)
			BP.drop_limb()
			playsound(src,pick('modular_bluemoon/kovac_shitcode/sound/weapons/sledge.ogg') ,50, 1, -1)
	return (BRUTELOSS)

/obj/item/inteq_sledgehammer/directional_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return, override_direction)
	if(wielded & attack_type & ATTACK_TYPE_PROJECTILE & prob(70))
		return BLOCK_SUCCESS | BLOCK_PHYSICAL_EXTERNAL
	return ..()

/obj/item/inteq_sledgehammer/on_active_parry(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, list/block_return, parry_efficiency, parry_time)
	. = ..()
	if(parry_efficiency >= 90)		// perfect parry
		block_return[BLOCK_RETURN_REDIRECT_METHOD] = REDIRECT_METHOD_DEFLECT
		. |= BLOCK_SHOULD_REDIRECT

/obj/item/inteq_sledgehammer/run_block(mob/living/owner, atom/object, damage, attack_text, attack_type, armour_penetration, mob/attacker, def_zone, final_block_chance, list/block_return)
	if(wielded)
		final_block_chance *= 1.5
	if(prob(final_block_chance))
		if(attack_type & ATTACK_TYPE_MELEE)
			playsound(src, 'sound/weapons/parry.ogg', 100, 1)
			owner.visible_message("<span class='danger'>[owner] parries [attack_text] with [src]!</span>")
			return BLOCK_SUCCESS | BLOCK_PHYSICAL_EXTERNAL
	return BLOCK_NONE

/obj/item/inteq_sledgehammer/pre_attack(atom/A, mob/living/user, params, attackchain_flags, damage_multiplier)
	. = ..()
	if(. & STOP_ATTACK_PROC_CHAIN)
		return
	if(swiping || !istype(A, /obj/structure/spacevine) || get_turf(A) == get_turf(user))
		return
	else
		var/turf/user_turf = get_turf(user)
		var/dir_to_target = get_dir(user_turf, get_turf(A))
		var/stam_gain = 0
		swiping = TRUE
		var/static/list/sledge_slash_angles = list(0, 45, 90, -45, -90)
		for(var/i in sledge_slash_angles)
			var/turf/T = get_step(user_turf, turn(dir_to_target, i))
			for(var/obj/structure/spacevine/V in T)
				if(user.Adjacent(V))
					melee_attack_chain(user, V, attackchain_flags = ATTACK_IGNORE_CLICKDELAY)
					stam_gain += 20					//should be hitcost
		swiping = FALSE
		stam_gain += 15								//Initial hitcost
		user.adjustStaminaLoss(-stam_gain)
		user.DelayNextAction()

/obj/item/inteq_sledgehammer/attack(mob/target, mob/living/carbon/human/user)
	if(user.has_dna() && user.dna.check_mutation(HULK))
		to_chat(user, "<span class='warning'>You grip the sledgehammer too hard and accidentally drop it!</span>")
		user.dropItemToGround(src)
		return
	..()
	if((wielded) && prob(50))
		INVOKE_ASYNC(src, PROC_REF(slash), user, target)

/obj/item/inteq_sledgehammer/proc/slash(mob/living/user, mob/living/target)
	if(!user || !target)
		return
	user.do_attack_animation(target, ATTACK_EFFECT_KICK)
	sleep(1)

/obj/item/inteq_sledgehammer/afterattack(atom/A, mob/user, proximity)
	. = ..()
	if(proximity && isobj(A) && !isitem(A))
		var/obj/O = A
		O.take_damage(18)
		O.take_damage(8)

/obj/item/inteq_sledgehammer/toy
	name = "toy sledgehammer"
	desc = "Дешевая пластиковая копия кувалды InteQ. БОНК!"
	force = 0
	throwforce = 0
	w_class = WEIGHT_CLASS_TINY
	throw_speed = 3
	throw_range = 7
	attack_verb = list("bonked", "squished", "banned")
	block_parry_data = null
	block_chance = 0
	item_flags = NONE
	wound_bonus = 0
	bare_wound_bonus = 0
	armour_penetration = 0
	attack_speed = CLICK_CD_MELEE * 1.5
	slot_flags = ITEM_SLOT_BELT

/obj/item/inteq_sledgehammer/toy/ComponentInitialize()
	AddComponent(/datum/component/two_handed, force_unwielded=0, force_wielded=0, icon_wielded="sledgehammer1")

/obj/item/inteq_sledgehammer/toy/attack(mob/M, mob/user)
	if(iscarbon(M))
		var/mob/living/carbon/C = M
		C.AddElement(/datum/element/squish, 3 SECONDS)
	playsound(loc, 'modular_splurt/sound/misc/bonk.ogg', 1000, 1)
	..()

/obj/item/inteq_sledgehammer/toy/afterattack(atom/A, mob/user, proximity)
	return

/obj/item/inteq_sledgehammer/toy/pre_attack(atom/A, mob/living/user, params, attackchain_flags, damage_multiplier)
	if(!(attackchain_flags & ATTACK_IGNORE_CLICKDELAY) && !CheckAttackCooldown(user, A))
		return STOP_ATTACK_PROC_CHAIN
	return NONE

/obj/item/inteq_sledgehammer/toy/suicide_act(mob/user)
	user.visible_message("<span class='suicide'>[user] бьёт себя [src]! Похоже, [user.ru_who()] пытается выбить себя из жизни.</span>")
	return (BRUTELOSS|FIRELOSS|TOXLOSS|OXYLOSS)

/datum/block_parry_data/inteq_sledgehammer
	can_block_directions = BLOCK_DIR_NORTH
	block_damage_absorption = 3
	block_damage_multiplier = 0.1
	block_damage_multiplier_override = list(
		TEXT_ATTACK_TYPE_MELEE = 0.25
	)
	block_start_delay = 0.5
	block_stamina_cost_per_second = 6.5
	block_stamina_efficiency = 2
	block_lock_sprinting = TRUE
	// no attacking while blocking
	block_lock_attacking = TRUE

	parry_time_windup = 0
	parry_time_active = 3
	parry_time_spindown = 0

	parry_time_windup_visual_override = 1
	parry_time_active_visual_override = 3
	parry_time_spindown_visual_override = 3
	parry_flags = PARRY_DEFAULT_HANDLE_FEEDBACK
	parry_time_perfect = 1
	parry_time_perfect_leeway = 1
	parry_imperfect_falloff_percent = 10
	parry_efficiency_considered_successful = 15
	parry_failed_stagger_duration = 4 SECONDS

// Traitor Chainsaw
/obj/item/chainsaw/doomslayer/inteq_chainsaw
	name = "Chainsaw"
	desc = "<span class='warning'>ВЖЖЖЖЖЖ!!!</span>"
	force_on = 55
	laser_defl = 0
	block_parry_data = /datum/block_parry_data/inteq_sledgehammer

///InteQ Uplink additions

/datum/uplink_item/inteq/inteq_sledgehammer
	name = "Sledgehammer"
	desc = "Смертоносное оружие, идеально подходящее для лечения переломов и разрушения построек. Обладает некоторыми возможностями блокировки и прокалывания брони. \
	Купленное в массовом порядке у наемников NRI, оно стало одним из самых любимых видов оружия InteQ."
	item = /obj/item/inteq_sledgehammer
	cost = 10
	purchasable_from = (UPLINK_TRAITORS | UPLINK_NUKE_OPS)

/datum/uplink_item/dangerous/inteq_chainsaw
	name = "High Powered Chainsaw"
	desc = "Мощная бензопила для резки...ну вы знаете...."
	item = /obj/item/chainsaw/doomslayer/inteq_chainsaw
	cost = 16
	purchasable_from = ~(UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW)

/// Clown Ops Uplink additions
/datum/uplink_item/suits/hardsuit/elite_clown
	name = "Elite HONK Hardsuit"
	desc = "Вам скучно? Вы все еще подвергаетесь насилию со стороны сотрудников службы безопасности? ОСТАНАВЛИВАТЬСЯ! \
			возьми это дерьмо и покажи им, кто здесь хозяин. ГУДОК"
	item = /obj/item/clothing/suit/space/hardsuit/syndi/elite/clown
	cost = 8
	purchasable_from = UPLINK_CLOWN_OPS

/datum/uplink_item/suits/hardsuit/shielded_clown
	name = "Shielded HONK Hardsuit"
	desc = "Похоже, вы большой поклонник тактики «нападай и беги». Или стараться выглядеть круто. \
			Неважно что. Вам стоит попробовать новейшее изобретение HONK-MOTHER. ДВОЙНАЯ ЗАЩИТА. ДВОЙНОЙ СИГНАЛ."
	item = /obj/item/clothing/suit/space/hardsuit/shielded/syndi/clown
	cost = 30
	purchasable_from = UPLINK_CLOWN_OPS


/// Syndicate Hardsuits and Mechas (previously removed by Krashly)

/datum/uplink_item/suits/space_suit_red
	name = "Syndicate Space Suit"
	desc = "Этот красно-черный скафандр Синдиката менее громоздкий, чем варианты НаноТрейзен, \
			помещается в сумки и имеет слот для оружия."
	item = /obj/item/storage/box/syndie_kit/space
	cost = 4
	purchasable_from = UPLINK_SYNDICATE

/datum/uplink_item/suits/hardsuit/syndi
	name = "Syndicate Blood-Red Hardsuit"
	desc = "Внушающий страх иск агента Синдиката. Имеет немного лучшее бронирование и встроенный реактивный ранец \
			, который работает от стандартных атмосферных баков. Переключение костюма в боевой режим \
			и выход из него обеспечит вам всю мобильность свободной униформы, не жертвуя при этом броней. \
			Кроме того, костюм складной, что делает его достаточно маленьким, чтобы поместиться в рюкзак."
	item = /obj/item/clothing/suit/space/hardsuit/syndi
	cost = 8
	purchasable_from = UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/suits/hardsuit/syndi_elite
	name = "Syndicate Elite Hardsuit"
	desc = "Улучшенная элитная версия скафандра Синдиката. Он обладает огнестойкостью, а также \
			обеспечивает пользователю превосходную броню и мобильность по сравнению со стандартным скафандром Синдиката."
	item = /obj/item/clothing/suit/space/hardsuit/syndi/elite
	cost = 12
	purchasable_from = UPLINK_SYNDICATE | UPLINK_SYNDICATE_PACT_CREW

/datum/uplink_item/suits/hardsuit/syndi_elite/winter
	name = "Syndicate Elite Winter Hardsuit"
	item = /obj/item/clothing/suit/space/hardsuit/syndi/elite/winter

/datum/uplink_item/suits/hardsuit/syndi_shield
	name = "Syndicate Shielded Hardsuit"
	desc = "Улучшенная версия стандартного скафандра Syndicate. Он оснащен встроенной системой энергетической защиты. \
			Щиты выдерживают до трех ударов за короткое время и быстро перезаряжаются, пока не находятся под огнем."
	item = /obj/item/clothing/suit/space/hardsuit/shielded/syndi
	cost = 30
	purchasable_from = UPLINK_SYNDICATE


/datum/uplink_item/support/dark_gygax
	name = "Dark Gygax Exosuit"
	desc = "Легкий экзокостюм Syndicate, окрашенный в темную гамму. Скорость и выбор оборудования делают \
			отличным средством для атак в стиле «нападай и беги». Включает в себя зажигательный карабин, светошумовую гранатомет, телепорт, ионные двигатели и энергетическую установку Тесла."
	item = /obj/vehicle/sealed/mecha/combat/gygax/dark/loaded
	cost = 40
	purchasable_from = UPLINK_SYNDICATE

/datum/uplink_item/support/mauler
	name = "Mauler Exosuit"
	desc = "Массивный и невероятно смертоносный экзокостюм военного уровня. Имеет дальнее прицеливание, вектор тяги \
			и развертываемый дым. Оснащен ручным пулеметом, винтовкой Scattershot, ракетной стойкой, усилителем противоснарядной брони и энергетической установкой Тесла."
	item = /obj/vehicle/sealed/mecha/combat/marauder/mauler/loaded
	cost = 100
	purchasable_from = UPLINK_SYNDICATE
