// 10mm (Stechkin)

/obj/item/ammo_casing/c10mm
	name = "10mm bullet casing"
	desc = "Гильза 10-мм патрона."
	caliber = "10mm"
	projectile_type = /obj/item/projectile/bullet/c10mm
	can_be_printed = TRUE

/obj/item/ammo_casing/c10mm/ap
	name = "10mm armor-piercing bullet casing"
	desc = "Гильза 10-мм патрона с бронебойной пулей."
	projectile_type = /obj/item/projectile/bullet/c10mm_ap
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 400, /datum/material/titanium = 200)

/obj/item/ammo_casing/c10mm/hp
	name = "10mm hollow-point bullet casing"
	desc = "Гильза 10-мм патрона с экспансивной пулей."
	projectile_type = /obj/item/projectile/bullet/c10mm_hp
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 800)

/obj/item/ammo_casing/c10mm/fire
	name = "10mm incendiary bullet casing"
	desc = "Гильза 10-мм патрона с зажигательной пулей."
	projectile_type = /obj/item/projectile/bullet/incendiary/c10mm
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 400, /datum/material/plasma = 200)

/obj/item/ammo_casing/c10mm/soporific
	name = "10mm soporific bullet casing"
	desc = "Гильза 10-мм патрона с усыпляющей пулей."
	projectile_type = /obj/item/projectile/bullet/c10mm/soporific
	can_be_printed = FALSE

/obj/item/ammo_casing/c10mm/rubber
	name = "10mm rubber bullet casing"
	desc = "Гильза 10-мм патрона с резиновой пулей."
	projectile_type = /obj/item/projectile/bullet/c10mm/rubber
	harmful = FALSE
	can_be_printed = TRUE
	advanced_print_req = FALSE
	custom_materials = list(/datum/material/glass = 400)

// 9mm (Stechkin APS)

/obj/item/ammo_casing/c9mm
	name = "9mm bullet casing"
	desc = "Гильза 9-мм патрона."
	caliber = "9mm"
	projectile_type = /obj/item/projectile/bullet/c9mm
	can_be_printed = TRUE

/obj/item/ammo_casing/c9mm/ap
	name = "9mm armor-piercing bullet casing"
	desc = "Гильза 9-мм патрона с бронебойной пулей."
	projectile_type = /obj/item/projectile/bullet/c9mm_ap
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 400, /datum/material/titanium = 100)

/obj/item/ammo_casing/c9mm/inc
	name = "9mm incendiary bullet casing"
	desc = "Гильза 9-мм патрона с зажигательной пулей."
	projectile_type = /obj/item/projectile/bullet/incendiary/c9mm
	can_be_printed = TRUE
	advanced_print_req = TRUE
	custom_materials = list(/datum/material/iron = 400, /datum/material/plasma = 100)

// .50AE (Desert Eagle)

/obj/item/ammo_casing/a50AE
	name = ".50AE bullet casing"
	desc = "Гильза патрона калибра .50AE."
	caliber = ".50"
	projectile_type = /obj/item/projectile/bullet/a50AE
	can_be_printed = FALSE
