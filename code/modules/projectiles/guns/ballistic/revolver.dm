/obj/item/gun/ballistic/revolver
	name = "\improper .357 revolver"
	desc = "Подозрительный револьвер. Использует патроны .357." //usually used by syndicates
	icon_state = "revolver"
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder
	fire_sound = "sound/weapons/revolvershot.ogg"
	casing_ejector = FALSE
	recoil = 0.5

/obj/item/gun/ballistic/revolver/Initialize(mapload)
	. = ..()
	if(!istype(magazine, /obj/item/ammo_box/magazine/internal/cylinder))
		verbs += /obj/item/gun/ballistic/revolver/verb/spin

/obj/item/gun/ballistic/revolver/chamber_round(spin = 1)
	if(spin)
		chambered = magazine.get_round(1)
	else
		chambered = magazine.stored_ammo[1]

/obj/item/gun/ballistic/revolver/shoot_with_empty_chamber(mob/living/user as mob|obj)
	..()
	chamber_round(1)

/obj/item/gun/ballistic/revolver/attackby(obj/item/A, mob/user, params) //есть задел для наличия и спилоадеров и коробок с патронами.
	. = ..()
	if(.)
		return
	if(!magazine) // нечего заряжать без барабана/магазина (напр. он извлечён через Alt-click или оружие создано без него)
		return
	var/num_loaded = 0
	if(istype(A, /obj/item/ammo_box)) //проверка что контейнер с боеприпасами и приведение к типу
		var/obj/item/ammo_box/AM = A
		if(!AM.speedloader) // Не спидлоадер
			if(!istype(magazine, /obj/item/ammo_box/magazine/internal/cylinder)) // ВДРУГ используется не цилиндр, двустволку заряжать патронами
				return to_chat(user, span_userdanger("У вас не получается зарядить револьвер при помощи [A]!"))
			var/obj/item/ammo_box/magazine/internal/cylinder/C = magazine
			num_loaded = C.ammo_box_reload(AM, user, params, 1)
		else // Заряжание спидлоадером и патроном
			num_loaded = magazine.attackby(A, user, params, 1) // У магазина есть параметр multiload, если false, то будет заряжать по одному.(иммитация каморы.)
	else
		num_loaded = magazine.attackby(A, user, params, 1) // Да, я не смог победить весвление чтоб объеденить с else выше.
	if(num_loaded)
		to_chat(user, "<span class='notice'>You load [num_loaded] shell\s into \the [src].</span>")
		playsound(user, 'sound/weapons/bulletinsert.ogg', 60, 1)
		A.update_icon()
		update_icon()
		chamber_round(0)

/obj/item/gun/ballistic/revolver/attack_self(mob/living/user)
	var/num_unloaded = 0
	chambered = null
	while (get_ammo() > 0)
		var/obj/item/ammo_casing/CB
		CB = magazine.get_round(0)
		if(CB)
			CB.forceMove(drop_location())
			CB.bounce_away(FALSE, NONE)
			num_unloaded++
	if (num_unloaded)
		to_chat(user, "<span class='notice'>You unload [num_unloaded] shell\s from [src].</span>")
	else
		to_chat(user, "<span class='warning'>[src] is empty!</span>")
	update_icon()

/obj/item/gun/ballistic/revolver/verb/spin()
	set name = "Spin Chamber"
	set category = "Object"
	set desc = "Нажмите, чтобы повернуть патронник револьвера."

	var/mob/M = usr

	if(M.stat || !in_range(M,src))
		return

	if(do_spin())
		usr.visible_message("[usr] spins [src]'s chamber.", "<span class='notice'>You spin [src]'s chamber.</span>")
	else
		verbs -= /obj/item/gun/ballistic/revolver/verb/spin

/obj/item/gun/ballistic/revolver/proc/do_spin()
	var/obj/item/ammo_box/magazine/internal/cylinder/C = magazine
	. = istype(C)
	if(.)
		C.spin()
		chamber_round(0)

/obj/item/gun/ballistic/revolver/can_shoot()
	return get_ammo(0,0)

/obj/item/gun/ballistic/revolver/get_ammo(countchambered = 0, countempties = 1)
	var/boolets = 0 //mature var names for mature people
	if (chambered && countchambered)
		boolets++
	if (magazine)
		boolets += magazine.ammo_count(countempties)
	return boolets

/obj/item/gun/ballistic/revolver/examine(mob/user)
	. = ..()
	. += "[get_ammo(0,0)] of those are live rounds."

/obj/item/gun/ballistic/revolver/syndicate
	obj_flags = UNIQUE_RENAME
	unique_reskin = list(
		"Default" = list("icon_state" = "revolver"), //Поменял стандартную иконку Револьвера Синдиката.
		"Silver" = list("icon_state" = "russianrevolver"),
		"Robust" = list("icon_state" = "revolvercit"),
		"Bulky" = list("icon_state" = "revolverhakita"),
		"Polished" = list("icon_state" = "revolvertoriate"),
		"Soulless" = list("icon_state" = "revolveroldflip"),
		"Soul" = list("icon_state" = "revolverold")
	)

/obj/item/gun/ballistic/revolver/detective
	name = "\improper .38 Mars Special"
	desc = "Дешевая марсианская копия классического огнестрельного оружия правоохранительных органов. Использует специальные патроны калибра .38."
	icon_state = "detective"
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/rev38
	obj_flags = UNIQUE_RENAME
	unique_reskin = list(
		"Default" = list("icon_state" = "detective"),
		"Leopard Spots" = list("icon_state" = "detective_leopard"),
		"Black Panther" = list("icon_state" = "detective_panther"),
		"Gold Trim" = list("icon_state" = "detective_gold"),
		"The Peacemaker" = list("icon_state" = "detective_peacemaker")
	)
	var/list/safe_calibers

/obj/item/gun/ballistic/revolver/detective/Initialize(mapload)
	. = ..()
	safe_calibers = magazine.caliber

/obj/item/gun/ballistic/revolver/detective/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, stam_cost = 0)
	if(chambered && !(chambered.caliber in safe_calibers))
		var/real_ammo_count = magazine ? magazine.ammo_count(0) : 0
		if(prob(65 - (real_ammo_count * 10)))	//минимум 5, максимум 55
			playsound(user, fire_sound, 50, 1)
			to_chat(user, "<span class='userdanger'>[src] blows up in your face!</span>")
			user.take_bodypart_damage(10,10)
			user.dropItemToGround(src)
			return FALSE
	return ..()

