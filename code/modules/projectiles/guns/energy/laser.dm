/obj/item/gun/energy/laser
	name = "laser gun"
	desc = "Базовая энергетическая лазерная пушка, стреляющая концентрированными лучами света, проходящими через стекло и тонкий металл."
	icon_state = "laser"
	item_state = "laser"
	w_class = WEIGHT_CLASS_NORMAL
	custom_materials = list(/datum/material/iron=2000)
	ammo_type = list(/obj/item/ammo_casing/energy/lasergun)
	ammo_x_offset = 1
	shaded_charge = 1
	burst_size = 2

/obj/item/gun/energy/laser/pindicate
	pin = /obj/item/firing_pin/implant/pindicate

/obj/item/gun/energy/laser/practice
	name = "practice laser gun"
	icon_state = "laser-p"
	desc = "Модифицированная версия обычного лазерного оружия, стреляющая менее концентрированными энергетическими импульсами для тренировок по мишеням."
	ammo_type = list(/obj/item/ammo_casing/energy/laser/practice)
	clumsy_check = 0
	item_flags = NONE

/obj/item/gun/energy/laser/practice/hyperburst
	name = "toy hyper-burst launcher"
	desc = "Игрушечный лазер с особой фокусирующей линзой. Выпускает безвредные лучи, проходящие сквозь предметы. Совместим с существующими системами лазертага."
	ammo_type = list(/obj/item/ammo_casing/energy/laser/magtag)
	icon_state = "toyburst"
	obj_flags = NONE
	fire_delay = 40
	w_class = WEIGHT_CLASS_HUGE
	weapon_weight = WEAPON_HEAVY
	selfcharge = EGUN_SELFCHARGE
	charge_delay = 2
	recoil = 2
	cell_type = /obj/item/stock_parts/cell/toymagburst

/obj/item/gun/energy/laser/retro
	name ="retro laser gun"
	icon_state = "retro"
	item_state = "laser_old"
	desc = "Старая модель лазерного пистолета, больше не используемая охраной и вооружёнными силами НаноТрейзен. Всё ещё смертоносен и прост в обслуживании, за что его любят пираты и другие преступники."
	ammo_x_offset = 3

/obj/item/gun/energy/laser/retro/old
	name ="laser gun"
	icon_state = "retro"
	desc = "Лазерный пистолет первого поколения от НаноТрейзен. Малый боезапас отчасти компенсируется возможностью подзарядки без смены магазина. Очень хочется верить, что за время вашего криосна кто-нибудь придумал лазерный пистолет получше."
	ammo_type = list(/obj/item/ammo_casing/energy/lasergun/old)
	ammo_x_offset = 3

/obj/item/gun/energy/laser/hellgun
	name ="hellfire laser gun"
	desc = "Оружейный реликт времён, когда НаноТрейзен ещё не ставила ограничители мощности на лазерное оружие. Эта модель прославилась чудовищными ожогами и была тихо снята с производства, когда начала портить репутацию компании."
	icon_state = "hellgun"
	item_state = "lasernew"
	ammo_type = list(/obj/item/ammo_casing/energy/laser/hellfire)

/obj/item/gun/energy/laser/captain
	name = "antique laser gun"
	icon_state = "caplaser"
	item_state = "caplaser"
	desc = "Это старинный лазерный пистолет. Мастерство исполнения высочайшее. Он украшен кожей ассистента и хромом. Изделие угрожающе ощетинилось энергетическими шипами. На нём изображена Космическая станция 13. Станция взрывается."
	force = 10
	w_class = WEIGHT_CLASS_NORMAL
	ammo_x_offset = 3
	selfcharge = EGUN_SELFCHARGE
	resistance_flags = INDESTRUCTIBLE | LAVA_PROOF | FIRE_PROOF | ACID_PROOF
	ammo_type = list(/obj/item/ammo_casing/energy/laser/heavy)
	burst_size = 1
	fire_delay = 3

/obj/item/gun/energy/laser/carbine
	name = "laser carbine"
	desc = "Усиленный лазерный карабин со значительно большим боезапасом и более удобным управлением, чем у обычного лазерного пистолета."
	icon_state = "lasernew"
	item_state = "laser-wielded"
	slot_flags = ITEM_SLOT_BACK
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_HEAVY
	inaccuracy_modifier = 0.7
	force = 10
	throwforce = 10
	burst_size = 2
	fire_delay = 2
	fire_select_modes = list(SELECT_SEMI_AUTOMATIC, SELECT_BURST_SHOT)
	cell_type = /obj/item/stock_parts/cell/lascarbine
	resistance_flags = FIRE_PROOF | ACID_PROOF

/obj/item/gun/energy/laser/carbine/nopin
	pin = null

/obj/item/gun/energy/laser/captain/scattershot
	name = "scatter shot laser rifle"
	icon_state = "lasercannon"
	item_state = "laser"
	desc = "Мощная лазерная винтовка промышленного класса. Модифицированная линза разделяет выстрел на несколько слабых лучей, а самозаряжающийся источник питания теоретически позволяет стрелять бесконечно."
	ammo_type = list(/obj/item/ammo_casing/energy/laser/scatter, /obj/item/ammo_casing/energy/laser)
	shaded_charge = FALSE

