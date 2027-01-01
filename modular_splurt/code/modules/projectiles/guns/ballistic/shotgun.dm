/obj/item/gun/ballistic/shotgun
	icon = 'icons/obj/guns/projectile.dmi'

/obj/item/gun/ballistic/shotgun/shorty //for spawn in the armory
	icon = 'modular_splurt/icons/obj/guns/projectile.dmi'
	name = "super shorty shotgun"
	desc = "Прочное ружьё с коротким магазином: компактность и удобство переноски достигнуты за счёт уменьшенной вместимости магазина."
	icon_state = "shortshotgun"
	fire_delay = 5
	mag_type = /obj/item/ammo_box/magazine/internal/shot/supershort
	w_class = WEIGHT_CLASS_NORMAL
	slot_flags = ITEM_SLOT_BELT
	weapon_weight = WEAPON_LIGHT

/obj/item/gun/ballistic/revolver/doublebarrel/sawn //a dedicated sawn off shotgun for crates and what not
	name = "sawn-off double-barreled shotgun"
	desc = "Омар идет!"
	icon_state = "dshotgun-sawn"
	item_state = "dshotgun-sawn"
	w_class = WEIGHT_CLASS_NORMAL
	weapon_weight = WEAPON_MEDIUM
	force = 10
	flags_1 = CONDUCT_1
	slot_flags = ITEM_SLOT_BELT
	mag_type = /obj/item/ammo_box/magazine/internal/shot/dual
	obj_flags = UNIQUE_RENAME
	unique_reskin = list(
		"Default" = list("icon_state" = "sawnshotgun"),
		"Dark Red Finish" = list("icon_state" = "sawnshotgun-d"),
		"Ash" = list("icon_state" = "sawnshotgun-f"),
		"Faded Grey" = list("icon_state" = "sawnshotgun-g"),
		"Maple" = list("icon_state" = "sawnshotgun-l"),
		"Rosewood" = list("icon_state" = "sawnshotgun-p")
	)

// Rifles

/obj/item/gun/ballistic/shotgun/huntingrifle
	name = "cheap hunting rifle (.308)"
	desc = "Дешевая охотничья винтовка под патрон .308."
	icon = 'modular_splurt/icons/obj/guns/projectile.dmi'
	icon_state = "308"
	item_state = "308"
	lefthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_righthand.dmi'
	fire_sound = "sound/weapons/Gunshot4.ogg"
	fire_delay = 5
	mag_type = /obj/item/ammo_box/magazine/internal/hunting
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_HEAVY
	sawn_desc = "A cheap hunting rifle that bubba got ahold of."
	can_bayonet = TRUE
	bayonet_diagonal = TRUE
	knife_x_offset = 25
	knife_y_offset = 26

/obj/item/gun/ballistic/shotgun/huntingrifle/attackby(obj/item/A, mob/user, params)
	..()
	if(A.tool_behaviour == TOOL_SAW || istype(A, /obj/item/gun/energy/plasmacutter))
		sawoff(user)
	if(istype(A, /obj/item/melee/transforming/energy))
		var/obj/item/melee/transforming/energy/W = A
		if(W.active)
			sawoff(user)

/obj/item/gun/ballistic/shotgun/varmintrifle
	name = "cheap varmint rifle (.22)"
	desc = "Дешёвая винтовка для охоты на мелких вредителей под патрон .22 Long Rifle. Имеет несъёмный магазин."
	icon = 'modular_splurt/icons/obj/guns/projectile.dmi'
	icon_state = "varmint_rifle"
	item_state = "varmintrifle"
	lefthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_righthand.dmi'
	fire_sound = "sound/weapons/Gunshot2.ogg"
	fire_delay = 5
	mag_type = /obj/item/ammo_box/magazine/internal/shot/varmitrifle
	w_class = WEIGHT_CLASS_NORMAL
	weapon_weight = WEAPON_MEDIUM

/obj/item/gun/ballistic/shotgun/leveraction
	sawn_desc = "A short stubby lever gun, like that of a female horse's leg."


/obj/item/gun/ballistic/shotgun/leveraction/attackby(obj/item/A, mob/user, params)
	..()
	if(A.tool_behaviour == TOOL_SAW || istype(A, /obj/item/gun/energy/plasmacutter))
		sawoff(user)
	if(istype(A, /obj/item/melee/transforming/energy))
		var/obj/item/melee/transforming/energy/W = A
		if(W.active)
			sawoff(user)