/obj/item/gun/ballistic/revolver/detective/wrench_act(mob/living/user, obj/item/I)
	if(..())
		return TRUE
	if("38" in magazine.caliber)
		to_chat(user, "<span class='notice'>You begin to reinforce the barrel of [src]...</span>")
		if(magazine.ammo_count())
			afterattack(user, user)	//you know the drill
			user.visible_message("<span class='danger'>[src] goes off!</span>", "<span class='userdanger'>[src] goes off in your face!</span>")
			return TRUE
		if(I.use_tool(src, user, 30))
			if(magazine.ammo_count())
				to_chat(user, "<span class='warning'>You can't modify it!</span>")
				return TRUE
			magazine.caliber = list("357")
			desc = "Судя по всему, узел ствола и патронника был модифицирован."
			to_chat(user, "<span class='notice'>You reinforce the barrel of [src]. Now it will fire .357 rounds.</span>")
	else
		to_chat(user, "<span class='notice'>You begin to revert the modifications to [src]...</span>")
		if(magazine.ammo_count())
			afterattack(user, user)	//and again
			user.visible_message("<span class='danger'>[src] goes off!</span>", "<span class='userdanger'>[src] goes off in your face!</span>")
			return TRUE
		if(I.use_tool(src, user, 30))
			if(magazine.ammo_count())
				to_chat(user, "<span class='warning'>You can't modify it!</span>")
				return
			magazine.caliber = list("38")
			desc = initial(desc)
			to_chat(user, "<span class='notice'>You remove the modifications on [src]. Now it will fire .38 rounds.</span>")
	return TRUE


/obj/item/gun/ballistic/revolver/requiem
	name = "\improper Requiem"
	desc = "Массивный тяжелый штурмовой револьвер НаноТрейзен под патрон 12,7x55 мм. Выдано в небольших количествах Центральному командованию и органам защиты активов. Цилиндр рассчитан только на патроны 12,7x55 мм, а не на .357."
	icon = 'modular_bluemoon/icons/obj/guns/requiem_revolver.dmi'
	icon_state = "revolver"
	item_state = "revolver"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/requiem_revolver_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/requiem_revolver_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/requiem127
	w_class = WEIGHT_CLASS_NORMAL
	weapon_weight = WEAPON_HEAVY
	fire_sound = 'modular_bluemoon/sound/weapons/re9_requiem_fire.ogg'
	recoil = 6
	dir_recoil_amp = 7
	slowdown = 0.15
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_POCKETS

/obj/item/gun/ballistic/revolver/requiem/update_icon_state()
	. = ..()
	icon = 'modular_bluemoon/icons/obj/guns/requiem_revolver.dmi'
	if(suppressed || sawn_off)
		return
	if(!get_ammo(0, 0))
		icon_state = "revolver_open"
	else
		icon_state = "revolver"
	item_state = icon_state

/obj/item/gun/ballistic/revolver/requiem/shoot_live_shot(mob/living/user, pointblank = FALSE, mob/pbtarget, message = 1, stam_cost = 0)
	. = ..()
	if(user?.client)
		shake_camera(user, 2, 2)

/obj/item/gun/ballistic/revolver/mateba
	name = "\improper Unica 6 auto-revolver"
	desc = "Мощный ретро-авторевольвер, обычно используемый офицерами армии Новороссии. Использует патроны .357."
	icon_state = "mateba" //Поменял стандартную иконку Револьвера Русских.
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_POCKETS

/obj/item/gun/ballistic/revolver/golden
	name = "\improper Golden revolver"
	desc = "Это не игра, никогда не было никакого шоу, И я с радостью пристрелю самую пожилую женщину, которую ты знаешь. Использует патроны .357."
	icon_state = "goldrevolver"
	fire_sound = 'sound/weapons/resonator_blast.ogg'
	recoil = 8
	dir_recoil_amp = 5 // 40 directional recoil is already really funny
	pin = /obj/item/firing_pin

/obj/item/gun/ballistic/revolver/nagant
	name = "\improper Nagant revolver"
	desc = "Старая модель револьвера, зародившаяся в России. Способен подавляться. Использует патроны 7,62x38 ммR."
	icon_state = "nagant"
	can_suppress = TRUE
	fire_sound = "sound/weapons/revolvershot2.ogg"

	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/rev762


// A gun to play Russian Roulette!
// You can spin the chamber to randomize the position of the bullet.

/obj/item/gun/ballistic/revolver/russian
	name = "\improper Russian revolver"
	desc = "Револьвер российского производства для застольных игр. Использует патроны .357 и имеет механизм, требующий вращения патронника перед каждым нажатием на спусковой крючок."
	icon_state = "russianrevolver"
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/rus357
	var/spun = FALSE

/obj/item/gun/ballistic/revolver/russian/do_spin()
	. = ..()
	spun = TRUE

/obj/item/gun/ballistic/revolver/russian/Initialize(mapload)
	. = ..()
	do_spin()
	spun = TRUE
	update_icon()

/obj/item/gun/ballistic/revolver/russian/attackby(obj/item/A, mob/user, params)
	..()
	if(get_ammo() > 0)
		spin()
		spun = TRUE
	update_icon()
	A.update_icon()
	return

/obj/item/gun/ballistic/revolver/russian/attack_self(mob/user)
	if(!spun)
		spin()
		spun = TRUE
		return
	..()

/obj/item/gun/ballistic/revolver/russian/afterattack(atom/target, mob/living/user, flag, params)
	. = ..(null, user, flag, params)

	if(flag)
		if(!(target in user.contents) && ismob(target))
			if(user.a_intent == INTENT_HARM) // Flogging action
				return

	if(isliving(user))
		if(!can_trigger_gun(user))
			return
	if(target != user)
		if(ismob(target))
			to_chat(user, "<span class='warning'>A mechanism prevents you from shooting anyone but yourself!</span>")
		return

	if(ishuman(user))
		var/mob/living/carbon/human/H = user
		if(!spun)
			to_chat(user, "<span class='warning'>You need to spin \the [src]'s chamber first!</span>")
			return

		spun = FALSE

		if(chambered)
			var/obj/item/ammo_casing/AC = chambered
			if(AC.fire_casing(user, user))
				playsound(user, fire_sound, 50, 1)
				var/zone = check_zone(user.zone_selected)
				var/obj/item/bodypart/affecting = H.get_bodypart(zone)
				if(zone == BODY_ZONE_HEAD || zone == BODY_ZONE_PRECISE_EYES || zone == BODY_ZONE_PRECISE_MOUTH)
					shoot_self(user, affecting)
				else
					user.visible_message("<span class='danger'>[user.name] cowardly fires [src] at [user.ru_ego()] [affecting.name]!</span>", "<span class='userdanger'>You cowardly fire [src] at your [affecting.name]!</span>", "<span class='italics'>You hear a gunshot!</span>")
				chambered = null
				return

		user.visible_message("<span class='danger'>*click*</span>")
		balloon_alert(user, "Щёлк!")
		playsound(src, "gun_dry_fire", 30, 1)