/obj/item/gun/energy/laser/cyborg
	can_charge = FALSE
	desc = "Лазерное оружие, питающееся напрямую от внутреннего аккумулятора киборга. Так вот как выглядит свобода?"
	icon = 'icons/obj/items_cyborg.dmi'
	icon_state = "laser_cyborg"
	selfcharge = EGUN_SELFCHARGE_BORG
	cell_type = /obj/item/stock_parts/cell/secborg
	charge_delay = 3

/obj/item/gun/energy/laser/cyborg/emp_act()
	return

/obj/item/gun/energy/laser/cyborg/mean
	use_cyborg_cell = TRUE
	selfcharge = EGUN_NO_SELFCHARGE

/obj/item/gun/energy/laser/scatter
	name = "scatter laser gun"
	desc = "Лазерное оружие с преломляющей оптикой, рассеивающей лучи."
	ammo_type = list(/obj/item/ammo_casing/energy/laser/scatter, /obj/item/ammo_casing/energy/laser)

/obj/item/gun/energy/laser/scatter/shotty
	name = "energy shotgun"
	icon = 'icons/obj/guns/projectile.dmi'
	icon_state = "cshotgun"
	item_state = "shotgun"
	desc = "Боевой дробовик, чьи внутренности заменены лазерной системой. Переключается между электрошоковыми выстрелами и веером лучей дизейблера."
	shaded_charge = 0
	pin = /obj/item/firing_pin/implant/mindshield
	ammo_type = list(/obj/item/ammo_casing/energy/laser/scatter/disabler, /obj/item/ammo_casing/energy/electrode)

///Laser Cannon

/obj/item/gun/energy/lasercannon
	name = "accelerator laser cannon"
	desc = "Усовершенствованная лазерная пушка, которая наносит тем больше урона, чем дальше находится цель."
	icon_state = "lasercannon"
	item_state = "lasernew"
	w_class = WEIGHT_CLASS_BULKY
	force = 10
	flags_1 =  CONDUCT_1
	slot_flags = ITEM_SLOT_BACK
	ammo_type = list(/obj/item/ammo_casing/energy/laser/accelerator)
	pin = null
	ammo_x_offset = 3

/obj/item/ammo_casing/energy/laser/accelerator
	projectile_type = /obj/item/projectile/beam/laser/accelerator
	select_name = "accelerator"
	fire_sound = 'sound/weapons/lasercannonfire.ogg'

/obj/item/projectile/beam/laser/accelerator
	name = "accelerator laser"
	icon_state = "scatterlaser"
	range = 255
	damage = 6

/obj/item/projectile/beam/laser/accelerator/Range()
	..()
	damage += 7
	transform *= 1 + ((damage/7) * 0.2)//20% larger per tile

/obj/item/gun/energy/xray
	name = "\improper X-ray laser gun"
	desc = "Мощное лазерное оружие, испускающее концентрированные рентгеновские импульсы, которые пробивают несколько небронированных целей и более плотные материалы."
	icon_state = "xray"
	item_state = null
	ammo_type = list(/obj/item/ammo_casing/energy/xray)
	pin = null
	ammo_x_offset = 3

////////Laser Tag////////////////////

/obj/item/gun/energy/laser/bluetag
	name = "laser tag gun"
	icon_state = "bluetag"
	desc = "Ретро-лазерный пистолет, модифицированный для стрельбы безвредными синими лучами света. Звуковые эффекты включены!"
	ammo_type = list(/obj/item/ammo_casing/energy/laser/bluetag)
	item_flags = NONE
	clumsy_check = FALSE
	pin = /obj/item/firing_pin/tag/blue
	ammo_x_offset = 2
	selfcharge = EGUN_SELFCHARGE

/obj/item/gun/energy/laser/bluetag/hitscan
	ammo_type = list(/obj/item/ammo_casing/energy/laser/bluetag/hitscan)

/obj/item/gun/energy/laser/redtag
	name = "laser tag gun"
	icon_state = "redtag"
	desc = "Ретро-лазерная пушка, модифицированная для стрельбы безвредными лучами красного света. Звуковые эффекты включены!"
	ammo_type = list(/obj/item/ammo_casing/energy/laser/redtag)
	item_flags = NONE
	clumsy_check = FALSE
	pin = /obj/item/firing_pin/tag/red
	ammo_x_offset = 2
	selfcharge = EGUN_SELFCHARGE

/obj/item/gun/energy/laser/redtag/hitscan
	ammo_type = list(/obj/item/ammo_casing/energy/laser/redtag/hitscan)