/obj/item/gun/ballistic/shotgun/brush
	name = "brush gun (.45-70 GOVT)"
	icon = 'modular_splurt/icons/obj/guns/projectile.dmi'

/obj/item/gun/ballistic/shotgun/brush2
	name = "brush gun (.45 Long)"
	desc = "Хотя ружья с рычажным затвором безнадёжно устарели ещё сотни лет назад, \
	возможность проделать приличную дыру в мишени размером с человека пулей .45 Long остаётся актуальной во все времена."
	icon = 'modular_splurt/icons/obj/guns/projectile.dmi'
	icon_state = "brushgun"
	item_state = "leveraction"
	fire_sound = "sound/weapons/revolvershot2.ogg"
	mag_type = /obj/item/ammo_box/magazine/internal/shot/levergun/brush2

/obj/item/gun/ballistic/shotgun/brush2/attack_self(mob/living/user)
	if(recentpump > world.time)
		return
	if(IS_STAMCRIT(user))//CIT CHANGE - makes pumping shotguns impossible in stamina softcrit
		to_chat(user, "<span class='warning'>You're too exhausted for that.</span>")//CIT CHANGE - ditto
		return//CIT CHANGE - ditto
	pump(user, TRUE)
	if(HAS_TRAIT(user, TRAIT_FAST_PUMP))
		recentpump = world.time + 2
	else
		if(!user.UseStaminaBuffer(2, warn = TRUE))
			return
		recentpump = world.time + 5

/obj/item/gun/ballistic/automatic/rrcshotgun
	name = "RRC Shotgun"
	desc = "Боевой дробовик быстрого реагирования — идеальный ответ на извечный вопрос: «Сколько человек можно убить в коридоре одной очередью?» P.S. Патроны на корпусе — лишь украшение."
	icon = 'modular_splurt/icons/obj/guns/vhariik.dmi'
	icon_state = "eshotgunr"
	item_state = "eshotgr"
	lefthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_righthand.dmi'
	fire_delay = 2
	burst_size = 3
	w_class = WEIGHT_CLASS_NORMAL
	weapon_weight = WEAPON_MEDIUM
	fire_sound = 'sound/weapons/gunshotshotgunshot.ogg'
	mag_type = /obj/item/ammo_box/magazine/rrcmag
	automatic_burst_overlay = FALSE

/obj/item/gun/ballistic/shotgun/eshotgun
	name = "Energy Shotgun"
	desc = "Послушайте, «энергетическая» часть была просто для увеличения продаж, но выглядит это чертовски круто, не так ли?"
	icon = 'modular_splurt/icons/obj/guns/vhariik.dmi'
	icon_state = "eshotgun"
	item_state = "eshotg"
	lefthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_lefthand.dmi'
	righthand_file = 'modular_splurt/icons/mob/inhands/weapons/guns_righthand.dmi'
	fire_delay = 3
	mag_type = /obj/item/ammo_box/magazine/internal/shot/eshotty
	w_class = WEIGHT_CLASS_NORMAL
	weapon_weight = WEAPON_MEDIUM
	fire_sound = 'sound/weapons/gunshotshotgunshot.ogg'

/obj/item/gun/ballistic/shotgun/hunting
	name = "cheap hunting shotgun"
	desc = "Дешевое охотничье ружье."
	icon = 'modular_splurt/icons/obj/guns/projectile.dmi'
	icon_state = "hunting"
	item_state = "shotgun"
	fire_delay = 5
	mag_type = /obj/item/ammo_box/magazine/internal/shot
	w_class = WEIGHT_CLASS_BULKY
	weapon_weight = WEAPON_HEAVY
	sawn_desc = "A cheap hunting shotgun that bubba got ahold of."

/obj/item/gun/ballistic/shotgun/hunting/on_sawoff(mob/user)
	magazine.max_ammo-- // sawing off drops from 4+1 to 3+1

/obj/item/gunpart/rifle308sotck
	name = "hunting rifle stock"
	desc = "приклад охотничьей винтовки"
	icon_state = "308stock"

/obj/item/gunpart/rifle308barrel
	name = "hunting rifle barrel assmebly"
	desc = "ствол и затвор охотничьей винтовки"
	icon_state = "308barrel"