/obj/item/gun/ballistic/revolver/russian/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, stam_cost = 0)
	add_fingerprint(user)
	playsound(src, "gun_dry_fire", 30, TRUE)
	user.visible_message("<span class='danger'>[user.name] tries to fire \the [src] at the same time, but only succeeds at looking like an idiot.</span>", "<span class='danger'>\The [src]'s anti-combat mechanism prevents you from firing it at the same time!</span>")

/obj/item/gun/ballistic/revolver/russian/proc/shoot_self(mob/living/carbon/human/user, affecting = BODY_ZONE_HEAD)
	user.apply_damage(300, BRUTE, affecting)
	user.visible_message("<span class='danger'>[user.name] fires [src] at [user.ru_ego()] head!</span>", "<span class='userdanger'>You fire [src] at your head!</span>", "<span class='italics'>You hear a gunshot!</span>")

/obj/item/gun/ballistic/revolver/russian/soul
	name = "cursed Russian revolver"
	desc = "Чтобы сыграть с этим револьвером, нужно поставить на карту всю свою душу."

/obj/item/gun/ballistic/revolver/russian/soul/shoot_self(mob/living/user)
	..()
	var/obj/item/soulstone/anybody/SS = new /obj/item/soulstone/anybody(get_turf(src))
	if(!SS.transfer_soul("FORCE", user)) //Something went wrong
		qdel(SS)
		return
	user.visible_message("<span class='danger'>[user.name]'s soul is captured by \the [src]!</span>", "<span class='userdanger'>You've lost the gamble! Your soul is forfeit!</span>")

/////////////////////////////
// DOUBLE BARRELED SHOTGUN //
/////////////////////////////

/obj/item/gun/ballistic/revolver/doublebarrel
	name = "double-barreled shotgun"
	icon = 'icons/obj/guns/projectile.dmi'
	desc = "Настоящая классика."
	icon_state = "dshotgun"
	item_state = "dshotgun-wielded"
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_MEDIUM
	recoil = 1
	pb_knockback = 3 // У двустволки отбрасывание в упор сильнее
	force = 10
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BACK
	mag_type = /obj/item/ammo_box/magazine/internal/shot/dual
	sawn_desc = "Omar's coming!"
	obj_flags = UNIQUE_RENAME
	unique_reskin = list(
		"Default" = list("icon_state" = "dshotgun"),
		"Dark Red Finish" = list("icon_state" = "dshotgun-d"),
		"Ash" = list("icon_state" = "dshotgun-f"),
		"Faded Grey" = list("icon_state" = "dshotgun-g"),
		"Maple" = list("icon_state" = "dshotgun-l"),
		"Rosewood" = list("icon_state" = "dshotgun-p")
	)

/obj/item/gun/ballistic/revolver/doublebarrel/attackby(obj/item/A, mob/user, params)
	..()
	if(istype(A, /obj/item/ammo_box) || istype(A, /obj/item/ammo_casing))
		chamber_round()
	if(A.tool_behaviour == TOOL_SAW || istype(A, /obj/item/gun/energy/plasmacutter))
		sawoff(user)
	if(istype(A, /obj/item/melee/transforming/energy))
		var/obj/item/melee/transforming/energy/W = A
		if(W.active)
			sawoff(user)

/obj/item/gun/ballistic/revolver/doublebarrel/attack_self(mob/living/user)
	var/num_unloaded = 0
	while (get_ammo() > 0)
		var/obj/item/ammo_casing/CB
		CB = magazine.get_round(0)
		chambered = null
		CB.forceMove(drop_location())
		CB.update_icon()
		num_unloaded++
	if (num_unloaded)
		to_chat(user, "<span class='notice'>You break open \the [src] and unload [num_unloaded] shell\s.</span>")
	else
		to_chat(user, "<span class='warning'>[src] is empty!</span>")

/////////////////////////////
//   IMPROVISED SHOTGUN    //
/////////////////////////////

/obj/item/gun/ballistic/revolver/doublebarrel/improvised
	name = "improvised shotgun"
	desc = "Кое-как собранное ружьё с переломным стволом. Менее эффективно расходует боеприпасы, чем полноценный дробовик, но всё ещё бьёт сильно."
	icon_state = "ishotgun"
	item_state = "shotgun"
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_MEDIUM // prevents shooting 2 at once, but doesn't require 2 hands
	force = 10
	slot_flags = null
	mag_type = /obj/item/ammo_box/magazine/internal/shot/improvised
	sawn_desc = "I'm just here for the gasoline."
	unique_reskin = list(
		"Default" = list("icon_state" = "ishotgun"),
		"Cobbled" = list("icon_state" = "old_ishotgun")
	)
	var/slung = FALSE

/obj/item/gun/ballistic/revolver/doublebarrel/improvised/attackby(obj/item/A, mob/user, params)
	..()
	if(istype(A, /obj/item/stack/cable_coil) && !sawn_off)
		if(A.use_tool(src, user, 0, 10, skill_gain_mult = EASY_USE_TOOL_MULT))
			slot_flags = ITEM_SLOT_BACK
			to_chat(user, "<span class='notice'>You tie the lengths of cable to the shotgun, making a sling.</span>")
			slung = TRUE
			update_icon()
		else
			to_chat(user, "<span class='warning'>You need at least ten lengths of cable if you want to make a sling!</span>")

/obj/item/gun/ballistic/revolver/doublebarrel/improvised/update_overlays()
	. = ..()
	if(slung)
		. += "[icon_state]sling"

/obj/item/gun/ballistic/revolver/doublebarrel/improvised/sawoff(mob/user)
	. = ..()
	if(. && slung) //sawing off the gun removes the sling
		new /obj/item/stack/cable_coil(get_turf(src), 10)
		slung = 0
		update_icon()

/obj/item/gun/ballistic/revolver/doublebarrel/improvised/sawn
	name = "sawn-off improvised shotgun"
	desc = "Ствол и приклад укорочены, так что ружьё помещается в рюкзак. Если дорожите запястьями, не стреляйте из двух таких одновременно."
	icon_state = "ishotgun"
	item_state = "gun"
	w_class = WEIGHT_CLASS_NORMAL
	sawn_off = TRUE
	slot_flags = ITEM_SLOT_BELT
	weapon_weight = WEAPON_MEDIUM

/obj/item/gun/ballistic/revolver/reverse //Fires directly at its user... unless the user is a clown, of course.
	clumsy_check = 0

