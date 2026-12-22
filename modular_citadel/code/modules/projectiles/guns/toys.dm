/*
// NEW TOYS GUNS GO HERE
*/

/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
//HITSCAN EXPERIMENT

/obj/item/gun/energy/pumpaction/toy
	icon_state = "blastertoy"
	name = "pump-action plastic blaster"
	desc = "Грозная игрушка страшной силы. Он способен стрелять лучами чистого света как в режиме рассеивания, так и в режиме ускорения. Требуется работа силового шунта мощностью 40 кВт между каждым выстрелом для подготовки камеры фокусировки луча."
	item_state = "particleblaster"
	lefthand_file = 'modular_citadel/icons/mob/inhands/guns_lefthand.dmi'
	righthand_file = 'modular_citadel/icons/mob/inhands/guns_righthand.dmi'
	ammo_type = list(/obj/item/ammo_casing/energy/laser/dispersal, /obj/item/ammo_casing/energy/laser/wavemotion)
	ammo_x_offset = 2
	modifystate = 1
	selfcharge = EGUN_SELFCHARGE
	item_flags = NONE
	clumsy_check = FALSE

//PROJECTILES

/obj/item/projectile/beam/lasertag/wavemotion
	tracer_type = /obj/effect/projectile/tracer/laser/wavemotion
	muzzle_type = /obj/effect/projectile/muzzle/laser/wavemotion
	impact_type = /obj/effect/projectile/impact/laser/wavemotion
	hitscan = TRUE

/obj/item/projectile/beam/lasertag/dispersal
	tracer_type = /obj/effect/projectile/tracer/laser/blue
	muzzle_type = /obj/effect/projectile/muzzle/laser/blue
	impact_type = /obj/effect/projectile/impact/laser/blue
	hitscan = TRUE

//AMMO CASINGS

/obj/item/ammo_casing/energy/laser/wavemotion
	projectile_type = /obj/item/projectile/beam/lasertag/wavemotion
	select_name = "overdrive"
	e_cost = 300
	fire_sound = 'sound/weapons/LaserSlugv3.ogg'

/obj/item/ammo_casing/energy/laser/dispersal
	projectile_type = /obj/item/projectile/beam/lasertag/dispersal
	select_name = "dispersal"
	pellets = 5
	variance = 25
	e_cost = 200
	fire_sound = 'sound/weapons/ParticleBlaster.ogg'

//////////////////////////////////////////////////////////////////////////////////////////////////////////////
//TOY REVOLVER

/obj/item/toy/gun/justicar
	name = "\improper replica F3 Justicar"
	desc = "Аутентичная копия крупнокалиберного револьвера F3 Justicar! Притворитесь, что вышибите мозги своему другу с помощью этой 100% безопасной игрушки! Удовлетворение гарантировано!"
	icon_state = "justicar"
	icon = 'modular_citadel/icons/obj/guns/toys.dmi'
	custom_materials = list(/datum/material/iron=2000, /datum/material/glass=250)


/obj/item/toy/gun/m41
	name = "Toy M41A Pulse Rifle"
	desc = "Игрушечная копия стандартной винтовки Корпоративных наемников. Ибо Автомат написано сбоку."
	icon_state = "toym41"
	icon = 'modular_citadel/icons/obj/guns/toys.dmi'
	custom_materials = list(/datum/material/iron=2000, /datum/material/glass=250)