/obj/item/gun/energy/laser/redtag/hitscan/chaplain
	name = "\improper holy lasrifle"
	desc = "Лазерная винтовка старого Империума. Похоже, её благословили техножрецы."
	icon_state = "LaserAK"
	item_state = null
	force = 14
	pin = /obj/item/firing_pin/holy
	icon = 'modular_citadel/icons/obj/guns/VGguns.dmi'
	ammo_x_offset = 4
	ammo_type = list(/obj/item/ammo_casing/energy/laser/redtag/hitscan/holy)
	lefthand_file = 'modular_citadel/icons/mob/citadel/guns_lefthand.dmi'
	righthand_file = 'modular_citadel/icons/mob/citadel/guns_righthand.dmi'
	var/chaplain_spawnable = TRUE
	total_mass = TOTAL_MASS_MEDIEVAL_WEAPON
	throw_speed = 3
	throw_range = 4
	throwforce = 10
	obj_flags = UNIQUE_RENAME

/obj/item/gun/energy/laser/redtag/hitscan/chaplain/Initialize(mapload)
	. = ..()
	AddComponent(/datum/component/anti_magic, TRUE, TRUE, FALSE, null, null, FALSE)

/obj/item/gun/energy/laser/redtag/hitscan/chaplain/handle_suicide(mob/living/carbon/human/user, mob/living/carbon/human/target, params, bypass_timer)
	if(!ishuman(user) || !ishuman(target))
		return

	if(on_cooldown())
		return

	if(user == target)
		target.visible_message("<span class='warning'>[user] sticks [src] in [user.ru_ego()] mouth, ready to pull the trigger...</span>", \
			"<span class='userdanger'>You stick [src] in your mouth, ready to pull the trigger...</span>")
	else
		target.visible_message("<span class='warning'>[user] points [src] at [target]'s head, ready to pull the trigger...</span>", \
			"<span class='userdanger'>[user] points [src] at your head, ready to pull the trigger...</span>")

	busy_action = TRUE

	if(!bypass_timer && (!do_mob(user, target, 120) || user.zone_selected != BODY_ZONE_PRECISE_MOUTH))
		if(user)
			if(user == target)
				user.visible_message("<span class='notice'>[user] decided not to shoot.</span>")
			else if(target && target.Adjacent(user))
				target.visible_message("<span class='notice'>[user] has decided to spare [target]</span>", "<span class='notice'>[user] has decided to spare your life!</span>")
		busy_action = FALSE
		return

	busy_action = FALSE

	target.visible_message("<span class='warning'>[user] pulls the trigger!</span>", "<span class='userdanger'>[user] pulls the trigger!</span>")

	playsound('sound/weapons/dink.ogg', 30, 1)

	return process_boosted_fire(target, user, (iscultist(target) || is_servant_of_ratvar(target)) ? 1500 : 5, null, params)

/obj/item/gun/laser/shoot_with_empty_chamber(mob/living/user as mob|obj)
	playsound(src, 'sound/weapons/laser_no_power.ogg', 30, 1)

/obj/item/gun/energy/laser/hellgun/immolator
	name = "Immolator laser gun"
	desc = "Модифицированная лазерная пушка, стреляющая концентрированными лучами с более высокой интенсивностью, которые воспламеняют цель, за счет большего расхода энергии за выстрел."
	icon_state = "immolator"
	item_state = "immolator-wielded"
	slot_flags = ITEM_SLOT_BACK
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_HEAVY
	inaccuracy_modifier = 0.6
	force = 10
	throwforce = 10
	burst_size = 2
	fire_delay = 2.5
	fire_select_modes = list(SELECT_SEMI_AUTOMATIC, SELECT_BURST_SHOT)
	ammo_type = list(/obj/item/ammo_casing/energy/laser/hellfire/immolator)
	cell_type = /obj/item/stock_parts/cell/lascarbine //16 выстрелов (4 Выстрела кладет в крит голяка. Итого 4 тела по 4 выстрела или же 2 тела по 5-6 выстрелов)
	resistance_flags = FIRE_PROOF | ACID_PROOF
	can_flashlight = 1
	flight_x_offset = 15
	flight_y_offset = 10

/obj/item/ammo_casing/energy/laser/hellfire/immolator
	fire_sound = 'sound/weapons/pulse.ogg'

/obj/item/gun/energy/laser/hellgun/immolator/nopin
	pin = null


/obj/item/gun/energy/laser/hellgun/immolator/multi //Щит спавн для ОБР
	name = "multi lens immolator cannon"
	desc = "Большая лазерная пушка с переключаемыми режимами огня, похожая на «Испепелитель». Часто используется военизированными формированиями НаноТрейзен."
	icon_state = "multilensimmolator"
	item_state = "immolator-wielded"
	ammo_type = list(/obj/item/ammo_casing/energy/laser/hellfire/immolator)
	pin = /obj/item/firing_pin/implant/mindshield
	fire_select_modes = list(SELECT_SEMI_AUTOMATIC, SELECT_BURST_SHOT,SELECT_FULLY_AUTOMATIC)
	burst_size = 4
	inaccuracy_modifier = 0.8
	fire_delay = 2.5
	cell_type = /obj/item/stock_parts/cell/pulse/carbine //38 Выстрелов
	resistance_flags = FIRE_PROOF | ACID_PROOF | LAVA_PROOF