/obj/item/gun/ballistic/revolver/reverse/can_trigger_gun(mob/living/user)
	if((HAS_TRAIT(user, TRAIT_CLUMSY)) || (user.mind && HAS_TRAIT(user.mind, TRAIT_CLOWN_MENTALITY)))
		return ..()
	if(process_fire(user, user, FALSE, null, BODY_ZONE_HEAD))
		user.visible_message("<span class='warning'>[user] somehow manages to shoot себя in the face!</span>", "<span class='userdanger'>You somehow shoot yourself in the face! How the hell?!</span>")
		user.emote("realagony")
		user.drop_all_held_items()
		user.DefaultCombatKnockdown(80)

// -------------- Gatfruit Revolver -------------
// Вырастает из гатфрута. Барабан намертво запечатан смолой, поэтому перезарядить его нельзя.
/obj/item/gun/ballistic/revolver/gatfruit
	name = "\improper .357 gatfruit revolver"
	desc = "Подозрительный револьвер, выросший из гатфрута. Его цилиндр залит затвердевшей растительной смолой, что делает перезарядку невозможной."

/obj/item/gun/ballistic/revolver/gatfruit/attackby(obj/item/A, mob/user, params)
	if(istype(A, /obj/item/ammo_box) || istype(A, /obj/item/ammo_casing))
		to_chat(user, span_warning("The [src]'s cylinder is fused shut — you can't reload it!"))
		return TRUE
	return ..()

/obj/item/gun/ballistic/revolver/gatfruit/examine(mob/user)
	. = ..()
	. += span_notice("The cylinder is sealed with hardened plant resin. It cannot be reloaded.")

// Испорченный плод. Внешне неотличим от обычного револьвера: имя, описание и иконка наследуются.
/obj/item/gun/ballistic/revolver/gatfruit/bad

/obj/item/gun/ballistic/revolver/gatfruit/bad/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, stam_cost = 0)
	if(user && chambered?.BB)
		user.visible_message(
			span_danger("[user]'s [src] jerks in [user.ru_ego()] hands and goes off right in [user.ru_ego()] face!"),
			span_userdanger("The [src] jerks in your hands and fires straight into your face!"),
			span_italics("You hear a gunshot!"),
		)
		target = user
		zone_override = BODY_ZONE_HEAD
		message = FALSE
	return ..()

// -------------- HoS Modular Weapon System -------------
// ---------- Code originally from VoreStation ----------
/obj/item/gun/ballistic/revolver/mws
	name = "MWS-01 'Big Iron'"
	desc = "Модульная оружейная система-01. Помещается в набедренной кобуре."
	icon = 'icons/obj/guns/projectile.dmi'
	icon_state = "mws"
	fire_sound = 'sound/weapons/MWSfire.ogg' //i spent 1 hour making a cool sound but byond just compresses it to shit so have this instead >:(
	mag_type = /obj/item/ammo_box/magazine/mws_mag
	spawnwithmagazine = FALSE
	recoil = 0
	can_flashlight = 1
	flight_x_offset = 21
	flight_y_offset = 10

	var/charge_sections = 6

/obj/item/gun/ballistic/revolver/mws/examine(mob/user)
	. = ..()
	. += span_notice("Alt-click для извлечения магазина.")

/obj/item/gun/ballistic/revolver/mws/shoot_with_empty_chamber(mob/living/user as mob|obj)
	process_chamber(user)
	if(!chambered || !chambered.BB)
		to_chat(user, span_danger("*click*"))
		playsound(src, "gun_dry_fire", 30, 1)


/obj/item/gun/ballistic/revolver/mws/process_chamber(mob/living/user)
	if(chambered && !chambered.BB) //if BB is null, i.e the shot has been fired...
		var/obj/item/ammo_casing/mws_batt/shot = chambered
		if(shot.cell.charge >= shot.e_cost)
			shot.chargeshot()
		else
			for(var/B in magazine.stored_ammo)
				var/obj/item/ammo_casing/mws_batt/other_batt = B
				if(istype(other_batt,shot) && other_batt.cell.charge >= other_batt.e_cost)
					switch_to(other_batt, user)
					break
	update_icon()

/obj/item/gun/ballistic/revolver/mws/proc/switch_to(obj/item/ammo_casing/mws_batt/new_batt, mob/living/user)
	if(ishuman(user))
		if(chambered && new_batt.type == chambered.type)
			to_chat(user, span_warning("[src] начинает тратить следующую батарею, [new_batt.type_name]."))
		else
			to_chat(user, span_warning("[src] теперь использует [new_batt.type_name]."))

	chambered = new_batt
	update_icon()

/obj/item/gun/ballistic/revolver/mws/attack_self(mob/living/user)
	if(!chambered)
		return

	var/list/stored_ammo = magazine.stored_ammo

	if(stored_ammo.len == 1)
		return //silly you.

	//Find an ammotype that ISN'T the same, or exhaust the list and don't change.
	var/our_slot = stored_ammo.Find(chambered)

	for(var/index in 1 to stored_ammo.len)
		var/true_index = ((our_slot + index - 1) % stored_ammo.len) + 1 // Stupid ONE BASED lists!
		var/obj/item/ammo_casing/mws_batt/next_batt = stored_ammo[true_index]
		if(chambered != next_batt && !istype(next_batt, chambered.type) && next_batt.cell.charge >= next_batt.e_cost)
			switch_to(next_batt, user)
			break

/obj/item/gun/ballistic/revolver/mws/AltClick(mob/living/user)
	.=..()
	if(magazine)
		user.put_in_hands(magazine)
		magazine.update_icon()
		if(magazine.ammo_count())
			playsound(src, 'sound/weapons/gun_magazine_remove_full.ogg', 70, 1)
		else
			playsound(src, "gun_remove_empty_magazine", 70, 1)
		magazine = null
		to_chat(user, span_notice("Вы извлекли магазин из [src]."))
		if(chambered)
			chambered = null
		update_icon()

/obj/item/gun/ballistic/revolver/mws/update_overlays()
	.=..()
	if(!chambered)
		return

	var/obj/item/ammo_casing/mws_batt/batt = chambered
	var/batt_color = batt.type_color //Used many times

	//Mode bar
	var/image/mode_bar = image(icon, icon_state = "[initial(icon_state)]_type")
	mode_bar.color = batt_color
	. += mode_bar

	//Barrel color
	var/mutable_appearance/barrel_color = mutable_appearance(icon, "[initial(icon_state)]_barrel", color = batt_color)
	barrel_color.alpha = 150
	. += barrel_color

	//Charge bar
	var/ratio = can_shoot() ? CEILING(clamp(batt.cell.charge / batt.cell.maxcharge, 0, 1) * charge_sections, 1) : 0
	for(var/i = 0, i < ratio, i++)
		var/mutable_appearance/charge_bar = mutable_appearance(icon,  "[initial(icon_state)]_charge", color = batt_color)
		charge_bar.pixel_x = i
		. += charge_bar

