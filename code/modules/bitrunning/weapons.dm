/obj/item/ammo_box/magazine/internal/cylinder/rev12ga
	name = "\improper 12 GA revolver cylinder"
	ammo_type = /obj/item/ammo_casing/shotgun/buckshot
	caliber = list("shotgun")
	max_ammo = 4

/obj/item/gun/ballistic/revolver/shotgun_revolver
	name = "\improper Bobr 12 GA revolver"
	desc = "An outdated sidearm rarely seen in use by some members of the CIN. A revolver type design with a four shell cylinder. That's right, shell, this one shoots twelve gauge."
	icon = 'modular_bluemoon/icons/bitrunning/guns_32.dmi'
	icon_state = "bobr"
	item_state = "revolver"
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/rev12ga
	fire_sound = 'sound/weapons/revolvershot.ogg'
	casing_ejector = FALSE
	recoil = 0.5
	spread = 10

// здесь — существующий 9-мм калибр базы.
/obj/item/ammo_box/magazine/miecz
	name = "\improper Miecz submachinegun magazine"
	desc = "A standard size magazine for Miecz submachineguns, holds eighteen rounds."
	icon = 'modular_bluemoon/icons/bitrunning/ammo.dmi'
	icon_state = "miecz_mag"
	multiple_sprites = 0
	ammo_type = /obj/item/ammo_casing/c9mm
	caliber = "9mm"
	max_ammo = 18

/obj/item/ammo_box/magazine/miecz/update_icon_state()
	icon_state = "[initial(icon_state)][stored_ammo.len ? "-full" : "-empty"]"

/obj/item/gun/ballistic/automatic/miecz
	parent_type = /obj/item/gun/ballistic/automatic/mini_uzi
	name = "\improper Miecz Submachine Gun"
	desc = "A short-barrel CIN submachine gun. A compact conversion of the Lanca rifle, chambered in a pistol calibre."
	icon = 'modular_bluemoon/icons/bitrunning/guns_48.dmi'
	icon_state = "miecz"
	item_state = "c20r"
	SET_BASE_PIXEL(-8, 0)
	mag_type = /obj/item/ammo_box/magazine/miecz
	fire_sound = 'sound/weapons/gunshot_smg.ogg'
	burst_size = 2

// .38 revolver и спидлоадеры из референса. В базе .38 уже есть,
// но под именем детективного револьвера и без спидлоадеров.
/obj/item/ammo_box/magazine/internal/cylinder/rev38/lethal
	ammo_type = /obj/item/ammo_casing/c38/lethal

/obj/item/gun/ballistic/revolver/c38
	parent_type = /obj/item/gun/ballistic/revolver/detective
	name = "\improper .38 revolver"
	desc = "A classic, if not outdated, lethal firearm. Uses .38 Special rounds."
	icon_state = "detective"
	mag_type = /obj/item/ammo_box/magazine/internal/cylinder/rev38/lethal

/obj/item/ammo_box/speedloader
	name = "speed loader"
	desc = "A speed loader."
	icon_state = "38"
	multiple_sprites = 1
	speedloader = TRUE
	max_ammo = 6

/obj/item/ammo_box/speedloader/c38
	name = "speed loader (.38)"
	desc = "Designed to quickly reload six-chamber .38 Special revolvers."
	ammo_type = /obj/item/ammo_casing/c38/lethal
	caliber = "38"
	max_ammo = 6

// Использованные гильзы для декора карт.
/obj/item/ammo_casing/shotgun/buckshot/spent
	name = "spent buckshot shell"
	desc = "A spent 12 gauge buckshot shell."
	projectile_type = null
	caliber = "spent"
	BB = null

// Совместимые пути из референса, указывающие на существующие прототипы базы.
/obj/item/gun/ballistic/automatic/pistol/aps
	parent_type = /obj/item/gun/ballistic/automatic/pistol/APS
	icon_state = "aps"

/obj/item/gun/ballistic/rifle/boltaction
	parent_type = /obj/item/gun/ballistic/shotgun/boltaction
	name = "\improper bolt-action rifle"
	desc = "A bolt-action rifle. Uses 7.62mm rounds."

/obj/item/gun/ballistic/rifle/boltaction/surplus
	parent_type = /obj/item/gun/ballistic/rifle/boltaction
	name = "\improper surplus bolt-action rifle"
	desc = "A well-worn bolt-action rifle. Uses 7.62mm rounds."

/obj/item/melee/baton/security/loaded
	parent_type = /obj/item/melee/baton/loaded
	name = "security baton"

/obj/item/melee/baton/abductor
	parent_type = /obj/item/abductor/baton
	name = "alien baton"

/obj/item/melee/energy/sword/pirate
	parent_type = /obj/item/melee/transforming/energy/sword/pirate
	name = "energy cutlass"

/obj/item/melee/energy/sword/saber/red
	parent_type = /obj/item/melee/transforming/energy/sword/saber/red
	name = "red energy sword"

/obj/item/melee/energy/sword/saber/purple
	parent_type = /obj/item/melee/transforming/energy/sword/saber
	name = "purple energy sword"
	possible_colors = list("purple" = LIGHT_COLOR_LAVENDER)

/obj/item/gun/energy/laser/xray
	parent_type = /obj/item/gun/energy/xray
	name = "\improper Type 6 X-ray laser gun"

/obj/item/grenade/c4
	parent_type = /obj/item/grenade/plastic/c4

/obj/item/grenade/c4/x4
	parent_type = /obj/item/grenade/plastic/x4