/obj/item/gunpart/riflevarmintsotck
	name = "varmint rifle stock"
	desc = "приклад винтовки для охоты на мелких вредителей"
	icon_state = "varmint_riflestock"

/obj/item/gunpart/riflevarmintbarrel
	name = "varmint rifle barrel assebmly"
	desc = "ствол и затвор винтовки для охоты на мелких вредителей"
	icon_state = "308barrel"

/obj/item/gunpart/shotgunstock
	name = "shotgun stock"
	desc = "приклад для двуствольных ружей"

/obj/item/gunpart/shotgunbarrel
	name = "double barrel shotgun assembly"
	desc = "сборка двуствольного ружья"
	icon_state = "shotbarrel"

/obj/item/gunpart/shotgunbarrelsawn
	name = "sawn double barrel shotgun assembly"
	desc = "заготовка обреза двуствольного ружья"
	icon_state = "sawnshotbarrel"

/obj/item/gunpart/riflebrush2stock
	name = "brush gun furniture"
	desc = "приклад и цевьё рычажного ружья"
	icon_state = "brushgunstock"

/obj/item/gunpart/riflebrush2barrel
	name = "brush gun assembly"
	desc = "ствол и ударно-спусковой механизм рычажного ружья"
	icon_state = "brushgunframe"

/obj/item/gunpart/shotgunhutningstock
	name = "hunting shotgun furniture"
	desc = "приклад и цевье охотничьего ружья"
	icon_state = "huntingstock"

/obj/item/gunpart/shotgunhutningbarrel
	name = "hunting shotgun assembly"
	desc = "ствол охотничьего ружья и ударно-спусковой механизм"
	icon_state = "huntingframe"

/datum/crafting_recipe/riflehuntingassemble
	name = "Assemble hunting rifle"
	result = /obj/item/gun/ballistic/shotgun/huntingrifle
	reqs = list(/obj/item/gunpart/rifle308sotck = 1,
				/obj/item/gunpart/rifle308barrel = 1)
	tools = list(TOOL_SCREWDRIVER)
	time = 50
	category = CAT_WEAPONRY
	subcategory = CAT_WEAPON

/datum/crafting_recipe/riflevarmintassemble
	name = "Assemble varmint rifle"
	result = /obj/item/gun/ballistic/shotgun/varmintrifle
	reqs = list(/obj/item/gunpart/riflevarmintsotck = 1,
				/obj/item/gunpart/riflevarmintbarrel = 1)
	tools = list(TOOL_SCREWDRIVER)
	time = 50
	category = CAT_WEAPONRY
	subcategory = CAT_WEAPON

/datum/crafting_recipe/doublebarrelsawnassemble
	name = "Assemble sawn off double barrel shotgun"
	result = /obj/item/gun/ballistic/revolver/doublebarrel/sawn
	reqs = list(/obj/item/gunpart/shotgunstock = 1,
				/obj/item/gunpart/shotgunbarrelsawn = 1)
	tools = list(TOOL_SCREWDRIVER)
	time = 50
	category = CAT_WEAPONRY
	subcategory = CAT_WEAPON

/datum/crafting_recipe/doublebarrelassemble
	name = "Assemble double barrel shotgun"
	result = /obj/item/gun/ballistic/revolver/doublebarrel
	reqs = list(/obj/item/gunpart/shotgunstock = 1,
				/obj/item/gunpart/shotgunbarrel = 1)
	tools = list(TOOL_SCREWDRIVER)
	time = 50
	category = CAT_WEAPONRY
	subcategory = CAT_WEAPON

/datum/crafting_recipe/brushgunassemble
	name = "Assemble brush gun"
	result = /obj/item/gun/ballistic/shotgun/brush2
	reqs = list(/obj/item/gunpart/riflebrush2stock = 1,
				/obj/item/gunpart/riflebrush2barrel = 1)
	tools = list(TOOL_SCREWDRIVER)
	time = 50
	category = CAT_WEAPONRY
	subcategory = CAT_WEAPON

/datum/crafting_recipe/huntingshotgunassemble
	name = "Assemble hunting shogun"
	result = /obj/item/gun/ballistic/shotgun/hunting
	reqs = list(/obj/item/gunpart/shotgunhutningstock = 1,
				/obj/item/gunpart/shotgunhutningbarrel = 1)
	tools = list(TOOL_SCREWDRIVER)
	time = 50
	category = CAT_WEAPONRY
	subcategory = CAT_WEAPON