/////////////////////////////
//    Новые револьверы     //
/////////////////////////////

/obj/item/gun/ballistic/revolver/Condemnation
	name = "\improper Condemnation"
	desc = "Мрачный предвестник, облаченный в черненую сталь и замысловатую золотую гравюру. Осуждение не ищет покаяния; оно ищет конца. Он предназначен для того, чтобы заглянуть во тьму Байу, взвесить грехи нечестивцев и вынести тяжелый приговор калибра .45, который отправит их прямо в пропасть."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/Apostle.ogg"
	icon_state = "condemnation"
	item_state = "condemnation"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/requiem_revolver_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/requiem_revolver_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/cowboy
	dual_wield_spread = 10
	w_class = WEIGHT_CLASS_NORMAL
	recoil = 0.25
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_POCKETS

/obj/item/gun/ballistic/revolver/Salvation
	name = "\improper Salvation"
	desc = "Безупречное зеркало со своим темным двойником, выкованное из холодного серебра и украшенное золотой филигранью. Спасение представляет собой последнее милосердие Ордена. Он воспламеняется не по злобе, но для очищения плоти и освобождения развращенных душ от земных мук, даруя мир через кровь и огонь."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/Apostle.ogg"
	icon_state = "salvation"
	item_state = "salvation"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/requiem_revolver_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/requiem_revolver_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/cowboy
	dual_wield_spread = 10
	w_class = WEIGHT_CLASS_NORMAL
	recoil = 0.25
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_POCKETS

/obj/item/gun/ballistic/revolver/proc/try_dual_buscadero_reload(mob/living/user)
	// 1. Проверка пояса buscadero на талии
	var/obj/item/storage/belt/buscadero/belt = user.get_item_by_slot(ITEM_SLOT_BELT)
	if(!istype(belt))
		return FALSE

	// 2. Проверка наличия второго револьвера в неактивной руке
	var/obj/item/gun/ballistic/revolver/offhand_rev = user.get_inactive_held_item()
	if(!istype(offhand_rev))
		return FALSE

	var/reloaded_any = FALSE

	// 3. Полностью вытряхивает старые гильзы из основного револьвера на пол
	src.chambered = null
	if(src.magazine && src.magazine.stored_ammo && src.magazine.stored_ammo.len)
		for(var/i = src.magazine.stored_ammo.len; i > 0; i--)
			var/obj/item/ammo_casing/CB = src.magazine.stored_ammo[i]
			if(CB)
				src.magazine.stored_ammo[i] = null
				CB.forceMove(src.drop_location())
				CB.bounce_away(FALSE, NONE)
				reloaded_any = TRUE

	// 4. Полностью вытряхивает старые гильзы из второго револьвера на пол
	if(offhand_rev && offhand_rev.magazine && offhand_rev.magazine.stored_ammo && offhand_rev.magazine.stored_ammo.len)
		offhand_rev.chambered = null
		for(var/i = offhand_rev.magazine.stored_ammo.len; i > 0; i--)
			var/obj/item/ammo_casing/CB = offhand_rev.magazine.stored_ammo[i]
			if(CB)
				offhand_rev.magazine.stored_ammo[i] = null
				CB.forceMove(offhand_rev.drop_location())
				CB.bounce_away(FALSE, NONE)
				reloaded_any = TRUE

	// Собирает все рассыпные патроны из пояса в отдельный список
	var/list/bullets_in_belt = list()
	for(var/obj/item/ammo_casing/B in belt.contents)
		bullets_in_belt += B

	// 5. ЗАРЯЖАЕТ ПАТРОНЫ ПОШТУЧНО ПРЯМО ИЗ ПОЯСА
	var/actual_reload_success = FALSE

	// Перебирает найденные на поясе патроны
	for(var/obj/item/ammo_casing/bullet in bullets_in_belt)

		// Заряжает основной револьвер, пока в барабане есть место
		if(src.magazine?.give_round(bullet))
			actual_reload_success = TRUE
			continue // Берем следующий патрон из пояса

		// Если основной полный, заряжаем левый револьвер
		if(offhand_rev.magazine?.give_round(bullet))
			actual_reload_success = TRUE
			continue

	// --- 6. ОБНОВЛЯЕМ КАМОРЫ И ИНТЕРФЕЙС, ЕСЛИ ХОТЬ ЧТО-ТО ЗАРЯДИЛОСЬ ---
	if(actual_reload_success)
		if(src.magazine)
			src.magazine.update_icon()
			src.chamber_round(1) // Досылаем первый патрон (spin = 1 по вашему коду)
		if(offhand_rev && offhand_rev.magazine)
			offhand_rev.magazine.update_icon()
			offhand_rev.chamber_round(1)

	// --- 7. ИТОГИ ---
	if(actual_reload_success || reloaded_any)
		playsound(user, 'sound/weapons/bulletinsert.ogg', 60, 1)
		user.visible_message(
			"<span class='danger'>[user] ловким движением откидывает барабаны, с треском высыпая гильзы на пол, и вслепую забивает новые патроны из пояса [belt.name] прямо в каморы!</span>",
			"<span class='notice'>Вы ловко очистили каморы револьверов и зарядили их патронами из пояса.</span>"
		)
		src.update_icon()
		offhand_rev.update_icon()
		return TRUE

	return FALSE

/obj/item/gun/ballistic/revolver/Salvation/attack_self(mob/living/user)
	if(try_dual_buscadero_reload(user))
		return
	return ..()

/obj/item/gun/ballistic/revolver/Condemnation/attack_self(mob/living/user)
	if(try_dual_buscadero_reload(user))
		return
	return ..()

/obj/item/gun/ballistic/revolver/Apostle //сбухам новый револьвер, урон чуть больше чем енфорсер, меньше, чем у дека, лучше енфорсера разнообразием патрон
	name = "\improper Apostle"
	desc = "Точный инструмент священного закона, созданный для приходских стражей порядка. Его тяжелые патроны калибра .41 выносят твердый и неумолимый приговор, превращая каждый стандартный патруль в праведный крестовый поход по проклятым болотам."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/Apostle.ogg"
	icon_state = "apostle"
	item_state = "apostle"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/apostle

	fire_delay = 5
	w_class = WEIGHT_CLASS_NORMAL
	recoil = 0.5
	slot_flags = ITEM_SLOT_BELT
	unique_reskin = list(
		"Police" = list(
			"icon_state" = "apostle police"
		),"M29" = list(
			"icon_state" = "apostle m29"
		))


/obj/item/gun/ballistic/revolver/Dies_Irae //сбухам кит на револьвер для переделки под 308, но КРАЙНЕ МЕДЛЕННАЯ стрельба, плюс с двух рук, считай аналог винтовки с карго, но влезает в сумку ценой скорости стрельбы
	name = "\improper Dies Iraen"
	desc = "День Гнева проявился в холодном обветренном железе. Эта ручная пушка, переработанная с удлиненной рамой для патронов разрушительных винтовочных патронов, разбивает кости и изгоняет чудовищ с оглушительным ревом окончательного приговора."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/Dies_Irae.ogg"
	icon_state = "dies_irae"
	item_state = "apostle"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/dies_irae
	fire_delay = 15
	w_class = WEIGHT_CLASS_NORMAL
	recoil = 5
	slot_flags = ITEM_SLOT_BELT
	unique_reskin = list(
		"Police" = list(
			"icon_state" = "dies_irae police"
		),"M29" = list(
			"icon_state" = "dies_irae m29"
		),"Huntinh" = list(
			"icon_state" = "dies_irae hunt"))

/obj/item/gun/ballistic/revolver/Liturgy //Апгрейд на ревик сбух, чтоб было 18 патрон, енфорсеру всунули 28, ревику можно 18
	name = "\improper Liturgy"
	desc = "Механический грех, порожденный отчаянным фанатизмом. Его массивный, похожий на собор цилиндр питает неустанный поток огня, гарантируя, что свинцовая проповедь никогда не прервется, а заключительная служба не закончится до тех пор, пока улицы не будут очищены кровью и пеплом."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	icon_state = "liturgy"
	item_state = "apostle"
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/Apostle.ogg"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/liturgy
	fire_delay = 5
	w_class = WEIGHT_CLASS_NORMAL
	recoil = 0.5
	slot_flags = ITEM_SLOT_BELT
	unique_reskin = list(
		"Police" = list(
			"icon_state" = "liturgy police"
		),"M29" = list(
			"icon_state" = "liturgy m29"
		))

/obj/item/gun/ballistic/revolver/Passing_Bell //тупа секвоя из нью вегаса антагам, калибр 45 70 давно в игре, но его нахуй никто не использует
	name = "\improper Passing Bell"
	desc = "Титан с пятью выстрелами, созданный для мрачной задачи заключительных обрядов. Его огромный вес стабилизирует сильный удар полноразмерных винтовочных боеприпасов, гарантируя, что, когда звонит этот колокол, его громовое эхо сигнализирует о немедленном и абсолютном конце всего, что стоит на его пути."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	icon_state = "passing_bell"
	item_state = "passing_bell"
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/Dies_Irae.ogg"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/passing_bell
	w_class = WEIGHT_CLASS_NORMAL
	recoil = 3
	slot_flags = ITEM_SLOT_BELT

/obj/item/gun/ballistic/revolver/Exorcist  //Сделал тот самый револьвер судья, но для баланса ввел новый калибр, лор аккурейт 410
	name = "\improper Exorcist"
	desc = "Идеальное средство пространственного очищения. Удлиненный и тяжелый цилиндр превращает классический силуэт револьвера в чудовищный гибрид, способный стрелять плотными группами картечи. Никакое проклятие не сможет противостоять его взрыву, и ни один демон не сможет убежать от распространения его святого гнева."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	icon_state = "exorcist"
	item_state = "exorcist"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/winchester1897_shot.ogg'
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/exorcist
	fire_delay = 10
	w_class = WEIGHT_CLASS_NORMAL
	weapon_weight = WEAPON_MEDIUM //чтоб не стреляли с 2 рук, но не требовал вторую руку
	recoil = 5
	slot_flags = ITEM_SLOT_BELT

/obj/item/gun/ballistic/revolver/process_fire(atom/target, mob/living/user, message = TRUE, params = null, zone_override = "", bonus_spread = 0, stam_cost = 0)
	// Вызываем базовый выстрел (пуля/дробь вылетает во врага)
	. = ..()
	if(!.)
		return
	// Проверяем, что стрелок — живой человек
	if(!ishuman(user))
		return

	var/mob/living/carbon/human/H = user

	// СТРОГАЯ ПРОВЕРКА АКТИВНОГО ОРУЖИЯ: Стреляем ли мы сейчас из Dies_Irae или Exorcist?
	var/is_main_heavy = (istype(src, /obj/item/gun/ballistic/revolver/Dies_Irae) || istype(src, /obj/item/gun/ballistic/revolver/Exorcist))
	if(!is_main_heavy)
		return // Если в активной руке другой револьвер, ничего не делаем

	// СТРОГАЯ ПРОВЕРКА ВТОРОЙ РУКИ: Ищем тяжелое оружие во второй руке
	var/obj/item/offhand_item = H.get_inactive_held_item()

	// Проверяем, является ли предмет во второй руке тоже одним из этих двух револьверов
	var/is_offhand_heavy = (istype(offhand_item, /obj/item/gun/ballistic/revolver/Dies_Irae) || istype(offhand_item, /obj/item/gun/ballistic/revolver/Exorcist))

	if(!is_offhand_heavy)
		return // Если вторая рука пуста или там любой другой предмет (нож, фонарик, легкий пистолет) — вывиха НЕТ!

	// ВЫВИХ ПРАВОГО ПЛЕЧА (срабатывает только при стрельбе из двух тяжелых револьверов)
	var/obj/item/bodypart/r_arm = H.get_bodypart(BODY_ZONE_R_ARM)
	if(r_arm)
		r_arm.receive_damage(brute = 15, burn = 0, wound_bonus = 0)
		var/datum/wound/blunt/moderate/right_dislocation = new
		right_dislocation.apply_wound(r_arm)
		if(hasvar(r_arm, "enabled"))
			r_arm.vars["enabled"] = FALSE
		r_arm.update_appearance()

	//  ВЫВИХ ЛЕВЕГО ПЛЕЧА
	var/obj/item/bodypart/l_arm = H.get_bodypart(BODY_ZONE_L_ARM)
	if(l_arm)
		l_arm.receive_damage(brute = 15, burn = 0, wound_bonus = 0)
		var/datum/wound/blunt/moderate/left_dislocation = new
		left_dislocation.apply_wound(l_arm)
		if(hasvar(l_arm, "enabled"))
			l_arm.vars["enabled"] = FALSE
		l_arm.update_appearance()

	// БОЛЕВОЙ ШОК, ЭФФЕКТЫ И ПАДЕНИЕ ОРУЖИЯ
	to_chat(H, "<span class='userdanger'>Попытка выстрелить из двух тяжелых револьверов одновременно сокрушительной отдачей выбивает вам оба плеча!</span>")

	playsound(H.loc, 'sound/effects/wounds/crack1.ogg', 70, TRUE)

	// Персонаж роняет оба револьвера на пол
	H.drop_all_held_items()

	// Болевой ступор/паралич на 3.5 секунды
	H.Paralyze(35)


/obj/item/gun/ballistic/revolver/judgement
	name = "\improper Judgement"
	desc = "High Explosive .44 Magnum стреляет кинетическими или глицериновыми патронами, полезными для сценариев ближнего боя. Это единственное оружие в арсенале SRPA, сертифицированное для использования с глицериновыми патронами. Каждая пуля несет небольшой заряд взрывчатого вещества, который можно взорвать дистанционно с помощью переключателя рядом с спусковой скобой."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	icon_state = "judgement"
	item_state = "gun"
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/Judgement.ogg"
	lefthand_file = 'icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'icons/mob/inhands/weapons/guns_righthand.dmi'

	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/judgement

	var/list/active_beacons = list()

// бум на Z
/obj/item/gun/ballistic/revolver/judgement/attack_self(mob/living/user)
	if(!active_beacons || !active_beacons.len)
		to_chat(user, "<span class='warning'>Нет активных вживленных маячков в радиусе действия сети детонации.</span>")
		return TRUE

	to_chat(user, "<span class='userdanger'>Детонационный сигнал отправлен! Все заряды активированы!</span>")

	// Перебираем каждую запись в списке (если моб добавлен 3 раза, он бабахнет 3 раза)
	for(var/mob/living/carbon/C in active_beacons)
		if(C && !QDELETED(C))
			to_chat(C, "<span class='userdanger'>Вживленный внутри вас маячок детонирует по радиосигналу!</span>")

			var/turf/T = get_turf(C)
			if(T)
				new /obj/effect/temp_visual/kinetic_blast(T)
				playsound(T, 'sound/weapons/resonator_blast.ogg', 50, 1)
				playsound(T, 'sound/weapons/genhit2.ogg', 50, 1)

			C.ex_act(EXPLODE_LIGHT)

			// Поочередно удаляем по одному импланту-детонатору из его тела
			var/obj/item/gps/embed_gps/judgement_beacon_bomb/B = locate(/obj/item/gps/embed_gps/judgement_beacon_bomb) in C
			if(B)
				qdel(B)

	// Полностью очищаем память пушки
	active_beacons.Cut()
	return TRUE

/obj/item/gun/ballistic/revolver/anathema
	name = "Anathema"
	desc = "Боевое крещение одного действия. Такая установка не оставляет места для молитвы, мгновенно оставляя шрамы на плоти нечестивых безжалостным механическим терновым венцом. Он выглядит как револьвер одинарного действия, но курок слишком тугой, чтобы его можно было взвести одной рукой."
	icon_state = "anathema"
	w_class = WEIGHT_CLASS_NORMAL
	weapon_weight = WEAPON_HEAVY
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/apostle
	fire_delay = 3
	projectile_damage_multiplier = 0.8
	fire_select_modes = list(SELECT_SEMI_AUTOMATIC, SELECT_FULLY_AUTOMATIC)
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	item_state = "apostle"
	fire_sound = "modular_bluemoon/sound/weapons/anathema.ogg"
	load_sound = "modular_bluemoon/sound/weapons/anathema_reload.ogg"
	load_empty_sound = "modular_bluemoon/sound/weapons/anathema_reload.ogg"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_righthand.dmi'

/obj/item/gun/ballistic/revolver/Apostle/snub
	name = "\improper Apostle Snub"
	desc = "Точный инструмент священного закона, созданный для приходских стражей порядка. Его тяжелые патроны калибра .41 выносят твердый и неумолимый приговор, превращая каждый стандартный патруль в праведный крестовый поход по проклятым болотам."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/Apostle.ogg"
	icon_state = "apostle snub"
	item_state = "apostle"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/apostle
	projectile_damage_multiplier = 0.8
	fire_delay = 3
	w_class = WEIGHT_CLASS_SMALL
	recoil = 0.5
	slot_flags = ITEM_SLOT_BELT | ITEM_SLOT_POCKETS
	unique_reskin = list(
		"Police" = list(
			"icon_state" = "apostle police snub"
		),"M29" = list(
			"icon_state" = "apostle m29 snub"
		))

/obj/item/gun/ballistic/revolver/Mea_culpa
	name = "\improper Mea Culpa"
	desc = "Настоящее покаяние – это неустанный процесс. Это оружие с легким корпусом обрушивает стремительный дождь низкокалиберных приговоров, заставляя еретиков признаться посредством быстрого возмездия. Но для нераскаявшихся «Mea Culpa» таит в себе более мрачную правду. Одним щелчком переключателя он переключается в дополнительный режим — выпуская одиночный ревущий выстрел из дробовика, который вырывает окончательное признание прямо из груди грешника."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/Apostle.ogg"
	icon_state = "Mea_culpa"
	item_state = "apostle"
	lefthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_lefthand.dmi'
	righthand_file = 'modular_bluemoon/icons/mob/inhands/weapons/revolver_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/mea_culpa

	var/obj/item/gun/ballistic/underbarrel

	projectile_damage_multiplier = 1.1
	fire_delay = 1
	w_class = WEIGHT_CLASS_NORMAL
	recoil = 0.5
	slot_flags = ITEM_SLOT_BELT

/obj/item/gun/ballistic/revolver/Mea_culpa/Initialize(mapload)
	. = ..()
	underbarrel = new /obj/item/gun/ballistic/revolver/doublebarrel/improvised(src)

/obj/item/gun/ballistic/revolver/Mea_culpa/altafterattack(atom/target, mob/living/user, proximity_flag, params)
	if(!underbarrel || !istype(user))
		return ..()
	underbarrel.afterattack(target, user, proximity_flag, params)
	return TRUE

/obj/item/gun/ballistic/revolver/Mea_culpa/attackby(obj/item/A, mob/user, params)
	if(underbarrel && istype(A, /obj/item/ammo_casing/shotgun))
		return underbarrel.attackby(A, user, params)
	return ..()

/obj/item/gun/ballistic/revolver/Misericordia
	name = "\improper Misericordia "
	desc = "Это оружие, когда-то представлявшее собой скромное орудие калибра .410, претерпело бурное возрождение, став величайшим актом изящества. Теперь «Misericordia» представляет собой чудовищный револьвер-дробовик с сокрушительной мощью 12-го калибра, созданный для того, чтобы даровать абсолютное отпущение грехов. Милосердием оно называется не потому, что щадит нечестивцев, а потому, что не оставляет им ничего страдать. Длинный и тяжелый ствол выпускает ревущий поток священного огня, который разрывает плоть, кости и сухожилия за один удар сердца. Прекрасный, катастрофический конец для тех, кого уже невозможно спасти."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	icon_state = "Misericordia"
	item_state = "308"
	fire_sound = 'modular_bluemoon/fluffs/sound/weapon/winchester1897_shot.ogg'
	lefthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/exorcist_big

	fire_delay = 10
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_HEAVY
	recoil = 5

	unique_reskin = list(
		"Default" = list(
			"icon" = 'modular_bluemoon/icons/obj/guns/revolvers.dmi',
			"icon_state" = "Misericordia",
		),
		"Bobr" = list(
			"icon" = 'modular_bluemoon/icons/bitrunning/guns_32.dmi',
			"icon_state" = "bobr",
		),
	)

/obj/item/gun/ballistic/revolver/Misericordia/bobr
	name = "\improper Bobr 12 GA revolver"
	desc = "Устаревшее личное оружие, изредка встречающееся у членов CIN. Револьверная конструкция с барабаном на пять ружейных патронов. Да, именно ружейных: эта штука стреляет патронами 12-го калибра."
	icon = 'modular_bluemoon/icons/bitrunning/guns_32.dmi'
	icon_state = "bobr"

/obj/item/gun/ballistic/revolver/Sanctum_Officium
	name = "\improper Sanctum Officium "
	desc = "Бюрократия Святой Инквизиции огромна, холодна и абсолютна. Эта переделка длинноствольного карабина воплощает в себе ту самую жесткость. Оснащенный тяжелым, неподатливым плечевым прикладом и удлиненным холоднокованым стволом, «Sanctum Officium» превращает простое личное оружие в расчетливый инструмент для стрельбы на дальних дистанциях. Он устраняет хаотическое покачивание человеческих рук, гарантируя, что постановление Бюро будет передано с математической, отдаленной точностью. Когда это оружие говорит, это не выражение гнева — это последняя, ​​не подлежащая обжалованию подпись на смертном приговоре еретику."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/Dies_Irae.ogg"
	icon_state = "Sanctum_Officium"
	item_state = "308"
	lefthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/dies_irae
	dual_wield_spread = 100
	fire_delay = 10
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_HEAVY
	recoil = 5
	slot_flags = ITEM_SLOT_BELT

/obj/item/gun/ballistic/revolver/Sanctum_Officium/optic
	name = "\improper Sanctum Officium sniper"
	desc = "Бюрократия Святой Инквизиции огромна, холодна и абсолютна. Эта переделка длинноствольного карабина воплощает в себе ту самую жесткость. Оснащенный тяжелым, неподатливым плечевым прикладом и удлиненным холоднокованым стволом, «Sanctum Officium» превращает простое личное оружие в расчетливый инструмент для стрельбы на дальних дистанциях. Он устраняет хаотическое покачивание человеческих рук, гарантируя, что постановление Бюро будет передано с математической, отдаленной точностью. Когда это оружие говорит, это не выражение гнева — это последняя, ​​не подлежащая обжалованию подпись на смертном приговоре еретику."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/Dies_Irae.ogg"
	icon_state = "Sanctum_Officium scope"
	item_state = "308"
	lefthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/dies_irae
	fire_delay = 10
	zoomable = TRUE
	scope_range = 2
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_HEAVY
	recoil = 5
	slot_flags = ITEM_SLOT_BELT

/obj/item/gun/ballistic/revolver/drilling
	name = "\improper Священный Трибунал"
	desc = "Суд на месте, не требующий присяжных. Две высокоточные карающие доктрины калибра .308 выносят приговор на дистанции, а тяжелый патрон 12-го калибра приводит его в исполнение в упор. Когда говорят все три ствола, дело считается закрытым навсегда."
	icon = 'modular_bluemoon/icons/obj/guns/revolvers.dmi'
	fire_sound = "modular_bluemoon/fluffs/sound/weapon/Dies_Irae.ogg"
	icon_state = "drilling"
	item_state = "308"
	lefthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_righthand.dmi'
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/drilling

	var/obj/item/gun/ballistic/underbarrel

	projectile_damage_multiplier = 1.1
	fire_delay = 5
	w_class = WEIGHT_CLASS_BULKY
	recoil = 10

/obj/item/gun/ballistic/revolver/drilling/Initialize(mapload)
	. = ..()
	underbarrel = new /obj/item/gun/ballistic/revolver/doublebarrel/improvised(src)

/obj/item/gun/ballistic/revolver/drilling/altafterattack(atom/target, mob/living/user, proximity_flag, params)
	if(!underbarrel || !istype(user))
		return ..()
	underbarrel.afterattack(target, user, proximity_flag, params)
	return TRUE

/obj/item/gun/ballistic/revolver/drilling/attackby(obj/item/A, mob/user, params)
	if(underbarrel && istype(A, /obj/item/ammo_casing/shotgun))
		return underbarrel.attackby(A, user, params)
	return ..()

/obj/item/gun/ballistic/revolver/drilling/Destroy()
	QDEL_NULL(underbarrel)
	return ..()

/obj/item/gun/ballistic/revolver/drilling/sawed
	name = "\improper Заочный приговор"
	fire_delay = 10
	recoil = 20
	desc = "Модификация Трибунала для тех, у кого нет времени на долгие разбирательства. Отпиленные стволы заставляют винтовочные пули .308 свистеть с непредсказуемой траекторией, а 12-й калибр превратился в огненное дыхание преисподней. Оружие ближнего боя, где каждый выстрел это автоматическое признание вины"
	icon_state = "drilling sawed"
	w_class = WEIGHT_CLASS_NORMAL

/obj/item/gun/ballistic/revolver/drilling/sawed/Initialize(mapload)
	. = ..()
	underbarrel.recoil = recoil
	underbarrel.fire_delay = fire_delay

/obj/item/gun/ballistic/revolver/drilling/sawed/hatchet
	name = "\improper Палач Трибунала"
	desc = "Финальная, кровавая стадия правосудия. Под укороченные стволы намертво вварено тяжелое стальное лезвие. Два патрона .308 калибра ломают кости врага на подходе, 12-й калибр разрывает его плоть, а топор ставит жирную, неоспоримую точку. В этом оружии больше нет святости только чистая, механическая неизбежность наказания"
	icon_state = "drilling sawed hatchet"
	force = 15
	sharpness = SHARP_EDGED
